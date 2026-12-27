# Cell 235 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

from scipy.optimize import linprog
from fractions import Fraction
import math, pathlib, pandas as pd, numpy as np
SC = 10000
def rnd(x, up): return Fraction(math.ceil(x * SC) if up else math.floor(x * SC), SC)
def setup(ci):
    c = allc[ci]; b = best[ci]; rids = [i for i, _ in c]; w = [s for _, s in c]
    ms = [D[D.row_id.isin(rows) & (D.rid == i)] for i, rows in zip(rids, b["rows"])]
    sp = sorted({s for i in rids for s, _ in keys[i]}); S = [[dict(keys[i]).get(s, Fraction(0)) for i in rids] for s in sp]
    return rids, w, ms, sp, S
def refusal(ci, f):
    """Bounds on -ln K' widened by f and rounded OUTWARD; a loop and a composition at which it runs for all constants within them."""
    rids, w, ms, sp, S = setup(ci); lf = math.log(f)
    lo = [rnd(-m.lnK.max() - lf, False) for m in ms]; hi = [rnd(-m.lnK.min() + lf, True) for m in ms]
    tot_hi = sum((hi[j] if w[j] > 0 else lo[j]) * w[j] for j in range(len(w))); tot_lo = sum((lo[j] if w[j] > 0 else hi[j]) * w[j] for j in range(len(w)))
    if tot_hi < 0: v = list(w)
    elif tot_lo > 0: v = [-x for x in w]
    else: return None
    ns, nr = len(sp), len(rids); assert all(sum(S[r][j] * v[j] for j in range(nr)) == 0 for r in range(ns))
    A = []; ub = []
    for j in range(nr):
        col = [float(S[r][j]) for r in range(ns)]
        if v[j] > 0: A.append(col + [1.0]); ub.append(-float(hi[j]))
        else: A.append([-x for x in col] + [1.0]); ub.append(float(lo[j]))
    res = linprog([0.0] * ns + [-1.0], A_ub=A, b_ub=ub, bounds=[(-200, 200)] * ns + [(0, 50)], method="highs")
    if res.status != 0 or res.x[-1] <= 1e-6: return None
    a = [Fraction(x).limit_denominator(10000) for x in res.x[:ns]]
    for j in range(nr):
        d = sum(S[r][j] * a[r] for r in range(ns))
        if not ((hi[j] + d < 0) if v[j] > 0 else (lo[j] + d > 0)): return None
    return dict(v=v, lo=lo, hi=hi, a=a)
def witness(ci, f):
    """Bounds widened by f and rounded INWARD; exact species values whose reaction values lie within them."""
    rids, w, ms, sp, S = setup(ci); lf = math.log(f); ns, nr = len(sp), len(rids)
    lo = [rnd(-m.lnK.max() - lf, True) for m in ms]; hi = [rnd(-m.lnK.min() + lf, False) for m in ms]
    if any(l > h for l, h in zip(lo, hi)): return None
    A = []; ub = []
    for j in range(nr):
        col = [float(S[r][j]) for r in range(ns)]
        A.append(col + [1.0]); ub.append(float(hi[j])); A.append([-x for x in col] + [1.0]); ub.append(-float(lo[j]))
    res = linprog([0.0] * ns + [-1.0], A_ub=A, b_ub=ub, bounds=[(-50, 50)] * ns + [(0, 50)], method="highs")
    if res.status != 0 or res.x[-1] <= 0: return None
    x = [Fraction(z).limit_denominator(10000) for z in res.x[:ns]]
    for j in range(nr):
        val = sum(S[r][j] * x[r] for r in range(ns))
        if not (lo[j] <= val <= hi[j]): return None
    return dict(lo=lo, hi=hi, x=x)
