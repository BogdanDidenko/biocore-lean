module

public import BioCore.Data.Polymer
public import BioCore.Data.Peptide
public import BioCore.Theory.ExactMass
/-!

# Mass of a linear polymer, for every sequence of units

## i. Overview

A linear polymer is a starter extended by residues, one per unit (`BioCore.Data.Polymer`). The only chemical
fact used is that each addition step is balanced. From it, for every sequence of every length and every
real mass table: the mass of the chain is the mass of the starter plus the masses of its residues, each
residue weighs its monomer minus the by-product, and the overall synthesis has zero net mass. Which
sequence is made is not a statement of this file: chemistry allows any sequence.

## ii. Key results

- `exactMass_chainFormula` : starter plus residues.
- `exactMass_residue` : a residue weighs its activated monomer minus the by-product.
- `exactMass_chainFormula_eq_monomers` : starter plus monomers minus by-products.
- `netMass_elongation` : the overall synthesis has zero net mass.
- `exactMass_chainFormula_perm`, `exactMass_chainFormula_mem_iff_of_perm`,
  `exactMass_protonated_peptideFormula_perm` : sequence isomers have the same mass under every mass table,
  as neutral chains and as ions; a mass never fixes a sequence.

-/

@[expose] public section

namespace BioCore.Chemistry.Polymer

open BioCore BioCore.Chemistry.Mass

variable {α : Type}

/-- The mass of a chain is the mass of the starter plus the masses of its residues. -/
theorem exactMass_chainFormula (m : Qty → ℝ) (P : PolyChem α) (init : Formula) (s : List α) :
    exactMass m (chainFormula P init s)
      = exactMass m init + (s.map fun a => exactMass m (P.residue a).formula).sum := by
  induction s with
  | nil => simp [chainFormula]
  | cons a t ih => simp only [chainFormula, exactMass_append, ih, List.map_cons, List.sum_cons]; ring

/-- A residue weighs its activated monomer minus the by-product, under every mass table. -/
theorem exactMass_residue (m : Qty → ℝ) (P : PolyChem α) (a : α) :
    exactMass m (P.residue a).formula
      = exactMass m (P.monomer a).formula - exactMass m P.leaving.formula := by
  have h := netMass_eq_zero_of_isBalanced m (P.step_isBalanced a)
  simp only [netMass, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil] at h
  push_cast at h
  linarith

/-- The mass of a chain from its building blocks: starter plus monomers minus by-products. -/
theorem exactMass_chainFormula_eq_monomers (m : Qty → ℝ) (P : PolyChem α) (init : Formula)
    (s : List α) :
    exactMass m (chainFormula P init s)
      = exactMass m init + (s.map fun a => exactMass m (P.monomer a).formula).sum
        - (s.length : ℝ) * exactMass m P.leaving.formula := by
  rw [exactMass_chainFormula]
  induction s with
  | nil => simp
  | cons a t ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.cast_add, Nat.cast_one,
      exactMass_residue m P a] at ih ⊢
    linarith

/-- The overall synthesis of every chain has zero net mass under every mass table. -/
theorem netMass_elongation (m : Qty → ℝ) (P : PolyChem α) (init : Species) (s : List α)
    (name : String) : netMass m (elongation P init s name) = 0 :=
  netMass_eq_zero_of_isBalanced m (elongation_isBalanced P init s name)

/-- **Sequence isomers have the same mass under every mass table.** Chains with the same units in another
order cannot be told apart by any mass. -/
theorem exactMass_chainFormula_perm (m : Qty → ℝ) (P : PolyChem α) (init : Formula) {s s' : List α}
    (h : s.Perm s') : exactMass m (chainFormula P init s) = exactMass m (chainFormula P init s') :=
  exactMass_congr m fun q => amount_chainFormula_perm P init h q

/-- **A mass never fixes a sequence.** Whatever interval a measured mass lies in, the mass of every chain
with the same units in another order lies in it too, under every mass table. -/
theorem exactMass_chainFormula_mem_iff_of_perm (m : Qty → ℝ) (P : PolyChem α) (init : Formula)
    {s s' : List α} (h : s.Perm s') (I : Set ℝ) :
    exactMass m (chainFormula P init s) ∈ I ↔ exactMass m (chainFormula P init s') ∈ I := by
  rw [exactMass_chainFormula_perm m P init h]

/-- **No m/z value at any charge tells apart two peptides with the same residues in another order.** -/
theorem exactMass_protonated_peptideFormula_perm (m : Qty → ℝ) {p p' : List AA} (h : p.Perm p')
    (z : ℤ) :
    exactMass m (protonated (peptideFormula p) z) = exactMass m (protonated (peptideFormula p') z) :=
  exactMass_congr m fun q => amount_protonated_peptideFormula_perm h z q

end BioCore.Chemistry.Polymer
