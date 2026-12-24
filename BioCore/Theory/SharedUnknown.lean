module

public import BioCore.Theory.ExactMass
public import Mathlib.Algebra.Order.BigOperators.Group.Finset
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Tactic.NormNum
public import Mathlib.Tactic.FinCases
public import Mathlib.Tactic.Linarith
/-!

# Many observations that share one unknown composition

## i. Overview

`pair_impossible` treats two masses that share an unknown composition. Here any number of observed masses
share one unknown composition `base`: observation `i` is the mass of `base ++ δ i`, where the composition
change `δ i` is declared, and it is known to lie in `[lo i, hi i]`. For integer weights `c` that sum to
zero the unknown cancels in the combination `∑ c i * (mass of observation i)`, which is then the same
combination of the masses of the declared changes. Interval arithmetic gives its range, and a miss of that
range by more than the summed allowance refutes the observations together, for every shared composition
and every real mass table within the allowance. Each observation alone is not excluded.

## ii. Key results

- `sum_mul_exactMass_mem_Icc` : the range of a zero-sum combination of the declared changes.
- `abs_sum_mul_exactMass_sub_le` : the error of such a combination under a table within the allowance.
- `not_forall_mem_Icc_of_combination` : the observations cannot all hold.
- `pair_impossible_of_combination` : the case of two observations is `pair_impossible`.
- `sum_mul_exactMass_mem_Icc_of_copies`, `not_forall_mem_Icc_of_copies` : two shared unknowns, a composition
  and a repeating unit, eliminated by three or more observations.
- `exists_shared_iff_pairwise` : a limit. For one shared unknown, pairs decide.
- `exists_pairwise_not_all_of_allowance` : a limit. Under a table known within an allowance and a bounded
  shared offset, pairs do not decide.

-/

@[expose] public section

namespace BioCore.Chemistry.Mass

open BioCore

variable {n : ℕ}

/-- Lower end of a combination of intervals with integer weights. -/
def comboLo (c : Fin n → ℤ) (lo hi : Fin n → ℝ) : ℝ :=
  ∑ i, if 0 ≤ c i then (c i : ℝ) * lo i else (c i : ℝ) * hi i

/-- Upper end of a combination of intervals with integer weights. -/
def comboHi (c : Fin n → ℤ) (lo hi : Fin n → ℝ) : ℝ :=
  ∑ i, if 0 ≤ c i then (c i : ℝ) * hi i else (c i : ℝ) * lo i

/-- A combination of numbers that lie in intervals lies in the combination of the intervals. -/
lemma sum_mul_mem_Icc (c : Fin n → ℤ) {x lo hi : Fin n → ℝ} (h : ∀ i, x i ∈ Set.Icc (lo i) (hi i)) :
    ∑ i, (c i : ℝ) * x i ∈ Set.Icc (comboLo c lo hi) (comboHi c lo hi) := by
  constructor
  · refine Finset.sum_le_sum fun i _ => ?_
    split_ifs with h0
    · exact mul_le_mul_of_nonneg_left (h i).1 (by exact_mod_cast h0)
    · exact mul_le_mul_of_nonpos_left (h i).2 (by exact_mod_cast (not_le.1 h0).le)
  · refine Finset.sum_le_sum fun i _ => ?_
    split_ifs with h0
    · exact mul_le_mul_of_nonneg_left (h i).2 (by exact_mod_cast h0)
    · exact mul_le_mul_of_nonpos_left (h i).1 (by exact_mod_cast (not_le.1 h0).le)

