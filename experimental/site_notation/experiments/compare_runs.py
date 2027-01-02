"""Two folders of raw results: every value that differs, times of running apart."""
import json, os, sys
def walk(a, b, p=""):
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b)):
            if "seconds" not in k: yield from walk(a.get(k), b.get(k), f"{p}/{k}")
    elif isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
        for i, (x, y) in enumerate(zip(a, b)): yield from walk(x, y, f"{p}/{i}")
    elif a != b: yield p, a, b
for f in sorted(os.listdir(sys.argv[1])):
    q = os.path.join(sys.argv[2], f)
    if not os.path.exists(q): print(f, "only in the first"); continue
    d = list(walk(json.load(open(os.path.join(sys.argv[1], f))), json.load(open(q)))); print(f, "the same" if not d else f"{len(d)} values differ"); [print("  ", *x) for x in d]
