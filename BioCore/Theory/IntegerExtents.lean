/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import Mathlib.Algebra.Module.CharacterModule
public import Mathlib.LinearAlgebra.Matrix.ToLin
public import Mathlib.Data.Rat.Cast.Defs
public import Mathlib.Tactic.Linarith

/-!
# Certificates for whole-number extents

## i. Overview

`exists_mulVec_eq_iff_forall_conserved` (`Completeness.lean`) is about extents of any sign over a field,
`exists_nonneg_mulVec_eq_iff` (`Farkas.lean`) about non-negative real extents. This file is about extents
that are whole numbers of any sign: the certificates are rational weightings of the rows, which act as
invariants modulo a number.

Non-negative whole extents are not covered, and no complete family of short certificates is expected for
them (integer programming feasibility).

## ii. Key results

- `exists_int_dotProduct_of_mulVec` : a weighting that is whole on every column is whole on every
  whole-number combination of the columns (soundness).
- `exists_int_mulVec_eq_iff` : the exact characterisation.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

variable {ι ρ : Type*} [Fintype ι] [Fintype ρ]

/-- A rational weighting is whole on an integer combination of columns when it is whole on every column. -/
theorem exists_int_dotProduct_of_mulVec (N : Matrix ι ρ ℤ) (v : ρ → ℤ) (y : ι → ℚ)
    (hy : ∀ j, ∃ z : ℤ, (y ᵥ* N.map (Int.cast : ℤ → ℚ)) j = z) :
    ∃ z : ℤ, y ⬝ᵥ (fun i => ((N *ᵥ v) i : ℚ)) = z := by
  choose z hz using hy
  refine ⟨∑ j, z j * v j, ?_⟩
  have e : (fun i => ((N *ᵥ v) i : ℚ)) = N.map (Int.cast : ℤ → ℚ) *ᵥ fun j => (v j : ℚ) := by
    funext i
    simp [mulVec, dotProduct]
  rw [e, dotProduct_mulVec]
  simp only [dotProduct, hz]
  push_cast
  rfl

/-- **Certificates are complete for whole-number extents.** Whole-number extents through the columns of
`N` with net effect `b` exist exactly when every rational weighting `y` of the rows that is whole on every
column is whole on `b`. A weighting that is whole on every column and not on `b` is the certificate, for
example a parity. Speaks about the listed reactions (the columns of `N`).

Known result (the integer analogue of Farkas' lemma; Schrijver, *Theory of Linear and Integer Programming*,
Cor. 4.1a). Proved here without a normal form: the quotient of `ι → ℤ` by the lattice of the columns is an
abelian group, a non-zero element of an abelian group is not killed by some character into `ℚ/ℤ`
(`CharacterModule.exists_character_apply_ne_zero_of_ne_zero`), and a character is a rational weighting
read modulo `1`. -/
theorem exists_int_mulVec_eq_iff (N : Matrix ι ρ ℤ) (b : ι → ℤ) :
    (∃ v : ρ → ℤ, N *ᵥ v = b) ↔
      ∀ y : ι → ℚ, (∀ j, ∃ z : ℤ, (y ᵥ* N.map (Int.cast : ℤ → ℚ)) j = z) →
        ∃ z : ℤ, y ⬝ᵥ (fun i => (b i : ℚ)) = z := by
  classical
  constructor
  · rintro ⟨v, rfl⟩ y hy
    exact exists_int_dotProduct_of_mulVec N v y hy
  · intro h
    by_contra hb
    let L : Submodule ℤ (ι → ℤ) := LinearMap.range N.mulVecLin
    have hbL : (L.mkQ b) ≠ 0 := by
      intro h0
      rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero] at h0
      obtain ⟨v, hv⟩ := h0
      exact hb ⟨v, hv⟩
    obtain ⟨c, hc⟩ := CharacterModule.exists_character_apply_ne_zero_of_ne_zero hbL
    let φ : (ι → ℤ) →+ AddCircle (1 : ℚ) := (c : _ →+ AddCircle (1 : ℚ)).comp L.mkQ.toAddMonoidHom
    have hsurj : ∀ a : AddCircle (1 : ℚ), ∃ q : ℚ, (q : AddCircle (1 : ℚ)) = a :=
      fun a => QuotientAddGroup.mk_surjective a
    choose y hy using fun i => hsurj (φ (Pi.single i 1))
    have hφ : ∀ u : ι → ℤ, φ u = ((y ⬝ᵥ fun i => (u i : ℚ) : ℚ) : AddCircle (1 : ℚ)) := by
      intro u
      have hu : u = ∑ i, u i • (Pi.single i (1 : ℤ) : ι → ℤ) := by
        funext k
        simp [Finset.sum_apply, Pi.single_apply]
      conv_lhs => rw [hu]
      rw [map_sum]
      simp only [map_zsmul, ← hy, dotProduct]
      have hs : ((∑ i, y i * (u i : ℚ) : ℚ) : AddCircle (1 : ℚ)) =
          ∑ i, ((y i * (u i : ℚ) : ℚ) : AddCircle (1 : ℚ)) :=
        map_sum (QuotientAddGroup.mk' (AddSubgroup.zmultiples (1 : ℚ))) _ _
      rw [hs]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [← AddCircle.coe_zsmul]
      congr 1
      simp [mul_comm]
    have hcol : ∀ j, ∃ z : ℤ, (y ᵥ* N.map (Int.cast : ℤ → ℚ)) j = z := by
      intro j
      have h0 : φ (N *ᵥ Pi.single j 1) = 0 := by
        show c (L.mkQ (N *ᵥ Pi.single j 1)) = 0
        have : L.mkQ (N *ᵥ Pi.single j 1) = 0 := by
          rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]
          exact ⟨Pi.single j 1, rfl⟩
        rw [this, map_zero]
      rw [hφ, AddCircle.coe_eq_zero_iff] at h0
      obtain ⟨z, hz⟩ := h0
      have e : (y ⬝ᵥ fun i => ((N *ᵥ Pi.single j 1) i : ℚ)) = (y ᵥ* N.map (Int.cast : ℤ → ℚ)) j := by
        simp [vecMul, dotProduct, mulVec, Pi.single_apply]
      rw [e] at hz
      exact ⟨z, by rw [← hz]; simp⟩
    obtain ⟨z, hz⟩ := h y hcol
    apply hc
    show φ b = 0
    rw [hφ, hz, AddCircle.coe_eq_zero_iff]
    exact ⟨z, by simp⟩
end BioCore.Chemistry.Stoichiometry
