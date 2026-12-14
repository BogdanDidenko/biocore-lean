/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Theory.Certificate
public import Mathlib.Algebra.Order.Field.Basic
public import Mathlib.Data.Fin.Tuple.Basic
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring

/-!
# Certificates are complete for non-negative extents

`not_exists_flux_of_certificate` refutes a net effect `b` of non-negative fluxes through the columns of
`N` from one weighting `y` that gains on no column and gains on `b`. This file proves the converse over
a linearly ordered field: when no such weighting exists, the net effect is attainable. The proof is the
elimination of one variable at a time from a finite system of linear inequalities.

## i. Layout

- `Con`, `Sat`, `Cone` : a linear inequality in `n` variables, its satisfaction by a point, and the
  non-negative combinations of a list of inequalities.
- `reduce` : the system in one variable fewer obtained by eliminating variable `0`.
- `exists_sat_or_cone` : a finite system has a solution, or its non-negative combinations contain the
  inequality `0 ≤ β` with `β < 0`.
- `exists_nonneg_mulVec_eq_iff` : the matrix form used by the certificates.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

namespace Elimination

variable {R : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] {n : ℕ}

/-- The linear inequality `a ⬝ᵥ x ≤ β` in `n` variables, as the pair `(a, β)`. -/
abbrev Con (R : Type*) (n : ℕ) := (Fin n → R) × R

/-- The point `x` satisfies the inequality `c`. -/
def Sat (x : Fin n → R) (c : Con R n) : Prop := c.1 ⬝ᵥ x ≤ c.2

/-- The non-negative combinations of the inequalities in `S`. -/
inductive Cone (S : List (Con R n)) : Con R n → Prop
  | zero : Cone S (0, 0)
  | mem {c : Con R n} : c ∈ S → Cone S c
  | add {c d : Con R n} : Cone S c → Cone S d → Cone S (c.1 + d.1, c.2 + d.2)
  | smul {c : Con R n} (r : R) : 0 ≤ r → Cone S c → Cone S (r • c.1, r * c.2)

/-- A point that satisfies every inequality of `S` satisfies every non-negative combination. -/
theorem Cone.sat {S : List (Con R n)} {x : Fin n → R} (hx : ∀ c ∈ S, Sat x c) {c : Con R n}
    (h : Cone S c) : Sat x c := by
  induction h with
  | zero => simp [Sat]
  | mem hc => exact hx _ hc
  | add _ _ ih₁ ih₂ =>
    simp only [Sat, add_dotProduct] at *
    exact add_le_add ih₁ ih₂
  | smul r hr _ ih =>
    simp only [Sat, smul_dotProduct, smul_eq_mul] at *
    exact mul_le_mul_of_nonneg_left ih hr

omit [LinearOrder R] [IsStrictOrderedRing R] in
lemma dotProduct_cons (a : Fin (n + 1) → R) (x₀ : R) (x : Fin n → R) :
    a ⬝ᵥ Fin.cons x₀ x = a 0 * x₀ + Fin.tail a ⬝ᵥ x := by
  simp [dotProduct, Fin.sum_univ_succ, Fin.tail]

omit [LinearOrder R] [IsStrictOrderedRing R] in
lemma cons_zero_zero : (Fin.cons (0 : R) (0 : Fin n → R) : Fin (n + 1) → R) = 0 := by
  funext i
  refine Fin.cases ?_ (fun j => ?_) i <;> simp

omit [LinearOrder R] [IsStrictOrderedRing R] in
lemma cons_zero_add (a b : Fin n → R) :
    (Fin.cons (0 : R) (a + b) : Fin (n + 1) → R) = Fin.cons 0 a + Fin.cons 0 b := by
  funext i
  refine Fin.cases ?_ (fun j => ?_) i <;> simp

