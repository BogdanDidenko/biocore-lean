module

public import BioCoreMaterial.Peptide
public import Mathlib.Algebra.Group.Subgroup.Lattice
public import Mathlib.Algebra.Group.Pi.Basic
public import Mathlib.Algebra.Group.Int.Defs

/-!
# Planned statement about the declared residue formulas. NOT PART OF THE CORE

A definition of a proposition: the build checks that it is well formed and nothing more. **It asserts
nothing**, and no theorem depends on it. It speaks about the ChEBI residue formulas of
`BioCoreMaterial/Tables/Monomers.lean` only.

- `PeptideCompositionLattice` : all coincidences of composition between peptides (declared-charge model;
  to be restated for neutral residues and protonated ions).
-/

@[expose] public section

namespace BioCore.Plan

open BioCore

/-! ## All coincidences of composition between peptides -/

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

end BioCore.Plan
