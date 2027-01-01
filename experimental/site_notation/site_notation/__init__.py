"""Site notation: a draft data type. See ../README.md.

A site is a list of columns, a square matrix of electron pairs over them, and one shared list of
parameters and linear constraints. Every count and every cell is a number or an expression.
Letters in an expression are of two kinds: parameters (what is not known and could be found out;
they have bounds and constraints) and formal symbols (a share between 0 and 1 that is not a
quantity of the notation; exact knowledge). Nothing chemical is built in except the number of
outer electrons of an element. What limits an unknown value is written into the record as
constraints (`Site.knowing`); every question is asked of the record alone.
"""
from __future__ import annotations

import itertools
import math
from dataclasses import dataclass, field

import numpy as np
from scipy.optimize import Bounds, LinearConstraint, milp

__all__ = ["NUCLIDES", "ELEMENTS", "NATURAL", "NATURALS", "NONNEGATIVE", "interval", "points", "steps", "Affine", "aff", "Type", "Column", "Param", "Constraint", "Site",
           "PLACES", "OCTET", "NEUTRAL_ATOMS", "BOND_AT_MOST_3", "OUTER_ELECTRONS"]

# Outer electrons a neutral atom brings (its group in the periodic table). A fact about elements,
# used to derive charge; which electrons count as outer is the usual convention.
OUTER_ELECTRONS = {1: 1, 5: 3, 6: 4, 7: 5, 8: 6, 9: 7, 11: 1, 12: 2, 14: 4, 15: 5, 16: 6, 17: 7,
                   19: 1, 20: 2, 22: 4, 26: 8, 27: 9, 29: 11, 30: 12, 33: 5, 34: 6, 35: 7, 53: 7}

TOL = 1e-7
INF = float("inf")


# ---------------------------------------------------------------- affine values

class Affine:
    """A number plus coefficients on named parameters."""

    __slots__ = ("const", "terms")

    def __init__(self, const=0, terms=None):
        self.const = const
        self.terms = {k: v for k, v in (terms or {}).items() if v != 0}

    def is_number(self):
        return not self.terms

    def value(self, vals):
        return self.const + sum(c * vals[k] for k, c in self.terms.items())

    def substitute(self, vals):
        const, terms = self.const, {}
        for k, c in self.terms.items():
            if k in vals:
                const = const + c * vals[k]
            else:
                terms[k] = c
        return Affine(const, terms)

    def replace(self, smap):
        """Replace letters by expressions: `smap` maps a name to an Affine."""
        out = Affine(self.const)
        for k, c in self.terms.items():
            out = out + (c * smap[k] if k in smap else Affine(0, {k: c}))
        return out

    def key(self):
        return (self.const, tuple(sorted(self.terms.items())))

    def __add__(self, other):
        o = _A(other)
        t = dict(self.terms)
        for k, c in o.terms.items():
            t[k] = t.get(k, 0) + c
        return Affine(self.const + o.const, t)

    __radd__ = __add__

    def __neg__(self):
        return Affine(-self.const, {k: -c for k, c in self.terms.items()})

    def __sub__(self, other):
        return self + (-_A(other))

    def __rsub__(self, other):
        return _A(other) - self

    def __mul__(self, k):
        if isinstance(k, Affine):
            if not k.is_number():
                raise ValueError("the product of two unknowns is not an affine value")
            k = k.const
        return Affine(self.const * k, {n: c * k for n, c in self.terms.items()})

    __rmul__ = __mul__

    def __eq__(self, other):
        if not isinstance(other, (Affine, int, float)):
            return NotImplemented
        o = _A(other)
        return self.const == o.const and self.terms == o.terms

    def __hash__(self):
        return hash((self.const, tuple(sorted(self.terms.items()))))

    def __repr__(self):
        if self.is_number():
            return repr(self.const)
        return "aff(%r, %s)" % (self.const, ", ".join(f"{k}={v!r}" for k, v in sorted(self.terms.items())))


def aff(const=0, **terms):
    """`aff(1, t=-1)` is the value 1 - t."""
    return Affine(const, terms)


def _A(x):
    return x if isinstance(x, Affine) else Affine(x)


def _plain(x):
    """A number stays a number; an affine value without parameters becomes its number."""
    if isinstance(x, Affine) and x.is_number():
        return x.const
    return x


# ---------------------------------------------------------------- columns

def _load_nuclides():
    import json, os
    d = json.load(open(os.path.join(os.path.dirname(__file__), "nuclides.json")))
    every = frozenset((int(p), n) for p, ns in d["neutrons_by_protons"].items() for n in ns)
    natural = frozenset((int(p), n) for p, ns in d["natural_neutrons_by_protons"].items() for n in ns)
    return every, natural


# The sets that are constants of the library. A fact table with a named source (nuclides.json), not a law.
NUCLIDES, NATURAL = _load_nuclides()      # all atoms, as pairs (protons, neutrons); those found in nature
ELEMENTS = frozenset(p for p, _ in NUCLIDES)


def _rng(x):
    return (x, x) if isinstance(x, int) else (int(x[0]), int(x[1]))


