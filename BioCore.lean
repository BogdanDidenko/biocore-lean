module

public import BioCore.Core
public import BioCore.Polymer
public import BioCore.Alphabet
public import BioCore.Synthesis
public import BioCore.Firing
public import BioCore.Data.Monomers
public import BioCore.Data.Weights
public import BioCore.Data.Masses
public import BioCore.Data.Isotopes
public import BioCore.Data.Measure
public import BioCore.Data.Labels
public import BioCore.Data.Peptide
public import BioCore.Data.PTM
public import BioCore.Chemistry.Stoichiometry.Balance
public import BioCore.Chemistry.Stoichiometry.Impossibility
public import BioCore.Chemistry.Stoichiometry.Conservation
public import BioCore.Chemistry.Stoichiometry.Budget
public import BioCore.Chemistry.Stoichiometry.Certificate
public import BioCore.Chemistry.Mass.Exact
public import BioCore.Chemistry.Mass.Conservation
public import BioCore.Chemistry.Mass.Bounds
public import BioCore.Chemistry.Polymer.Mass
public import BioCore.Bridge.Balance
public import BioCore.Bridge.Species
public import BioCore.Bridge.Mass
/-!
# BioCore

Root of the library.

* Data layer (no Mathlib import; integer, decided by the kernel): `Core`, `Polymer`, `Alphabet`, `Synthesis`,
  `Firing`, `Data.*`. The reaction, site and damage libraries (`Library.*`) are built on it and are not
  imported here; build them by name.
* Theory layer (on Mathlib; over commutative rings, ordered rings and the real numbers):
  `Chemistry.Stoichiometry.*`, `Chemistry.Mass.*`, `Chemistry.Polymer.*`.
* Bridge (one theorem per notion, no cost per reaction): `Bridge.*`.
-/
