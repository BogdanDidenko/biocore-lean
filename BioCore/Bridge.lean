module

public import BioCore.Data.Core
public import BioCore.Theory.Balance
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Basic.Real.Basic
public import BioCore.Theory.Budget
public import BioCore.Data.Mass
public import BioCore.Theory.ExactMass
/-!

# Bridge: from kernel-checked integer data to statements over the real numbers

## i. Overview

The data layer writes a reaction as a formal sum `FSum`, a list of (coefficient, species) with integer
coefficients and integer compositions, and decides `FSum.IsBalanced`, inequalities of totals and mass
misses by kernel computation. The theory layer states its theorems for matrices and vectors over rings and
the real numbers. This file connects the two with one theorem per notion; nothing is recomputed per
reaction.

- Balance. A formal sum is read as a composition matrix (one column per term, one row per quantity) and a
  coefficient vector. The two notions of balance agree, so every reaction that the kernel checked is
  balanced over `ℚ` and `ℝ`.
- States. For a declared list of species, `speciesMatrix` is its composition matrix and `ofAmounts` writes an
  integer amount vector as a formal sum. One integer inequality checked by the kernel gives an
  impossibility over the real numbers: no chain of chemical steps, with real extents and any reactions,
  joins the two states.
- Masses. The data layer holds the mass table in whole nano-u and decides `Nano.Misses w E f I`: the printed
  interval `I` misses the table mass of `f` by more than the allowance (`E q` in half nano-u per atom). That
  integer fact becomes: for every real mass table within half of `E q` nano-u of the library table, the mass
  lies outside the interval. Masses here are in nano-u.

## ii. Key results

- `compositionMatrix`, `coeff`, `isBalanced_iff`, `isBalanced_real` : the list form and the matrix form of
  balance agree; a reaction checked balanced by the kernel is balanced over `ℝ`.
- `speciesMatrix`, `ofAmounts`, `mulVec_speciesMatrix` : states over a declared species list.
- `not_reflTransGen_of_net_ne` : a kernel-checked difference of one total excludes every chain over `ℝ`.
- `not_observed_of_net_lt` : a kernel-checked budget excess excludes the observation over `ℝ`, in every
  admissible world and whatever the unobserved remainder is.
- `exactMass_notMem_Icc_of_misses`, `pair_impossible_of_misses` : a kernel-checked miss is a refusal over
  `ℝ`; a kernel-checked miss of a difference refutes the pair, for every shared composition.
- `Refuted`, `PairRefuted`, `refuted_of_misses`, `pairRefuted_of_misses` : the same as predicates on the
  integer data, for statements generated from tables.

-/

@[expose] public section

/-! ## Balance: the list form and the matrix form -/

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

/-! ## States over a declared species list -/

namespace BioCore.Bridge

open Matrix Relation BioCore BioCore.Chemistry.Stoichiometry

/-- Composition matrix of a declared species list: one column per species, one row per quantity. -/
def speciesMatrix (sp : List Species) : Matrix Qty (Fin sp.length) ℤ :=
  fun q i => amount (sp.get i).formula q

/-- The formal sum with amount `v i` of the `i`-th species of the list. -/
def ofAmounts (sp : List Species) (v : Fin sp.length → ℤ) : FSum :=
  List.ofFn fun i => (v i, sp.get i)

theorem mulVec_speciesMatrix (sp : List Species) (v : Fin sp.length → ℤ) (q : Qty) :
    (speciesMatrix sp *ᵥ v) q = net (ofAmounts sp v) q := by
  induction sp with
  | nil => simp [mulVec, dotProduct, ofAmounts, net]
  | cons s t ih =>
    have e := ih (fun i => v i.succ)
    simp only [mulVec, dotProduct] at e ⊢
    show ∑ x : Fin (t.length + 1), speciesMatrix (s :: t) q x * v x = _
    rw [Fin.sum_univ_succ]
    have h2 : ofAmounts (s :: t) v = (v 0, s) :: ofAmounts t (fun i => v i.succ) := by
      simp [ofAmounts, List.ofFn_succ]
    rw [h2, net, ← e]
    simp only [speciesMatrix, List.get_cons_zero]
    congr 1
    exact mul_comm _ _

