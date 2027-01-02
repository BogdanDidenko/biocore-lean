"""E1: our solver against codac and z3 on random problems, and the published example. E2: degenerate cases."""
import json
import math
import os
import sys
import time

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from net import Net, det, dot, norm2, sq, sub, w  # noqa: E402


def to_z3(net, seconds):
    """Exact decision by z3 (nonlinear real arithmetic); bounds are passed as exact fractions."""
    import z3
    from fractions import Fraction
    q = lambda x: z3.RealVal(str(Fraction(float(x))))
    X = [z3.Real(f"x{i}") for i in range(len(net.lo))]
    s = z3.SolverFor("QF_NRA"); s.set("timeout", int(1000 * seconds))

    def ev(e):
        if e.op == 0: return q(e.c)
        if e.op == 1: return X[int(e.c)]
        if e.op == 5: a = ev(e.a); return a * a
        a, b = ev(e.a), ev(e.b)
        return a + b if e.op == 2 else a - b if e.op == 3 else a * b
    for x, l, h in zip(X, net.lo, net.hi): s.add(x >= q(l), x <= q(h))
    for e, l, h in net.rules:
        v = ev(e)
        if not math.isinf(l): s.add(v >= q(l))
        if not math.isinf(h): s.add(v <= q(h))
    return {"sat": "possible", "unsat": "empty"}.get(str(s.check()), "not decided")


def to_codac(net, seconds):
    """Emptiness by codac's own contractors and our splitting loop around them (the arithmetic is theirs)."""
    import codac
    n = len(net.lo); x = codac.VectorVar(n)

    def ev(e):
        if e.op == 0: return e.c
        if e.op == 1: return x[int(e.c)]
        if e.op == 5: return codac.sqr(ev(e.a))
        a, b = ev(e.a), ev(e.b)
        return a + b if e.op == 2 else a - b if e.op == 3 else a * b
    cs = [codac.CtcInverse(codac.AnalyticFunction([x], ev(e)), codac.Interval(l, h)) for e, l, h in net.rules]
    st, t0 = [codac.IntervalVector([[l, h] for l, h in zip(net.lo, net.hi)])], time.time()
    while st:
        if time.time() - t0 > seconds: return "not decided"
        b = st.pop()
        for _ in range(6):
            v = b.volume() if not b.is_empty() else 0
            for c in cs:
                b = c.contract(b) if not b.is_empty() else b
            if b.is_empty(): break
        if b.is_empty(): continue
        if b.max_diam() < 1e-6: return "not decided"
        st.extend(b.bisect(b.max_diam_index()))
    return "empty"


def random_problem(rng, possible):
    n = int(rng.integers(4, 7)); X = rng.uniform(-2, 2, (n, 3)); net = Net(); P = net.points(n, 8.0)
    for i in range(n):
        for j in range(i + 1, n):
            if rng.random() < .85:
                d = float(np.linalg.norm(X[i] - X[j])); u = float(rng.uniform(.02, .3))
                net.dist(P[i], P[j], max(0, d - u), d + u)
    if not possible:            # one or two distances changed by 0.3 to 1.5
        for _ in range(int(rng.integers(1, 3))):
            k = int(rng.integers(len(net.rules))); e, l, h = net.rules[k]
            s = float(rng.uniform(.3, 1.5)) * (1 if rng.random() < .5 else -1); a, b = max(0, math.sqrt(max(0, l)) + s), max(.01, math.sqrt(h) + s)
            net.rules[k] = (e, a * a, b * b)
    return net, n


def e1(cases, seconds=3):
    rng = np.random.default_rng(11); tab, clash, und = {}, [], dict(ours=0, z3=0, codac=0); t = dict(ours=0., z3=0., codac=0.)
    for k in range(cases):
        net, n = random_problem(rng, k % 2 == 0)
        t0 = time.time(); a = net.decide(seconds=seconds, tries=25, rng=rng)[0]; t["ours"] += time.time() - t0
        t0 = time.time(); z = to_z3(net, seconds); t["z3"] += time.time() - t0
        t0 = time.time(); c = to_codac(net, seconds); t["codac"] += time.time() - t0
        tab[f"{a}|{z}|{c}"] = tab.get(f"{a}|{z}|{c}", 0) + 1
        for m, v in (("ours", a), ("z3", z), ("codac", c)): und[m] += v == "not decided"
        if {"possible", "empty"} <= {a, z, c}: clash.append(dict(case=k, ours=a, z3=z, codac=c))
        if k % 2 == 0 and "empty" in (a, z, c): clash.append(dict(case=k, built_possible=True, ours=a, z3=z, codac=c))
    return dict(cases=cases, answers_ours_z3_codac=tab, contradictions=clash, not_decided=und, seconds={m: round(v, 1) for m, v in t.items()})


