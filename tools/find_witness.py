#!/usr/bin/env python3
"""Find a witness or a certificate for a question about a reaction network and print it as Lean text.

    python3 tools/find_witness.py INPUT.json [INPUT.json ...] -o OUTPUT.lean [--namespace NAME]

The tool is not trusted. It searches (floating-point linear programming where a search is needed), turns
the answer into exact fractions, checks every equality and inequality in exact arithmetic, and prints
definitions and theorems. The Lean kernel accepts or rejects what it printed. See docs/witnesses.md.

Questions (field "kind" of an entry of "questions"):

  direction    a sign pattern of the rates ("pattern": 1, -1 or 0 per reaction), optionally with bounds on
               the chemical potentials ("potential_bounds": {"lo": [...], "hi": [...]} per species).
               Prints potentials that admit the pattern, or a loop that refuses it for every potential, or,
               with bounds, a certificate that refuses it for every potential within the bounds.
  values       bounds "lo", "hi" on a value of each reaction (for instance -ln K').
               Prints species values that give reaction values within the bounds, or a loop and a
               composition at which the loop runs for all values within the bounds.
  net_change   a change of amounts ("change": {species: amount}).
               Prints extents of the listed reactions that produce it, or a conserved weight that it changes.

Numbers are integers or fractions written as text ("3/2"). Decimal text ("0.25") is read exactly.
Floating-point numbers in the input are refused: write them as text.
"""
import argparse, json, re, sys
from fractions import Fraction
from math import lcm

import numpy as np
from scipy.optimize import linprog

EPS = 1e-9
LADDER = (1, 2, 4, 10, 100, 1000, 10**4, 10**6, 10**9)


class Failure(Exception):
    """The search or an exact check failed; nothing is printed for the question."""


# ---------------------------------------------------------------- exact arithmetic

def frac(x, where):
    if isinstance(x, bool) or isinstance(x, float):
        raise Failure(f"{where}: write numbers as integers or as text such as \"3/2\", not as {x!r}")
    if isinstance(x, int):
        return Fraction(x)
    if isinstance(x, str):
        try:
            return Fraction(x.replace(" ", ""))
        except (ValueError, ZeroDivisionError):
            pass
    raise Failure(f"{where}: cannot read {x!r} as a number")


def solve_exact(M, ncol, free=None):
    """Gauss-Jordan over the rationals for M = [A | b]. Returns one solution, with the free variables set to
    `free` (default 0), or None if there is none. After `solve_exact` of paper/code/gemcheck.py."""
    M = [row[:] for row in M]
    piv = []
    r = 0
    for c in range(ncol):
        if r == len(M):
            break
        p = next((i for i in range(r, len(M)) if M[i][c] != 0), None)
        if p is None:
            continue
        M[r], M[p] = M[p], M[r]
        pv = M[r][c]
        M[r] = [a / pv for a in M[r]]
        for i in range(len(M)):
            if i != r and M[i][c] != 0:
                f = M[i][c]
                M[i] = [a - f * b for a, b in zip(M[i], M[r])]
        piv.append(c)
        r += 1
    if any(all(a == 0 for a in row[:ncol]) and row[ncol] != 0 for row in M):
        return None
    x = [Fraction(0)] * ncol if free is None else list(free)
    fr = [c for c in range(ncol) if c not in piv]
    for i, c in enumerate(piv):
        x[c] = M[i][ncol] - sum(M[i][k] * x[k] for k in fr)
    return x


