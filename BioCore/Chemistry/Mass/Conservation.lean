module

public import BioCore.Chemistry.Mass.Exact
public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import Mathlib.Algebra.BigOperators.Ring.Finset
/-!

# Mass follows from composition, and balanced reactions conserve it

## i. Overview

The exact mass of a composition is a function of its amounts only: it is the sum over quantities of the
table mass times the amount. Two ways of writing the same composition have the same mass under every mass
table, and a reaction that balances every element and the charge has zero net mass under every mass table.
Mass conservation is therefore not a separate premise; it is a consequence of the conservation of elements
and charge together with the statement that mass is determined by composition. (Mass defects of chemical
binding are far below the resolution of the masses used here and are outside this model.)

## ii. Key results

- `exactMass_eq_sum` : the mass as a sum over quantities.
- `exactMass_congr` : compositions with the same amounts have the same mass.
- `netMass`, `netMass_eq_sum`, `netMass_eq_zero_of_isBalanced` : a balanced reaction has zero net mass
  under every real mass table. With mass numbers as the table: the nucleon number is conserved.

-/

@[expose] public section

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
