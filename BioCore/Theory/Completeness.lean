module

public import BioCore.Theory.Conservation
public import Mathlib.LinearAlgebra.Dual.Lemmas
public import Mathlib.LinearAlgebra.Matrix.ToLin
public import Mathlib.LinearAlgebra.FreeModule.Basic
/-!

# Conservation certificates are complete

## i. Overview

`not_exists_mulVec_eq_of_isBalanced` says that a net change with a non-zero total of a conserved quantity
is produced by no combination of balanced reactions. This file proves the converse for an arbitrary finite
set of reactions over a field: whenever a demanded net change `b` is produced by no extents (of any sign)
of the reactions in the columns of `N`, some linear quantity `y` is conserved by every one of the reactions
and is changed by `b`. So for a given set of reactions, every impossibility of a net change has a conserved
quantity as its certificate; nothing else has to be looked for.

The statement is about any given set of reactions. It does not say that a set of reactions is complete.
Extents may have any sign here. For non-negative extents the certificates are inequalities
(`not_exists_flux_of_certificate`), and their completeness is the Farkas lemma, which is not proved here.

## ii. Key results

- `dotProduct_eq_zero_of_mulVec_eq` : a conserved linear quantity is unchanged by every net effect.
- `exists_dotProduct_ne_zero_of_notMem_range` : a net change outside the range of the reactions is changed
  by some conserved linear quantity.
- `exists_mulVec_eq_iff_forall_conserved` : the two together.
- `not_exists_mulVec_eq_iff_exists_certificate` : the impossibility form.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

variable {K : Type*} [Field K] {ι ρ : Type*} [Fintype ι] [Fintype ρ]

/-- A linear quantity conserved by every reaction is unchanged by every net effect of the reactions. -/
lemma dotProduct_eq_zero_of_mulVec_eq {N : Matrix ι ρ K} {b : ι → K} {v : ρ → K} (hv : N *ᵥ v = b)
    {y : ι → K} (hy : y ᵥ* N = 0) : y ⬝ᵥ b = 0 := by
  rw [← hv, dotProduct_mulVec, hy, zero_dotProduct]

/-- A linear functional on amount vectors is the dot product with its values on the unit vectors. -/
lemma dual_apply_eq_dotProduct [DecidableEq ι] (f : Module.Dual K (ι → K)) (x : ι → K) :
    f x = (fun i => f (Pi.single i 1)) ⬝ᵥ x := by
  rw [LinearMap.pi_apply_eq_sum_univ f x, dotProduct]
  refine Finset.sum_congr rfl fun i _ => ?_
  have e : (fun j => if i = j then (1 : K) else 0) = Pi.single i 1 := by
    funext j; by_cases h : i = j
    · subst h; simp
    · simp [h]
  rw [e, smul_eq_mul, mul_comm]

/-- **A net change that no extents produce is changed by some conserved linear quantity.** -/
theorem exists_dotProduct_ne_zero_of_notMem_range [DecidableEq ι] [DecidableEq ρ] {N : Matrix ι ρ K}
    {b : ι → K} (hb : ¬ ∃ v : ρ → K, N *ᵥ v = b) : ∃ y : ι → K, y ᵥ* N = 0 ∧ y ⬝ᵥ b ≠ 0 := by
  have hb' : b ∉ LinearMap.range N.mulVecLin := fun ⟨v, hv⟩ => hb ⟨v, by simpa using hv⟩
  obtain ⟨f, hf, hmap⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hb' inferInstance
  refine ⟨fun i => f (Pi.single i 1), ?_, ?_⟩
  · funext j
    have hcol : N *ᵥ Pi.single j 1 ∈ LinearMap.range N.mulVecLin := ⟨Pi.single j 1, by simp⟩
    have hzero : f (N *ᵥ Pi.single j 1) = 0 := by
      have : f (N *ᵥ Pi.single j 1) ∈ (LinearMap.range N.mulVecLin).map f := ⟨_, hcol, rfl⟩
      rw [hmap] at this
      simpa using this
    rw [dual_apply_eq_dotProduct f, dotProduct_mulVec] at hzero
    have hs : ((fun i => f (Pi.single i 1)) ᵥ* N) ⬝ᵥ Pi.single j 1
        = ((fun i => f (Pi.single i 1)) ᵥ* N) j := by simp
    rw [hs] at hzero
    simpa using hzero
  · rw [← dual_apply_eq_dotProduct f]; exact hf

/-- **Conservation certificates are complete.** For any finite set of reactions over a field, a demanded
net change is produced by some extents exactly when every linear quantity conserved by all the reactions
is unchanged by it. -/
theorem exists_mulVec_eq_iff_forall_conserved [DecidableEq ι] (N : Matrix ι ρ K) (b : ι → K) :
    (∃ v : ρ → K, N *ᵥ v = b) ↔ ∀ y : ι → K, y ᵥ* N = 0 → y ⬝ᵥ b = 0 := by
  classical
  constructor
  · rintro ⟨v, hv⟩ y hy
    exact dotProduct_eq_zero_of_mulVec_eq hv hy
  · intro h
    by_contra hb
    obtain ⟨y, hy, hne⟩ := exists_dotProduct_ne_zero_of_notMem_range hb
    exact hne (h y hy)

/-- **Impossibility form.** A net change is produced by no extents exactly when some conserved linear
quantity is changed by it. -/
theorem not_exists_mulVec_eq_iff_exists_certificate [DecidableEq ι] (N : Matrix ι ρ K) (b : ι → K) :
    (¬ ∃ v : ρ → K, N *ᵥ v = b) ↔ ∃ y : ι → K, y ᵥ* N = 0 ∧ y ⬝ᵥ b ≠ 0 := by
  rw [exists_mulVec_eq_iff_forall_conserved]
  push Not
  rfl

end BioCore.Chemistry.Stoichiometry
