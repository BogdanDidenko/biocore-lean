/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Theory.Certificate
public import MathlibExt.Analysis.Convex.LinearProgrammingDuality

/-!
# Certificates are complete for non-negative extents

`not_exists_flux_of_certificate` refutes a net effect `b` of non-negative fluxes through the columns of
`N` from one weighting `y` that gains on no column and gains on `b`. This file states the converse: when no
such weighting exists, the net effect is attainable.

Known result: Farkas' lemma, equality form (Farkas 1902; Dantzig 1963). The proof is imported from
atlas-lean (facebookresearch/atlas-lean, commit 2e04be2), theorem `Matrix.exists_nonneg_mulVec_eq_iff` in
`MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean`, which is stated for real matrices indexed by
`Fin m` and `Fin n` with the dual condition `0 ≤ Aᵀ *ᵥ y → 0 ≤ b ⬝ᵥ y`. The bridge below reindexes
finite types by `Fintype.equivFin` and changes the sign of the weighting.

Change against BioCore 0.4: the statement was proved over every linearly ordered field by elimination of
variables (Fourier–Motzkin). It is now stated over `ℝ`, the field of every use in BioCore. The easy
direction, `not_exists_flux_of_certificate` in `BioCore.Theory.Certificate`, still holds over every ordered
commutative ring.

## i. Key results

- `exists_nonneg_mulVec_eq_iff` : non-negative fluxes with net effect `b` exist exactly when no weighting
  that gains on no column gains on `b`.
- `not_exists_flux_iff_exists_certificate` : every impossible net effect has a certificate.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

section Farkas

variable {ι ρ : Type*} [Fintype ι] [Fintype ρ]

/-- **Certificates are complete for non-negative extents.** Non-negative fluxes through the columns of `N`
with net effect `b` exist exactly when every weighting `y` that gains on no column does not gain on `b`.
Known result (Farkas' lemma); proof imported from atlas-lean `Matrix.exists_nonneg_mulVec_eq_iff`. -/
theorem exists_nonneg_mulVec_eq_iff (N : Matrix ι ρ ℝ) (b : ι → ℝ) :
    (∃ v : ρ → ℝ, 0 ≤ v ∧ N *ᵥ v = b) ↔ ∀ y : ι → ℝ, y ᵥ* N ≤ 0 → y ⬝ᵥ b ≤ 0 := by
  constructor
  · rintro ⟨v, hv, rfl⟩ y hy
    exact dotProduct_mulVec_nonpos hy hv
  · intro h
    let e₁ := Fintype.equivFin ι
    let e₂ := Fintype.equivFin ρ
    have hdual : ∀ y : Fin (Fintype.card ι) → ℝ,
        (∀ k, 0 ≤ ((N.submatrix e₁.symm e₂.symm)ᵀ *ᵥ y) k) → 0 ≤ (b ∘ e₁.symm) ⬝ᵥ y := by
      intro y hy
      have h₁ := h (-(y ∘ e₁)) fun j => by
        have hj := hy (e₂ j)
        have hs : ∑ i, y (e₁ i) * N i j = ∑ k, y k * N (e₁.symm k) j := by
          rw [← Equiv.sum_comp e₁ (fun k => y k * N (e₁.symm k) j)]
          simp
        simp only [mulVec, dotProduct, transpose_apply, submatrix_apply, Equiv.symm_apply_apply]
          at hj
        simp only [vecMul, dotProduct, Pi.neg_apply, Function.comp_apply, neg_mul,
          Finset.sum_neg_distrib, Pi.zero_apply, neg_nonpos]
        rw [hs]
        simpa [mul_comm] using hj
      have hs : ∑ i, y (e₁ i) * b i = ∑ k, b (e₁.symm k) * y k := by
        rw [← Equiv.sum_comp e₁ (fun k => b (e₁.symm k) * y k)]
        simp [mul_comm]
      simp only [dotProduct, Pi.neg_apply, Function.comp_apply, neg_mul, Finset.sum_neg_distrib,
        neg_nonpos] at h₁
      simp only [dotProduct, Function.comp_apply]
      linarith
    obtain ⟨x, hx, hAx⟩ :=
      (Matrix.exists_nonneg_mulVec_eq_iff (N.submatrix e₁.symm e₂.symm) (b ∘ e₁.symm)).2 hdual
    refine ⟨x ∘ e₂, fun j => hx (e₂ j), ?_⟩
    funext i
    have hi := congrFun hAx (e₁ i)
    simp only [mulVec, dotProduct, submatrix_apply, Function.comp_apply, Equiv.symm_apply_apply]
      at hi ⊢
    rw [← hi, ← Equiv.sum_comp e₂ (fun k => N i (e₂.symm k) * x k)]
    simp

/-- **Every impossible net effect has a certificate.** -/
theorem not_exists_flux_iff_exists_certificate (N : Matrix ι ρ ℝ) (b : ι → ℝ) :
    (¬ ∃ v : ρ → ℝ, 0 ≤ v ∧ N *ᵥ v = b) ↔ ∃ y : ι → ℝ, y ᵥ* N ≤ 0 ∧ 0 < y ⬝ᵥ b := by
  rw [exists_nonneg_mulVec_eq_iff]
  push Not
  rfl

end Farkas

end BioCore.Chemistry.Stoichiometry