fr = lambda q: (str(q.numerator) if q.denominator == 1 else f"{q.numerator} / {q.denominator}")
HEAD = '''module

public import BioCore.Laws.DataLoop

/-!
# Cycles of published equilibrium constants: the error that each cycle requires (generated)

Generated from the table `tecrdb.csv` of the Zenodo record 10.5281/zenodo.25105599 (training data of
equilibrator-estimator 0.1.0b3; SHA-256 of `training-data.zip`
`03865ebdfc39a457ccfcee6954e710819c7c49e70fd97fe5fb483373453b0d8c`); do not edit by hand.

Rule. Records with an apparent equilibrium constant, a pH and a temperature are used. A reaction and its
reverse count as one reaction; each is written in one fixed direction, and the constant of a record written
the other way round is inverted. A cycle is a set of three or four different reactions that sum to zero
with coefficients +1 or -1 and has no smaller cycle inside it. A condition is the temperature and pH of a
record of the cycle; the records of each reaction within 2.5 K and 0.15 pH units of it (limits included)
are its matched records. Among the conditions at which every reaction has a matched record, the one at
which the constants come closest to closing is used: the choice most favourable to the data. Where several
conditions give the same smallest gap, the first by temperature and then by pH is used.

The range of a reaction runs from the smallest to the largest `-ln K'` of its matched records. Around a
cycle the constants must multiply to one. Where the ranges of a cycle of `n` reactions miss this by a factor
`g`, the cycle closes only if some constant lies outside its range by a factor of at least `g^(1/n)`. No
tolerance is chosen: each namespace brackets this number of its own cycle between two checked statements.

- `refused`: no values of the species give constants within the ranges widened by the lower factor of the
  heading (bounds `lo`, `hi`, rounded outward to `1e-4`, so the statement covers slightly more than the
  factor). It follows from `loop_closed` (conservation: the loop changes no amount) and `loop_runs`
  (direction: at the composition `mix` every reaction of the loop runs down its Gibbs energy, for all
  constants within the bounds).
- `consistent`: values of the species exist that give constants within the ranges widened by the upper
  factor of the heading (bounds `loW`, `hiW`, rounded inward to `1e-4`, so the statement needs slightly less
  than the factor).

In each namespace `stoich` holds the reactions (rows: species in the order listed) and `loop` the cycle.
-/

@[expose] public section

namespace BioCoreTest.TecrdbLoops

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction
'''
L = HEAD.split("\n"); table = []
TT["n"] = [len(allc[c]) for c in TT.cycle]; TT["fstar"] = TT.closure_gap ** (1 / TT.n)
for _, row in TT[TT.closure_gap > 1].sort_values("fstar", ascending=False).iterrows():
    ci = int(row.cycle); fs = float(row.fstar); rids, w, ms, sp, S = setup(ci); ns, nr = len(sp), len(rids); be = best[ci]
    flo = Fraction(math.floor(fs * 100), 100)
    while True:
        R = refusal(ci, float(flo))
        if R is not None: break
        flo -= Fraction(1, 100); assert flo >= 1, ci
    fhi = Fraction(math.floor(fs * 100) + 1, 100)
    while True:
        W = witness(ci, float(fhi))
        if W is not None: break
        fhi += Fraction(1, 100)
    assert float(flo) < fs < float(fhi)
    L += [f'/-! ## Cycle {ci}: {be["T"]:g} K, pH {be["pH"]:g}; the ranges miss closure by a factor {row.closure_gap:.4g}; refused at a factor {float(flo):.2f} per constant, consistent at {float(fhi):.2f}.', '', 'Species (rows): ' + ", ".join(sp) + '.', 'Reactions (columns) and matched records:']
    nrec = 0
    for j, (i, m) in enumerate(zip(rids, ms)):
        eq = " + ".join((f"{-c} " if -c != 1 else "") + s for s, c in keys[i] if c < 0) + " = " + " + ".join((f"{c} " if c != 1 else "") + s for s, c in keys[i] if c > 0)
        L.append(f'- {j}: {eq}  ({m.enzyme_name.iloc[0]})')
        for _, r in m.sort_values("row_id").iterrows():
            L.append(f'    {r.row_id}, {r.reference}, K\' = {r.K_prime:g}' + (' (record written in the reverse direction)' if r.sgn == -1 else '') + f', T = {r.temperature:g} K, pH = {r.p_h:g}'); nrec += 1
    L += ['-/', '', f'namespace Cycle{ci}', '', f'def stoich : Matrix (Fin {ns}) (Fin {nr}) ℝ :=', '  !![' + "; ".join(", ".join(fr(x) for x in row_) for row_ in S) + ']', '',
          f'def loop : Fin {nr} → ℝ := ![' + ", ".join(str(x) for x in R["v"]) + ']', '',
          f'noncomputable def lo : Fin {nr} → ℝ := ![' + ", ".join(fr(x) for x in R["lo"]) + ']', '', f'noncomputable def hi : Fin {nr} → ℝ := ![' + ", ".join(fr(x) for x in R["hi"]) + ']', '',
          f'noncomputable def mix : Fin {ns} → ℝ :=', '  ![' + ", ".join(fr(x) for x in R["a"]) + ']', '',
          'theorem loop_closed : stoich *ᵥ loop = 0 := by', '  funext i', '  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]', '',
          'theorem loop_ne_zero : loop ≠ 0 := fun h => by', '  have := congrFun h 0', '  norm_num [loop] at this', '',
          f'theorem loop_runs (g : Fin {nr} → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :', '    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by', '  intro j _', '  have h := hg j', '  fin_cases j <;>',
          '    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]', '',
          f'/-- No values of the species give constants within a factor {float(flo):.2f} of the ranges of the matched records. -/',
          'theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=', '  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs', '',
          f'noncomputable def loW : Fin {nr} → ℝ := ![' + ", ".join(fr(x) for x in W["lo"]) + ']', '', f'noncomputable def hiW : Fin {nr} → ℝ := ![' + ", ".join(fr(x) for x in W["hi"]) + ']', '',
          f'/-- Values of the species exist that give constants within a factor {float(fhi):.2f} of the ranges. -/',
          'theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by', '  refine ⟨![' + ", ".join(fr(x) for x in W["x"]) + '], fun j => ?_⟩', '  fin_cases j <;>',
          '    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]', '', f'end Cycle{ci}', '']
    table.append(dict(cycle=ci, reactions=nr, enzymes=row.enzymes, T=be["T"], pH=be["pH"], conditions_tried=int(row.conditions), records=nrec,
                      sources="; ".join(sorted(set(r for m in ms for r in m.reference))), closure_gap=row.closure_gap, required_error_factor=fs,
                      refused_at=float(flo), consistent_at=float(fhi), reactions_text=" || ".join(m.description.iloc[0] for m in ms)))