/-- With weights that sum to zero, the shared composition cancels. -/
lemma sum_mul_exactMass_append (t : Qty → ℝ) (base : Formula) (δ : Fin n → Formula) (c : Fin n → ℤ)
    (hc : ∑ i, c i = 0) :
    ∑ i, (c i : ℝ) * exactMass t (base ++ δ i) = ∑ i, (c i : ℝ) * exactMass t (δ i) := by
  have hc' : ∑ i, (c i : ℝ) = 0 := by exact_mod_cast hc
  simp only [exactMass_append, mul_add, Finset.sum_add_distrib]
  rw [← Finset.sum_mul, hc', zero_mul, zero_add]

/-- **The range of a zero-sum combination of the declared changes**, whatever the shared composition. -/
theorem sum_mul_exactMass_mem_Icc {t : Qty → ℝ} {base : Formula} {δ : Fin n → Formula}
    {lo hi : Fin n → ℝ} (c : Fin n → ℤ) (hc : ∑ i, c i = 0)
    (h : ∀ i, exactMass t (base ++ δ i) ∈ Set.Icc (lo i) (hi i)) :
    ∑ i, (c i : ℝ) * exactMass t (δ i) ∈
      Set.Icc (∑ i, if 0 ≤ c i then (c i : ℝ) * lo i else (c i : ℝ) * hi i)
              (∑ i, if 0 ≤ c i then (c i : ℝ) * hi i else (c i : ℝ) * lo i) := by
  rw [← sum_mul_exactMass_append t base δ c hc]
  exact sum_mul_mem_Icc c h

/-- Error of a combination of masses under a table within the allowance of the reference table. -/
theorem abs_sum_mul_exactMass_sub_le {t w E : Qty → ℝ} (ht : ∀ q, |t q - w q| ≤ E q)
    (δ : Fin n → Formula) (c : Fin n → ℤ) :
    |∑ i, (c i : ℝ) * exactMass t (δ i) - ∑ i, (c i : ℝ) * exactMass w (δ i)|
      ≤ ∑ i, |(c i : ℝ)| * allowance E (δ i) := by
  rw [← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ => ?_)
  rw [← mul_sub, abs_mul]
  exact mul_le_mul_of_nonneg_left (abs_exactMass_sub_le ht (δ i)) (abs_nonneg _)

/-- **Observations that cannot all be right.** If the combination of the table masses of the declared
changes misses the combined interval by more than the summed allowance, then for every shared composition
and every real mass table within the allowance the observations cannot all hold. -/
theorem not_forall_mem_Icc_of_combination {t w E : Qty → ℝ} (ht : ∀ q, |t q - w q| ≤ E q)
    {δ : Fin n → Formula} {lo hi : Fin n → ℝ} (c : Fin n → ℤ) (hc : ∑ i, c i = 0)
    (hm : (∑ i, if 0 ≤ c i then (c i : ℝ) * hi i else (c i : ℝ) * lo i)
            + ∑ i, |(c i : ℝ)| * allowance E (δ i) < ∑ i, (c i : ℝ) * exactMass w (δ i)
        ∨ ∑ i, (c i : ℝ) * exactMass w (δ i) + ∑ i, |(c i : ℝ)| * allowance E (δ i)
            < ∑ i, if 0 ≤ c i then (c i : ℝ) * lo i else (c i : ℝ) * hi i) :
    ∀ base : Formula, ¬ ∀ i, exactMass t (base ++ δ i) ∈ Set.Icc (lo i) (hi i) := by
  intro base hall
  obtain ⟨h1, h2⟩ := sum_mul_exactMass_mem_Icc c hc hall
  have hb := abs_le.1 (abs_sum_mul_exactMass_sub_le ht δ c)
  rcases hm with hm | hm <;> linarith [hb.1, hb.2]

/-- The case of two observations is `pair_impossible`: the first observation is the shared composition
itself, the second has the declared change `δ`, and the weights are `-1` and `1`. -/
theorem pair_impossible_of_combination {t w E : Qty → ℝ} (ht : ∀ q, |t q - w q| ≤ E q) {δ : Formula}
    {lo₁ hi₁ lo₂ hi₂ : ℝ}
    (hm : (hi₂ - lo₁) + allowance E δ < exactMass w δ ∨ exactMass w δ + allowance E δ < lo₂ - hi₁) :
    ∀ base : Formula,
      ¬ (exactMass t base ∈ Set.Icc lo₁ hi₁ ∧ exactMass t (base ++ δ) ∈ Set.Icc lo₂ hi₂) := by
  intro base ⟨h₁, h₂⟩
  have ha0 : allowance E [] = 0 := by simp [allowance]
  refine not_forall_mem_Icc_of_combination ht (δ := ![[], δ]) (lo := ![lo₁, lo₂]) (hi := ![hi₁, hi₂])
    ![-1, 1] (by simp) ?_ base (Fin.forall_fin_two.2 ⟨by simpa using h₁, by simpa using h₂⟩)
  simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, exactMass_nil, ha0]
  norm_num
  rcases hm with hm | hm
  · left; linarith
  · right; linarith

