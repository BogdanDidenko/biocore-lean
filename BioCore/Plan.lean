/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Bridge
public import BioCore.Data.Peptide
public import BioCore.Theory.SharedUnknown
public import BioCore.Laws.Direction
public import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
public import Mathlib.Algebra.Group.Subgroup.Lattice
public import Mathlib.Data.Rat.Cast.Defs

/-!
# Planned theorems

Statements that the library does not prove yet. Each is a definition of a proposition, so the build
checks that it is well formed against the current library and nothing more: **a definition here asserts
nothing**. No theorem of the library depends on this file.

When a statement is proved, the theorem goes to its layer and the definition is removed from this file.
When a statement turns out to be false, the corrected statement replaces it and the counterexample
becomes a test.

## i. The statements

- `IntegerCertificateComplete` : whole-number extents; the certificates are weightings with rational
  entries (for example parity).
- `BalancedSpanOfCertificate` : a kernel-checkable certificate that listed reactions span every balanced
  vector over a species list.
- `ReachIffExtentsUpToPool` : the whole-molecule reachability relation of the data layer against
  non-negative whole extents.
- `IsBalancedIffOnKeySet` : the species matrix restricted to the finitely many quantities named in the
  formulas.
- `PairsDoNotDecideWithAllowance`, `CombinationCertificateComplete` : several observations that share an
  unknown, under a mass table known within an allowance.
- `PeptideCompositionLattice` : all coincidences of composition between peptides (declared-charge model;
  to be restated for neutral residues and protonated ions).
- `ReactionDataConsistent` : declared Gibbs energies, equilibrium constants or enthalpies of reactions come
  from species values exactly when every cycle sums to zero (laws S and E).
- `DirectionWithBoundsComplete` : law S when the chemical potentials are known within bounds.

Ingredients available in atlas-lean (commit 2e04be2): for `IntegerCertificateComplete`,
`Submodule.exists_smith_normal_form_dvd_chain`; for `BalancedSpanOfCertificate`,
`MathlibExt.LinearAlgebra.Matrix.FourSubspaces.stoichiometricFourSubspace_conservationPools` (the kernel
has dimension `r - rank`) and `Matrix.le_rank_of_det_submatrix_ne_zero`; for `DirectionWithBoundsComplete`,
`Matrix.exists_nonneg_mulVec_le_iff`.

The README says for each what is known and where the difficulty is expected.

-/

@[expose] public section

namespace BioCore.Plan

open Matrix Relation BioCore BioCore.Bridge BioCore.Chemistry.Stoichiometry BioCore.Chemistry.Mass

/-! ## 1. Whole-number extents -/

/-- Whole-number extents through the columns of `N` with net effect `b` exist exactly when every
rational weighting `y` of the rows that is whole on every column is whole on `b`.
Speaks about the listed reactions (the columns of `N`). -/
def IntegerCertificateComplete : Prop :=
  ∀ (ι ρ : Type) [Fintype ι] [Fintype ρ] (N : Matrix ι ρ ℤ) (b : ι → ℤ),
    (∃ v : ρ → ℤ, N *ᵥ v = b) ↔
      ∀ y : ι → ℚ, (∀ j, ∃ z : ℤ, (y ᵥ* N.map (Int.cast : ℤ → ℚ)) j = z) →
        ∃ z : ℤ, y ⬝ᵥ (fun i => (b i : ℚ)) = z

/-! ## 2. Forced stoichiometry from a certificate -/