def null_basis(A, ncol):
    """A basis of {x : A x = 0} over the rationals (A as a list of rows)."""
    M = [row[:] for row in A]
    piv = []
    r = 0
    for c in range(ncol):
        if r == len(M):
            break
        p = next((i for i in range(r, len(M)) if M[i][c] != 0), None)
        if p is None:
            continue
        M[r], M[p] = M[p], M[r]
        pv = M[r][c]
        M[r] = [a / pv for a in M[r]]
        for i in range(len(M)):
            if i != r and M[i][c] != 0:
                f = M[i][c]
                M[i] = [a - f * b for a, b in zip(M[i], M[r])]
        piv.append(c)
        r += 1
    out = []
    for fcol in (c for c in range(ncol) if c not in piv):
        x = [Fraction(0)] * ncol
        x[fcol] = Fraction(1)
        for i, c in enumerate(piv):
            x[c] = -M[i][fcol]
        out.append(x)
    return out


def to_integers(x):
    """The same direction with whole-number entries."""
    d = 1
    for a in x:
        d = lcm(d, a.denominator)
    return [a * d for a in x]


def ladder(xs, check):
    """The simplest fractions near the floating-point values `xs` that pass the exact `check`."""
    for den in LADDER:
        cand = [Fraction(float(x)).limit_denominator(den) for x in xs]
        if check(cand):
            return cand
    return None


def dot(a, b):
    return sum((x * y for x, y in zip(a, b)), Fraction(0))


class Net:
    def __init__(self, d, path):
        self.name = ident(d.get("name"), f"{path}: name")
        self.source = d.get("source", "")
        self.species = list(d["species"])
        if len(set(self.species)) != len(self.species):
            raise Failure(f"{path}: a species is listed twice")
        self.reactions = d["reactions"]
        self.m, self.n = len(self.species), len(self.reactions)
        if self.m == 0 or self.n == 0:
            raise Failure(f"{path}: the network needs at least one species and one reaction")
        idx = {s: i for i, s in enumerate(self.species)}
        self.S = [[Fraction(0)] * self.n for _ in range(self.m)]
        for j, r in enumerate(self.reactions):
            for s, c in r["stoich"].items():
                if s not in idx:
                    raise Failure(f"{path}: reaction {j} names the unlisted species {s!r}")
                self.S[idx[s]][j] = frac(c, f"{path}: reaction {j}, {s}")
        self.idx = idx
        self.Sf = np.array([[float(a) for a in row] for row in self.S])
        self.questions = d["questions"]

    def col(self, j):
        return [self.S[i][j] for i in range(self.m)]

    def S_x(self, x):          # S *ᵥ x, per species
        return [dot(self.S[i], x) for i in range(self.m)]

    def St_y(self, y):         # Sᵀ *ᵥ y, per reaction
        return [dot(self.col(j), y) for j in range(self.n)]


def ident(s, where):
    if not isinstance(s, str) or not re.fullmatch(r"[A-Z][A-Za-z0-9]*", s):
        raise Failure(f"{where}: a name must start with a capital letter and hold only letters and digits, got {s!r}")
    return s


def vector(xs, k, where):
    if not isinstance(xs, list) or len(xs) != k:
        raise Failure(f"{where}: expected a list of {k} numbers")
    return [frac(x, where) for x in xs]


# ---------------------------------------------------------------- Lean text

def q(x):
    if x.denominator == 1:
        return str(x.numerator)
    return f"{x.numerator} / {x.denominator}"


def vec(xs):
    return "![" + ", ".join(q(x) for x in xs) + "]"


def defvec(name, k, xs, doc):
    return [f"/-- {doc} -/", f"noncomputable def {name} : Fin {k} → ℝ := {vec(xs)}", ""]


SUMS = "mulVec, dotProduct, Fin.sum_univ_succ"


def loop_lemmas(net, x, against=None):
    """`loop`, `loop_closed`, `loop_ne_zero`; with `against`, also `loop_signs` (the loop follows the pattern)."""
    k = next(j for j in range(net.n) if x[j] != 0)
    L = defvec("loop", net.n, x, "A combination of the reactions that changes no amount.")
    L += ["theorem loop_closed : stoich *ᵥ loop = 0 := by", "  funext i",
          f"  fin_cases i <;> norm_num [stoich, loop, {SUMS}]", "",
          "theorem loop_ne_zero : loop ≠ 0 := fun h => by", f"  have := congrFun h {k}",
          "  norm_num [loop] at this", ""]
    if against is not None:
        L += [f"theorem loop_signs : ∀ j, Real.sign (loop j) = Real.sign ({against} j) ∨ Real.sign (loop j) = 0 := by",
              "  intro j",
              f"  fin_cases j <;> simp [loop, {against}]", ""]
    return L


