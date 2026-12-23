module

public import BioCoreMaterial.Tables.Monomers
public import BioCoreMaterial.Tables.Masses
public import BioCoreMaterial.Tables.Isotopes
public import BioCoreMaterial.Tables.PTM
public import BioCoreMaterial.Tables.Equilibrium
public import BioCoreMaterial.Mass
public import BioCoreMaterial.Labels
public import BioCoreMaterial.Synthesis
public import BioCoreMaterial.Peptide
public import BioCoreMaterial.PeptideMass
public import BioCoreMaterial.Sites.Marks
/-!
# BioCoreMaterial: what the core is applied to. NOT PART OF THE CORE

Everything here depends on data copied from external databases (ChEBI, Rhea, AME 2020, UniProt, TECRDB).
The Lean kernel checks what follows from the copied data; it cannot check that a copied formula describes
the real molecule. Every theorem here is therefore conditional on its data, and none is used by the core.

* `Tables`: generated data (formulas, masses, modifications, measured constants). Do not edit by hand.
* `Mass`, `Labels`: masses and isotope labels under the library mass table.
* `Synthesis`, `Peptide`, `PeptideMass`: RNA, DNA and peptides built from ChEBI monomer formulas.
* `Sites`: proteins as chains of residues with site states.
* `Rhea` (separate root: `import BioCoreMaterial.Rhea`): one theorem per reaction of Rhea release 143.
* `Plan`: a planned statement about the declared residue formulas; asserts nothing.
-/
