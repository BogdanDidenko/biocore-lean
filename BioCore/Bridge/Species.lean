module

public import BioCore.Core
public import BioCore.Chemistry.Stoichiometry.Budget
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Basic.Real.Basic
/-!

# Bridge: states over a declared species list

## i. Overview

A state of the theory layer is a vector of amounts, one per species. For a declared list of species of the
data layer, `speciesMatrix` is its composition matrix (one column per species, one row per quantity) and
`ofAmounts` writes an integer amount vector as a formal sum. The matrix product is the net amount that the
kernel computes, so one integer inequality checked by the kernel gives an impossibility over the real
numbers: no chain of chemical steps, with real extents and any reactions, joins the two states.

## ii. Key results

- `speciesMatrix`, `ofAmounts`, `mulVec_speciesMatrix`.
- `not_reflTransGen_of_net_ne` : a kernel-checked difference of one total excludes every chain over `ℝ`.
- `not_observed_of_net_lt` : a kernel-checked budget excess excludes the observation over `ℝ`, in every
  admissible world and whatever the unobserved remainder is.

-/

@[expose] public section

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