/-! ## Two shared unknowns: a composition and a repeating unit -/

/-- `k` copies of a composition. -/
def copies (k : ℕ) (u : Formula) : Formula := (List.replicate k u).flatten

lemma exactMass_copies (t : Qty → ℝ) (k : ℕ) (u : Formula) :
    exactMass t (copies k u) = (k : ℝ) * exactMass t u := by
  induction k with
  | zero => simp [copies]
  | succ k ih =>
    have e : copies (k + 1) u = u ++ copies k u := by simp [copies, List.replicate_succ]
    rw [e, exactMass_append, ih]; push_cast; ring

/-- With weights that sum to zero and whose weighted copy numbers sum to zero, both unknowns cancel. -/
lemma sum_mul_exactMass_append_copies (t : Qty → ℝ) (base unit : Formula) (k : Fin n → ℕ)
    (δ : Fin n → Formula) (c : Fin n → ℤ) (hc : ∑ i, c i = 0) (hk : ∑ i, c i * (k i : ℤ) = 0) :
    ∑ i, (c i : ℝ) * exactMass t (base ++ copies (k i) unit ++ δ i)
      = ∑ i, (c i : ℝ) * exactMass t (δ i) := by
  have hc' : ∑ i, (c i : ℝ) = 0 := by exact_mod_cast hc
  have hk' : ∑ i, (c i : ℝ) * (k i : ℝ) = 0 := by exact_mod_cast hk
  simp only [exactMass_append, exactMass_copies, mul_add, Finset.sum_add_distrib, ← mul_assoc]
  rw [← Finset.sum_mul, ← Finset.sum_mul, hc', hk', zero_mul, zero_mul, zero_add, zero_add]

/-- **Two unknowns eliminated by composing observations.** Observation `i` is the mass of an unknown
composition `base` with `k i` copies of an unknown unit and a declared change `δ i`. For weights with
`∑ c i = 0` and `∑ c i * k i = 0` the combination of the declared changes lies in the combined interval,
whatever `base` and `unit` are. Three observations are the least that can do this. -/
theorem sum_mul_exactMass_mem_Icc_of_copies {t : Qty → ℝ} {base unit : Formula} {k : Fin n → ℕ}
    {δ : Fin n → Formula} {lo hi : Fin n → ℝ} (c : Fin n → ℤ) (hc : ∑ i, c i = 0)
    (hk : ∑ i, c i * (k i : ℤ) = 0)
    (h : ∀ i, exactMass t (base ++ copies (k i) unit ++ δ i) ∈ Set.Icc (lo i) (hi i)) :
    ∑ i, (c i : ℝ) * exactMass t (δ i) ∈ Set.Icc (comboLo c lo hi) (comboHi c lo hi) := by
  rw [← sum_mul_exactMass_append_copies t base unit k δ c hc hk]
  exact sum_mul_mem_Icc c h

