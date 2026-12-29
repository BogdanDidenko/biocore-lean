import Lean.Util.FoldConsts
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
import BioCoreTest.Combined
import BioCoreTest.WitnessExamples
import BioCoreTest.Universe
/-!
# Import boundaries: the core against external data, and what BioCore takes from atlas-lean

## A. The core contains no external data

The core is every module under `BioCore`. Real molecules, tables and the reaction library are under
`BioCoreMaterial`; tests are under `BioCoreTest`. The build of this file fails if a core module imports a
module of either, or if a core constant uses a constant declared in either. So no core theorem can depend
on a copied formula, mass or measured value. The check also reads the directory `BioCore/` and fails if a file
there is not loaded here. Lake reruns this file only when a module it imports changes, so a new core file
that nothing imports is caught on a clean build (a fresh clone, CI), not on an incremental one.

## B. atlas-lean

Lean cannot see a physical law, because a law here is a definition. This check makes the use of imported
physics visible and limits it. The build of this file fails unless:

1. every loaded atlas-lean module is on the allowlist below;
2. only modules under `BioCore/Imported/` import atlas-lean modules directly;
3. every constant of an imported **physics** module (a law or a consequence of one) is used directly only
   in its wrapper modules: the `Imported` module that brings it in and the BioCore law that admits it.
   Every other BioCore constant reaches it only through the law's definition.

It also follows every BioCore constant through the constants it uses, across atlas-lean proofs, and
reports how many atlas-lean constants are reached, private helpers included; each must come from an
allowlisted module.

| atlas-lean module | classification | may be used directly in |
|---|---|---|
| `PhyslibExt.Chemistry.Stoichiometry.Balance` | bookkeeping of law C (definitions, algebra) | anywhere |
| `MathlibExt.Analysis.Convex.LinearProgrammingDuality` | mathematics | anywhere |
| `MathlibExt.Analysis.Convex.LinearProgrammingWeakDuality` (imported by the previous one) | mathematics | anywhere |
| `Domains.Biology.Dynamics.LooplessFluxNotContainsLoopIffCertificates` | mathematics | anywhere |
| `Domains.Biology.Dynamics.ThermodynamicallyFeasibleFlux` | physics: law S | `BioCore.Imported.LoopCertificates`, `BioCore.Laws.Direction` |
| `PhyslibExt.Chemistry.Thermodynamics.Thermochemistry` | physics: law E | `BioCore.Imported.Thermochemistry`, `BioCore.Laws.StateFunctions` |
| `Domains.Chemistry.ProcessBalances.OpenElementalBalance` | consequence of law C for an open system (algebra, calculus) | anywhere |
-/

open Lean Elab Command

/-- Roots of the atlas-lean libraries. -/
def upstreamRoots : List Name := [`MathlibExt, `PhyslibExt, `Domains, `CSLibExt, `WantedExt]

/-- atlas-lean modules that may be loaded, with their classification. -/
def allowedUpstream : List Name :=
  [`PhyslibExt.Chemistry.Stoichiometry.Balance,
   `MathlibExt.Analysis.Convex.LinearProgrammingDuality,
   `MathlibExt.Analysis.Convex.LinearProgrammingWeakDuality,
   `Domains.Biology.Dynamics.LooplessFluxNotContainsLoopIffCertificates,
   `Domains.Biology.Dynamics.ThermodynamicallyFeasibleFlux,
   `PhyslibExt.Chemistry.Thermodynamics.Thermochemistry,
   `Domains.Chemistry.ProcessBalances.OpenElementalBalance]

/-- Physics modules and the BioCore modules allowed to use their constants directly. -/
def physicsWrappers : List (Name × List Name) :=
  [(`Domains.Biology.Dynamics.ThermodynamicallyFeasibleFlux,
      [`BioCore.Imported.LoopCertificates, `BioCore.Laws.Direction]),
   (`PhyslibExt.Chemistry.Thermodynamics.Thermochemistry,
      [`BioCore.Imported.Thermochemistry, `BioCore.Laws.StateFunctions])]

