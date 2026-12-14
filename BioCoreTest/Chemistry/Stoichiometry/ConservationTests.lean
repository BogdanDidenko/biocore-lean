module

public import BioCore.Chemistry.Stoichiometry.Certificate
public import Mathlib.Basic.Real.Basic
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Tactic.NormNum
public import Mathlib.Tactic.FinCases
/-!

# Tests: conservation and budgets over the real numbers

Species (columns): 0 D-glucopyranose C6H12O6 (CHEBI:4167); 1 pyruvate C3H3O3, charge -1 (CHEBI:15361);
2 hydron H, charge +1 (CHEBI:15378); 3 D-glucopyranose with six carbon-13; 4 lactate C3H5O3, charge -1
(CHEBI:24996); 5 lactate with three carbon-13. Formulas: ChEBI release 257 and 258.
Balance coordinates (rows): 0 carbon-12 and unlabelled carbon, 1 hydrogen, 2 oxygen, 3 charge, 4 carbon-13.

The amounts are ILLUSTRATIONS chosen to exercise the theorems. They are not measurements.
-/

@[expose] public section

namespace BioCoreTest.Chemistry.Stoichiometry

open Matrix Relation BioCore.Chemistry.Stoichiometry

/-- Composition matrix: rows C, H, O, charge, carbon-13. -/
def A : Matrix (Fin 5) (Fin 6) ℝ :=
  !![6, 3, 0, 0, 3, 0;
     12, 3, 1, 12, 5, 5;
     6, 3, 0, 6, 3, 3;
     0, -1, 1, 0, -1, -1;
     0, 0, 0, 6, 0, 3]

/-- Glucose to two pyruvate and two hydrons is NOT balanced, although the carbon row balances: the right
side holds four hydrogen atoms fewer (the oxidation needs an acceptor). -/
example : (A *ᵥ ![-1, 2, 2, 0, 0, 0]) 0 = 0 ∧ (A *ᵥ ![-1, 2, 2, 0, 0, 0]) 1 = -4 := by
  constructor <;> norm_num [A, mulVec, dotProduct, Fin.sum_univ_succ]

/-- **Impossible for every chain of chemical steps: three pyruvate from one glucose.** -/
theorem three_pyruvate_impossible :
    ¬ ReflTransGen (ChemStep A) ![1, 0, 0, 0, 0, 0] ![0, 3, 3, 0, 0, 0] := by
  refine not_reflTransGen_of_coordinate_ne 0 ?_
  norm_num [A, mulVec, dotProduct, Fin.sum_univ_succ]

/-- The same in every admissible world, whatever reactions it contains. -/
theorem three_pyruvate_impossible_everywhere {r : (Fin 6 → ℝ) → (Fin 6 → ℝ) → Prop}
    (hr : IsAdmissible A r) : ¬ ReflTransGen r ![1, 0, 0, 0, 0, 0] ![0, 3, 3, 0, 0, 0] :=
  fun h => three_pyruvate_impossible (hr.reflTransGen h)

/-- Not excluded by conservation: a state with the same totals (the amounts are real numbers). -/
example : ReflTransGen (ChemStep A) ![1, 0, 0, 0, 0, 0] ![1 / 2, 0, 0, 1 / 2, 0, 0] →
    (A *ᵥ ![1, 0, 0, 0, 0, 0]) 4 = (A *ᵥ ![1 / 2, 0, 0, 1 / 2, 0, 0]) 4 :=
  fun h => congrFun (mulVec_eq_of_reflTransGen h) 4

/-- Start of the label illustration: one fully labelled glucose and ten unlabelled ones. -/
def start : Fin 6 → ℝ := ![10, 0, 0, 1, 0, 0]

/-- **Impossible in every admissible world, whatever else is formed: three fully labelled lactate from one
fully labelled glucose.** The carbon-13 budget is 6; the claimed products hold 9. -/
theorem three_labelled_lactate_impossible {r : (Fin 6 → ℝ) → (Fin 6 → ℝ) → Prop}
    (hr : IsAdmissible A r) : ¬ ∃ b, ReflTransGen r start b ∧ Observed ![0, 0, 0, 0, 0, 3] b := by
  refine not_observed_of_budget_lt hr (k := 4) ?_ ?_
  · intro i; fin_cases i <;> simp [A]
  · norm_num [A, start, mulVec, dotProduct, Fin.sum_univ_succ]

/-- One and a half are within the budget: real amounts are allowed. -/
example : (A *ᵥ ![0, 0, 0, 0, 0, 3 / 2]) 4 ≤ (A *ᵥ start) 4 := by
  norm_num [A, start, mulVec, dotProduct, Fin.sum_univ_succ]

/-- **A verdict is relative to the declared boundary**: some added input makes the refused state reachable. -/
example : ∃ x, ReflTransGen (ChemStep A) (start + x) ![0, 0, 0, 0, 0, 3] :=
  exists_input_reflTransGen A start _

/-- Shared factor: two solutes in one unknown volume. Amounts at most 2 and at least 3, concentrations at
least 2 and at most 1: no single volume gives both. -/
example (x₁ x₂ a₁ a₂ : ℝ) (h1 : x₁ ≤ 2) (h2 : 3 ≤ x₂) (h3 : a₂ ≤ 1) (h4 : 2 ≤ a₁) (h0 : 0 ≤ x₁)
    (h0' : 0 ≤ a₂) : ¬ ∃ V : ℝ, x₁ = a₁ * V ∧ x₂ = a₂ * V :=
  not_exists_shared_factor h1 h3 h2 h4 h0 h0' (by norm_num) (by norm_num) (by norm_num)

end BioCoreTest.Chemistry.Stoichiometry