omit [LinearOrder R] [IsStrictOrderedRing R] in
lemma cons_zero_smul (r : R) (a : Fin n → R) :
    (Fin.cons (0 : R) (r • a) : Fin (n + 1) → R) = r • Fin.cons 0 a := by
  funext i
  refine Fin.cases ?_ (fun j => ?_) i <;> simp

omit [IsStrictOrderedRing R] in
/-- Finitely many lower bounds that lie below finitely many upper bounds leave room for a point. -/
lemma exists_between (Ls Us : List R) (h : ∀ l ∈ Ls, ∀ u ∈ Us, l ≤ u) :
    ∃ x, (∀ l ∈ Ls, l ≤ x) ∧ ∀ u ∈ Us, x ≤ u := by
  induction Ls with
  | nil =>
    clear h
    induction Us with
    | nil => exact ⟨0, by simp, by simp⟩
    | cons u us ih =>
      obtain ⟨x, -, hx⟩ := ih
      refine ⟨min x u, by simp, fun v hv => ?_⟩
      rcases List.mem_cons.1 hv with rfl | hv
      · exact min_le_right _ _
      · exact (min_le_left _ _).trans (hx v hv)
  | cons l ls ih =>
    obtain ⟨x, hx₁, hx₂⟩ := ih fun l' hl' u hu => h l' (List.mem_cons_of_mem _ hl') u hu
    refine ⟨max x l, fun l' hl' => ?_, fun u hu => ?_⟩
    · rcases List.mem_cons.1 hl' with rfl | hl'
      · exact le_max_right _ _
      · exact (hx₁ l' hl').trans (le_max_left _ _)
    · exact max_le (hx₂ u hu) (h l List.mem_cons_self u hu)

/-- An inequality that does not involve variable `0`, read in the remaining variables. -/
def tailCon (c : Con R (n + 1)) : Con R n := (Fin.tail c.1, c.2)

/-- The combination of `p` (positive coefficient at `0`) and `q` (negative coefficient at `0`) in which
variable `0` cancels. -/
def pairCon (p q : Con R (n + 1)) : Con R n :=
  ((-(q.1 0)) • Fin.tail p.1 + (p.1 0) • Fin.tail q.1, (-(q.1 0)) * p.2 + (p.1 0) * q.2)

/-- The system obtained from `S` by eliminating variable `0`. -/
def reduce (S : List (Con R (n + 1))) : List (Con R n) :=
  (S.filter fun c => c.1 0 = 0).map tailCon ++
    (S.filter fun c => 0 < c.1 0).flatMap fun p => (S.filter fun c => c.1 0 < 0).map fun q => pairCon p q

