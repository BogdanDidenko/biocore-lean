module

public import BioCore.Data.Measure
public import BioCore.Chemistry.Mass.Exact
/-!

# Bridge: kernel-checked integer mass checks and the real statements

## i. Overview

The data layer holds the mass table in whole nano-u and decides `Nano.Misses w E f I` by kernel
computation: the printed interval `I` misses the table mass of `f` by more than the allowance (`E q` is in
half nano-u per atom). Here that integer fact is carried to the real numbers: for every real mass table
within half of `E q` nano-u of the library table, the mass lies outside the interval. All masses on this
page are in nano-u.

## ii. Key results

- `exactMass_intCast`, `allowance_intCast` : the integer sums cast to the real ones.
- `exactMass_notMem_Icc_of_misses` : a kernel-checked miss is a refusal over `ℝ`.
- `pair_impossible_of_misses` : a kernel-checked miss of a difference refutes the pair over `ℝ`, for every
  shared composition.
- `Refuted`, `PairRefuted`, `refuted_of_misses`, `pairRefuted_of_misses` : the same as predicates on the
  integer data, for statements generated from tables.

-/

@[expose] public section

namespace BioCore.Bridge

open BioCore BioCore.Chemistry.Mass

theorem exactMass_intCast (w : Qty → ℤ) (f : Formula) :
    exactMass (fun q => (w q : ℝ)) f = (weightedSum w f : ℝ) := by
  induction f with
  | nil => simp [weightedSum]
  | cons h t ih =>
    obtain ⟨k, n⟩ := h
    simp only [exactMass_cons, weightedSum]
    rw [ih]; push_cast; ring

theorem allowance_intCast (E : Qty → ℤ) (f : Formula) :
    (Nano.allowance E f : ℝ) = 2 * allowance (fun q => (E q : ℝ) / 2) f := by
  induction f with
  | nil => simp [Nano.allowance, allowance]
  | cons hd tl ih =>
    obtain ⟨k, n⟩ := hd
    simp only [Nano.allowance, allowance, List.map_cons, List.sum_cons] at ih ⊢
    rw [Int.natCast_natAbs]
    push_cast
    rw [ih]; ring

/-- The integer miss, restated over the real numbers. -/
lemma misses_real {w E : Qty → ℤ} {f : Formula} {lo hi : ℤ} (hm : Nano.Misses w E f ⟨lo, hi⟩) :
    (hi : ℝ) + allowance (fun q => (E q : ℝ) / 2) f < exactMass (fun q => (w q : ℝ)) f ∨
      exactMass (fun q => (w q : ℝ)) f + allowance (fun q => (E q : ℝ) / 2) f < (lo : ℝ) := by
  have hc := allowance_intCast E f
  rw [exactMass_intCast]
  rcases hm with h | h
  · left
    have h' : ((2 * hi + Nano.allowance E f : ℤ) : ℝ) < ((2 * weightedSum w f : ℤ) : ℝ) := by
      exact_mod_cast h
    push_cast at h'; linarith
  · right
    have h' : ((2 * weightedSum w f + Nano.allowance E f : ℤ) : ℝ) < ((2 * lo : ℤ) : ℝ) := by
      exact_mod_cast h
    push_cast at h'; linarith

/-- **A kernel-checked miss is a refusal over the real numbers.** For every real mass table within half
the allowance of the library table, the mass is outside the printed interval. -/
theorem exactMass_notMem_Icc_of_misses {w E : Qty → ℤ} {f : Formula} {I : Nano.Interval}
    (hm : Nano.Misses w E f I) (t : Qty → ℝ) (ht : ∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) :
    exactMass t f ∉ Set.Icc (I.lo : ℝ) (I.hi : ℝ) :=
  exactMass_notMem_Icc ht (misses_real hm)

/-- **A kernel-checked miss of a difference refutes the pair over the real numbers.** -/
theorem pair_impossible_of_misses {w E : Qty → ℤ} {δ : Formula} {I₁ I₂ : Nano.Interval}
    (hm : Nano.Misses w E δ ⟨I₂.lo - I₁.hi, I₂.hi - I₁.lo⟩) (t : Qty → ℝ)
    (ht : ∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) :
    ∀ base : Formula, ¬ (exactMass t base ∈ Set.Icc (I₁.lo : ℝ) (I₁.hi : ℝ) ∧
      exactMass t (base ++ δ) ∈ Set.Icc (I₂.lo : ℝ) (I₂.hi : ℝ)) := by
  have h := misses_real hm
  push_cast at h
  exact pair_impossible ht h

/-- **Refuted**: for every real mass table within half of `E q` nano-u of the table `w`, the mass of `f` is
outside the printed interval. -/
def Refuted (w E : Qty → ℤ) (f : Formula) (I : Nano.Interval) : Prop :=
  ∀ t : Qty → ℝ, (∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) →
    exactMass t f ∉ Set.Icc (I.lo : ℝ) (I.hi : ℝ)

theorem refuted_of_misses {w E : Qty → ℤ} {f : Formula} {I : Nano.Interval}
    (hm : Nano.Misses w E f I) : Refuted w E f I :=
  fun t ht => exactMass_notMem_Icc_of_misses hm t ht

/-- **Refuted as a pair**: for every real mass table within the allowance and every shared composition
`base`, the two printed intervals cannot both hold for `base` and `base ++ δ`. -/
def PairRefuted (w E : Qty → ℤ) (δ : Formula) (I₁ I₂ : Nano.Interval) : Prop :=
  ∀ t : Qty → ℝ, (∀ q, |t q - (w q : ℝ)| ≤ (E q : ℝ) / 2) → ∀ base : Formula,
    ¬ (exactMass t base ∈ Set.Icc (I₁.lo : ℝ) (I₁.hi : ℝ) ∧
      exactMass t (base ++ δ) ∈ Set.Icc (I₂.lo : ℝ) (I₂.hi : ℝ))

theorem pairRefuted_of_misses {w E : Qty → ℤ} {δ : Formula} {I₁ I₂ : Nano.Interval}
    (hm : Nano.Misses w E δ ⟨I₂.lo - I₁.hi, I₂.hi - I₁.lo⟩) : PairRefuted w E δ I₁ I₂ :=
  fun t ht => pair_impossible_of_misses hm t ht

end BioCore.Bridge
