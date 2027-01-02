"""E4: rings, turning, handedness, linked rings."""
import json, math, os, sys, time
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import CALIBRATION, ROCHA, SITES, Mol  # noqa: E402
from net import Net, det, dot, norm2, sq, sub  # noqa: E402

PT = lambda P, i: P[i % 6]


def ring(tol, slack=.02, direct=False):
    """Six carbons in a ring; angles 111.4 within `tol` degrees, written through the distance of atoms two bonds apart,
    or (`direct`) as dot(r, s) = cos * |r| |s| with the lengths as letters. Returns the net and the six signed volumes."""
    net = Net(); P = net.points(6, 3.3); d2 = lambda a, l: 2 * l * math.sin(math.radians(a) / 2)
    for i in range(6): net.dist(PT(P, i), PT(P, i + 1), 1.53 - slack, 1.53 + slack)
    for i in range(6): net.dist(PT(P, i), PT(P, i + 2), d2(111.4 - tol, 1.53 - slack), d2(111.4 + tol, 1.53 + slack))
    if direct:
        l = [net.var(1.53 - slack, 1.53 + slack) for _ in range(6)]
        for i in range(6): net.rule(norm2(sub(PT(P, i + 1), P[i])) - sq(l[i]), 0, 0)
        for i in range(6):
            u, v, q = sub(P[i], PT(P, i + 1)), sub(PT(P, i + 2), PT(P, i + 1)), l[i] * l[(i + 1) % 6]
            net.rule(dot(u, v) - math.cos(math.radians(111.4 - tol)) * q, -99, 0); net.rule(dot(u, v) - math.cos(math.radians(111.4 + tol)) * q, 0, 99)
    D = [det(sub(PT(P, i + 1), PT(P, i)), sub(PT(P, i + 2), PT(P, i + 1)), sub(PT(P, i + 3), PT(P, i + 2))) for i in range(6)]
    return net, P, D


def cyclohexane():
    out = {}
    for tol in (2, 4, 8):
        net, P, D = ring(tol); rng = np.random.default_rng(1); r = {}
        r["flat (every volume within 0.05)"] = net.decide([(d, -.05, .05) for d in D], 30, 60, rng)[0]
        r["chair"] = net.decide([(d, (.5 if i % 2 == 0 else -5), (5 if i % 2 == 0 else -.5)) for i, d in enumerate(D)], 30, 200, rng)[0]
        r["other chair"] = net.decide([(d, (.5 if i % 2 == 1 else -5), (5 if i % 2 == 1 else -.5)) for i, d in enumerate(D)], 30, 200, rng)[0]
        r["boat (two volumes near 0)"] = net.decide([(D[0], -.1, .1), (D[3], -.1, .1)], 30, 200, rng)[0]
        S = D[0] - D[1] + D[2] - D[3] + D[4] - D[5]; cut = {}
        for v in (2, 4, 6, 8, 9, 10, 11, 12, 13): cut[v] = net.decide([(S, v - .02, v + .02)], 40, 120, rng)[0]
        r["cuts of the alternating sum"] = cut; r["chair is an island of its own (some cut proved empty below the chair)"] = any(x == "empty" and any(y == "possible" for w, y in cut.items() if w > v) for v, x in cut.items())
        out[f"angles within {tol}"] = r
        net, P, D = ring(tol, direct=True); out[f"angles within {tol}"]["flat, angle written through directions"] = net.decide([(d, -.05, .05) for d in D], 60, 60, rng)[0]
    return out


