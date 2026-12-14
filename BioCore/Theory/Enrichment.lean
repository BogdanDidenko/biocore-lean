module

public import BioCore.Theory.Conservation
public import Mathlib.Algebra.Order.BigOperators.Ring.Finset
public import Mathlib.Tactic.Linarith
/-!

# Enrichment cannot fall, or rise, in every species at once

## i. Overview

A label (a heavy isotope) is a balance coordinate of its own, next to the coordinate of the unlabelled
atoms of the same element. Both are conserved along every chain. The label fraction of a mixture is the
labelled atoms over all atoms of the element.

"The product is at most as enriched as the input" is not an absolute statement: isotope fractionation
makes single products richer or poorer. What conservation does give is a statement about the whole final
state: its label fraction is the label fraction of the start, so the species present at the end cannot all
be poorer than the start, and cannot all be richer. Some species is at least as enriched as the starting
mixture and some species is at most as enriched. This holds in every admissible world, for real amounts,
whatever the reactions are.

## ii. Key results

- `exists_mul_le_of_sum_eq` : the averaging step, for sums with non-negative weights.
- `exists_enrichment_ge_of_reflTransGen` : some species of the final state is at least as enriched as the
  starting mixture.
- `exists_enrichment_le_of_reflTransGen` : some species is at most as enriched.
- `not_forall_enrichment_lt_of_reflTransGen` : impossibility form.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix Relation

variable {κ ι R : Type*} [Fintype ι] [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]

