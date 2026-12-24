module

public import BioCore.Data.Core
public import Mathlib.Basic.Real.Basic
public import Mathlib.Algebra.Order.BigOperators.Group.List
public import Mathlib.Order.Interval.Set.Basic
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import Mathlib.Algebra.BigOperators.Ring.Finset
public import Mathlib.Algebra.Order.BigOperators.Group.Finset
/-!

# Exact mass of a declared composition over the real numbers

## i. Overview

A composition is the `Formula` of the data layer: pairs (quantity, amount), where a quantity is an element,
a tracked isotope or the charge. A mass table is a function `m : Qty → ℝ`; the entry for charge is minus
the electron mass, so that the mass of an ion is the mass of the ion. The exact mass of a composition is
the weighted sum.

The true masses are real numbers and are not known exactly. The reference table `w` is within a stated
allowance `E q` of the true table `t` for each quantity. A printed mass is an interval `Set.Icc lo hi`.
The theorems below hold for EVERY real table within the allowance, so no verdict rests on rounding argued
in prose.

Mass is a function of the amounts only, so a reaction that balances every element and the charge has zero
net mass under every mass table: mass conservation is a consequence, not a separate premise. (Mass defects
of chemical binding are far below the resolution of the masses used here and are outside this model.)

A single mass excludes nothing when the composition is free. A difference does: two species that share an
unknown composition fix the mass of their declared difference, because the shared part cancels. A bound
does too: an unknown composition change that touches only listed quantities within integer bounds has a
mass between two computed values.

## ii. Key results

- `exactMass`, `exactMass_append` : the mass of a composition; additivity.
- `abs_exactMass_sub_le` : under a table within the allowance, the mass is within the summed allowance.
- `exactMass_notMem_Icc` : an interval that misses the table mass by more than the allowance is missed by
  every real table within the allowance.
- `exactMass_mem_Icc_sub`, `pair_impossible` : two masses that share an unknown composition.
- `exactMass_append_exchange` : replacing `n` atoms of an element by an isotope shifts the mass by `n`
  times the mass difference.
- `exactMass_eq_sum`, `exactMass_congr` : the mass as a sum over quantities; compositions with the same
  amounts have the same mass.
- `netMass`, `netMass_eq_zero_of_isBalanced` : a balanced reaction has zero net mass under every real mass
  table. With mass numbers as the table: the nucleon number is conserved.
- `exactMass_mem_Icc_of_bounds`, `add_exactMass_notMem_Icc_of_bounds` : the mass range of every composition
  change within declared bounds; an interval outside that range is reached by none.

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

/-- Under a table within the allowance of the reference table, the mass of every composition is within the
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

/-! ## Mass follows from composition, and balanced reactions conserve it -/

namespace BioCore.Chemistry.Mass

open BioCore

/-- The mass as a sum over quantities, for any finite set that contains the quantities named. -/
lemma exactMass_eq_sum (m : Qty → ℝ) (f : Formula) (s : Finset Qty) (h : ∀ p ∈ f, p.1 ∈ s) :
    exactMass m f = ∑ q ∈ s, m q * (amount f q : ℝ) := by
  induction f with
  | nil => simp [amount]
  | cons hd tl ih =>
    obtain ⟨k, n⟩ := hd
    have hk : k ∈ s := h (k, n) (by simp)
    rw [exactMass_cons, ih (fun p hp => h p (by simp [hp]))]
    simp only [amount, Int.cast_add, mul_add, Finset.sum_add_distrib]
    congr 1
    simp [Finset.sum_ite_eq, hk]

/-- Compositions with the same amount of every quantity have the same mass under every mass table. -/
theorem exactMass_congr (m : Qty → ℝ) {f g : Formula} (h : ∀ q, amount f q = amount g q) :
    exactMass m f = exactMass m g := by
  classical
  have hf : ∀ p ∈ f, p.1 ∈ (fkeys f ++ fkeys g).toFinset := fun p hp => by
    simp only [List.mem_toFinset, List.mem_append, fkeys, List.mem_map]; exact Or.inl ⟨p, hp, rfl⟩
  have hg : ∀ p ∈ g, p.1 ∈ (fkeys f ++ fkeys g).toFinset := fun p hp => by
    simp only [List.mem_toFinset, List.mem_append, fkeys, List.mem_map]; exact Or.inr ⟨p, hp, rfl⟩
  rw [exactMass_eq_sum m f _ hf, exactMass_eq_sum m g _ hg]
  exact Finset.sum_congr rfl fun q _ => by rw [h q]

/-- Net mass of a formal sum of species: coefficient times mass, summed. -/
def netMass (m : Qty → ℝ) (r : FSum) : ℝ :=
  (r.map fun x => (x.1 : ℝ) * exactMass m x.2.formula).sum

