#!/usr/bin/env python3
"""Cycles of published equilibrium constants: enumeration, matching and required error factor.

Input: tecrdb.csv from training-data.zip of the Zenodo record 10.5281/zenodo.25105599.
Usage: python3 tecrdb_cycles.py path/to/tecrdb.csv
Rule (as in the manuscript): records with an apparent equilibrium constant, a pH and a temperature; a reaction
and its reverse count once; a cycle is a set of three or four different reactions that sum to zero with
coefficients +1 or -1 and contains no smaller cycle; a condition is the temperature and pH of a record of the
cycle; records within 2.5 K and 0.15 pH units of it (limits included) are matched; the condition with the
smallest closure gap is kept.
"""
import collections, itertools, math, re, sys
from fractions import Fraction
import numpy as np
import pandas as pd

R = pd.read_csv(sys.argv[1])
def parse(rx):
    out = collections.Counter(); lhs, rhs = rx.split("=")
    for side, sg in ((lhs, -1), (rhs, 1)):
        for term in side.split(" + "):
            term = term.strip()
            if not term: continue
            m = re.fullmatch(r"(?:(\d+(?:\.\d+)?)\s+)?(\S+)", term)
            c = Fraction(m.group(1)) if m.group(1) else Fraction(1); out[m.group(2)] += sg*c
    return {k: v for k, v in out.items() if v != 0}
D = R[R.K_prime.notna() & R.p_h.notna() & R.temperature.notna() & (R.K_prime > 0)].copy(); D["vec"] = D.reaction.map(parse)
def canon(v):
    items = tuple(sorted(v.items())); neg = tuple(sorted((k, -c) for k, c in v.items()))
    return (items, 1) if items >= neg else (neg, -1)
cs = D.vec.map(canon); D["key"] = [c[0] for c in cs]; D["sgn"] = [c[1] for c in cs]; D["lnK"] = np.log(D.K_prime)*D.sgn
keys = sorted(D.key.unique()); kid = {k: i for i, k in enumerate(keys)}; D["rid"] = D.key.map(kid); V = [dict(k) for k in keys]
print("records:", len(R), "| used:", len(D), "| reactions:", len(keys))
def vsum(parts):
    acc = collections.Counter()
    for i, c in parts:
        for s, a in V[i].items(): acc[s] += c*a
    return tuple(sorted((s, a) for s, a in acc.items() if a != 0))
single = {vsum([(i, 1)]): i for i in range(len(keys))}; cyc = set(); pairs = {}; n = len(keys)
for i in range(n):
    for j in range(i + 1, n):
        for cj in (1, -1):
            s = vsum([(i, 1), (j, cj)])
            if not s: continue
            pairs.setdefault(s, []).append((i, j, cj)); neg = tuple((a, -b) for a, b in s)
            for target, ck in ((neg, 1), (s, -1)):
                k = single.get(target)
                if k is not None and k > j: cyc.add(((i, 1), (j, cj), (k, ck)))
c4 = set()
for s, lst in pairs.items():
    neg = tuple((a, -b) for a, b in s)
    for other, sg in ((pairs.get(neg, []), 1), (lst, -1)):
        for (i, j, cj) in lst:
            for (k, l, cl) in other:
                if len({i, j, k, l}) < 4 or k <= i: continue
                c4.add(tuple(sorted([(i, 1), (j, cj), (k, sg), (l, sg*cl)])))
tri = {frozenset(x for x, _ in c) for c in cyc}
c4 = {c for c in c4 if not any(frozenset(t) in tri for t in itertools.combinations([x for x, _ in c], 3))}
def norm(c):
    c = tuple(sorted(c)); return c if c[0][1] == 1 else tuple((i, -s) for i, s in c)
allc = sorted({norm(c) for c in cyc} | {norm(c) for c in c4}); print("cycles of three:", len({norm(c) for c in cyc}), "| of four:", len({norm(c) for c in c4}))
byr = {i: g for i, g in D.groupby("rid")}; EPS = 1e-9; rows = []
for ci, c in enumerate(allc):
    recs = [byr[i] for i, _ in c]; w = [s for _, s in c]; best = None
    for T0, p0 in sorted({(float(t), float(p)) for r in recs for t, p in zip(r.temperature, r.p_h)}):
        iv = []
        for r in recs:
            m = r[(np.abs(r.temperature - T0) <= 2.5 + EPS) & (np.abs(r.p_h - p0) <= 0.15 + EPS)]
            if len(m) == 0: iv = None; break
            iv.append(m)
        if iv is None: continue
        lo = sum(s*(m.lnK.min() if s > 0 else m.lnK.max()) for s, m in zip(w, iv)); hi = sum(s*(m.lnK.max() if s > 0 else m.lnK.min()) for s, m in zip(w, iv))
        gap = 0.0 if lo <= 0 <= hi else min(abs(lo), abs(hi))
        if best is None or (gap, T0, p0) < best[:3]: best = (gap, T0, p0, iv)
    if best: rows.append(dict(cycle=ci, size=len(c), T=best[1], pH=best[2], closure_gap=math.exp(best[0]), required_error_factor=math.exp(best[0]/len(c)), enzymes=" | ".join(sorted({m.enzyme_name.iloc[0] for m in best[3]}))))
T = pd.DataFrame(rows).sort_values("required_error_factor", ascending=False); print("cycles with a matched condition:", len(T))
print("cycles that close within the ranges of their records:", int((T.closure_gap <= 1).sum()), "| that fail to close:", int((T.closure_gap > 1).sum()))
print("required error factor (n-th root of the closure gap) above 10**0.15:", int((T.required_error_factor > 10**0.15).sum()), "| largest:", round(float(T.required_error_factor.max()), 4))
T.to_csv("tecrdb_cycles_all_matched.csv", index=False)
