"""The meeting of sites: the level above a site record.

An interaction is the sites that meet, as they are, and one more table of pairs over their columns put
side by side: how the pairs lie after the meeting. The sites are ordinary records and are not changed.
The table is over the same columns in the same order, so every atom after the meeting is the atom at
the same position before it: atoms, isotopes and labels are conserved by construction. What exists
after the meeting is read from the table, as its connected pieces.

One rule belongs to the object: the total of pairs after the meeting is the total before (electrons are
conserved among the sites listed). A step in which a free electron enters or leaves cannot be written.

The construction is that of the bond-electron and reaction matrices of Dugundji and Ugi (B + R = E, the
starting molecules as blocks of one matrix), with the values of this notation in the cells.
"""
from . import Affine, Constraint, Site, _A, _plain

__all__ = ["Interaction", "side_by_side"]


def side_by_side(sites):
    """The tables of the sites as the blocks of one table over all their columns, with nothing between
    them: the state before the meeting. Returned as a list of rows, to be edited into the state after."""
    n = sum(len(s.columns) for s in sites)
    m = [[0] * n for _ in range(n)]
    off = 0
    for s in sites:
        k = len(s.columns)
        for i in range(k):
            for j in range(k):
                m[off + i][off + j] = s.bonds[i][j]
        off += k
    return m


class Interaction:
    def __init__(self, sites, after, parameters=None, constraints=None, symbols=None):
        self.sites = list(sites)
        self.after = [[_plain(x) for x in row] for row in after]
        self.parameters = dict(parameters or {})       # letters that appear only after the meeting
        self.constraints = list(constraints or [])
        self.symbols = set(symbols or ())

    # ---- the two states, over the columns of all the sites

    def _columns(self):
        return [c for s in self.sites for c in s.columns]

    def _shared(self):
        params, cons, symbols = {}, [], set(self.symbols)
        for s in self.sites:
            params.update(s.parameters)
            cons.extend(s.constraints)
            symbols |= s.symbols
        return params, cons, symbols

    @property
    def before(self):
        params, cons, symbols = self._shared()
        return Site(self._columns(), side_by_side(self.sites), params, cons, symbols, one_molecule=False)

    def _after(self):
        params, cons, symbols = self._shared()
        params.update(self.parameters)
        return Site(self._columns(), self.after, params, cons + self.constraints, symbols, one_molecule=False)

    def _pairs_gained(self):
        return _A(self._after().total_pairs()) - _A(self.before.total_pairs())

    @property
    def state(self):
        """The state after the meeting, as a record over all the columns. Where the table has
        parameters, the conservation of pairs is one of its constraints."""
        st = self._after()
        gained = self._pairs_gained()
        if set(gained.terms) & set(st.parameters):
            st = st.narrow(Constraint(dict(gained.terms), "==", -gained.const, "pairs are conserved"))
        return st

    # ---- what can be asked

    def problems(self):
        out = []
        for k, s in enumerate(self.sites):
            out.extend(f"site {k}: {p}" for p in s.problems())
        n = len(self._columns())
        if len(self.after) != n or any(len(r) != n for r in self.after):
            return out + ["the table after the meeting is not over the columns of the sites"]
        seen = {}
        for k, s in enumerate(self.sites):
            for name, the_set in s.parameters.items():
                if name in seen and seen[name] != the_set:
                    out.append(f"parameter {name} has different sets in two sites")
                seen[name] = the_set
        st = self._after()
        out.extend(st.problems())
        if not out:
            gained = self._pairs_gained()
            if not (set(gained.terms) & set(st.parameters)) and gained != Affine(0):
                out.append("the pairs after the meeting are not the pairs before")
        return out

    def is_possible(self):
        return not self.problems() and self.state.is_possible()

    def pieces(self):
        """What exists after the meeting: each connected piece as a record of its own."""
        return self.state.pieces()

    def change(self):
        """The table after the meeting less the table before."""
        b = side_by_side(self.sites)
        n = len(b)
        return [[_plain(_A(self.after[i][j]) - _A(b[i][j])) for j in range(n)] for i in range(n)]

    def knowing(self, *facts):
        """The interaction with what is known of the state after the meeting written as constraints."""
        st = self.state
        new = st.knowing(*facts).constraints[len(st.constraints):]
        return Interaction(self.sites, self.after, self.parameters, self.constraints + new, self.symbols)

    def at_symbols(self, **vals):
        """The interaction with formal symbols given values: at 0 and 1, the two ends of a contact."""
        sites = [s.at_symbols(**{k: v for k, v in vals.items() if k in s.symbols}) for s in self.sites]
        after = [[_plain(_A(x).substitute(vals)) for x in row] for row in self.after]
        cons = []
        for c in self.constraints:
            e = Affine(0, c.terms).substitute(vals)
            cons.append(Constraint(dict(e.terms), c.rel, c.value - e.const, c.because))
        return Interaction(sites, after, self.parameters, cons, self.symbols - set(vals))

    def bounds(self, expr):
        return self.state.bounds(expr)

    def cell_bounds(self, i, j):
        return self.state.cell_bounds(i, j)

    def same_as(self, other):
        """Is the state after the meeting the same, up to renumbering of the columns?"""
        return self.state.same_as(other.state)
