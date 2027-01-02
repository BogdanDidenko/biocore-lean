"""E3: how the bounds of the two ends of a chain widen with its length, every atom uncertain.

T       distances only, triangle inequality, from the distances of atoms 1, 2 and 3 bonds apart
C       coordinates, interval propagation with splitting
Fbox    the end as seen from each atom's own axes, region = a box of three intervals, turned at every step
Fball   the same, region = a ball (|r - c|^2 <= rho^2, a rule in dot(r, r) and dot(r, c))
Fshared the same, region = centre + sum of shared letters (one per length and angle) + small ball for the rest
True: least and greatest end distance by optimisation over all lengths and angles from many starts (from inside)."""
import json
import math
import os
import sys
import time

import numpy as np
from scipy.optimize import minimize

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from net import Net, det, dot, sub  # noqa: E402

D2R = math.pi / 180


def rot(th, ph):
    """Axes of the next atom written in the axes of this one: x along the bond."""
    c, s, C, S = math.cos(math.pi - th), math.sin(math.pi - th), math.cos(ph), math.sin(ph)
    # turn about x by the torsion, then about z by the outer angle
    X = np.array([[1, 0, 0], [0, C, -S], [0, S, C]]); Z = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
    return X @ Z


def d_rot(th, ph):
    """Derivatives of rot by th and by ph."""
    c, s, C, S = math.cos(math.pi - th), math.sin(math.pi - th), math.cos(ph), math.sin(ph)
    X = np.array([[1, 0, 0], [0, C, -S], [0, S, C]]); Z = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
    dZ = np.array([[s, c, 0], [-c, s, 0], [0, 0, 0]]); dX = np.array([[0, 0, 0], [0, -S, -C], [0, C, -S]])
    return X @ dZ, dX @ Z


def place(L, A, T):
    """End of the chain seen from the first atom (x along the first bond). A[k], T[k] act after bond k."""
    p = np.array([L[-1], 0., 0.])
    for k in range(len(L) - 2, -1, -1): p = rot(A[k], T[k]) @ p + np.array([L[k], 0, 0])
    return p


def grad(L, A, T):
    n = len(L); p = np.array([L[-1], 0., 0.]); J = np.zeros((3, 3 * n)); J[0, n - 1] = 1
    for k in range(n - 2, -1, -1):
        R = rot(A[k], T[k]); a, b = d_rot(A[k], T[k]); J = R @ J; J[:, n + k] += a @ p; J[:, 2 * n + k] += b @ p
        p = R @ p + np.array([L[k], 0, 0]); J[0, k] += 1
    return p, J


def truth(L, A, T, dl, da, dt, starts, rng):
    n = len(L); m = np.concatenate([L, A, T]); h = np.concatenate([np.full(n, dl), np.full(n, da), np.full(n, dt)]); lo, hi = m - h, m + h
    best = [math.inf, -math.inf]
    for s in range(starts):
        x0 = np.clip(rng.uniform(lo, hi) if s % 2 else np.where(rng.random(3 * n) < .5, lo, hi), lo, hi)
        for sign in (1, -1):
            def f(x):
                p, J = grad(x[:n], x[n:2 * n], x[2 * n:]); q = math.sqrt(p @ p) + 1e-300
                return sign * q, sign * (p / q) @ J
            r = minimize(f, x0, jac=True, bounds=list(zip(lo, hi)), method="L-BFGS-B")
            v = sign * r.fun; best = [min(best[0], v), max(best[1], v)]
    return best


def iv(x, r): return np.array([x - r, x + r])
def imul(a, b): q = [a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1]]; return np.array([min(q), max(q)])


def icos(a):
    k0, k1 = math.ceil(a[0] / math.pi), math.floor(a[1] / math.pi); v = [math.cos(a[0]), math.cos(a[1])] + [1. if k % 2 == 0 else -1. for k in range(k0, k1 + 1)]
    return np.array([min(v), max(v)])


def f_box(L, A, T, dl, da, dt):
    p = [iv(L[-1], dl), np.zeros(2), np.zeros(2)]
    for k in range(len(L) - 2, -1, -1):
        o = iv(math.pi - A[k], da); c, s = icos(o), icos(o - math.pi / 2); t = iv(T[k], dt); C, S = icos(t), icos(t - math.pi / 2)
        x, y = imul(c, p[0]) - imul(s, p[1])[::-1], imul(s, p[0]) + imul(c, p[1]); z = p[2]
        y, z = imul(C, y) - imul(S, z)[::-1], imul(S, y) + imul(C, z); p = [x + iv(L[k], dl), y, z]
    lo = math.sqrt(sum(0 if q[0] <= 0 <= q[1] else min(q[0] ** 2, q[1] ** 2) for q in p)); return lo, math.sqrt(sum(max(q[0] ** 2, q[1] ** 2) for q in p))


