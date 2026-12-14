"""Generate BioCoreTest/Audit.lean: `#print axioms` for every named theorem of the kernel, the data layer,
the theory layer, the bridge, the site and damage libraries and the tests. Run from the repository root:
    python tools/gen_audit.py
    lake env lean BioCoreTest/Audit.lean > audit.txt
The reaction library has its own record, results/rx_axioms_audit.txt."""
import pathlib, re
root = pathlib.Path(".")

def theorem_names(path):
    ns, out = [], []
    for line in path.read_text(encoding="utf-8").split("\n"):
        m = re.match(r"namespace\s+(\S+)", line)
        if m: ns.append(m.group(1)); continue
        m = re.match(r"end\s+(\S+)\s*$", line)
        if m and ns and ns[-1] == m.group(1): ns.pop(); continue
        m = re.match(r"(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?(theorem|lemma)\s+(\S+)", line)
        if m: out.append(".".join(ns + [m.group(2)]))
    return out

files = sorted(p for p in (root / "BioCore").rglob("*.lean") if "Reactions" not in p.parts)
files += sorted(p for p in (root / "BioCoreTest").rglob("*.lean") if p.name != "Audit.lean")
body = "".join("import " + str(p)[:-5].replace("/", ".") + "\n" for p in files)
body += ("/-!\n`#print axioms` for every named theorem outside the reaction library. GENERATED (tools/gen_audit.py).\n"
         "Expected: no axiom, or only `propext`, `Classical.choice`, `Quot.sound`.\n-/\n")
n = 0
for p in files:
    names = theorem_names(p)
    n += len(names)
    body += f"\n-- {p} ({len(names)})\n" + "".join(f"#print axioms {x}\n" for x in names)
(root / "BioCoreTest" / "Audit.lean").write_text(body, encoding="utf-8")
print(len(files), "files,", n, "theorems")
