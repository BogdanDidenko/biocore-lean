"""Python side of the solver: expressions, rules, search for an example, proofs of emptiness."""
import ctypes
import math
import os
import subprocess

import numpy as np
from scipy.optimize import least_squares

HERE = os.path.dirname(os.path.abspath(__file__))
_so = os.path.join(os.environ.get("ICP_BUILD", "/tmp"), "icp.so")
if not os.path.exists(_so) or os.path.getmtime(_so) < os.path.getmtime(os.path.join(HERE, "icp.cpp")):
    subprocess.check_call(["g++", "-O2", "-std=c++17", "-shared", "-fPIC", "-frounding-math", "-ffp-contract=off", os.path.join(HERE, "icp.cpp"), "-o", _so + str(os.getpid())]); os.replace(_so + str(os.getpid()), _so)   # two scripts may start at once
_lib = ctypes.CDLL(_so)


class E:
    __slots__ = ("op", "a", "b", "c")

    def __init__(self, op, a=None, b=None, c=0.0):
        self.op, self.a, self.b, self.c = op, a, b, c

    def __add__(s, o): return E(2, s, w(o))
    def __radd__(s, o): return E(2, w(o), s)
    def __sub__(s, o): return E(3, s, w(o))
    def __rsub__(s, o): return E(3, w(o), s)
    def __mul__(s, o): return E(4, s, w(o))
    __rmul__ = __mul__
    def __neg__(s): return E(3, w(0), s)


def w(x): return x if isinstance(x, E) else E(0, c=float(x))
def V(i): return E(1, c=i)
def sq(x): return E(5, w(x))
def sub(p, q): return tuple(w(a) - w(b) for a, b in zip(p, q))
def dot(p, q): return p[0] * q[0] + p[1] * q[1] + p[2] * q[2]
def norm2(p): return sq(p[0]) + sq(p[1]) + sq(p[2])


def det(a, b, c):
    a, b, c = (tuple(w(x) for x in v) for v in (a, b, c))
    return a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])


class Net:
    def __init__(self):
        self.lo, self.hi, self.rules = [], [], []

    def var(self, lo, hi):
        self.lo.append(float(lo)); self.hi.append(float(hi))
        return V(len(self.lo) - 1)

    def points(self, n, R, frame=True):
        """n points; the first at 0, the second on the x axis, the third in the plane z = 0, y >= 0."""
        P = []
        for i in range(n):
            if frame and i == 0: P.append((w(0), w(0), w(0)))
            elif frame and i == 1: P.append((self.var(0, R), w(0), w(0)))
            elif frame and i == 2: P.append((self.var(-R, R), self.var(0, R), w(0)))
            else: P.append(tuple(self.var(-R, R) for _ in range(3)))
        return P

    def rule(self, e, lo, hi):
        self.rules.append((e, float(lo), float(hi)))

    def dist(self, p, q, lo, hi):
        self.rule(norm2(sub(p, q)), np.nextafter(lo * lo, -1), np.nextafter(hi * hi, math.inf))

    # ---- to arrays
    def _flat(self, extra=()):
        op, a, b, c, f, l, rl, rh = [], [], [], [], [], [], [], []

        def go(e):
            if e.op == 0: r = (0, 0, 0, e.c)
            elif e.op == 1: r = (1, int(e.c), 0, 0.0)
            elif e.op == 5: r = (5, go(e.a), 0, 0.0)
            else:
                x = go(e.a); r = (e.op, x, go(e.b), 0.0)
            op.append(r[0]); a.append(r[1]); b.append(r[2]); c.append(r[3])
            return len(op) - 1
        for e, lo, hi in list(self.rules) + list(extra):
            f.append(len(op)); l.append(go(e)); rl.append(lo); rh.append(hi)
        I, D = (lambda x: np.array(x, np.int32)), (lambda x: np.array(x, np.float64))
        return I(op), I(a), I(b), D(c), I(f), I(l), D(rl), D(rh)

    def _run(self, extra, seconds, small, split):
        op, a, b, c, f, l, rl, rh = self._flat(extra)
        p = lambda x: x.ctypes.data_as(ctypes.c_void_p)
        lo, hi = np.array(self.lo), np.array(self.hi)
        h1, h2, n = np.zeros(len(lo)), np.zeros(len(lo)), ctypes.c_long()
        r = _lib.icp_solve(len(lo), p(lo), p(hi), len(op), p(op), p(a), p(b), p(c), len(f), p(f), p(l), p(rl), p(rh),
                           ctypes.c_double(seconds), ctypes.c_double(small), int(split), ctypes.byref(n), p(h1), p(h2))
        return r, n.value, (h1, h2)

    def empty(self, extra=(), seconds=10, small=1e-7):
        """(True if proved empty, boxes looked at)."""
        r, n, _ = self._run(extra, seconds, small, True)
        return bool(r), n

    def hull(self, extra=()):
        """Box after propagation without splitting, or None when it is empty."""
        r, _, h = self._run(extra, 0, 0, False)
        return None if r else h

    # ---- an example
    def residual(self, x, extra=()):
        def ev(e):
            o = e.op
            if o == 0: return e.c
            if o == 1: return x[int(e.c)]
            if o == 5: return ev(e.a) ** 2
            p, q = ev(e.a), ev(e.b)
            return p + q if o == 2 else p - q if o == 3 else p * q
        return np.array([max(0., lo - v) - max(0., v - hi) for v, lo, hi in ((ev(e), lo, hi) for e, lo, hi in list(self.rules) + list(extra))])

    def example(self, extra=(), tries=30, rng=None, start=None, tol=1e-7):
        rng = rng or np.random.default_rng(0)
        lo, hi = np.array(self.lo), np.array(self.hi)
        for t in range(tries):
            x0 = start if (start is not None and t == 0) else rng.uniform(lo, hi)
            r = least_squares(self.residual, np.clip(x0, lo + 1e-12, hi - 1e-12), args=(extra,), bounds=(lo - 1e-12, hi + 1e-12), x_scale=1.0, max_nfev=400)
            if np.abs(self.residual(r.x, extra)).max() < tol:
                return r.x
        return None

    def decide(self, extra=(), seconds=10, tries=30, rng=None):
        x = self.example(extra, tries, rng)
        if x is not None: return "possible", x
        e, n = self.empty(extra, seconds)
        return ("empty" if e else "not decided"), n
