module

public import BioCoreTest.Chemistry.Stoichiometry.ConservationTests
/-!

# Tests: constraints of different kinds, refuted together

ILLUSTRATIVE numbers; no example here is a measurement.

Boundary: `start` of `ConservationTests` (one fully labelled glucose and ten unlabelled ones; carbon-13
budget 6). Unknowns: the real amounts `n 0`, `n 1` of unlabelled and fully labelled lactate. Constraints:
* label budget, DERIVED from Axiom C and not assumed: the observed products hold at most the starting
  total of every balance coordinate;
* isotopologue fraction (measurement): at least 90% of lactate is M+3, `9 n₀ - n₁ ≤ 0`;
* amount (measurement): at least 3 lactate, `-n₀ - n₁ ≤ -3`.
Each pair of constraints has a solution; the three together have none, in every admissible world and
whatever the unobserved remainder is.
-/

@[expose] public section

namespace BioCoreTest.Chemistry.Stoichiometry

open Matrix Relation BioCore.Chemistry.Stoichiometry

/-- Rows of `A` without the charge: all entries non-negative (carbon, hydrogen, oxygen, carbon-13). -/
def A' : Matrix (Fin 4) (Fin 6) ℝ :=
  !![6, 3, 0, 0, 3, 0;
     12, 3, 1, 12, 5, 5;
     6, 3, 0, 6, 3, 3;
     0, 0, 0, 6, 0, 3]

/-- The observed products as species amounts: column 0 unlabelled lactate, column 1 labelled lactate. -/
def Q : Matrix (Fin 6) (Fin 2) ℝ :=
  !![0, 0; 0, 0; 0, 0; 0, 0; 1, 0; 0, 1]

/-- Measurement rows: fraction, amount. -/
def M : Matrix (Fin 2) (Fin 2) ℝ := !![9, -1; -1, -1]
def c : Fin 2 → ℝ := ![0, -3]

/-- **The three constraints together are impossible in every admissible world.** Multipliers: 10 on the
carbon-13 budget, 3 on the fraction row, 27 on the amount row. -/
theorem fraction_amount_budget_impossible {r : (Fin 6 → ℝ) → (Fin 6 → ℝ) → Prop}
    (hr : IsAdmissible A' r) :
    ¬ ∃ n b, 0 ≤ n ∧ ReflTransGen r start b ∧ Observed (Q *ᵥ n) b ∧ M *ᵥ n ≤ c := by
  refine not_observed_of_composite_certificate (lB := ![0, 0, 0, 10]) (lM := ![3, 27]) ?_ hr Q M c start
    ?_ ?_ ?_ ?_
  · intro k i; fin_cases k <;> fin_cases i <;> simp [A']
  · intro k; fin_cases k <;> simp
  · intro k; fin_cases k <;> simp
  · intro j
    fin_cases j <;> norm_num [A', Q, M, vecMul, dotProduct, Matrix.mul_apply, Fin.sum_univ_succ]
  · norm_num [A', c, start, mulVec, dotProduct, Fin.sum_univ_succ]

/-- Each row is essential. Without the budget: 3 unlabelled and 27 labelled lactate satisfy both
measurements. -/
example : M *ᵥ ![3, 27] ≤ c := by
  intro i; fin_cases i <;> norm_num [M, c, mulVec, dotProduct, Fin.sum_univ_succ]
/-- Without the fraction row: 3 unlabelled lactate satisfy the amount row and hold no label. -/
example : (M *ᵥ ![3, 0]) 1 ≤ c 1 ∧ (A' *ᵥ (Q *ᵥ ![3, 0])) 3 ≤ (A' *ᵥ start) 3 := by
  constructor <;> norm_num [A', Q, M, c, start, mulVec, dotProduct, Fin.sum_univ_succ]
/-- Without the amount row: no lactate at all. -/
example : (M *ᵥ ![0, 0]) 0 ≤ c 0 ∧ (A' *ᵥ (Q *ᵥ ![0, 0])) 3 ≤ (A' *ᵥ start) 3 := by
  constructor <;> norm_num [A', Q, M, c, start, mulVec, dotProduct, Fin.sum_univ_succ]

/-- With a second labelled glucose at the boundary (budget 12) the same measurements have a solution: the
contradiction depended on the declared budget. -/
example : M *ᵥ ![0, 3] ≤ c ∧ (A' *ᵥ (Q *ᵥ ![0, 3])) 3 ≤ (A' *ᵥ ![10, 0, 0, 2, 0, 0]) 3 := by
  refine ⟨fun i => ?_, ?_⟩
  · fin_cases i <;> norm_num [M, c, mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num [A', Q, mulVec, dotProduct, Fin.sum_univ_succ]

/-- A linear certificate on its own: no non-negative amounts satisfy `x₀ + x₁ ≤ 1` and `-x₀ - x₁ ≤ -2`. -/
example : ¬ ∃ x : Fin 2 → ℝ, 0 ≤ x ∧ (!![1, 1; -1, -1] : Matrix (Fin 2) (Fin 2) ℝ) *ᵥ x ≤ ![1, -2] := by
  refine not_exists_le_of_certificate (l := ![1, 1]) ?_ ?_ ?_
  · intro k; fin_cases k <;> simp
  · intro j; fin_cases j <;> simp [vecMul, dotProduct, Fin.sum_univ_succ]
  · norm_num [dotProduct, Fin.sum_univ_succ]

end BioCoreTest.Chemistry.Stoichiometry
