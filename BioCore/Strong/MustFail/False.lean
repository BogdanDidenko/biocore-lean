import BioCore.Strong.All
/-!
# BioCore.Strong.MustFail.False

This file must NOT compile. Each `example` states as true a false variant that the library refuses;
`decide` reports each one as false. Nine claims, nine errors expected.
-/
set_option maxRecDepth 100000
namespace BioCore.Strong.Check
open BioCore BioCore.Strong

/- 1. glucose oxidation to pyruvate written without its protons is balanced -/
example : Balanced [(-1, glucose), (-1, dioxygen), (2, pyruvate), (2, water)] := by decide
/- 2. the end state without protons has the atoms and charge of the start -/
example : SameAmounts start endStateNoProtons := by decide
/- 3. an end state with one more hydron has the same mass number -/
example : wnet massNumber ((1, hydron) :: endStateWithProtons) = 872 := by decide
/- 4. the calculated mass of protonated caffeine is 195.0882 -/
example : RoundsTo4 (wsum monoMass caffeineH.formula) 1950882 13 := by decide
/- 5. methionine to tryptophan is a single-nucleotide substitution -/
example : snvB standardCode AA.M AA.W = true := by decide +kernel
/- 6. codon CGC is one substitution away from a tryptophan codon -/
example : codonSnvB standardCode (RNt.C, RNt.G, RNt.C) AA.W = true := by decide +kernel
/- 7. residue 175 of TP53 is histidine -/
example : Genes.Chain.TP53.protein.getD 174 AA.A = AA.H := by decide +kernel
/- 8. glucose to glucose 6-phosphate alone gains no phosphorus -/
example : ydot 8 phosphorus glcToG6pAlone ≤ 0 := by decide
/- 9. a 4-nt deletion leaves a complete CDS (33 nt -> 27 + 4 nt) -/
example : 3 * (10 + 1) = 3 * (8 + 1) + 4 := by decide

end BioCore.Strong.Check
