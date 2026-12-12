import BioCore.Strong.Duplex
/-!
# BioCore.Strong.DuplexCheck

Chargaff's first rule on an ILLUSTRATION (not a sequence from a publication).
-/
namespace BioCore.Strong.Check
open BioCore.Strong

/-- 5'-ATGC-3' with its partner has two A and two T. -/
theorem duplex_example : ncount .A [.A, .T, .G, .C] + ncount .A (partner [.A, .T, .G, .C]) = 2 := by decide

/-- The rule holds for this duplex. -/
example : ncount .A [.A, .T, .G, .C] + ncount .A (partner [.A, .T, .G, .C])
    = ncount .T [.A, .T, .G, .C] + ncount .T (partner [.A, .T, .G, .C]) :=
  (chargaff_duplex _).1

end BioCore.Strong.Check
