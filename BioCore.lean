module

public import BioCore.Data.Core
public import BioCore.Data.Polymer
public import BioCore.Data.Synthesis
public import BioCore.Data.Mass
public import BioCore.Data.Labels
public import BioCore.Data.Peptide
public import BioCore.Tables.Monomers
public import BioCore.Tables.Masses
public import BioCore.Tables.Isotopes
public import BioCore.Tables.PTM
public import BioCore.Tables.Equilibrium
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
public import BioCore.Laws.Direction
public import BioCore.Laws.StateFunctions
public import BioCore.Bridge
public import BioCore.Sites.Marks
/-!
# BioCore

Root of the library. The reaction library is separate: `import BioCore.Rhea`.

* `Data`: definitions decided by kernel computation, over the integers. No Mathlib import.
* `Tables`: generated data (formulas, masses). Do not edit by hand.
* `Theory`: theorems for every reaction and every chain, on Mathlib, over rings and the real numbers.
* `Imported`: the only modules that import atlas-lean; one per topic, re-exported under BioCore names.
* `Laws`: admitted physical laws beyond conservation, as definitions of admissible steps or data: law S
  (reaction direction, second law) and law E (enthalpy as a function of state, first law).
* `Bridge`: carries a kernel-checked fact of `Data` to a statement of `Theory`.
* `Sites`: proteins as chains of residues with site states.
-/
