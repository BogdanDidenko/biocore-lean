"""Spheres and several spherical shells: three methods on the same cases.

A  Algorithm 1 of Alves and Lavor, Phil. Trans. R. Soc. A 384, 20250101 (2026), written anew from the
   printed listing. Option `repeat`: its pairwise step repeated until nothing changes (not in the paper).
B  The answer itself. Two spheres meet in a circle; on it the squared distance to a centre is
   a - b cos(angle - phi), so each shell allows a union of arcs whose ends are known in closed form.
   If the common part is not empty it contains an end of one of the arcs, so it is enough to try the ends.
C  Cutting boxes: the polynomial conditions in x, y, z narrow a box (interval constraint propagation);
   what is left is split. "Empty" when no box is left, "possible" only with a point that was checked.

Numbers are floating point; C rounds outwards. Run: python compare.py
"""
import json
import math
import sys
import time

import numpy as np


# ------------------------------------------------------------------ A
def gram_det(c, r):
    n = len(c)
    g = [[.5 * (r[i] ** 2 + r[j] ** 2 - float(np.dot(c[i] - c[j], c[i] - c[j]))) for j in range(n)] for i in range(n)]
    return float(np.linalg.det(np.array(g)))


def roots(c, r, k):
    """Non-negative radii of sphere k at which the determinant (a quadratic in the square) is zero."""
    s = float(np.mean([x * x for x in r]))
    y = [gram_det(c, [*r[:k], math.sqrt(u * s), *r[k + 1:]]) for u in (0., 1., 2.)]
    a, b, d = np.polyfit([0., 1., 2.], y, 2)
    disc = b * b - 4 * a * d
    if -1e-7 * b * b < disc < 0:
        disc = 0.
    if disc < 0:
        return []
    z = ((-b - math.sqrt(disc)) / (2 * a), (-b + math.sqrt(disc)) / (2 * a))
    return sorted(math.sqrt(max(0., v * s)) for v in z if v >= -1e-12)


def method_a(cs, rs, cj, shells, repeat=False, tol=1e-9):
    I, m = [list(map(float, x)) for x in shells], len(cs)
    if gram_det(cs, rs) < 0:
        return None
    for c, i in zip(cj, I):
        q = roots(cs + [c], rs + [i[0]], m)
        if len(q) < 2 or i[1] < q[0] or i[0] > q[1]:
            return None
        i[0], i[1] = max(i[0], q[0]), min(i[1], q[1])

    def inside(v, i):
        return [x for x in v if i[0] - tol <= x <= i[1] + tol]
    while True:
        before = [list(x) for x in I]
        for k in range(1, len(I)):
            for j in range(k):
                c = cs + [cj[j], cj[k]]
                xl, xu = (roots(c, rs + [1., v], m) for v in I[k])
                yl, yu = (roots(c, rs + [v, 1.], m + 1) for v in I[j])
                ax, ay = inside(xl + xu, I[j]), inside(yl + yu, I[k])
                if not ax and not ay:
                    return None
                nj, nk = list(I[j]), list(I[k])
                if not inside(xl, I[j]) and ay: nk[0] = min(ay)
                if not inside(xu, I[j]) and ay: nk[1] = max(ay)
                if not inside(yl, I[k]) and ax: nj[0] = min(ax)
                if not inside(yu, I[k]) and ax: nj[1] = max(ax)
                I[j], I[k] = nj, nk
        if not repeat or max(abs(p - q) for x, y in zip(before, I) for p, q in zip(x, y)) < 1e-7:
            return I


# ------------------------------------------------------------------ B
class Circle:
    def __init__(self, c1, c2, r1, r2):
        d = float(np.linalg.norm(c2 - c1))
        e = (c2 - c1) / d
        h = (d * d + r1 * r1 - r2 * r2) / (2 * d)
        self.r, self.o = math.sqrt(r1 * r1 - h * h), c1 + h * e
        a = np.cross(e, np.eye(3)[int(np.argmin(np.abs(e)))])
        self.a = a / np.linalg.norm(a)
        self.b = np.cross(e, self.a)

    def at(self, t):
        return self.o + self.r * (math.cos(t) * self.a + math.sin(t) * self.b)

    def wave(self, c):
        """(a, b, phi) with |x - c|^2 = a - b cos(t - phi)."""
        w = c - self.o
        u, v = float(w @ self.a), float(w @ self.b)
        return float(w @ w) + self.r ** 2, 2 * self.r * math.hypot(u, v), math.atan2(v, u)


