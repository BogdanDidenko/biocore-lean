module

public import BioCore.Laws.Direction
public import Mathlib.Analysis.SpecialFunctions.Log.Monotone
/-!
# An ideal dilute mixture has at most one equilibrium per composition class

Model, stated as a hypothesis of the theorem: the chemical potential of species `i` at amount `x i` is
`μ₀ i + RT * log (x i)` (activity equals amount; `potentialOfActivity`). No rate law is assumed.

- `ideal_equilibrium_unique` : two positive compositions that differ by a combination of the reactions
  and are both at equilibrium are equal.

Known result; the same uniqueness under mass action with detailed balance is part of the Lean
development of arXiv 2610.30808. Existence of an equilibrium is not claimed here.
-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix

variable {m n : ℕ}

/-- **At most one equilibrium per composition class.** -/
theorem ideal_equilibrium_unique (S : Matrix (Fin m) (Fin n) ℝ) (μ₀ : Fin m → ℝ) {RT : ℝ}
    (hRT : 0 < RT) {x y : Fin m → ℝ} (hx : ∀ i, 0 < x i) (hy : ∀ i, 0 < y i)
    (hclass : ∃ w : Fin n → ℝ, y - x = S *ᵥ w)
    (hex : Sᵀ *ᵥ potentialOfActivity μ₀ RT x = 0) (hey : Sᵀ *ᵥ potentialOfActivity μ₀ RT y = 0) :
    x = y := by
  obtain ⟨w, hw⟩ := hclass
  have hzero : (y - x) ⬝ᵥ (potentialOfActivity μ₀ RT y - potentialOfActivity μ₀ RT x) = 0 := by
    rw [hw, dotProduct_comm, dotProduct_mulVec, ← mulVec_transpose, mulVec_sub, hex, hey]
    simp
  have hterm : ∀ i, 0 ≤ (y i - x i) * (Real.log (y i) - Real.log (x i)) := by
    intro i
    rcases le_total (x i) (y i) with h | h
    · exact mul_nonneg (by linarith) (by linarith [Real.log_le_log (hx i) h])
    · exact mul_nonneg_of_nonpos_of_nonpos (by linarith) (by linarith [Real.log_le_log (hy i) h])
  have hsum : ∑ i, (y i - x i) * (Real.log (y i) - Real.log (x i)) = 0 := by
    have : (y - x) ⬝ᵥ (potentialOfActivity μ₀ RT y - potentialOfActivity μ₀ RT x)
        = RT * ∑ i, (y i - x i) * (Real.log (y i) - Real.log (x i)) := by
      unfold dotProduct potentialOfActivity
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [Pi.sub_apply]
      ring
    rw [this] at hzero
    rcases mul_eq_zero.mp hzero with h | h
    · exact absurd h hRT.ne'
    · exact h
  funext i
  have hi := (Finset.sum_eq_zero_iff_of_nonneg fun i _ => hterm i).mp hsum i (Finset.mem_univ i)
  rcases mul_eq_zero.mp hi with h | h
  · linarith
  · have := Real.log_injOn_pos (Set.mem_Ioi.mpr (hy i)) (Set.mem_Ioi.mpr (hx i)) (by linarith)
    exact this.symm

end BioCore.Laws.Direction
