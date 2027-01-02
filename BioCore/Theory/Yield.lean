module

public import BioCore.Theory.Budget
public import Mathlib.Basic.Real.Basic

/-!

# A yield ceiling from weighted conservation (law C)

## i. Overview

A linear combination of conserved coordinates gives a weight to each
listed species. If all of these species weights are non-negative, an
unknown non-negative remainder cannot hide a negative amount of the
weighted total. Thus the observed part holds at most the total at the
start, regardless of which admissible chemical steps are allowed.

In the degree-of-reduction application, the weight is a combination of
elemental and charge rows. Non-negativity is a condition on EVERY
species in the list, not only those present at the start. The bound is
only on amount; it does not assert attainability, a reaction pathway,
or a rate. A yield as a ratio additionally needs positive substrate amount.

Classical degree-of-reduction balance: Erickson, Minkevich and Eroshin
(1978), DOI 10.1002/bit.260201008; Roels (1980), DOI 10.1002/bit.260221202.
The statement and proof route are specified in BioCore issue #6.
No external code is imported.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix Relation

/-- **A ceiling on a yield from the balance of available electrons** (law C).
For any listed composition matrix, non-negative species weights from
conserved coordinates bound every observation along an admissible chain.
When only the designated substrate contributes to the initial weighted
total, a positive-weight product has the corresponding ratio bound.
Species with negative weight, even those absent initially, are excluded
by the hypothesis. No attainment or kinetic claim is made. -/
theorem yield_ceiling_by_electron_balance {k m : ℕ}
    (A : Matrix (Fin k) (Fin m) ℝ) (r : (Fin m → ℝ) → (Fin m → ℝ) → Prop)
    (w : Fin k → ℝ) (hr : IsAdmissible A r) (hw : ∀ i, 0 ≤ (w ᵥ* A) i)
    (a b : Fin m → ℝ) (h : ReflTransGen r a b) :
    (∀ p, Observed p b → (w ᵥ* A) ⬝ᵥ p ≤ (w ᵥ* A) ⬝ᵥ a) ∧
    ∀ (s q : Fin m) (y : ℝ), 0 < (w ᵥ* A) q →
      (∀ i, i ≠ s → (w ᵥ* A) i = 0 ∨ a i = 0) →
      Observed (Pi.single q y) b → y ≤ a s * (w ᵥ* A) s / (w ᵥ* A) q := by
  have htotal := vecMul_dotProduct_eq_of_reflTransGen w (hr.reflTransGen h)
  have budget (p : Fin m → ℝ) (hp : Observed p b) :
      (w ᵥ* A) ⬝ᵥ p ≤ (w ᵥ* A) ⬝ᵥ a := by
    obtain ⟨ρ, hρ, hb⟩ := hp
    calc
      (w ᵥ* A) ⬝ᵥ p ≤ (w ᵥ* A) ⬝ᵥ p + (w ᵥ* A) ⬝ᵥ ρ :=
        le_add_of_nonneg_right (dotProduct_nonneg_of_nonneg hw hρ)
      _ = (w ᵥ* A) ⬝ᵥ b := by rw [hb, dotProduct_add]
      _ = (w ᵥ* A) ⬝ᵥ a := htotal.symm
  refine ⟨budget, ?_⟩
  intro s q y hq hs hp
  have hstart : (w ᵥ* A) ⬝ᵥ a = a s * (w ᵥ* A) s := by
    unfold dotProduct
    rw [Finset.sum_eq_single s]
    · exact mul_comm _ _
    · intro i _ hi
      rcases hs i hi with hi' | hi'
      · rw [hi', zero_mul]
      · rw [hi', mul_zero]
    · simp
  have hprod := budget (Pi.single q y) hp
  rw [dotProduct_single, hstart] at hprod
  exact (le_div_iff₀ hq).mpr ((mul_comm _ _).trans_le hprod)

end BioCore.Chemistry.Stoichiometry
