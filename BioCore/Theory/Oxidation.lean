module

public import BioCore.Theory.Universe
public import Mathlib.Basic.Real.Basic
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Data.Matrix.Mul
public import Mathlib.Tactic.FinCases
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.LinearCombination
/-!
# Complete oxidation has one stoichiometry (law C)

For a compound of carbon, hydrogen and oxygen only, conservation of the three elements fixes the balanced
net changes of the amounts of the compound, O₂, CO₂ and H₂O up to one factor. The species are a premise
of every statement in this file; the labelled-oxygen statements have two more: one unit of the compound is
consumed, and no species other than the compound and unlabelled O₂ is consumed.

- `oxidation_balanced_iff` : the balanced changes of the four amounts are exactly the multiples of one
  reaction.
- `oxidation_of_closed` : the forward direction in the universe of compositions, for any two mixtures,
  with the list as a premise: no carbon, hydrogen or oxygen is taken up in net by species other than the four.
- `oxidation_labelled_oxygen_iff` : within nine listed species (the compound with all of its oxygen
  labelled, and every labelled form of O₂, CO₂ and water), a balanced change with `L` of the compound's
  oxygen atoms in CO₂ exists exactly when `0 ≤ y` and `0 ≤ L ≤ min z (2 * x)`.
- `oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen` : under the further premise that the amounts of
  labelled O₂ do not change, exactly when `max 0 (z - y / 2) ≤ L ≤ min z (2 * x)`.
- `oxidation_labelled_mass_mem_Icc` : within the nine species and for `0 ≤ mO`, the mass of the compound's
  carbon and oxygen found in CO₂ lies between `x * mC` and `x * mC + min z (2 * x) * mO`.

The statements speak about the species that are columns of their matrices and no others. "Complete
oxidation" is this premise: the only species that hold carbon are the compound and CO₂, and the only ones
that hold hydrogen are the compound and water. A product such as CO or an organic acid has no column and
is not covered. What holds for any set of species is a ceiling: `budget_bound` and `budget_bound_of_ratio`
in `Budget.lean`. These are elementary consequences of linear balance.
-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

/-- **Complete oxidation has one stoichiometry** (C, within four listed species). For a compound of
carbon, hydrogen and oxygen only, with `x`, `y` and `z` atoms of each (any real numbers here), a change
`e` of the amounts of the compound, O₂, CO₂ and H₂O conserves the three elements exactly when it is a
multiple of `compound + (x + y/4 - z/2) O₂ → x CO₂ + (y/2) H₂O`. Rows of the matrix: C, H, O. The four
species are a premise: `e` is a net change of their amounts, and a product with no column, such as CO, is
not covered. When `x + y/4 - z/2` is negative, a positive multiple forms O₂. -/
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