def method_b(circle, cj, shells, tol=1e-9):
    """(bounds of the distances over the common part, or None; margin). The margin is the least, over the
    ends of arcs, of the greatest violation: how clearly the common part is empty."""
    waves, ends = [circle.wave(c) for c in cj], []
    for (a, b, phi), (lo, hi) in zip(waves, shells):
        ends += [phi, phi + math.pi]
        for r in (lo, hi):
            x = (a - r * r) / b if b else 2
            if -1 <= x <= 1:
                ends += [phi + math.acos(x), phi - math.acos(x)]
    good, margin = [], math.inf
    for t in ends:
        d = [math.sqrt(max(0., a - b * math.cos(t - phi))) for a, b, phi in waves]
        v = max(max(lo - x, x - hi) for x, (lo, hi) in zip(d, shells))
        margin = min(margin, v)
        if v <= tol:
            good.append(d)
    return ([[min(x), max(x)] for x in zip(*good)] if good else None), margin


# ------------------------------------------------------------------ C
def _dn(x): return math.nextafter(x, -math.inf)
def _up(x): return math.nextafter(x, math.inf)


def _sq(l, h):
    m = 0. if l <= 0 <= h else min(l * l, h * h)
    return max(0., _dn(m)), _up(max(l * l, h * h))


def narrow(box, conds, rounds=8):
    """Each condition: |x - c|^2 in [lo, hi]. Returns the narrowed box or None."""
    box = [tuple(b) for b in box]
    for _ in range(rounds):
        size = sum(h - l for l, h in box)
        for c, lo, hi in conds:
            dif = [(_dn(l - ci), _up(h - ci)) for (l, h), ci in zip(box, c)]
            s = [_sq(*d) for d in dif]
            for i in range(3):
                j, k = [q for q in range(3) if q != i]
                top = _up(hi - _dn(s[j][0] + s[k][0]))
                bot = _dn(lo - _up(s[j][1] + s[k][1]))
                if top < 0:
                    return None
                q, p = _up(math.sqrt(top)), _dn(math.sqrt(bot)) if bot > 0 else 0.
                l, h = dif[i]
                parts = [(max(l, u), min(h, v)) for u, v in ((-q, -p), (p, q)) if max(l, u) <= min(h, v)]
                if not parts:
                    return None
                l, h = min(x[0] for x in parts), max(x[1] for x in parts)
                dif[i], s[i] = (l, h), _sq(l, h)
                box[i] = (_dn(l + c[i]), _up(h + c[i]))
        if size - sum(h - l for l, h in box) < .05 * size:
            break
    return box


def method_c(cs, rs, cj, shells, circle, most=20000):
    conds = [(tuple(map(float, c)), _dn(r * r), _up(r * r)) for c, r in zip(cs, rs)]
    conds += [(tuple(map(float, c)), _dn(lo * lo), _up(hi * hi)) for c, (lo, hi) in zip(cj, shells)]
    stack, n = [[(float(cs[0][i] - rs[0]), float(cs[0][i] + rs[0])) for i in range(3)]], 0
    while stack and n < most:
        b = narrow(stack.pop(), conds)
        n += 1
        if b is None:
            continue
        w = np.array([(l + h) / 2 for l, h in b]) - circle.o       # try a point of the circle near the middle
        x = circle.at(math.atan2(float(w @ circle.b), float(w @ circle.a)))
        if all(lo <= float(np.linalg.norm(x - c)) <= hi for c, (lo, hi) in zip(cj, shells)):
            return "possible", n
        i = max(range(3), key=lambda i: b[i][1] - b[i][0])
        l, h = b[i]
        if h - l < 1e-9:
            return "not decided", n
        for part in ((l, (l + h) / 2), ((l + h) / 2, h)):
            stack.append([part if q == i else b[q] for q in range(3)])
    return ("empty" if not stack else "not decided"), n


# ------------------------------------------------------------------ cases
def paper_example():
    v = lambda *x: np.array(x, float)
    return ([v(1, 2, 3), v(.5, 1, -1)], [2., 4.], [v(-.3, -2, 4), v(1, -3, -2), v(-3, 4, -2)],
            [(4.2, 4.6), (5.4, 6.2), (5.9, 7.9)])


