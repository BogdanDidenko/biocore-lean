/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Theory.SharedUnknown
public import BioCore.Theory.Farkas

/-!
# Observations that share an unknown mass, under a mass table known within an allowance

## i. Overview

`not_forall_mem_Icc_of_combination` (`SharedUnknown.lean`) refuses a set of observations by an integer
combination with zero sum, and bounds the effect of the allowance term by term; it is sound and not
complete. Here the allowance enters through the combined composition, and real weights are allowed. With
that, the certificates are complete for the relaxed problem (a real shared mass).

## ii. Key results

- `not_exists_of_combination_allowance` : soundness.
- `not_exists_iff_exists_combination_allowance` : the exact characterisation.

-/

@[expose] public section

namespace BioCore.Chemistry.Mass

open Matrix BioCore BioCore.Chemistry.Stoichiometry

variable {n : ℕ}

private lemma sum_mul_exactMass_eq (m : Qty → ℝ) (K : Finset Qty) (δ : Fin n → Formula)
    (hK : ∀ i, ∀ p ∈ δ i, p.1 ∈ K) (c : Fin n → ℝ) :
    ∑ i, c i * exactMass m (δ i) = ∑ q ∈ K, m q * ∑ i, c i * (amount (δ i) q : ℝ) := by
  simp only [fun i => exactMass_eq_sum m (δ i) K (hK i), Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun i _ => by ring

/-- **Sound.** Real weights `c` with zero sum refuse the observations `x + exactMass t (δ i) ∈ [lo i, hi i]`
for every table within the allowance and every shared mass `x`. The allowance enters through the combined
composition `∑ i, c i * amount (δ i) q`. -/
theorem not_exists_of_combination_allowance {w E : Qty → ℝ} {K : Finset Qty} {δ : Fin n → Formula}
    {lo hi : Fin n → ℝ} (hK : ∀ i, ∀ p ∈ δ i, p.1 ∈ K) {c : Fin n → ℝ} (hc : ∑ i, c i = 0)
    (h : (∑ i, if 0 ≤ c i then c i * hi i else c i * lo i) +
        ∑ q ∈ K, |∑ i, c i * (amount (δ i) q : ℝ)| * E q < ∑ i, c i * exactMass w (δ i)) :
    ¬ ∃ (t : Qty → ℝ) (x : ℝ), (∀ q, |t q - w q| ≤ E q) ∧
        ∀ i, x + exactMass t (δ i) ∈ Set.Icc (lo i) (hi i) := by
  rintro ⟨t, x, ht, hx⟩
  have h1 : ∑ i, c i * (x + exactMass t (δ i)) ≤ ∑ i, if 0 ≤ c i then c i * hi i else c i * lo i := by
    refine Finset.sum_le_sum fun i _ => ?_
    split_ifs with hci
    · exact mul_le_mul_of_nonneg_left (hx i).2 hci
    · exact mul_le_mul_of_nonpos_left (hx i).1 (le_of_not_ge hci)
  have h2 : ∑ i, c i * (x + exactMass t (δ i)) = ∑ i, c i * exactMass t (δ i) := by
    simp only [mul_add, Finset.sum_add_distrib, ← Finset.sum_mul, hc, zero_mul, zero_add]
  have h3 : ∑ i, c i * exactMass w (δ i) - ∑ i, c i * exactMass t (δ i) ≤
      ∑ q ∈ K, |∑ i, c i * (amount (δ i) q : ℝ)| * E q := by
    rw [sum_mul_exactMass_eq w K δ hK, sum_mul_exactMass_eq t K δ hK, ← Finset.sum_sub_distrib]
    refine Finset.sum_le_sum fun q _ => ?_
    rw [← sub_mul]
    calc (w q - t q) * ∑ i, c i * (amount (δ i) q : ℝ)
        ≤ |(w q - t q) * ∑ i, c i * (amount (δ i) q : ℝ)| := le_abs_self _
      _ = |∑ i, c i * (amount (δ i) q : ℝ)| * |w q - t q| := by rw [abs_mul, mul_comm]
      _ ≤ |∑ i, c i * (amount (δ i) q : ℝ)| * E q :=
          mul_le_mul_of_nonneg_left (by rw [abs_sub_comm]; exact ht q) (abs_nonneg _)
  linarith

private noncomputable def obsMatrix (A : Fin n → Qty → ℝ) (K : Finset Qty) :
    Matrix ((Fin n ⊕ Fin n) ⊕ K) ((Unit ⊕ Unit) ⊕ ((K ⊕ K) ⊕ (Fin n ⊕ Fin n))) ℝ :=
  Matrix.of fun r k =>
    match r, k with
    | .inl (.inl _), .inl (.inl _) => 1
    | .inl (.inl _), .inl (.inr _) => -1
    | .inl (.inl i), .inr (.inl (.inl q)) => A i q
    | .inl (.inl _), .inr (.inl (.inr _)) => 0
    | .inl (.inl i), .inr (.inr (.inl i')) => if i' = i then -1 else 0
    | .inl (.inl _), .inr (.inr (.inr _)) => 0
    | .inl (.inr _), .inl (.inl _) => 1
    | .inl (.inr _), .inl (.inr _) => -1
    | .inl (.inr i), .inr (.inl (.inl q)) => A i q
    | .inl (.inr _), .inr (.inl (.inr _)) => 0
    | .inl (.inr _), .inr (.inr (.inl _)) => 0
    | .inl (.inr i), .inr (.inr (.inr i')) => if i' = i then 1 else 0
    | .inr _, .inl _ => 0
    | .inr q, .inr (.inl (.inl q')) => if q' = q then 1 else 0
    | .inr q, .inr (.inl (.inr q')) => if q' = q then 1 else 0
    | .inr _, .inr (.inr _) => 0

private noncomputable def obsRhs (A : Fin n → Qty → ℝ) (K : Finset Qty) (w E : Qty → ℝ) (lo hi : Fin n → ℝ) :
    (Fin n ⊕ Fin n) ⊕ K → ℝ :=
  Sum.elim (Sum.elim (fun i => lo i - ∑ q : K, (w q - E q) * A i q)
    (fun i => hi i - ∑ q : K, (w q - E q) * A i q)) (fun q => 2 * E q)

private theorem exists_table_of_solution {w E : Qty → ℝ} {K : Finset Qty} {δ : Fin n → Formula}
    {lo hi : Fin n → ℝ} (hE : ∀ q, 0 ≤ E q) (hK : ∀ i, ∀ p ∈ δ i, p.1 ∈ K)
    {x : (Unit ⊕ Unit) ⊕ ((K ⊕ K) ⊕ (Fin n ⊕ Fin n)) → ℝ} (hx : 0 ≤ x)
    (hMx : obsMatrix (fun i q => (amount (δ i) q : ℝ)) K *ᵥ x
      = obsRhs (fun i q => (amount (δ i) q : ℝ)) K w E lo hi) :
    ∃ (t : Qty → ℝ) (X : ℝ), (∀ q, |t q - w q| ≤ E q) ∧
        ∀ i, X + exactMass t (δ i) ∈ Set.Icc (lo i) (hi i) := by
  classical
  have hB : ∀ q : K, x (.inr (.inl (.inl q))) + x (.inr (.inl (.inr q))) = 2 * E q := fun q => by
    have h := congrFun hMx (.inr q)
    simpa [-Finset.univ_eq_attach, mulVec, dotProduct, Fintype.sum_sum_type, obsMatrix, obsRhs] using h
  have hL : ∀ i, x (.inl (.inl ())) - x (.inl (.inr ())) +
      ∑ q : K, (amount (δ i) q : ℝ) * x (.inr (.inl (.inl q))) - x (.inr (.inr (.inl i)))
        = lo i - ∑ q : K, (w q - E q) * (amount (δ i) q : ℝ) := fun i => by
    have h := congrFun hMx (.inl (.inl i))
    simp [-Finset.univ_eq_attach, mulVec, dotProduct, Fintype.sum_sum_type, obsMatrix, obsRhs] at h
    linarith
  have hU : ∀ i, x (.inl (.inl ())) - x (.inl (.inr ())) +
      ∑ q : K, (amount (δ i) q : ℝ) * x (.inr (.inl (.inl q))) + x (.inr (.inr (.inr i)))
        = hi i - ∑ q : K, (w q - E q) * (amount (δ i) q : ℝ) := fun i => by
    have h := congrFun hMx (.inl (.inr i))
    simp [-Finset.univ_eq_attach, mulVec, dotProduct, Fintype.sum_sum_type, obsMatrix, obsRhs] at h
    linarith
  let t : Qty → ℝ := fun q => if h : q ∈ K then w q - E q + x (.inr (.inl (.inl ⟨q, h⟩))) else w q
  have hM : ∀ i, exactMass t (δ i) = ∑ q : K, (w q - E q) * (amount (δ i) q : ℝ) +
      ∑ q : K, (amount (δ i) q : ℝ) * x (.inr (.inl (.inl q))) := fun i => by
    rw [exactMass_eq_sum t (δ i) K (hK i), ← Finset.sum_coe_sort K, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun q _ => ?_
    simp only [t, q.2, ↓reduceDIte, Subtype.coe_eta]
    ring
  refine ⟨t, x (.inl (.inl ())) - x (.inl (.inr ())), fun q => ?_, fun i => ⟨?_, ?_⟩⟩
  · by_cases hq : q ∈ K
    · have h1 := hx (.inr (.inl (.inl ⟨q, hq⟩)))
      have h2 := hx (.inr (.inl (.inr ⟨q, hq⟩)))
      have h3 := hB ⟨q, hq⟩
      simp only [Pi.zero_apply] at h1 h2 h3
      simp only [t, hq, ↓reduceDIte]
      rw [abs_le]
      constructor <;> linarith
    · simp only [t, hq, ↓reduceDIte, sub_self, abs_zero]
      exact hE q
  · have h1 := hx (.inr (.inr (.inl i)))
    simp only [Pi.zero_apply] at h1
    rw [hM i]
    linarith [hL i]
  · have h1 := hx (.inr (.inr (.inr i)))
    simp only [Pi.zero_apply] at h1
    rw [hM i]
    linarith [hU i]

/-- **Combination certificates are complete under an allowance.** Observations
`x + exactMass t (δ i) ∈ [lo i, hi i]` with one shared real mass `x` and a table `t` within the allowance `E`
of `w` are jointly impossible exactly when some real weights `c` with zero sum refuse them. `K` holds the
quantities named in the declared changes. The shared mass is a real number: this is the statement for the
relaxed problem, and masses of compositions are a discrete subset of the real numbers.

Known result in substance (Farkas' lemma for a system of linear inequalities); proved from
`not_exists_flux_iff_exists_certificate`. -/
theorem not_exists_iff_exists_combination_allowance (w E : Qty → ℝ) (K : Finset Qty)
    (δ : Fin n → Formula) (lo hi : Fin n → ℝ) (hE : ∀ q, 0 ≤ E q) (hlh : ∀ i, lo i ≤ hi i)
    (hK : ∀ i, ∀ p ∈ δ i, p.1 ∈ K) :
    (¬ ∃ (t : Qty → ℝ) (x : ℝ), (∀ q, |t q - w q| ≤ E q) ∧
          ∀ i, x + exactMass t (δ i) ∈ Set.Icc (lo i) (hi i)) ↔
      ∃ c : Fin n → ℝ, ∑ i, c i = 0 ∧
        (∑ i, if 0 ≤ c i then c i * hi i else c i * lo i) +
            ∑ q ∈ K, |∑ i, c i * (amount (δ i) q : ℝ)| * E q
          < ∑ i, c i * exactMass w (δ i) := by
  classical
  constructor
  · intro hno
    set A : Fin n → Qty → ℝ := fun i q => (amount (δ i) q : ℝ) with hA
    have hsol : ¬ ∃ x, 0 ≤ x ∧ obsMatrix A K *ᵥ x = obsRhs A K w E lo hi :=
      fun ⟨x, hx, hMx⟩ => hno (exists_table_of_solution hE hK hx hMx)
    rw [not_exists_flux_iff_exists_certificate] at hsol
    obtain ⟨y, hy, hpos⟩ := hsol
    have col : ∀ k, (y ᵥ* obsMatrix A K) k =
        (∑ i, y (.inl (.inl i)) * obsMatrix A K (.inl (.inl i)) k +
          ∑ i, y (.inl (.inr i)) * obsMatrix A K (.inl (.inr i)) k) +
            ∑ q : K, y (.inr q) * obsMatrix A K (.inr q) k := fun k => by
      simp [-Finset.univ_eq_attach, vecMul, dotProduct, Fintype.sum_sum_type]
    have hlam : ∀ i, 0 ≤ y (.inl (.inl i)) := fun i => by
      have h := hy (.inr (.inr (.inl i)))
      rw [col] at h
      simpa [-Finset.univ_eq_attach, obsMatrix] using h
    have hups : ∀ i, y (.inl (.inr i)) ≤ 0 := fun i => by
      have h := hy (.inr (.inr (.inr i)))
      rw [col] at h
      simpa [-Finset.univ_eq_attach, obsMatrix] using h
    have hbeta : ∀ q : K, y (.inr q) ≤ 0 := fun q => by
      have h := hy (.inr (.inl (.inr q)))
      rw [col] at h
      simpa [-Finset.univ_eq_attach, obsMatrix] using h
    have hsum0 : ∑ i, y (.inl (.inl i)) + ∑ i, y (.inl (.inr i)) = 0 := by
      have h₁ := hy (.inl (.inl ()))
      have h₂ := hy (.inl (.inr ()))
      rw [col] at h₁ h₂
      simp [-Finset.univ_eq_attach, obsMatrix] at h₁ h₂
      linarith
    have htau : ∀ q : K, ∑ i, y (.inl (.inl i)) * A i q + ∑ i, y (.inl (.inr i)) * A i q + y (.inr q) ≤ 0 :=
      fun q => by
        have h := hy (.inr (.inl (.inl q)))
        rw [col] at h
        simpa [-Finset.univ_eq_attach, obsMatrix] using h
    have hposE : 0 < ∑ i, y (.inl (.inl i)) * (lo i - ∑ q : K, (w q - E q) * A i q) +
        ∑ i, y (.inl (.inr i)) * (hi i - ∑ q : K, (w q - E q) * A i q) +
        ∑ q : K, y (.inr q) * (2 * E q) := by
      have := hpos
      simpa [-Finset.univ_eq_attach, dotProduct, Fintype.sum_sum_type, obsRhs] using this
    -- the certificate
    set c : Fin n → ℝ := fun i => -(y (.inl (.inl i)) + y (.inl (.inr i))) with hc
    set G : Qty → ℝ := fun q => ∑ i, c i * A i q with hG
    have hcsum : ∑ i, c i = 0 := by
      simp only [hc, Finset.sum_neg_distrib, Finset.sum_add_distrib]
      linarith
    have hGq : ∀ q : K, G q = -(∑ i, y (.inl (.inl i)) * A i q + ∑ i, y (.inl (.inr i)) * A i q) := fun q => by
      simp only [hG, hc, neg_mul, add_mul, Finset.sum_neg_distrib, Finset.sum_add_distrib]
    have hb2 : ∀ q : K, y (.inr q) * (2 * E q) ≤ E q * G q - |G q| * E q := fun q => by
      have h1 := hbeta q
      have h2 := htau q
      have h3 := hGq q
      have hEq := hE q
      rcases abs_cases (G q) with ⟨ha, _⟩ | ⟨ha, _⟩
      · rw [ha]; nlinarith
      · rw [ha]; nlinarith
    have hterm : ∀ i, (if 0 ≤ c i then c i * hi i else c i * lo i) ≤
        -(y (.inl (.inr i))) * hi i - y (.inl (.inl i)) * lo i := fun i => by
      have h1 := hlam i
      have h2 := hups i
      have h3 := hlh i
      split_ifs with hci <;> simp only [hc] at hci ⊢ <;> nlinarith
    refine ⟨c, hcsum, ?_⟩
    have hw : ∑ i, c i * exactMass w (δ i) = ∑ q : K, w q * G q := by
      rw [sum_mul_exactMass_eq w K δ hK, ← Finset.sum_coe_sort K]
    have hEsum : ∑ q ∈ K, |∑ i, c i * (amount (δ i) q : ℝ)| * E q = ∑ q : K, |G q| * E q := by
      rw [← Finset.sum_coe_sort K]
    have hmid : ∑ i, y (.inl (.inl i)) * (∑ q : K, (w q - E q) * A i q) +
        ∑ i, y (.inl (.inr i)) * (∑ q : K, (w q - E q) * A i q) = -∑ q : K, (w q - E q) * G q := by
      simp only [Finset.mul_sum, hG, hc]
      rw [Finset.sum_comm, Finset.sum_comm (f := fun i (q : K) => y (.inl (.inr i)) * ((w q - E q) * A i q)),
        ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun q _ => ?_
      rw [← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun i _ => by ring
    have hS1 : ∑ i, (if 0 ≤ c i then c i * hi i else c i * lo i) ≤
        ∑ i, (-(y (.inl (.inr i))) * hi i - y (.inl (.inl i)) * lo i) :=
      Finset.sum_le_sum fun i _ => hterm i
    have hS2 : ∑ q : K, y (.inr q) * (2 * E q) ≤ ∑ q : K, (E q * G q - |G q| * E q) :=
      Finset.sum_le_sum fun q _ => hb2 q
    rw [hw, hEsum]
    simp only [mul_sub, Finset.sum_sub_distrib, sub_mul, neg_mul, Finset.sum_neg_distrib] at hposE hS1 hS2 hmid ⊢
    linarith
  · rintro ⟨c, hc, h⟩
    exact not_exists_of_combination_allowance hK hc h
end BioCore.Chemistry.Mass
