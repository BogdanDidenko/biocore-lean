module

public import Mathlib.Basic.Real.Basic
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Data.Matrix.Mul
public import Mathlib.Tactic.FinCases
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Ring
/-!
# Complete oxidation has one stoichiometry (law C)

For a compound of carbon, hydrogen and oxygen only, conservation of the three elements fixes how much
O₂ is used and how much CO₂ and H₂O is formed, for every pathway. The respiratory quotient of a
substrate and the CO₂ formed per unit of a fuel are instances.

- `oxidation_balanced_iff` : the balanced changes are exactly the multiples of one reaction.
-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

/-- **Complete oxidation has one stoichiometry.** For a compound of carbon, hydrogen and oxygen only,
with `x`, `y` and `z` atoms of each (any real numbers here), every change of the amounts of the compound,
O₂, CO₂ and H₂O that conserves the three elements is a multiple of
`compound + (x + y/4 - z/2) O₂ → x CO₂ + (y/2) H₂O`. Rows of the matrix: C, H, O. When
`x + y/4 - z/2` is negative, O₂ is formed and not consumed. -/
theorem oxidation_balanced_iff (x y z : ℝ) (e : Fin 4 → ℝ) :
    !![x, 0, 1, 0; y, 0, 0, 2; z, 2, 2, 1] *ᵥ e = 0 ↔
      ∃ a : ℝ, e = a • ![-1, -(x + y / 4 - z / 2), x, y / 2] := by
  constructor
  · intro h
    have h0 := congrFun h 0
    have h1 := congrFun h 1
    have h2 := congrFun h 2
    simp [mulVec, dotProduct, Fin.sum_univ_four] at h0 h1 h2
    refine ⟨-e 0, ?_⟩
    ext i
    fin_cases i <;> simp <;> linarith
  · rintro ⟨a, rfl⟩
    ext i
    fin_cases i <;> simp [mulVec, dotProduct, Fin.sum_univ_four] <;> ring

end BioCore.Chemistry.Stoichiometry
