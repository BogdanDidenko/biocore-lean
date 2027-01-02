"""The claims "impossible" of E4 and E10 again: z3 and codac on the same rules, and a long random search for a counterexample."""
import json, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from e1_e2_solver import to_codac, to_z3  # noqa: E402
from e4_shape import ring  # noqa: E402

if __name__ == "__main__":
    out = {}
    for tol, direct in ((2, False), (2, True), (4, True)):
        net, P, D = ring(tol, direct=direct)
        for d in D: net.rule(d, -.05, .05)
        rng = np.random.default_rng(77); best = np.inf
        for _ in range(400):
            from scipy.optimize import least_squares
            lo, hi = np.array(net.lo), np.array(net.hi); r = least_squares(net.residual, rng.uniform(lo, hi), bounds=(lo - 1e-12, hi + 1e-12), max_nfev=300); best = min(best, float(np.abs(net.residual(r.x)).max()))
        out[f"flat ring, angles within {tol}, {'directions' if direct else 'distances'}"] = dict(z3=to_z3(net, 40), codac=to_codac(net, 60), least_violation_in_400_searches=round(best, 4))
    print(json.dumps(out, indent=1))
