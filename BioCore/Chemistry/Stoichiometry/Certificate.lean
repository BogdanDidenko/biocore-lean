module

public import BioCore.Chemistry.Stoichiometry.Budget
/-!

# Certificates: when several constraints are impossible together

## i. Overview

Several observations, each compatible with the axioms on its own, can be impossible together when they
share unknowns. The proof object is a short vector of multipliers; checking it is arithmetic. These are the
easy directions of Farkas' lemma, proved here over an ordered commutative ring, so they hold over `ℚ` and
`ℝ`. The multipliers may be found by any solver outside Lean.

A weighting that is a conserved quantity is a certificate for EVERY set of balanced reactions; that case is
Axiom C again. A weighting that is not conserved speaks only about the reactions that are listed.

## ii. Key results

- `not_exists_flux_of_certificate` : no non-negative fluxes through the columns of `N` have the net effect
  `b` when a weighting `y` gains on no column and gains on `b`.
- `not_exists_le_of_certificate` : a system `M *ᵥ x ≤ c`, `0 ≤ x` has no solution when non-negative
  multipliers of its rows give a non-negative combination of columns and a negative right side.
- `not_observed_of_composite_certificate` : budget rows derived from Axiom C plus measurement rows, for
  every admissible world and any unobserved remainder.
- `mul_ne_mul_of_bounds`, `not_exists_shared_factor` : two amounts that share one unknown factor must have
  equal ratios.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix Relation

section Flux

variable {ι ρ R : Type*} [CommRing R] [PartialOrder R] [IsOrderedRing R] [Fintype ι] [Fintype ρ]

lemma dotProduct_mulVec_nonpos {N : Matrix ι ρ R} {y : ι → R} (hy : y ᵥ* N ≤ 0) {v : ρ → R}
    (hv : 0 ≤ v) : y ⬝ᵥ (N *ᵥ v) ≤ 0 := by
  rw [dotProduct_mulVec]
  simpa using dotProduct_le_dotProduct_of_nonneg_right hy hv

/-- **Certificate against a net effect.** -/
theorem not_exists_flux_of_certificate {N : Matrix ι ρ R} {y : ι → R} (hy : y ᵥ* N ≤ 0)
    {b : ι → R} (hb : 0 < y ⬝ᵥ b) : ¬ ∃ v : ρ → R, 0 ≤ v ∧ N *ᵥ v = b := by
  rintro ⟨v, hv, rfl⟩
  exact (lt_of_lt_of_le hb (dotProduct_mulVec_nonpos hy hv)).false

end Flux

section Rows

variable {μ π R : Type*} [CommRing R] [PartialOrder R] [IsOrderedRing R] [Fintype μ] [Fintype π]

/-- **Certificate against a system of inequalities.** -/
theorem not_exists_le_of_certificate {M : Matrix μ π R} {c l : μ → R} (hl : 0 ≤ l)
    (hM : 0 ≤ l ᵥ* M) (hc : l ⬝ᵥ c < 0) : ¬ ∃ x : π → R, 0 ≤ x ∧ M *ᵥ x ≤ c := by
  rintro ⟨x, hx, hle⟩
  have h1 : l ⬝ᵥ (M *ᵥ x) ≤ l ⬝ᵥ c := dotProduct_le_dotProduct_of_nonneg_left hle hl
  have h2 : 0 ≤ l ⬝ᵥ (M *ᵥ x) := by
    rw [dotProduct_mulVec]; exact dotProduct_nonneg_of_nonneg hM hx
  exact (lt_of_le_of_lt (h2.trans h1) hc).false

end Rows

section Composite

variable {κ ι μ π R : Type*} [CommRing R] [PartialOrder R] [IsOrderedRing R]
  [Fintype κ] [Fintype ι] [Fintype μ] [Fintype π]

