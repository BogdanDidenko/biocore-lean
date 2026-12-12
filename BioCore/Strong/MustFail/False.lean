import BioCore.Strong.All
/-!
# BioCore.Strong.MustFail.False

This file must NOT compile. Each `example` states as true a false variant that the library refuses;
`decide` reports each one as false. Seventeen claims, seventeen errors expected.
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
/- 5. albumin has an even number of cysteines -/
example : (cysPositions albumin 1).length % 2 = 0 := by decide
/- 6. C6H13O6 has an even parity sum -/
example : wsum valenceParity [(6, 6), (1, 13), (8, 6)] % 2 = 0 := by decide
/- 7. methionine to tryptophan is a single-nucleotide substitution -/
example : snvB standardCode AA.M AA.W = true := by decide +kernel
/- 8. codon CGC is one substitution away from a tryptophan codon -/
example : codonSnvB standardCode (RNt.C, RNt.G, RNt.C) AA.W = true := by decide +kernel
/- 9. residue 175 of TP53 is histidine -/
example : Genes.Chain.TP53.protein.getD 174 AA.A = AA.H := by decide +kernel
/- 10. net ATP synthesis does not gain phosphoanhydride bonds -/
example : ydot 8 anhydride atpSynthesis ≤ 0 := by decide
/- 11. fifteen doublings reach a million-fold -/
example : (1000000 : Nat) ≤ 2 ^ 15 := by decide
/- 12. a specificity constant can be reported in M s^-1 -/
example : Admissible (.div kcat km) (.atom "reported value in M s^-1" ⟨-3, 0, -1, 1⟩) := by decide
/- 13. the Michaelis-Menten equation holds with KM as a mass concentration -/
example : Admissible v (.div (.mul vmax s) (.add (.atom "KM in mg per ml" Dim.massConc) s)) := by decide

/- 14. seven crossings from outside end outside (rhodopsin with both termini extracellular) -/
example : Side.outside.after 7 = .outside := by decide
/- 15. twelve crossings from the cytoplasm end extracellular (CFTR C-terminus outside) -/
example : Side.inside.after 12 = .outside := by decide
/- 16. a 4-nt deletion leaves a complete CDS (33 nt -> 27 + 4 nt) -/
example : 3 * (10 + 1) = 3 * (8 + 1) + 4 := by decide
/- 17. a duplex of ATGC has three A in total -/
example : ncount .A [.A, .T, .G, .C] + ncount .A (partner [.A, .T, .G, .C]) = 3 := by decide

end BioCore.Strong.Check
