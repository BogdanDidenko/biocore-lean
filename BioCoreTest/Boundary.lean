import Lean.Util.FoldConsts
import BioCore
import BioCore.Rhea
import BioCore.Plan
import BioCoreTest.Stoichiometry
import BioCoreTest.Species
import BioCoreTest.Mass
import BioCoreTest.Harder
import BioCoreTest.LoopLaw
import BioCoreTest.StateFunctions
import BioCoreTest.Aconitase
/-!
# Import boundary: what BioCore takes from atlas-lean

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
  let isOurs (m : Name) : Bool := (`BioCore).isPrefixOf m || (`BioCoreTest).isPrefixOf m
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
  unless errs.isEmpty do
    throwError "import boundary violated ({errs.size}):\n{String.intercalate "\n" (errs.toList.take 30)}"
  let priv := reached.filter (fun c => isPrivateName c)
  logInfo m!"{loaded.size} atlas-lean modules loaded, all allowlisted; {ours.size} BioCore constants \
    checked for direct use of physics; {reached.size} atlas-lean constants reached through BioCore \
    ({priv.size} of them private helpers), all from allowlisted modules"

#assert_import_boundary