/-- **Composition of conservation with measurements.** Unknown non-negative amounts `n` of listed products
(`Q *ᵥ n` as an amount vector) are observed next to an unknown remainder. The budget rows
`(A * Q) *ᵥ n ≤ A *ᵥ a` are DERIVED from Axiom C; the rows `M *ᵥ n ≤ c` are the reading of the measurements.
Multipliers `lB`, `lM` that give a non-negative combination of columns and a negative right side refute the
observations in every admissible world. Adding reactions, intermediates or unobserved species cannot
overturn this. -/
theorem not_observed_of_composite_certificate {A : Matrix κ ι R} (hA : ∀ k i, 0 ≤ A k i)
    {r : (ι → R) → (ι → R) → Prop} (hr : IsAdmissible A r) (Q : Matrix ι π R) (M : Matrix μ π R)
    (c : μ → R) (a : ι → R) {lB : κ → R} {lM : μ → R} (hlB : 0 ≤ lB) (hlM : 0 ≤ lM)
    (hcomb : 0 ≤ lB ᵥ* (A * Q) + lM ᵥ* M) (hneg : lB ⬝ᵥ (A *ᵥ a) + lM ⬝ᵥ c < 0) :
    ¬ ∃ n b, 0 ≤ n ∧ ReflTransGen r a b ∧ Observed (Q *ᵥ n) b ∧ M *ᵥ n ≤ c := by
  rintro ⟨n, b, hn, h, ho, hM⟩
  have hB : (A * Q) *ᵥ n ≤ A *ᵥ a := by
    intro k
    rw [← mulVec_mulVec]
    exact budget_bound hr (hA k) h ho
  have h1 : lB ⬝ᵥ ((A * Q) *ᵥ n) ≤ lB ⬝ᵥ (A *ᵥ a) := dotProduct_le_dotProduct_of_nonneg_left hB hlB
  have h2 : lM ⬝ᵥ (M *ᵥ n) ≤ lM ⬝ᵥ c := dotProduct_le_dotProduct_of_nonneg_left hM hlM
  have h3 : 0 ≤ (lB ᵥ* (A * Q) + lM ᵥ* M) ⬝ᵥ n := dotProduct_nonneg_of_nonneg hcomb hn
  rw [add_dotProduct, ← dotProduct_mulVec, ← dotProduct_mulVec] at h3
  exact (lt_of_le_of_lt (h3.trans (add_le_add h1 h2)) hneg).false

end Composite

section SharedFactor

variable {R : Type*} [CommRing R] [PartialOrder R] [IsOrderedRing R]

/-- Two amounts `x₁ = a₁ * V`, `x₂ = a₂ * V` with one unknown factor satisfy `x₁ * a₂ = x₂ * a₁`. If the
bounds put `x₁ * a₂` strictly below `x₂ * a₁`, the two products differ. -/
theorem mul_ne_mul_of_bounds {x₁ x₂ a₁ a₂ X₁ A₂ X₂ A₁ : R} (hx₁ : x₁ ≤ X₁) (ha₂ : a₂ ≤ A₂)
    (hx₂ : X₂ ≤ x₂) (ha₁ : A₁ ≤ a₁) (h0x₁ : 0 ≤ x₁) (h0a₂ : 0 ≤ a₂) (h0X₂ : 0 ≤ X₂) (h0A₁ : 0 ≤ A₁)
    (h : X₁ * A₂ < X₂ * A₁) : x₁ * a₂ ≠ x₂ * a₁ := by
  have u : x₁ * a₂ ≤ X₁ * A₂ := mul_le_mul hx₁ ha₂ h0a₂ (h0x₁.trans hx₁)
  have l : X₂ * A₁ ≤ x₂ * a₁ := mul_le_mul hx₂ ha₁ h0A₁ (h0X₂.trans hx₂)
  exact (lt_of_lt_of_le (lt_of_le_of_lt u h) l).ne

/-- **No shared factor.** -/
theorem not_exists_shared_factor {x₁ x₂ a₁ a₂ X₁ A₂ X₂ A₁ : R} (hx₁ : x₁ ≤ X₁) (ha₂ : a₂ ≤ A₂)
    (hx₂ : X₂ ≤ x₂) (ha₁ : A₁ ≤ a₁) (h0x₁ : 0 ≤ x₁) (h0a₂ : 0 ≤ a₂) (h0X₂ : 0 ≤ X₂) (h0A₁ : 0 ≤ A₁)
    (h : X₁ * A₂ < X₂ * A₁) : ¬ ∃ V : R, x₁ = a₁ * V ∧ x₂ = a₂ * V := by
  rintro ⟨V, rfl, rfl⟩
  exact mul_ne_mul_of_bounds hx₁ ha₂ hx₂ ha₁ h0x₁ h0a₂ h0X₂ h0A₁ h
    (by rw [mul_right_comm a₁ V a₂, mul_right_comm a₂ V a₁, mul_comm a₁ a₂])

end SharedFactor

end BioCore.Chemistry.Stoichiometry