def hands():
    res, v = {}, []
    for c in CALIBRATION + SITES + ROCHA:
        m = Mol(c); n = bad = 0; plant_sign = plant_dist = 0
        for k, r in m.residues:
            if all(q in r for q in ("N", "CA", "C", "CB")):
                X = m.X; a = X[r["CA"]]; D = lambda s: float(np.linalg.det(np.array([X[r["N"]] - a, X[r["C"]] - a, s * 0 + X[r["CB"]] - a]))); d = D(1); n += 1; v.append(d); bad += d <= 0.5
                # planted D residue: CB reflected in the plane N, CA, C
                u = np.cross(X[r["N"]] - a, X[r["C"]] - a); u /= np.linalg.norm(u); b = X[r["CB"]] - a; b2 = b - 2 * (b @ u) * u
                plant_sign += float(np.linalg.det(np.array([X[r["N"]] - a, X[r["C"]] - a, b2]))) < 0.5
                plant_dist += any(abs(np.linalg.norm(b2 + a - X[r[q]]) - np.linalg.norm(b + a - X[r[q]])) > 1e-6 for q in ("N", "CA", "C"))
        res[c] = dict(residues=n, not_L=bad, planted_D_caught_with_sign=plant_sign, planted_D_caught_by_local_distances=plant_dist)
    return dict(entries=res, signed_volume=[round(min(v), 3), round(float(np.median(v)), 3), round(max(v), 3)], total=len(v), not_L=sum(r["not_L"] for r in res.values()),
                caught_with_sign=sum(r["planted_D_caught_with_sign"] for r in res.values()), caught_by_distances=sum(r["planted_D_caught_by_local_distances"] for r in res.values()))


def helix():
    """Ideal helix of alpha carbons and its mirror image: one set of distances, opposite signs of turning."""
    t = np.arange(12); H = np.stack([2.3 * np.cos(np.radians(100) * t), 2.3 * np.sin(np.radians(100) * t), 1.5 * t], 1); M = H * [1, 1, -1]
    D = lambda X: np.linalg.norm(X[:, None] - X[None], axis=2); s = lambda X: [float(np.linalg.det(np.array([X[i + 1] - X[i], X[i + 2] - X[i + 1], X[i + 3] - X[i + 2]]))) for i in range(9)]
    return dict(largest_difference_of_distances=float(np.abs(D(H) - D(M)).max()), signs_right=round(min(s(H)), 2), signs_left=round(max(s(M)), 2), told_apart_by_distances=False, told_apart_with_sign=min(s(H)) > 0 > max(s(M)))


def gauss(A, B, n=60):
    """Linking number of two closed polygons (numerical)."""
    def fine(P): P = np.vstack([P, P[:1]]); return np.concatenate([P[i] + np.linspace(0, 1, n, endpoint=False)[:, None] * (P[i + 1] - P[i]) for i in range(len(P) - 1)])
    a, b = fine(A), fine(B); da, db = np.roll(a, -1, 0) - a, np.roll(b, -1, 0) - b; a, b = a + da / 2, b + db / 2; s = 0.
    for p, d in zip(a, da): r = p - b; s += float((np.cross(np.broadcast_to(d, db.shape), db) * r).sum(1) @ (1 / np.linalg.norm(r, axis=1) ** 3))
    return s / (4 * math.pi)


def linked():
    """Two rings of 30 atoms, interlocked and side by side. Every rule that a record could hold about the pairs of
    atoms of one ring, about the least distance between rings, and about the size of the whole is the same."""
    k = 30; R = 1.53 / (2 * math.sin(math.pi / k)); t = 2 * math.pi * np.arange(k) / k; A = np.stack([R * np.cos(t), R * np.sin(t), 0 * t], 1)
    B1 = np.stack([R + R * np.cos(t), 0 * t, R * np.sin(t)], 1); B2 = np.stack([2 * R + 3.5 + R * np.cos(t), 0 * t, R * np.sin(t)], 1); m = lambda A, B: np.linalg.norm(A[:, None] - B[None], axis=2)
    ch = lambda B: dict(least_between_rings=round(float(m(A, B).min()), 2), greatest_between_rings=round(float(m(A, B).max()), 2), linking_number=round(gauss(A, B), 3))
    top = 1.6 * 60
    return dict(interlocked=ch(B1), separate=ch(B2), one_record="inside each ring: the same distances; between rings: [3, %.0f]" % top, both_obey=bool(min(m(A, B1).min(), m(A, B2).min()) > 3 and max(m(A, B1).max(), m(A, B2).max()) < top))


if __name__ == "__main__":
    t0 = time.time(); r = dict(hands=hands(), helix=helix(), linked=linked(), cyclohexane=cyclohexane()); r["seconds"] = round(time.time() - t0, 1); print(json.dumps(r, indent=1, default=float))
