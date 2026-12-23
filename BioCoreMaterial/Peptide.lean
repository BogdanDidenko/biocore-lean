module

public import BioCoreMaterial.Labels
public import BioCoreMaterial.Synthesis
/-!
# BioCoreMaterial.Peptide

Compositions of chemically specified peptides and their ions, computable by the kernel.

* `peptideFormula p` : residues from ChEBI (kernel data) plus water for the chain ends. The residue list is
  a declared composition; nothing here says how the chain is made.
* `neutral`, `protonated` : the uncharged form and the ion [M + zH] with charge `z`. The mass table counts
  one electron less per positive charge.
* `Nano.exactMass_protonated` : the mass of the ion is the uncharged mass plus `z` hydron masses.
* `Nano.exactMass_substitute_all` : complete labelling of one element shifts the mass by its atom count
  times the isotope mass difference; two measurements of one species therefore fix that atom count.
-/

@[expose] public section

namespace BioCore

/-- Composition of the peptide with residue list `p`: residues plus water (ChEBI formulas of the kernel). -/
def peptideFormula (p : List AA) : Formula := chainFormula peptideChem Chebi.c15377.formula p

/-- The uncharged form: as many hydrons removed as the net charge (added, if it is negative). -/
def neutral (f : Formula) : Formula := f ++ [(1, -(amount f 0)), (0, -(amount f 0))]

theorem amount_neutral_zero (f : Formula) : amount (neutral f) 0 = 0 := by
  simp [neutral, amount_append, amount]; omega

/-- The ion [M + zH] with charge `z`: `z` hydrons added to the uncharged form (removed if `z < 0`). -/
def protonated (f : Formula) (z : Int) : Formula := neutral f ++ [(1, z), (0, z)]

theorem amount_protonated_zero (f : Formula) (z : Int) : amount (protonated f z) 0 = z := by
  simp [protonated, amount_append, amount, amount_neutral_zero]

/-- The ion of a composition depends on the composition only through its amounts. -/
theorem amount_protonated_congr {f g : Formula} (h : ∀ q, amount f q = amount g q) (z : Int) (q : Qty) :
    amount (protonated f z) q = amount (protonated g z) q := by
  simp only [protonated, neutral, amount_append, amount, h q, h 0]

/-- **Peptides with the same residues in another order have ions of the same composition**, at every
charge. -/
theorem amount_protonated_peptideFormula_perm {p p' : List AA} (h : p.Perm p') (z : Int) (q : Qty) :
    amount (protonated (peptideFormula p) z) q = amount (protonated (peptideFormula p') z) q :=
  amount_protonated_congr (fun q => amount_chainFormula_perm peptideChem _ h q) z q

namespace Nano

/-- The mass of the ion is the uncharged mass plus `z` hydron masses. -/
theorem exactMass_protonated (f : Formula) (z : Int) :
    exactMass (protonated f z) = exactMass (neutral f) + z * (isoMass 1 + isoMass 0) := by
  simp only [exactMass, protonated, weightedSum_append, weightedSum]; grind

/-- Complete labelling of one element. -/
theorem exactMass_substitute_all (f : Formula) (k : Qty) :
    exactMass (substitute f k (amount f (elementOf k)))
      = exactMass f + amount f (elementOf k) * (isoMass k - isoMass (elementOf k)) :=
  exactMass_substitute f k _

end Nano

end BioCore
