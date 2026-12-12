import BioCore.Strong.Conservation
import BioCore.Strong.Masses
/-!
# BioCore.Strong.ConservationCheck

Axiom C on real molecules. Formulas and charges: ChEBI release 257 (CC BY 4.0), as in
`results/rx_species.tsv`. Every statement is about ANY chain of chemical steps; none says that a
step happens in a cell. False variants are refused by proving their negation; the same claims stated
as true are in `MustFail/ConservationFalse.lean`, which must not compile.
-/
namespace BioCore.Strong.Check
open BioCore BioCore.Strong

def glucose : Species := ⟨"CHEBI:17925 alpha-D-glucose", [(6, 6), (1, 12), (8, 6)]⟩
def pyruvate : Species := ⟨"CHEBI:15361 pyruvate", [(6, 3), (1, 3), (8, 3), (0, -1)]⟩
def dioxygen : Species := ⟨"CHEBI:15379 dioxygen", [(8, 2)]⟩
def water : Species := ⟨"CHEBI:15377 water", [(1, 2), (8, 1)]⟩
def hydron : Species := ⟨"CHEBI:15378 hydron", [(1, 1), (0, 1)]⟩
def phosphate : Species := ⟨"CHEBI:43474 hydrogenphosphate", [(1, 1), (8, 4), (15, 1), (0, -2)]⟩
def caffeine : Species := ⟨"CHEBI:27732 caffeine", [(6, 8), (1, 10), (7, 4), (8, 2)]⟩

/-- Everything inside the boundary: one glucose, water, oxygen and phosphate. Glucose is the only
carbon. -/
def start : FSum := [(1, glucose), (10, water), (10, dioxygen), (2, phosphate)]

/-! ## 1. Yield: carbon -/

/-- An oxidation of glucose to two pyruvate, as a balanced formal sum. That it is balanced is all
that is claimed. -/
def toTwoPyruvate : FSum := [(-1, glucose), (-1, dioxygen), (2, pyruvate), (2, hydron), (2, water)]

theorem toTwoPyruvate_balanced : Balanced toTwoPyruvate := by decide

/-- Two pyruvate from one glucose are not excluded by conservation. -/
theorem two_pyruvate_not_excluded : Chain chemWorld start (start ++ toTwoPyruvate) :=
  Chain.cons ⟨toTwoPyruvate, toTwoPyruvate_balanced, rfl⟩ (Chain.refl _)

/-- **Three or more pyruvate from one glucose are impossible, whatever the pathway**, as long as the
state holds no other carbon. Holds for every end state `b` written with non-negative numbers. -/
theorem three_pyruvate_impossible (b : FSum) (hb : NonNeg 6 b) (c : Int) (hc : 3 ≤ c)
    (m : (c, pyruvate) ∈ b) : ¬ Chain chemWorld start b := by
  intro ch
  have h := yield_bound ch hb m
  have h1 : amount pyruvate.formula 6 = 3 := by decide
  have h2 : net start 6 = 6 := by decide
  rw [h1, h2] at h; omega

/-! ## 2. Charge -/

/-- The glucose oxidation written without its two protons, as it is often written. -/
def endStateNoProtons : FSum := [(2, pyruvate), (12, water), (9, dioxygen), (2, phosphate)]
/-- The same with the two protons. -/
def endStateWithProtons : FSum := [(2, pyruvate), (2, hydron), (12, water), (9, dioxygen), (2, phosphate)]

/-- Refused: the end state without the protons has another charge, so no chain reaches it. -/
theorem end_state_without_protons_impossible : ¬ Chain chemWorld start endStateNoProtons :=
  chem_impossible (q := 0) (by decide)

/-- With the protons, every element and the charge agree with the start. -/
theorem end_state_with_protons_same_amounts : SameAmounts start endStateWithProtons := by decide

/-! ## 3. Mass number: a weighted sum of conserved quantities -/

/-- The mass number of the start (most abundant isotopes). -/
theorem start_mass_number : wnet massNumber start = 872 := by decide

