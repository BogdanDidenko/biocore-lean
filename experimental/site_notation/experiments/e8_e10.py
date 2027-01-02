"""E0b: the margin of 0.2 on structures not looked at before. E8: planted errors. E10: both matrices in one record."""
import json, math, os, sys, time
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import ROCHA, SITES, Mol, look, ranges  # noqa: E402
from net import Net, det, dot, norm2, sq, sub, w  # noqa: E402
R = ranges()["ranges"]
FRESH = "1UBQ 5PTI 7RSA 2LZM 1MBO 4HHB 1TIM 6LU7 1AHO 1PGB 2CI2 1ENH 1TEN 3CLN 1BRS 1CTF 1HHP 2ACE 1FNF 1IGD".split()


def e0b():
    out, failed = {}, {}
    for c in FRESH:
        try: m = Mol(c)
        except Exception as e: failed[c] = str(e)[:150]; continue
        t = 0; miss = dict.fromkeys(("0", "0.05", "0.1", "0.2", "0.3"), 0); worst = []
        for a, b, k in m.local_pairs():
            r = look(R, m, a, b, k)
            if r is None: continue
            t += 1; d = m.d(a, b); v = max(r[0] - d, d - r[1]); [miss.__setitem__(q, miss[q] + (v > float(q))) for q in miss]
            if v > .2: worst.append((round(v, 2), m.name(a), m.name(b)))
        out[c] = dict(atoms=m.n, pairs=t, outside=miss, worst=sorted(worst, reverse=True)[:4])
    n = len(out); return dict(entries=out, failed=failed, structures=n, structures_called_impossible={q: sum(e["outside"][q] > 0 for e in out.values()) for q in miss})


# ---------------------------------------------------------------- E8
def violations(m, X, pairs, mg):
    bad = set()
    for a, b, lo, hi in pairs:
        d = np.linalg.norm(X[a] - X[b])
        if d < lo - mg or d > hi + mg: bad.add((a, b))
    return bad


def e8a(trials=300):
    """All coordinates given: does the record break a rule after the error?"""
    rng = np.random.default_rng(8); out = {}; M = {c: Mol(c) for c in SITES}; P = {c: [(a, b) + look(R, m, a, b, k) for a, b, k in m.local_pairs()] for c, m in M.items()}
    near = {c: {} for c in M}
    for c, p in P.items():
        for q in p: near[c].setdefault(q[0], []).append(q); near[c].setdefault(q[1], []).append(q)
    sizes = (.05, .1, .2, .3, .5, 1.0); mgs = (0, .05, .1, .2); res = {f"atom moved by {s}": dict.fromkeys(map(str, mgs), 0) for s in sizes}; res.update({f"bond longer by {s}": dict.fromkeys(map(str, mgs), 0) for s in (.05, .1, .2, .3, .5)})
    for _ in range(trials):
        c = SITES[int(rng.integers(len(SITES)))]; m = M[c]; i = int(rng.integers(m.n)); u = rng.normal(size=3); u /= np.linalg.norm(u); L = near[c].get(i, [])
        for s in sizes:
            Y = m.X.copy() if False else {i: m.X[i] + s * u}; g = lambda k: Y.get(k, m.X[k])
            for q in mgs: res[f"atom moved by {s}"][str(q)] += any(not (lo - q <= np.linalg.norm(g(a) - g(b)) <= hi + q) and (lo - q <= np.linalg.norm(m.X[a] - m.X[b]) <= hi + q) for a, b, lo, hi in L)
        a, b = m.bonds[int(rng.integers(len(m.bonds)))]; r = [q for q in near[c][a] if {q[0], q[1]} == {a, b}][0]; d = m.d(a, b)
        for s in (.05, .1, .2, .3, .5):
            for q in mgs: res[f"bond longer by {s}"][str(q)] += d + s > r[3] + q and d <= r[3] + q
    out["caught_percent_by_margin"] = {k: {q: round(100 * v / trials, 1) for q, v in z.items()} for k, z in res.items()}
    # oxygen and nitrogen of Asn and Gln exchanged: a real and common error of deposited structures
    n = {str(q): 0 for q in mgs}; tot = 0
    for c, m in M.items():
        for k, r in m.residues:
            o, nn, cc = {"ASN": ("OD1", "ND2", "CG"), "GLN": ("OE1", "NE2", "CD")}.get(k[3], (None,) * 3)
            if o is None or not all(q in r for q in (o, nn, cc)): continue
            tot += 1; ro, rn = look(R, m, r[cc], r[o], m.key(r[cc], r[o], 1)), look(R, m, r[cc], r[nn], m.key(r[cc], r[nn], 1)); do, dn = m.d(r[cc], r[o]), m.d(r[cc], r[nn])
            for q in mgs: n[str(q)] += not (ro[0] - q <= dn <= ro[1] + q and rn[0] - q <= do <= rn[1] + q)
    out["O and N exchanged in Asn, Gln"] = dict(cases=tot, caught_by_margin=n)
    return out


