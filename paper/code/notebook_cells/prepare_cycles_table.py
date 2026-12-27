# Cell 209 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

import pandas as pd, numpy as np, math, re, itertools, collections, pathlib, os, pickle, hashlib
from fractions import Fraction
TD = pathlib.Path(os.environ["CS_WORKDIR"])/".cache"/"tecr"/"unz"/"equilibrator-estimator-training-data"/"data"; R = pd.read_csv(TD/"tecrdb.csv")
print("records:", len(R), "| with K':", int(R.K_prime.notna().sum()), "| with K', pH and temperature:", int((R.K_prime.notna() & R.p_h.notna() & R.temperature.notna()).sum()))
def parse(rx):
    out = collections.Counter()
    try:
        lhs, rhs = rx.split("=")
    except Exception: return None
    for side, sg in ((lhs, -1), (rhs, 1)):
        for term in side.split(" + "):
            term = term.strip()
            if not term: continue
            m = re.fullmatch(r"(?:(\d+(?:\.\d+)?)\s+)?(\S+)", term)
            if not m: return None
            c = Fraction(m.group(1)) if m.group(1) else Fraction(1); out[m.group(2)] += sg*c
    out = {k: v for k, v in out.items() if v != 0}
    return out or None
D = R[R.K_prime.notna() & R.p_h.notna() & R.temperature.notna() & (R.K_prime > 0)].copy(); D["vec"] = D.reaction.map(parse); print("unparsed reactions:", int(D.vec.isna().sum())); D = D[D.vec.notna()].copy()
def canon(v):
    items = tuple(sorted(v.items())); neg = tuple(sorted((k, -c) for k, c in v.items()))
    return (items, 1) if items >= neg else (neg, -1)
cs = D.vec.map(canon); D["key"] = [c[0] for c in cs]; D["sgn"] = [c[1] for c in cs]; D["lnK"] = np.log(D.K_prime)*D.sgn
keys = sorted(D.key.unique()); kid = {k: i for i, k in enumerate(keys)}; D["rid"] = D.key.map(kid); print("records used:", len(D), "| distinct reactions (a reaction and its reverse count once):", len(keys))
species = sorted({s for k in keys for s, _ in k}); V = [dict(k) for k in keys]
def vsum(parts):
    acc = collections.Counter()
    for i, c in parts:
        for s, a in V[i].items(): acc[s] += c*a
    return tuple(sorted((s, a) for s, a in acc.items() if a != 0))
single = {vsum([(i, 1)]): i for i in range(len(keys))}
cyc = set()
n = len(keys)
pairs = {}
for i in range(n):
    for j in range(i + 1, n):
        for cj in (1, -1):
            s = vsum([(i, 1), (j, cj)])
            if not s: continue                     # two reactions that are the same: not a cycle of interest
            pairs.setdefault(s, []).append((i, j, cj))
            neg = tuple((a, -b) for a, b in s)
            for target, ck in ((neg, 1), (s, -1)):   # i + cj*j + ck*k = 0
                k = single.get(target)
                if k is not None and k > j: cyc.add(((i, 1), (j, cj), (k, ck)))
print("cycles of three:", len(cyc))
c4 = set()
for s, lst in pairs.items():
    neg = tuple((a, -b) for a, b in s)
    for other, sg in ((pairs.get(neg, []), 1), (lst, -1)):
        for (i, j, cj) in lst:
            for (k, l, cl) in other:
                if len({i, j, k, l}) < 4 or k <= i: continue
                c4.add(tuple(sorted([(i, 1), (j, cj), (k, sg), (l, sg*cl)])))
# keep minimal cycles: no pair or triple of the four already sums to zero
tri_sets = {frozenset(x for x, _ in c) for c in cyc}
c4 = {c for c in c4 if not any(frozenset(t) in tri_sets for t in itertools.combinations([x for x, _ in c], 3))}
def norm(c):
    c = tuple(sorted(c)); 
    return c if c[0][1] == 1 else tuple((i, -s) for i, s in c)
allc = sorted({norm(c) for c in cyc} | {norm(c) for c in c4}); print("minimal cycles of four:", len({norm(c) for c in c4}), "| cycles of three or four:", len(allc))
byr = {i: g for i, g in D.groupby("rid")}; EPS = 1e-9
def evaluate(c):
    recs = [byr[i] for i, _ in c]; w = [s for _, s in c]
    conds = sorted({(float(t), float(p)) for r in recs for t, p in zip(r.temperature, r.p_h)}); out = []
    for T0, p0 in conds:
        iv = []
        for r in recs:
            m = r[(np.abs(r.temperature - T0) <= 2.5 + EPS) & (np.abs(r.p_h - p0) <= 0.15 + EPS)]
            if len(m) == 0: iv = None; break
            iv.append(m)
        if iv is None: continue
        lo = sum(s*(m.lnK.min() if s > 0 else m.lnK.max()) for s, m in zip(w, iv)); hi = sum(s*(m.lnK.max() if s > 0 else m.lnK.min()) for s, m in zip(w, iv))
        gap = 0.0 if lo <= 0 <= hi else min(abs(lo), abs(hi)); out.append(dict(T=T0, pH=p0, gap=gap, rows=[tuple(m.row_id) for m in iv]))
    return out
EV = {}
for ci, c in enumerate(allc):
    ev = evaluate(c)
    if ev: EV[ci] = ev
print("cycles with records at a matched condition:", len(EV))
best = {ci: min(ev, key=lambda e: (e["gap"], e["T"], e["pH"])) for ci, ev in EV.items()}; worst = {ci: max(ev, key=lambda e: e["gap"]) for ci, ev in EV.items()}
rowsT = []
for ci, b in best.items():
    c = allc[ci]; nn = len(c); rowsT.append(dict(cycle=ci, size=nn, T=b["T"], pH=b["pH"], conditions=len(EV[ci]), closure_gap=math.exp(b["gap"]), largest_refused_factor=math.exp(b["gap"]/nn), gap_at_least_favourable=math.exp(worst[ci]["gap"]), enzymes=" | ".join(sorted(set(byr[i].enzyme_name.iloc[0] for i, _ in c)))))
TT = pd.DataFrame(rowsT).sort_values("largest_refused_factor", ascending=False)
for f in (1.25, 1.5, 2.0, 3.0): print(f"refused at factor {f} at the most favourable condition:", int((TT.largest_refused_factor > f).sum()))
print(TT.head(16).to_string(float_format=lambda v: f"{v:.4g}"))
pickle.dump(dict(allc=allc, keys=keys, EV=EV, best=best), open(TD.parent.parent.parent/"rule_R.pkl", "wb")); D.to_pickle(TD.parent.parent.parent/"records.pkl"); TT.to_csv("tecrdb_cycles_rule.csv", index=False)

