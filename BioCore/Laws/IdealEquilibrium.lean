module

public import BioCore.Laws.Direction
public import Mathlib.Analysis.SpecialFunctions.Log.Monotone
public import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
public import Mathlib.Topology.Algebra.Module.FiniteDimension
/-!
# An ideal dilute mixture has exactly one equilibrium per composition class

Model, stated as a hypothesis of the theorem: the chemical potential of species `i` at amount `x i` is
`μ₀ i + RT * log (x i)` (activity equals amount; `potentialOfActivity`). No rate law is assumed.

- `ideal_equilibrium_unique` : two positive compositions that differ by a combination of the reactions
  and are both at equilibrium are equal.
- `ideal_equilibrium_exists` : every positive composition is connected by a combination of the reactions
  to a positive equilibrium. No conservation law is assumed.
- `ideal_equilibrium_existsUnique` : the two together, exactly one.

Existence rests on the tangent inequality `idealGibbs_sub_le`. It bounds the amounts by the Gibbs
energy, so that a minimum exists; it shows that no amount is zero at the minimum; and it gives zero
Gibbs energy of every reaction there.

Known result: Horn and Jackson 1972, Lemma 4B; Feinberg 1995, Proposition B.1; Sontag 1999
(arXiv math/9912237), Lemma 3.1, for any linear subspace in place of the span of the reactions. The
mole-fraction form of Shapiro and Shapley 1965 is a different model and is not stated here. The same
uniqueness under mass action with detailed balance is part of the Lean development of arXiv 2610.30808.
-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix Filter Topology

variable {m n : ℕ}

/-- **At most one equilibrium per composition class.** -/
theorem ideal_equilibrium_unique (S : Matrix (Fin m) (Fin n) ℝ) (μ₀ : Fin m → ℝ) {RT : ℝ}
    (hRT : 0 < RT) {x y : Fin m → ℝ} (hx : ∀ i, 0 < x i) (hy : ∀ i, 0 < y i)
    (hclass : ∃ w : Fin n → ℝ, y - x = S *ᵥ w)
    (hex : Sᵀ *ᵥ potentialOfActivity μ₀ RT x = 0) (hey : Sᵀ *ᵥ potentialOfActivity μ₀ RT y = 0) :
    x = y := by
  obtain ⟨w, hw⟩ := hclass
  have hzero : (y - x) ⬝ᵥ (potentialOfActivity μ₀ RT y - potentialOfActivity μ₀ RT x) = 0 := by
    rw [hw, dotProduct_comm, dotProduct_mulVec, ← mulVec_transpose, mulVec_sub, hex, hey]
    simp
  have hterm : ∀ i, 0 ≤ (y i - x i) * (Real.log (y i) - Real.log (x i)) := by
    intro i
    rcases le_total (x i) (y i) with h | h
    · exact mul_nonneg (by linarith) (by linarith [Real.log_le_log (hx i) h])
    · exact mul_nonneg_of_nonpos_of_nonpos (by linarith) (by linarith [Real.log_le_log (hy i) h])
  have hsum : ∑ i, (y i - x i) * (Real.log (y i) - Real.log (x i)) = 0 := by
    have : (y - x) ⬝ᵥ (potentialOfActivity μ₀ RT y - potentialOfActivity μ₀ RT x)
        = RT * ∑ i, (y i - x i) * (Real.log (y i) - Real.log (x i)) := by
      unfold dotProduct potentialOfActivity
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [Pi.sub_apply]
      ring
    rw [this] at hzero
    rcases mul_eq_zero.mp hzero with h | h
    · exact absurd h hRT.ne'
    · exact h
  funext i
  have hi := (Finset.sum_eq_zero_iff_of_nonneg fun i _ => hterm i).mp hsum i (Finset.mem_univ i)
  rcases mul_eq_zero.mp hi with h | h
  · linarith
  · have := Real.log_injOn_pos (Set.mem_Ioi.mpr (hy i)) (Set.mem_Ioi.mpr (hx i)) (by linarith)
    exact this.symm

/-- A function of the amounts whose partial derivatives, at positive amounts, are the chemical potentials
of the model, `μ₀ i + RT * log (y i)`. It is `∑ i, y i * μ i - RT * ∑ i, y i`. -/
noncomputable def idealGibbs (μ₀ : Fin m → ℝ) (RT : ℝ) (y : Fin m → ℝ) : ℝ :=
  ∑ i, (μ₀ i * y i + RT * (y i * Real.log (y i) - y i))

