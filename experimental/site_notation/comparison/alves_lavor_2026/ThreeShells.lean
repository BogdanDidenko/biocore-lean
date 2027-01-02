import Mathlib.Tactic
import Mathlib.Basic.Real.Basic

/-! Three shells that meet in every pair and have no common point. Not part of the library build.
Circle: radius 1, plane z = 0. Centres (2, 0), (-1, s), (-1, -s) with s ^ 2 = 3. Shells: 1 to 1.84. -/

/-- No point of the circle is within 1.84 of all three centres. -/
theorem no_common_point (x y s : ℝ) (hs : s ^ 2 = 3) (hc : x ^ 2 + y ^ 2 = 1)
    (h1 : (x - 2) ^ 2 + y ^ 2 ≤ 1.84 ^ 2) (h2 : (x + 1) ^ 2 + (y - s) ^ 2 ≤ 1.84 ^ 2)
    (h3 : (x + 1) ^ 2 + (y + s) ^ 2 ≤ 1.84 ^ 2) : False := by
  nlinarith

/-- The first two shells do meet on the circle: at (1/2, s/2), at distance with square 3 from both. -/
theorem first_pair_meets (s : ℝ) (hs : s ^ 2 = 3) :
    (1 / 2 : ℝ) ^ 2 + (s / 2) ^ 2 = 1 ∧ (1 / 2 - 2 : ℝ) ^ 2 + (s / 2) ^ 2 = 3 ∧
      (1 / 2 + 1 : ℝ) ^ 2 + (s / 2 - s) ^ 2 = 3 ∧ (1 : ℝ) ^ 2 ≤ 3 ∧ (3 : ℝ) ≤ 1.84 ^ 2 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> nlinarith

/-- The first and the third: at (1/2, -s/2). -/
theorem second_pair_meets (s : ℝ) (hs : s ^ 2 = 3) :
    (1 / 2 : ℝ) ^ 2 + (-s / 2) ^ 2 = 1 ∧ (1 / 2 - 2 : ℝ) ^ 2 + (-s / 2) ^ 2 = 3 ∧
      (1 / 2 + 1 : ℝ) ^ 2 + (-s / 2 + s) ^ 2 = 3 := by
  refine ⟨?_, ?_, ?_⟩ <;> nlinarith

/-- The second and the third: at (-1, 0). -/
theorem third_pair_meets (s : ℝ) (hs : s ^ 2 = 3) :
    (-1 : ℝ) ^ 2 + 0 ^ 2 = 1 ∧ (-1 + 1 : ℝ) ^ 2 + (0 - s) ^ 2 = 3 ∧ (-1 + 1 : ℝ) ^ 2 + (0 + s) ^ 2 = 3 := by
  refine ⟨?_, ?_, ?_⟩ <;> nlinarith

#print axioms no_common_point
