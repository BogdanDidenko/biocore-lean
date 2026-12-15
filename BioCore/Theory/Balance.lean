module

public import Mathlib.Data.Matrix.Basic
public import PhyslibExt.Chemistry.Stoichiometry.Balance
/-!

# Stoichiometric balance and reaction extents

Balanced reactions, advanced by arbitrary extents, leave every balance coordinate unchanged.

## i. Overview

Species are indexed by a finite type `ι`, balance coordinates by a type `κ`: the chemical elements, the
isotopes that are tracked separately, and one coordinate for electric charge. A composition matrix
`A : Matrix κ ι R` over a commutative ring `R` records in `A b s` the amount of the coordinate `b` in one
formula unit of the species `s`. A reaction is a vector `ν : ι → R` of signed coefficients, positive for
products. It is balanced when `A *ᵥ ν = 0`.

The definitions and the two conservation lemmas are imported from atlas-lean
(facebookresearch/atlas-lean, commit 2e04be2, `PhyslibExt/Chemistry/Stoichiometry/Balance.lean`,
namespace `Chemistry.Stoichiometry`). They are re-exported here under the BioCore namespace, so the names
`BioCore.Chemistry.Stoichiometry.IsBalanced` and so on keep working. Earlier BioCore versions carried copies
with the same bodies; the copies are removed.

Change against atlas: none in the statements. `mulVec_amountAfterExtents_of_isBalanced` takes its
arguments in the atlas order `A n₀ ν ξ h`.

BioCore adds one generalisation: `Chemistry.Stoichiometry.IsBalanced.intCastRing` transfers a balance over
`ℤ` to every commutative ring. The atlas lemma `IsBalanced.intCast` gives the case `ℚ`.

The results are algebraic. They do not say that amounts stay non-negative, that a reaction occurs, or that
every kernel vector of `A` is a reaction that nature carries out.

## ii. Key results

- `IsBalanced` : a reaction is balanced for a composition matrix (atlas).
- `amountAfterExtents` : the amounts after a finite family of reactions advances by given extents (atlas).
- `mulVec_amountAfterExtents_of_isBalanced` : balanced reactions advanced by arbitrary extents conserve
  every balance coordinate (atlas).
- `mulVec_add_smul_of_isBalanced` : the same for a single reaction (atlas).
- `IsBalanced.intCastRing` : a reaction balanced over `ℤ` is balanced over every commutative ring, in
  particular over `ℚ` and `ℝ` (BioCore).

-/

@[expose] public section

namespace Chemistry.Stoichiometry

open Matrix

/-- A reaction balanced over `ℤ` is balanced over any commutative ring `R`. Generalises the atlas lemma
`Chemistry.Stoichiometry.IsBalanced.intCast`, which is the case `R = ℚ`. -/
lemma IsBalanced.intCastRing {κ ι : Type*} [Fintype ι] (R : Type*) [CommRing R] {A : Matrix κ ι ℤ}
    {ν : ι → ℤ} (h : IsBalanced A ν) :
    IsBalanced (A.map (Int.cast : ℤ → R)) (fun i => (ν i : R)) := by
  unfold IsBalanced at *
  funext b
  have hb := congrFun h b
  simp only [mulVec, dotProduct, Pi.zero_apply, map_apply] at hb ⊢
  exact_mod_cast congrArg (Int.cast : ℤ → R) hb

end Chemistry.Stoichiometry

namespace BioCore.Chemistry.Stoichiometry

export _root_.Chemistry.Stoichiometry (IsBalanced amountAfterExtents mulVec_add_smul_of_isBalanced
  mulVec_amountAfterExtents_of_isBalanced)

end BioCore.Chemistry.Stoichiometry