/-- **Observations of a series that cannot all be right**, for every unknown composition, every unknown
repeating unit and every real mass table within the allowance. -/
theorem not_forall_mem_Icc_of_copies {t w E : Qty → ℝ} (ht : ∀ q, |t q - w q| ≤ E q)
    {k : Fin n → ℕ} {δ : Fin n → Formula} {lo hi : Fin n → ℝ} (c : Fin n → ℤ) (hc : ∑ i, c i = 0)
    (hk : ∑ i, c i * (k i : ℤ) = 0)
    (hm : comboHi c lo hi + ∑ i, |(c i : ℝ)| * allowance E (δ i) < ∑ i, (c i : ℝ) * exactMass w (δ i)
        ∨ ∑ i, (c i : ℝ) * exactMass w (δ i) + ∑ i, |(c i : ℝ)| * allowance E (δ i) < comboLo c lo hi) :
    ∀ base unit : Formula,
      ¬ ∀ i, exactMass t (base ++ copies (k i) unit ++ δ i) ∈ Set.Icc (lo i) (hi i) := by
  intro base unit hall
  obtain ⟨h1, h2⟩ := sum_mul_exactMass_mem_Icc_of_copies c hc hk hall
  have hb := abs_le.1 (abs_sum_mul_exactMass_sub_le ht δ c)
  rcases hm with hm | hm <;> linarith [hb.1, hb.2]

/-! ## A limit: for one shared unknown, pairs decide -/

/-- **For one shared unknown, pairs decide.** Observations `M + m i ∈ [lo i, hi i]` with known shifts
`m i` and one unknown real number `M` are jointly satisfiable exactly when every two of them are. So for
one shared unknown and an exact mass table, a combination of three or more observations refutes nothing
that some pair does not already refute. The unknown is a real number here; the masses of compositions are
a discrete subset of the real numbers, so this is the statement for the relaxed problem. -/
theorem exists_shared_iff_pairwise (m lo hi : Fin n → ℝ) :
    (∃ M : ℝ, ∀ i, M + m i ∈ Set.Icc (lo i) (hi i)) ↔ ∀ i j, lo i - m i ≤ hi j - m j := by
  constructor
  · rintro ⟨M, hM⟩ i j
    have h1 := (hM i).1
    have h2 := (hM j).2
    linarith
  · intro h
    rcases isEmpty_or_nonempty (Fin n) with he | hne
    · exact ⟨0, fun i => isEmptyElim i⟩
    · obtain ⟨i0, -, hmax⟩ := Finset.exists_max_image Finset.univ (fun i => lo i - m i)
        Finset.univ_nonempty
      refine ⟨lo i0 - m i0, fun i => ⟨?_, ?_⟩⟩
      · have := hmax i (Finset.mem_univ i); linarith
      · have := h i0 i; linarith

/-- **A limit: pairs do not decide under an allowance.** Readings `o i` of ions with declared formulas
`f i`, taken in one run, share a calibration offset `c` with `|c| ≤ C`; each reading agrees with its ion
within a relative tolerance `p`, for a mass table `t` within the allowance `E` of `w`. There are three
readings such that every two hold together for some table and offset, and the three do not. Compare
`exists_shared_iff_pairwise`: with an exact table, pairs decide.

