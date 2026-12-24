module

public import BioCore.Laws.Direction
public import Mathlib.Tactic.FieldSimp
/-!
# The second law for a network seen from outside (laws C and S together)

A network of reactions is a stoichiometric matrix `S`; its rates `v` obey law S for the potentials `μ`
(`BioCore.Laws.Direction.Admissible`). Seen from outside, the network performs the net conversion
`S *ᵥ v`. This file says what law S implies for that net conversion, for every network: no list of
reactions, no rate law, no mechanism.

## Key results

- `dotProduct_net_neg` : a running network has a net conversion of negative Gibbs energy.
- `net_ne_zero` : a running network changes the amounts (the easy half of the loop law).
- `admissible_add_conserved_iff` : shifting the potentials by a combination of conserved quantities
  changes no verdict of law S (law C: `A * S = 0`).
- `yield_lt` : ceiling on the yield of an uphill conversion driven by another one.
- `exists_network_iff` : with potentials known within a box, which net conversions some network can
  perform.

All of this is known thermodynamics ("black-box" analysis). What is formal here is the quantifier over
every network.
-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix

variable {k m n : ℕ}

/-- The Gibbs energy of the net conversion is the sum over the reactions of rate times Gibbs energy of
reaction. -/
theorem dotProduct_net (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ) :
    (S *ᵥ v) ⬝ᵥ μ = ∑ j, v j * (Sᵀ *ᵥ μ) j := by
  rw [dotProduct_comm, dotProduct_mulVec, ← mulVec_transpose, dotProduct_comm]
  rfl

/-- **Every running network dissipates.** If the rates are admissible and not all zero, the net
conversion has a negative Gibbs energy. -/
theorem dotProduct_net_neg {S : Matrix (Fin m) (Fin n) ℝ} {μ : Fin m → ℝ} {v : Fin n → ℝ}
    (h : Admissible S μ v) (hv : v ≠ 0) : (S *ᵥ v) ⬝ᵥ μ < 0 := by
  rw [dotProduct_net]
  rw [admissible_iff] at h
  obtain ⟨j, hj⟩ : ∃ j, v j ≠ 0 := by
    by_contra hcon
    push Not at hcon
    exact hv (funext hcon)
  refine Finset.sum_neg' (fun i _ => ?_) ⟨j, Finset.mem_univ j, h j hj⟩
  by_cases hi : v i = 0
  · simp [hi]
  · exact (h i hi).le

/-- A running network changes the amounts. -/
theorem net_ne_zero {S : Matrix (Fin m) (Fin n) ℝ} {μ : Fin m → ℝ} {v : Fin n → ℝ}
    (h : Admissible S μ v) (hv : v ≠ 0) : S *ᵥ v ≠ 0 := by
  intro h0
  have := dotProduct_net_neg h hv
  simp [h0] at this

/-- The Gibbs energies of reaction do not change when the potentials are shifted by a combination of
quantities that every reaction conserves. -/
theorem transpose_mulVec_add_conserved (A : Matrix (Fin k) (Fin m) ℝ) (S : Matrix (Fin m) (Fin n) ℝ)
    (hC : A * S = 0) (μ : Fin m → ℝ) (lam : Fin k → ℝ) :
    Sᵀ *ᵥ (μ + Aᵀ *ᵥ lam) = Sᵀ *ᵥ μ := by
  rw [mulVec_add, mulVec_mulVec, ← transpose_mul, hC]
  simp

/-- **Law S does not see the potentials of the elements.** Shifting every chemical potential by a
combination of the conserved quantities of the species changes no verdict of law S. So the convention
that fixes the formation energies of the elements is harmless. -/
theorem admissible_add_conserved_iff (A : Matrix (Fin k) (Fin m) ℝ) (S : Matrix (Fin m) (Fin n) ℝ)
    (hC : A * S = 0) (μ : Fin m → ℝ) (lam : Fin k → ℝ) (v : Fin n → ℝ) :
    Admissible S (μ + Aᵀ *ᵥ lam) v ↔ Admissible S μ v := by
  rw [admissible_iff, admissible_iff, transpose_mulVec_add_conserved A S hC]

/-- **Ceiling on a coupled yield**, without division: the Gibbs energy gained by the driven conversion
is less than the Gibbs energy lost by the driving one. -/
theorem yield_mul_lt {S : Matrix (Fin m) (Fin n) ℝ} {μ : Fin m → ℝ} {v : Fin n → ℝ}
    {d u : Fin m → ℝ} {y : ℝ} (h : Admissible S μ v) (hv : v ≠ 0) (hnet : S *ᵥ v = d + y • u) :
    y * (u ⬝ᵥ μ) < -(d ⬝ᵥ μ) := by
  have := dotProduct_net_neg h hv
  rw [hnet, add_dotProduct, smul_dotProduct, smul_eq_mul] at this
  linarith