/-- A combination of the reduced system is a combination of the original system that does not involve
variable `0`. -/
theorem Cone.lift {S : List (Con R (n + 1))} {c : Con R n} (h : Cone (reduce S) c) :
    Cone S (Fin.cons 0 c.1, c.2) := by
  induction h with
  | zero =>
    change Cone S (Fin.cons 0 0, 0)
    rw [cons_zero_zero]
    exact Cone.zero
  | mem hc =>
    rcases List.mem_append.1 hc with h₁ | h₂
    · obtain ⟨z, hz, rfl⟩ := List.mem_map.1 h₁
      have hz' := List.mem_filter.1 hz
      have hz₀ : z.1 0 = 0 := by simpa using hz'.2
      have e : (Fin.cons 0 (Fin.tail z.1) : Fin (n + 1) → R) = z.1 := by
        rw [← hz₀]
        exact Fin.cons_self_tail z.1
      change Cone S (Fin.cons 0 (Fin.tail z.1), z.2)
      rw [e]
      exact Cone.mem hz'.1
    · obtain ⟨p, hp, hq'⟩ := List.mem_flatMap.1 h₂
      obtain ⟨q, hq, rfl⟩ := List.mem_map.1 hq'
      have hp' := List.mem_filter.1 hp
      have hq'' := List.mem_filter.1 hq
      have hp₀ : 0 < p.1 0 := by simpa using hp'.2
      have hq₀ : q.1 0 < 0 := by simpa using hq''.2
      have e : (Fin.cons 0 ((-(q.1 0)) • Fin.tail p.1 + (p.1 0) • Fin.tail q.1) : Fin (n + 1) → R) =
          (-(q.1 0)) • p.1 + (p.1 0) • q.1 := by
        funext i
        refine Fin.cases ?_ (fun j => ?_) i
        · simp only [Fin.cons_zero, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
          ring
        · simp [Fin.tail]
      change Cone S (Fin.cons 0 ((-(q.1 0)) • Fin.tail p.1 + (p.1 0) • Fin.tail q.1),
        (-(q.1 0)) * p.2 + (p.1 0) * q.2)
      rw [e]
      exact Cone.add (Cone.smul _ (neg_nonneg.2 hq₀.le) (Cone.mem hp'.1))
        (Cone.smul _ hp₀.le (Cone.mem hq''.1))
  | add _ _ ih₁ ih₂ =>
    change Cone S (Fin.cons 0 (_ + _), _ + _)
    rw [cons_zero_add]
    exact Cone.add ih₁ ih₂
  | smul r hr _ ih =>
    change Cone S (Fin.cons 0 (r • _), r * _)
    rw [cons_zero_smul]
    exact Cone.smul r hr ih

/-- **Elimination.** A finite system of linear inequalities has a solution, or its non-negative
combinations contain the inequality `0 ≤ β` for some `β < 0`. -/
theorem exists_sat_or_cone : ∀ (n : ℕ) (S : List (Con R n)),
    (∃ x : Fin n → R, ∀ c ∈ S, Sat x c) ∨ ∃ β : R, β < 0 ∧ Cone S (0, β)
  | 0, S => by
    by_cases h : ∀ c ∈ S, 0 ≤ c.2
    · exact Or.inl ⟨0, fun c hc => by simpa [Sat, dotProduct] using h c hc⟩
    · right
      push Not at h
      obtain ⟨c, hc, hlt⟩ := h
      refine ⟨c.2, hlt, ?_⟩
      have e : c = (0, c.2) := Prod.ext (Subsingleton.elim _ _) rfl
      rw [← e]
      exact Cone.mem hc
  | n + 1, S => by
    rcases exists_sat_or_cone n (reduce S) with ⟨x, hx⟩ | ⟨β, hβ, hc⟩
    · left
      have hbetween : ∀ l ∈ (S.filter fun c => c.1 0 < 0).map
            (fun q => (q.2 - Fin.tail q.1 ⬝ᵥ x) / q.1 0),
          ∀ u ∈ (S.filter fun c => 0 < c.1 0).map (fun p => (p.2 - Fin.tail p.1 ⬝ᵥ x) / p.1 0),
          l ≤ u := by
        intro l hl u hu
        obtain ⟨q, hq, rfl⟩ := List.mem_map.1 hl
        obtain ⟨p, hp, rfl⟩ := List.mem_map.1 hu
        have hq₀ : q.1 0 < 0 := by simpa using (List.mem_filter.1 hq).2
        have hp₀ : 0 < p.1 0 := by simpa using (List.mem_filter.1 hp).2
        have hs := hx (pairCon p q) (List.mem_append.2 (Or.inr (List.mem_flatMap.2
          ⟨p, hp, List.mem_map.2 ⟨q, hq, rfl⟩⟩)))
        simp only [Sat, pairCon, add_dotProduct, smul_dotProduct, smul_eq_mul] at hs
        rw [div_le_iff_of_neg hq₀, div_mul_eq_mul_div, div_le_iff₀ hp₀]
        linarith
      obtain ⟨x₀, hL, hU⟩ := exists_between _ _ hbetween
      refine ⟨Fin.cons x₀ x, fun c hc => ?_⟩
      change c.1 ⬝ᵥ Fin.cons x₀ x ≤ c.2
      rw [dotProduct_cons]
      rcases lt_trichotomy (c.1 0) 0 with hneg | hzero | hpos
      · have h₁ := hL _ (List.mem_map.2 ⟨c, List.mem_filter.2 ⟨hc, by simpa using hneg⟩, rfl⟩)
        have h₂ := (div_le_iff_of_neg hneg).1 h₁
        linarith
      · have hs := hx (tailCon c) (List.mem_append.2 (Or.inl (List.mem_map.2
          ⟨c, List.mem_filter.2 ⟨hc, by simpa using hzero⟩, rfl⟩)))
        rw [hzero, zero_mul, zero_add]
        exact hs
      · have h₁ := hU _ (List.mem_map.2 ⟨c, List.mem_filter.2 ⟨hc, by simpa using hpos⟩, rfl⟩)
        have h₂ := (le_div_iff₀ hpos).1 h₁
        linarith
    · right
      have h₂ : Cone S (Fin.cons 0 (0 : Fin n → R), β) := Cone.lift hc
      rw [cons_zero_zero] at h₂
      exact ⟨β, hβ, h₂⟩

variable {ι : Type*} [Fintype ι]

/-- The conditions `N *ᵥ v = b` and `0 ≤ v` on `v : Fin n → R` as a list of inequalities: two for each
row of `N`, one for each variable. -/
noncomputable def flowSystem (N : Matrix ι (Fin n) R) (b : ι → R) : List (Con R n) :=
  (Finset.univ.toList.flatMap fun i => [(N i, b i), (-(N i), -(b i))]) ++
    (List.finRange n).map fun j => (-(Pi.single j 1), 0)

/-- A non-negative combination of `flowSystem N b` is a weighting `y` of the rows of `N` minus a
non-negative vector. -/
lemma exists_of_cone_flowSystem {N : Matrix ι (Fin n) R} {b : ι → R} {c : Con R n}
    (h : Cone (flowSystem N b) c) :
    ∃ (y : ι → R) (μ : Fin n → R), (∀ k, 0 ≤ μ k) ∧ c.1 = y ᵥ* N - μ ∧ c.2 = y ⬝ᵥ b := by
  classical
  induction h with
  | zero => exact ⟨0, 0, fun _ => le_refl _, by simp, by simp⟩
  | mem hc =>
    rcases List.mem_append.1 hc with h₁ | h₂
    · obtain ⟨i, -, hi⟩ := List.mem_flatMap.1 h₁
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hi
      rcases hi with rfl | rfl
      · refine ⟨Pi.single i 1, 0, fun _ => le_refl _, ?_, by simp⟩
        funext k
        simp
      · refine ⟨Pi.single i (-1), 0, fun _ => le_refl _, ?_, by simp⟩
        funext k
        simp
    · obtain ⟨j, -, rfl⟩ := List.mem_map.1 h₂
      refine ⟨0, Pi.single j 1, fun k => ?_, by simp, by simp⟩
      by_cases hk : k = j
      · simp [hk]
      · simp [hk]
  | add _ _ ih₁ ih₂ =>
    obtain ⟨y₁, μ₁, h₁, e₁, f₁⟩ := ih₁
    obtain ⟨y₂, μ₂, h₂, e₂, f₂⟩ := ih₂
    refine ⟨y₁ + y₂, μ₁ + μ₂, fun k => add_nonneg (h₁ k) (h₂ k), ?_, ?_⟩
    · change _ + _ = _
      rw [e₁, e₂, add_vecMul]
      exact sub_add_sub_comm _ _ _ _
    · change _ + _ = _
      rw [f₁, f₂, add_dotProduct]
  | smul r hr _ ih =>
    obtain ⟨y, μ, h, e, f⟩ := ih
    refine ⟨r • y, r • μ, fun k => mul_nonneg hr (h k), ?_, ?_⟩
    · change r • _ = _
      rw [e, smul_vecMul, smul_sub]
    · change r * _ = _
      rw [f, smul_dotProduct, smul_eq_mul]

/-- The converse of `not_exists_flux_of_certificate` for columns indexed by `Fin n`. -/
theorem exists_nonneg_mulVec_eq_of_forall_fin (N : Matrix ι (Fin n) R) (b : ι → R)
    (h : ∀ y : ι → R, y ᵥ* N ≤ 0 → y ⬝ᵥ b ≤ 0) : ∃ v : Fin n → R, 0 ≤ v ∧ N *ᵥ v = b := by
  rcases exists_sat_or_cone n (flowSystem N b) with ⟨x, hx⟩ | ⟨β, hβ, hc⟩
  · refine ⟨x, fun j => ?_, funext fun i => le_antisymm ?_ ?_⟩
    · have h₁ := hx (-(Pi.single j 1), 0)
        (List.mem_append.2 (Or.inr (List.mem_map.2 ⟨j, List.mem_finRange j, rfl⟩)))
      simpa [Sat] using h₁
    · exact hx (N i, b i) (List.mem_append.2 (Or.inl (List.mem_flatMap.2
        ⟨i, Finset.mem_toList.2 (Finset.mem_univ i), by simp⟩)))
    · have h₁ := hx (-(N i), -(b i)) (List.mem_append.2 (Or.inl (List.mem_flatMap.2
        ⟨i, Finset.mem_toList.2 (Finset.mem_univ i), by simp⟩)))
      simp only [Sat, neg_dotProduct, neg_le_neg_iff] at h₁
      exact h₁
  · exfalso
    obtain ⟨y, μ, hμ, e, f⟩ := exists_of_cone_flowSystem hc
    have hyN : y ᵥ* N = μ := sub_eq_zero.1 e.symm
    have hy : (-y) ᵥ* N ≤ 0 := by
      rw [neg_vecMul, hyN]
      exact fun k => neg_nonpos.2 (hμ k)
    have h₁ := h (-y) hy
    rw [neg_dotProduct] at h₁
    have f' : β = y ⬝ᵥ b := f
    linarith

end Elimination

section Farkas

variable {ι ρ R : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] [Fintype ι] [Fintype ρ]

/-- **Certificates are complete for non-negative extents.** Non-negative fluxes through the columns of `N`
with net effect `b` exist exactly when every weighting `y` that gains on no column does not gain on `b`. -/
theorem exists_nonneg_mulVec_eq_iff (N : Matrix ι ρ R) (b : ι → R) :
    (∃ v : ρ → R, 0 ≤ v ∧ N *ᵥ v = b) ↔ ∀ y : ι → R, y ᵥ* N ≤ 0 → y ⬝ᵥ b ≤ 0 := by
  constructor
  · rintro ⟨v, hv, rfl⟩ y hy
    exact dotProduct_mulVec_nonpos hy hv
  · intro h
    let e := Fintype.equivFin ρ
    obtain ⟨x, hx, hNx⟩ := Elimination.exists_nonneg_mulVec_eq_of_forall_fin (N.submatrix id e.symm) b
      fun y hy => h y fun k => by
        have h₁ := hy (e k)
        simpa [vecMul, dotProduct] using h₁
    refine ⟨x ∘ e, fun k => hx (e k), ?_⟩
    rw [← hNx, submatrix_mulVec_equiv]
    simp

/-- **Every impossible net effect has a certificate.** -/
theorem not_exists_flux_iff_exists_certificate (N : Matrix ι ρ R) (b : ι → R) :
    (¬ ∃ v : ρ → R, 0 ≤ v ∧ N *ᵥ v = b) ↔ ∃ y : ι → R, y ᵥ* N ≤ 0 ∧ 0 < y ⬝ᵥ b := by
  rw [exists_nonneg_mulVec_eq_iff]
  push Not
  rfl

end Farkas

end BioCore.Chemistry.Stoichiometry
