import Lean.Util.FoldConsts
import BioCore
import BioCore.Plan
/-!
# Closed-list check

A matrix written out in a statement is a closed list of species: whatever has no column does not exist in
that statement. The build of this file fails if a theorem of the core states a result on a written-out
matrix or vector together with a notion of balance, unless the theorem is on the registry below. The
registry gives, for each such theorem, its twin in the universe of compositions
(`BioCore/Theory/Universe.lean`), where a list can only be a premise; or it says that the twin is still to
be written and where that is tracked; or that there is none, and why.

What the check sees: a constant of the core that is a theorem and whose statement uses `Matrix.vecCons`
(the notation `![…]` and `!![…]`) together with one of `Matrix.mulVec`, `Matrix.vecMul`, `IsBalanced`,
`ChemStep` or `Finsupp.mapDomain`. What it does not see: a matrix hidden behind a definition, a list
written as separate equations with no matrix, a hypothesis that restricts the support of a mixture, a
premise that cannot hold, a list that is chemically incomplete, whether a twin is the counterpart of
its theorem and covers all of it (a person reads that), and prose.
A twin is accepted when it is a theorem stated on mixtures of the universe (its statement uses `total`)
and is not itself a closed-list theorem. Tests are not scanned: a test is a statement about named
molecules.
-/

open Lean Elab Command

/-- What stands for a closed-list theorem in the universe of compositions. -/
inductive Twin where
  /-- The theorem with the list as a premise about the boundary. -/
  | twin (name : Name)
  /-- Not written yet; the text says where it is tracked. -/
  | pending (where_ : String)
  /-- There is no twin and none is planned; the text says why. -/
  | noTwin (reason : String)

/-- The closed-list theorems of the core and their twins. -/
def closedLists : List (Name × Twin) :=
  [(`BioCore.Chemistry.Stoichiometry.oxidation_balanced_iff,
      .twin `BioCore.Chemistry.Stoichiometry.oxidation_of_closed),
   -- the ceiling only; that values below `z - y / 2` occur when labelled O₂ may form is not restated
   (`BioCore.Chemistry.Stoichiometry.oxidation_labelled_oxygen_iff,
      .twin `BioCore.Chemistry.Stoichiometry.label_in_carbonDioxide_le),
   -- together with `label_in_carbonDioxide_attained`; the premise is about the end state, not about
   -- the change of labelled O₂
   (`BioCore.Chemistry.Stoichiometry.oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen,
      .twin `BioCore.Chemistry.Stoichiometry.label_in_carbonDioxide_ge),
   (`BioCore.Chemistry.Stoichiometry.oxidation_labelled_mass_mem_Icc,
      .noTwin "the mass form is not restated: its upper end would follow from the label ceiling and \
        the carbon ceiling for non-negative masses; its lower end needs the premise that all carbon \
        ends in CO₂")]

elab "#assert_closed_lists_registered" : command => do
  let env ← getEnv
  let mods := env.header.moduleNames
  let modOf (c : Name) : Name :=
    match env.getModuleIdxFor? c with
    | some i => mods[i.toNat]!
    | none => env.mainModule
  let isCore (m : Name) : Bool := (`BioCore).isPrefixOf m
  let balance : List Name := [``Matrix.mulVec, ``Matrix.vecMul, `BioCore.Chemistry.Stoichiometry.IsBalanced,
    `BioCore.Chemistry.Stoichiometry.ChemStep, ``Finsupp.mapDomain]
  let flagged := env.constants.fold (init := (#[] : Array Name)) fun acc c info =>
    match info with
    | .thmInfo _ =>
      if isCore (modOf c) && !c.isInternal && !isPrivateName c then
        let used := info.type.getUsedConstants
        if used.contains ``Matrix.vecCons && balance.any used.contains then acc.push c else acc
      else acc
    | _ => acc
  let mut errs : Array String := #[]
  for c in flagged do
    unless closedLists.any (·.1 == c) do
      errs := errs.push s!"{c} states a result on a written-out list and is not on the registry"
  let mut pending : Nat := 0
  let mut none : Nat := 0
  for (c, t) in closedLists do
    unless flagged.contains c do
      errs := errs.push s!"{c} is on the registry and is not a closed-list theorem of the core"
    match t with
    | .twin n =>
      match env.find? n with
      | some (.thmInfo info) =>
        unless info.type.getUsedConstants.contains `BioCore.Chemistry.Universe.total do
          errs := errs.push s!"the twin {n} of {c} is not stated in the universe of compositions"
        if flagged.contains n then
          errs := errs.push s!"the twin {n} of {c} is itself a closed-list theorem"
      | _ => errs := errs.push s!"the twin {n} of {c} is not a theorem"
    | .pending _ => pending := pending + 1
    | .noTwin _ => none := none + 1
  unless errs.isEmpty do
    throwError "closed-list check failed ({errs.size}):\n{String.intercalate "\n" errs.toList}"
  logInfo m!"{flagged.size} closed-list theorems in the core, all registered: \
    {flagged.size - pending - none} with a twin in the universe of compositions, {pending} pending, \
    {none} with none"

#assert_closed_lists_registered