# ---------------------------------------------------------------- direction

def direction(net, qu, where):
    v = vector(qu.get("pattern"), net.n, f"{where}: pattern")
    if any(a not in (-1, 0, 1) for a in v):
        raise Failure(f"{where}: pattern entries are 1, -1 or 0")
    if all(a == 0 for a in v):
        raise Failure(f"{where}: the pattern has no active reaction")
    box = qu.get("potential_bounds")
    lo = hi = None
    if box is not None:
        lo = vector(box.get("lo"), net.m, f"{where}: potential_bounds lo")
        hi = vector(box.get("hi"), net.m, f"{where}: potential_bounds hi")
        if any(a > b for a, b in zip(lo, hi)):
            raise Failure(f"{where}: a lower bound of a potential exceeds its upper bound")
    act = [j for j in range(net.n) if v[j] != 0]
    L = defvec("pattern", net.n, v, "The directions asked about: 1 forward, -1 backward, 0 inactive.")
    if box is not None:
        L += defvec("boxLo", net.m, lo, "Lower bounds of the chemical potentials.")
        L += defvec("boxHi", net.m, hi, "Upper bounds of the chemical potentials.")

    def admits(mu):
        g = net.St_y(mu)
        return all(v[j] * g[j] < 0 for j in act) and (box is None or all(lo[i] <= mu[i] <= hi[i] for i in range(net.m)))

    # potentials: maximise the margin t with v_j * (Sᵀ μ)_j + t ≤ 0 for the active reactions
    A = [[float(v[j]) * net.Sf[i, j] for i in range(net.m)] + [1.0] for j in act]
    bounds = ([(-1000.0, 1000.0)] * net.m if box is None else [(float(a), float(b)) for a, b in zip(lo, hi)]) + [(0.0, 1.0 if box is None else 1e6)]
    res = linprog([0.0] * net.m + [-1.0], A_ub=A, b_ub=[0.0] * len(act), bounds=bounds, method="highs")
    if res.status == 0 and res.x[-1] > EPS:
        mu = ladder(res.x[:net.m], admits)
        if mu is not None:
            L += defvec("potentials", net.m, mu, "Chemical potentials for which every active reaction runs down its Gibbs energy.")
            L += ["/-- **Admitted.** Law S allows the pattern for these potentials. -/",
                  "theorem admitted : Admissible stoich potentials pattern := by", "  rw [admissible_iff]", "  intro j hj",
                  "  fin_cases j"] + [("  · exact absurd (by simp [pattern]) hj" if v[j] == 0 else
                                       f"  · norm_num [stoich, potentials, pattern, {SUMS}]") for j in range(net.n)] + [""]
            if box is not None:
                L += ["/-- **Admitted within the bounds.** -/",
                      f"theorem admitted_within : ∃ μ : Fin {net.m} → ℝ, (∀ i, boxLo i ≤ μ i ∧ μ i ≤ boxHi i) ∧ Admissible stoich μ pattern :=",
                      "  ⟨potentials, fun i => by fin_cases i <;> norm_num [boxLo, boxHi, potentials], admitted⟩", ""]
            return ("admitted within the bounds" if box is not None else "admitted"), L

    # a loop that follows the pattern refuses it for every potential, with or without bounds
    x = pattern_loop(net, v)
    if x is not None:
        L += loop_lemmas(net, x, against="pattern")
        L += ["/-- **Refused.** The active reactions contain a loop, so no chemical potentials allow the pattern. -/",
              f"theorem refused (μ : Fin {net.m} → ℝ) : ¬ Admissible stoich μ pattern :=",
              "  not_admissible_of_loop loop_ne_zero loop_closed loop_signs μ", ""]
        return "refused by a loop", L
    if box is None:
        raise Failure(f"{where}: found neither potentials nor a loop; the search failed (this is not a verdict)")

    # with bounds: w, a, b with S w + a - b = 0, a, b ≥ 0, w along the pattern, a·hi - b·lo < 0
    nv = net.n + 2 * net.m
    Aeq = np.zeros((net.m + 1, nv))
    Aeq[:net.m, :net.n] = net.Sf
    for i in range(net.m):
        Aeq[i, net.n + i] = 1.0
        Aeq[i, net.n + net.m + i] = -1.0
    for j in range(net.n):
        Aeq[net.m, j] = float(v[j])
    cost = [0.0] * net.n + [float(a) for a in hi] + [-float(a) for a in lo]
    bounds = [((0.0, 1000.0) if v[j] > 0 else (-1000.0, 0.0) if v[j] < 0 else (0.0, 0.0)) for j in range(net.n)] + [(0.0, None)] * (2 * net.m)
    res = linprog(cost, A_eq=Aeq, b_eq=[0.0] * net.m + [1.0], bounds=bounds, method="highs")
    if res.status != 0 or res.fun >= -EPS:
        raise Failure(f"{where}: found neither potentials within the bounds nor a certificate; the search failed (this is not a verdict)")

    def split(w):
        d = [-a for a in net.S_x(w)]
        return [max(a, Fraction(0)) for a in d], [max(-a, Fraction(0)) for a in d]

    def certifies(w):
        if any(w[j] * v[j] < 0 or (v[j] == 0 and w[j] != 0) for j in range(net.n)):
            return False
        a, b = split(w)
        return dot(a, hi) - dot(b, lo) < 0

    w = ladder(res.x[:net.n], certifies)
    if w is None:
        raise Failure(f"{where}: the certificate found in floating point did not pass the exact check")
    a, b = split(w)
    L += defvec("combination", net.n, w, "A combination of the active reactions in their active directions.")
    L += defvec("upper", net.m, a, "Weights of the upper bounds.")
    L += defvec("lower", net.m, b, "Weights of the lower bounds.")
    L += ["/-- **Refused within the bounds.** No chemical potentials within the bounds allow the pattern. -/",
          f"theorem refused_within : ¬ ∃ μ : Fin {net.m} → ℝ, (∀ i, boxLo i ≤ μ i ∧ μ i ≤ boxHi i) ∧ Admissible stoich μ pattern := by",
          "  rintro ⟨μ, hμ, hA⟩",
          "  refine not_admissible_of_boundsCertificate (w := combination) (a := upper) (b := lower) ?_ ?_ ?_ ?_ (Or.inr ?_) hμ hA",
          "  · intro i; fin_cases i <;> norm_num [upper]",
          "  · intro i; fin_cases i <;> norm_num [lower]",
          "  · intro j; fin_cases j <;> norm_num [combination, pattern]",
          "  · funext i", f"    fin_cases i <;> norm_num [stoich, combination, upper, lower, Pi.add_apply, Pi.sub_apply, vecHead, vecTail, {SUMS}]",
          f"  · norm_num [upper, lower, boxLo, boxHi, {SUMS}]", ""]
    return "refused within the bounds", L


