"""Regenerates BioCoreMaterial/Tables/Masses.lean from the python package `periodictable` (pip install periodictable).
For each element: the natural isotope of highest abundance, its mass number and its mass in nano-u."""
import periodictable as pt, periodictable.constants as pc
rows = []
for el in pt.elements:
    if el.number == 0: continue
    isos = [(el[i].abundance or 0, i, el[i].mass) for i in el.isotopes]
    isos = [x for x in isos if x[0] > 0]
    if not isos: continue
    ab, A, m = max(isos)
    rows.append((el.number, el.symbol, A, round(m * 1e9)))
print("electron mass in nu:", round(pc.electron_mass * 1e9))
for r in rows: print(*r)
