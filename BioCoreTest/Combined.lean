module

public import BioCore.Laws.ClosedSystem
public import BioCore.Theory.Oxidation
public import BioCore.Theory.Reconciliation
public import Mathlib.Analysis.Calculus.Deriv.Mul
/-!
# Tests: oxidation stoichiometry, interval reconciliation, a closed system

Formulas written here: glucose C₆H₁₂O₆ (CHEBI:17925) and a triglyceride C₅₅H₁₀₄O₆ (the average human fat
of Meerman and Brown, BMJ 2014). The numbers of the reconciliation and the closed system are
illustrations, not measurements.
-/

@[expose] public section

namespace BioCoreTest.Combined

open Matrix BioCore.Chemistry.Stoichiometry BioCore.Laws.Direction

/-! ## 1. Complete oxidation -/

/-- Glucose: every balanced change is a multiple of `glucose + 6 O₂ → 6 CO₂ + 6 H₂O`. -/
example (e : Fin 4 → ℝ) :
    !![(6 : ℝ), 0, 1, 0; 12, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0 ↔ ∃ a : ℝ, e = a • ![-1, -6, 6, 6] := by
  rw [oxidation_balanced_iff]
  norm_num

/-- The triglyceride: `fat + 78 O₂ → 55 CO₂ + 52 H₂O`, for every pathway. All 55 carbon atoms leave as
CO₂. -/
theorem fat_oxidation (e : Fin 4 → ℝ) :
    !![(55 : ℝ), 0, 1, 0; 104, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0 ↔
      ∃ a : ℝ, e = a • ![-1, -78, 55, 52] := by
  rw [oxidation_balanced_iff]
  norm_num

/-- False variant refused: one fat with 78 O₂ cannot give 54 CO₂ and 52 H₂O. -/
example : !![(55 : ℝ), 0, 1, 0; 104, 0, 0, 2; 6, 2, 2, 1] *ᵥ ![-1, -78, 54, 52] ≠ 0 := by
  intro h
  have := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_four] at this
  norm_num at this

/-! ## 2. Measured intervals against the carbon balance

Glucose uptake between 0.9 and 1.1, CO₂ release between 6.9 and 7.1 (illustration). Carbon:
`6 * glucose + CO₂ = 0`. The data are refused: more carbon leaves than enters. -/

theorem carbon_refused :
    ¬ ∃ e : Fin 2 → ℝ, (∀ i, ![(-1.1 : ℝ), 6.9] i ≤ e i ∧ e i ≤ ![(-0.9 : ℝ), 7.1] i) ∧
      ∀ r, (0 : Fin 1 → ℝ) r ≤ (!![(6 : ℝ), 1] *ᵥ e) r ∧ (!![(6 : ℝ), 1] *ᵥ e) r ≤ (0 : Fin 1 → ℝ) r := by
  refine not_exists_within_of_certificate (s := ![1]) (t := 0) (a := 0) (b := ![6, 1])
    ?_ (le_refl _) (le_refl _) ?_ ?_ ?_
  · intro i; fin_cases i; simp
  · intro i; fin_cases i <;> simp
  · ext i; fin_cases i <;> simp
  · simp [dotProduct, Fin.sum_univ_two]; norm_num

/-! ## 3. A closed system with a running reaction satisfies the hypotheses

One reaction `A → B` at constant rate 1, a Gibbs energy linear in the amounts with potentials `(1, 0)`.
This shows that the hypotheses of `ClosedSystem` hold together with nonzero rates. The amounts are not
kept non-negative: the instance tests the logic, not a physical vessel. -/

theorem running_isClosedSystem :
    ClosedSystem !![(-1 : ℝ); 1] (fun x => potentialForm ![1, 0] x) (fun _ => ![1, 0])
      (fun t => t • ![(-1 : ℝ), 1]) (fun _ => ![1]) where
  balance t _ := by
    have h : HasDerivAt (fun t : ℝ => t • ![(-1 : ℝ), 1]) ((1 : ℝ) • ![(-1 : ℝ), 1]) t :=
      (hasDerivAt_id t).smul_const _
    have e : !![(-1 : ℝ); 1] *ᵥ ![(1 : ℝ)] = (1 : ℝ) • ![(-1 : ℝ), 1] := by
      ext i; fin_cases i <;> simp [mulVec, dotProduct]
    rw [e]
    exact h.hasDerivWithinAt
  potential t _ := (potentialForm ![1, 0]).hasFDerivAt
  direction t _ := by
    rw [admissible_iff]
    intro j _
    fin_cases j
    simp [mulVec, dotProduct]
  start := by
    apply Continuous.continuousWithinAt
    exact (potentialForm ![1, 0]).continuous.comp (continuous_id.smul continuous_const)

/-- Its Gibbs energy never increases. -/
example : AntitoneOn (fun t : ℝ => potentialForm ![1, 0] (t • ![(-1 : ℝ), 1])) (Set.Ici 0) :=
  running_isClosedSystem.gibbs_antitoneOn

end BioCoreTest.Combined
