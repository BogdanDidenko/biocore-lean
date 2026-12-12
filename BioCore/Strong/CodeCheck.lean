import BioCore.Strong.Code
import BioCore.Library.Genes.Chain
/-!
# BioCore.Strong.CodeCheck

Axiom G on real material: the standard genetic code (NCBI `gc.prt` version 4.6, table 1) and the
coding sequence of human TP53, RefSeq NM_000546.6 (MANE Select, release 1.5), as proved to decode to
NP_000537.3 in `BioCore.Library.Genes.Chain`.
-/
set_option maxRecDepth 100000
namespace BioCore.Strong.Check
open BioCore BioCore.Strong

/-- Of the 190 pairs of standard amino acids, 75 are joined by a single-nucleotide substitution
under the standard code, and 115 are not. -/
theorem standard_code_snv_pairs :
    ((unorderedPairs standardAA).filter (fun p => snvB standardCode p.1 p.2)).length = 75 ∧
    ((unorderedPairs standardAA).filter (fun p => !snvB standardCode p.1 p.2)).length = 115 := by
  decide +kernel

/-- **Refused, in any gene: methionine to tryptophan by one nucleotide substitution.** -/
theorem met_to_trp_not_single_substitution :
    ∀ c d : Codon, standardCode.aa c = some AA.M → standardCode.aa d = some AA.W → differ1 c d = false :=
  snv_impossible standardCode AA.M AA.W (by decide +kernel)

/-- Codon 175 of TP53 is CGC, and residue 175 of the protein is arginine. -/
theorem tp53_codon_175 :
    (readCodons Genes.Chain.TP53.rna).map (fun l => l.getD 174 (RNt.A, RNt.A, RNt.A)) = some (RNt.C, RNt.G, RNt.C) ∧
    Genes.Chain.TP53.protein.getD 174 AA.A = AA.R := by
  decide +kernel

/-- p.Arg175His (the hotspot variant) is one substitution away from codon CGC. -/
theorem tp53_R175H_single_substitution : codonSnvB standardCode (RNt.C, RNt.G, RNt.C) AA.H = true := by
  decide +kernel

/-- Arginine to tryptophan is a single substitution for SOME arginine codon … -/
theorem arg_to_trp_possible_somewhere : snvB standardCode AA.R AA.W = true := by decide +kernel

/-- … **but refused at codon 175 of TP53**: no single substitution of CGC gives tryptophan. A claim
"p.Arg175Trp, single-nucleotide variant" cannot be right for this transcript. -/
theorem tp53_R175W_not_single_substitution :
    ∀ d : Codon, standardCode.aa d = some AA.W → differ1 (RNt.C, RNt.G, RNt.C) d = false :=
  codon_snv_impossible standardCode (RNt.C, RNt.G, RNt.C) AA.W (by decide +kernel)

/-- **Refused: a variant written "p.His175Arg"**: the reference residue at 175 is not histidine. -/
theorem tp53_H175_is_not_reference : Genes.Chain.TP53.protein.getD 174 AA.A ≠ AA.H := by decide +kernel

/-- The TP53 coding sequence has 1,182 nucleotides: 393 residues and a stop. -/
theorem tp53_cds_length : Genes.Chain.TP53.rna.length = 1182 := by decide +kernel

/-- **Refused: any protein of 400 residues from this coding sequence**, whatever its residues. -/
theorem tp53_cds_cannot_encode_400 (p : List AA) (hp : p.length = 400) :
    decodeCDS standardCode Genes.Chain.TP53.rna ≠ .ok p :=
  decode_wrong_length_impossible standardCode _ p (by rw [tp53_cds_length, hp]; decide)

end BioCore.Strong.Check