/-- The real composition matrix of a declared species list. -/
noncomputable def speciesMatrixReal (sp : List Species) : Matrix Qty (Fin sp.length) ℝ :=
  (speciesMatrix sp).map (Int.cast : ℤ → ℝ)

theorem mulVec_speciesMatrixReal (sp : List Species) (v : Fin sp.length → ℤ) (q : Qty) :
    (speciesMatrixReal sp *ᵥ fun i => (v i : ℝ)) q = (net (ofAmounts sp v) q : ℝ) := by
  rw [← mulVec_speciesMatrix]
  simp [speciesMatrixReal, mulVec, dotProduct]

/-- **A kernel-checked difference of one total excludes every chain over the real numbers.** -/
theorem not_reflTransGen_of_net_ne {sp : List Species} {a b : Fin sp.length → ℤ} {q : Qty}
    (h : net (ofAmounts sp a) q ≠ net (ofAmounts sp b) q) :
    ¬ ReflTransGen (ChemStep (speciesMatrixReal sp)) (fun i => (a i : ℝ)) (fun i => (b i : ℝ)) := by
  refine not_reflTransGen_of_coordinate_ne q ?_
  rw [mulVec_speciesMatrixReal, mulVec_speciesMatrixReal]
  exact_mod_cast h

/-- **A kernel-checked budget excess excludes the observation over the real numbers**, in every admissible
world and whatever the unobserved remainder is. The coordinate `q` must have non-negative entries (an
element or an isotope, not the charge). -/
theorem not_observed_of_net_lt {sp : List Species} {r : (Fin sp.length → ℝ) → (Fin sp.length → ℝ) → Prop}
    (hr : IsAdmissible (speciesMatrixReal sp) r) {a p : Fin sp.length → ℤ} {q : Qty}
    (hq : ∀ s ∈ sp, 0 ≤ amount s.formula q)
    (h : net (ofAmounts sp a) q < net (ofAmounts sp p) q) :
    ¬ ∃ b, ReflTransGen r (fun i => (a i : ℝ)) b ∧ Observed (fun i => (p i : ℝ)) b := by
  refine not_observed_of_budget_lt hr (k := q) ?_ ?_
  · intro i
    have := hq (sp.get i) (List.get_mem sp i)
    simp only [speciesMatrixReal, speciesMatrix, Matrix.map_apply]
    exact_mod_cast this
  · rw [mulVec_speciesMatrixReal, mulVec_speciesMatrixReal]
    exact_mod_cast h

end BioCore.Bridge

/-! ## Masses: from whole nano-u to the real numbers -/

namespace BioCore.Bridge

open BioCore BioCore.Chemistry.Mass

theorem exactMass_intCast (w : Qty → ℤ) (f : Formula) :
    exactMass (fun q => (w q : ℝ)) f = (weightedSum w f : ℝ) := by
  induction f with
  | nil => simp [weightedSum]
  | cons h t ih =>
    obtain ⟨k, n⟩ := h
    simp only [exactMass_cons, weightedSum]
    rw [ih]; push_cast; ring

theorem allowance_intCast (E : Qty → ℤ) (f : Formula) :
    (Nano.allowance E f : ℝ) = 2 * allowance (fun q => (E q : ℝ) / 2) f := by
  induction f with
  | nil => simp [Nano.allowance, allowance]
  | cons hd tl ih =>
    obtain ⟨k, n⟩ := hd
    simp only [Nano.allowance, allowance, List.map_cons, List.sum_cons] at ih ⊢
    rw [Int.natCast_natAbs]
    push_cast
    rw [ih]; ring

