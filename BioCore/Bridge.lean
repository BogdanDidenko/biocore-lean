module

public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
public import Mathlib.LinearAlgebra.Dimension.Constructions
public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
public import Mathlib.LinearAlgebra.Matrix.ToLin
public import Mathlib.LinearAlgebra.Matrix.Nondegenerate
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
  integer fact becomes: for every real mass table within half of `E q` nano-u of the reference table, the mass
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
  ((isBalanced_iff r).1 h).intCastRing ℝ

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

/-- The matrix product with a real amount vector, written out. -/
theorem mulVec_speciesMatrixReal_apply (sp : List Species) (v : Fin sp.length → ℝ) (q : Qty) :
    (speciesMatrixReal sp *ᵥ v) q = ∑ i, (amount (sp.get i).formula q : ℝ) * v i := by
  simp [speciesMatrixReal, speciesMatrix, mulVec, dotProduct]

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
the allowance of the reference table, the mass is outside the printed interval. -/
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

/-! ## Mass along a chain, for every real mass table -/

namespace BioCore.Bridge

open Matrix Relation BioCore BioCore.Chemistry.Stoichiometry BioCore.Chemistry.Mass

/-- Total mass of a state over a declared species list, under the mass table `m`. Amounts are real. -/
noncomputable def stateMass (m : Qty → ℝ) (sp : List Species) (a : Fin sp.length → ℝ) : ℝ :=
  ∑ i, a i * exactMass m (sp.get i).formula

/-- The quantities named in the formulas of a species list. -/
def keySet (sp : List Species) : Finset Qty := (sp.flatMap fun x => fkeys x.formula).toFinset

lemma mem_keySet {sp : List Species} (i : Fin sp.length) {p : Qty × ℤ}
    (hp : p ∈ (sp.get i).formula) : p.1 ∈ keySet sp := by
  simp only [keySet, List.mem_toFinset, List.mem_flatMap]
  exact ⟨sp.get i, List.get_mem sp i, by simp only [fkeys, List.mem_map]; exact ⟨p, hp, rfl⟩⟩

/-- A quantity that no formula of the list names has a zero row in the composition matrix. -/
lemma speciesMatrixReal_eq_zero_of_notMem_keySet {sp : List Species} {q : Qty} (hq : q ∉ keySet sp)
    (i : Fin sp.length) : speciesMatrixReal sp q i = 0 := by
  have h : q ∉ fkeys (sp.get i).formula := fun h => hq (by
    simp only [keySet, List.mem_toFinset, List.mem_flatMap]
    exact ⟨sp.get i, List.get_mem sp i, h⟩)
  have e : amount (sp.get i).formula q = 0 := amount_eq_zero_of_not_mem h
  simp only [speciesMatrixReal, speciesMatrix, Matrix.map_apply, e, Int.cast_zero]

/-- **Finitely many rows.** A real vector over a species list is balanced exactly when it is balanced in the
quantities named in the formulas. The rows of `speciesMatrixReal` are indexed by `Qty`, an infinite type;
with this, theorems that need finitely many rows apply to it. -/
theorem isBalanced_iff_on_keySet (sp : List Species) (ν : Fin sp.length → ℝ) :
    IsBalanced (speciesMatrixReal sp) ν ↔
      IsBalanced (Matrix.of fun (q : keySet sp) (i : Fin sp.length) => speciesMatrixReal sp q i) ν := by
  unfold IsBalanced
  constructor
  · intro h
    funext q
    exact congrFun h q.1
  · intro h
    funext q
    by_cases hq : q ∈ keySet sp
    · exact congrFun h ⟨q, hq⟩
    · simp [mulVec, dotProduct, speciesMatrixReal_eq_zero_of_notMem_keySet hq]
/-- **Forced stoichiometry from a certificate.** For a list of `k + d` species: `k` balanced whole-number
vectors `r j` with a non-zero `k × k` minor, and a non-zero `d × d` minor of the composition matrix,
together show that the balanced real vectors over these species are exactly the real combinations of the
`r j`. Every premise is decided by kernel computation on integers. Speaks about every balanced vector over
the declared species; no list of reactions is assumed.