def three_shells():
    """The circle of radius 1 in the plane z = 0; three centres at distance 2, a third of a turn apart;
    each shell from 1 to 1.84. By hand: see README."""
    v = lambda *x: np.array(x, float)
    s = math.sqrt(3)
    return ([v(0, 0, .75), v(0, 0, -.75)], [1.25, 1.25], [v(2, 0, 0), v(-1, s, 0), v(-1, -s, 0)], [(1., 1.84)] * 3)


def random_case(rng, k):
    while True:
        cs = [rng.uniform(-2, 2, 3) for _ in range(2)]
        rs = [float(x) for x in rng.uniform(1.5, 3, 2)]
        d = float(np.linalg.norm(cs[0] - cs[1]))
        if abs(rs[0] - rs[1]) + .1 < d < rs[0] + rs[1] - .1:
            break
    circle, cj, sh = Circle(*cs, *rs), [rng.uniform(-4, 4, 3) for _ in range(k)], []
    for c in cj:
        a, b, _ = circle.wave(c)
        lo, hi = math.sqrt(max(0., a - b)), math.sqrt(a + b)
        x = rng.uniform(lo, hi)
        sh.append((float(x), float(min(hi, x + rng.uniform(.1, .5) * (hi - lo)))))
    return cs, rs, cj, sh


def main(cases=5000, seed=20270102):
    out, rnd = {}, lambda I: None if I is None else [[round(float(x), 3) for x in i] for i in I]
    for name, (cs, rs, cj, sh) in (("paper_example", paper_example()), ("three_shells", three_shells())):
        ci = Circle(*cs, *rs)
        b, margin = method_b(ci, cj, sh)
        out[name] = dict(A=rnd(method_a(cs, rs, cj, sh)), A_repeated=rnd(method_a(cs, rs, cj, sh, True)), B=rnd(b),
                         B_margin=round(margin, 4), C=method_c(cs, rs, cj, sh, ci),
                         pairs_meet=[method_b(ci, [cj[i], cj[j]], [sh[i], sh[j]])[0] is not None for i, j in ((0, 1), (0, 2), (1, 2))])
    rng = np.random.default_rng(seed)
    for k in (2, 3, 4, 5):
        t = dict(cases=cases, really_empty=0, really_not_empty=0, A_intervals_though_empty=0, A_repeated_intervals_though_empty=0, A_empty_though_not=0,
                 A_repeated_empty_though_not=0, C_empty_though_not=0, C_possible_though_empty=0, C_not_decided=0, near_ties=0, A_intervals_exact=0, A_repeated_intervals_exact=0)
        boxes, sec = [], 0.
        for _ in range(cases):
            cs, rs, cj, sh = random_case(rng, k)
            ci = Circle(*cs, *rs)
            b, margin = method_b(ci, cj, sh)
            if b is None:
                tie = margin < 1e-6
            else:                                  # not empty, but gone when every shell is thinner by a hair
                tie = method_b(ci, cj, [(lo + 1e-6, hi - 1e-6) for lo, hi in sh])[0] is None
            if tie:
                t["near_ties"] += 1
                continue
            a, a2 = method_a(cs, rs, cj, sh), method_a(cs, rs, cj, sh, True)
            t0 = time.time()
            c, n = method_c(cs, rs, cj, sh, ci)
            sec += time.time() - t0
            boxes.append(n)
            e = b is None
            t["really_empty"] += e
            t["really_not_empty"] += not e
            t["A_intervals_though_empty"] += e and a is not None
            t["A_repeated_intervals_though_empty"] += e and a2 is not None
            t["A_empty_though_not"] += (not e) and a is None
            t["A_repeated_empty_though_not"] += (not e) and a2 is None
            t["C_empty_though_not"] += (not e) and c == "empty"
            t["C_possible_though_empty"] += e and c == "possible"
            t["C_not_decided"] += c == "not decided"
            if not e and a is not None:           # are the intervals of A the exact ones?
                t["A_intervals_exact"] += max(abs(p - q) for x, y in zip(a, b) for p, q in zip(x, y)) < 1e-5
                t["A_repeated_intervals_exact"] += a2 is not None and max(abs(p - q) for x, y in zip(a2, b) for p, q in zip(x, y)) < 1e-5
        t["C_boxes_median_max"] = [int(np.median(boxes)), int(max(boxes))]
        t["C_ms_per_case"] = round(1000 * sec / max(1, len(boxes)), 2)
        out[f"random_{k}_shells"] = {q: (int(v) if isinstance(v, (bool, np.bool_)) else v) for q, v in t.items()}
    return out


if __name__ == "__main__":
    print(json.dumps(main(*map(int, sys.argv[1:])), indent=1))
