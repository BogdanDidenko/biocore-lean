module

public import BioCore.Theory.Universe
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Ring
/-!

# Pools: a molecule in all its labelled forms (law C)

## i. Overview

A molecule whose atoms of one element are followed by a label is not one species but a family: the forms
with `0, 1, …, n` labelled atoms. In the universe of compositions (`BioCore.Theory.Universe`) the family
is a set defined by a property, `pool e l base`, and nobody enumerates its members, so none can be left
out. The convention is the one of the material layer: the row `e` counts the unlabelled atoms of the
element, the row `l` counts the labelled ones, and a labelled form has one atom less in `e` for each atom
in `l`.

Conservation sees a pool only through its totals. For a mixture with non-negative amounts on a pool these
are two numbers: the amount `n` of formula units and the label content `lam`, with `0 ≤ lam ≤ n * base e`
(`pool_box`). Every such pair occurs (`exists_pool_of_box`). So a statement about a labelled molecule can
be proved with two numbers per molecule in place of one column per labelled form.

The box holds for amounts that are present, not for net changes: a net change of a pool can have any
`n` and `lam`. The positions of the labelled atoms are not represented; a pool says nothing about which
atom goes where.

`ladder base v lo hi` is the general family `base + j • v` for whole `j` between `lo` and `hi`; a pool is
the ladder that moves one atom from `e` to `l`.

## ii. Key results

- `ladder_cone` : the totals of a non-negative mixture on a ladder are `n * base + mu * v` with
  `n * lo ≤ mu ≤ n * hi`.
- `pool_eq_ladder` : a pool is a ladder.
- `pool_box` : amount and label content of a non-negative mixture on a pool lie in the box.
- `exists_pool_of_box` : every point of the box is the amount and label content of such a mixture.

-/

@[expose] public section

namespace BioCore.Chemistry.Universe

variable {κ : Type*}

/-- The number of formula units in a mixture: the sum of its amounts. -/
noncomputable def amountOf : Mixture κ →ₗ[ℝ] ℝ :=
  Finsupp.linearCombination ℝ (fun _ : κ → ℤ => (1 : ℝ))

lemma amountOf_apply (a : Mixture κ) : amountOf a = ∑ c ∈ a.support, a c := by
  simp [amountOf, Finsupp.linearCombination_apply, Finsupp.sum]

lemma amountOf_single (c : κ → ℤ) (n : ℝ) : amountOf (Finsupp.single c n) = n := by
  simp [amountOf]

/-- The family `base + j • v` for whole numbers `j` from `lo` to `hi`. -/
def ladder (base v : κ → ℤ) (lo hi : ℤ) : Set (κ → ℤ) :=
  {c | ∃ j : ℤ, lo ≤ j ∧ j ≤ hi ∧ c = base + j • v}

