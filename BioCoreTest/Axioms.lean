import BioCore
import BioCore.Rhea
import BioCoreTest.Stoichiometry
import BioCoreTest.Species
import BioCoreTest.Mass
import BioCoreTest.Harder
/-!
# Axioms check

The build of this file fails unless every theorem of the library and of the tests depends on no axiom
other than `propext`, `Classical.choice` and `Quot.sound`. A `sorry`, a `native_decide` or a declared
`axiom` anywhere in a proof makes it fail. The message of a successful build states how many theorems
were checked.
-/

open Lean Elab Command

/-- Check the axioms of every theorem whose name starts with `BioCore` or `BioCoreTest`. -/
elab "#assert_standard_axioms" : command => do
  let env ← getEnv
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let ours (c : Name) : Bool := (`BioCore).isPrefixOf c || (`BioCoreTest).isPrefixOf c
  let names := env.constants.fold (init := (#[] : Array Name)) fun acc c info =>
    match info with
    | .thmInfo _ => if ours c then acc.push c else acc
    | _ => acc
  let mut bad : Array (Name × Array Name) := #[]
  let mut free : Nat := 0
  for c in names do
    let axs ← collectAxioms c
    if axs.isEmpty then free := free + 1
    unless axs.all allowed.contains do bad := bad.push (c, axs)
  unless bad.isEmpty do
    throwError "theorems with other axioms ({bad.size}): {toString (bad.toList.take 20)}"
  if names.size < 20000 then
    throwError "only {names.size} theorems found; the check did not see the whole library"
  logInfo m!"{names.size} theorems checked: only propext, Classical.choice, Quot.sound ({free} use no axiom)"

#assert_standard_axioms