def pattern_loop(net, v):
    """A nonzero x with S x = 0 whose entries follow the signs of v (or are zero), or None."""
    bounds = [((0.0, 1000.0) if v[j] > 0 else (-1000.0, 0.0) if v[j] < 0 else (0.0, 0.0)) for j in range(net.n)]
    Aeq = np.vstack([net.Sf, np.array([[float(a) for a in v]])])
    res = linprog([0.0] * net.n, A_eq=Aeq, b_eq=[0.0] * net.m + [1.0], bounds=bounds, method="highs")
    if res.status != 0:
        return None
    return exact_loop(net, res.x, lambda x: all(x[j] * v[j] >= 0 and (v[j] != 0 or x[j] == 0) for j in range(net.n)))


def exact_loop(net, xf, ok):
    """Exact x with S x = 0 on the support of the floating-point loop xf, normalised and checked."""
    sup = [j for j in range(net.n) if abs(xf[j]) > EPS]
    if not sup:
        return None
    sg = [Fraction(1) if xf[j] > 0 else Fraction(-1) for j in sup]
    M = [[net.S[i][j] for j in sup] + [Fraction(0)] for i in range(net.m)] + [sg + [Fraction(1)]]
    free = [Fraction(float(xf[j])).limit_denominator(10**6) for j in sup]
    xs = solve_exact(M, len(sup), free)
    if xs is None:
        return None
    x = [Fraction(0)] * net.n
    for k, j in enumerate(sup):
        x[j] = xs[k]
    x = to_integers(x)
    if all(a == 0 for a in net.S_x(x)) and any(a != 0 for a in x) and ok(x):
        return x
    return None