/-- **Complete oxidation, with the list as a premise** (C). No species is listed in a type here: `a` and
`b` are any two mixtures of the universe of compositions, over any conserved quantities `κ` among which
are `C`, `H` and `O`. `X` is any composition, and `O₂`, `CO₂`, `H₂O` are compositions with the stated
numbers of the three atoms. Hypotheses: carbon, hydrogen and oxygen are conserved between `a` and `b`, and
the species other than these four take up no carbon, no hydrogen and no oxygen in net. Then the amounts of
the four change by a multiple of `X + (x + y/4 - z/2) O₂ → x CO₂ + (y/2) H₂O`, where `x`, `y`, `z` are the
numbers of the three atoms in `X`. A species is its composition: the change of `X` is the change of all
species with that composition together, and each of the four is one composition, not a molecule in all
its labelled or charged forms. The closure premise is what the matrix form `oxidation_balanced_iff` leaves
unsaid; a product such as CO breaks it. -/
theorem oxidation_of_closed {κ : Type*} {C H O : κ} {X O₂ CO₂ H₂O : κ → ℤ}
    (hO₂ : O₂ C = 0 ∧ O₂ H = 0 ∧ O₂ O = 2) (hCO₂ : CO₂ C = 1 ∧ CO₂ H = 0 ∧ CO₂ O = 2)
    (hH₂O : H₂O C = 0 ∧ H₂O H = 2 ∧ H₂O O = 1) (hX : X ≠ O₂ ∧ X ≠ CO₂ ∧ X ≠ H₂O)
    {a b : Universe.Mixture κ}
    (hC : Universe.total a C = Universe.total b C) (hH : Universe.total a H = Universe.total b H)
    (hOx : Universe.total a O = Universe.total b O)
    (cC : Universe.uptakeOutside {X, O₂, CO₂, H₂O} a b C = 0)
    (cH : Universe.uptakeOutside {X, O₂, CO₂, H₂O} a b H = 0)
    (cO : Universe.uptakeOutside {X, O₂, CO₂, H₂O} a b O = 0) :
    ∃ t : ℝ, (b - a) X = -t ∧ (b - a) O₂ = -t * (X C + X H / 4 - X O / 2) ∧
      (b - a) CO₂ = t * X C ∧ (b - a) H₂O = t * (X H / 2) := by
  classical
  have h12 : O₂ ≠ CO₂ := fun h => by have := congrFun h C; omega
  have h13 : O₂ ≠ H₂O := fun h => by have := congrFun h H; omega
  have h23 : CO₂ ≠ H₂O := fun h => by have := congrFun h C; omega
  have hS : (({X, O₂, CO₂, H₂O} : Finset (κ → ℤ)) : Set (κ → ℤ)) = {X, O₂, CO₂, H₂O} := by simp
  have key : ∀ k : κ, Universe.total a k = Universe.total b k →
      Universe.uptakeOutside {X, O₂, CO₂, H₂O} a b k = 0 →
      (b - a) X * (X k : ℝ) + ((b - a) O₂ * (O₂ k : ℝ) + ((b - a) CO₂ * (CO₂ k : ℝ) +
        (b - a) H₂O * (H₂O k : ℝ))) = 0 := by
    intro k hk ck
    have h := Universe.total_inside_apply_eq_neg_uptakeOutside {X, O₂, CO₂, H₂O} hk
    rw [ck, neg_zero, ← hS, Universe.total_inside_finset] at h
    rw [Finset.sum_insert (by simp [hX.1, hX.2.1, hX.2.2]), Finset.sum_insert (by simp [h12, h13]),
      Finset.sum_insert (by simp [h23]), Finset.sum_singleton] at h
    exact h
  have eC := key C hC cC
  have eH := key H hH cH
  have eO := key O hOx cO
  rw [hO₂.1, hCO₂.1, hH₂O.1] at eC
  rw [hO₂.2.1, hCO₂.2.1, hH₂O.2.1] at eH
  rw [hO₂.2.2, hCO₂.2.2, hH₂O.2.2] at eO
  push_cast at eC eH eO
  simp only [Finsupp.coe_sub, Pi.sub_apply] at eC eH eO ⊢
  refine ⟨-(b X - a X), by ring, ?_, ?_, ?_⟩
  · linear_combination (1 / 2 : ℝ) * eO - eC - (1 / 4 : ℝ) * eH
  · linear_combination eC
  · linear_combination (1 / 2 : ℝ) * eH

/-- **Where the oxygen of an oxidised compound can go** (C, within nine listed species). A compound of
`x` carbon, `y` hydrogen and `z` oxygen atoms, and its own oxygen followed as a separate conserved
quantity (a label). Columns: the compound, with all of its oxygen labelled; O₂ with no, one and two
labelled oxygens; CO₂ with no, one and two labelled oxygens; H₂O; labelled H₂O. Rows: C, H, unlabelled O,
labelled O. The nine species are a premise. Left out, with no column: every other species, for instance
CO, an organic acid, H₂ or H₂O₂, and the compound with only a part of its oxygen labelled, so an exchange
of the compound's oxygen before it is oxidised is not covered. Hypotheses: one unit of the compound is
consumed (`e 0 = -1`), and no species other than the compound and unlabelled O₂ is consumed (`0 ≤ e i`
for `2 ≤ i`), so a change that consumes CO₂ or water present before is not covered either; the sign of
unlabelled O₂ is not assumed. Then a balanced change with `L` labelled oxygen atoms in
CO₂ exists exactly when `0 ≤ y` and `0 ≤ L ≤ min z (2 * x)`. Labelled O₂ may be formed; when
`y / 2 < z`, values of `L` below `z - y / 2` need it (see the next theorem). `x`, `y`, `z` and `L` are
any real numbers, and `L` is a net change. Ceilings for any set of species are `budget_bound` and
`budget_bound_of_ratio`. -/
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

/-- **The same with no change of labelled O₂** (C, within the nine listed species, and one further
premise). As `oxidation_labelled_oxygen_iff`, with the added hypotheses `e 2 = 0` and `e 3 = 0`: the
amounts of the two forms of O₂ that hold a labelled oxygen do not change. This is an assumption about the
chemistry, not a consequence of conservation. Under it a balanced change with `L` labelled oxygen atoms in
CO₂ exists exactly when `max 0 (z - y / 2) ≤ L ≤ min z (2 * x)`. The two bounds give `0 ≤ y`, which is
therefore not written as a separate condition. -/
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

/-- **The mass found in CO₂ lies in a range** (C, within the nine listed species). For a balanced change
under the hypotheses of `oxidation_labelled_oxygen_iff`, any mass `mC` of a carbon atom and any
non-negative mass `mO` of an oxygen atom: the number `mC * (e 4 + e 5 + e 6) + mO * (e 5 + 2 * e 6)`,
which is `mC` per carbon atom in the three forms of CO₂ and `mO` per labelled oxygen atom in them, lies
between `x * mC` and `x * mC + min z (2 * x) * mO`. This is membership only. That each value of the
labelled oxygen in between occurs is `oxidation_labelled_oxygen_iff`. -/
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
