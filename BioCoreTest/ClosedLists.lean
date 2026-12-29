import Lean.Util.FoldConsts
import BioCore
import BioCore.Plan
/-!
# Closed-list check

A matrix written out in a statement is a closed list of species: whatever has no column does not exist in
that statement. The build of this file fails if a theorem of the core states a result on a written-out
matrix or vector together with a notion of balance, unless the theorem is on the registry below. The
registry names, for each such theorem, its twin in the universe of compositions
(`BioCore/Theory/Universe.lean`), where the list is a premise about the boundary; or it says that the twin
is still to be written and where that is tracked.

What the check sees: a constant of the core that is a theorem and whose statement uses `Matrix.vecCons`
(the notation `![…]` and `!![…]`) together with one of `Matrix.mulVec`, `IsBalanced`, `ChemStep` or
`Finsupp.mapDomain`. What it does not see: a list hidden behind a definition, a hypothesis that restricts
the support of a mixture, a premise that cannot hold, a list that is chemically incomplete, and prose.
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

/-- The closed-list theorems of the core and their twins. -/
def closedLists : List (Name × Twin) :=
  [(`BioCore.Chemistry.Stoichiometry.oxidation_balanced_iff,
      .twin `BioCore.Chemistry.Stoichiometry.oxidation_of_closed),
   (`BioCore.Chemistry.Stoichiometry.oxidation_labelled_oxygen_iff,
      .twin `BioCore.Chemistry.Stoichiometry.label_in_carbonDioxide_le),
   (`BioCore.Chemistry.Stoichiometry.oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen,
      .twin `BioCore.Chemistry.Stoichiometry.label_in_carbonDioxide_ge),
   (`BioCore.Chemistry.Stoichiometry.oxidation_labelled_mass_mem_Icc,
      .pending "the mass form is not restated; it follows from the two bounds on the label")]

elab "#assert_closed_lists_registered" : command => do
  let env ← getEnv
  let mods := env.header.moduleNames
  let modOf (c : Name) : Name :=
    match env.getModuleIdxFor? c with
    | some i => mods[i.toNat]!
    | none => env.mainModule
  let isCore (m : Name) : Bool := (`BioCore).isPrefixOf m
  let balance : List Name := [``Matrix.mulVec, `BioCore.Chemistry.Stoichiometry.IsBalanced,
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
  unless errs.isEmpty do
    throwError "closed-list check failed ({errs.size}):\n{String.intercalate "\n" errs.toList}"
  logInfo m!"{flagged.size} closed-list theorems in the core, all registered: \
    {flagged.size - pending} with a twin in the universe of compositions, {pending} pending"

#assert_closed_lists_registered