/-- **The totals of a ladder.** A mixture with non-negative amounts on the ladder `base + j • v`,
`lo ≤ j ≤ hi`, has the totals `n * base + mu * v`, where `n` is its number of formula units and `mu` lies
between `n * lo` and `n * hi`. -/
theorem ladder_cone {base v : κ → ℤ} {lo hi : ℤ} {p : Mixture κ} (hp : ∀ c, 0 ≤ p c)
    (hs : ∀ c ∈ p.support, c ∈ ladder base v lo hi) :
    ∃ mu : ℝ, amountOf p * lo ≤ mu ∧ mu ≤ amountOf p * hi ∧
      ∀ k, total p k = amountOf p * base k + mu * v k := by
  classical
  choose! j hj using hs
  refine ⟨∑ c ∈ p.support, p c * (j c : ℝ), ?_, ?_, ?_⟩
  · rw [amountOf_apply, Finset.sum_mul]
    refine Finset.sum_le_sum fun c hc => mul_le_mul_of_nonneg_left ?_ (hp c)
    exact_mod_cast (hj c hc).1
  · rw [amountOf_apply, Finset.sum_mul]
    refine Finset.sum_le_sum fun c hc => mul_le_mul_of_nonneg_left ?_ (hp c)
    exact_mod_cast (hj c hc).2.1
  · intro k
    rw [total_apply, amountOf_apply, Finset.sum_mul, Finset.sum_mul, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun c hc => ?_
    have h := congrArg (fun z : ℤ => (z : ℝ)) (congrFun (hj c hc).2.2 k)
    have : (c k : ℝ) = (base k : ℝ) + (j c : ℝ) * (v k : ℝ) := by simpa using h
    rw [this]
    ring

/-- The step that turns one unlabelled atom (row `e`) into a labelled one (row `l`). -/
def labelStep [DecidableEq κ] (e l : κ) : κ → ℤ := fun k => (if k = l then 1 else 0) - (if k = e then 1 else 0)

/-- **The pool of a molecule.** All compositions that agree with `base` outside the rows `e` and `l`,
hold non-negative numbers of unlabelled and labelled atoms, and together as many of them as `base` holds
unlabelled ones. For `base l = 0` these are the forms of `base` with `0` to `base e` labelled atoms.
Meant for `e ≠ l`. Forms that differ from `base` in any other row (a second label, the charge) are other
species and are not in the pool. -/
def pool (e l : κ) (base : κ → ℤ) : Set (κ → ℤ) :=
  {c | 0 ≤ c e ∧ 0 ≤ c l ∧ c e + c l = base e ∧ ∀ k, k ≠ e → k ≠ l → c k = base k}

/-- A pool is the ladder from the unlabelled form to the fully labelled one. -/
theorem pool_eq_ladder [DecidableEq κ] {e l : κ} (hne : e ≠ l) {base : κ → ℤ} (hb : base l = 0) :
    pool e l base = ladder base (labelStep e l) 0 (base e) := by
  ext c
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨c l, h2, by omega, ?_⟩
    funext k
    by_cases hke : k = e
    · subst hke
      simp [labelStep, hne]
      omega
    · by_cases hkl : k = l
      · subst hkl
        simp [labelStep, hb, hke]
      · simp [labelStep, hke, hkl, h4 k hke hkl]
  · rintro ⟨j, hj0, hj1, rfl⟩
    refine ⟨?_, ?_, ?_, ?_⟩
    · simp [labelStep, hne]
      omega
    · simp [labelStep, hne.symm, hb]
      omega
    · simp [labelStep, hne, hne.symm, hb]
    · intro k hke hkl
      simp [labelStep, hke, hkl]

/-- **Two numbers per molecule.** A mixture with non-negative amounts on the pool of `base` has `n`
formula units, where `n = amountOf p`; it holds `n * base k` of every quantity other than the two rows of
the followed element, `n * base e` atoms of that element in both rows together, and a label content
between `0` and `n * base e`. -/
theorem pool_box [DecidableEq κ] {e l : κ} (hne : e ≠ l) {base : κ → ℤ} (hb : base l = 0)
    {p : Mixture κ} (hp : ∀ c, 0 ≤ p c) (hs : ∀ c ∈ p.support, c ∈ pool e l base) :
    (∀ k, k ≠ e → k ≠ l → total p k = amountOf p * base k) ∧
      total p e + total p l = amountOf p * base e ∧
      0 ≤ total p l ∧ total p l ≤ amountOf p * base e := by
  rw [pool_eq_ladder hne hb] at hs
  obtain ⟨mu, h0, h1, hk⟩ := ladder_cone hp hs
  have hl : total p l = mu := by
    rw [hk l]
    simp [labelStep, hne.symm, hb]
  have he : total p e = amountOf p * base e - mu := by
    rw [hk e]
    simp [labelStep, hne]
    ring
  refine ⟨fun k hke hkl => ?_, ?_, ?_, ?_⟩
  · rw [hk k]
    simp [labelStep, hke, hkl]
  · rw [hl, he]
    ring
  · rw [hl]
    simpa using h0
  · rw [hl]
    exact h1

/-- **Every point of the box occurs.** For `0 ≤ base e`, any amount `0 ≤ n` and any label content `lam`
with `0 ≤ lam ≤ n * base e` are those of a mixture with non-negative amounts on the pool of `base`: the
unlabelled form and the fully labelled form suffice. -/
theorem exists_pool_of_box [DecidableEq κ] {e l : κ} (hne : e ≠ l) {base : κ → ℤ} (hb : base l = 0)
    (hbe : 0 ≤ base e) {n lam : ℝ} (hn : 0 ≤ n) (h0 : 0 ≤ lam) (h1 : lam ≤ n * base e) :
    ∃ p : Mixture κ, (∀ c, 0 ≤ p c) ∧ (∀ c ∈ p.support, c ∈ pool e l base) ∧ amountOf p = n ∧
      total p l = lam := by
  classical
  have hmem : ∀ j : ℤ, 0 ≤ j → j ≤ base e → base + j • labelStep e l ∈ pool e l base := fun j hj0 hj1 => by
    rw [pool_eq_ladder hne hb]
    exact ⟨j, hj0, hj1, rfl⟩
  rcases hbe.eq_or_lt with hz | hpos
  · -- no atom of the element: the label content is zero
    have hlam : lam = 0 := by
      rw [← hz] at h1
      simp at h1
      linarith
    refine ⟨Finsupp.single base n, ?_, ?_, amountOf_single base n, ?_⟩
    · intro c
      rw [Finsupp.single_apply]
      split_ifs
      · exact hn
      · exact le_rfl
    · intro c hc
      have hcb : c = base := Finset.mem_singleton.1 (Finsupp.support_single_subset hc)
      rw [hcb]
      have := hmem 0 le_rfl hbe
      simpa using this
    · rw [total_single, hb, hlam]
      simp
  · have hposR : (0 : ℝ) < (base e : ℝ) := by exact_mod_cast hpos
    set top : κ → ℤ := base + base e • labelStep e l with htop
    have hx : 0 ≤ lam / (base e : ℝ) := div_nonneg h0 hposR.le
    have hy : 0 ≤ n - lam / (base e : ℝ) := by
      rw [sub_nonneg, div_le_iff₀ hposR]
      exact h1
    refine ⟨Finsupp.single base (n - lam / base e) + Finsupp.single top (lam / base e), ?_, ?_, ?_, ?_⟩
    · intro c
      rw [Finsupp.add_apply, Finsupp.single_apply, Finsupp.single_apply]
      split_ifs <;> linarith
    · intro c hc
      rcases Finset.mem_union.1 (Finsupp.support_add hc) with h | h
      · rw [Finset.mem_singleton.1 (Finsupp.support_single_subset h)]
        have := hmem 0 le_rfl hbe
        simpa using this
      · rw [Finset.mem_singleton.1 (Finsupp.support_single_subset h)]
        exact hmem (base e) hbe le_rfl
    · rw [map_add, amountOf_single, amountOf_single]
      ring
    · rw [map_add, Pi.add_apply, total_single, total_single, hb]
      have : (top l : ℝ) = (base e : ℝ) := by
        simp [htop, labelStep, hne.symm, hb]
      rw [this]
      field_simp
      ring

end BioCore.Chemistry.Universe