/-- **No chain of chemical steps changes the total mass number.** -/
theorem mass_number_fixed (b : FSum) (ch : Chain chemWorld start b) : wnet massNumber b = 872 := by
  rw [← chain_conserves (weight_conserved massNumber) ch]; exact start_mass_number

/-- Refused: an end state one mass unit heavier. -/
theorem heavier_end_state_impossible : ¬ Chain chemWorld start ((1, hydron) :: endStateWithProtons) :=
  weight_impossible massNumber (by decide)

/-! ## 4. A label: carbon-13 as a quantity of its own -/

/-- Carbon-13, counted separately from carbon. Quantities from 100000 on are isotopes:
`100000 + 1000 * (atomic number) + (mass number)`. -/
def c13 : Qty := 106013

/-- Uniformly labelled glucose, [U-13C6]glucose, and pyruvate with three labelled carbons. The
compositions are those of the ChEBI entries above with carbon-13 in place of carbon. -/
def glucoseU13C : Species := ⟨"alpha-D-glucose, all six carbons carbon-13", [(c13, 6), (1, 12), (8, 6)]⟩
def pyruvate13C3 : Species := ⟨"pyruvate, all three carbons carbon-13", [(c13, 3), (1, 3), (8, 3), (0, -1)]⟩

/-- One labelled glucose; everything else unlabelled (natural carbon-13 is left out: a data assumption). -/
def startLabelled : FSum := [(1, glucoseU13C), (1, glucose), (10, water), (10, dioxygen)]

/-- **The label is conserved**: every end state holds exactly six carbon-13 atoms. -/
theorem label_conserved (b : FSum) (ch : Chain chemWorld startLabelled b) : net b c13 = 6 := by
  rw [← chain_conserves (chem_conserved c13) ch]; decide

/-- Refused: three fully labelled pyruvate (nine labels) from one labelled glucose (six labels),
although there is enough carbon in the state for four pyruvate. -/
theorem nine_labels_from_six_impossible (b : FSum) (hb : NonNeg c13 b) (c : Int) (hc : 3 ≤ c)
    (m : (c, pyruvate13C3) ∈ b) : ¬ Chain chemWorld startLabelled b := by
  intro ch
  have h := yield_bound ch hb m
  have h1 : amount pyruvate13C3.formula c13 = 3 := by decide
  have h2 : net startLabelled c13 = 6 := by decide
  rw [h1, h2] at h; omega

/-! ## 5. A reported number: the calculated mass of an ion -/

/-- Protonated caffeine, [M+H]+: the ChEBI composition of caffeine plus one hydron. -/
def caffeineH : Species := ⟨"caffeine, protonated", caffeine.formula ++ hydron.formula⟩

/-- A mass in nano-u agrees with a value reported to four decimals (in units of 0.0001 u) when it
rounds to it; `slack` (in nu) covers the rounding of the mass table. -/
def RoundsTo4 (massNu reported slack : Int) : Prop :=
  reported * 100000 - 50000 - slack ≤ massNu ∧ massNu ≤ reported * 100000 + 50000 + slack

instance (m r s : Int) : Decidable (RoundsTo4 m r s) := by unfold RoundsTo4; infer_instance

/-- The mass of the ion in the table, in nano-u (195.087652026 u). -/
theorem caffeineH_mass : wsum monoMass caffeineH.formula = 195087652026 := by decide

/-- "Calculated for C8H11N4O2+: 195.0877" is right (25 atoms, so a slack of 13 nu). -/
theorem caffeineH_calc_ok : RoundsTo4 (wsum monoMass caffeineH.formula) 1950877 13 := by decide

/-- Refused: 195.0882, the value obtained when the mass of a hydrogen atom is added instead of the
mass of a proton (the electron is forgotten). -/
theorem caffeineH_calc_wrong_refused : ¬ RoundsTo4 (wsum monoMass caffeineH.formula) 1950882 13 := by decide

end BioCore.Strong.Check