theorem continuous_idealGibbs (μ₀ : Fin m → ℝ) (RT : ℝ) : Continuous (idealGibbs μ₀ RT) := by
  unfold idealGibbs
  refine continuous_finsetSum _ fun i _ => ?_
  have h : Continuous fun y : Fin m → ℝ => y i * Real.log (y i) :=
    Real.continuous_mul_log.comp (continuous_apply i)
  fun_prop

/-- The tangent at a positive composition `z` lies below the Gibbs energy at every `y ≥ 0`. -/
theorem idealGibbs_sub_le (μ₀ : Fin m → ℝ) {RT : ℝ} (hRT : 0 < RT) {y z : Fin m → ℝ}
    (hy : ∀ i, 0 ≤ y i) (hz : ∀ i, 0 < z i) :
    idealGibbs μ₀ RT z - idealGibbs μ₀ RT y ≤ (z - y) ⬝ᵥ potentialOfActivity μ₀ RT z := by
  unfold idealGibbs dotProduct potentialOfActivity
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun i _ => ?_
  have key : y i * Real.log (z i) - y i * Real.log (y i) ≤ z i - y i := by
    rcases (hy i).eq_or_lt with h | h
    · rw [← h]; simpa using (hz i).le
    · have h1 := Real.log_le_sub_one_of_pos (div_pos (hz i) h)
      rw [Real.log_div (hz i).ne' h.ne'] at h1
      have h2 := mul_le_mul_of_nonneg_left h1 h.le
      have h3 : y i * (z i / y i - 1) = z i - y i := by field_simp
      rw [h3] at h2
      linarith
  have := mul_le_mul_of_nonneg_left key hRT.le
  simp only [Pi.sub_apply]
  nlinarith

