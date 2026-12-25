module

public import Mathlib.Analysis.SpecialFunctions.Log.Basic
public import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# A binding constant bounds the Gibbs energy of binding (laws S and E in one statement)

For a binding equilibrium at temperature `T` with dissociation constant `K` (in units of the standard
concentration), law S at equilibrium gives the standard Gibbs energy of binding `ΔG = R T ln K`, and law E
(Gibbs energy is a state function, `G = H - T S`) gives `ΔG = ΔH - TΔS`. A table that prints `K`, `ΔH`
and `TΔS` therefore prints one number three times. The statements here bound `R T ln K` from the bounds
on `K` and `T` with no numerical logarithm: the bounds on `ln K` are whole numbers `n`, certified by powers
of rational bounds on `e`.

- `le_log_of_pow`, `log_le_of_pow` : `-n ≤ ln K` and `ln K ≤ -n` from an inequality between rationals.
- `gibbs_ge`, `gibbs_le` : bounds on `R T ln K`.
- `no_temperature_of_too_negative`, `no_temperature_of_too_small` : printed `ΔH`, `TΔS` (or `ΔG`) and `K`
  that no temperature in the given range reconciles.

Known physics; the content is that the refusal is checked by the kernel from the printed digits.
-/

@[expose] public section

namespace BioCore.Laws.BindingConstant

open Real

/-- `-n ≤ ln K` from `1 ≤ K * b ^ n` with a rational `b ≤ e`. -/
theorem le_log_of_pow {K b : ℝ} {n : ℕ} (hK : 0 < K) (hb0 : 0 < b) (hb : b ≤ exp 1)
    (h : 1 ≤ K * b ^ n) : -(n : ℝ) ≤ log K := by
  rw [le_log_iff_exp_le hK, exp_neg, ← mul_one (n : ℝ), exp_nat_mul]
  have hpow : b ^ n ≤ exp 1 ^ n := pow_le_pow_left₀ hb0.le hb n
  have hpos : 0 < exp 1 ^ n := pow_pos (exp_pos 1) n
  rw [inv_le_iff_one_le_mul₀ hpos]
  calc (1 : ℝ) ≤ K * b ^ n := h
    _ ≤ K * exp 1 ^ n := by gcongr

/-- `ln K ≤ -n` from `K * b ^ n ≤ 1` with a rational `b ≥ e`. -/
theorem log_le_of_pow {K b : ℝ} {n : ℕ} (hK : 0 < K) (hb : exp 1 ≤ b)
    (h : K * b ^ n ≤ 1) : log K ≤ -(n : ℝ) := by
  rw [log_le_iff_le_exp hK, exp_neg, ← mul_one (n : ℝ), exp_nat_mul]
  have hpow : exp 1 ^ n ≤ b ^ n := pow_le_pow_left₀ (exp_pos 1).le hb n
  have hpos : 0 < exp 1 ^ n := pow_pos (exp_pos 1) n
  rw [le_inv_comm₀ hK hpos]
  have hK' : K * exp 1 ^ n ≤ 1 := le_trans (by gcongr) h
  rw [← one_div, le_div_iff₀ hK]
  linarith [mul_comm K (exp 1 ^ n)]

/-- The Gibbs energy of binding is not below `-(R Tmax n)` when `-n ≤ ln K ≤ 0`. -/
theorem gibbs_ge {R T Tmax K : ℝ} {n : ℕ} (hR : 0 ≤ R) (hT0 : 0 ≤ T) (hT : T ≤ Tmax)
    (hlog : -(n : ℝ) ≤ log K) : -(R * Tmax * n) ≤ R * T * log K := by
  have h1 : R * T * (-(n : ℝ)) ≤ R * T * log K := by gcongr
  have h2 : R * T * (n : ℝ) ≤ R * Tmax * n := by gcongr
  linarith

/-- The Gibbs energy of binding is not above `-(R Tmin n)` when `ln K ≤ -n`. -/
theorem gibbs_le {R T Tmin K : ℝ} {n : ℕ} (hR : 0 ≤ R) (hT0 : 0 ≤ Tmin) (hT : Tmin ≤ T)
    (hlog : log K ≤ -(n : ℝ)) : R * T * log K ≤ -(R * Tmin * n) := by
  have hT' : 0 ≤ T := hT0.trans hT
  have h1 : R * T * log K ≤ R * T * (-(n : ℝ)) := by gcongr
  have h2 : R * Tmin * (n : ℝ) ≤ R * T * n := by gcongr
  linarith

/-- **Too negative.** If the printed Gibbs energy `g` is below `-(Rmax Tmax n)` and the constant is at
least `Kmin` with `1 ≤ Kmin * 2.7182818283 ^ n`, no temperature up to `Tmax` gives `g = R T ln K`. -/
theorem no_temperature_of_too_negative {Rmax Tmax Kmin g : ℝ} {n : ℕ} (hKmin : 0 < Kmin)
    (hpow : 1 ≤ Kmin * (2.7182818283 : ℝ) ^ n) (hg : g < -(Rmax * Tmax * n)) (hTmax : 0 ≤ Tmax) :
    ¬ ∃ R T K : ℝ, 0 ≤ R ∧ R ≤ Rmax ∧ 0 ≤ T ∧ T ≤ Tmax ∧ Kmin ≤ K ∧ g = R * T * log K := by
  rintro ⟨R, T, K, hR, hRm, hT0, hT, hK, rfl⟩
  have hK0 : 0 < K := hKmin.trans_le hK
  have hlog : -(n : ℝ) ≤ log K := by
    refine le_log_of_pow hK0 (by norm_num) exp_one_gt_d9.le ?_
    exact hpow.trans (by gcongr)
  have h1 := gibbs_ge (n := n) hR hT0 hT hlog
  have h2 : R * Tmax * (n : ℝ) ≤ Rmax * Tmax * n := by gcongr
  linarith

/-- **Too small.** If the printed Gibbs energy `g` is above `-(Rmin Tmin n)` and the constant is at most
`Kmax` with `Kmax * 2.7182818286 ^ n ≤ 1`, no temperature from `Tmin` up gives `g = R T ln K`. -/
theorem no_temperature_of_too_small {Rmin Tmin Kmax g : ℝ} {n : ℕ}
    (hpow : Kmax * (2.7182818286 : ℝ) ^ n ≤ 1) (hg : -(Rmin * Tmin * n) < g) (hRmin : 0 ≤ Rmin)
    (hTmin : 0 ≤ Tmin) :
    ¬ ∃ R T K : ℝ, Rmin ≤ R ∧ Tmin ≤ T ∧ 0 < K ∧ K ≤ Kmax ∧ g = R * T * log K := by
  rintro ⟨R, T, K, hR, hT, hK0, hK, rfl⟩
  have hlog : log K ≤ -(n : ℝ) := by
    refine log_le_of_pow hK0 exp_one_lt_d9.le ?_
    exact le_trans (by gcongr) hpow
  have h1 := gibbs_le (n := n) (hRmin.trans hR) hTmin hT hlog
  have h2 : Rmin * Tmin * (n : ℝ) ≤ R * Tmin * n := by gcongr
  linarith

end BioCore.Laws.BindingConstant
