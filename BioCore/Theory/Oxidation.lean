module

public import Mathlib.Basic.Real.Basic
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Data.Matrix.Mul
public import Mathlib.Tactic.FinCases
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
/-!
# Complete oxidation has one stoichiometry (law C)

For a compound of carbon, hydrogen and oxygen only, conservation of the three elements fixes how much
O₂ is used and how much CO₂ and H₂O is formed, for every pathway. The respiratory quotient of a
substrate and the CO₂ formed per unit of a fuel are instances.

- `oxidation_balanced_iff` : the balanced changes are exactly the multiples of one reaction.
- `oxidation_labelled_oxygen_iff` : with the compound's own oxygen followed as a label, the number of
  labelled oxygen atoms that leave in CO₂ can be anything between two bounds and nothing else.
- `oxidation_labelled_mass_mem_Icc` : so the mass of the compound's atoms that leaves in CO₂ lies in a
  range; conservation does not give its value.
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

/-- **Where the oxygen of an oxidised compound can go** (C). A compound of `x` carbon, `y` hydrogen and
`z` oxygen atoms is oxidised completely, and its own oxygen is followed as a separate conserved quantity
(a label). Columns: the compound, O₂, CO₂ with no, one and two labelled oxygens, H₂O, labelled H₂O. Rows:
C, H, unlabelled O, labelled O. One unit of the compound is consumed and the five products are formed,
not consumed; O₂ may go either way. Then the number `L` of labelled oxygen atoms that leave in CO₂ can
be any number from `max 0 (z - y / 2)` to `min z (2 * x)`, and no other. Conservation fixes where the
carbon and the hydrogen go and leaves the oxygen open. The statement follows the atoms of the compound,
not exchange of oxygen between CO₂ and water after they are formed. The amounts are real numbers. No
hypothesis on `x`, `y`, `z` is needed: when the range is empty no such change exists. -/
theorem oxidation_labelled_oxygen_iff (x y z L : ℝ) :
    (∃ e : Fin 7 → ℝ,
        !![x, 0, 1, 1, 1, 0, 0; y, 0, 0, 0, 0, 2, 2; 0, 2, 2, 1, 0, 1, 0; z, 0, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
          e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 3 + 2 * e 4 = L) ↔
      max 0 (z - y / 2) ≤ L ∧ L ≤ min z (2 * x) := by
  constructor
  · rintro ⟨e, h, h0, hpos, hL⟩
    have hC := congrFun h 0
    have hH := congrFun h 1
    have hS := congrFun h 3
    simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC hH hS
    rw [h0] at hC hH hS
    have p2 := hpos 2 (by decide)
    have p3 := hpos 3 (by decide)
    have p4 := hpos 4 (by decide)
    have p5 := hpos 5 (by decide)
    have p6 := hpos 6 (by decide)
    rw [max_le_iff, le_min_iff]
    refine ⟨⟨by linarith, by linarith⟩, by linarith, by linarith⟩
  · rintro ⟨h1, h2⟩
    rw [max_le_iff] at h1
    rw [le_min_iff] at h2
    refine ⟨![-1, -(x + y / 4 - z / 2), x - L / 2, 0, L / 2, y / 2 - z + L, z - L], ?_, rfl, ?_, ?_⟩
    · funext i
      fin_cases i <;> simp [mulVec, dotProduct, Fin.sum_univ_succ] <;> ring
    · intro i hi
      fin_cases i
      · exact absurd hi (by decide)
      · exact absurd hi (by decide)
      · show (0 : ℝ) ≤ x - L / 2
        linarith [h2.2]
      · show (0 : ℝ) ≤ 0
        exact le_rfl
      · show (0 : ℝ) ≤ L / 2
        linarith [h1.1]
      · show (0 : ℝ) ≤ y / 2 - z + L
        linarith [h1.2]
      · show (0 : ℝ) ≤ z - L
        linarith [h2.1]
    · show (0 : ℝ) + 2 * (L / 2) = L
      ring

/-- **The mass that leaves in CO₂ lies in a range** (C). In a complete oxidation as in
`oxidation_labelled_oxygen_iff`, with any mass `mC` of a carbon atom and any non-negative mass `mO` of an
oxygen atom, the mass of the compound's own atoms found in CO₂ is `x * mC` for the carbon plus `mO` for
each labelled oxygen, and lies between `x * mC + max 0 (z - y / 2) * mO` and
`x * mC + min z (2 * x) * mO`. By `oxidation_labelled_oxygen_iff` every value of the labelled oxygen in
between occurs, so conservation gives this range and not a value. -/
theorem oxidation_labelled_mass_mem_Icc (x y z mC mO : ℝ) (hO : 0 ≤ mO) (e : Fin 7 → ℝ)
    (h : !![x, 0, 1, 1, 1, 0, 0; y, 0, 0, 0, 0, 2, 2; 0, 2, 2, 1, 0, 1, 0; z, 0, 0, 1, 2, 0, 1] *ᵥ e = 0)
    (h0 : e 0 = -1) (hpos : ∀ i, 2 ≤ i → 0 ≤ e i) :
    mC * (e 2 + e 3 + e 4) + mO * (e 3 + 2 * e 4) ∈
      Set.Icc (x * mC + max 0 (z - y / 2) * mO) (x * mC + min z (2 * x) * mO) := by
  obtain ⟨hlo, hhi⟩ := (oxidation_labelled_oxygen_iff x y z (e 3 + 2 * e 4)).1 ⟨e, h, h0, hpos, rfl⟩
  have hC := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC
  rw [h0] at hC
  have hx : e 2 + e 3 + e 4 = x := by linarith
  rw [hx]
  constructor
  · nlinarith [mul_le_mul_of_nonneg_right hlo hO]
  · nlinarith [mul_le_mul_of_nonneg_right hhi hO]

end BioCore.Chemistry.Stoichiometry