def e2():
    out = []

    def case(name, truth, net, seconds=8):
        t0 = time.time(); a = net.decide(seconds=seconds)[0]
        out.append(dict(case=name, truth=truth, answer=a, right=a == truth, wrong=a not in (truth, "not decided"), seconds=round(time.time() - t0, 2)))

    def eq(n, d, slack):
        net = Net(); P = net.points(n, 3.0)
        for i in range(n):
            for j in range(i + 1, n): net.dist(P[i], P[j], d - slack, d + slack)
        return net
    case("four points, all distances 1", "possible", eq(4, 1, 0)); case("five points, all distances 1", "empty", eq(5, 1, 0))
    case("five points, all distances 1, slack 0.1", "empty", eq(5, 1, .1)); case("six points, all distances 1, slack 0.1", "empty", eq(6, 1, .1))
    for g, truth in ((0, "possible"), (1e-3, "empty"), (1e-6, "empty"), (1e-9, "empty")):
        net = Net(); P = net.points(3, 5.0); net.dist(P[0], P[1], 2 + g, 2 + g); net.dist(P[0], P[2], 1, 1); net.dist(P[1], P[2], 1, 1)
        case(f"two spheres of radius 1, centres 2 + {g}", truth, net)
    for h, truth in ((0, "possible"), (.001, "possible"), (-.001, "empty"), (-.00001, "empty")):
        net = Net(); P = net.points(4, 5.0)      # unit triangle and a point at the same distance from all corners
        for i in range(3):
            for j in range(i + 1, 3): net.dist(P[i], P[j], 1, 1)
        r = 1 / math.sqrt(3) + h
        for i in range(3): net.dist(P[i], P[3], r - 1e-12, r + 1e-12)
        case(f"flat star, arms {h:+} from flat", truth, net)
    net = Net(); P = net.points(5, 12.0)
    for i in range(5):
        for j in range(i + 1, 5): net.dist(P[i], P[j], j - i, j - i)
    case("five atoms in one line, exact", "possible", net)
    net = Net(); P = net.points(5, 12.0)
    for i in range(5):
        for j in range(i + 1, 5): net.dist(P[i], P[j], j - i + (.01 if (i, j) == (0, 4) else 0), j - i + (.01 if (i, j) == (0, 4) else 0))
    case("the same, ends 0.01 too far", "empty", net)
    net = eq(4, 1, .01); net.rules = net.rules * 5; case("every rule five times", "possible", net)
    net = eq(4, 1, .01); net.rule(norm2(sub((w(0),) * 3, net_pt(net, 1))), 4, 5); case("one distance both 1 and 2", "empty", net)
    net = Net(); P = net.points(4, 1e6)
    for i in range(4):
        for j in range(i + 1, 4): net.dist(P[i], P[j], 1e5, 2e5)
    case("size 100000", "possible", net)
    net = Net(); P = net.points(5, 1e-5)
    for i in range(5):
        for j in range(i + 1, 5): net.dist(P[i], P[j], .95e-6, 1.05e-6)
    case("size 0.000001, five points", "empty", net)
    for wd in (1e-1, 1e-4, 1e-8):
        net = eq(5, 1, .05); net.rule(det(*[sub(P2, pt0()) for P2 in (net_pt(net, 1), net_pt(net, 2), net_pt(net, 3))]), -wd, wd); case(f"five points and flat within {wd}", "empty", net)
    # order of rules
    rng = np.random.default_rng(3); ans = []
    for k in range(12):
        net, _ = random_problem(np.random.default_rng(100 + k), k % 2 == 0); base = net.decide(seconds=5)[0]
        for _ in range(4):
            rng.shuffle(net.rules); ans.append((base, net.decide(seconds=5)[0]))
    clash = sum({a, b} == {"possible", "empty"} for a, b in ans); changed = sum(a != b for a, b in ans)
    return dict(cases=out, wrong=[c for c in out if c["wrong"]], not_decided=[c["case"] for c in out if c["answer"] == "not decided"],
                order=dict(shuffled=len(ans), contradictions=clash, changed_only_between_decided_and_not=changed - clash))


def pt0(): return (w(0), w(0), w(0))


def net_pt(net, i):
    """Point i of a net made by `points` (the frame rule gives the numbering of the unknowns)."""
    from net import V
    if i == 0: return pt0()
    if i == 1: return (V(0), w(0), w(0))
    if i == 2: return (V(1), V(2), w(0))
    return tuple(V(3 + 3 * (i - 3) + k) for k in range(3))


def published():
    """Alves and Lavor 2026, example in three dimensions: bounds of the three radii by proof from outside."""
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "comparison", "alves_lavor_2026"))
    import compare
    cs, rs, cj, sh = compare.paper_example(); net = Net(); x = tuple(net.var(-12, 12) for _ in range(3)); pt = lambda c: tuple(w(v) for v in c)
    for c, r in zip(cs, rs): net.dist(x, pt(c), r, r)
    for c, (l, h) in zip(cj, sh): net.dist(x, pt(c), l, h)
    res = []
    for c, (l, h) in zip(cj, sh):
        e = norm2(sub(x, pt(c)))
        a, b = l, (l + h) / 2
        ends = []
        for side in (0, 1):
            good, bad = None, (l if side == 0 else h)
            inside = net.example(); d = math.sqrt(sum((inside[k] - c[k]) ** 2 for k in range(3))); good = d
            for _ in range(30):
                m = (good + bad) / 2; ex = [(e, 0, m * m)] if side == 0 else [(e, m * m, 1e9)]
                if net.empty(ex, 5)[0]: bad = m
                else: good = m
            ends.append(round(bad, 4))
        res.append(ends)
    return dict(ours=res, printed=[[4.2, 4.569], [6.023, 6.2], [7.722, 7.776]])


def three_shells():
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "comparison", "alves_lavor_2026"))
    import compare
    cs, rs, cj, sh = compare.three_shells(); net = Net(); x = tuple(net.var(-5, 5) for _ in range(3)); pt = lambda c: tuple(w(v) for v in c)
    for c, r in zip(cs, rs): net.dist(x, pt(c), r, r)
    for c, (l, h) in zip(cj, sh): net.dist(x, pt(c), l, h)
    return dict(ours=net.decide(seconds=5)[0], z3=to_z3(net, 20), codac=to_codac(net, 20), proved_in_lean="empty")


if __name__ == "__main__":
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    print(json.dumps(dict(published=published(), three_shells=three_shells(), e2=e2(), e1=e1(n)), indent=1))