def f_ball(L, A, T, dl, da, dt):
    c, r = np.array([L[-1], 0., 0.]), dl
    for k in range(len(L) - 2, -1, -1):
        m = np.linalg.norm(c); r = r + 2 * m * (math.sin(da / 2) + math.sin(min(dt, math.pi) / 2)) + dl; c = rot(A[k], T[k]) @ c + np.array([L[k], 0, 0])
    m = np.linalg.norm(c); return max(0., m - r), m + r


def f_shared(L, A, T, dl, da, dt):
    """Centre c, letters G (columns, each letter in [-1, 1]), rest: a ball of radius r."""
    n = len(L); c = np.array([L[-1], 0., 0.]); G = np.zeros((3, 3 * n)); G[0, n - 1] = dl; r = 0.
    for k in range(n - 2, -1, -1):
        R = rot(A[k], T[k]); a, b = d_rot(A[k], T[k]); spread = float(np.linalg.norm(G, axis=0).sum()) + r; big = float(np.linalg.norm(c)) + spread
        # R(th, ph) p = R p + (a da e1 + b dt e2) c + rest; rest: first order on the spread, second order on all
        r = r + (da + dt) * spread + (da + dt) ** 2 / 2 * big
        G = R @ G; G[:, n + k] = a @ c * da; G[:, 2 * n + k] = b @ c * dt; c = R @ c + np.array([L[k], 0, 0]); G[0, k] += dl
    m = float(np.linalg.norm(c))
    along = float(np.abs(c / m @ G).sum()) + r if m else math.inf           # lower bound: projection on the centre direction
    U = np.linalg.norm(G, axis=0).sum() + r
    lo = max(0., m - along); u = G.copy()
    # upper bound: |c + G e| <= sqrt((m + along)^2 + side^2)
    P = np.eye(3) - np.outer(c, c) / m ** 2; side = float(np.linalg.norm(P @ u, axis=0).sum()) + r
    return lo, min(m + U, math.hypot(m + along, side))


def t_bounds(L, A, T, dl, da, dt, free, least=0.0):
    """Triangle smoothing. Ranges for 1-2, 1-3 and (turning known) 1-4 distances are exact for the given intervals."""
    N = len(L) + 1; U = np.full((N, N), np.inf); W = np.full((N, N), least); np.fill_diagonal(U, 0); np.fill_diagonal(W, 0)
    g = np.linspace(-1, 1, 5)
    for i in range(N):
        for s in (1, 2, 3):
            if i + s >= N: continue
            if s == 1: v = [L[i] - dl, L[i] + dl]
            elif s == 2: v = [math.sqrt(p * p + q * q - 2 * p * q * math.cos(a)) for p in (L[i] - dl, L[i] + dl) for q in (L[i + 1] - dl, L[i + 1] + dl) for a in (A[i] - da, A[i] + da)]
            else:
                # the turning angle about the middle bond, i + 1, is T[i + 1]
                tt = [0, math.pi] if free else [T[i + 1] + dt * x for x in g] + [k * math.pi for k in range(-3, 4) if abs(k * math.pi - T[i + 1]) <= dt]
                v = [np.linalg.norm(_four(L[i] + a * dl, L[i + 1] + b * dl, L[i + 2] + c * dl, A[i] + d * da, A[i + 1] + e * da, t))
                     for a in (-1, 1) for b in (-1, 1) for c in (-1, 1) for d in (-1, 1) for e in (-1, 1) for t in tt]
            pad = 0 if s < 3 else .01
            U[i, i + s] = U[i + s, i] = max(v) + pad; W[i, i + s] = W[i + s, i] = min(v) - pad
    for k in range(N): U = np.minimum(U, U[:, k:k + 1] + U[k:k + 1, :])
    while True:
        W2 = W.copy()
        for k in range(N): W2 = np.maximum(W2, np.maximum(W2[:, k:k + 1] - U[k:k + 1, :], W2[k:k + 1, :] - U[:, k:k + 1]))
        if np.abs(W2 - W).max() < 1e-9: break
        W = W2
    return float(W[0, -1]), float(U[0, -1])


def _four(a, b, c, t1, t2, ph):
    """Vector between ends of a chain of three bonds."""
    p0 = np.array([-a * math.cos(math.pi - t1), a * math.sin(math.pi - t1), 0]); q = math.pi - t2
    p3 = np.array([b + c * math.cos(q), c * math.sin(q) * math.cos(ph), c * math.sin(q) * math.sin(ph)]); return p3 - p0


