module

public import BioCore.Theory.Conservation
public import Mathlib.Basic.Real.Basic
public import Mathlib.LinearAlgebra.Finsupp.LinearCombination
public import Mathlib.Tactic.Linarith
/-!

# The universe of compositions: no list of species, and the boundary as a premise (law C)

## i. Overview

In the other files of this layer a world is a matrix whose columns are the species, so the species that
exist are the ones somebody wrote down. Here nobody writes them down. For conservation a species is its
composition, a function `κ → ℤ` from the conserved quantities (elements, tracked isotopes, charge) to
whole numbers. A `Mixture κ` gives a real amount to finitely many compositions. `total a k` is the amount
of the quantity `k` in the mixture `a`. Law C enters as a hypothesis `total a k = total b k` between two
mixtures: the quantity `k` is the same in both.

A list of species `S` (a set of compositions) is never part of a type here. It enters as a premise about
the boundary: `uptakeOutside S a b k` is the amount of `k` that the species outside `S` take up in net
between `a` and `b`. "No carbon leaves to species that are not listed" is
`uptakeOutside S a b carbon = 0`. The premise is weaker than "nothing outside the list changes": species
outside may change as long as their net uptake of `k` is zero.

What this does and does not secure. A statement with unrestricted mixtures ranges over every composition,
so no conclusion that depends on a list follows from conservation alone. Whether a restriction is written
in the form of `uptakeOutside`, whether the premises can hold together, and whether `S` holds every
species that matters are not checked by anything here. Two species with one composition (isomers) are one
point of this universe, which loses nothing that conservation says; nothing about direction or
equilibrium is stated on it. A composition may have negative entries (the charge row needs them), so a
statement that needs non-negative entries says so as a hypothesis.

## ii. Key results

- `total_inside_eq_neg_uptakeOutside`, `total_inside_apply_eq_neg_uptakeOutside` : what the listed species
  lose of a conserved quantity is what the species outside take up.
- `total_mapDomain` : a finite matrix world is the image of its columns; `total` is then `mulVec`.
- `of_matrix` : a statement proved for every balanced vector of a finite matrix with distinct columns
  holds for the changes of the listed species in any two mixtures, under conservation and no net uptake
  outside the list.
- `total_inside_le` : in a mixture with non-negative amounts of compositions that hold a non-negative
  amount of `k`, any set of species holds at most the conserved total of `k`. No list is involved.

-/

@[expose] public section

namespace BioCore.Chemistry.Universe

open Matrix

variable {κ : Type*}

/-- A mixture: a real amount for finitely many compositions. -/
abbrev Mixture (κ : Type*) := (κ → ℤ) →₀ ℝ

/-- The amount of each conserved quantity in a mixture: the sum of amount times composition. -/
noncomputable def total : Mixture κ →ₗ[ℝ] (κ → ℝ) :=
  Finsupp.linearCombination ℝ (fun (c : κ → ℤ) (k : κ) => (c k : ℝ))

lemma total_apply (a : Mixture κ) (k : κ) : total a k = ∑ c ∈ a.support, a c * (c k : ℝ) := by
  simp [total, Finsupp.linearCombination_apply, Finsupp.sum, Finset.sum_apply]

lemma total_single (c : κ → ℤ) (n : ℝ) (k : κ) : total (Finsupp.single c n) k = n * (c k : ℝ) := by
  simp [total]

open Classical in
/-- The part of a mixture on the compositions of `S`. -/
noncomputable def inside (S : Set (κ → ℤ)) (d : Mixture κ) : Mixture κ := d.filter (· ∈ S)

open Classical in
/-- The part of a mixture on the compositions outside `S`. -/
noncomputable def outside (S : Set (κ → ℤ)) (d : Mixture κ) : Mixture κ := d.filter (· ∉ S)

lemma inside_add_outside (S : Set (κ → ℤ)) (d : Mixture κ) : inside S d + outside S d = d := by
  classical
  exact Finsupp.filter_add_filter_not d _

lemma inside_apply_of_mem {S : Set (κ → ℤ)} (d : Mixture κ) {c : κ → ℤ} (hc : c ∈ S) :
    inside S d c = d c := by
  classical
  exact Finsupp.filter_apply_pos _ d hc

lemma inside_apply_of_notMem {S : Set (κ → ℤ)} (d : Mixture κ) {c : κ → ℤ} (hc : c ∉ S) :
    inside S d c = 0 := by
  classical
  exact Finsupp.filter_apply_neg _ d hc

lemma inside_nonneg (S : Set (κ → ℤ)) {d : Mixture κ} (hd : ∀ c, 0 ≤ d c) (c : κ → ℤ) :
    0 ≤ inside S d c := by
  by_cases hc : c ∈ S
  · rw [inside_apply_of_mem d hc]; exact hd c
  · rw [inside_apply_of_notMem d hc]

lemma mem_of_mem_support_inside {S : Set (κ → ℤ)} {d : Mixture κ} {c : κ → ℤ}
    (hc : c ∈ (inside S d).support) : c ∈ S := by
  by_contra hS
  exact (Finsupp.mem_support_iff.1 hc) (inside_apply_of_notMem d hS)

