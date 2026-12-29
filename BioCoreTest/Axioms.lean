import BioCore
import BioCore.Plan
import BioCoreMaterial
import BioCoreMaterial.Rhea
import BioCoreMaterial.Plan
import BioCoreTest.Stoichiometry
import BioCoreTest.Species
import BioCoreTest.Mass
import BioCoreTest.Harder
import BioCoreTest.LoopLaw
import BioCoreTest.StateFunctions
import BioCoreTest.Aconitase
import BioCoreTest.TecrdbCycles
import BioCoreTest.TecrdbLoops
import BioCoreTest.BindingTables
import BioCoreTest.ModelEnergyCycles
import BioCoreTest.Combined
import BioCoreTest.WitnessExamples
import BioCoreTest.Universe
/-!
# Axioms check

The build of this file fails unless every theorem of the library and of the tests, and every theorem of
the atlas-lean modules they import, depends on no axiom other than `propext`, `Classical.choice` and
`Quot.sound`. Theorems are selected by the module that declares them (`BioCore…`, `BioCoreMaterial…`, `BioCoreTest…`, and the
atlas libraries `MathlibExt…`, `PhyslibExt…`, `Domains…`, `CSLibExt…`), not by their names. A `sorry`, a `native_decide` or a declared
`axiom` anywhere in a proof makes it fail. The message of a successful build states how many theorems
were checked.
-/

open Lean Elab Command

/-- Check the axioms of every theorem declared in a BioCore module or in an imported atlas-lean module. -/
elab "#assert_standard_axioms" : command => do
  let env ← getEnv
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let modOf (c : Name) : Name :=
    match env.getModuleIdxFor? c with
    | some i => env.header.moduleNames[i.toNat]!
    | none => env.mainModule
  let isOurs (m : Name) : Bool := (`BioCore).isPrefixOf m || (`BioCoreMaterial).isPrefixOf m || (`BioCoreTest).isPrefixOf m
  let isAtlas (m : Name) : Bool := [`MathlibExt, `PhyslibExt, `Domains, `CSLibExt].any (·.isPrefixOf m)
  let (ours, atlas) := env.constants.fold (init := ((#[] : Array Name), (#[] : Array Name)))
    fun (o, a) c info =>
      match info with
      | .thmInfo _ =>
        let m := modOf c
        if isOurs m then (o.push c, a) else if isAtlas m then (o, a.push c) else (o, a)
      | _ => (o, a)
  let mut bad : Array (Name × Array Name) := #[]
  let mut free : Nat := 0
  for c in ours ++ atlas do
    let axs ← collectAxioms c
    if axs.isEmpty then free := free + 1
    unless axs.all allowed.contains do bad := bad.push (c, axs)
  unless bad.isEmpty do
    throwError "theorems with other axioms ({bad.size}): {toString (bad.toList.take 20)}"
  if ours.size < 20000 then
    throwError "only {ours.size} theorems found; the check did not see the whole library"
  let priv := (atlas.filter isPrivateName).size
  logInfo m!"{ours.size} BioCore theorems and {atlas.size} theorems of imported atlas-lean modules ({priv} of them private) checked: only propext, Classical.choice, Quot.sound ({free} use no axiom)"

#assert_standard_axioms