The witness is an illustration, not measured data: one quantity of library mass `1` with allowance `1/10`,
the unknown with 0, 1 and 2 units of it, readings `0`, `9/10` and `2`, offset bound `1/5`, and tolerance
`p = 0` (exact readings). The first two readings need a unit mass of `9/10`, the first and third need
`1`. -/
theorem exists_pairwise_not_all_of_allowance :
    ∃ (w E : Qty → ℝ) (f : Fin 3 → Formula) (o : Fin 3 → ℝ) (C p : ℝ), 0 ≤ C ∧ 0 ≤ p ∧
      (∀ i j : Fin 3, ∃ (t : Qty → ℝ) (c : ℝ), (∀ q, |t q - w q| ≤ E q) ∧ |c| ≤ C ∧
          |o i - (exactMass t (f i) + c)| ≤ p * o i ∧ |o j - (exactMass t (f j) + c)| ≤ p * o j) ∧
      ¬ ∃ (t : Qty → ℝ) (c : ℝ), (∀ q, |t q - w q| ≤ E q) ∧ |c| ≤ C ∧
          ∀ i, |o i - (exactMass t (f i) + c)| ≤ p * o i := by
  refine ⟨fun _ => 1, fun _ => 1 / 10, ![[], [(1, 1)], [(1, 2)]], ![0, 9 / 10, 2], 1 / 5, 0,
    by norm_num, le_rfl, ?_, ?_⟩
  · have key : ∀ (τ c : ℝ), |τ - 1| ≤ 1 / 10 → |c| ≤ 1 / 5 → ∀ i j : Fin 3,
        (![0, 9 / 10, 2] i : ℝ) = exactMass (fun _ => τ) ((![[], [(1, 1)], [(1, 2)]] : Fin 3 → Formula) i) + c →
        (![0, 9 / 10, 2] j : ℝ) = exactMass (fun _ => τ) ((![[], [(1, 1)], [(1, 2)]] : Fin 3 → Formula) j) + c →
        ∃ (t : Qty → ℝ) (c : ℝ), (∀ q, |t q - (fun _ => (1 : ℝ)) q| ≤ (fun _ => (1 / 10 : ℝ)) q) ∧ |c| ≤ 1 / 5 ∧
          |(![0, 9 / 10, 2] i : ℝ) - (exactMass t ((![[], [(1, 1)], [(1, 2)]] : Fin 3 → Formula) i) + c)|
              ≤ 0 * (![0, 9 / 10, 2] i : ℝ) ∧
          |(![0, 9 / 10, 2] j : ℝ) - (exactMass t ((![[], [(1, 1)], [(1, 2)]] : Fin 3 → Formula) j) + c)|
              ≤ 0 * (![0, 9 / 10, 2] j : ℝ) := by
      intro τ c hτ hc i j hi hj
      refine ⟨fun _ => τ, c, fun _ => hτ, hc, ?_, ?_⟩
      · rw [← hi, sub_self, abs_zero, zero_mul]
      · rw [← hj, sub_self, abs_zero, zero_mul]
    intro i j
    fin_cases i <;> fin_cases j
    · exact key 1 0 (by norm_num) (by norm_num) _ _ (by norm_num) (by norm_num)
    · exact key (9 / 10) 0 (by norm_num [abs_le]) (by norm_num) _ _ (by norm_num) (by norm_num)
    · exact key 1 0 (by norm_num) (by norm_num) _ _ (by norm_num) (by norm_num)
    · exact key (9 / 10) 0 (by norm_num [abs_le]) (by norm_num) _ _ (by norm_num) (by norm_num)
    · exact key (9 / 10) 0 (by norm_num [abs_le]) (by norm_num) _ _ (by norm_num) (by norm_num)
    · exact key (11 / 10) (-1 / 5) (by norm_num [abs_le]) (by norm_num [abs_le]) _ _ (by norm_num) (by norm_num)
    · exact key 1 0 (by norm_num) (by norm_num) _ _ (by norm_num) (by norm_num)
    · exact key (11 / 10) (-1 / 5) (by norm_num [abs_le]) (by norm_num [abs_le]) _ _ (by norm_num) (by norm_num)
    · exact key 1 0 (by norm_num) (by norm_num) _ _ (by norm_num) (by norm_num)
  · rintro ⟨t, c, -, -, h⟩
    have h0 := abs_le.1 (h 0)
    have h1 := abs_le.1 (h 1)
    have h2 := abs_le.1 (h 2)
    norm_num at h0 h1 h2
    linarith [h0.1, h0.2, h1.1, h1.2, h2.1, h2.2]
end BioCore.Chemistry.Mass
