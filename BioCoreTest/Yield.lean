module

public import BioCore.Theory.Yield
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Tactic.NormNum
public import Mathlib.Tactic.FinCases

/-!

# Tests: weighted conservation and degree-of-reduction bounds

Neutral species (columns): D-glucopyranose C6H12O6 (CHEBI:4167);
ethanol C2H6O (CHEBI:16236); carbon dioxide CO2 (CHEBI:16526);
water H2O (CHEBI:15377). The false-variant test additionally includes
dioxygen O2 (CHEBI:15379).

Formulas and charges checked on the primary ChEBI entries, 2027-01-01:
https://www.ebi.ac.uk/chebi/CHEBI:4167
https://www.ebi.ac.uk/chebi/CHEBI:16236
https://www.ebi.ac.uk/chebi/CHEBI:16526
https://www.ebi.ac.uk/chebi/CHEBI:15377
https://www.ebi.ac.uk/chebi/CHEBI:15379

The chosen amount vectors are illustrations, not measured yields.
The counterexample is a formal Law C amount-vector balance only; it
does not assert the proposed change is chemically realizable.
No columns for other species are included.

-/

@[expose] public section

namespace BioCoreTest.Yield

open Matrix Relation BioCore.Chemistry.Stoichiometry

/-- Rows: carbon, hydrogen, oxygen, nitrogen and charge. -/
def A : Matrix (Fin 5) (Fin 4) ℝ :=
  !![6, 2, 1, 0;
     12, 6, 0, 2;
     6, 1, 2, 1;
     0, 0, 0, 0;
     0, 0, 0, 0]

/-- Degree-of-reduction row for the declared elemental and charge coordinates. -/
def w : Fin 5 → ℝ := ![4, 1, -2, -3, -1]

/-- One unit of declared glucose at the start, with no other nonzero amounts. -/
def start : Fin 4 → ℝ := ![1, 0, 0, 0]

/-- Within these four species, no observed ethanol amount exceeds two
along any admissible chain from the declared start. -/
theorem ethanol_ceiling {r : (Fin 4 → ℝ) → (Fin 4 → ℝ) → Prop}
    (hr : IsAdmissible A r) {b : Fin 4 → ℝ} {y : ℝ}
    (h : ReflTransGen r start b) (hy : Observed (Pi.single 1 y) b) : y ≤ 2 := by
  have hw : ∀ i, 0 ≤ (w ᵥ* A) i := by
    intro i
    fin_cases i <;> norm_num [A, w, vecMul, dotProduct, Fin.sum_univ_succ]
  have hq : 0 < (w ᵥ* A) 1 := by
    norm_num [A, w, vecMul, dotProduct, Fin.sum_univ_succ]
  have hs : ∀ i : Fin 4, i ≠ 0 → (w ᵥ* A) i = 0 ∨ start i = 0 := by
    intro i hi
    fin_cases i
    · exact (hi rfl).elim
    · exact Or.inr (by norm_num [start])
    · exact Or.inr (by norm_num [start])
    · exact Or.inr (by norm_num [start])
  have hbound := (yield_ceiling_by_electron_balance A r w hr hw start b h).2
    0 1 y hq hs hy
  norm_num [A, w, start, vecMul, dotProduct, Fin.sum_univ_succ] at hbound
  exact hbound

/-- Additional fifth column: neutral dioxygen, with reduction weight -4. -/
def AWithOxygen : Matrix (Fin 5) (Fin 5) ℝ :=
  !![6, 2, 1, 0, 0;
     12, 6, 0, 2, 0;
     6, 1, 2, 1, 2;
     0, 0, 0, 0, 0;
     0, 0, 0, 0, 0]

/-- Dropping the non-negativity hypothesis for species weights is invalid.
The fifth species is absent initially and the claimed ethanol amount
exceeds two. Both endpoint vectors are non-negative and their elemental
and charge totals agree. This is a Law C witness, not a pathway. -/
theorem oxygen_false_variant :
    let a : Fin 5 → ℝ := ![1, 0, 0, 3, 0]
    let b : Fin 5 → ℝ := ![0, 3, 0, 0, 3]
    (0 ≤ a ∧ 0 ≤ b) ∧
      ReflTransGen (ChemStep AWithOxygen) a b ∧
      Observed (Pi.single (1 : Fin 5) (3 : ℝ)) b ∧
      (w ᵥ* AWithOxygen) 4 < 0 ∧
      0 < (w ᵥ* AWithOxygen) 1 ∧
      (∀ i : Fin 5, i ≠ 0 → (w ᵥ* AWithOxygen) i = 0 ∨ a i = 0) ∧
      ¬ ((3 : ℝ) ≤ a 0 * (w ᵥ* AWithOxygen) 0 / (w ᵥ* AWithOxygen) 1) := by
  dsimp only
  refine ⟨⟨?_, ?_⟩, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro i
    fin_cases i <;> norm_num
  · intro i
    fin_cases i <;> norm_num
  · apply reflTransGen_chemStep_iff.mpr
    funext i
    fin_cases i <;> norm_num [AWithOxygen, mulVec, dotProduct, Fin.sum_univ_succ]
  · refine ⟨![0, 0, 0, 0, 3], ?_, ?_⟩
    · intro i
      fin_cases i <;> norm_num
    · funext i
      fin_cases i <;> norm_num [Pi.add_apply, Pi.single_apply]
  · norm_num [AWithOxygen, w, vecMul, dotProduct, Fin.sum_univ_succ]
  · norm_num [AWithOxygen, w, vecMul, dotProduct, Fin.sum_univ_succ]
  · intro i hi
    fin_cases i
    · exact (hi rfl).elim
    · exact Or.inr (by norm_num)
    · exact Or.inr (by norm_num)
    · exact Or.inl (by norm_num [AWithOxygen, w, vecMul, dotProduct, Fin.sum_univ_succ])
    · exact Or.inr (by norm_num)
  · norm_num [AWithOxygen, w, vecMul, dotProduct, Fin.sum_univ_succ]

end BioCoreTest.Yield
