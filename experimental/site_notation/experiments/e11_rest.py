"""Checks named in the plan or in PREDICTIONS.md and missing from the first scripts: cis and trans, a knot,
turning the molecule, merging groups, nitrogen and carbon exchanged."""
import json, math, os, sys, time
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import ROCHA, SITES, Mol, look, ranges  # noqa: E402
from net import Net, det, norm2, sq, sub  # noqa: E402


def cis_trans():
    """Peptide CA-C-N-CA. Lengths and angles within a tolerance; then flat as well; cuts of the end distance."""
    far = lambda a, b, t: math.sqrt(a * a + b * b - 2 * a * b * math.cos(math.radians(t))); out = {}
    for tol in (2, 5):
        for flat in (None, .1, .5):
            net = Net(); P = net.points(4, 6.)
            for i, l in enumerate((1.525, 1.33, 1.46)): net.dist(P[i], P[i + 1], l - .02, l + .02)
            net.dist(P[0], P[2], far(1.505, 1.31, 117 - tol), far(1.545, 1.35, 117 + tol)); net.dist(P[1], P[3], far(1.31, 1.44, 122 - tol), far(1.35, 1.48, 122 + tol))
            if flat: net.rule(det(sub(P[1], P[0]), sub(P[2], P[1]), sub(P[3], P[2])), -flat, flat)
            rng = np.random.default_rng(3); e = norm2(sub(P[3], P[0]))
            out[f"angles within {tol}, " + (f"flat within {flat} A^3" if flat else "turning free")] = {f"ends {a} to {b}": net.decide([(e, a * a, b * b)], 20, 40, rng)[0] for a, b in ((2.5, 3.1), (3.3, 3.4), (3.6, 4.1))}
    real = {"cis": [], "trans": []}
    for c in SITES + ROCHA:
        m = Mol(c)
        for i, a in enumerate(m.atoms):
            if a[4] != "C": continue
            for j in m.adj[i]:
                if m.atoms[j][4] != "N": continue
                p = [q for q in m.adj[i] if m.atoms[q][4] == "CA"]; q = [q for q in m.adj[j] if m.atoms[q][4] == "CA"]
                if p and q: d = m.d(p[0], q[0]); real["cis" if d < 3.35 else "trans"].append(d)
    out["deposited structures"] = {k: dict(number=len(v), least=round(min(v), 2), greatest=round(max(v), 2)) for k, v in real.items() if v}
    return out


def knot():
    """Trefoil and plain ring of equal steps. A local record (step, distance across one atom, least distance) holds both.
    Every pair within w of the trefoil: does the plain ring still obey?"""
    def even(f, n):
        t = np.linspace(0, 2 * math.pi, 20001); C = np.array(f(t)).T; s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; u = np.linspace(0, s[-1], n, endpoint=False)
        X = np.stack([np.interp(u, s, C[:, k]) for k in range(3)], 1); return X * 3.8 / np.mean(np.linalg.norm(np.roll(X, -1, 0) - X, axis=1))
    n = 60; K = even(lambda t: (np.sin(t) + 2 * np.sin(2 * t), np.cos(t) - 2 * np.cos(2 * t), -np.sin(3 * t)), n); O = even(lambda t: (np.cos(t), np.sin(t), 0 * t), n)
    D = lambda X: np.linalg.norm(X[:, None] - X[None], axis=2); i = np.arange(n); off = [(a, b) for a in range(n) for b in range(a) if min(a - b, n - a + b) > 2]
    f = lambda X: dict(step=[round(float(v), 2) for v in (D(X)[i, (i + 1) % n].min(), D(X)[i, (i + 1) % n].max())], across_one=[round(float(v), 2) for v in (D(X)[i, (i + 2) % n].min(), D(X)[i, (i + 2) % n].max())], least_other=round(min(float(D(X)[a, b]) for a, b in off), 2))
    a, b = f(K), f(O); return dict(atoms=n, knotted=a, plain=b, both_obey_local_record=bool(min(a["step"] + b["step"]) > 3.6 and max(a["step"] + b["step"]) < 3.9 and min(a["across_one"] + b["across_one"]) > 5 and max(a["across_one"] + b["across_one"]) < 7.8 and min(a["least_other"], b["least_other"]) > 4),
                                   local_record="step 3.6 to 3.9, across one 5 to 7.8, all others over 4", greatest_difference_of_one_distance=round(float(np.abs(D(K) - D(O)).max()), 1),
                                   note="if all distances were written narrowly the plain ring would be excluded; but no cell says 'knotted'")


