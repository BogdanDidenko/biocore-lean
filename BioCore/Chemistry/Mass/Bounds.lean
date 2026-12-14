module

public import BioCore.Chemistry.Mass.Conservation
public import Mathlib.Algebra.Order.BigOperators.Group.Finset
/-!

# Mass of an unknown composition change within declared bounds

## i. Overview

A single mass excludes nothing when the composition is free (`BioCore.Nano.exists_formula_exactMass_eq`).
With a declared bound it does: if an unknown composition change touches only the quantities of a finite
set and its amount of each lies between two integers, its mass lies between two computed values, under
every mass table with non-negative entries on that set. Every concrete change within the bounds is
covered; none has to be listed. The bounds are a premise about composition; the theorem says nothing
about how they are obtained.

## ii. Key results

- `exactMass_eq_sum_of_amount_eq_zero` : the mass as a sum over any set outside which the amounts vanish.
- `exactMass_mem_Icc_of_bounds` : the mass range of every composition change within the bounds.
- `add_exactMass_notMem_Icc_of_bounds` : an interval outside that range is reached by no such change.

-/

@[expose] public section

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
