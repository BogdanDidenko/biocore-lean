module

public import BioCore.Core
public import BioCore.Chemistry.Stoichiometry.Balance
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Basic.Real.Basic
/-!

# Bridge: balance in the data layer and balance of matrices

## i. Overview

The data layer writes a reaction as a formal sum `FSum`, a list of (coefficient, species) with integer
coefficients and integer compositions, and decides `FSum.IsBalanced` by kernel computation. Here the same reaction
is read as a composition matrix (one column per term, one row per quantity) and a coefficient vector. The
two notions of balance agree, and by `IsBalanced.intCast` every reaction that the kernel checked is balanced
over `ℚ` and `ℝ`. The bridge is one theorem for all reactions: nothing is recomputed per reaction.

## ii. Key results

- `compositionMatrix`, `coeff` : the matrix reading of a formal sum.
- `mulVec_compositionMatrix` : the matrix product is the net amount of the data layer.
- `isBalanced_iff` : `FSum.IsBalanced r ↔ IsBalanced (compositionMatrix r) (coeff r)`.
- `isBalanced_real` : a reaction checked balanced by the kernel is balanced over `ℝ`.

-/

@[expose] public section

namespace BioCore.Bridge

open Matrix BioCore BioCore.Chemistry.Stoichiometry

/-- Composition matrix of a formal sum: one column per term, one row per quantity. -/
def compositionMatrix (r : FSum) : Matrix Qty (Fin r.length) ℤ :=
  fun q i => amount (r.get i).2.formula q

/-- Stoichiometric coefficients of a formal sum, one per term. -/
def coeff (r : FSum) : Fin r.length → ℤ := fun i => (r.get i).1

theorem mulVec_compositionMatrix (r : FSum) (q : Qty) :
    (compositionMatrix r *ᵥ coeff r) q = net r q := by
  induction r with
  | nil => simp [mulVec, dotProduct, net]
  | cons h t ih =>
    obtain ⟨c, s⟩ := h
    simp only [mulVec, dotProduct] at ih ⊢
    show ∑ x : Fin (t.length + 1), compositionMatrix ((c, s) :: t) q x * coeff ((c, s) :: t) x = _
    rw [Fin.sum_univ_succ, net, ← ih]
    simp only [compositionMatrix, coeff, List.get_cons_zero]
    congr 1
    exact mul_comm _ _

/-- The list form and the matrix form of balance agree. -/
theorem isBalanced_iff (r : FSum) : FSum.IsBalanced r ↔ IsBalanced (compositionMatrix r) (coeff r) := by
  unfold FSum.IsBalanced IsBalanced
  constructor
  · intro h; funext q; rw [mulVec_compositionMatrix, h q]; rfl
  · intro h q; rw [← mulVec_compositionMatrix, h]; rfl

/-- A reaction checked balanced by the kernel is balanced over the real numbers. -/
theorem isBalanced_real {r : FSum} (h : FSum.IsBalanced r) :
    IsBalanced ((compositionMatrix r).map (Int.cast : ℤ → ℝ)) (fun i => (coeff r i : ℝ)) :=
  ((isBalanced_iff r).1 h).intCast ℝ

end BioCore.Bridge