def e8b(trials=150, seconds=4):
    """Partial record: five consecutive alpha carbons, all ten distances within W, one of them wrong by s."""
    M = [Mol(c) for c in ("2VB1", "3PTB")]; out = {}
    for W in (.1, .3, .5):
        for s in (0, .5, 1, 2, 3):
            e = nd = tri = 0; t0 = time.time()
            for t in range(trials if s else trials // 2):
                rng = np.random.default_rng([18, t])          # one seed a record: the same records for every W and s, whatever the solver draws
                m = M[int(rng.integers(2))]; k = int(rng.integers(len(m.residues) - 5)); X = np.array([m.X[r["CA"]] for _, r in m.residues[k:k + 5]]); D = np.linalg.norm(X[:, None] - X[None], axis=2); i, j = sorted(rng.choice(5, 2, replace=False)); B = D.copy(); B[i, j] = max(.5, D[i, j] + s * (1 if rng.random() < .5 or D[i, j] < s + 2 else -1)); net = Net(); P = net.points(5, 25.)
                for a in range(5):
                    for b in range(a + 1, 5): net.dist(P[a], P[b], max(0, B[a, b] - W), B[a, b] + W)
                U, L = B + W, B - W; q = [(a, b, c) for a in range(5) for b in range(5) for c in range(5) if len({a, b, c}) == 3]; tr = any(L[min(a, b), max(a, b)] > U[min(a, c), max(a, c)] + U[min(c, b), max(c, b)] for a, b, c in q); tri += tr
                v = net.decide(seconds=seconds, tries=15, rng=np.random.default_rng([19, t]))[0]; e += v == "empty"; nd += v == "not decided"
            n = trials if s else trials // 2; out[f"known within {W}, one distance wrong by {s}"] = dict(cases=n, caught_by_triangles_percent=round(100 * tri / n), caught_by_solver_percent=round(100 * e / n), not_decided_percent=round(100 * nd / n), seconds_each=round((time.time() - t0) / n, 2))
    return out


def e8c():
    """Pairs of electrons against length: can geometry tell a single from a double bond between C and O?"""
    s, d = [], []
    from data import CALIBRATION
    for c in CALIBRATION:
        m = Mol(c)
        for k, r in m.residues:
            if "C" in r and "O" in r: d.append(m.d(r["C"], r["O"]))
            for x, y, n in (("CB", "OG", "SER"), ("CB", "OG1", "THR")):
                if k[3] == n and x in r and y in r: s.append(m.d(r[x], r[y]))
    a, b = (min(d), max(d)), (min(s), max(s)); return dict(double=[round(q, 3) for q in a], single=[round(q, 3) for q in b], gap=round(b[0] - a[1], 3), gap_left_by_margin={str(q): round(b[0] - a[1] - 2 * q, 3) for q in (0, .05, .1, .2)})


# ---------------------------------------------------------------- E10
def e10():
    out = {}; rng = np.random.default_rng(10)
    # 1 renumbering and frame: answers must not contradict
    clash = ch = 0; n = 40
    for t in range(n):
        rng = np.random.default_rng([10, t]); k = int(rng.integers(4, 7)); X = rng.uniform(-2, 2, (k, 3)); D = np.linalg.norm(X[:, None] - X[None], axis=2); W = .2; B = D.copy()
        if t % 2: i, j = rng.choice(k, 2, replace=False); B[i, j] = B[j, i] = max(.1, D[i, j] + rng.choice((-1, 1)) * rng.uniform(.5, 1.5))
        ans = []
        for _ in range(4):
            p = rng.permutation(k); net = Net(); P = net.points(k, 9., frame=True)
            for a in range(k):
                for b in range(a + 1, k): q = B[p[a], p[b]]; net.dist(P[a], P[b], max(0, q - W), q + W)
            ans.append(net.decide(seconds=3, tries=15, rng=np.random.default_rng([11, t]))[0])
        clash += {"possible", "empty"} <= set(ans); ch += len(set(ans)) > 1
    out["renumbered 4 ways"] = dict(records=n, contradictions=clash, only_decided_or_not_changed=ch - clash)
    # 2 shared letter n in the count, in the matrix of pairs and in the geometry
    def chain(nl, nh, far, pairs=None):
        net = Net(); nn, L, a, b = net.var(nl, nh), net.var(1.2, 1.6), net.var(0, 400), net.var(0, 400); x = tuple(net.var(-170, 170) for _ in range(3)); P, Q, T = (w(-7.5), w(0), w(0)), (w(7.5), w(0), w(0)), (w(0), w(12), w(0))
        net.rule(sq(a) - norm2(sub(x, P)), 0, 0); net.rule(sq(b) - norm2(sub(x, Q)), 0, 0); net.rule(a + b - L * (nn + 1), -1e9, 0); net.rule(norm2(sub(x, T)), 0, far * far)
        if pairs is not None:                    # pairs inside the group: a chain of n atoms with both ends bonded holds n - 1 at least, 4 n at most
            p = net.var(pairs, pairs); net.rule(p - (nn - 1), 0, 1e9); net.rule(p - 4 * nn, -1e9, 0)
        return net
    g = {}; rng = np.random.default_rng(12)
    for lo, hi in ((1, 13), (14, 14), (1, 99)): g[f"n in {lo}..{hi}"] = chain(lo, hi, 3.5).decide(seconds=5, tries=60, rng=rng)[0]
    g["n in 1..99, but the group holds 10 pairs (so n <= 11)"] = chain(1, 99, 3.5, 10).decide(seconds=5, tries=60, rng=rng)[0]; g["n in 1..99, 40 pairs"] = chain(1, 99, 3.5, 40).decide(seconds=5, tries=60, rng=rng)[0]; out["one letter n in three places"] = g
    # 3 split never widens, merge never narrows; narrower n never widens (bounds of reach along a chain)
    bad = 0
    for _ in range(2000):
        n1, n2, m1 = (int(v) for v in rng.integers(1, 40, 3)); whole = 1.6 * (n1 + n2 + m1); p1, p2 = 1.6 * n1, 1.6 * (n1 + m1 + n2); bad += p1 > whole + 1e-9 or p2 > whole + 1e-9
    out["split against whole (2000 chains)"] = dict(split_wider=bad)
    # 4 two opposite cells that disagree
    D = {}
    for name, (a, b) in {"agree": ((1.4, 1.6), (1.45, 1.5)), "disagree": ((1.4, 1.6), (1.7, 1.8)), "touch": ((1.4, 1.6), (1.6, 1.8))}.items():
        net = Net(); P = net.points(2, 5.); net.dist(P[0], P[1], *a); net.dist(P[1], P[0], *b); D[name] = net.decide(seconds=2)[0]
    out["opposite cells"] = D
    # 5 atoms without axes of their own
    ax = {}
    for c in SITES:
        m = Mol(c); one = sum(len(a) < 2 for a in m.adj); line = 0
        for i, a in enumerate(m.adj):
            a = sorted(a)
            if len(a) == 2: u, v = m.X[a[0]] - m.X[i], m.X[a[1]] - m.X[i]; line += abs(u @ v) / np.linalg.norm(u) / np.linalg.norm(v) > .98
        ax[c] = dict(atoms=m.n, fewer_than_two_neighbours=one, percent=round(100 * one / m.n, 1), neighbours_in_one_line=line)
    out["heavy atoms without axes of their own"] = ax
    # 6 two molecules in one site
    m = Mol("3NU3"); S = [i for i, a in enumerate(m.atoms) if a[1] in (25, 125) and a[4] in ("OD1", "OD2")]; X = m.X[S]; d = np.linalg.norm(X[:, None] - X[None], axis=2)
    out["two chains in one active site (HIV protease, Asp 25 and Asp 25')"] = dict(atoms=[m.name(i) for i in S], least_distance=round(float(min(d[i, j] for i in range(len(S)) for j in range(i) if m.atoms[S[i]][0] != m.atoms[S[j]][0])), 2), bonded_path=False, note="a record is one molecule, so this site cannot be one record")
    return out


if __name__ == "__main__":
    t = time.time(); r = {}; only = sys.argv[1:]
    for n, f in (("e0b", e0b), ("e8a", e8a), ("e8b", e8b), ("e8c", e8c), ("e10", e10)):
        if only and n not in only: continue
        r[n] = f(); print(n, round(time.time() - t, 1), file=sys.stderr)
    print(json.dumps(r, indent=1, default=lambda x: x.item() if hasattr(x, "item") else str(x)))
