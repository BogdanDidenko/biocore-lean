"""E9: the region of one atom on its circle, as in da Rocha et al. 2026, on five proteins of their list.

Atoms in the order of the file. An atom with a bonded neighbour p before it and q bonded to p before it lies on a circle
(distances to p and q exact). Every other earlier atom gives an interval: 4 bonds or fewer apart or nearer than 5 angstrom:
true distance within w / 2 (w = 1, as their short range); otherwise only the least distance 2.6.
`u`: the earlier atoms are themselves known only within u; then each interval is widened by u (from outside)."""
import json, math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import ROCHA, Mol  # noqa: E402


def arcs(con):
    """con: list of (a, b, phi, lo, hi): lo^2 <= a - b cos(t - phi) <= hi^2. The common part as sorted arcs."""
    cuts = [0., 2 * math.pi]
    for a, b, f, lo, hi in con:
        for r in (lo, hi):
            if math.isinf(r) or b == 0: continue
            x = (a - r * r) / b
            if -1 < x < 1: cuts += [(f + math.acos(x)) % (2 * math.pi), (f - math.acos(x)) % (2 * math.pi)]
    c = np.unique(np.array(cuts)); m = (c[1:] + c[:-1]) / 2; ok = np.ones(len(m), bool)
    for a, b, f, lo, hi in con:
        q = a - b * np.cos(m - f); ok &= (q >= lo * lo) & (q <= (hi * hi if not math.isinf(hi) else np.inf))
    out = []
    for i in np.nonzero(ok)[0]:
        if out and abs(out[-1][1] - c[i]) < 1e-12: out[-1][1] = c[i + 1]
        else: out.append([c[i], c[i + 1]])
    if len(out) > 1 and out[0][0] == 0 and abs(out[-1][1] - 2 * math.pi) < 1e-12: out[-1][1] += out[0][1]; out.pop(0)
    return out


def run(w=1.0):
    res = {}
    for c in ROCHA:
        m = Mol(c); X = m.X; n = m.n; row = {u: dict(arcs=[], share=[], lost=0) for u in (0, .05, .1, .25, .5)}; empty = skipped = 0
        D = np.linalg.norm(X[:, None] - X[None], axis=2)
        for i in range(3, n):
            p = [j for j in m.adj[i] if j < i]; q = [k for j in p for k in m.adj[j] if k < i and k != i]
            if not p or not q: skipped += 1; continue
            p = p[0]; q = [k for k in m.adj[p] if k < i]
            if not q: skipped += 1; continue
            q = q[0]; e = X[q] - X[p]; e /= np.linalg.norm(e); v = X[i] - X[p]; h = v @ e; s = v - h * e; r = np.linalg.norm(s); A = s / r; B = np.cross(e, A); O = X[p] + h * e      # the true place is at angle 0
            base = []
            for j in range(i):
                if j in (p, q): continue
                g = X[j] - O; x, y = g @ A, g @ B; a, b, f = g @ g + r * r, 2 * r * math.hypot(x, y), math.atan2(y, x); d = D[i, j]
                lo, hi = (max(0, d - w / 2), d + w / 2) if d < 5 else (min(2.6, d), math.inf); base.append((a, b, f, lo, hi))
            for u in row:
                S = arcs([(a, b, f, max(0, lo - u), hi + u) for a, b, f, lo, hi in base]); tot = sum(z[1] - z[0] for z in S)
                inside = any(z[0] - 1e-9 <= 0 <= z[1] + 1e-9 or z[0] - 1e-9 <= 2 * math.pi <= z[1] + 1e-9 for z in S); row[u]["lost"] += not inside
                row[u]["arcs"].append(len(S)); row[u]["share"].append(tot / (2 * math.pi))
        res[c] = dict(atoms=n, placed=len(row[0]["arcs"]), without_circle=skipped, by_uncertainty={str(u): dict(true_place_lost=z["lost"], arcs_most=max(z["arcs"]), share_with_up_to_4=round(float(np.mean(np.array(z["arcs"]) <= 4)), 4), arcs_mean=round(float(np.mean(z["arcs"])), 2),
                      circle_left_median=round(float(np.median(z["share"])), 3), circle_left_90=round(float(np.quantile(z["share"], .9)), 3)) for u, z in row.items()})
    return res


if __name__ == "__main__": print(json.dumps(run(), indent=1))