elab "#assert_import_boundary" : command => do
  let env ← getEnv
  let mods := env.header.moduleNames
  let isUp (m : Name) : Bool := upstreamRoots.any (·.isPrefixOf m)
  let isOurs (m : Name) : Bool := (`BioCore).isPrefixOf m || (`BioCoreMaterial).isPrefixOf m || (`BioCoreTest).isPrefixOf m
  let modOf (c : Name) : Name :=
    match env.getModuleIdxFor? c with
    | some i => mods[i.toNat]!
    | none => env.mainModule
  let mut errs : Array String := #[]
  -- 1. loaded upstream modules
  let loaded := mods.filter isUp
  for m in loaded do
    unless allowedUpstream.contains m do errs := errs.push s!"atlas-lean module not on the allowlist: {m}"
  -- 2. direct imports
  for i in [0:mods.size] do
    let m := mods[i]!
    if isOurs m && !(`BioCore.Imported).isPrefixOf m then
      for imp in env.header.moduleData[i]!.imports do
        if isUp imp.module then
          errs := errs.push s!"{m} imports {imp.module}; import it through BioCore/Imported"
  -- 3. direct use of physics constants
  let ours := env.constants.fold (init := (#[] : Array (Name × ConstantInfo))) fun acc c info =>
    if isOurs (modOf c) then acc.push (c, info) else acc
  for (c, info) in ours do
    let m := modOf c
    for d in info.getUsedConstantsAsSet.toList do
      let md := modOf d
      match physicsWrappers.find? (·.1 == md) with
      | some (_, wrappers) =>
        unless wrappers.contains m do
          errs := errs.push s!"{c} (in {m}) uses the physics constant {d} directly"
      | none => pure ()
  -- 4. transitive reach into atlas-lean
  let mut visited : Std.HashSet Name := {}
  let mut stack : Array Name := ours.map (·.1)
  let mut reached : Array Name := #[]
  while !stack.isEmpty do
    let c := stack.back!
    stack := stack.pop
    if visited.contains c then continue
    visited := visited.insert c
    let m := modOf c
    if isUp m then
      reached := reached.push c
      unless allowedUpstream.contains m do errs := errs.push s!"reached {c} of {m}, not allowlisted"
    if isOurs m || isUp m then
      if let some info := env.find? c then
        for d in info.getUsedConstantsAsSet.toList do
          let md := modOf d
          if (isOurs md || isUp md) && !visited.contains d then stack := stack.push d
  -- 5. the core never imports or uses material or tests
  let isCore (m : Name) : Bool := (`BioCore).isPrefixOf m
  let isOutside (m : Name) : Bool := (`BioCoreMaterial).isPrefixOf m || (`BioCoreTest).isPrefixOf m
  let mut coreMods : Nat := 0
  for i in [0:mods.size] do
    let m := mods[i]!
    if isCore m then
      coreMods := coreMods + 1
      for imp in env.header.moduleData[i]!.imports do
        if isOutside imp.module then
          errs := errs.push s!"core module {m} imports {imp.module}"
  -- every file under BioCore/ is loaded here, so none escapes the check
  let coreFiles ← (System.FilePath.walkDir "BioCore" : IO _)
  let mut seen : Nat := 0
  for f in coreFiles.push "BioCore.lean" do
    if f.extension == some "lean" then
      seen := seen + 1
      let m := (f.withExtension "").components.foldl (fun n c => Name.str n c) Name.anonymous
      unless mods.contains m do
        errs := errs.push s!"core file {f} is not loaded by this check; import it in BioCore.lean"
  if seen != coreMods then
    errs := errs.push s!"{seen} files under BioCore/ but {coreMods} core modules loaded"
  let mut coreConsts : Nat := 0
  for (c, info) in ours do
    if isCore (modOf c) then
      coreConsts := coreConsts + 1
      for d in info.getUsedConstantsAsSet.toList do
        if isOutside (modOf d) then
          errs := errs.push s!"core constant {c} uses {d} of {modOf d}"
  unless errs.isEmpty do
    throwError "import boundary violated ({errs.size}):\n{String.intercalate "\n" (errs.toList.take 30)}"
  let priv := reached.filter (fun c => isPrivateName c)
  logInfo m!"core: {coreMods} modules and {coreConsts} constants, none imports or uses BioCoreMaterial \
    or BioCoreTest"
  logInfo m!"{loaded.size} atlas-lean modules loaded, all allowlisted; {ours.size} BioCore constants \
    checked for direct use of physics; {reached.size} atlas-lean constants reached through BioCore \
    ({priv.size} of them private helpers), all from allowlisted modules"

#assert_import_boundary