/-- For a list of `k + d` species: `k` balanced whole-number vectors `r j` with a non-zero `k × k` minor,
and a non-zero `d × d` minor of the composition matrix, together show that the balanced real vectors
over these species are exactly the real combinations of the `r j`. Every premise is decided by kernel
computation on integers. Speaks about every balanced vector over the declared species. -/
def BalancedSpanOfCertificate : Prop :=
  ∀ (sp : List Species) (k d : ℕ) (r : Fin k → Fin sp.length → ℤ)
    (s' : Fin k → Fin sp.length) (q : Fin d → Qty) (s : Fin d → Fin sp.length),
    sp.length = k + d →
    (∀ j, IsBalanced (speciesMatrix sp) (r j)) →
    (Matrix.of fun j a => r j (s' a)).det ≠ 0 →
    (Matrix.of fun a b => speciesMatrix sp (q a) (s b)).det ≠ 0 →
    ∀ ν : Fin sp.length → ℝ, IsBalanced (speciesMatrixReal sp) ν ↔
      ∃ c : Fin k → ℝ, ν = fun i => ∑ j, c j * (r j i : ℝ)

/-! ## 3. Whole-molecule reachability against whole extents -/

/-- A change `d` of the amounts is reached by firing reactions of `L` from the start `a` enlarged by
some pool of molecules exactly when `d` is a combination of the reactions of `L` with non-negative
whole extents. A candidate for the converse of `reflTransGen_of_reach`; its right form is part of the
work. Speaks about the listed reactions. -/
def ReachIffExtentsUpToPool : Prop :=
  ∀ (L : List FSum) (sp : List Species) (a : FSum) (d : Fin sp.length → ℤ),
    (∀ r ∈ L, ∀ x ∈ r, x.2 ∈ sp) →
    ((∃ c b : FSum, (∀ x ∈ c, 0 ≤ x.1) ∧ Reach L (a ++ c) b ∧
        ∀ i, amounts sp b i = amounts sp (a ++ c) i + d i) ↔
      ∃ n : FSum → ℕ, ∀ i, d i = ∑ r ∈ L.toFinset, (n r : ℤ) * amounts sp r i)

/-! ## 4. The species matrix on finitely many rows -/

/-- A real vector over a species list is balanced exactly when it is balanced in the quantities named in
the formulas. With this, the theorems that need finitely many rows apply to `speciesMatrixReal`. -/
def IsBalancedIffOnKeySet : Prop :=
  ∀ (sp : List Species) (ν : Fin sp.length → ℝ),
    IsBalanced (speciesMatrixReal sp) ν ↔
      IsBalanced (Matrix.of fun (q : keySet sp) (i : Fin sp.length) => speciesMatrixReal sp q i) ν

/-! ## 5. Observations that share a calibration offset, under a mass table known within an allowance -/

/-- **Pairs do not decide under an allowance.** Readings `o i` of ions with declared formulas `f i`, taken
in one run, share an unknown calibration offset `c` with `|c| ≤ C`; each reading agrees with its ion within
a relative tolerance `p` (`p = 5e-6` is 5 ppm): `|o i - (exactMass t (f i) + c)| ≤ p * o i`, for a mass
table `t` within the allowance `E` of `w`. Statement: there are three readings such that every two hold
together for some table and offset, and the three do not. (Compare `exists_shared_iff_pairwise`: with an
exact table, pairs decide.) Restated in this form in Stage 2: the earlier version used an unbounded shared
unknown mass, which absorbs the offset. -/
def PairsDoNotDecideWithAllowance : Prop :=
  ∃ (w E : Qty → ℝ) (f : Fin 3 → Formula) (o : Fin 3 → ℝ) (C p : ℝ), 0 ≤ C ∧ 0 ≤ p ∧
    (∀ i j : Fin 3, ∃ (t : Qty → ℝ) (c : ℝ), (∀ q, |t q - w q| ≤ E q) ∧ |c| ≤ C ∧
        |o i - (exactMass t (f i) + c)| ≤ p * o i ∧ |o j - (exactMass t (f j) + c)| ≤ p * o j) ∧
    ¬ ∃ (t : Qty → ℝ) (c : ℝ), (∀ q, |t q - w q| ≤ E q) ∧ |c| ≤ C ∧
        ∀ i, |o i - (exactMass t (f i) + c)| ≤ p * o i

/-- Observations `x + exactMass t (δ i) ∈ [lo i, hi i]` with one shared real mass `x` and a table `t`
within the allowance `E` of `w` are jointly impossible exactly when some real weights `c` with zero sum
refuse them. The allowance enters through the combined composition `∑ i, c i * amount (δ i) q`, which is
sharper than the bound of `not_forall_mem_Icc_of_combination`. `K` holds the quantities named in the
declared changes. The shared mass is a real number: the statement for the relaxed problem. -/
def CombinationCertificateComplete : Prop :=
  ∀ (n : ℕ) (w E : Qty → ℝ) (K : Finset Qty) (δ : Fin n → Formula) (lo hi : Fin n → ℝ),
    (∀ q, 0 ≤ E q) → (∀ i, lo i ≤ hi i) → (∀ i, ∀ p ∈ δ i, p.1 ∈ K) →
    ((¬ ∃ (t : Qty → ℝ) (x : ℝ), (∀ q, |t q - w q| ≤ E q) ∧
          ∀ i, x + exactMass t (δ i) ∈ Set.Icc (lo i) (hi i)) ↔
      ∃ c : Fin n → ℝ, ∑ i, c i = 0 ∧
        (∑ i, if 0 ≤ c i then c i * hi i else c i * lo i) +
            ∑ q ∈ K, |∑ i, c i * (amount (δ i) q : ℝ)| * E q
          < ∑ i, c i * exactMass w (δ i))

/-! ## 6. All coincidences of composition between peptides -/

/-- Number of copies of each residue in a peptide. -/
def residueCount (s : List AA) : AA → ℤ := fun x => (s.count x : ℤ)

/-- A signed collection of residues as a function. -/
def ofPairs (l : List (AA × ℤ)) : AA → ℤ :=
  fun x => ((l.filter fun p => p.1 = x).map (·.2)).sum

/-- Fourteen signed collections of residues with zero total composition: the first says that Leu and Ile
have the same composition, the fifth that Ala + Gly has the composition of Gln. Compositions: the
residues of `peptideChem` (ChEBI), with their charges. -/
def compositionRelations : List (List (AA × ℤ)) :=
  [[(.I, -1), (.L, 1)],
   [(.N, 1), (.D, -1), (.Q, -1), (.E, 1)],
   [(.N, -1), (.Q, 1), (.I, -1), (.V, 1)],
   [(.A, 1), (.N, 1), (.Q, -1), (.G, -1)],
   [(.A, 1), (.Q, -1), (.G, 1)],
   [(.E, -1), (.G, 1), (.I, 1), (.K, -1), (.S, 1)],
   [(.N, 1), (.Q, -1), (.S, -1), (.T, 1)],
   [(.A, -1), (.C, 1), (.M, -1), (.V, 1)],
   [(.D, 1), (.C, -1), (.E, -1), (.I, -1), (.M, 1), (.V, 1)],
   [(.A, 1), (.F, -1), (.S, -1), (.Y, 1)],
   [(.Q, -1), (.F, -1), (.P, -1), (.S, 1), (.W, 1), (.V, 1)],
   [(.N, 1), (.H, -1), (.W, 1), (.Y, -1)],
   [(.R, 1), (.Q, -1), (.E, 1), (.G, -1), (.H, -1), (.F, -1), (.P, 1), (.W, 1), (.V, -1)],
   [(.R, 1), (.D, 1), (.H, -1), (.F, 1), (.P, -2), (.S, -1)]]

/-- The residues name no quantity other than charge, H, C, N, O, S and Se. -/
example : ∀ x ∈ [AA.A, .R, .N, .D, .C, .Q, .E, .G, .H, .I, .L, .K, .M, .F, .P, .S, .T, .W, .Y, .V, .U],
    ∀ p ∈ peptideFormula [x], p.1 ∈ [0, 1, 6, 7, 8, 16, 34] := by
  decide

/-- Every listed relation has zero total of charge, H, C, N, O, S and Se. -/
example : ∀ l ∈ compositionRelations, ∀ q ∈ [0, 1, 6, 7, 8, 16, 34],
    (l.map fun p => p.2 * (amount (peptideFormula [p.1]) q - amount (peptideFormula []) q)).sum = 0 := by
  decide

/-- Two peptides have the same composition exactly when their residue counts differ by a whole-number
combination of the fourteen listed relations. Speaks about the declared residue formulas only. -/
def PeptideCompositionLattice : Prop :=
  ∀ s s' : List AA, (∀ q, amount (peptideFormula s) q = amount (peptideFormula s') q) ↔
    residueCount s - residueCount s' ∈
      AddSubgroup.closure {v : AA → ℤ | ∃ l ∈ compositionRelations, v = ofPairs l}

/-! ## 7. Thermodynamic data and law S with bounds -/

/-- **Consistency of declared reaction data.** Declared values `g j` of a quantity that is a difference of
species values along each reaction (standard Gibbs energies of reaction, or `-RT ln K` for declared
equilibrium constants, for law S; reaction enthalpies for law E) come from some species values `f`
exactly when every steady combination `w` of the reactions (`S *ᵥ w = 0`) has `w ⬝ᵥ g = 0`. Known results:
the Wegscheider conditions (1901) and Hess's law. The certificate of inconsistency is a cycle of reactions
whose declared values do not sum to zero. -/
def ReactionDataConsistent : Prop :=
  ∀ (m n : ℕ) (S : Matrix (Fin m) (Fin n) ℝ) (g : Fin n → ℝ),
    (∃ f : Fin m → ℝ, Sᵀ *ᵥ f = g) ↔ ∀ w : Fin n → ℝ, S *ᵥ w = 0 → w ⬝ᵥ g = 0

/-- **Law S with bounds on the chemical potentials.** A pattern of rates `v` is admissible for no potentials
in the box `lo ≤ μ ≤ hi` (`lo ≤ hi`) exactly when there are a combination `w` of the active reactions taken
in their active directions and non-negative `a`, `b` with `S *ᵥ w + a - b = 0` and either `w ≠ 0` and
`a ⬝ᵥ hi - b ⬝ᵥ lo ≤ 0`, or `a ⬝ᵥ hi - b ⬝ᵥ lo < 0`. Known result: Motzkin's transposition theorem. With
`lo = -∞` and `hi = ∞` it is the loop law of `BioCore.Laws.Direction`. Bounds come from declared standard
potentials and concentration ranges. -/
def DirectionWithBoundsComplete : Prop :=
  ∀ (m n : ℕ) (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ) (lo hi : Fin m → ℝ),
    (∀ i, lo i ≤ hi i) →
    ((¬ ∃ μ : Fin m → ℝ, (∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) ∧ BioCore.Laws.Direction.Admissible S μ v) ↔
      ∃ (w : Fin n → ℝ) (a b : Fin m → ℝ), 0 ≤ a ∧ 0 ≤ b ∧
        (∀ j, 0 ≤ w j * v j ∧ (v j = 0 → w j = 0)) ∧ S *ᵥ w + a - b = 0 ∧
        ((w ≠ 0 ∧ a ⬝ᵥ hi - b ⬝ᵥ lo ≤ 0) ∨ a ⬝ᵥ hi - b ⬝ᵥ lo < 0))

end BioCore.Plan
