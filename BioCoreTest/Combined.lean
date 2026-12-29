module

public import BioCore.Laws.ClosedSystem
public import BioCore.Laws.IdealEquilibrium
public import BioCore.Theory.Budget
public import BioCore.Theory.Oxidation
public import BioCore.Theory.Reconciliation
public import Mathlib.Analysis.Calculus.Deriv.Mul
/-!
# Tests: oxidation stoichiometry, interval reconciliation, a closed system, a network seen from outside

Formulas written here: glucose C₆H₁₂O₆ (CHEBI:17925) and a triglyceride C₅₅H₁₀₄O₆ (an illustrative
formula; reported as an average human fat by Meerman and Brown, BMJ 2014, not read in full). Oxalic acid
C₂H₂O₄ and carbonic acid H₂CO₃ appear as formulas only. The numbers of the reconciliation and the closed
system are illustrations, not measurements.
-/

@[expose] public section

namespace BioCoreTest.Combined

open Matrix Relation BioCore.Chemistry.Stoichiometry BioCore.Laws.Direction

/-! ## 1. Complete oxidation -/

/-- Glucose: a change of the amounts of glucose, O₂, CO₂ and H₂O is balanced exactly when it is a multiple
of `glucose + 6 O₂ → 6 CO₂ + 6 H₂O`. The four species are a premise. -/
example (e : Fin 4 → ℝ) :
    !![(6 : ℝ), 0, 1, 0; 12, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0 ↔ ∃ a : ℝ, e = a • ![-1, -6, 6, 6] := by
  rw [oxidation_balanced_iff]
  norm_num

/-- The triglyceride: a change of the amounts of the fat, O₂, CO₂ and H₂O is balanced exactly when it is
a multiple of `fat + 78 O₂ → 55 CO₂ + 52 H₂O`. The four species are a premise. -/
theorem fat_oxidation (e : Fin 4 → ℝ) :
    !![(55 : ℝ), 0, 1, 0; 104, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0 ↔
      ∃ a : ℝ, e = a • ![-1, -78, 55, 52] := by
  rw [oxidation_balanced_iff]
  norm_num

/-- False variant refused: one fat with 78 O₂ cannot give 54 CO₂ and 52 H₂O. -/
example : !![(55 : ℝ), 0, 1, 0; 104, 0, 0, 2; 6, 2, 2, 1] *ᵥ ![-1, -78, 54, 52] ≠ 0 := by
  intro h
  have := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_four] at this
  norm_num at this

/-- The four species are a premise: with a fifth column for CO the change
`fat + 77.5 O₂ → 54 CO₂ + CO + 52 H₂O` is balanced (54 CO₂ per fat, not 55). -/
example : !![(55 : ℝ), 0, 1, 0, 1; 104, 0, 0, 2, 0; 6, 2, 2, 1, 1] *ᵥ ![-1, -155 / 2, 54, 52, 1] = 0 := by
  funext i
  fin_cases i <;> norm_num [mulVec, dotProduct, Fin.sum_univ_succ]

/-- A further species whose amount does not change in the end leaves the conclusion in place: if the net
change of CO is zero, the other four change by a multiple of the reaction. -/
example (e : Fin 5 → ℝ)
    (h : !![(55 : ℝ), 0, 1, 0, 1; 104, 0, 0, 2, 0; 6, 2, 2, 1, 1] *ᵥ e = 0) (h4 : e 4 = 0) :
    ∃ a : ℝ, ![e 0, e 1, e 2, e 3] = a • ![-1, -78, 55, 52] := by
  refine (fat_oxidation _).1 ?_
  funext i
  have hi := congrFun h i
  fin_cases i <;> simp [mulVec, dotProduct, Fin.sum_univ_succ, h4] at hi ⊢ <;> linarith

/-- With atom masses 12, 1 and 16 the fat, O₂, CO₂ and H₂O weigh 860, 32, 44 and 18, and every balanced
change of the four keeps the total mass: here the balance of mass is the balance of atoms. -/
example (e : Fin 4 → ℝ) (h : !![(55 : ℝ), 0, 1, 0; 104, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0) :
    860 * e 0 + 32 * e 1 + 44 * e 2 + 18 * e 3 = 0 := by
  obtain ⟨a, rfl⟩ := (fat_oxidation e).1 h
  simp
  ring

/-! ### The fat's own oxygen, followed as a label

Nine species: the fat; O₂ with no, one and two of the fat's oxygens; CO₂ with no, one and two; H₂O; H₂O
with the fat's oxygen. The list is a premise (see `oxidation_labelled_oxygen_iff`). -/

/-- Within the nine species, any number from 0 to 6 of the fat's six oxygen atoms can be found in CO₂,
and no other number. -/
theorem fat_labelled_oxygen (L : ℝ) :
    (∃ e : Fin 9 → ℝ,
      !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
        e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = L) ↔ 0 ≤ L ∧ L ≤ 6 := by
  rw [oxidation_labelled_oxygen_iff]
  norm_num

/-- False variant refused: seven of the fat's oxygen atoms cannot be found in CO₂; it has six. -/
example : ¬ ∃ e : Fin 9 → ℝ,
    !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = 7 := by
  rw [fat_labelled_oxygen]
  norm_num

/-- With masses 12 and 16 for C and O, the fat's own atoms found in CO₂ weigh between 660 and 756 of its
860, within the nine species. -/
theorem fat_mass_in_carbonDioxide (e : Fin 9 → ℝ)
    (h : !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0)
    (h0 : e 0 = -1) (hpos : ∀ i, 2 ≤ i → 0 ≤ e i) :
    12 * (e 4 + e 5 + e 6) + 16 * (e 5 + 2 * e 6) ∈ Set.Icc (660 : ℝ) 756 := by
  have := oxidation_labelled_mass_mem_Icc 55 104 6 12 16 (by norm_num) e h h0 hpos
  norm_num at this ⊢
  exact this

/-- The lower end is attained: a change with 660. -/
example : ∃ e : Fin 9 → ℝ,
    !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ 12 * (e 4 + e 5 + e 6) + 16 * (e 5 + 2 * e 6) = 660 := by
  obtain ⟨e, h, h0, hpos, hL⟩ := (fat_labelled_oxygen 0).2 ⟨le_rfl, by norm_num⟩
  refine ⟨e, h, h0, hpos, ?_⟩
  have hC := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC
  rw [h0] at hC
  linarith

/-- The upper end is attained: a change with 756. -/
example : ∃ e : Fin 9 → ℝ,
    !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ 12 * (e 4 + e 5 + e 6) + 16 * (e 5 + 2 * e 6) = 756 := by
  obtain ⟨e, h, h0, hpos, hL⟩ := (fat_labelled_oxygen 6).2 ⟨by norm_num, le_rfl⟩
  refine ⟨e, h, h0, hpos, ?_⟩
  have hC := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC
  rw [h0] at hC
  linarith

/-- False variant refused: no such change has 757. -/
example : ¬ ∃ e : Fin 9 → ℝ,
    !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ 12 * (e 4 + e 5 + e 6) + 16 * (e 5 + 2 * e 6) = 757 := by
  rintro ⟨e, h, h0, hpos, hm⟩
  have := fat_mass_in_carbonDioxide e h h0 hpos
  rw [hm, Set.mem_Icc] at this
  linarith [this.2]

/-- The fat under the further premise that the amounts of labelled O₂ do not change: the same 0 to 6
(`z - y / 2 = 6 - 52` is negative). -/
theorem fat_labelled_oxygen_of_unlabelled_dioxygen (L : ℝ) :
    (∃ e : Fin 9 → ℝ,
      !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
        e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 2 = 0 ∧ e 3 = 0 ∧ e 5 + 2 * e 6 = L) ↔
      0 ≤ L ∧ L ≤ 6 := by
  rw [oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen]
  norm_num

/-- So the lower end 660 is attained under that premise too. -/
example : ∃ e : Fin 9 → ℝ,
    !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 2 = 0 ∧ e 3 = 0 ∧
      12 * (e 4 + e 5 + e 6) + 16 * (e 5 + 2 * e 6) = 660 := by
  obtain ⟨e, h, h0, hpos, h2, h3, hL⟩ :=
    (fat_labelled_oxygen_of_unlabelled_dioxygen 0).2 ⟨le_rfl, by norm_num⟩
  refine ⟨e, h, h0, hpos, h2, h3, ?_⟩
  have hC := congrFun h 0
  simp [mulVec, dotProduct, Fin.sum_univ_succ] at hC
  rw [h0] at hC
  linarith

/-- False variant refused: a formula with a negative number of hydrogen atoms (`x = 1`, `y = -2`,
`z = 1`) has no such change: the condition `0 ≤ y` fails. -/
example : ¬ ∃ e : Fin 9 → ℝ,
    !![(1 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; -2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        1, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = 0 := by
  rw [oxidation_labelled_oxygen_iff]
  norm_num

/-- Oxalic acid C₂H₂O₄ has more oxygen than the water formed can hold (`y / 2 < z`), so the premise
"the amounts of labelled O₂ do not change" changes the answer: 0 to 4 labelled atoms in CO₂ without it. -/
example (L : ℝ) :
    (∃ e : Fin 9 → ℝ,
      !![(2 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        4, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
        e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = L) ↔ 0 ≤ L ∧ L ≤ 4 := by
  rw [oxidation_labelled_oxygen_iff]
  norm_num

/-- And 3 to 4 with the premise. -/
theorem oxalic_labelled_oxygen_of_unlabelled_dioxygen (L : ℝ) :
    (∃ e : Fin 9 → ℝ,
      !![(2 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        4, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
        e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 2 = 0 ∧ e 3 = 0 ∧ e 5 + 2 * e 6 = L) ↔
      3 ≤ L ∧ L ≤ 4 := by
  rw [oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen]
  norm_num

/-- False variant refused: with the premise, two labelled atoms in CO₂ are impossible for oxalic acid. -/
example : ¬ ∃ e : Fin 9 → ℝ,
    !![(2 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        4, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 2 = 0 ∧ e 3 = 0 ∧ e 5 + 2 * e 6 = 2 := by
  rw [oxalic_labelled_oxygen_of_unlabelled_dioxygen]
  norm_num

/-- Carbonic acid H₂CO₃ has more oxygen than its CO₂ can hold (`2 * x < z`): at most 2 of its 3 oxygen
atoms are found in CO₂. -/
theorem carbonic_labelled_oxygen (L : ℝ) :
    (∃ e : Fin 9 → ℝ,
      !![(1 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        3, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
        e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = L) ↔ 0 ≤ L ∧ L ≤ 2 := by
  rw [oxidation_labelled_oxygen_iff]
  norm_num

/-- False variant refused: three. -/
example : ¬ ∃ e : Fin 9 → ℝ,
    !![(1 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        3, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 5 + 2 * e 6 = 3 := by
  rw [carbonic_labelled_oxygen]
  norm_num

/-- Carbonic acid under the further premise that the amounts of labelled O₂ do not change: exactly two
(`z - y / 2 = 3 - 1` and `2 * x = 2`). -/
example (L : ℝ) :
    (∃ e : Fin 9 → ℝ,
      !![(1 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
        3, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
        e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 2 = 0 ∧ e 3 = 0 ∧ e 5 + 2 * e 6 = L) ↔ L = 2 := by
  rw [oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen]
  norm_num
  constructor
  · rintro ⟨h1, h2⟩
    linarith
  · rintro rfl
    norm_num

/-! ### Three premises of the nine-species statements are needed

Three balanced changes outside the premises. Each has a value that the statements above exclude, so the
premise it breaks is not decoration. -/

/-- The compound must be present only in its fully labelled form, one unit of it. With a column for the
unlabelled fat (columns: labelled fat, unlabelled fat, O₂, CO₂, CO₂ with one and with two labelled oxygens,
H₂O), two labelled fats can give one unlabelled fat: 55 carbon atoms of fat are consumed in net, and 12 of
the followed oxygen atoms are in CO₂, not at most 6. -/
example :
    !![(55 : ℝ), 55, 0, 1, 1, 1, 0; 104, 104, 0, 0, 0, 0, 2; 0, 6, 2, 2, 1, 0, 1;
      6, 0, 0, 0, 1, 2, 0] *ᵥ ![-2, 1, -78, 49, 0, 6, 52] = 0 ∧
    (![-2, 1, -78, 49, 0, 6, 52] 4 + 2 * ![-2, 1, -78, 49, 0, 6, 52] 5 : ℝ) = 12 := by
  constructor
  · funext i
    fin_cases i <;> norm_num [mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num

/-- No water may be consumed. Oxalic acid with the amounts of labelled O₂ unchanged: if three unlabelled
waters present before are consumed, none of the followed oxygen atoms is in CO₂, not at least 3. The change
is balanced for the nine species and breaks only `0 ≤ e 7`. -/
example :
    !![(2 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
      4, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ ![-1, -1 / 2, 0, 0, 2, 0, 0, -3, 4] = 0 ∧
    (![-1, -1 / 2, 0, 0, 2, 0, 0, -3, 4] 5 + 2 * ![-1, -1 / 2, 0, 0, 2, 0, 0, -3, 4] 6 : ℝ) = 0 := by
  constructor
  · funext i
    fin_cases i <;> norm_num [mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num

/-- No CO₂ may be consumed. Carbonic acid: if one unlabelled CO₂ present before is consumed, all three of
the followed oxygen atoms are in CO₂, not at most 2. The change is balanced for the nine species and breaks
only `0 ≤ e 4`. -/
example :
    !![(1 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 2, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
      3, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ ![-1, 0, 0, 0, -1, 1, 1, 1, 0] = 0 ∧
    (![-1, 0, 0, 0, -1, 1, 1, 1, 0] 5 + 2 * ![-1, 0, 0, 0, -1, 1, 1, 1, 0] 6 : ℝ) = 3 := by
  constructor
  · funext i
    fin_cases i <;> norm_num [mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num

/-! ### What holds with no list of species

Any finite type of species, any real balance matrix, any world whose steps obey it. `c` is the row of
carbon, with non-negative entries; `l` is the row of the followed oxygen, non-negative in the first theorem
and of any sign in the last. The statements here are ceilings. -/

/-- A start that holds 55 carbon atoms and 6 followed oxygen atoms (for instance one fat next to species
that hold neither). Whatever products are observed, next to whatever else, hold at most 55 of the carbon
and 6 of the followed oxygen; with masses 12 and 16 that is at most 756. -/
theorem fat_own_atoms_ceiling_everywhere {κ ι : Type*} [Fintype ι] {A : Matrix κ ι ℝ}
    {r : (ι → ℝ) → (ι → ℝ) → Prop} (hr : IsAdmissible A r) {c l : κ}
    (hc : ∀ i, 0 ≤ A c i) (hl : ∀ i, 0 ≤ A l i) {a p b : ι → ℝ}
    (hac : (A *ᵥ a) c = 55) (hal : (A *ᵥ a) l = 6)
    (h : ReflTransGen r a b) (ho : Observed p b) :
    (A *ᵥ p) c ≤ 55 ∧ (A *ᵥ p) l ≤ 6 ∧ 12 * (A *ᵥ p) c + 16 * (A *ᵥ p) l ≤ 756 := by
  have h1 := budget_bound hr hc h ho
  have h2 := budget_bound hr hl h ho
  rw [hac] at h1
  rw [hal] at h2
  exact ⟨h1, h2, by linarith⟩

/-- False variant refused, in every such world: products that hold 56 carbon atoms. -/
theorem fat_carbon_56_refused_everywhere {κ ι : Type*} [Fintype ι] {A : Matrix κ ι ℝ}
    {r : (ι → ℝ) → (ι → ℝ) → Prop} (hr : IsAdmissible A r) {c : κ}
    (hc : ∀ i, 0 ≤ A c i) {a p : ι → ℝ} (hac : (A *ᵥ a) c = 55) (hpc : (A *ᵥ p) c = 56) :
    ¬ ∃ b, ReflTransGen r a b ∧ Observed p b :=
  not_observed_of_budget_lt hr hc (by rw [hac, hpc]; norm_num)

/-- The ceilings 55 and 6 are attained in one world: with the nine species of
`fat_labelled_oxygen` and every balanced step allowed, one fat and 78 O₂ reach a state in which the CO₂
observed (52 unlabelled, 3 doubly labelled) holds 55 carbon and 6 followed oxygen atoms. -/
example : ∃ b,
    ReflTransGen (ChemStep !![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2;
      0, 2, 1, 0, 2, 1, 0, 1, 0; 6, 0, 1, 2, 0, 1, 2, 0, 1]) ![1, 78, 0, 0, 0, 0, 0, 0, 0] b ∧
    Observed ![0, 0, 0, 0, 52, 0, 3, 0, 0] b ∧
    (!![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
      6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ ![0, 0, 0, 0, 52, 0, 3, 0, 0]) 0 = 55 ∧
    (!![(55 : ℝ), 0, 0, 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 0, 0, 2, 2; 0, 2, 1, 0, 2, 1, 0, 1, 0;
      6, 0, 1, 2, 0, 1, 2, 0, 1] *ᵥ ![0, 0, 0, 0, 52, 0, 3, 0, 0]) 3 = 6 := by
  refine ⟨![0, 0, 0, 0, 52, 0, 3, 52, 0], ?_, ⟨![0, 0, 0, 0, 0, 0, 0, 52, 0], ?_, ?_⟩, ?_, ?_⟩
  · rw [reflTransGen_chemStep_iff]
    funext i
    fin_cases i <;> norm_num [mulVec, dotProduct, Fin.sum_univ_succ]
  · intro i
    fin_cases i <;> simp
  · funext i
    fin_cases i <;> simp
  · norm_num [mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num [mulVec, dotProduct, Fin.sum_univ_succ]

/-- With no list: a start that holds one carbon atom and any amount of followed oxygen (three for carbonic
acid; not a hypothesis). Observed non-negative products whose species each hold at most two followed oxygen
atoms per carbon atom, so no observed species holds followed oxygen without carbon, hold at most two of
them. -/
theorem carbonic_label_ceiling_everywhere {κ ι : Type*} [Fintype ι] {A : Matrix κ ι ℝ}
    {r : (ι → ℝ) → (ι → ℝ) → Prop} (hr : IsAdmissible A r) {c l : κ}
    (hc : ∀ i, 0 ≤ A c i) {a p b : ι → ℝ} (hac : (A *ᵥ a) c = 1)
    (h : ReflTransGen r a b) (ho : Observed p b) (hp : 0 ≤ p)
    (hratio : ∀ i, p i ≠ 0 → A l i ≤ 2 * A c i) : (A *ᵥ p) l ≤ 2 := by
  have := budget_bound_of_ratio hr hc (by norm_num) h ho hp hratio
  rw [hac] at this
  linarith

/-! ## 2. Measured intervals against the carbon balance

Glucose uptake between 0.9 and 1.1, CO₂ release between 6.9 and 7.1 (illustration). Carbon:
`6 * glucose + CO₂ = 0`. The data are refused: more carbon leaves than enters. -/

theorem carbon_refused :
    ¬ ∃ e : Fin 2 → ℝ, (∀ i, ![(-1.1 : ℝ), 6.9] i ≤ e i ∧ e i ≤ ![(-0.9 : ℝ), 7.1] i) ∧
      ∀ r, (0 : Fin 1 → ℝ) r ≤ (!![(6 : ℝ), 1] *ᵥ e) r ∧ (!![(6 : ℝ), 1] *ᵥ e) r ≤ (0 : Fin 1 → ℝ) r := by
  refine not_exists_within_of_certificate (s := ![1]) (t := 0) (a := 0) (b := ![6, 1])
    ?_ (le_refl _) (le_refl _) ?_ ?_ ?_
  · intro i; fin_cases i; simp
  · intro i; fin_cases i <;> simp
  · ext i; fin_cases i <;> simp
  · simp [dotProduct, Fin.sum_univ_two]; norm_num

/-! ## 3. A closed system with a running reaction satisfies the hypotheses

One reaction `A → B` at constant rate 1, a Gibbs energy linear in the amounts with potentials `(1, 0)`.
This shows that the hypotheses of `ClosedSystem` hold together with nonzero rates. The amounts are not
kept non-negative: the instance tests the logic, not a physical vessel. -/

theorem running_isClosedSystem :
    ClosedSystem !![(-1 : ℝ); 1] (fun x => potentialForm ![1, 0] x) (fun _ => ![1, 0])
      (fun t => t • ![(-1 : ℝ), 1]) (fun _ => ![1]) where
  balance t _ := by
    have h : HasDerivAt (fun t : ℝ => t • ![(-1 : ℝ), 1]) ((1 : ℝ) • ![(-1 : ℝ), 1]) t :=
      (hasDerivAt_id t).smul_const _
    have e : !![(-1 : ℝ); 1] *ᵥ ![(1 : ℝ)] = (1 : ℝ) • ![(-1 : ℝ), 1] := by
      ext i; fin_cases i <;> simp [mulVec, dotProduct]
    rw [e]
    exact h.hasDerivWithinAt
  potential t _ := (potentialForm ![1, 0]).hasFDerivAt
  direction t _ := by
    rw [admissible_iff]
    intro j _
    fin_cases j
    simp [mulVec, dotProduct]
  start := by
    apply Continuous.continuousWithinAt
    exact (potentialForm ![1, 0]).continuous.comp (continuous_id.smul continuous_const)

/-- Its Gibbs energy never increases. -/
example : AntitoneOn (fun t : ℝ => potentialForm ![1, 0] (t • ![(-1 : ℝ), 1])) (Set.Ici 0) :=
  running_isClosedSystem.gibbs_antitoneOn

/-! ## 4. A network seen from outside: a ceiling on a coupled yield

Four species `A, B, X, Y` with potentials `10, 0, 0, 4` (illustration, arbitrary units). The driving
conversion `A → B` loses 10; the driven conversion `X → Y` gains 4. -/

/-- The potentials of the illustration. -/
def pot : Fin 4 → ℝ := ![10, 0, 0, 4]

/-- Every network that turns over one `A → B` together with `y` of `X → Y` has `y < 5/2`, whatever its
reactions and intermediates. -/
theorem coupled_yield_lt {n : ℕ} (S : Matrix (Fin 4) (Fin n) ℝ) (v : Fin n → ℝ) (y : ℝ)
    (h : Admissible S pot v) (hv : v ≠ 0)
    (hnet : S *ᵥ v = ![-1, 1, 0, 0] + y • ![0, 0, -1, 1]) : y < 5 / 2 := by
  have hu : (0 : ℝ) < ![0, 0, -1, 1] ⬝ᵥ pot := by
    simp [pot, dotProduct, Fin.sum_univ_four]
  have := yield_lt h hv hnet hu
  simp [pot, dotProduct, Fin.sum_univ_four] at this
  linarith

/-- Two units of `X → Y` per `A → B` can be done by some network. -/
example : ∃ (n : ℕ) (S : Matrix (Fin 4) (Fin n) ℝ) (μ : Fin 4 → ℝ) (v : Fin n → ℝ),
    (0 : Matrix (Fin 0) (Fin 4) ℝ) * S = 0 ∧ (∀ i, pot i ≤ μ i ∧ μ i ≤ pot i) ∧ Admissible S μ v ∧
      S *ᵥ v = ![-1, 1, -2, 2] := by
  refine (exists_network_iff (0 : Matrix (Fin 0) (Fin 4) ℝ) (fun _ => le_refl _) ?_).2 ⟨by simp, ?_⟩
  · intro h
    have := congrFun h 0
    simp at this
  · simp [pot, Fin.sum_univ_four]
    norm_num

/-- False variant refused: three units per `A → B` are done by no network. -/
example : ¬ ∃ (n : ℕ) (S : Matrix (Fin 4) (Fin n) ℝ) (μ : Fin 4 → ℝ) (v : Fin n → ℝ),
    (0 : Matrix (Fin 0) (Fin 4) ℝ) * S = 0 ∧ (∀ i, pot i ≤ μ i ∧ μ i ≤ pot i) ∧ Admissible S μ v ∧
      S *ᵥ v = ![-1, 1, -3, 3] := by
  rw [exists_network_iff (0 : Matrix (Fin 0) (Fin 4) ℝ) (fun _ => le_refl _)]
  · rintro ⟨-, h⟩
    simp [pot, Fin.sum_univ_four] at h
    norm_num at h
  · intro h
    have := congrFun h 0
    simp at this

/-! ## 5. An ideal dilute mixture: one equilibrium per composition class

`A ⇌ B` with equal standard potentials and `RT = 1`. Equal amounts are an equilibrium. -/

/-- Every positive equilibrium in the composition class of `(1, 1)` is `(1, 1)`. -/
theorem isomerisation_equilibrium_unique {y : Fin 2 → ℝ} (hy : ∀ i, 0 < y i)
    (hclass : ∃ w : Fin 1 → ℝ, y - ![1, 1] = !![(-1 : ℝ); 1] *ᵥ w)
    (hey : !![(-1 : ℝ); 1]ᵀ *ᵥ potentialOfActivity 0 1 y = 0) : ![1, 1] = y := by
  refine ideal_equilibrium_unique !![(-1 : ℝ); 1] 0 one_pos ?_ hy hclass ?_ hey
  · intro i; fin_cases i <;> simp
  · ext j
    simp [potentialOfActivity, mulVec, dotProduct]

/-- False variant refused: `(1/2, 3/2)` is in the same class and is not an equilibrium. -/
example : !![(-1 : ℝ); 1]ᵀ *ᵥ potentialOfActivity 0 1 ![1 / 2, 3 / 2] ≠ 0 := by
  intro h
  have := isomerisation_equilibrium_unique (y := ![1 / 2, 3 / 2])
    (by intro i; fin_cases i <;> norm_num) ⟨![1 / 2], by ext i; fin_cases i <;> simp [mulVec, dotProduct] <;> norm_num⟩ h
  have h0 := congrFun this 0
  norm_num at h0

/-- From `(1/2, 3/2)` the reaction leads to an equilibrium, and it is `(1, 1)`. -/
theorem isomerisation_equilibrium_exists :
    ∃ y : Fin 2 → ℝ, (∀ i, 0 < y i) ∧
      (∃ w : Fin 1 → ℝ, y - ![1 / 2, 3 / 2] = !![(-1 : ℝ); 1] *ᵥ w) ∧
      !![(-1 : ℝ); 1]ᵀ *ᵥ potentialOfActivity 0 1 y = 0 ∧ y = ![1, 1] := by
  obtain ⟨y, hy, ⟨w, hw⟩, hey⟩ := ideal_equilibrium_exists !![(-1 : ℝ); 1] 0 one_pos
    (x := ![1 / 2, 3 / 2]) (by intro i; fin_cases i <;> norm_num)
  have h11 : ![1, 1] = y := by
    refine isomerisation_equilibrium_unique hy ⟨w + ![1 / 2], ?_⟩ hey
    ext i
    have h := congrFun hw i
    fin_cases i <;> simp [mulVec, dotProduct] at h ⊢ <;> linarith
  exact ⟨y, hy, ⟨w, hw⟩, hey, h11.symm⟩

/-- `(1, 1)` is the only positive equilibrium that the reaction reaches from `(1/2, 3/2)`. -/
theorem isomerisation_equilibrium_existsUnique (y : Fin 2 → ℝ) :
    ((∀ i, 0 < y i) ∧ (∃ w : Fin 1 → ℝ, y - ![1 / 2, 3 / 2] = !![(-1 : ℝ); 1] *ᵥ w) ∧
      !![(-1 : ℝ); 1]ᵀ *ᵥ potentialOfActivity 0 1 y = 0) ↔ y = ![1, 1] := by
  obtain ⟨z, hz, hw, hez, rfl⟩ := isomerisation_equilibrium_exists
  have h := ideal_equilibrium_existsUnique !![(-1 : ℝ); 1] 0 one_pos
    (x := ![1 / 2, 3 / 2]) (by intro i; fin_cases i <;> norm_num)
  exact ⟨fun hy => h.unique hy ⟨hz, hw, hez⟩, fun hy => hy ▸ ⟨hz, hw, hez⟩⟩

/-- False variant refused: without the composition class there is more than one equilibrium. Both
`(1, 1)` and `(2, 2)` are at equilibrium. -/
example : ¬ ∃! y : Fin 2 → ℝ, (∀ i, 0 < y i) ∧
    !![(-1 : ℝ); 1]ᵀ *ᵥ potentialOfActivity 0 1 y = 0 := by
  intro h
  have h12 : (![1, 1] : Fin 2 → ℝ) = ![2, 2] := by
    refine h.unique ⟨?_, ?_⟩ ⟨?_, ?_⟩
    · intro i; fin_cases i <;> simp
    · ext j; simp [potentialOfActivity, mulVec, dotProduct]
    · intro i; fin_cases i <;> simp
    · ext j; simp [potentialOfActivity, mulVec, dotProduct]
  have h0 := congrFun h12 0
  norm_num at h0

/-- No conserved weights are needed. `∅ → A` conserves no positive weights, and it has an equilibrium. -/
example : (¬ ∃ w : Fin 1 → ℝ, (∀ i, 0 < w i) ∧ w ᵥ* !![(1 : ℝ)] = 0) ∧
    ∃ y : Fin 1 → ℝ, (∀ i, 0 < y i) ∧ !![(1 : ℝ)]ᵀ *ᵥ potentialOfActivity 0 1 y = 0 := by
  constructor
  · rintro ⟨w, hw, h⟩
    have h0 := congrFun h 0
    simp [vecMul, dotProduct] at h0
    linarith [hw 0]
  · obtain ⟨y, hy, -, hey⟩ := ideal_equilibrium_exists !![(1 : ℝ)] 0 one_pos (x := 1) (by simp)
    exact ⟨y, hy, hey⟩

/-- False variant refused: without a positive start there may be no positive composition in the class.
Nothing comes from an empty vessel. -/
example : ¬ ∃ y : Fin 2 → ℝ, (∀ i, 0 < y i) ∧ ∃ w : Fin 1 → ℝ, y - 0 = !![(-1 : ℝ); 1] *ᵥ w := by
  rintro ⟨y, hy, w, hw⟩
  have h0 := congrFun hw 0
  have h1 := congrFun hw 1
  simp [mulVec, dotProduct] at h0 h1
  linarith [hy 0, hy 1]

end BioCoreTest.Combined