# ---------------------------------------------------------------- values

def values(net, qu, where):
    lo = vector(qu.get("lo"), net.n, f"{where}: lo")
    hi = vector(qu.get("hi"), net.n, f"{where}: hi")
    if any(a > b for a, b in zip(lo, hi)):
        raise Failure(f"{where}: a lower bound exceeds its upper bound")
    L = defvec("lo", net.n, lo, "Lower bounds of the reaction values.")
    L += defvec("hi", net.n, hi, "Upper bounds of the reaction values.")

    def within(f):
        g = net.St_y(f)
        return all(lo[j] <= g[j] <= hi[j] for j in range(net.n))

    # species values: maximise the margin t with lo_j + t ≤ (Sᵀ f)_j ≤ hi_j - t
    A = []
    ub = []
    for j in range(net.n):
        colf = [net.Sf[i, j] for i in range(net.m)]
        A.append(colf + [1.0]); ub.append(float(hi[j]))
        A.append([-a for a in colf] + [1.0]); ub.append(-float(lo[j]))
    res = linprog([0.0] * net.m + [-1.0], A_ub=A, b_ub=ub, bounds=[(-1000.0, 1000.0)] * net.m + [(0.0, 1000.0)], method="highs")
    if res.status == 0:
        f = ladder(res.x[:net.m], within)
        if f is None:
            # bounds that leave no room: solve the tight ones exactly, the other species near the LP answer
            g = net.Sf.T @ res.x[:net.m]
            tight = [(j, lo[j]) for j in range(net.n) if abs(g[j] - float(lo[j])) < 1e-7] + \
                    [(j, hi[j]) for j in range(net.n) if abs(g[j] - float(hi[j])) < 1e-7 and hi[j] != lo[j]]
            free = [Fraction(float(a)).limit_denominator(1000) for a in res.x[:net.m]]
            cand = solve_exact([net.col(j) + [val] for j, val in tight], net.m, free) if tight else None
            f = cand if cand is not None and within(cand) else None
        if f is not None:
            L += defvec("speciesValues", net.m, f, "Values of the species whose differences along the reactions lie within the bounds.")
            L += ["/-- **Consistent.** Some values of the species give reaction values within all the bounds. -/",
                  "theorem consistent : FromSpeciesValuesWithin stoich lo hi := by", "  refine ⟨speciesValues, fun j => ?_⟩",
                  f"  fin_cases j <;> norm_num [stoich, speciesValues, lo, hi, {SUMS}]", ""]
            return "consistent", L

    # a loop p - q with p·hi - q·lo < 0
    nn = net.n
    Aeq = np.vstack([np.hstack([net.Sf, -net.Sf]), np.ones((1, 2 * nn))])
    cost = [float(a) for a in hi] + [-float(a) for a in lo]
    res = linprog(cost, A_eq=Aeq, b_eq=[0.0] * net.m + [1.0], bounds=[(0.0, None)] * (2 * nn), method="highs")
    if res.status != 0 or res.fun >= -EPS:
        raise Failure(f"{where}: found neither species values nor a loop; the search failed (this is not a verdict)")

    def gap(x):
        return sum(x[j] * (hi[j] if x[j] > 0 else lo[j]) for j in range(nn))

    x = exact_loop(net, res.x[:nn] - res.x[nn:], lambda x: gap(x) < 0)
    if x is None:
        raise Failure(f"{where}: the loop found in floating point did not pass the exact check")
    sup = [j for j in range(nn) if x[j] != 0]

    def runs(a):
        c = net.St_y(a)
        return all((hi[j] + c[j] < 0) if x[j] > 0 else (lo[j] + c[j] > 0) for j in sup)

    # a composition at which every reaction of the loop runs: maximise the margin t
    A = []
    ub = []
    for j in sup:
        colf = [net.Sf[i, j] for i in range(net.m)]
        if x[j] > 0:
            A.append(colf + [1.0]); ub.append(-float(hi[j]))
        else:
            A.append([-a for a in colf] + [1.0]); ub.append(float(lo[j]))
    res = linprog([0.0] * net.m + [-1.0], A_ub=A, b_ub=ub, bounds=[(-10000.0, 10000.0)] * net.m + [(0.0, 1000.0)], method="highs")
    mix = ladder(res.x[:net.m], runs) if res.status == 0 and res.x[-1] > EPS else None
    if mix is None:
        raise Failure(f"{where}: found a loop but no composition at which all of it runs; the search failed (this is not a verdict)")
    L += loop_lemmas(net, x)
    L += defvec("mix", net.m, mix, "A composition (added to the species values) at which every reaction of the loop runs.")
    L += [f"theorem loop_runs (g : Fin {nn} → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :",
          "    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by", "  intro j hj", "  have h := hg j",
          "  fin_cases j"] + [("  · exact absurd (by simp [loop]) hj" if x[j] == 0 else
                               f"  · norm_num [stoich, loop, mix, lo, hi, {SUMS}] at h ⊢\n    linarith [h.1, h.2]") for j in range(nn)] + ["",
          "/-- **Refused.** No values of the species give reaction values within the bounds: the loop would run for ever. -/",
          "theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=",
          "  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs", ""]
    return "refused by a loop", L


