module

public import BioCore.Theory.PolymerMass
public import BioCoreMaterial.Peptide
/-!
# BioCoreMaterial.PeptideMass

NOT PART OF THE CORE. `exactMass_chainFormula_perm` of the core, applied to peptides built from the ChEBI
residue formulas of `BioCoreMaterial/Tables/Monomers.lean`.
-/

@[expose] public section

namespace BioCore.Chemistry.Polymer

open BioCore BioCore.Chemistry.Mass

/-- **No m/z value at any charge tells apart two peptides with the same residues in another order.** -/
theorem exactMass_protonated_peptideFormula_perm (m : Qty → ℝ) {p p' : List AA} (h : p.Perm p')
    (z : ℤ) :
    exactMass m (protonated (peptideFormula p) z) = exactMass m (protonated (peptideFormula p') z) :=
  exactMass_congr m fun q => amount_protonated_peptideFormula_perm h z q

end BioCore.Chemistry.Polymer