def chain_points(L, A, T):
    P = [np.zeros(3)]; M = np.eye(3)
    for k in range(len(L)):
        P.append(P[-1] + M @ np.array([L[k], 0, 0]))
        if k < len(L) - 1: M = M @ rot(A[k], T[k])
    return np.array(P)


def c_bounds(L, A, T, dl, da, dt, tr, free, seconds=8):
    """Smallest proved upper and greatest proved lower bound among a ladder of trial values around the true range."""
    n = len(L) + 1; net = Net(); P = net.points(n, sum(L) + .1); X = chain_points(L, A, T)
    for k in range(n - 1): net.dist(P[k], P[k + 1], L[k] - dl, L[k] + dl)
    for k in range(n - 2):
        v = [math.sqrt(p * p + q * q - 2 * p * q * math.cos(a)) for p in (L[k] - dl, L[k] + dl) for q in (L[k + 1] - dl, L[k + 1] + dl) for a in (A[k] - da, A[k] + da)]
        net.dist(P[k], P[k + 2], min(v), max(v))
    if not free:
        g = np.linspace(-1, 1, 5); r = np.random.default_rng(1)
        for k in range(n - 3):
            ds, hs = [], []
            for _ in range(3000):
                e = r.choice((-1., 1.), 5) if _ % 2 else r.uniform(-1, 1, 5); t = T[k + 1] + dt * (r.choice(g) if _ % 2 else r.uniform(-1, 1))
                Y = chain_points([L[k] + e[0] * dl, L[k + 1] + e[1] * dl, L[k + 2] + e[2] * dl], [A[k] + e[3] * da, A[k + 1] + e[4] * da], [T[k], t])
                ds.append(np.linalg.norm(Y[3] - Y[0])); hs.append(np.linalg.det(np.array([Y[1] - Y[0], Y[2] - Y[1], Y[3] - Y[2]])))
            net.dist(P[k], P[k + 3], min(ds) - .02, max(ds) + .02); net.rule(det(sub(P[k + 1], P[k]), sub(P[k + 2], P[k + 1]), sub(P[k + 3], P[k + 2])), min(hs) - .05, max(hs) + .05)
    e = sub(P[0], P[-1]); q = e[0] * e[0] + e[1] * e[1] + e[2] * e[2]; res = []; wd = tr[1] - tr[0]
    for side in (0, 1):
        got = None
        for f in (.05, .2, .5, 1, 2, 5, 10):
            v = tr[0] - f * wd if side == 0 else tr[1] + f * wd
            if side == 0 and v <= 0: break
            if net.empty([(q, 0, v * v)] if side == 0 else [(q, v * v, 1e9)], seconds)[0]: got = v; break
        res.append(got)
    return res


def run():
    rng = np.random.default_rng(20270102); out = []
    for N in (5, 10, 20, 50, 100):
        for shape in ("helix", "extended", "random"):
            for rep in range(1 if shape != "random" else 3):
                n = N - 1; L = rng.uniform(1.33, 1.53, n); A = rng.uniform(110, 122, n) * D2R
                T = {"helix": np.tile([-57, -47, 180], n)[:n], "extended": np.tile([-120, 130, 180], n)[:n], "random": rng.uniform(-180, 180, n)}[shape] * D2R
                for free, dl, da, dt in ((True, .02, 3, 180), (False, .02, 3, 20), (False, .02, 3, 5), (False, .01, 1, 1)):
                    if free and (shape != "random" or rep): continue
                    t0 = time.time(); tr = truth(L, A, T, dl, da * D2R, dt * D2R, 60 if N < 50 else 24, rng); a = (L, A, T, dl, da * D2R, dt * D2R)
                    row = dict(atoms=N, shape=shape, rep=rep, free=free, angle=da, turn=dt, true=tr, T=t_bounds(*a, free), Fbox=f_box(*a), Fball=f_ball(*a), Fshared=f_shared(*a))
                    if N <= 10 and rep == 0 and dt in (180, 5): row["C"] = c_bounds(*a, tr, free)
                    top = float(sum(L) + n * dl); w0 = tr[1] - tr[0]
                    for m in ("T", "Fbox", "Fball", "Fshared"):
                        lo, hi = row[m]; row[m + "_ok"] = bool(lo <= tr[0] + 1e-6 and hi >= tr[1] - 1e-6); row[m + "_ratio"] = round((min(hi, top) - max(lo, 0)) / w0, 2)
                    b = [max(row[m][0] for m in ("T", "Fball", "Fshared")), min(row[m][1] for m in ("T", "Fball", "Fshared"))]; row["all_ratio"] = round((b[1] - b[0]) / w0, 2); row["seconds"] = round(time.time() - t0, 1)
                    out.append(row)
    return out


if __name__ == "__main__":
    print(json.dumps(run(), indent=1, default=float))