@dataclass(frozen=True)
class Type:
    """A way to write a set of atoms: protons and neutrons, each a number or an interval (lo, hi).
    It stands for the atoms of NUCLIDES inside that box."""
    protons: object
    neutrons: object

    def p_range(self):
        return _rng(self.protons)

    def n_range(self):
        return _rng(self.neutrons)

    def atoms(self):
        (pl, ph), (nl, nh) = self.p_range(), self.n_range()
        return frozenset(x for x in NUCLIDES if pl <= x[0] <= ph and nl <= x[1] <= nh)


def _atoms(types):
    """Any way of writing a type, as a subset of NUCLIDES."""
    if isinstance(types, (set, frozenset)):
        return frozenset(types) & NUCLIDES if all(isinstance(x, tuple) for x in types) else \
            frozenset().union(*[t.atoms() for t in types])
    if isinstance(types, Type):
        return types.atoms()
    out = set()
    for t in types:
        out |= t.atoms() if isinstance(t, Type) else ({tuple(t)} & NUCLIDES)
    return frozenset(out)


class Column:
    """`count` atoms, each one of the atoms of `atoms`, a subset of NUCLIDES. An atom is a column whose
    set has one element and whose count is 1. `types` may be written as Type boxes, as pairs or as a set."""

    def __init__(self, types, count=1):
        self.atoms = _atoms(types)
        self.count = count

    @property
    def types(self):
        return self.atoms

    def type_key(self):
        return self.atoms

    def protons(self):
        """The set of proton numbers the column allows."""
        return {p for p, _ in self.atoms}

    def __repr__(self):
        return f"Column({len(self.atoms)} kinds of atom, count={self.count!r})"


class Param:
    """The set a parameter ranges over: a finite list of intervals, each possibly one point, or a named
    constant where no finite list can do. There is no flag for "whole": discrete values are intervals
    of one point."""

    def __init__(self, intervals=None, name=None):
        if (intervals is None) == (name is None):
            raise TypeError("a set is a list of intervals or a named constant")
        self.name = name
        if intervals is None:
            self.intervals = None
            return
        parts = sorted((float(a), float(b)) for a, b in intervals)
        if not parts or any(a > b for a, b in parts):
            raise ValueError("an interval runs from its lower end to its upper end")
        merged = [parts[0]]
        for a, b in parts[1:]:
            if a <= merged[-1][1]:
                merged[-1] = (merged[-1][0], max(merged[-1][1], b))
            else:
                merged.append((a, b))
        self.intervals = tuple(merged)

    def __or__(self, other):
        if self.intervals is None or other.intervals is None:
            raise TypeError("a named constant is not a list of intervals")
        return Param(self.intervals + other.intervals)

    def __eq__(self, other):
        return isinstance(other, Param) and (self.name, self.intervals) == (other.name, other.intervals)

    def __hash__(self):
        return hash((self.name, self.intervals))

    def __repr__(self):
        return self.name or " | ".join(f"[{_clean(a)}, {_clean(b)}]" for a, b in self.intervals)

    def contains(self, v):
        if self.name == "NATURALS":
            return v >= -TOL and abs(v - round(v)) <= TOL
        if self.name == "NONNEGATIVE":
            return v >= -TOL
        return any(a - TOL <= v <= b + TOL for a, b in self.intervals)

    def is_list_of_points(self):
        return self.intervals is not None and all(a == b for a, b in self.intervals)

    def is_steps(self):
        """Points that are consecutive whole numbers (the solver has a direct form for these)."""
        if not self.is_list_of_points():
            return False
        v = [a for a, _ in self.intervals]
        return all(x == round(x) for x in v) and v == [v[0] + t for t in range(len(v))]


def interval(lo, hi):
    return Param([(lo, hi)])


def points(*values):
    return Param([(v, v) for v in values])


def steps(lo, hi):
    """The whole numbers from lo to hi, as points."""
    return points(*range(int(lo), int(hi) + 1))



@dataclass
class Constraint:
    """sum(terms[name] * name) rel value, with rel one of '==', '<=', '>='."""
    terms: dict
    rel: str
    value: float
    because: str = ""

    def expr(self):
        return Affine(-self.value, dict(self.terms))


NATURALS = Param(name="NATURALS")         # whole numbers from 0
NONNEGATIVE = Param(name="NONNEGATIVE")   # numbers from 0


# ---------------------------------------------------------------- writers of constraints
#
# Each of these turns one statement about a site into linear conditions on its cells. `Site.knowing`
# writes them into the record as ordinary constraints. They are not part of the type.

class Hypothesis:
    name = "knowledge"

    def conditions(self, site):
        """A list of (affine expression, rel) read as: expression rel 0."""
        raise NotImplementedError

    def __repr__(self):
        return self.name


def _of(kind, i):
    """What the table says of the atoms of column i, in total: a term a constraint may contain.
    `outer`: the outer electrons they bring; `room`, `floor`: the most and the fewest pairs their
    shells take. It is linear in the numbers of atoms of each element in the column, which the solver
    keeps inside and which are not written in the record."""
    return Affine(0, {f"{kind}@{i}": 1})