/-- **Ceiling on a coupled yield.** If a network turns over one unit of a conversion `d` together with
`y` units of a conversion `u` that goes uphill, then `y` is below the ratio of the two Gibbs energies.
For every network, so for every pathway, known or not. -/
theorem yield_lt {S : Matrix (Fin m) (Fin n) ℝ} {μ : Fin m → ℝ} {v : Fin n → ℝ}
    {d u : Fin m → ℝ} {y : ℝ} (h : Admissible S μ v) (hv : v ≠ 0) (hnet : S *ᵥ v = d + y • u)
    (hu : 0 < u ⬝ᵥ μ) : y < -(d ⬝ᵥ μ) / (u ⬝ᵥ μ) := by
  rw [lt_div_iff₀ hu]
  exact yield_mul_lt h hv hnet

/-- The smallest value of `e ⬝ᵥ μ` over the box `lo ≤ μ ≤ hi` is a lower bound. -/
theorem boxMin_le {lo hi μ e : Fin m → ℝ} (hμ : ∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) :
    ∑ i, (max (e i) 0 * lo i - max (-e i) 0 * hi i) ≤ e ⬝ᵥ μ := by
  unfold dotProduct
  refine Finset.sum_le_sum fun i _ => ?_
  have h1 : max (e i) 0 * lo i ≤ max (e i) 0 * μ i :=
    mul_le_mul_of_nonneg_left (hμ i).1 (le_max_right _ _)
  have h2 : max (-e i) 0 * μ i ≤ max (-e i) 0 * hi i :=
    mul_le_mul_of_nonneg_left (hμ i).2 (le_max_right _ _)
  have h3 : e i = max (e i) 0 - max (-e i) 0 := by
    rcases le_total 0 (e i) with h | h
    · rw [max_eq_left h, max_eq_right (by linarith)]; ring
    · rw [max_eq_right h, max_eq_left (by linarith)]; ring
  calc max (e i) 0 * lo i - max (-e i) 0 * hi i
      ≤ max (e i) 0 * μ i - max (-e i) 0 * μ i := by linarith
    _ = e i * μ i := by rw [← sub_mul, ← h3]

/-- **Which net conversions can any network perform.** With the potentials known within a box
(`lo ≤ hi`), a nonzero net change `e` is produced by some network of reactions that conserve `A`, with
admissible rates, exactly when `e` conserves `A` and the smallest value of its Gibbs energy over the box
is negative. The network that attains it is the single step `e` itself, so the content is the bound: no
network, however elaborate, does more than the one-step conversion could. -/
theorem exists_network_iff (A : Matrix (Fin k) (Fin m) ℝ) {lo hi : Fin m → ℝ}
    (hlh : ∀ i, lo i ≤ hi i) {e : Fin m → ℝ} (he : e ≠ 0) :
    (∃ (n : ℕ) (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ),
        A * S = 0 ∧ (∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) ∧ Admissible S μ v ∧ S *ᵥ v = e) ↔
      A *ᵥ e = 0 ∧ ∑ i, (max (e i) 0 * lo i - max (-e i) 0 * hi i) < 0 := by
  constructor
  · rintro ⟨n, S, μ, v, hC, hμ, hadm, rfl⟩
    have hv : v ≠ 0 := by
      rintro rfl
      exact he (by simp)
    refine ⟨by rw [mulVec_mulVec, hC]; simp, lt_of_le_of_lt (boxMin_le hμ) ?_⟩
    exact dotProduct_net_neg hadm hv
  · rintro ⟨hA, hneg⟩
    let μ : Fin m → ℝ := fun i => if 0 ≤ e i then lo i else hi i
    have hμe : e ⬝ᵥ μ = ∑ i, (max (e i) 0 * lo i - max (-e i) 0 * hi i) := by
      unfold dotProduct
      refine Finset.sum_congr rfl fun i _ => ?_
      by_cases h : 0 ≤ e i
      · simp [μ, h]
      · have h' : e i ≤ 0 := (not_le.mp h).le
        simp [μ, h, max_eq_right h', max_eq_left (show 0 ≤ -e i by linarith)]
    refine ⟨1, Matrix.of fun i _ => e i, μ, fun _ => 1, ?_, ?_, ?_, ?_⟩
    · ext i j
      have := congrFun hA i
      simpa [Matrix.mul_apply, mulVec, dotProduct] using this
    · intro i
      by_cases h : 0 ≤ e i
      · simp [μ, h, hlh i]
      · simp [μ, h, hlh i]
    · rw [admissible_iff]
      intro j _
      have : (Matrix.of fun i (_ : Fin 1) => e i)ᵀ *ᵥ μ = fun _ => e ⬝ᵥ μ := by
        ext j'
        simp [mulVec, dotProduct]
      rw [this, one_mul, hμe]
      exact hneg
    · ext i
      simp [mulVec, dotProduct]

end BioCore.Laws.Direction