# ---------------------------------------------------------------- net change

def net_change(net, qu, where):
    ch = qu.get("change")
    if not isinstance(ch, dict):
        raise Failure(f"{where}: \"change\" maps species to amounts")
    b = [Fraction(0)] * net.m
    for s, c in ch.items():
        if s not in net.idx:
            raise Failure(f"{where}: the change names the unlisted species {s!r}")
        b[net.idx[s]] = frac(c, f"{where}: change, {s}")
    L = defvec("change", net.m, b, "The change of amounts asked about.")
    x = solve_exact([net.S[i] + [b[i]] for i in range(net.m)], net.n)
    if x is not None:
        if net.S_x(x) != b:
            raise Failure(f"{where}: the extents did not pass the exact check")
        L += defvec("extents", net.n, x, "Extents of the listed reactions.")
        L += ["/-- **Produced.** The listed reactions with these extents give the change. -/",
              f"theorem produced : ∃ v : Fin {net.n} → ℝ, stoich *ᵥ v = change := by", "  refine ⟨extents, ?_⟩", "  funext i",
              f"  fin_cases i <;> norm_num [stoich, extents, change, {SUMS}]", ""]
        return "produced", L
    St = [net.col(j) for j in range(net.n)]
    y = next((y for y in null_basis(St, net.m) if dot(y, b) != 0), None)
    if y is None:
        raise Failure(f"{where}: no extents and no conserved weight; the exact computation is inconsistent")
    y = to_integers(y)
    if any(a != 0 for a in net.St_y(y)) or dot(y, b) == 0:
        raise Failure(f"{where}: the conserved weight did not pass the exact check")
    L += defvec("weight", net.m, y, "A weight of the species that every listed reaction conserves.")
    L += ["/-- **Forbidden.** No extents of the listed reactions give the change: it changes a conserved total. -/",
          f"theorem forbidden : ¬ ∃ v : Fin {net.n} → ℝ, stoich *ᵥ v = change :=",
          "  (not_exists_mulVec_eq_iff_exists_certificate stoich change).2", "    ⟨weight, by",
          "      funext j", "      fin_cases j <;> norm_num [stoich, weight, vecMul, dotProduct, Fin.sum_univ_succ],",
          f"     by norm_num [weight, change, {SUMS}]⟩", ""]
    return "forbidden by a conserved weight", L