/-- The integer miss, restated over the real numbers. -/
lemma misses_real {w E : Qty → ℤ} {f : Formula} {lo hi : ℤ} (hm : Nano.Misses w E f ⟨lo, hi⟩) :
    (hi : ℝ) + allowance (fun q => (E q : ℝ) / 2) f < exactMass (fun q => (w q : ℝ)) f ∨
      exactMass (fun q => (w q : ℝ)) f + allowance (fun q => (E q : ℝ) / 2) f < (lo : ℝ) := by
  have hc := allowance_intCast E f
  rw [exactMass_intCast]
  rcases hm with h | h
  · left
    have h' : ((2 * hi + Nano.allowance E f : ℤ) : ℝ) < ((2 * weightedSum w f : ℤ) : ℝ) := by
      exact_mod_cast h
    push_cast at h'; linarith
  · right
    have h' : ((2 * weightedSum w f + Nano.allowance E f : ℤ) : ℝ) < ((2 * lo : ℤ) : ℝ) := by
      exact_mod_cast h
    push_cast at h'; linarith

/-- **A kernel-checked miss is a refusal over the real numbers.** For every real mass table within half
the allowance of the library table, the mass is outside the printed interval. -/
theorem exactMass_notMem_Icc_of_misses {w E : Qty → ℤ} {f : Formula} {I : Nano.Interval}
    (hm : Nano.Misses w E f I) (t : Qty → ℝ) (ht : ∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) :
    exactMass t f ∉ Set.Icc (I.lo : ℝ) (I.hi : ℝ) :=
  exactMass_notMem_Icc ht (misses_real hm)

/-- **A kernel-checked miss of a difference refutes the pair over the real numbers.** -/
theorem pair_impossible_of_misses {w E : Qty → ℤ} {δ : Formula} {I₁ I₂ : Nano.Interval}
    (hm : Nano.Misses w E δ ⟨I₂.lo - I₁.hi, I₂.hi - I₁.lo⟩) (t : Qty → ℝ)
    (ht : ∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) :
    ∀ base : Formula, ¬ (exactMass t base ∈ Set.Icc (I₁.lo : ℝ) (I₁.hi : ℝ) ∧
      exactMass t (base ++ δ) ∈ Set.Icc (I₂.lo : ℝ) (I₂.hi : ℝ)) := by
  have h := misses_real hm
  push_cast at h
  exact pair_impossible ht h

/-- **Refuted**: for every real mass table within half of `E q` nano-u of the table `w`, the mass of `f` is
outside the printed interval. -/
def Refuted (w E : Qty → ℤ) (f : Formula) (I : Nano.Interval) : Prop :=
  ∀ t : Qty → ℝ, (∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) →
    exactMass t f ∉ Set.Icc (I.lo : ℝ) (I.hi : ℝ)

theorem refuted_of_misses {w E : Qty → ℤ} {f : Formula} {I : Nano.Interval}
    (hm : Nano.Misses w E f I) : Refuted w E f I :=
  fun t ht => exactMass_notMem_Icc_of_misses hm t ht

/-- **Refuted as a pair**: for every real mass table within the allowance and every shared composition
`base`, the two printed intervals cannot both hold for `base` and `base ++ δ`. -/
def PairRefuted (w E : Qty → ℤ) (δ : Formula) (I₁ I₂ : Nano.Interval) : Prop :=
  ∀ t : Qty → ℝ, (∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) → ∀ base : Formula,
    ¬ (exactMass t base ∈ Set.Icc (I₁.lo : ℝ) (I₁.hi : ℝ) ∧
      exactMass t (base ++ δ) ∈ Set.Icc (I₂.lo : ℝ) (I₂.hi : ℝ))

theorem pairRefuted_of_misses {w E : Qty → ℤ} {δ : Formula} {I₁ I₂ : Nano.Interval}
    (hm : Nano.Misses w E δ ⟨I₂.lo - I₁.hi, I₂.hi - I₁.lo⟩) : PairRefuted w E δ I₁ I₂ :=
  fun t ht => pair_impossible_of_misses hm t ht

end BioCore.Bridge
