module

public import BioCore.Core
public import Mathlib.Basic.Real.Basic
public import Mathlib.Algebra.Order.BigOperators.Group.List
public import Mathlib.Order.Interval.Set.Basic
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
/-!

# Exact mass of a declared composition over the real numbers

## i. Overview

A composition is the `Formula` of the data layer: pairs (quantity, amount), where a quantity is an element,
a tracked isotope or the charge. A mass table is a function `m : Qty → ℝ`; the entry for charge is minus
the electron mass, so that the mass of an ion is the mass of the ion. The exact mass of a composition is
the weighted sum.

The true masses are real numbers and are not known exactly. The library table `w` is within a stated
allowance `E q` of the true table `t` for each quantity. A printed mass is an interval `Set.Icc lo hi`.
The theorems below hold for EVERY real table within the allowance, so no verdict rests on rounding argued
in prose.

A single mass excludes nothing when the composition is unknown. A difference does: two species that share
an unknown composition fix the mass of their declared difference, because the shared part cancels.

## ii. Key results

- `exactMass`, `exactMass_append` : the mass of a composition; additivity.
- `abs_exactMass_sub_le` : under a table within the allowance, the mass is within the summed allowance.
- `exactMass_notMem_Icc` : an interval that misses the table mass by more than the allowance is missed by
  every real table within the allowance.
- `exactMass_mem_Icc_sub`, `pair_impossible` : two masses that share an unknown composition.
- `exactMass_append_exchange` : replacing `n` atoms of an element by an isotope shifts the mass by `n`
  times the mass difference.

-/

@[expose] public section

namespace BioCore.Chemistry.Mass

open BioCore

/-- Exact mass of the composition `f` under the mass table `m`. -/
def exactMass (m : Qty → ℝ) (f : Formula) : ℝ :=
  (f.map fun p => m p.1 * (p.2 : ℝ)).sum

@[simp] lemma exactMass_nil (m : Qty → ℝ) : exactMass m [] = 0 := rfl

@[simp] lemma exactMass_cons (m : Qty → ℝ) (k : Qty) (n : ℤ) (f : Formula) :
    exactMass m ((k, n) :: f) = m k * (n : ℝ) + exactMass m f := by
  simp [exactMass]

/-- The mass of a composition written in two parts is the sum of the masses of the parts. -/
lemma exactMass_append (m : Qty → ℝ) (f g : Formula) :
    exactMass m (f ++ g) = exactMass m f + exactMass m g := by
  simp [exactMass, List.map_append, List.sum_append]

/-- Summed allowance of a composition: `E q` for each atom of kind `q`, and for each unit of charge. -/
def allowance (E : Qty → ℝ) (f : Formula) : ℝ :=
  (f.map fun p => E p.1 * |(p.2 : ℝ)|).sum

/-- Under a table within the allowance of the library table, the mass of every composition is within the
summed allowance. -/
theorem abs_exactMass_sub_le {t w E : Qty → ℝ} (h : ∀ q, |t q - w q| ≤ E q) (f : Formula) :
    |exactMass t f - exactMass w f| ≤ allowance E f := by
  induction f with
  | nil => simp [allowance]
  | cons hd tl ih =>
    obtain ⟨k, n⟩ := hd
    simp only [exactMass_cons, allowance, List.map_cons, List.sum_cons] at ih ⊢
    have e : t k * (n : ℝ) + exactMass t tl - (w k * (n : ℝ) + exactMass w tl)
        = (t k - w k) * (n : ℝ) + (exactMass t tl - exactMass w tl) := by ring
    rw [e]
    have h1 : |(t k - w k) * (n : ℝ)| ≤ E k * |(n : ℝ)| := by
      rw [abs_mul]; exact mul_le_mul_of_nonneg_right (h k) (abs_nonneg _)
    exact (abs_add_le _ _).trans (add_le_add h1 ih)

/-- **Refusal for every real mass table within the allowance.** If the interval misses the table mass by
more than the allowance, the true mass is outside the interval. -/
theorem exactMass_notMem_Icc {t w E : Qty → ℝ} (h : ∀ q, |t q - w q| ≤ E q) {f : Formula}
    {lo hi : ℝ}
    (hm : hi + allowance E f < exactMass w f ∨ exactMass w f + allowance E f < lo) :
    exactMass t f ∉ Set.Icc lo hi := by
  have hb := abs_le.1 (abs_exactMass_sub_le h f)
  rintro ⟨h1, h2⟩
  rcases hm with hm | hm <;> linarith [hb.1, hb.2]

/-- **Shared unknown.** If a species has its mass in `[lo₁, hi₁]` and the species with the composition
change `δ` added has it in `[lo₂, hi₂]`, the mass of `δ` lies in the difference interval, whatever the
shared composition `base` is. -/
theorem exactMass_mem_Icc_sub {t : Qty → ℝ} {base δ : Formula} {lo₁ hi₁ lo₂ hi₂ : ℝ}
    (h₁ : exactMass t base ∈ Set.Icc lo₁ hi₁) (h₂ : exactMass t (base ++ δ) ∈ Set.Icc lo₂ hi₂) :
    exactMass t δ ∈ Set.Icc (lo₂ - hi₁) (hi₂ - lo₁) := by
  rw [exactMass_append] at h₂
  obtain ⟨a, b⟩ := h₁
  obtain ⟨c, d⟩ := h₂
  constructor <;> linarith

/-- **Two printed masses that cannot both be right.** If the difference interval misses the table mass of
the declared composition difference by more than the allowance, then for every shared composition and every
real mass table within the allowance the two intervals cannot both hold. Each value alone is not excluded;
the pair is. -/
theorem pair_impossible {t w E : Qty → ℝ} (h : ∀ q, |t q - w q| ≤ E q) {δ : Formula}
    {lo₁ hi₁ lo₂ hi₂ : ℝ}
    (hm : (hi₂ - lo₁) + allowance E δ < exactMass w δ ∨ exactMass w δ + allowance E δ < lo₂ - hi₁) :
    ∀ base : Formula,
      ¬ (exactMass t base ∈ Set.Icc lo₁ hi₁ ∧ exactMass t (base ++ δ) ∈ Set.Icc lo₂ hi₂) :=
  fun _ ⟨h₁, h₂⟩ => exactMass_notMem_Icc h hm (exactMass_mem_Icc_sub h₁ h₂)

/-- Replacing `n` atoms of the element `e` by the isotope `k` shifts the mass by `n` times the mass
difference of the two. -/
theorem exactMass_append_exchange (m : Qty → ℝ) (f : Formula) (e k : Qty) (n : ℤ) :
    exactMass m (f ++ [(e, -n), (k, n)]) = exactMass m f + (n : ℝ) * (m k - m e) := by
  rw [exactMass_append]
  simp only [exactMass_cons, exactMass_nil, Int.cast_neg]
  ring

end BioCore.Chemistry.Mass