class _Octet(Hypothesis):
    """Every shell is full: the number of pairs around an atom, counting the pairs it shares and the
    pairs it keeps. Four for C, N, O, F and the halogens, one for H; a range for B, P, S, As, Se, which
    are commonly drawn with fewer or more. A textbook rule, not a law."""
    name = "OCTET"
    table = {1: (1, 1), 5: (3, 4), 6: (4, 4), 7: (4, 4), 8: (4, 4), 9: (4, 4), 14: (4, 4),
             15: (4, 5), 16: (4, 6), 17: (4, 4), 33: (4, 5), 34: (4, 6), 35: (4, 4), 53: (4, 4)}

    def conditions(self, site):
        out = []
        for i, col in enumerate(site.columns):
            if any(p not in self.table for p in col.protons()):
                continue
            shared, kept = site.shared_by(i), site.cell(i, i)
            if _A(col.count) == Affine(1):
                out.append((shared + kept - _of("floor", i), ">="))
                out.append((shared + kept - _of("room", i), "<="))
            else:
                # inside a group a kept pair is a lone pair (counted once) or a bond (counted for two atoms)
                out.append((shared + kept - _of("room", i), "<="))
                out.append((shared + 2 * kept - _of("floor", i), ">="))
        return out


class _Places(Hypothesis):
    """An atom has no more pairs around it than its shell has places: one for H, four for C, N, O, F;
    the upper end of the range for the elements where the number is disputed. The one condition here
    that is a law and not knowledge about a particular site."""
    name = "PLACES"

    def conditions(self, site):
        out = []
        for i, col in enumerate(site.columns):
            if any(p not in _Octet.table for p in col.protons()):
                continue
            out.append((site.shared_by(i) + site.cell(i, i) - _of("room", i), "<="))
        return out


class _NeutralAtoms(Hypothesis):
    """No column carries a charge: the electrons assigned to it are the outer electrons its atoms bring."""
    name = "NEUTRAL_ATOMS"

    def conditions(self, site):
        out = []
        for i, col in enumerate(site.columns):
            if any(p not in OUTER_ELECTRONS for p in col.protons()):
                continue
            out.append((2 * site.cell(i, i) + site.shared_by(i) - _of("outer", i), "=="))
        return out


class _BondAtMost3(Hypothesis):
    """Two atoms share at most three pairs, and an atom keeps at most four; so nothing is shared
    with an empty column."""
    name = "BOND_AT_MOST_3"

    def conditions(self, site):
        out = []
        n = len(site.columns)
        for i in range(n):
            ci = _A(site.columns[i].count)
            if ci.is_number():
                c = ci.const
                out.append((site.cell(i, i) - (3 * c * (c - 1) / 2 + 4 * c), "<="))
            for j in range(i + 1, n):
                cj = _A(site.columns[j].count)
                if ci.is_number():
                    out.append((site.cell(i, j) - 3 * ci.const * cj, "<="))
                elif cj.is_number():
                    out.append((site.cell(i, j) - 3 * cj.const * ci, "<="))
        return out


PLACES = _Places()
OCTET = _Octet()
_TABLES = {"outer": OUTER_ELECTRONS,
           "room": {p: v[1] for p, v in _Octet.table.items()},
           "floor": {p: v[0] for p, v in _Octet.table.items()}}
NEUTRAL_ATOMS = _NeutralAtoms()
BOND_AT_MOST_3 = _BondAtMost3()


# ---------------------------------------------------------------- the site

