module

public import BioCore.Laws.ClosedSystem
public import BioCore.Laws.IdealEquilibrium
public import BioCore.Theory.Oxidation
public import BioCore.Theory.Reconciliation
public import Mathlib.Analysis.Calculus.Deriv.Mul
/-!
# Tests: oxidation stoichiometry, interval reconciliation, a closed system, a network seen from outside

Formulas written here: glucose C₆H₁₂O₆ (CHEBI:17925) and a triglyceride C₅₅H₁₀₄O₆ (the average human fat
of Meerman and Brown, BMJ 2014). The numbers of the reconciliation and the closed system are
illustrations, not measurements.
-/

@[expose] public section

namespace BioCoreTest.Combined

open Matrix BioCore.Chemistry.Stoichiometry BioCore.Laws.Direction

/-! ## 1. Complete oxidation -/

/-- Glucose: every balanced change is a multiple of `glucose + 6 O₂ → 6 CO₂ + 6 H₂O`. -/
example (e : Fin 4 → ℝ) :
    !![(6 : ℝ), 0, 1, 0; 12, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0 ↔ ∃ a : ℝ, e = a • ![-1, -6, 6, 6] := by
  rw [oxidation_balanced_iff]
  norm_num

/-- The triglyceride: `fat + 78 O₂ → 55 CO₂ + 52 H₂O`, for every pathway. All 55 carbon atoms leave as
CO₂. -/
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

/-- No mass is lost: with masses 12, 1 and 16 for C, H and O, every complete oxidation of the fat keeps
the total mass of fat (860), O₂ (32), CO₂ (44) and H₂O (18). Nothing is left over to become energy. -/
example (e : Fin 4 → ℝ) (h : !![(55 : ℝ), 0, 1, 0; 104, 0, 0, 2; 6, 2, 2, 1] *ᵥ e = 0) :
    860 * e 0 + 32 * e 1 + 44 * e 2 + 18 * e 3 = 0 := by
  obtain ⟨a, rfl⟩ := (fat_oxidation e).1 h
  simp
  ring

/-- Where the fat's own six oxygen atoms go is not fixed by conservation: any number of them from 0 to 6
can leave in CO₂, and no other number. Columns: fat, O₂, CO₂ with no, one and two of the fat's oxygens,
H₂O, H₂O with the fat's oxygen. -/
theorem fat_labelled_oxygen (L : ℝ) :
    (∃ e : Fin 7 → ℝ,
        !![(55 : ℝ), 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 2, 2; 0, 2, 2, 1, 0, 1, 0; 6, 0, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
          e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 3 + 2 * e 4 = L) ↔ 0 ≤ L ∧ L ≤ 6 := by
  rw [oxidation_labelled_oxygen_iff]
  norm_num

/-- So of the 860 mass units of the fat (masses 12, 1 and 16), between 660 and 756 leave in CO₂, for
every pathway: 76.7 % to 87.9 %. The 84 % of Meerman and Brown (722 of 860) lies inside and is not a
consequence of the balance. -/
theorem fat_mass_in_carbonDioxide (e : Fin 7 → ℝ)
    (h : !![(55 : ℝ), 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 2, 2; 0, 2, 2, 1, 0, 1, 0; 6, 0, 0, 1, 2, 0, 1] *ᵥ e = 0)
    (h0 : e 0 = -1) (hpos : ∀ i, 2 ≤ i → 0 ≤ e i) :
    12 * (e 2 + e 3 + e 4) + 16 * (e 3 + 2 * e 4) ∈ Set.Icc (660 : ℝ) 756 := by
  have := oxidation_labelled_mass_mem_Icc 55 104 6 12 16 (by norm_num) e h h0 hpos
  norm_num at this ⊢
  exact this

/-- False variant refused: seven of the fat's oxygen atoms cannot leave in CO₂; it has six. -/
example : ¬ ∃ e : Fin 7 → ℝ,
    !![(55 : ℝ), 0, 1, 1, 1, 0, 0; 104, 0, 0, 0, 0, 2, 2; 0, 2, 2, 1, 0, 1, 0; 6, 0, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
      e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 3 + 2 * e 4 = 7 := by
  rw [fat_labelled_oxygen]
  norm_num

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