KINDS = {"direction": direction, "values": values, "net_change": net_change}


# ---------------------------------------------------------------- files

def block(path):
    with open(path) as fh:
        net = Net(json.load(fh), path)
    L = [f"/-! ## {net.name}", "", f"Generated from `{path}`." + (f" {net.source}" if net.source else ""), "",
         "Species (rows): " + ", ".join(f"{i} {s}" for i, s in enumerate(net.species)) + ".", "Reactions (columns):"]
    for j, r in enumerate(net.reactions):
        L.append(f"- {j}: {r.get('name', '')}".rstrip())
    L += ["-/", "", f"namespace {net.name}", "", "/-- The stoichiometric matrix (rows: species, columns: reactions). -/",
          f"noncomputable def stoich : Matrix (Fin {net.m}) (Fin {net.n}) ℝ :=",
          "  !![" + ";\n     ".join(", ".join(q(a) for a in row) for row in net.S) + "]", ""]
    report = []
    seen = set()
    for k, qu in enumerate(net.questions):
        where = f"{path}: question {k}"
        name = ident(qu.get("name"), f"{where}: name")
        if name in seen:
            raise Failure(f"{where}: the name {name} is used twice")
        seen.add(name)
        kind = qu.get("kind")
        if kind not in KINDS:
            raise Failure(f"{where}: kind is one of {', '.join(KINDS)}")
        verdict, body = KINDS[kind](net, qu, where)
        note = qu.get("note", "")
        L += [f"/-! ### {name}: {verdict}" + (f"\n\n{note}" if note else "") + " -/", "", f"namespace {name}", ""] + body + [f"end {name}", ""]
        report.append((net.name, name, kind, verdict))
    L += [f"end {net.name}", ""]
    return L, report


HEAD = '''module

public import BioCore.Laws.DataLoop
public import BioCore.Theory.Completeness

/-!
# Witnesses and certificates found by `tools/find_witness.py` (generated)

Do not edit by hand; change the inputs or the tool and generate again:

    python3 tools/find_witness.py {inputs} -o {out} --namespace {ns}

The tool searches and is not trusted. Each verdict below is a theorem that the kernel checks from the
numbers written here. See `docs/witnesses.md`.
-/

@[expose] public section

namespace {ns}

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction BioCore.Chemistry.Stoichiometry
'''


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("inputs", nargs="+")
    ap.add_argument("-o", "--output", required=True)
    ap.add_argument("--namespace", default="Witnesses")
    a = ap.parse_args()
    L = [HEAD.format(inputs=" ".join(a.inputs), out=a.output, ns=a.namespace)]
    rows = []
    try:
        for path in a.inputs:
            b, r = block(path)
            L += b
            rows += r
    except Failure as e:
        print("no Lean text written.", e, file=sys.stderr)
        return 1
    L += [f"end {a.namespace}", ""]
    with open(a.output, "w") as fh:
        fh.write("\n".join(L))
    for net, name, kind, verdict in rows:
        print(f"{net}.{name}: {kind}: {verdict}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