class Site:
    def __init__(self, columns, bonds, parameters=None, constraints=None, symbols=None, one_molecule=True):
        self.columns = list(columns)
        self.bonds = [[_plain(x) for x in row] for row in bonds]
        self.parameters = dict(parameters or {})
        self.constraints = list(constraints or [])
        self.symbols = set(symbols or ())
        # A site is one molecule. Only the states of an interaction (site_notation.interaction), which
        # hold the columns of several sites, are built with one_molecule=False.
        self.one_molecule = one_molecule

    def _like(self, columns=None, bonds=None, parameters=None, constraints=None):
        return Site(self.columns if columns is None else columns,
                    self.bonds if bonds is None else bonds,
                    self.parameters if parameters is None else parameters,
                    self.constraints if constraints is None else constraints,
                    self.symbols, self.one_molecule)

    # ---- reading

    def cell(self, i, j):
        return _A(self.bonds[i][j])

    def count(self, i):
        return _A(self.columns[i].count)

    def shared_by(self, i):
        """The pairs column i shares with all other columns."""
        t = Affine(0)
        for j in range(len(self.columns)):
            if j != i:
                t = t + self.cell(i, j)
        return t

    def total_pairs(self):
        n = len(self.columns)
        t = Affine(0)
        for i in range(n):
            for j in range(i, n):
                t = t + self.cell(i, j)
        return t

    def shared_pairs(self):
        n = len(self.columns)
        t = Affine(0)
        for i in range(n):
            for j in range(i + 1, n):
                t = t + self.cell(i, j)
        return t

    def column_charge(self, i):
        """The charge the usual bookkeeping gives column i: the outer electrons its atoms bring, less
        the pairs it keeps (two electrons each) and the pairs it shares (one electron each)."""
        ps = self.columns[i].protons()
        if len(ps) != 1 or next(iter(ps)) not in OUTER_ELECTRONS:
            raise ValueError(f"column {i}: the outer electrons of its atoms are not known")
        outer = OUTER_ELECTRONS[next(iter(ps))]
        return _plain(outer * self.count(i) - 2 * self.cell(i, i) - self.shared_by(i))

    def charge(self):
        """The charge of everything written, as it follows from the record."""
        q = Affine(0)
        for i in range(len(self.columns)):
            if self.count(i) != Affine(0):
                q = q + self.column_charge(i)
        return _plain(q)

    def value(self, x, vals):
        return _A(x).value(vals)

    def is_exact(self):
        """No parameter appears: the record is one picture. Formal symbols may appear."""
        return not (self._letters() & set(self.parameters))

    def _letters(self):
        used = set()
        for i in range(len(self.columns)):
            used.update(self.count(i).terms)
            for j in range(len(self.columns)):
                used.update(self.cell(i, j).terms)
        return used

    def _least(self, x):
        """Least value of an expression without parameters, over its symbols (each between 0 and 1)."""
        x = _A(x)
        return x.const + sum(min(c, 0) for c in x.terms.values())

    # ---- well-formedness of what is written exactly

    def problems(self):
        out = []
        n = len(self.columns)
        if len(self.bonds) != n or any(len(r) != n for r in self.bonds):
            return ["the matrix is not square over the columns"]
        both = self.symbols & set(self.parameters)
        if both:
            out.append(f"{sorted(both)} declared both as parameter and as formal symbol")
        for i in range(n):
            c = self.count(i)
            if not self.columns[i].atoms and c != Affine(0):
                out.append(f"column {i}: no atom of this type exists")
            if set(c.terms) & self.symbols:
                out.append(f"column {i}: a count cannot contain a formal symbol")
            if c.is_number():
                if c.const < 0 or abs(c.const - round(c.const)) > TOL:
                    out.append(f"column {i}: the count {c.const} is not a whole number from 0 up")
            for j in range(n):
                a, b = self.cell(i, j), self.cell(j, i)
                if a != b:
                    out.append(f"cells ({i},{j}) and ({j},{i}) differ")
                if not (set(a.terms) & set(self.parameters)) and self._least(a) < -TOL:
                    out.append(f"cell ({i},{j}) can be negative")
                if c.is_number() and c.const == 0 and a != Affine(0):
                    out.append(f"column {i} is empty but cell ({i},{j}) is not zero")
        for name in self._used_names():
            if name not in self.parameters and name not in self.symbols:
                out.append(f"letter {name} is used but declared neither as parameter nor as formal symbol")
        if not out and self.one_molecule and self._pieces(lambda i, j: self.cell(i, j) != Affine(0)) > 1:
            out.append("the atoms fall into separate pieces: a site belongs to one molecule")
        return out

    def _pieces(self, joined):
        """Number of pieces of the columns that are not written as empty, two columns being in one
        piece when `joined(i, j)`. A group column is taken to hold together inside."""
        cols = [i for i in range(len(self.columns)) if self.count(i) != Affine(0)]
        seen, pieces = set(), 0
        for start in cols:
            if start in seen:
                continue
            pieces += 1
            stack = [start]
            seen.add(start)
            while stack:
                i = stack.pop()
                for j in cols:
                    if j not in seen and joined(i, j):
                        seen.add(j)
                        stack.append(j)
        return pieces

    def _used_names(self):
        used = self._letters()
        for c in self.constraints:
            used.update(k for k in c.terms if "@" not in k)
        return used

    def _expand(self, expr, mixed):
        """Replace every mention of the kind of a column by what it is worth. For a column of one
        element that is a multiple of its count. For a column of several elements it is a sum over the
        numbers of atoms of each element, `n@i@p`, which become whole unknowns of the solver; `mixed`
        collects such columns."""
        expr = _A(expr)
        out = Affine(expr.const, {k: c for k, c in expr.terms.items() if "@" not in k})
        for k, c in expr.terms.items():
            if "@" not in k:
                continue
            kind, i, *rest = k.split("@")
            i = int(i)
            table = {int(rest[0]): 1} if kind == "n" else _TABLES[kind]
            ps = sorted(self.columns[i].protons())
            if len(ps) == 1:
                out = out + c * table.get(ps[0], 0) * self.count(i)
            elif ps:
                mixed.add(i)
                out = out + Affine(0, {f"n@{i}@{p}": c * table[p] for p in ps if table.get(p)})
        return out

    # ---- the set of admissible parameter values

    def knowing(self, *facts):
        """The record with what is known written into it: each condition of each fact becomes a
        constraint, with the fact's name as its reason. The conditions are computed from the columns
        as they are now; a column narrowed afterwards does not tighten them."""
        new = []
        for f in facts:
            for expr, rel in f.conditions(self):
                e = _A(expr)
                new.append(Constraint({k: c for k, c in e.terms.items() if c}, rel, -e.const, f.name))
        return self._like(constraints=self.constraints + new)

    def _conditions(self):
        conds = [(c.expr(), c.rel) for c in self.constraints]
        n = len(self.columns)
        for i in range(n):
            conds.append((self.count(i), ">="))
            for j in range(i, n):
                conds.append((self.cell(i, j), ">="))
                if self.count(i) == Affine(0) or self.count(j) == Affine(0):
                    conds.append((self.cell(i, j), "=="))
        return conds

    def _solve(self, objective, extra=()):
        """Minimum of an affine objective over the admissible set.
        Returns None when the set is empty, -inf when unbounded below, else the minimum."""
        names = sorted(self.parameters)
        whole, lo, hi, choice = [], [], [], []
        for k in names:
            q = self.parameters[k]
            if q.intervals is None:
                whole.append(q.name == "NATURALS"); lo.append(0); hi.append(INF)
            else:
                whole.append(q.is_steps()); lo.append(q.intervals[0][0]); hi.append(q.intervals[-1][1])
                if len(q.intervals) > 1 and not q.is_steps():
                    choice.append(k)       # several intervals apart: exactly one of them holds the value
        mixed = set()
        conds = [(self._expand(e, mixed), rel) for e, rel in list(self._conditions()) + list(extra)]
        objective = self._expand(objective, mixed)
        kinds = [f"n@{i}@{p}" for i in sorted(mixed) for p in sorted(self.columns[i].protons())]
        for i in sorted(mixed):      # the atoms of each element in a column add up to its count
            conds.append((Affine(0, {f"n@{i}@{p}": 1 for p in self.columns[i].protons()}) - self.count(i), "=="))
        names = names + kinds
        whole, lo, hi = whole + [True] * len(kinds), lo + [0] * len(kinds), hi + [INF] * len(kinds)
        for k in choice:
            iv = self.parameters[k].intervals
            which = [f"{k}#{t}" for t in range(len(iv))]
            names = names + which
            whole, lo, hi = whole + [True] * len(iv), lo + [0] * len(iv), hi + [1] * len(iv)
            conds.append((Affine(-1, {w: 1 for w in which}), "=="))
            conds.append((Affine(0, {k: 1, **{w: -a for w, (a, b) in zip(which, iv) if a}}), ">="))
            conds.append((Affine(0, {k: 1, **{w: -b for w, (a, b) in zip(which, iv) if b}}), "<="))
        # a count that is an expression must itself be whole: one auxiliary whole variable per such count
        aux = []
        for i in range(len(self.columns)):
            c = self.count(i)
            if not c.is_number():
                aux.append(c)
        nv = len(names) + len(aux)
        idx = {k: t for t, k in enumerate(names)}
        rows, lbs, ubs = [], [], []

        def add(expr, rel, auxcol=None):
            # a condition with formal symbols must hold for every value of them between 0 and 1
            sym = [c for k, c in expr.terms.items() if k in self.symbols]
            if sym:
                if rel == "==":
                    return False
                shift = sum(min(c, 0) for c in sym) if rel == ">=" else sum(max(c, 0) for c in sym)
                expr = Affine(expr.const + shift, {k: c for k, c in expr.terms.items() if k not in self.symbols})
            row = np.zeros(nv)
            for k, c in expr.terms.items():
                row[idx[k]] += c
            if auxcol is not None:
                row[auxcol] -= 1
            if not row.any():
                v = expr.const
                ok = (abs(v) <= TOL if rel == "==" else v <= TOL if rel == "<=" else v >= -TOL)
                return ok
            rows.append(row)
            if rel == "==":
                lbs.append(-expr.const); ubs.append(-expr.const)
            elif rel == "<=":
                lbs.append(-INF); ubs.append(-expr.const)
            else:
                lbs.append(-expr.const); ubs.append(INF)
            return True

        for expr, rel in conds:
            if not add(_A(expr), rel):
                return None
        for t, c in enumerate(aux):
            add(c, "==", auxcol=len(names) + t)
        obj = _A(objective)
        low = sum(min(c, 0) for k, c in obj.terms.items() if k in self.symbols)
        obj = Affine(obj.const + low, {k: c for k, c in obj.terms.items() if k not in self.symbols})
        if nv == 0:
            return obj.const
        cvec = np.zeros(nv)
        for k, c in obj.terms.items():
            cvec[idx[k]] = c
        integrality = np.array([1 if w else 0 for w in whole] + [1] * len(aux))
        bounds = Bounds(np.array(lo + [0] * len(aux), dtype=float), np.array(hi + [INF] * len(aux), dtype=float))
        cons = [LinearConstraint(np.array(rows), np.array(lbs), np.array(ubs))] if rows else []
        feas = milp(np.zeros(nv), constraints=cons, integrality=integrality, bounds=bounds)
        if feas.status != 0:
            return None
        if not cvec.any():
            return obj.const
        res = milp(cvec, constraints=cons, integrality=integrality, bounds=bounds)
        if res.status == 0:
            return res.fun + obj.const
        return -INF

    def is_possible(self):
        """Is there at least one admissible assignment of the parameters, and can the record be one molecule?
        The second part is a necessary check only: the cells that can be positive must join all columns."""
        if self.problems():
            return False
        if self._solve(Affine(0)) is None:
            return False
        if not self.one_molecule:
            return True
        can = {}

        def can_be_bonded(i, j):
            key = (min(i, j), max(i, j))
            if key not in can:
                c = self.cell(i, j)
                if c.is_number():
                    can[key] = c.const > 0
                else:
                    top = self._solve(-c)
                    can[key] = top is not None and -top > TOL
            return can[key]

        return self._pieces(can_be_bonded) <= 1

    def bounds(self, expr, extra=()):
        lo = self._solve(_A(expr), extra)
        if lo is None:
            raise ValueError("the site admits nothing")
        hi = self._solve(-_A(expr), extra)
        return (_clean(lo), _clean(-hi))

    def count_bounds(self, i):
        return self.bounds(self.count(i))

    def cell_bounds(self, i, j):
        return self.bounds(self.cell(i, j))

    def total_pairs_bounds(self):
        return self.bounds(self.total_pairs())

    def shared_pairs_bounds(self):
        return self.bounds(self.shared_pairs())

    def admits(self, **vals):
        extra = [(Affine(-v, {k: 1}), "==") for k, v in vals.items()]
        if any(k not in self.parameters for k in vals):
            return False
        for k, v in vals.items():
            if not self.parameters[k].contains(v):
                return False
        return self._solve(Affine(0), extra) is not None

    def at(self, **vals):
        """The site with these parameters given their values."""
        if not self.admits(**vals):
            raise ValueError("these values are not admitted by the site")
        cols = [Column(c.types, _plain(_A(c.count).substitute(vals))) for c in self.columns]
        bonds = [[_plain(_A(x).substitute(vals)) for x in row] for row in self.bonds]
        params = {k: p for k, p in self.parameters.items() if k not in vals}
        cons = []
        for c in self.constraints:
            e = Affine(0, c.terms).substitute(vals)
            if e.terms:
                cons.append(Constraint(dict(e.terms), c.rel, c.value - e.const, c.because))
        return Site(cols, bonds, params, cons, self.symbols, self.one_molecule)

    def at_symbols(self, **vals):
        """The record with these formal symbols given values between 0 and 1: one member of what the
        symbol spans (for a weak contact, its two ends are 0 and 1)."""
        for k, v in vals.items():
            if k not in self.symbols:
                raise ValueError(f"{k} is not a formal symbol of this record")
            if not -TOL <= v <= 1 + TOL:
                raise ValueError("a formal symbol stands for a share between 0 and 1")
        bonds = [[_plain(_A(x).substitute(vals)) for x in row] for row in self.bonds]
        cons = []
        for c in self.constraints:
            e = Affine(0, c.terms).substitute(vals)
            cons.append(Constraint(dict(e.terms), c.rel, c.value - e.const, c.because))
        return Site(self.columns, bonds, self.parameters, cons, self.symbols - set(vals), self.one_molecule)

    def pieces(self):
        """The connected pieces of a record without parameters, each as a record of its own: two columns
        are in one piece when their cell is not zero."""
        if not self.is_exact():
            raise ValueError("the pieces are defined for a record without parameters")
        cols = [i for i in range(len(self.columns)) if self.count(i) != Affine(0)]
        seen, out = set(), []
        for start in cols:
            if start in seen:
                continue
            part, stack = [start], [start]
            seen.add(start)
            while stack:
                i = stack.pop()
                for j in cols:
                    if j not in seen and self.cell(i, j) != Affine(0):
                        seen.add(j)
                        part.append(j)
                        stack.append(j)
            part.sort()
            bonds = [[self.bonds[i][j] for j in part] for i in part]
            used = {k for row in bonds for x in row for k in _A(x).terms}
            out.append(Site([self.columns[i] for i in part], bonds, symbols=self.symbols & used))
        return out

    # ---- the two operations, and merge

    def narrow(self, constraint):
        return self._like(constraints=self.constraints + [constraint])

    def narrow_types(self, i, types):
        """Replace the set of atoms of column i by a subset of it."""
        if not _atoms(types) <= self.columns[i].atoms:
            raise ValueError("narrowing a type means taking a subset of it")
        cols = list(self.columns)
        cols[i] = Column(types, cols[i].count)
        return self._like(columns=cols)

    def merge(self, i, j):
        """Forget the difference between columns i and j. The merged column stays at the place of i."""
        if i == j:
            raise ValueError("a column cannot be merged with itself")
        n = len(self.columns)
        keep = [k for k in range(n) if k != j]
        a, b = self.columns[i], self.columns[j]
        types = a.atoms | b.atoms
        new_cols = []
        for k in keep:
            if k == i:
                new_cols.append(Column(types, _plain(self.count(i) + self.count(j))))
            else:
                new_cols.append(self.columns[k])
        m = []
        for r in keep:
            row = []
            for c in keep:
                if r == i and c == i:
                    v = self.cell(i, i) + self.cell(j, j) + self.cell(i, j)
                elif r == i:
                    v = self.cell(i, c) + self.cell(j, c)
                elif c == i:
                    v = self.cell(r, i) + self.cell(r, j)
                else:
                    v = self.cell(r, c)
                row.append(_plain(v))
            m.append(row)
        # what was written of i or of j alone cannot be said of the merged column and is forgotten
        # (merging is a loss of knowledge); the other mentions are renumbered
        cons = []
        for c in self.constraints:
            cols_of = [int(k.split("@")[1]) for k in c.terms if "@" in k]
            if i in cols_of or j in cols_of:
                continue
            terms = {}
            for k, v in c.terms.items():
                if "@" in k:
                    q = k.split("@")
                    q[1] = str(int(q[1]) - (1 if int(q[1]) > j else 0))
                    k = "@".join(q)
                terms[k] = v
            cons.append(Constraint(terms, c.rel, c.value, c.because))
        return self._like(columns=new_cols, bonds=m, constraints=cons)

    def by_type(self):
        """Merge the columns of one type: one column per type."""
        s = self
        while True:
            keys = [c.type_key() for c in s.columns]
            pair = next(((i, j) for i in range(len(keys)) for j in range(i + 1, len(keys))
                         if keys[i] == keys[j]), None)
            if pair is None:
                return s
            s = s.merge(*pair)

    def split(self, i, part, with_others, inside_part=0, part_with_rest=0, rest_types=None,
              new_parameters=None):
        """Take the column `part` out of column i. `with_others[y]` is the total of bonds of the part
        with column y; `inside_part` the bonds inside the part; `part_with_rest` the bonds between the
        part and what remains of column i. The part is appended as the last column."""
        n = len(self.columns)
        cols = list(self.columns)
        cols[i] = Column(cols[i].types if rest_types is None else rest_types,
                         _plain(self.count(i) - _A(part.count)))
        cols.append(part)
        m = [[self.bonds[r][c] for c in range(n)] + [0] for r in range(n)] + [[0] * (n + 1)]
        for y in range(n):
            if y == i:
                continue
            w = _A(with_others.get(y, 0))
            m[i][y] = m[y][i] = _plain(self.cell(i, y) - w)
            m[n][y] = m[y][n] = _plain(w)
        m[i][i] = _plain(self.cell(i, i) - _A(inside_part) - _A(part_with_rest))
        m[n][n] = _plain(_A(inside_part))
        m[i][n] = m[n][i] = _plain(_A(part_with_rest))
        params = dict(self.parameters)
        params.update(new_parameters or {})
        # what the table says of column i is now the sum over the remainder and the part
        cons = []
        for c in self.constraints:
            terms = dict(c.terms)
            for k, v in c.terms.items():
                q = k.split("@")
                if len(q) > 1 and int(q[1]) == i:
                    q[1] = str(n)
                    terms["@".join(q)] = v
            cons.append(Constraint(terms, c.rel, c.value, c.because))
        return self._like(columns=cols, bonds=m, parameters=params, constraints=cons)

    # ---- what follows from an exact record

    def elements(self):
        """Atoms by number of protons. Needs exact counts and one element per column."""
        out = {}
        for i, col in enumerate(self.columns):
            c = self.count(i)
            if not c.is_number():
                raise ValueError(f"column {i}: the count is not known exactly")
            if c.const == 0:
                continue
            ps = col.protons()
            if len(ps) != 1:
                raise ValueError(f"column {i}: the record does not say how many atoms of each element it holds")
            p = next(iter(ps))
            out[p] = out.get(p, 0) + int(round(c.const))
        return out

    def mass_number_bounds(self):
        lo = hi = 0
        for i, col in enumerate(self.columns):
            c = self.count(i)
            if not c.is_number():
                raise NotImplementedError("mass number of a column whose count is not known exactly")
            if c.const == 0:
                continue
            lo += int(round(c.const)) * min(p + n for p, n in col.atoms)
            hi += int(round(c.const)) * max(p + n for p, n in col.atoms)
        return (lo, hi)

    def proton_number_bounds(self):
        lo = hi = 0
        for i, col in enumerate(self.columns):
            c = self.count(i)
            if not c.is_number():
                raise NotImplementedError("protons of a column whose count is not known exactly")
            if c.const == 0:
                continue
            lo += int(round(c.const)) * min(col.protons())
            hi += int(round(c.const)) * max(col.protons())
        return (lo, hi)

    def element_count_bounds(self, i, protons):
        """How many atoms of the given element column i holds: least and greatest."""
        return self.bounds(Affine(0, {f"n@{i}@{int(protons)}": 1}))

    def possible_elements(self, i):
        """The proton numbers that column i can have, given everything else."""
        col = self.columns[i]
        out = []
        for p in sorted(col.protons()):
            if self.narrow_types(i, {x for x in col.atoms if x[0] == p}).is_possible():
                out.append(p)
        return out

    # ---- sameness up to renumbering (exact records only)

    def _view(self, smap=None):
        if not self.is_exact():
            raise ValueError("only a site without parameters can be compared up to renumbering")
        keep = [i for i in range(len(self.columns)) if self.count(i).const != 0]
        labels = [(self.columns[i].type_key(), self.count(i).const) for i in keep]
        cell = (lambda i, j: self.cell(i, j)) if not smap else (lambda i, j: self.cell(i, j).replace(smap))
        mat = [[cell(i, j).key() for j in keep] for i in keep]
        return labels, mat

    def _symbol_maps(self, other):
        """Ways to read this record's formal symbols as the other's: a matching of the symbols, each
        taken as it is or as its complement (t or 1 - t)."""
        a, b = sorted(self.symbols & self._letters()), sorted(other.symbols & other._letters())
        if len(a) != len(b):
            return
        for perm in itertools.permutations(b):
            for flips in itertools.product((False, True), repeat=len(a)):
                yield {s: (Affine(1, {t: -1}) if f else Affine(0, {t: 1})) for s, t, f in zip(a, perm, flips)}

    def _self_maps(self):
        """Renumberings of the columns that leave the record unchanged, up to a reading of the symbols."""
        lb, mb = self._view()
        found = set()
        for smap in self._symbol_maps(self):
            la, ma = self._view(smap)
            n = len(la)
            col = _refine(la + lb, [ma[i] + [_ZERO] * n for i in range(n)] + [[_ZERO] * n + mb[i] for i in range(n)])
            ca, cb = col[:n], col[n:]
            if sorted(ca) == sorted(cb):
                found.update(_maps(la, ma, lb, mb, ca, cb))
        return found

    def classes(self):
        if not (self.symbols & self._letters()):
            labels, mat = self._view()
            return len(set(_refine(labels, mat)))
        maps = self._self_maps()
        n = len(self._view()[0])
        root = list(range(n))

        def find(x):
            while root[x] != x:
                x = root[x]
            return x
        for m in maps:
            for i, j in enumerate(m):
                root[find(i)] = find(j)
        return len({find(i) for i in range(n)})

    def renamings(self):
        return len(self._self_maps())

    def same_as(self, other):
        lb, mb = other._view()
        for smap in self._symbol_maps(other):
            la, ma = self._view(smap)
            if len(la) != len(lb):
                return False
            n = len(la)
            col = _refine(la + lb, [ma[i] + [_ZERO] * n for i in range(n)] + [[_ZERO] * n + mb[i] for i in range(n)])
            ca, cb = col[:n], col[n:]
            if sorted(ca) == sorted(cb) and next(_maps(la, ma, lb, mb, ca, cb), None) is not None:
                return True
        return False

    # ---- all whole-number points

    def solutions(self, up_to_renaming=True, limit=100000):
        """Every exact site the record admits, when all parameters are whole and bounded."""
        names = sorted(self.parameters)
        for k in names:
            q = self.parameters[k]
            if not (q.is_list_of_points() or q.name == "NATURALS"):
                raise ValueError(f"parameter {k} does not range over separate points: the admissible set is not a list")
        found, reps = [], []

        def go(t, fixed):
            if len(found) >= limit:
                return
            extra = [(Affine(-v, {k: 1}), "==") for k, v in fixed.items()]
            if t == len(names):
                found.append(dict(fixed))
                return
            k = names[t]
            lo = self._solve(Affine(0, {k: 1}), extra)
            if lo is None:
                return
            hi = -self._solve(Affine(0, {k: -1}), extra)
            if lo == -INF or hi == INF:
                raise ValueError(f"parameter {k} is not bounded")
            q = self.parameters[k]
            cand = range(int(round(lo)), int(round(hi)) + 1) if q.intervals is None else \
                [_clean(a) for a, _ in q.intervals if lo - TOL <= a <= hi + TOL]
            for v in cand:
                fixed[k] = v
                if abs(v - lo) <= TOL or abs(v - hi) <= TOL or \
                        self._solve(Affine(0), extra + [(Affine(-v, {k: 1}), "==")]) is not None:
                    go(t + 1, fixed)
                del fixed[k]

        if self.problems():
            return []
        go(0, {})
        sites = []
        for vals in found:
            s = self.at(**vals)
            if s.problems():
                continue          # not one molecule
            if up_to_renaming:
                if any(s.same_as(r) for r in reps):
                    continue
                reps.append(s)
            sites.append(s)
        return sites


