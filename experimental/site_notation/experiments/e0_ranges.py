"""E0: do the tested structures obey ranges taken from other structures?"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import Mol, ROCHA, SITES, look, ranges  # noqa: E402

if __name__ == "__main__":
    cal = ranges(); R = cal["ranges"]; out = dict(calibration=cal["used"], failed=cal["failed"], kinds=len(R), entries={})
    for c in SITES + ROCHA:
        m = Mol(c); tot = nokey = 0; worst = []; miss = {w: 0 for w in ("0", "0.05", "0.1", "0.2")}
        for a, b, k in m.local_pairs():
            r = look(R, m, a, b, k)
            if r is None: nokey += 1; continue
            tot += 1; d = m.d(a, b); v = max(r[0] - d, d - r[1])
            for w in miss: miss[w] += v > float(w)
            if v > 0: worst.append((round(v, 3), m.name(a), m.name(b), round(d, 3), r))
        out["entries"][c] = dict(atoms=m.n, pairs=tot, without_range=nokey, outside=miss, share_outside_percent={w: round(100 * v / tot, 3) for w, v in miss.items()}, worst=sorted(worst, reverse=True)[:5])
    print(json.dumps(out, indent=1))