def turning(trials=500):
    """Numbers in the cells when the whole molecule is turned, moved, mirrored."""
    rng = np.random.default_rng(5); w = dict(turned=0., mirrored_lengths=0., mirrored_volume_sum=0.); m = Mol("2VB1")
    for _ in range(trials):
        p = m.X[rng.choice(m.n, 4, replace=False)]; Q = np.linalg.qr(rng.normal(size=(3, 3)))[0]; Q = Q * np.sign(np.linalg.det(Q)); mv = rng.normal(size=3) * 50
        g = lambda X: (np.array([(X[a] - X[0]) @ (X[b] - X[0]) for a in (1, 2, 3) for b in (1, 2, 3)]), float(np.linalg.det(X[1:] - X[0]))); (s, v), (s2, v2), (s3, v3) = g(p), g(p @ Q.T + mv), g(p * [1, 1, -1])
        w["turned"] = max(w["turned"], float(np.abs(s - s2).max() / np.abs(s).max()), abs(v - v2) / np.abs(s).max() ** 1.5); w["mirrored_lengths"] = max(w["mirrored_lengths"], float(np.abs(s - s3).max())); w["mirrored_volume_sum"] = max(w["mirrored_volume_sum"], abs(v + v3))
    return dict(trials=trials, greatest_relative_change=w)


def merging(trials=80):
    """Two atoms b, c of one kind beside three others; merged, their cells become one cell holding both. A record that is
    empty when merged must be empty when split; the other way is the loss."""
    rng = np.random.default_rng(6); n = dict(both_possible=0, both_empty=0, lost_by_merging=0, WRONG=0, not_decided=0)
    for t in range(trials):
        X = rng.uniform(-2.5, 2.5, (5, 3)); D = np.linalg.norm(X[:, None] - X[None], axis=2); W = .2; B = D.copy()
        if t % 2: i, j = sorted(rng.choice(5, 2, replace=False)); B[i, j] = B[j, i] = max(.1, D[i, j] + rng.choice((-1, 1)) * rng.uniform(.5, 2))
        a = []
        for merged in (False, True):
            net = Net(); P = net.points(5, 9.)
            for i in range(5):
                for j in range(i + 1, 5):
                    lo, hi = B[i, j], B[i, j]
                    if merged and i < 3 <= j: lo, hi = min(B[i, 3], B[i, 4]), max(B[i, 3], B[i, 4])
                    net.dist(P[i], P[j], max(0, lo - W), hi + W)
            a.append(net.decide(seconds=4, tries=20, rng=rng)[0])
        n["not_decided" if "not decided" in a else "both_possible" if a == ["possible"] * 2 else "both_empty" if a == ["empty"] * 2 else "lost_by_merging" if a == ["empty", "possible"] else "WRONG"] += 1
    return dict(records=trials, **n)


def exchanged():
    """One heavy atom called N instead of C or C instead of N, places unchanged: histidine ring turned over (ND1-CD2, CE1-NE2), a real error of
    deposited structures. Seen by lengths? Seen by the matrix of pairs (places in the shells)?"""
    R = ranges()["ranges"]; out = {str(q): 0 for q in (0, .05, .1, .2)}; tot = 0
    for c in SITES + ROCHA:
        m = Mol(c)
        for k, r in m.residues:
            if k[3] != "HIS" or not all(q in r for q in ("CG", "ND1", "CD2", "CE1", "NE2")): continue
            tot += 1; sw = {r["ND1"]: r["CD2"], r["CD2"]: r["ND1"], r["CE1"]: r["NE2"], r["NE2"]: r["CE1"]}; L = [(a, b) + look(R, m, a, b, kk) for a, b, kk in m.local_pairs() if (a in sw or b in sw) and look(R, m, a, b, kk)]
            for q in out: out[q] += any(not (lo - float(q) <= m.d(sw.get(a, a), sw.get(b, b)) <= hi + float(q)) and lo - float(q) <= m.d(a, b) <= hi + float(q) for a, b, lo, hi in L)
    return dict(histidines=tot, caught_by_lengths_by_margin=out, caught_by_pairs="not run: hydrogens are not in these files, and without them both readings fill the shells")


if __name__ == "__main__":
    t = time.time(); r = {}
    for f in (cis_trans, knot, turning, merging, exchanged): r[f.__name__] = f(); print(f.__name__, round(time.time() - t, 1), file=sys.stderr)
    print(json.dumps(r, indent=1, default=lambda x: x.item() if hasattr(x, "item") else str(x)))
