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
- `oxidation_labelled_oxygen_iff` : with the compound's own oxygen followed as a label through every
  labelled form of O₂, CO₂ and water, the number of labelled oxygen atoms found in CO₂ is any number from
  0 to `min z (2 * x)` and no other.
- `oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen` : under the further premise that no labelled O₂
  is formed, the lower bound rises to `max 0 (z - y / 2)`.
- `oxidation_labelled_mass_mem_Icc` : the mass of the compound's atoms found in CO₂ lies in a range.

The statements speak about the species that are columns of their matrices and no others. "Complete
oxidation" is this premise: the only species that hold carbon are the compound and CO₂, and the only ones
that hold hydrogen are the compound and water. A product such as CO or an organic acid has no column and
is not covered. These are elementary consequences of linear balance.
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

/-- **Where the oxygen of an oxidised compound can go** (C, within the listed species). A compound of
`x` carbon, `y` hydrogen and `z` oxygen atoms, and its own oxygen followed as a separate conserved
quantity (a label). Columns: the compound; O₂ with no, one and two labelled oxygens; CO₂ with no, one and
two labelled oxygens; H₂O; labelled H₂O. Rows: C, H, unlabelled O, labelled O. These nine species are a
premise: CO₂ is the only product that holds carbon and water the only one that holds hydrogen, and every
labelled form of the three molecules is a column. Hypotheses: one unit of the compound is consumed
(`e 0 = -1`), and every species other than the compound and unlabelled O₂ is formed, not consumed
(`0 ≤ e i` for `2 ≤ i`), because the label is in the compound only at the start and no CO₂ or water
present before takes part; the sign of unlabelled O₂ is not assumed. Then a balanced change with `L`
labelled oxygen atoms in CO₂ exists exactly when `0 ≤ y` and `0 ≤ L ≤ min z (2 * x)`. The amounts are
real numbers. Exchange of the label with a pool of water or CO₂ that was there before is outside the
statement. Elementary linear balance. -/
theorem oxidation_labelled_oxygen_iff (x y z L : ℝ) :
    (∃ e : Fin 9 → ℝ,
        !![x, 0, 0, 0, 1, 1, 1, 0, 0; y, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
           z, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
          e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = L) ↔
      0 ≤ y ∧ 0 ≤ L ∧ L ≤ min z (2 * x) := by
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
    have p7 := hpos 7 (by decide)
    have p8 := hpos 8 (by decide)
    rw [le_min_iff]
    refine ⟨by linarith, by linarith, by linarith, by linarith⟩
  · rintro ⟨hy, h1, h2⟩
    rw [le_min_iff] at h2
    refine ⟨![-1, -(x - L / 2 + y / 4), 0, (z - L) / 2, x - L / 2, 0, L / 2, y / 2, 0], ?_, rfl, ?_, ?_⟩
    · funext i
      fin_cases i <;> simp [mulVec, dotProduct, Fin.sum_univ_succ] <;> ring
    · intro i hi
      fin_cases i
      · exact absurd hi (by decide)
      · exact absurd hi (by decide)
      · show (0 : ℝ) ≤ 0
        exact le_rfl
      · show (0 : ℝ) ≤ (z - L) / 2
        linarith [h2.1]
      · show (0 : ℝ) ≤ x - L / 2
        linarith [h2.2]
      · show (0 : ℝ) ≤ 0
        exact le_rfl
      · show (0 : ℝ) ≤ L / 2
        linarith
      · show (0 : ℝ) ≤ y / 2
        linarith
      · show (0 : ℝ) ≤ 0
        exact le_rfl
    · show (0 : ℝ) + 2 * (L / 2) = L
      ring

/-- **The same with no labelled O₂ formed** (C, within the listed species, and one further premise). As
`oxidation_labelled_oxygen_iff`, with the added hypotheses `e 2 = 0` and `e 3 = 0`: the compound's oxygen
does not leave as O₂. This is an assumption about the chemistry, not a consequence of conservation. Under
it the labelled oxygen that is not in CO₂ is in water, of which only `y / 2` is formed, so a balanced
change with `L` labelled oxygen atoms in CO₂ exists exactly when `max 0 (z - y / 2) ≤ L ≤ min z (2 * x)`.
The two theorems differ exactly when `y / 2 < z`. -/
theorem oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen (x y z L : ℝ) :
    (∃ e : Fin 9 → ℝ,
        !![x, 0, 0, 0, 1, 1, 1, 0, 0; y, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
           z, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
          e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 2 = 0 ∧ e 3 = 0 ∧ e 5 + 2 * e 6 = L) ↔
      max 0 (z - y / 2) ≤ L ∧ L ≤ min z (2 * x) := by
  constructor
  · rintro ⟨e, h, h0, hpos, h2, h3, hL⟩
    have hC := congrFun h 0
    have hH := congrFun h 1
    have hS := congrFun h 3
    simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC hH hS
    rw [h0] at hC hH hS
    rw [h2, h3] at hS
    have p4 := hpos 4 (by decide)
    have p5 := hpos 5 (by decide)
    have p6 := hpos 6 (by decide)
    have p7 := hpos 7 (by decide)
    have p8 := hpos 8 (by decide)
    rw [max_le_iff, le_min_iff]
    refine ⟨⟨by linarith, by linarith⟩, by linarith, by linarith⟩
  · rintro ⟨h1, h2⟩
    rw [max_le_iff] at h1
    rw [le_min_iff] at h2
    refine ⟨![-1, -(x + y / 4 - z / 2), 0, 0, x - L / 2, 0, L / 2, y / 2 - z + L, z - L],
      ?_, rfl, ?_, rfl, rfl, ?_⟩
    · funext i
      fin_cases i <;> simp [mulVec, dotProduct, Fin.sum_univ_succ] <;> ring
    · intro i hi
      fin_cases i
      · exact absurd hi (by decide)
      · exact absurd hi (by decide)
      · show (0 : ℝ) ≤ 0
        exact le_rfl
      · show (0 : ℝ) ≤ 0
        exact le_rfl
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

/-- **The mass found in CO₂ lies in a range** (C, within the listed species). For a balanced change as
in `oxidation_labelled_oxygen_iff`, any mass `mC` of a carbon atom and any non-negative mass `mO` of an
oxygen atom: the carbon in the three forms of CO₂ is `x` (the carbon row; CO₂ is the only product column
with carbon), so the mass of the compound's own atoms found in CO₂, `mC` per carbon and `mO` per labelled
oxygen, lies between `x * mC` and `x * mC + min z (2 * x) * mO`. This is membership only. That each
value of the labelled oxygen in between occurs is `oxidation_labelled_oxygen_iff`. The range is one point
when `min z (2 * x) * mO = 0`. -/
theorem oxidation_labelled_mass_mem_Icc (x y z mC mO : ℝ) (hO : 0 ≤ mO) (e : Fin 9 → ℝ)
    (h : !![x, 0, 0, 0, 1, 1, 1, 0, 0; y, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
            z, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0)
    (h0 : e 0 = -1) (hpos : ∀ i, 2 ≤ i → 0 ≤ e i) :
    mC * (e 4 + e 5 + e 6) + mO * (e 5 + 2 * e 6) ∈
      Set.Icc (x * mC) (x * mC + min z (2 * x) * mO) := by
  obtain ⟨-, hlo, hhi⟩ := (oxidation_labelled_oxygen_iff x y z (e 5 + 2 * e 6)).1 ⟨e, h, h0, hpos, rfl⟩
  have hC := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC
  rw [h0] at hC
  have hx : e 4 + e 5 + e 6 = x := by linarith
  rw [hx]
  constructor
  · nlinarith [mul_nonneg hlo hO]
  · nlinarith [mul_le_mul_of_nonneg_right hhi hO]

end BioCore.Chemistry.Stoichiometry