# ---------------------------------------------------------------- helpers

def _clean(x):
    if x in (INF, -INF):
        return x
    r = round(x)
    return int(r) if abs(x - r) < 1e-6 else round(x, 9)


_ZERO = Affine(0).key()


def _refine(labels, mat):
    """Colour refinement: columns get the same colour while nothing written about them differs."""
    n = len(labels)
    ids = {}
    col = [ids.setdefault(l, len(ids)) for l in labels]
    while True:
        sig = []
        for i in range(n):
            neigh = sorted((mat[i][j], col[j]) for j in range(n) if j != i and mat[i][j] != _ZERO)
            sig.append((col[i], mat[i][i], tuple(neigh)))
        ids = {}
        new = [ids.setdefault(x, len(ids)) for x in sig]
        if len(set(new)) == len(set(col)):
            return new
        col = new


def _maps(la, ma, lb, mb, ca, cb):
    """Every renumbering that carries record a onto record b, as a tuple: column i goes to tuple[i]."""
    n = len(la)
    order = sorted(range(n), key=lambda i: (sum(1 for x in ca if x == ca[i]), -sum(1 for v in ma[i] if v != _ZERO)))
    image, used = {}, set()

    def go(t):
        if t == n:
            yield tuple(image[i] for i in range(n))
            return
        i = order[t]
        for j in range(n):
            if j in used or cb[j] != ca[i] or la[i] != lb[j] or ma[i][i] != mb[j][j]:
                continue
            if all(ma[i][k] == mb[j][image[k]] for k in image):
                image[i] = j
                used.add(j)
                yield from go(t + 1)
                del image[i]
                used.discard(j)

    yield from go(0)