/-- **Averaging.** If the weighted sum of `l` is `f` times the weighted sum of `e`, with `0 ≤ l ≤ e`,
non-negative weights `b` and a positive weighted sum of `e`, then some index with positive weight and
positive `e` has `f * e i ≤ l i`. -/
theorem exists_mul_le_of_sum_eq {l e b : ι → R} (hl : ∀ i, 0 ≤ l i) (hle : ∀ i, l i ≤ e i)
    (hb : 0 ≤ b) (hpos : 0 < ∑ i, e i * b i) (f : R) (hf : ∑ i, l i * b i = f * ∑ i, e i * b i) :
    ∃ i, 0 < b i ∧ 0 < e i ∧ f * e i ≤ l i := by
  by_contra hcon
  have hlt : ∀ i, 0 < b i → 0 < e i → l i < f * e i := fun i h1 h2 =>
    lt_of_not_ge fun h3 => hcon ⟨i, h1, h2, h3⟩
  have he0 : ∀ i, 0 ≤ e i := fun i => (hl i).trans (hle i)
  have hb' : ∀ i, (0 : R) ≤ b i := fun i => hb i
  -- every term is bounded
  have hterm : ∀ i ∈ Finset.univ, l i * b i ≤ f * (e i * b i) := by
    intro i _
    rcases (hb' i).eq_or_lt with h0 | hbi
    · rw [← h0]; simp
    · rcases (he0 i).eq_or_lt with h0 | hei
      · have hl0 : l i = 0 := le_antisymm (h0 ▸ hle i) (hl i)
        rw [← h0, hl0]; simp
      · have := mul_le_mul_of_nonneg_right (hlt i hbi hei).le hbi.le
        rwa [mul_assoc] at this
  -- one term is strictly smaller
  obtain ⟨i, hi⟩ : ∃ i, 0 < e i * b i := by
    by_contra hall
    exact absurd hpos (not_lt.2 (Finset.sum_nonpos fun i _ => not_lt.1 fun h => hall ⟨i, h⟩))
  have hbi : 0 < b i := by
    rcases (hb' i).eq_or_lt with h0 | h
    · rw [← h0, mul_zero] at hi; exact absurd hi (lt_irrefl _)
    · exact h
  have hei : 0 < e i := by
    rcases (he0 i).eq_or_lt with h0 | h
    · rw [← h0, zero_mul] at hi; exact absurd hi (lt_irrefl _)
    · exact h
  have hstrict : l i * b i < f * (e i * b i) := by
    have := mul_lt_mul_of_pos_right (hlt i hbi hei) hbi
    rwa [mul_assoc] at this
  have hsum := Finset.sum_lt_sum hterm ⟨i, Finset.mem_univ i, hstrict⟩
  rw [← Finset.mul_sum, hf] at hsum
  exact lt_irrefl _ hsum

/-- **Some species of the final state is at least as enriched as the starting mixture**, in every
admissible world. `kl` is the coordinate of the label, `ke` the coordinate of the unlabelled atoms of the
same element, `f` the label fraction of the start. -/
theorem exists_enrichment_ge_of_reflTransGen {A : Matrix κ ι R} {r : (ι → R) → (ι → R) → Prop}
    (hr : IsAdmissible A r) {a b : ι → R} (h : ReflTransGen r a b) (kl ke : κ)
    (hl : ∀ i, 0 ≤ A kl i) (he : ∀ i, 0 ≤ A ke i) (hb : 0 ≤ b)
    (hpos : 0 < (A *ᵥ b) kl + (A *ᵥ b) ke) (f : R)
    (hf : (A *ᵥ a) kl = f * ((A *ᵥ a) kl + (A *ᵥ a) ke)) :
    ∃ i, 0 < b i ∧ 0 < A kl i + A ke i ∧ f * (A kl i + A ke i) ≤ A kl i := by
  have hc := mulVec_eq_of_reflTransGen (hr.reflTransGen h)
  rw [congrFun hc kl, congrFun hc ke] at hf
  have hsum : (A *ᵥ b) kl + (A *ᵥ b) ke = ∑ i, (A kl i + A ke i) * b i := by
    simp only [mulVec, dotProduct, ← Finset.sum_add_distrib, add_mul]
  rw [hsum] at hpos hf
  exact exists_mul_le_of_sum_eq (l := fun i => A kl i) (e := fun i => A kl i + A ke i) hl
    (fun i => le_add_of_nonneg_right (he i)) hb hpos f hf

/-- **Some species of the final state is at most as enriched as the starting mixture**, in every
admissible world. -/
theorem exists_enrichment_le_of_reflTransGen {A : Matrix κ ι R} {r : (ι → R) → (ι → R) → Prop}
    (hr : IsAdmissible A r) {a b : ι → R} (h : ReflTransGen r a b) (kl ke : κ)
    (hl : ∀ i, 0 ≤ A kl i) (he : ∀ i, 0 ≤ A ke i) (hb : 0 ≤ b)
    (hpos : 0 < (A *ᵥ b) kl + (A *ᵥ b) ke) (f : R)
    (hf : (A *ᵥ a) kl = f * ((A *ᵥ a) kl + (A *ᵥ a) ke)) :
    ∃ i, 0 < b i ∧ 0 < A kl i + A ke i ∧ A kl i ≤ f * (A kl i + A ke i) := by
  -- the unlabelled atoms are a label with fraction `1 - f`
  have hf' : (A *ᵥ a) ke = (1 - f) * ((A *ᵥ a) ke + (A *ᵥ a) kl) := by linarith
  obtain ⟨i, h1, h2, h3⟩ := exists_enrichment_ge_of_reflTransGen hr h ke kl he hl hb
    (by rw [add_comm]; exact hpos) (1 - f) hf'
  exact ⟨i, h1, by rw [add_comm]; exact h2, by linarith⟩

/-- **Impossible: every species present at the end is poorer in the label than the starting mixture.** -/
theorem not_forall_enrichment_lt_of_reflTransGen {A : Matrix κ ι R} {r : (ι → R) → (ι → R) → Prop}
    (hr : IsAdmissible A r) {a b : ι → R} (h : ReflTransGen r a b) (kl ke : κ)
    (hl : ∀ i, 0 ≤ A kl i) (he : ∀ i, 0 ≤ A ke i) (hb : 0 ≤ b)
    (hpos : 0 < (A *ᵥ b) kl + (A *ᵥ b) ke) (f : R)
    (hf : (A *ᵥ a) kl = f * ((A *ᵥ a) kl + (A *ᵥ a) ke)) :
    ¬ ∀ i, 0 < b i → 0 < A kl i + A ke i → A kl i < f * (A kl i + A ke i) := by
  intro hall
  obtain ⟨i, h1, h2, h3⟩ := exists_enrichment_ge_of_reflTransGen hr h kl ke hl he hb hpos f hf
  exact absurd (hall i h1 h2) (not_lt.2 h3)

end BioCore.Chemistry.Stoichiometry