lemma mem_support_of_mem_support_inside {S : Set (κ → ℤ)} {d : Mixture κ} {c : κ → ℤ}
    (hc : c ∈ (inside S d).support) : c ∈ d.support := by
  have hS := mem_of_mem_support_inside hc
  rw [Finsupp.mem_support_iff] at hc ⊢
  rwa [inside_apply_of_mem d hS] at hc

lemma inside_add (S : Set (κ → ℤ)) (d d' : Mixture κ) :
    inside S (d + d') = inside S d + inside S d' := by
  classical
  exact Finsupp.filter_add

lemma inside_single_of_mem {S : Set (κ → ℤ)} {c : κ → ℤ} (hc : c ∈ S) (x : ℝ) :
    inside S (Finsupp.single c x) = Finsupp.single c x := by
  classical
  exact Finsupp.filter_single_of_pos _ hc

lemma inside_single_of_notMem {S : Set (κ → ℤ)} {c : κ → ℤ} (hc : c ∉ S) (x : ℝ) :
    inside S (Finsupp.single c x) = 0 := by
  classical
  exact Finsupp.filter_single_of_neg _ hc

/-- The part on a union of two sets with no common member is the sum of the two parts. -/
lemma inside_union_of_disjoint {S T : Set (κ → ℤ)} (h : ∀ c, c ∈ S → c ∉ T) (d : Mixture κ) :
    inside (S ∪ T) d = inside S d + inside T d := by
  ext c
  rw [Finsupp.add_apply]
  by_cases hS : c ∈ S
  · rw [inside_apply_of_mem d (Or.inl hS), inside_apply_of_mem d hS,
      inside_apply_of_notMem d (h c hS), add_zero]
  · by_cases hT : c ∈ T
    · rw [inside_apply_of_mem d (Or.inr hT), inside_apply_of_notMem d hS,
        inside_apply_of_mem d hT, zero_add]
    · have hU : c ∉ S ∪ T := fun h' => Or.elim h' hS hT
      rw [inside_apply_of_notMem d hU, inside_apply_of_notMem d hS,
        inside_apply_of_notMem d hT, add_zero]

lemma outside_add (S : Set (κ → ℤ)) (d d' : Mixture κ) :
    outside S (d + d') = outside S d + outside S d' := by
  classical
  exact Finsupp.filter_add

lemma outside_sub (S : Set (κ → ℤ)) (d d' : Mixture κ) :
    outside S (d - d') = outside S d - outside S d' := by
  classical
  exact Finsupp.filter_sub _ d d'

lemma outside_single_of_mem {S : Set (κ → ℤ)} {c : κ → ℤ} (hc : c ∈ S) (x : ℝ) :
    outside S (Finsupp.single c x) = 0 := by
  classical
  exact Finsupp.filter_single_of_neg _ (not_not.2 hc)

lemma outside_single_of_notMem {S : Set (κ → ℤ)} {c : κ → ℤ} (hc : c ∉ S) (x : ℝ) :
    outside S (Finsupp.single c x) = Finsupp.single c x := by
  classical
  exact Finsupp.filter_single_of_pos _ hc

/-- The totals of the part on a finite set of compositions, written out. -/
lemma total_inside_finset (S : Finset (κ → ℤ)) (d : Mixture κ) (k : κ) :
    total (inside (S : Set (κ → ℤ)) d) k = ∑ c ∈ S, d c * (c k : ℝ) := by
  classical
  rw [total_apply]
  have hsub : (inside (S : Set (κ → ℤ)) d).support ⊆ S := by
    intro c hc
    by_contra hS
    exact (Finsupp.mem_support_iff.1 hc) (inside_apply_of_notMem d (by simpa using hS))
  rw [Finset.sum_subset hsub fun c _ hc => by rw [Finsupp.notMem_support_iff.1 hc, zero_mul]]
  exact Finset.sum_congr rfl fun c hc => by rw [inside_apply_of_mem d (by simpa using hc)]

/-- **The boundary.** The amount of each conserved quantity that the species outside `S` take up in net
between the mixtures `a` and `b`. -/
noncomputable def uptakeOutside (S : Set (κ → ℤ)) (a b : Mixture κ) : κ → ℝ := total (outside S (b - a))

/-- What the listed species lose of one conserved quantity is what the species outside take up. -/
theorem total_inside_apply_eq_neg_uptakeOutside (S : Set (κ → ℤ)) {a b : Mixture κ} {k : κ}
    (h : total a k = total b k) : total (inside S (b - a)) k = -uptakeOutside S a b k := by
  have h1 : total (inside S (b - a)) k + total (outside S (b - a)) k = total (b - a) k := by
    rw [← Pi.add_apply, ← map_add, inside_add_outside]
  have h2 : total (b - a) k = 0 := by
    rw [map_sub, Pi.sub_apply, h, sub_self]
  unfold uptakeOutside
  linarith

/-- The same for every conserved quantity at once. -/
theorem total_inside_eq_neg_uptakeOutside (S : Set (κ → ℤ)) {a b : Mixture κ}
    (h : total a = total b) : total (inside S (b - a)) = -uptakeOutside S a b := by
  funext k
  exact total_inside_apply_eq_neg_uptakeOutside S (congrFun h k)

/-- **A finite matrix world is the image of its columns.** If the species `i` of a finite list has the
composition `col i`, the totals of the mixture carried by `v` are the matrix of the columns applied to
`v`. The columns need not be distinct. -/
theorem total_mapDomain {ι : Type*} [Fintype ι] (col : ι → κ → ℤ) (v : ι →₀ ℝ) :
    total (v.mapDomain col) = (Matrix.of fun k i => (col i k : ℝ)) *ᵥ (v : ι → ℝ) := by
  funext k
  rw [total, Finsupp.linearCombination_mapDomain, Finsupp.linearCombination_apply,
    Finsupp.sum_fintype _ _ (by intro i; simp)]
  simp only [mulVec, dotProduct, Matrix.of_apply, Finset.sum_apply, Pi.smul_apply, smul_eq_mul,
    Function.comp_apply]
  exact Finset.sum_congr rfl fun i _ => mul_comm _ _

/-- The part of a mixture on the columns of a finite list with distinct columns is the image of its
amounts on the list. -/
theorem inside_range_eq_mapDomain {ι : Type*} [Fintype ι] {col : ι → κ → ℤ}
    (hcol : Function.Injective col) (d : Mixture κ) :
    inside (Set.range col) d = (Finsupp.equivFunOnFinite.symm fun i => d (col i)).mapDomain col := by
  classical
  ext c
  by_cases hc : c ∈ Set.range col
  · obtain ⟨i, rfl⟩ := hc
    rw [inside_apply_of_mem d (Set.mem_range_self i), Finsupp.mapDomain_apply_of_injective hcol]
    rfl
  · rw [inside_apply_of_notMem d hc, Finsupp.mapDomain_of_notMem_range _ _ hc]

/-- **From a matrix to the universe.** Let `P` hold for every vector balanced for the matrix of a finite
list with distinct columns. Then for any two mixtures in which every quantity is conserved and the species
outside the list take up nothing in net, `P` holds for the changes of the listed species. The two
hypotheses `hC` and `hS` are the premises that the matrix form leaves unsaid. -/
theorem of_matrix {ι : Type*} [Fintype ι] {col : ι → κ → ℤ} (hcol : Function.Injective col)
    {P : (ι → ℝ) → Prop}
    (hP : ∀ e : ι → ℝ, (Matrix.of fun k i => (col i k : ℝ)) *ᵥ e = 0 → P e)
    {a b : Mixture κ} (hC : total a = total b) (hS : uptakeOutside (Set.range col) a b = 0) :
    P fun i => (b - a) (col i) := by
  apply hP
  have h := total_inside_eq_neg_uptakeOutside (Set.range col) hC
  rw [hS, neg_zero, inside_range_eq_mapDomain hcol, total_mapDomain] at h
  exact h

/-- **A ceiling with no list.** Let the quantity `k` be conserved between `a` and `b`, let `b` have
non-negative amounts, and let every composition present in `b` hold a non-negative amount of `k`. Then
the species of any set `S` hold in `b` at most the total of `k` in `a`. -/
theorem total_inside_le (S : Set (κ → ℤ)) {k : κ} {a b : Mixture κ} (hC : total a k = total b k)
    (hb : ∀ c, 0 ≤ b c) (hphys : ∀ c ∈ b.support, 0 ≤ c k) : total (inside S b) k ≤ total a k := by
  classical
  rw [hC, total_apply, total_apply]
  have hsub : (inside S b).support ⊆ b.support := by
    intro c hc
    rw [Finsupp.mem_support_iff] at hc ⊢
    intro h0
    apply hc
    by_cases hS : c ∈ S
    · rw [inside_apply_of_mem b hS, h0]
    · exact inside_apply_of_notMem b hS
  calc ∑ c ∈ (inside S b).support, inside S b c * (c k : ℝ)
      ≤ ∑ c ∈ (inside S b).support, b c * (c k : ℝ) := by
        refine Finset.sum_le_sum fun c hc => ?_
        have hk : (0 : ℝ) ≤ (c k : ℝ) := by exact_mod_cast hphys c (hsub hc)
        refine mul_le_mul_of_nonneg_right ?_ hk
        by_cases hS : c ∈ S
        · rw [inside_apply_of_mem b hS]
        · rw [inside_apply_of_notMem b hS]; exact hb c
    _ ≤ ∑ c ∈ b.support, b c * (c k : ℝ) := by
        refine Finset.sum_le_sum_of_subset_of_nonneg hsub fun c hc _ => ?_
        have hk : (0 : ℝ) ≤ (c k : ℝ) := by exact_mod_cast hphys c hc
        exact mul_nonneg (hb c) hk

end BioCore.Chemistry.Universe
