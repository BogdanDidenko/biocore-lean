module

public import Mathlib.Data.Matrix.Basic
/-!

# Stoichiometric balance and reaction extents

Balanced reactions, advanced by arbitrary extents, leave every balance coordinate unchanged.

## i. Overview

Species are indexed by a finite type `ι`, balance coordinates by a type `κ`: the chemical elements, the
isotopes that are tracked separately, and one coordinate for electric charge. A composition matrix
`A : Matrix κ ι R` over a commutative ring `R` records in `A b s` the amount of the coordinate `b` in one
formula unit of the species `s`. A reaction is a vector `ν : ι → R` of signed coefficients, positive for
products. It is balanced when `A *ᵥ ν = 0`.

The definitions and the names follow `PhyslibExt/Chemistry/Stoichiometry/Balance.lean` of atlas-lean
(facebookresearch/atlas-lean, commit b00c083). The proofs are written here.

The results are algebraic. They do not say that amounts stay non-negative, that a reaction occurs, or that
every kernel vector of `A` is a reaction that nature carries out.

## ii. Key results

- `IsBalanced` : a reaction is balanced for a composition matrix.
- `amountAfterExtents` : the amounts after a finite family of reactions advances by given extents.
- `mulVec_amountAfterExtents_of_isBalanced` : balanced reactions advanced by arbitrary extents conserve
  every balance coordinate.
- `mulVec_add_smul_of_isBalanced` : the same for a single reaction.
- `IsBalanced.intCast` : a reaction balanced over `ℤ` is balanced over every commutative ring, in
  particular over `ℚ` and `ℝ`.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

/-- The reaction `ν` is balanced for the composition matrix `A` when it carries a zero net total of every
balance coordinate, `A *ᵥ ν = 0`. -/
def IsBalanced {κ ι R : Type*} [CommRing R] [Fintype ι] (A : Matrix κ ι R) (ν : ι → R) : Prop :=
  A *ᵥ ν = 0

/-- The amounts `n₀ + ∑ r, ξ r • ν r` reached from `n₀` when each reaction `ν r` of a finite family
advances by the extent `ξ r`. Extents and amounts may have any sign. -/
def amountAfterExtents {ι ρ R : Type*} [CommRing R] [Fintype ρ]
    (n₀ : ι → R) (ν : ρ → ι → R) (ξ : ρ → R) : ι → R :=
  n₀ + ∑ r, ξ r • ν r

/-- One balanced reaction advanced by any extent leaves every balance coordinate unchanged. -/
lemma mulVec_add_smul_of_isBalanced {κ ι R : Type*} [CommRing R] [Fintype ι]
    {A : Matrix κ ι R} {ν : ι → R} (h : IsBalanced A ν) (n₀ : ι → R) (ξ : R) :
    A *ᵥ (n₀ + ξ • ν) = A *ᵥ n₀ := by
  rw [mulVec_add, mulVec_smul, h, smul_zero, add_zero]

/-- Balanced reactions advanced by arbitrary extents conserve every balance coordinate. -/
lemma mulVec_amountAfterExtents_of_isBalanced {κ ι ρ R : Type*} [CommRing R] [Fintype ι]
    [Fintype ρ] {A : Matrix κ ι R} {ν : ρ → ι → R} (h : ∀ r, IsBalanced A (ν r))
    (n₀ : ι → R) (ξ : ρ → R) :
    A *ᵥ amountAfterExtents n₀ ν ξ = A *ᵥ n₀ := by
  have hs : A *ᵥ (∑ r, ξ r • ν r) = 0 := by
    rw [mulVec_sum]
    exact Finset.sum_eq_zero fun r _ => by rw [mulVec_smul, h r, smul_zero]
  rw [amountAfterExtents, mulVec_add, hs, add_zero]

/-- A reaction balanced over `ℤ` is balanced over any commutative ring `R`. -/
lemma IsBalanced.intCast {κ ι : Type*} [Fintype ι] (R : Type*) [CommRing R] {A : Matrix κ ι ℤ}
    {ν : ι → ℤ} (h : IsBalanced A ν) :
    IsBalanced (A.map (Int.cast : ℤ → R)) (fun i => (ν i : R)) := by
  unfold IsBalanced at *
  funext b
  have hb := congrFun h b
  simp only [mulVec, dotProduct, Pi.zero_apply, map_apply] at hb ⊢
  exact_mod_cast congrArg (Int.cast : ℤ → R) hb

end BioCore.Chemistry.Stoichiometry
