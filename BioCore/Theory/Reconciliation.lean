module

public import BioCore.Theory.Farkas
public import Mathlib.Tactic.Linarith
/-!
# Measured intervals against linear balances

Rates `e` are measured within intervals `[lo, hi]`; linear balances `M *ᵥ e` are known within intervals
`[rlo, rhi]`. With `M` the composition matrix and `rlo = rhi = 0` this is the reconciliation of exchange
rates against element balances (law C); a row of formation enthalpies with the measured heat as its
interval adds the heat balance (law E). Every bound is finite: an unmeasured rate needs a wide interval.

- `not_exists_within_of_certificate` : a certificate refutes the data.
- `not_exists_within_iff_certificate` : the data are inconsistent exactly when a certificate exists.

Known result (a form of the Farkas lemma); in fermentation practice the statistical counterpart is
standard. Proof by reduction to `not_exists_flux_iff_exists_certificate`.
-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

variable {p m : ℕ}

/-- **A certificate refutes the data.** -/
theorem not_exists_within_of_certificate {M : Matrix (Fin p) (Fin m) ℝ} {rlo rhi : Fin p → ℝ}
    {lo hi : Fin m → ℝ} {s t : Fin p → ℝ} {a b : Fin m → ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (ha : 0 ≤ a)
    (hb : 0 ≤ b) (hcomb : Mᵀ *ᵥ (s - t) + a - b = 0)
    (hneg : s ⬝ᵥ rhi - t ⬝ᵥ rlo + a ⬝ᵥ hi - b ⬝ᵥ lo < 0) :
    ¬ ∃ e : Fin m → ℝ, (∀ i, lo i ≤ e i ∧ e i ≤ hi i) ∧
      ∀ r, rlo r ≤ (M *ᵥ e) r ∧ (M *ᵥ e) r ≤ rhi r := by
  rintro ⟨e, he, hM⟩
  have h0 : (Mᵀ *ᵥ (s - t) + a - b) ⬝ᵥ e = 0 := by rw [hcomb, zero_dotProduct]
  have h1 : (Mᵀ *ᵥ (s - t) + a - b) ⬝ᵥ e
      = s ⬝ᵥ (M *ᵥ e) - t ⬝ᵥ (M *ᵥ e) + a ⬝ᵥ e - b ⬝ᵥ e := by
    rw [sub_dotProduct, add_dotProduct, mulVec_transpose, ← dotProduct_mulVec, sub_dotProduct]
  have hs' : s ⬝ᵥ (M *ᵥ e) ≤ s ⬝ᵥ rhi :=
    Finset.sum_le_sum fun r _ => mul_le_mul_of_nonneg_left (hM r).2 (hs r)
  have ht' : t ⬝ᵥ rlo ≤ t ⬝ᵥ (M *ᵥ e) :=
    Finset.sum_le_sum fun r _ => mul_le_mul_of_nonneg_left (hM r).1 (ht r)
  have ha' : a ⬝ᵥ e ≤ a ⬝ᵥ hi :=
    Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (he i).2 (ha i)
  have hb' : b ⬝ᵥ lo ≤ b ⬝ᵥ e :=
    Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (he i).1 (hb i)
  linarith

/-- Rows of the encoded system: upper bounds, lower bounds, upper balances, lower balances. -/
private abbrev Row (p m : ℕ) := (Fin m ⊕ Fin m) ⊕ (Fin p ⊕ Fin p)

private def rowCoeff (M : Matrix (Fin p) (Fin m) ℝ) : Row p m → Fin m → ℝ
  | .inl (.inl i), i' => if i = i' then 1 else 0
  | .inl (.inr i), i' => if i = i' then 1 else 0
  | .inr (.inl r), i' => M r i'
  | .inr (.inr r), i' => M r i'

private def rowSign : Row p m → ℝ
  | .inl (.inl _) => 1
  | .inl (.inr _) => -1
  | .inr (.inl _) => 1
  | .inr (.inr _) => -1

private def rowRhs (rlo rhi : Fin p → ℝ) (lo hi : Fin m → ℝ) : Row p m → ℝ
  | .inl (.inl i) => hi i
  | .inl (.inr i) => lo i
  | .inr (.inl r) => rhi r
  | .inr (.inr r) => rlo r

/-- Columns: positive part of `e`, negative part of `e`, one slack per row. -/
private def encMatrix (M : Matrix (Fin p) (Fin m) ℝ) :
    Matrix (Row p m) ((Fin m ⊕ Fin m) ⊕ Row p m) ℝ :=
  Matrix.of fun r col =>
    match col with
    | .inl (.inl i) => rowCoeff M r i
    | .inl (.inr i) => -rowCoeff M r i
    | .inr r' => if r = r' then rowSign r else 0

private theorem encMatrix_mulVec (M : Matrix (Fin p) (Fin m) ℝ) (x : (Fin m ⊕ Fin m) ⊕ Row p m → ℝ)
    (r : Row p m) :
    (encMatrix M *ᵥ x) r
      = ∑ i, rowCoeff M r i * (x (.inl (.inl i)) - x (.inl (.inr i))) + rowSign r * x (.inr r) := by
  simp only [mulVec, dotProduct, encMatrix, Matrix.of_apply, Fintype.sum_sum_type, neg_mul,
    Finset.sum_neg_distrib, ite_mul, zero_mul]
  have hsl : (∑ x_1 : Fin m ⊕ Fin m, (if r = Sum.inl x_1 then rowSign r * x (Sum.inr (Sum.inl x_1)) else 0))
      + ∑ x_1 : Fin p ⊕ Fin p, (if r = Sum.inr x_1 then rowSign r * x (Sum.inr (Sum.inr x_1)) else 0)
      = rowSign r * x (.inr r) := by
    rcases r with r | r
    · simp
    · simp
  simp only [Fintype.sum_sum_type] at hsl
  simp only [mul_sub, Finset.sum_sub_distrib]
  linarith

private theorem exists_within_of_flux {M : Matrix (Fin p) (Fin m) ℝ} {rlo rhi : Fin p → ℝ}
    {lo hi : Fin m → ℝ} {x : (Fin m ⊕ Fin m) ⊕ Row p m → ℝ} (hx : 0 ≤ x)
    (hNx : encMatrix M *ᵥ x = rowRhs rlo rhi lo hi) :
    ∃ e : Fin m → ℝ, (∀ i, lo i ≤ e i ∧ e i ≤ hi i) ∧
      ∀ r, rlo r ≤ (M *ᵥ e) r ∧ (M *ᵥ e) r ≤ rhi r := by
  refine ⟨fun i => x (.inl (.inl i)) - x (.inl (.inr i)), fun i => ⟨?_, ?_⟩, fun r => ⟨?_, ?_⟩⟩
  · have h := congrFun hNx (.inl (.inr i))
    rw [encMatrix_mulVec] at h
    simp [rowCoeff, rowSign, rowRhs] at h
    have := hx (.inr (.inl (.inr i)))
    simp only [Pi.zero_apply] at this
    linarith
  · have h := congrFun hNx (.inl (.inl i))
    rw [encMatrix_mulVec] at h
    simp [rowCoeff, rowSign, rowRhs] at h
    have := hx (.inr (.inl (.inl i)))
    simp only [Pi.zero_apply] at this
    linarith
  · have h := congrFun hNx (.inr (.inr r))
    rw [encMatrix_mulVec] at h
    simp only [rowCoeff, rowSign, rowRhs] at h
    have := hx (.inr (.inr (.inr r)))
    simp only [Pi.zero_apply] at this
    simp only [mulVec, dotProduct]
    linarith
  · have h := congrFun hNx (.inr (.inl r))
    rw [encMatrix_mulVec] at h
    simp only [rowCoeff, rowSign, rowRhs] at h
    have := hx (.inr (.inr (.inl r)))
    simp only [Pi.zero_apply] at this
    simp only [mulVec, dotProduct]
    linarith

/-- **Measured intervals against linear balances.** Rates within `[lo, hi]` whose balances `M *ᵥ e` lie
within `[rlo, rhi]` fail to exist exactly when some nonnegative combination of the bounds is
contradictory. -/
theorem not_exists_within_iff_certificate (M : Matrix (Fin p) (Fin m) ℝ) (rlo rhi : Fin p → ℝ)
    (lo hi : Fin m → ℝ) :
    (¬ ∃ e : Fin m → ℝ, (∀ i, lo i ≤ e i ∧ e i ≤ hi i) ∧
        ∀ r, rlo r ≤ (M *ᵥ e) r ∧ (M *ᵥ e) r ≤ rhi r) ↔
      ∃ (s t : Fin p → ℝ) (a b : Fin m → ℝ), 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ a ∧ 0 ≤ b ∧
        Mᵀ *ᵥ (s - t) + a - b = 0 ∧ s ⬝ᵥ rhi - t ⬝ᵥ rlo + a ⬝ᵥ hi - b ⬝ᵥ lo < 0 := by
  constructor
  · intro hno
    have hflux : ¬ ∃ x : (Fin m ⊕ Fin m) ⊕ Row p m → ℝ, 0 ≤ x ∧
        encMatrix M *ᵥ x = rowRhs rlo rhi lo hi :=
      fun ⟨x, hx, hNx⟩ => hno (exists_within_of_flux hx hNx)
    obtain ⟨y, hy, hpos⟩ := (not_exists_flux_iff_exists_certificate _ _).1 hflux
    -- columns of the slacks give the signs of `y`
    have hslack : ∀ r, y r * rowSign r ≤ 0 := by
      intro r
      have := hy (.inr r)
      simpa [vecMul, dotProduct, encMatrix] using this
    -- columns of the two parts of `e` give an equality
    have hcol : ∀ i, ∑ r, y r * rowCoeff M r i = 0 := by
      intro i
      have h1 := hy (.inl (.inl i))
      have h2 := hy (.inl (.inr i))
      simp only [vecMul, dotProduct, encMatrix, Matrix.of_apply, Pi.zero_apply, mul_neg,
        Finset.sum_neg_distrib] at h1 h2
      linarith
    refine ⟨fun r => -y (.inr (.inl r)), fun r => y (.inr (.inr r)),
      fun i => -y (.inl (.inl i)), fun i => y (.inl (.inr i)), ?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro r; have := hslack (.inr (.inl r)); simp [rowSign] at this ⊢; linarith
    · intro r; have := hslack (.inr (.inr r)); simp [rowSign] at this ⊢; linarith
    · intro i; have := hslack (.inl (.inl i)); simp [rowSign] at this ⊢; linarith
    · intro i; have := hslack (.inl (.inr i)); simp [rowSign] at this ⊢; linarith
    · funext i
      have := hcol i
      simp only [Fintype.sum_sum_type, rowCoeff, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq',
        Finset.mem_univ, ite_true] at this
      simp only [Pi.add_apply, Pi.sub_apply, Pi.zero_apply, mulVec, dotProduct, transpose_apply]
      have e1 : ∑ x, M x i * (-y (.inr (.inl x)) - y (.inr (.inr x)))
          = -(∑ x, y (.inr (.inl x)) * M x i) - ∑ x, y (.inr (.inr x)) * M x i := by
        rw [← Finset.sum_neg_distrib, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun x _ => by ring
      rw [e1]
      linarith
    · have : y ⬝ᵥ rowRhs rlo rhi lo hi
          = ∑ i, y (.inl (.inl i)) * hi i + ∑ i, y (.inl (.inr i)) * lo i
            + (∑ r, y (.inr (.inl r)) * rhi r + ∑ r, y (.inr (.inr r)) * rlo r) := by
        simp [dotProduct, Fintype.sum_sum_type, rowRhs]
      rw [this] at hpos
      simp only [dotProduct, neg_mul, Finset.sum_neg_distrib]
      linarith
  · rintro ⟨s, t, a, b, hs, ht, ha, hb, hcomb, hneg⟩
    exact not_exists_within_of_certificate hs ht ha hb hcomb hneg

end BioCore.Chemistry.Stoichiometry