/-- The amounts are bounded by the Gibbs energy: the tangent at the composition where every potential
equals one. No conservation law is used. -/
theorem sum_le_idealGibbs (μ₀ : Fin m → ℝ) {RT : ℝ} (hRT : 0 < RT) :
    ∃ c : ℝ, ∀ y : Fin m → ℝ, (∀ i, 0 ≤ y i) → ∑ i, y i ≤ idealGibbs μ₀ RT y + c := by
  let z : Fin m → ℝ := fun i => Real.exp ((1 - μ₀ i) / RT)
  have hz : potentialOfActivity μ₀ RT z = 1 := by
    funext i
    simp only [potentialOfActivity, z, Real.log_exp, Pi.one_apply]
    rw [mul_div_cancel₀ _ hRT.ne']
    ring
  refine ⟨∑ i, z i - idealGibbs μ₀ RT z, fun y hy => ?_⟩
  have h := idealGibbs_sub_le μ₀ hRT hy fun i => Real.exp_pos ((1 - μ₀ i) / RT)
  change idealGibbs μ₀ RT z - idealGibbs μ₀ RT y ≤ (z - y) ⬝ᵥ potentialOfActivity μ₀ RT z at h
  rw [hz, dotProduct_one] at h
  simp only [Pi.sub_apply, Finset.sum_sub_distrib] at h
  linarith

/-- **An equilibrium exists in every composition class** (S; the model "activity equals amount" as a
hypothesis). From every positive composition some combination of the reactions leads to a positive
composition at which every reaction has zero Gibbs energy. No conserved weights are assumed: the class
may be unbounded, and the Gibbs energy still has a minimum on it because `x log x` grows faster than
any multiple of `x`. Known result (Horn and Jackson 1972, Lemma 4B; Feinberg 1995, Proposition B.1;
Sontag 1999, Lemma 3.1). -/
theorem ideal_equilibrium_exists (S : Matrix (Fin m) (Fin n) ℝ) (μ₀ : Fin m → ℝ) {RT : ℝ}
    (hRT : 0 < RT) {x : Fin m → ℝ} (hx : ∀ i, 0 < x i) :
    ∃ y : Fin m → ℝ, (∀ i, 0 < y i) ∧ (∃ u : Fin n → ℝ, y - x = S *ᵥ u) ∧
      Sᵀ *ᵥ potentialOfActivity μ₀ RT y = 0 := by
  let K : Set (Fin m → ℝ) := {y | (∀ i, 0 ≤ y i) ∧ ∃ u : Fin n → ℝ, y - x = S *ᵥ u}
  have hclosed : IsClosed K := by
    have h1 : IsClosed {y : Fin m → ℝ | ∀ i, 0 ≤ y i} := by
      simp only [Set.ofPred_forall]
      exact isClosed_iInter fun i => isClosed_le continuous_const (continuous_apply i)
    have h2 : IsClosed ((fun y : Fin m → ℝ => y - x) ⁻¹' (LinearMap.range S.mulVecLin : Set _)) :=
      (Submodule.isClosed_of_finiteDimensional _).preimage (continuous_id.sub continuous_const)
    convert h1.inter h2 using 1
    ext y
    simp [K, eq_comm]
  have hcont := continuous_idealGibbs μ₀ RT
  obtain ⟨c, hc⟩ := sum_le_idealGibbs μ₀ hRT
  -- the part of the class with a Gibbs energy not above the one of `x` is compact
  have hcompact : IsCompact (K ∩ {y | idealGibbs μ₀ RT y ≤ idealGibbs μ₀ RT x}) := by
    refine (isCompact_Icc (a := (0 : Fin m → ℝ))
      (b := fun _ => idealGibbs μ₀ RT x + c)).of_isClosed_subset
      (hclosed.inter (isClosed_le hcont continuous_const)) fun y hy => ⟨fun i => hy.1.1 i, fun i => ?_⟩
    have h1 : y i ≤ ∑ j, y j := Finset.single_le_sum (fun j _ => hy.1.1 j) (Finset.mem_univ i)
    have h2 : idealGibbs μ₀ RT y ≤ idealGibbs μ₀ RT x := hy.2
    change y i ≤ idealGibbs μ₀ RT x + c
    linarith [hc y hy.1.1]
  have hxK : x ∈ K := ⟨fun i => (hx i).le, 0, by simp⟩
  obtain ⟨y, ⟨hyK, hyx⟩, hmin'⟩ :=
    hcompact.exists_isMinOn ⟨x, hxK, le_refl (idealGibbs μ₀ RT x)⟩ hcont.continuousOn
  have hmin : ∀ z ∈ K, idealGibbs μ₀ RT y ≤ idealGibbs μ₀ RT z := fun z hz =>
    (le_total (idealGibbs μ₀ RT z) (idealGibbs μ₀ RT x)).elim (fun h => hmin' ⟨hz, h⟩) hyx.trans
  obtain ⟨hy0, u, hu⟩ := hyK
  -- first-order condition at every positive point of the class
  have hfirst : ∀ z ∈ K, (∀ i, 0 < z i) → 0 ≤ (z - y) ⬝ᵥ potentialOfActivity μ₀ RT z := by
    intro z hz hzpos
    have h1 : idealGibbs μ₀ RT y ≤ idealGibbs μ₀ RT z := hmin z hz
    linarith [idealGibbs_sub_le μ₀ hRT hy0 hzpos]
  -- the minimum is not on the boundary
  have hypos : ∀ i, 0 < y i := by
    by_contra hcon
    push Not at hcon
    obtain ⟨k, hk⟩ := hcon
    have hk0 : y k = 0 := le_antisymm hk (hy0 k)
    set C := (x - y) ⬝ᵥ potentialOfActivity μ₀ RT x with hC
    have hbound : ∀ t : ℝ, 0 < t → t ≤ 1 → 0 ≤ C + RT * x k * Real.log t := by
      intro t ht ht1
      have hzpos : ∀ i, 0 < (y + t • (x - y)) i := by
        intro i
        simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]
        nlinarith [hy0 i, mul_pos ht (hx i), mul_nonneg (sub_nonneg.mpr ht1) (hy0 i)]
      have hzK : y + t • (x - y) ∈ K := by
        refine ⟨fun i => (hzpos i).le, (1 - t) • u, ?_⟩
        rw [mulVec_smul, ← hu]
        module
      have h := hfirst _ hzK hzpos
      rw [add_sub_cancel_left, smul_dotProduct, smul_eq_mul] at h
      have h' := nonneg_of_mul_nonneg_right h ht
      refine h'.trans ?_
      have hsplit : C + RT * x k * Real.log t
          = ∑ i, ((x i - y i) * (μ₀ i + RT * Real.log (x i))
              + if i = k then RT * x k * Real.log t else 0) := by
        rw [Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ k]
        simp [hC, dotProduct, potentialOfActivity]
      rw [hsplit]
      unfold dotProduct potentialOfActivity
      refine Finset.sum_le_sum fun i _ => ?_
      have hzi := hzpos i
      simp only [Pi.add_apply, Pi.smul_apply, Pi.sub_apply, smul_eq_mul] at hzi ⊢
      by_cases hik : i = k
      · subst hik
        rw [ite_eq_left rfl, hk0]
        simp only [zero_add, sub_zero]
        rw [Real.log_mul ht.ne' (hx i).ne']
        apply le_of_eq
        ring
      · rw [ite_eq_right hik, add_zero]
        rcases le_total (y i) (x i) with hle | hle
        · refine mul_le_mul_of_nonneg_left ?_ (sub_nonneg.mpr hle)
          have : Real.log (y i + t * (x i - y i)) ≤ Real.log (x i) :=
            Real.log_le_log hzi (by nlinarith)
          nlinarith
        · refine mul_le_mul_of_nonpos_left ?_ (sub_nonpos.mpr hle)
          have : Real.log (x i) ≤ Real.log (y i + t * (x i - y i)) :=
            Real.log_le_log (hx i) (by nlinarith)
          nlinarith
    have hpos : 0 < RT * x k := mul_pos hRT (hx k)
    have hexp : -((|C| + 1) / (RT * x k)) ≤ 0 := by
      rw [neg_nonpos]; positivity
    have h := hbound (Real.exp (-((|C| + 1) / (RT * x k)))) (Real.exp_pos _)
      (Real.exp_le_one_iff.mpr hexp)
    rw [Real.log_exp, mul_neg, mul_div_cancel₀ _ hpos.ne'] at h
    linarith [le_abs_self C]
  refine ⟨y, hypos, ⟨u, hu⟩, ?_⟩
  -- one-sided directional condition at the interior minimum
  have hdir : ∀ v : Fin n → ℝ, 0 ≤ (S *ᵥ v) ⬝ᵥ potentialOfActivity μ₀ RT y := by
    intro v
    have hpath : Tendsto (fun s : ℝ => y + s • (S *ᵥ v)) (𝓝[>] 0) (𝓝 y) := by
      have : Continuous fun s : ℝ => y + s • (S *ᵥ v) := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    have hlim : Tendsto (fun s : ℝ => (S *ᵥ v) ⬝ᵥ potentialOfActivity μ₀ RT (y + s • (S *ᵥ v)))
        (𝓝[>] 0) (𝓝 ((S *ᵥ v) ⬝ᵥ potentialOfActivity μ₀ RT y)) := by
      unfold dotProduct potentialOfActivity
      refine tendsto_finsetSum _ fun i _ => Tendsto.const_mul _ (Tendsto.const_add _
        (Tendsto.const_mul _ ?_))
      exact ((continuous_apply i).tendsto y |>.comp hpath).log (hypos i).ne'
    have hev : ∀ᶠ s : ℝ in 𝓝[>] 0, ∀ i, 0 < (y + s • (S *ᵥ v)) i :=
      eventually_all.mpr fun i =>
        ((continuous_apply i).tendsto y |>.comp hpath).eventually (lt_mem_nhds (hypos i))
    refine ge_of_tendsto hlim ?_
    filter_upwards [hev, self_mem_nhdsWithin] with s hs hs0
    have hzK : y + s • (S *ᵥ v) ∈ K := by
      refine ⟨fun i => (hs i).le, u + s • v, ?_⟩
      rw [mulVec_add, mulVec_smul, ← hu]
      abel
    have h := hfirst _ hzK hs
    rw [add_sub_cancel_left, smul_dotProduct, smul_eq_mul] at h
    exact nonneg_of_mul_nonneg_right h hs0
  have hzero : ∀ v : Fin n → ℝ, v ⬝ᵥ (Sᵀ *ᵥ potentialOfActivity μ₀ RT y) = 0 := by
    intro v
    have h1 := hdir v
    have h2 := hdir (-v)
    rw [mulVec_neg, neg_dotProduct] at h2
    rw [dotProduct_mulVec, vecMul_transpose]
    linarith
  exact dotProduct_self_eq_zero.mp (hzero _)

/-- **Exactly one equilibrium per composition class** (S; the model "activity equals amount" as a
hypothesis). From every positive composition the reactions lead to one and only one positive
composition at which every reaction has zero Gibbs energy. No conservation law is assumed. Known result
(Horn and Jackson 1972, Lemma 4B; Feinberg 1995, Proposition B.1; Sontag 1999, Lemma 3.1). -/
theorem ideal_equilibrium_existsUnique (S : Matrix (Fin m) (Fin n) ℝ) (μ₀ : Fin m → ℝ) {RT : ℝ}
    (hRT : 0 < RT) {x : Fin m → ℝ} (hx : ∀ i, 0 < x i) :
    ∃! y : Fin m → ℝ, (∀ i, 0 < y i) ∧ (∃ u : Fin n → ℝ, y - x = S *ᵥ u) ∧
      Sᵀ *ᵥ potentialOfActivity μ₀ RT y = 0 := by
  obtain ⟨y, hy, ⟨u, hu⟩, hey⟩ := ideal_equilibrium_exists S μ₀ hRT hx
  refine ⟨y, ⟨hy, ⟨u, hu⟩, hey⟩, ?_⟩
  rintro z ⟨hz, ⟨v, hv⟩, hez⟩
  refine ideal_equilibrium_unique S μ₀ hRT hz hy ⟨u - v, ?_⟩ hez hey
  rw [mulVec_sub, ← hu, ← hv]
  abel

end BioCore.Laws.Direction