L += ['end BioCoreTest.TecrdbLoops', '']
pathlib.Path("TecrdbLoops.lean").write_text("\n".join(L)); TB = pd.DataFrame(table); TB.to_csv("tecrdb_cycles_required_error.csv", index=False)
ALL = TT[["cycle", "n", "T", "pH", "conditions", "closure_gap", "fstar", "enzymes"]].rename(columns={"n": "reactions", "fstar": "required_error_factor"}).sort_values("required_error_factor", ascending=False)
ALL.to_csv("tecrdb_cycles_all_matched.csv", index=False)
print(TB[["cycle", "reactions", "T", "pH", "records", "closure_gap", "required_error_factor", "refused_at", "consistent_at"]].to_string(float_format=lambda v: f"{v:.5g}"))
print("cycles:", len(TT), "| with a gap:", len(TB), "| closing within the ranges:", int((TT.closure_gap <= 1).sum()))
print("width of bracket (consistent_at - refused_at):", sorted(set(round(a - b, 2) for a, b in zip(TB.consistent_at, TB.refused_at))))
for th in (1.25, 1.5, 2, 3): print("required factor above", th, ":", int((TB.required_error_factor > th).sum()))
print("ten^0.15 =", round(10 ** 0.15, 4), "| cycles with required factor above it:", int((TB.required_error_factor > 10 ** 0.15).sum()))