Known result (rank and nullity). The second minor makes the restriction of the composition matrix to `d`
rows surjective, so the balanced vectors have dimension at most `k`; the first minor makes the `r j`
linearly independent. -/
theorem isBalanced_iff_exists_combination (sp : List Species) (k d : ℕ) (r : Fin k → Fin sp.length → ℤ)
    (s' : Fin k → Fin sp.length) (q : Fin d → Qty) (s : Fin d → Fin sp.length)
    (hlen : sp.length = k + d) (hr : ∀ j, IsBalanced (speciesMatrix sp) (r j))
    (hdr : (Matrix.of fun j a => r j (s' a)).det ≠ 0)
    (hdq : (Matrix.of fun a b => speciesMatrix sp (q a) (s b)).det ≠ 0) (ν : Fin sp.length → ℝ) :
    IsBalanced (speciesMatrixReal sp) ν ↔ ∃ c : Fin k → ℝ, ν = fun i => ∑ j, c j * (r j i : ℝ) := by
  classical
  let A : Matrix Qty (Fin sp.length) ℝ := speciesMatrixReal sp
  let rR : Fin k → Fin sp.length → ℝ := fun j i => (r j i : ℝ)
  let V : Submodule ℝ (Fin sp.length → ℝ) := LinearMap.ker A.mulVecLin
  let W : Submodule ℝ (Fin sp.length → ℝ) := Submodule.span ℝ (Set.range rR)
  have hrR : ∀ j, A *ᵥ rR j = 0 := fun j => by
    have h := hr j
    unfold IsBalanced at h
    funext x
    have hx := congrFun h x
    have e : (A *ᵥ rR j) x = (((speciesMatrix sp *ᵥ r j) x : ℤ) : ℝ) := by
      simp [A, rR, speciesMatrixReal, mulVec, dotProduct]
    rw [e, hx]
    simp
  have hWV : W ≤ V := Submodule.span_le.2 (by
    rintro _ ⟨j, rfl⟩
    exact LinearMap.mem_ker.2 (hrR j))
  have hli : LinearIndependent ℝ rR := by
    rw [Fintype.linearIndependent_iff]
    intro g hg
    let MR : Matrix (Fin k) (Fin k) ℝ := (Int.castRingHom ℝ).mapMatrix (Matrix.of fun j a => r j (s' a))
    have hM : MR.det ≠ 0 := by
      rw [← RingHom.map_det]
      simpa using hdr
    have hv : g ᵥ* MR = 0 := by
      funext a
      have := congrFun hg (s' a)
      simpa [vecMul, dotProduct, MR, rR, Finset.sum_apply] using this
    exact fun j => congrFun (Matrix.eq_zero_of_vecMul_eq_zero hM hv) j
  have hfW : Module.finrank ℝ W = k := by
    rw [finrank_span_eq_card hli, Fintype.card_fin]
  let B : Matrix (Fin d) (Fin sp.length) ℝ := Matrix.of fun a i => A (q a) i
  have hVB : V ≤ LinearMap.ker B.mulVecLin := fun x hx => by
    rw [LinearMap.mem_ker, Matrix.mulVecLin_apply] at hx ⊢
    funext a
    exact congrFun hx (q a)
  have hsurj : LinearMap.range B.mulVecLin = ⊤ := by
    rw [LinearMap.range_eq_top]
    intro u
    let QR : Matrix (Fin d) (Fin d) ℝ :=
      (Int.castRingHom ℝ).mapMatrix (Matrix.of fun a b => speciesMatrix sp (q a) (s b))
    have hQ : QR.det ≠ 0 := by
      rw [← RingHom.map_det]
      simpa using hdq
    let z : Fin d → ℝ := QR⁻¹ *ᵥ u
    have hz : QR *ᵥ z = u := by
      simp [z, Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.2 hQ)]
    refine ⟨fun i => ∑ b, if s b = i then z b else 0, ?_⟩
    funext a
    have h1 : (B *ᵥ fun i => ∑ b, if s b = i then z b else 0) a = ∑ b, B a (s b) * z b := by
      simp only [mulVec, dotProduct, Finset.mul_sum, mul_ite, mul_zero]
      rw [Finset.sum_comm]
      simp only [Finset.sum_ite_eq, Finset.mem_univ, ite_true]
    rw [Matrix.mulVecLin_apply, h1, ← hz]
    simp [mulVec, dotProduct, QR, B, A, speciesMatrixReal]
  have hfker : Module.finrank ℝ (LinearMap.ker B.mulVecLin) = k := by
    have h := LinearMap.finrank_range_add_finrank_ker B.mulVecLin
    rw [hsurj, finrank_top, Module.finrank_fin_fun, Module.finrank_fin_fun] at h
    omega
  have hVW : W = V := Submodule.eq_of_le_of_finrank_le hWV (by
    rw [hfW, ← hfker]
    exact Submodule.finrank_mono hVB)
  have hmem : IsBalanced (speciesMatrixReal sp) ν ↔ ν ∈ V := by
    show A *ᵥ ν = 0 ↔ ν ∈ V
    rw [LinearMap.mem_ker, Matrix.mulVecLin_apply]
  rw [hmem, ← hVW, Submodule.mem_span_range_iff_exists_fun]
  constructor
  · rintro ⟨c, rfl⟩
    exact ⟨c, by funext i; simp [rR, Finset.sum_apply]⟩
  · rintro ⟨c, rfl⟩
    exact ⟨c, by funext i; simp [rR, Finset.sum_apply]⟩
/-- The mass of a state is a weighted sum of finitely many balance coordinates. The coordinates are indexed
by `Qty`, an infinite type; only those named in the species list contribute. -/
lemma stateMass_eq_sum (m : Qty → ℝ) (sp : List Species) (a : Fin sp.length → ℝ) :
    stateMass m sp a = ∑ q ∈ keySet sp, m q * (speciesMatrixReal sp *ᵥ a) q := by
  unfold stateMass
  have h1 : ∀ i : Fin sp.length, a i * exactMass m (sp.get i).formula
      = ∑ q ∈ keySet sp, m q * ((amount (sp.get i).formula q : ℝ) * a i) := by
    intro i
    rw [exactMass_eq_sum m _ (keySet sp) (fun p hp => mem_keySet i hp), Finset.mul_sum]
    exact Finset.sum_congr rfl fun q _ => by ring
  rw [Finset.sum_congr rfl fun i _ => h1 i, Finset.sum_comm]
  refine Finset.sum_congr rfl fun q _ => ?_
  rw [← Finset.mul_sum]
  simp [speciesMatrixReal, speciesMatrix, mulVec, dotProduct]

/-- **Mass is conserved along every chain of chemical steps, for every real mass table.** Amounts and
extents are real; no list of reactions is involved. With mass numbers as the table this is the
conservation of the nucleon number. -/
theorem stateMass_eq_of_reflTransGen (m : Qty → ℝ) {sp : List Species} {a b : Fin sp.length → ℝ}
    (h : ReflTransGen (ChemStep (speciesMatrixReal sp)) a b) : stateMass m sp a = stateMass m sp b := by
  rw [stateMass_eq_sum, stateMass_eq_sum, mulVec_eq_of_reflTransGen h]

/-- The same in every admissible world. -/
theorem stateMass_eq_of_isAdmissible (m : Qty → ℝ) {sp : List Species}
    {r : (Fin sp.length → ℝ) → (Fin sp.length → ℝ) → Prop} (hr : IsAdmissible (speciesMatrixReal sp) r)
    {a b : Fin sp.length → ℝ} (h : ReflTransGen r a b) : stateMass m sp a = stateMass m sp b :=
  stateMass_eq_of_reflTransGen m (hr.reflTransGen h)

/-- **Impossible: a state with another total mass**, under any one mass table. -/
theorem not_reflTransGen_of_stateMass_ne (m : Qty → ℝ) {sp : List Species} {a b : Fin sp.length → ℝ}
    (hne : stateMass m sp a ≠ stateMass m sp b) :
    ¬ ReflTransGen (ChemStep (speciesMatrixReal sp)) a b :=
  fun h => hne (stateMass_eq_of_reflTransGen m h)

end BioCore.Bridge

/-! ## The integer reachability relation embeds in the real theory -/

namespace BioCore.Bridge

open Matrix Relation BioCore BioCore.Chemistry.Stoichiometry

/-- Total coefficient of each listed species in a formal sum. -/
def amounts (sp : List Species) (s : FSum) : Fin sp.length → ℤ :=
  fun i => ((s.filter fun x => x.2 = sp.get i).map (·.1)).sum

lemma amounts_nil (sp : List Species) : amounts sp [] = 0 := by
  funext i; simp [amounts]

lemma amounts_cons (sp : List Species) (c : ℤ) (x : Species) (t : FSum) (i : Fin sp.length) :
    amounts sp ((c, x) :: t) i = (if x = sp.get i then c else 0) + amounts sp t i := by
  unfold amounts
  rw [List.filter_cons]
  by_cases h : x = sp.get i
  · have hd : decide ((c, x).2 = sp.get i) = true := by simpa using h
    rw [ite_eq_left hd, ite_eq_left h]; simp
  · have hd : ¬ decide ((c, x).2 = sp.get i) = true := by simpa using h
    rw [ite_eq_right hd, ite_eq_right h]; simp

lemma amounts_append (sp : List Species) (a r : FSum) :
    amounts sp (a ++ r) = amounts sp a + amounts sp r := by
  funext i; simp [amounts, List.filter_append, List.map_append, List.sum_append]

/-- The net amount of a formal sum, from its amount vector over a species list that holds all its species. -/
lemma net_eq_sum_amounts {sp : List Species} (hsp : sp.Nodup) (q : Qty) :
    ∀ (s : FSum), (∀ x ∈ s, x.2 ∈ sp) →
      net s q = ∑ i, amount (sp.get i).formula q * amounts sp s i
  | [], _ => by simp [net, amounts_nil]
  | (c, x) :: t, hs => by
    have ht : ∀ y ∈ t, y.2 ∈ sp := fun y hy => hs y (List.mem_cons_of_mem _ hy)
    have hx : x ∈ sp := hs (c, x) (List.mem_cons_self ..)
    obtain ⟨j, hj⟩ := List.get_of_mem hx
    have hsingle : ∑ i, amount (sp.get i).formula q * (if x = sp.get i then c else 0)
        = c * amount x.formula q := by
      rw [Finset.sum_eq_single j]
      · rw [hj, ite_eq_left rfl, mul_comm]
      · intro i _ hij
        have hne : x ≠ sp.get i := by
          rw [← hj]; intro e
          exact hij ((List.Nodup.get_inj_iff hsp).1 e).symm
        rw [ite_eq_right hne, mul_zero]
      · intro h; exact absurd (Finset.mem_univ j) h
    rw [net, net_eq_sum_amounts hsp q t ht, ← hsingle, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [amounts_cons, mul_add]

theorem mulVec_speciesMatrixReal_amounts {sp : List Species} (hsp : sp.Nodup) {s : FSum}
    (hs : ∀ x ∈ s, x.2 ∈ sp) (q : Qty) :
    (speciesMatrixReal sp *ᵥ fun i => (amounts sp s i : ℝ)) q = (net s q : ℝ) := by
  rw [net_eq_sum_amounts hsp q s hs]
  simp [speciesMatrixReal, speciesMatrix, mulVec, dotProduct]

/-- Reachability keeps every species inside a list that holds the start and the reactions. -/
lemma mem_of_reach {L : List FSum} {sp : List Species} (hLsp : ∀ r ∈ L, ∀ x ∈ r, x.2 ∈ sp)
    {a b : FSum} (h : Reach L a b) (ha : ∀ x ∈ a, x.2 ∈ sp) : ∀ x ∈ b, x.2 ∈ sp := by
  induction h with
  | refl a => exact ha
  | step r hr _ _ ih =>
    refine ih fun x hx => ?_
    rcases List.mem_append.1 hx with h1 | h2
    · exact ha x h1
    · exact hLsp r hr x h2

/-- **The integer reachability relation of the data layer embeds in the real theory.** If a state is
reached from another by firing balanced reactions of a list, one at a time and with whole molecules, then
the amount vectors of the two states are joined by a chain of chemical steps over the real numbers. Every
impossibility theorem of the theory therefore applies to `Reach`. -/
theorem reflTransGen_of_reach {L : List FSum} (hL : ∀ r ∈ L, FSum.IsBalanced r) {a b : FSum}
    (h : Reach L a b) {sp : List Species} (hsp : sp.Nodup) (ha : ∀ x ∈ a, x.2 ∈ sp)
    (hLsp : ∀ r ∈ L, ∀ x ∈ r, x.2 ∈ sp) :
    ReflTransGen (ChemStep (speciesMatrixReal sp))
      (fun i => (amounts sp a i : ℝ)) (fun i => (amounts sp b i : ℝ)) := by
  rw [reflTransGen_chemStep_iff]
  funext q
  rw [mulVec_speciesMatrixReal_amounts hsp ha, mulVec_speciesMatrixReal_amounts hsp (mem_of_reach hLsp h ha),
    net_eq_of_reach hL h q]

end BioCore.Bridge
