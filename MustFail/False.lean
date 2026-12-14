module

public import BioCoreTest.Bridge.ConservationTests
public import BioCoreTest.Bridge.MassTests
public import BioCoreTest.Chemistry.Stoichiometry.CertificateTests
/-!

# This file must NOT compile

Each `example` states as true a false variant that the library refuses. 18 claims, an error expected at
each. It is not part of any build target; run `lake env lean MustFail/False.lean`.
-/

@[expose] public section

set_option maxRecDepth 100000

namespace BioCoreTest.Bridge
open Matrix BioCore BioCore.Bridge

/- 1. glucose oxidation to pyruvate written without its protons is balanced -/
example : FSum.IsBalanced [(-1, glucose), (-1, dioxygen), (2, pyruvate), (2, water)] := by decide
/- 2. the end state without protons has the charge of the start -/
example : net (ofAmounts sp start) 0 = net (ofAmounts sp endNoProtons) 0 := by decide
/- 3. three pyruvate are within the carbon budget of one glucose -/
example : net (ofAmounts sp ![0, 3, 0, 0, 0, 0, 0, 0]) 6 ≤ net (ofAmounts sp start) 6 := by decide
/- 4. three fully labelled pyruvate are within the label budget of one labelled glucose -/
example : net (ofAmounts sp ![0, 0, 0, 0, 0, 0, 0, 3]) c13 ≤ net (ofAmounts sp startLabelled) c13 := by decide
/- 5. glucose to glucose 6-phosphate alone gains no phosphorus -/
example : net (ofAmounts sp2 glcToG6pAlone) 15 = 0 := by decide

end BioCoreTest.Bridge

namespace BioCoreTest.Mass
open BioCore

/- 6. the calculated mass of protonated caffeine is 195.0882 -/
example : Nano.Agrees Nano.isoMass Nano.stdAllowance caffeineH ⟨195088150000, 195088250000⟩ := by decide +kernel
/- 7. lactate can hold four carbon-13 atoms -/
example : 0 ≤ amount (substitute lactate c13 4) 6 := by decide
/- 8. six carbon-13 and two nitrogen-15 shift a mass by 8.0100 u -/
example : Nano.labelShift [(c13, 6), (isoKey 7 15, 2)] = 8010000000 := by decide
/- 9. mature insulin keeps the six hydrogen atoms of its disulfide cysteines -/
example : amount insulinFormula 1 = 389 := by decide +kernel
/- 10. 5807.6 (the average mass) agrees with the monoisotopic mass of insulin -/
example : Nano.Agrees Nano.isoMass Nano.stdAllowance insulinFormula ⟨5807550000000, 5807650000000⟩ := by decide +kernel
/- 11. every row of the UniProt modification table agrees with its formula -/
example : ∀ r ∈ ptmTable, RowAgrees r := by decide +kernel
/- 12. a carbon-13 atom adds exactly 1.0000 u: lactate with one carbon-13 at m/z 90.0244 -/
example : Nano.Agrees Nano.isoMass Nano.softAllowance (substituteAll lactate [(c13, 1)]) ⟨90024350000, 90024500000⟩ := by
  decide +kernel
/- 13. one phosphate group adds 80.000 u -/
example : Nano.Agrees Nano.isoMass Nano.softAllowance phosphoryl ⟨79998500000, 80001500000⟩ := by decide +kernel
/- 14. two masses that differ by the phosphate mass are refuted as a pair -/
example : Nano.Misses Nano.isoMass Nano.softAllowance phosphoryl
    ⟨1079965500000 - 1000001000000, 1079967000000 - 999999500000⟩ := by decide +kernel

end BioCoreTest.Mass

namespace BioCoreTest.Chemistry.Stoichiometry
open Matrix

/- 15. one glucose and three pyruvate with three hydrons hold the same carbon (real amounts) -/
example : (A *ᵥ ![1, 0, 0, 0, 0, 0]) 0 = (A *ᵥ ![0, 3, 3, 0, 0, 0]) 0 := by
  norm_num [A, mulVec, dotProduct, Fin.sum_univ_succ]
/- 16. three fully labelled lactate are within the carbon-13 budget (real amounts) -/
example : (A *ᵥ ![0, 0, 0, 0, 0, 3]) 4 ≤ (A *ᵥ start) 4 := by
  norm_num [A, start, mulVec, dotProduct, Fin.sum_univ_succ]
/- 17. one unlabelled and two labelled lactate satisfy the fraction row -/
example : (M *ᵥ ![1, 2]) 0 ≤ c 0 := by
  norm_num [M, c, mulVec, dotProduct, Fin.sum_univ_succ]
/- 18. overlapping ratio intervals exclude a shared factor: 2 * 1 < 3 * (1 / 2) -/
example : (2 : ℝ) * 1 < 3 * (1 / 2) := by norm_num

end BioCoreTest.Chemistry.Stoichiometry