lemma netMass_eq_sum (m : Qty → ℝ) (r : FSum) (s : Finset Qty) (h : ∀ q ∈ keys r, q ∈ s) :
    netMass m r = ∑ q ∈ s, m q * (net r q : ℝ) := by
  induction r with
  | nil => simp [netMass, net]
  | cons hd tl ih =>
    obtain ⟨c, sp⟩ := hd
    have h1 : ∀ p ∈ sp.formula, p.1 ∈ s := fun p hp =>
      h p.1 (by simp only [keys, List.mem_append, fkeys, List.mem_map]; exact Or.inl ⟨p, hp, rfl⟩)
    have h2 : ∀ q ∈ keys tl, q ∈ s := fun q hq =>
      h q (by simp only [keys, List.mem_append]; exact Or.inr hq)
    have e : netMass m ((c, sp) :: tl) = (c : ℝ) * exactMass m sp.formula + netMass m tl := by
      simp [netMass]
    rw [e, ih h2, exactMass_eq_sum m sp.formula s h1, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun q _ => ?_
    simp only [net, Int.cast_add, Int.cast_mul]
    ring

/-- **A balanced reaction has zero net mass under every real mass table.** -/
theorem netMass_eq_zero_of_isBalanced (m : Qty → ℝ) {r : FSum} (h : FSum.IsBalanced r) :
    netMass m r = 0 := by
  classical
  rw [netMass_eq_sum m r (keys r).toFinset (fun q hq => List.mem_toFinset.2 hq)]
  exact Finset.sum_eq_zero fun q _ => by rw [h q]; simp

end BioCore.Chemistry.Mass

/-! ## An unknown composition change within declared bounds -/

namespace BioCore.Chemistry.Mass

open BioCore

/-- The mass as a sum over any finite set outside which the amounts vanish. -/
lemma exactMass_eq_sum_of_amount_eq_zero (m : Qty → ℝ) (δ : Formula) (s : Finset Qty)
    (hout : ∀ q, q ∉ s → amount δ q = 0) : exactMass m δ = ∑ q ∈ s, m q * (amount δ q : ℝ) := by
  classical
  rw [exactMass_eq_sum m δ (s ∪ (fkeys δ).toFinset) (fun p hp => by
    simp only [Finset.mem_union, List.mem_toFinset, fkeys, List.mem_map]; exact Or.inr ⟨p, hp, rfl⟩)]
  symm
  refine Finset.sum_subset Finset.subset_union_left (fun q _ hq => ?_)
  rw [hout q hq]; simp

/-- **Mass range of every composition change within the bounds.** -/
theorem exactMass_mem_Icc_of_bounds {m : Qty → ℝ} {s : Finset Qty} {lo hi : Qty → ℤ}
    (hm : ∀ q ∈ s, 0 ≤ m q) {δ : Formula} (hout : ∀ q, q ∉ s → amount δ q = 0)
    (hin : ∀ q ∈ s, lo q ≤ amount δ q ∧ amount δ q ≤ hi q) :
    exactMass m δ ∈ Set.Icc (∑ q ∈ s, m q * (lo q : ℝ)) (∑ q ∈ s, m q * (hi q : ℝ)) := by
  rw [exactMass_eq_sum_of_amount_eq_zero m δ s hout]
  constructor
  · exact Finset.sum_le_sum fun q hq =>
      mul_le_mul_of_nonneg_left (by exact_mod_cast (hin q hq).1) (hm q hq)
  · exact Finset.sum_le_sum fun q hq =>
      mul_le_mul_of_nonneg_left (by exact_mod_cast (hin q hq).2) (hm q hq)

/-- **Refusal form.** An interval outside the range is reached from `base` by no composition change
within the bounds. -/
theorem add_exactMass_notMem_Icc_of_bounds {m : Qty → ℝ} {s : Finset Qty} {lo hi : Qty → ℤ}
    (hm : ∀ q ∈ s, 0 ≤ m q) {base a b : ℝ}
    (hmiss : b < base + ∑ q ∈ s, m q * (lo q : ℝ) ∨ base + ∑ q ∈ s, m q * (hi q : ℝ) < a)
    {δ : Formula} (hout : ∀ q, q ∉ s → amount δ q = 0)
    (hin : ∀ q ∈ s, lo q ≤ amount δ q ∧ amount δ q ≤ hi q) :
    base + exactMass m δ ∉ Set.Icc a b := by
  obtain ⟨h1, h2⟩ := exactMass_mem_Icc_of_bounds hm hout hin
  rintro ⟨h3, h4⟩
  rcases hmiss with h | h <;> linarith

end BioCore.Chemistry.Mass
