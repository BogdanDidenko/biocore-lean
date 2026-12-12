import BioCore.Strong.Topology
/-!
# BioCore.Strong.TopologyCheck

Real material: UniProtKB release 2026_04, topology features (Topological domain, Transmembrane)
retrieved from rest.uniprot.org on 2026-12-12.

* P02699 (bovine rhodopsin, entry version 232): N-terminal domain 1-36 Extracellular, 7 Transmembrane
  segments, C-terminal domain 309-348 Cytoplasmic.
* P13569 (human CFTR, entry version 287): N-terminal domain 1-77 Cytoplasmic, 12 Transmembrane
  segments, C-terminal domain 1152-1480 Cytoplasmic.

Cytoplasmic = `inside`, Extracellular = `outside`.
-/
namespace BioCore.Strong.Check
open BioCore.Strong

/-- Domain sides of P02699 in chain order, as annotated. -/
def rhodopsinSides : List Side := [.outside, .inside, .outside, .inside, .outside, .inside, .outside, .inside]
/-- Domain sides of P13569 in chain order, as annotated. -/
def cftrSides : List Side := [.inside, .outside, .inside, .outside, .inside, .outside, .inside, .outside, .inside, .outside, .inside, .outside, .inside]

/-- The annotations are internally consistent: the sides alternate. -/
theorem rhodopsin_alternates : alternates rhodopsinSides = true := by decide
theorem cftr_alternates : alternates cftrSides = true := by decide
theorem rhodopsin_domains : rhodopsinSides.length = 7 + 1 := by decide
theorem cftr_domains : cftrSides.length = 12 + 1 := by decide

/-- Seven crossings from the extracellular side end in the cytoplasm, as annotated. -/
theorem rhodopsin_C_inside : Side.outside.after 7 = .inside := by decide

/-- **Refused: "rhodopsin has seven transmembrane helices and both termini extracellular."** -/
theorem rhodopsin_both_outside_impossible : Side.outside.after 7 ≠ .outside :=
  odd_crossings_same_side_impossible .outside 7 (by decide)

/-- **Refused: "CFTR has twelve transmembrane segments, N-terminus cytoplasmic, C-terminus
extracellular."** -/
theorem cftr_C_outside_impossible : Side.inside.after 12 ≠ .outside := by decide

end BioCore.Strong.Check
