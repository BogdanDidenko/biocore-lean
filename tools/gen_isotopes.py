"""Generate BioCoreMaterial/Tables/Isotopes.lean: masses of selected heavy stable isotopes in nano-u.
Source: python package periodictable (AME 2020, Wang et al. 2021, Chinese Physics C 45, 030003).
Key of an isotope: 100000 + 1000 * Z + A."""
import periodictable as pt, sys
def to_module(text):
    """Lean module header: `module`, `public import`, and `@[expose] public section` after the header comment."""
    lines = text.split("\n"); out = ["module", ""]; i = 0
    while i < len(lines) and (lines[i].startswith("import ") or lines[i].strip() == ""):
        if lines[i].startswith("import "): out.append("public " + lines[i])
        i += 1
    if i < len(lines) and lines[i].startswith("/-!"):
        while True:
            out.append(lines[i])
            if lines[i].rstrip().endswith("-/"): i += 1; break
            i += 1
    out += ["", "@[expose] public section", ""]
    while i < len(lines) and lines[i].strip() == "": i += 1
    return "\n".join(out + lines[i:])

ISO=[("H",2),("C",13),("N",15),("O",17),("O",18),("S",33),("S",34)]
rows=[]
for sym,A in ISO:
    el=getattr(pt,sym); iso=el[A]
    rows.append((100000+1000*el.number+A, el.number, A, round(iso.mass*1e9), f"{sym}-{A}", iso.mass))
out=[]
out.append("import BioCoreMaterial.Tables.Masses")
out.append("/-!\n# BioCoreMaterial.Tables.Isotopes\n\nGENERATED DATA (tools/gen_isotopes.py). Masses of selected heavy stable isotopes in nano-u, rounded to\nthe nearest integer (rounding error at most 0.5 nu per atom). An isotope of element `Z` with mass number `A`\nhas the quantity key `100000 + 1000 * Z + A`; the plain element key `Z` stands for the most abundant isotope\n(see `Masses`).\n\nSource: python package `periodictable` " + pt.__version__ + " (AME 2020 atomic mass evaluation, Wang et al. 2021, Chinese\nPhysics C 45, 030003).\n\nThese are data. The kernel checks what follows from them, not that they are the true masses.\n-/\nnamespace BioCore\n")
out.append("/-- Key of the isotope of element `z` with mass number `a`. -/\ndef isoKey (z a : Nat) : Qty := 100000 + 1000 * z + a\n")
out.append("/-- The heavy isotopes in the table: (key, element, mass number). -/\ndef heavyIsotopes : List (Qty × Qty × Int) := [" + ", ".join(f"({k}, {z}, {a})" for k,z,a,_,_,_ in rows) + "]\n")
out.append("/-- Mass in nano-u: the heavy isotopes of the table, otherwise `Nano.monoMass`. -/\ndef Nano.isoMass : Qty → Int")
for k,z,a,m,nm,_ in rows: out.append(f"  | {k} => {m}  -- {nm}")
out.append("  | q => Nano.monoMass q\n")
out.append("/-- Mass number: the heavy isotopes of the table, otherwise `massNumber`. -/\ndef isoMassNumber : Qty → Int")
for k,z,a,m,nm,_ in rows: out.append(f"  | {k} => {a}  -- {nm}")
out.append("  | q => massNumber q\n")
out.append("/-- The element an isotope key belongs to; an element key is its own element. -/\ndef elementOf : Qty → Qty")
for k,z,a,m,nm,_ in rows: out.append(f"  | {k} => {z}  -- {nm}")
out.append("  | q => q\n")
out.append("end BioCore")
open(sys.argv[1],"w").write(to_module("\n".join(out)+"\n"))
