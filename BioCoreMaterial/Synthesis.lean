module

public import BioCore.Data.Polymer
public import BioCoreMaterial.Tables.Monomers
/-!
# BioCoreMaterial.Synthesis

The chemistry of making RNA, DNA and peptides one unit at a time, and the theorems that hold for every
sequence of units. Only element and charge balance is stated. Which sequence is made, and from which
template, is not part of this file: chemistry allows any sequence.
The only chemical inputs are the ChEBI formulas in `BioCoreMaterial/Tables/Monomers.lean`; the `step_isBalanced`
fields below are checked by the kernel from those formulas, one case per building block.
-/

@[expose] public section

namespace BioCore

/-! ## Names of the building blocks

Labels only: each label gets its ChEBI species below. Nothing here says how one polymer is read from
another. -/

/-- The four deoxynucleotide units. -/
inductive DNt where | A | C | G | T
  deriving DecidableEq, Repr
/-- The four ribonucleotide units. -/
inductive RNt where | A | C | G | U
  deriving DecidableEq, Repr
/-- The 20 standard amino acids and selenocysteine (`U`). -/
inductive AA where
  | A | R | N | D | C | Q | E | G | H | I | L | K | M | F | P | S | T | W | Y | V | U
  deriving DecidableEq, Repr

/-! ## The chemistry of adding one unit -/

/-- RNA synthesis: nucleoside triphosphate(4-) → nucleotide residue(1-) in the chain + diphosphate(3-). -/
def rnaChem : PolyChem RNt where
  monomer := fun x => match x with | .A => Chebi.c30616 | .C => Chebi.c37563 | .G => Chebi.c37565 | .U => Chebi.c46398
  residue := fun x => match x with | .A => Chebi.c74411 | .C => Chebi.c82748 | .G => Chebi.c74269 | .U => Chebi.c65315
  leaving := Chebi.c33019
  step_isBalanced := by intro a; cases a <;> decide

/-- DNA synthesis: deoxynucleoside triphosphate(4-) → residue(1-) + diphosphate(3-). -/
def dnaChem : PolyChem DNt where
  monomer := fun x => match x with | .A => Chebi.c61404 | .C => Chebi.c61481 | .G => Chebi.c61429 | .T => Chebi.c37568
  residue := fun x => match x with | .A => Chebi.c90615 | .C => Chebi.c85452 | .G => Chebi.c85445 | .T => Chebi.c137386
  leaving := Chebi.c33019
  step_isBalanced := by intro a; cases a <;> decide

/-- Peptide bond formation as a net condensation: amino acid → residue + water.
The cell does this through aminoacyl-tRNA at the cost of ATP and GTP; that route is not modelled here. -/
def peptideChem : PolyChem AA where
  monomer := fun x => match x with | .A => Chebi.c57972 | .R => Chebi.c32682 | .N => Chebi.c58048 | .D => Chebi.c29991 | .C => Chebi.c35235 | .Q => Chebi.c58359 | .E => Chebi.c29985 | .G => Chebi.c57305 | .H => Chebi.c57595 | .I => Chebi.c58045 | .L => Chebi.c57427 | .K => Chebi.c32551 | .M => Chebi.c57844 | .F => Chebi.c58095 | .P => Chebi.c60039 | .S => Chebi.c33384 | .T => Chebi.c57926 | .W => Chebi.c57912 | .Y => Chebi.c58315 | .V => Chebi.c57762 | .U => Chebi.c57843
  residue := fun x => match x with | .A => Chebi.c46217 | .R => Chebi.c29965 | .N => Chebi.c50347 | .D => Chebi.c29961 | .C => Chebi.c29950 | .Q => Chebi.c30011 | .E => Chebi.c29973 | .G => Chebi.c29947 | .H => Chebi.c29979 | .I => Chebi.c30009 | .L => Chebi.c30006 | .K => Chebi.c29969 | .M => Chebi.c16044 | .F => Chebi.c29997 | .P => Chebi.c50342 | .S => Chebi.c29999 | .T => Chebi.c30013 | .W => Chebi.c29954 | .Y => Chebi.c46858 | .V => Chebi.c30015 | .U => Chebi.c30000
  leaving := Chebi.c15377
  step_isBalanced := by intro a; cases a <;> decide

/-- Making an RNA of sequence `s`: the first nucleotide keeps its triphosphate; every further
nucleotide releases one diphosphate. -/
def rnaSynthesisRxn : List RNt → FSum
  | [] => []
  | a :: t => elongation rnaChem (rnaChem.monomer a) t "RNA"

/-- Making a DNA strand of sequence `s` from deoxynucleoside triphosphates. -/
def dnaSynthesisRxn : List DNt → FSum
  | [] => []
  | a :: t => elongation dnaChem (dnaChem.monomer a) t "DNA"

/-- Condensing amino acids into the peptide `p`. -/
def peptideRxn : List AA → FSum
  | [] => []
  | a :: t => elongation peptideChem (peptideChem.monomer a) t "peptide"

/-- **Every RNA, of any sequence and length, is made without creating or destroying an atom or a charge.** -/
theorem rnaSynthesisRxn_isBalanced (s : List RNt) : FSum.IsBalanced (rnaSynthesisRxn s) := by
  cases s with
  | nil => intro q; rfl
  | cons a t => exact elongation_isBalanced rnaChem _ t _

/-- The same for every DNA strand. -/
theorem dnaSynthesisRxn_isBalanced (s : List DNt) : FSum.IsBalanced (dnaSynthesisRxn s) := by
  cases s with
  | nil => intro q; rfl
  | cons a t => exact elongation_isBalanced dnaChem _ t _

/-- The same for every peptide made by net condensation. -/
theorem peptideRxn_isBalanced (p : List AA) : FSum.IsBalanced (peptideRxn p) := by
  cases p with
  | nil => intro q; rfl
  | cons a t => exact elongation_isBalanced peptideChem _ t _

end BioCore
