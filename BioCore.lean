module

public import BioCore.Data.Core
public import BioCore.Data.Polymer
public import BioCore.Data.Mass
public import BioCore.Theory.Balance
public import BioCore.Theory.Impossibility
public import BioCore.Theory.Conservation
public import BioCore.Theory.Budget
public import BioCore.Theory.Certificate
public import BioCore.Theory.ExactMass
public import BioCore.Theory.PolymerMass
public import BioCore.Theory.Completeness
public import BioCore.Theory.Farkas
public import BioCore.Theory.Enrichment
public import BioCore.Theory.SharedUnknown
public import BioCore.Theory.SharedUnknownComplete
public import BioCore.Theory.IntegerExtents
public import BioCore.Theory.OpenBalance
public import BioCore.Theory.Oxidation
public import BioCore.Theory.Universe
public import BioCore.Theory.Pool
public import BioCore.Theory.Reconciliation
public import BioCore.Laws.Direction
public import BioCore.Laws.NetConversion
public import BioCore.Laws.DataLoop
public import BioCore.Laws.BindingConstant
public import BioCore.Laws.IdealEquilibrium
public import BioCore.Laws.ClosedSystem
public import BioCore.Laws.StateFunctions
public import BioCore.Bridge
/-!
# BioCore: the core

Root of the core. It holds definitions, theorems for every reaction and every chain, and the admitted
laws. **It contains no data from external databases**: no formula of a real molecule, no mass table, no
reaction list, no measured constant. Its trust base is the Lean kernel, Mathlib, the allowlisted modules of
atlas-lean, and the admitted laws. `BioCoreTest/Boundary.lean` fails the build if a core module imports
anything from `BioCoreMaterial` or `BioCoreTest`, or if a core constant uses a constant declared there.

* `Data`: definitions decided by kernel computation, over the integers. No Mathlib import, no tables.
* `Theory`: theorems for every reaction and every chain, on Mathlib, over rings and the real numbers.
* `Imported`: the only modules that import atlas-lean; one per topic, re-exported under BioCore names.
* `Laws`: admitted physical laws beyond conservation, as definitions of admissible steps or data: law S
  (reaction direction, second law) and law E (enthalpy as a function of state, first law); and the
  statements that use several laws at once (a network seen from outside, a closed system, an ideal
  equilibrium).
* `Bridge`: carries a kernel-checked fact of `Data` to a statement of `Theory`.

Real molecules, tables and the reaction library are in `BioCoreMaterial`, which is not part of the core.
Every core module is imported here, except `BioCore.Plan` (planned statements, which assert nothing).
-/
