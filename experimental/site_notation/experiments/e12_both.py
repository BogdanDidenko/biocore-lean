
"""E12, added on the author's word: neither matrix forbids the record alone, both together do; the bond length stays a letter."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from net import Net, norm2, sq, sub, w
def rec(pairs=None, geom=True, b=None, share=1):
    net = Net(); n = net.var(1, 99)
    if geom:                       # ends 15 A apart, one atom of the group within 3.5 A of a point 12 A aside
        L = net.var(.5, b); p, q = net.var(0, 400), net.var(0, 400); x = tuple(net.var(-170, 170) for _ in range(3))
        P, Q, T = (w(-7.5), w(0), w(0)), (w(7.5), w(0), w(0)), (w(0), w(12), w(0))
        net.rule(sq(p) - norm2(sub(x, P)), 0, 0); net.rule(sq(q) - norm2(sub(x, Q)), 0, 0)
        net.rule(p + q - L * (n + 1), -1e9, 0); net.rule(norm2(sub(x, T)), 0, 3.5**2)
    if pairs: net.rule(n - 1 - share * pairs, -1e9, 0)   # one piece: n atoms need n-1 links
    return net
d = lambda *a, **k: rec(*a, **k).decide(seconds=10, tries=80, rng=np.random.default_rng(1))[0]
print("pairs alone, 10:", d(10, geom=False)); print("geometry alone, b<=1.6:", d(None, b=1.6)); print("both, b<=1.6:", d(10, b=1.6))
path = 2*math.hypot(7.5, 8.5); print("least path", path, "n from geometry at b=1.6 >=", path/1.6-1, " least mean bond with n<=11:", path/12)
for b in (1.88, 1.90): print("both, b<=", b, d(10, b=b))
print("a pair may join three atoms, b<=1.6:", d(10, b=1.6, share=2), " n<=21, least mean bond", path/22)
