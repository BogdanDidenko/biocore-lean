module

public import BioCore.Theory.Conservation
public import Mathlib.LinearAlgebra.Matrix.DotProduct
/-!

# Budgets: products observed next to an unknown remainder

## i. Overview

An experiment rarely observes the whole final state. `Observed p b` says that the products `p` are present
in the state `b` together with an unknown, non-negative remainder: by-products, intermediates and species
nobody looked for are not assumed absent. For a balance coordinate whose entries are non-negative (an
element or an isotope, not the charge), the observed products cannot hold more of it than the start did.
With free atoms available as species, this is all law C says about a partial observation.

The ring is ordered, so the statements hold over `ℚ` and `ℝ`.

## ii. Key results

- `budget_bound` : in every admissible world, observed products hold at most the starting total of each
  non-negative balance coordinate.
- `not_observed_of_budget_lt` : products that exceed the budget of one coordinate are impossible, whatever
  else is formed.
- `budget_bound_of_ratio` : in every admissible world, non-negative observed products whose species each
  hold at most `m` units (`0 ≤ m`) of one coordinate per unit of another coordinate with non-negative
  entries hold at most `m` times the starting total of that other.
- `exists_observed_iff` : when each coordinate has a unit species, products are observable at the end of
  some chain exactly when they fit the budget of every coordinate.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix Relation

variable {κ ι R : Type*} [CommRing R] [PartialOrder R] [IsOrderedRing R] [Fintype ι]

/-- The products `p` are present in the state `b` next to an unknown non-negative remainder. -/
def Observed (p b : ι → R) : Prop :=
  ∃ ρ : ι → R, 0 ≤ ρ ∧ b = p + ρ

lemma coordinate_le_of_observed {A : Matrix κ ι R} {k : κ} (hk : ∀ i, 0 ≤ A k i) {p b : ι → R}
    (ho : Observed p b) : (A *ᵥ p) k ≤ (A *ᵥ b) k := by
  obtain ⟨ρ, hρ, rfl⟩ := ho
  rw [mulVec_add, Pi.add_apply]
  have h : 0 ≤ (A *ᵥ ρ) k := dotProduct_nonneg_of_nonneg (v := fun i => A k i) (fun i => hk i) hρ
  exact le_add_of_nonneg_right h

/-- **Budget.** In every admissible world, the observed products hold at most the starting total of a
non-negative balance coordinate, whatever the unobserved remainder is. -/
theorem budget_bound {A : Matrix κ ι R} {r : (ι → R) → (ι → R) → Prop} (hr : IsAdmissible A r)
    {k : κ} (hk : ∀ i, 0 ≤ A k i) {a p b : ι → R} (h : ReflTransGen r a b) (ho : Observed p b) :
    (A *ᵥ p) k ≤ (A *ᵥ a) k := by
  rw [mulVec_eq_of_reflTransGen (hr.reflTransGen h)]
  exact coordinate_le_of_observed hk ho

/-- **Impossible: products over the budget of one coordinate**, in every admissible world. -/
theorem not_observed_of_budget_lt {A : Matrix κ ι R} {r : (ι → R) → (ι → R) → Prop}
    (hr : IsAdmissible A r) {k : κ} (hk : ∀ i, 0 ≤ A k i) {a p : ι → R}
    (hlt : (A *ᵥ a) k < (A *ᵥ p) k) : ¬ ∃ b, ReflTransGen r a b ∧ Observed p b := by
  rintro ⟨b, h, ho⟩
  exact (lt_of_lt_of_le hlt (budget_bound hr hk h ho)).false

/-- **A budget through a ratio.** In every admissible world, let the observed products `p` be non-negative
and let each species present in them hold at most `m` units of the coordinate `l` per unit of the
coordinate `c` (`A l i ≤ m * A c i` whenever `p i ≠ 0`), with `0 ≤ m` and the row `c` non-negative. Then
the products hold at most `m` times the starting total of `c`, whatever the unobserved remainder is. The
row `l` may have entries of either sign. -/
theorem budget_bound_of_ratio {A : Matrix κ ι R} {r : (ι → R) → (ι → R) → Prop}
    (hr : IsAdmissible A r) {c l : κ} (hc : ∀ i, 0 ≤ A c i) {m : R} (hm : 0 ≤ m)
    {a p b : ι → R} (h : ReflTransGen r a b) (ho : Observed p b) (hp : 0 ≤ p)
    (hratio : ∀ i, p i ≠ 0 → A l i ≤ m * A c i) :
    (A *ᵥ p) l ≤ m * (A *ᵥ a) c := by
  have h1 : (A *ᵥ p) l ≤ m * (A *ᵥ p) c := by
    simp only [mulVec, dotProduct, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    by_cases hi : p i = 0
    · simp [hi]
    · calc A l i * p i ≤ (m * A c i) * p i := mul_le_mul_of_nonneg_right (hratio i hi) (hp i)
        _ = m * (A c i * p i) := mul_assoc _ _ _
  exact h1.trans (mul_le_mul_of_nonneg_left (budget_bound hr hc h ho) hm)

/-- **Budgets are all that law C says about a partial observation.** If every coordinate has a unit
species (a free atom: one unit of that coordinate and nothing else), the products `p` are observable at the
end of some chain exactly when they fit the budget of every coordinate. -/
theorem exists_observed_iff [Fintype κ] [DecidableEq κ] [DecidableEq ι] {A : Matrix κ ι R}
    (hA : ∀ k i, 0 ≤ A k i) (atom : κ → ι)
    (hatom : ∀ k k', A k' (atom k) = if k' = k then 1 else 0) (a p : ι → R) :
    (∃ b, ReflTransGen (ChemStep A) a b ∧ Observed p b) ↔ ∀ k, (A *ᵥ p) k ≤ (A *ᵥ a) k := by
  constructor
  · rintro ⟨b, h, ho⟩ k
    exact budget_bound (r := ChemStep A) (fun _ _ h => h) (hA k) h ho
  · intro h
    let d : κ → R := fun k => (A *ᵥ a) k - (A *ᵥ p) k
    have hd : ∀ k, 0 ≤ d k := fun k => sub_nonneg.2 (h k)
    let ρ : ι → R := ∑ k, d k • Pi.single (atom k) (1 : R)
    have hρ : 0 ≤ ρ := by
      intro i
      simp only [ρ, Pi.zero_apply, Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
      refine Finset.sum_nonneg fun k _ => mul_nonneg (hd k) ?_
      by_cases hi : i = atom k
      · subst hi; simp
      · simp [Pi.single_eq_of_ne hi]
    have hAρ : A *ᵥ ρ = d := by
      funext k'
      simp only [ρ, mulVec_sum, mulVec_smul, mulVec_single_one, Finset.sum_apply, Pi.smul_apply,
        smul_eq_mul, Matrix.col_apply, hatom]
      simp
    refine ⟨p + ρ, ?_, ρ, hρ, rfl⟩
    rw [reflTransGen_chemStep_iff, mulVec_add, hAρ]
    funext k
    simp [d]

end BioCore.Chemistry.Stoichiometry
