module

public import BioCore.Bridge
public import BioCoreMaterial.Peptide
public import BioCoreMaterial.Tables.PTM
public import BioCore.Theory.ExactMass
public import BioCore.Theory.PolymerMass
public import Mathlib.Tactic.NormNum
/-!

# Tests: masses of declared compositions

Declared data.
* ChEBI release 257 and 258 (CC BY 4.0): CHEBI:27732 caffeine C8H10N4O2; CHEBI:24996 lactate C3H5O3,
  charge -1; CHEBI:5931 insulin (human), C257H383N65O77S6, charge 0, monoisotopic mass 5803.63765.
* Human insulin: the two chains as residue lists copied from UniProtKB P01308 (entry version 285, release
  2026_04): B chain, residues 25-54; A chain, residues 90-110; disulfide bonds 31-96, 43-109, 95-100. The
  lists are declared compositions. Nothing here says how the chains are made.
* UniProt list of residue modifications, release 2026_04 (`BioCore.Tables.PTM`).
* Mass table: `BioCore.Tables.Masses`, `BioCore.Tables.Isotopes` (AME 2020).

Integer facts are decided by the kernel; each refusal is then a statement about EVERY real mass table
within the stated allowance of the library table (masses in nano-u).
The refused values (a hydrogen atom added for a proton, an average mass read as monoisotopic, an integer
isotope shift, a nominal phosphate shift) are ILLUSTRATIONS of arithmetic slips. No source is cited for
them and no statement is made about any publication.
-/

@[expose] public section

set_option maxRecDepth 100000

namespace BioCoreTest.Mass

open BioCore BioCore.Bridge BioCore.Chemistry.Mass BioCore.Chemistry.Polymer

/-- A real mass table within half of `E q` nano-u of the library table, for every quantity. -/
def WithinAllowance (E : Qty → ℤ) (t : Qty → ℝ) : Prop :=
  ∀ q, |t q - (Nano.isoMass q : ℝ)| ≤ (E q : ℝ) / 2

/-! ## 1. The calculated mass of an ion -/

/-- Protonated caffeine, [M+H]+: the ChEBI composition of caffeine plus one hydron. -/
def caffeineH : Formula := [(6, 8), (1, 10), (7, 4), (8, 2)] ++ [(1, 1), (0, 1)]

/-- The mass of the ion in the table: 195.087652026 u. -/
example : Nano.exactMass caffeineH = 195087652026 := by decide +kernel

/-- "Calculated for C8H11N4O2+: 195.0877" agrees. -/
example : Nano.Agrees Nano.isoMass Nano.stdAllowance caffeineH ⟨195087650000, 195087750000⟩ := by
  decide +kernel

/-- **Refused for every real mass table within the allowance: 195.0882**, the value obtained when the mass
of a hydrogen atom is added instead of the mass of a proton (the electron is forgotten). -/
theorem caffeineH_hydrogen_atom_refused (t : Qty → ℝ) (ht : WithinAllowance Nano.stdAllowance t) :
    exactMass t caffeineH ∉ Set.Icc (195088150000 : ℝ) 195088250000 := by
  have h := exactMass_notMem_Icc_of_misses (w := Nano.isoMass) (E := Nano.stdAllowance)
    (f := caffeineH) (I := ⟨195088150000, 195088250000⟩) (by decide +kernel) t ht
  exact_mod_cast h

/-! ## 2. Mass of a declared two-chain protein -/

/-- Insulin B chain (P01308, 25-54). -/
def insB : List AA := [.F, .V, .N, .Q, .H, .L, .C, .G, .S, .H, .L, .V, .E, .A, .L, .Y, .L, .V, .C, .G, .E, .R, .G, .F, .F, .Y, .T, .P, .K, .T]
/-- Insulin A chain (P01308, 90-110). -/
def insA : List AA := [.G, .I, .V, .E, .Q, .C, .C, .T, .S, .I, .C, .S, .L, .Y, .Q, .L, .E, .N, .Y, .C, .N]
/-- Mature insulin: both chains uncharged, three disulfide bonds (two hydrogen atoms less each). -/
def insulinFormula : Formula :=
  neutral (peptideFormula insB) ++ neutral (peptideFormula insA) ++ [(1, -6)]
def chebi5931 : Formula := [(6, 257), (1, 383), (7, 65), (8, 77), (16, 6)]

/-- **The composition built from the two declared chains is the ChEBI formula of human insulin.** -/
theorem insulin_composition :
    ∀ q ∈ [6, 1, 7, 8, 16, 0, 15], amount insulinFormula q = amount chebi5931 q := by decide +kernel

example : Nano.exactMass insulinFormula = 5803637650223 := by decide +kernel

/-- The monoisotopic mass printed by ChEBI, 5803.63765, agrees within the allowance. -/
example : Nano.Agrees Nano.isoMass Nano.stdAllowance insulinFormula ⟨5803637645000, 5803637655000⟩ := by
  decide +kernel

/-- **Refused for every real mass table within the allowance: 5807.6 (the average mass) read as the
monoisotopic mass.** -/
theorem insulin_average_as_monoisotopic_refused (t : Qty → ℝ) (ht : WithinAllowance Nano.stdAllowance t) :
    exactMass t insulinFormula ∉ Set.Icc (5807550000000 : ℝ) 5807650000000 := by
  have h := exactMass_notMem_Icc_of_misses (w := Nano.isoMass) (E := Nano.stdAllowance)
    (f := insulinFormula) (I := ⟨5807550000000, 5807650000000⟩) (by decide +kernel) t ht
  exact_mod_cast h

/-- Without the three disulfides the composition has six more hydrogen atoms: not the ChEBI formula. -/
example : amount (neutral (peptideFormula insB) ++ neutral (peptideFormula insA)) 1 ≠ amount chebi5931 1 := by
  decide +kernel

/-- Complete nitrogen-15 labelling of insulin shifts the table mass by 65 times the isotope difference. -/
example : Nano.exactMass (substitute insulinFormula (isoKey 7 15) (amount insulinFormula (elementOf (isoKey 7 15))))
      = Nano.exactMass insulinFormula + 65 * 997034894 := by
  rw [Nano.exactMass_substitute_all]
  have h : amount insulinFormula (elementOf (isoKey 7 15)) = 65 := by decide +kernel
  rw [h]; decide

/-! ## 3. Isotope labels -/

def lactate : Formula := [(6, 3), (1, 5), (8, 3), (0, -1)]
def c13 : Qty := isoKey 6 13
def o18 : Qty := isoKey 8 18
def h2 : Qty := isoKey 1 2

/-- Three carbon-13 atoms fit in lactate. -/
example : 0 ≤ amount (substitute lactate c13 3) 6 := by decide
/-- **Refused: lactate with four carbon-13 atoms.** -/
example : ¬ (0 ≤ amount (substitute lactate c13 4) 6) :=
  not_nonneg_amount_substitute (by decide) (by decide)

/-- A nominal shift of +2 is reached by two carbon-13 atoms and by one oxygen-18 atom: the nominal mass
does not say which isotope was incorporated. -/
example : nominalMass (substitute lactate c13 2) = nominalMass lactate + 2 ∧
    nominalMass (substitute lactate o18 1) = nominalMass lactate + 2 := by decide
/-- The exact masses differ (by 2,464,677 nu = 2.46 mu), so a sufficiently resolved measurement can tell. -/
example : Nano.exactMass (substitute lactate c13 2) - Nano.exactMass (substitute lactate o18 1) = 2464677 := by
  decide
/-- **Not excluded: a nominal M+4 lactate.** Three carbon-13 and one deuterium give +4 with every atom count
non-negative. "M+4 of a three-carbon molecule" is impossible only if the reading "four carbon-13" is
established. -/
example : nominalMass (substituteAll lactate [(c13, 3), (h2, 1)]) = nominalMass lactate + 4 ∧
    0 ≤ amount (substituteAll lactate [(c13, 3), (h2, 1)]) 6 ∧
    0 ≤ amount (substituteAll lactate [(c13, 3), (h2, 1)]) 1 := by decide

/-- Six carbon-13 and two nitrogen-15 (the usual heavy lysine): 8.014198798 u. -/
example : Nano.labelShift [(c13, 6), (isoKey 7 15, 2)] = 8014198798 := by decide
/-- Six carbon-13 and four nitrogen-15 (the usual heavy arginine): 10.008268586 u. -/
example : Nano.labelShift [(c13, 6), (isoKey 7 15, 4)] = 10008268586 := by decide

/-- **Refused for every real mass table within the allowance: one carbon-13 adds exactly 1.0000 u.**
Lactate with one carbon-13 at m/z 90.0244 (unlabelled: 89.0244) is outside the admitted interval; the true
shift is 1.00335 u. Allowance: 500 nu per atom (software of unknown mass table). -/
theorem lactate_13C_integer_shift_refused (t : Qty → ℝ) (ht : WithinAllowance Nano.softAllowance t) :
    exactMass t (substituteAll lactate [(c13, 1)]) ∉ Set.Icc (90024350000 : ℝ) 90024500000 := by
  have h := exactMass_notMem_Icc_of_misses (w := Nano.isoMass) (E := Nano.softAllowance)
    (f := substituteAll lactate [(c13, 1)]) (I := ⟨90024350000, 90024500000⟩) (by decide +kernel) t ht
  exact_mod_cast h

/-! ## 4. Two masses that share an unknown composition (illustration) -/

/-- One phosphate group more: HPO3. -/
def phosphoryl : Formula := [(1, 1), (15, 1), (8, 3)]

/-- **Two printed masses that cannot both be right.** A species at 1000.000 and "the same with one more
phosphate" at 1080.000 (both to three decimals): the difference 80.000 is not the mass of HPO3
(79.966 u). Refused for EVERY shared composition `base`, known or not, and every real mass table within the
allowance. Each value alone is not excluded. -/
theorem phosphate_pair_refused (t : Qty → ℝ) (ht : WithinAllowance Nano.softAllowance t) (base : Formula) :
    ¬ (exactMass t base ∈ Set.Icc (999999500000 : ℝ) 1000001000000 ∧
       exactMass t (base ++ phosphoryl) ∈ Set.Icc (1079999500000 : ℝ) 1080001000000) := by
  have h := pair_impossible_of_misses (w := Nano.isoMass) (E := Nano.softAllowance) (δ := phosphoryl)
    (I₁ := ⟨999999500000, 1000001000000⟩) (I₂ := ⟨1079999500000, 1080001000000⟩)
    (by decide +kernel) t ht base
  exact_mod_cast h

/-- With the second mass at 1079.966 the pair agrees with the mass of HPO3. -/
example : Nano.Agrees Nano.isoMass Nano.softAllowance phosphoryl
    ⟨1079965500000 - 1000001000000, 1079967000000 - 999999500000⟩ := by decide +kernel

/-- **A mass alone excludes nothing**: some signed composition has exactly the table mass 79.9665 u, and any
other. -/
example : ∃ δ : Formula, Nano.exactMass δ = 79966500000 := Nano.exists_formula_exactMass_eq _

/-- **With a bound, a mass does exclude.** Every composition change of between 0 and 3 oxygen atoms and
between -2 and 2 hydrogen atoms (nothing else) has a mass below 50.01 u, so a mass difference of
79.9665 ± 0.0005 u is reached by none of them, under every real mass table within the allowance. The
members of the box are not listed; the bounds are a premise. -/
theorem bounded_change_excludes_target (t : Qty → ℝ) (ht : WithinAllowance Nano.stdAllowance t)
    (δ : Formula) (hout : ∀ q, q ∉ ({8, 1} : Finset Qty) → amount δ q = 0)
    (hO : 0 ≤ amount δ 8 ∧ amount δ 8 ≤ 3) (hH : -2 ≤ amount δ 1 ∧ amount δ 1 ≤ 2) :
    0 + exactMass t δ ∉ Set.Icc (79966000000 : ℝ) 79967000000 := by
  have e8 : Nano.isoMass 8 = 15994914619 := by decide
  have e1 : Nano.isoMass 1 = 1007825032 := by decide
  have a8 : Nano.stdAllowance 8 = 2 := by decide
  have a1 : Nano.stdAllowance 1 = 2 := by decide
  have h8 := abs_le.1 (ht 8)
  have h1 := abs_le.1 (ht 1)
  rw [e8, a8] at h8
  rw [e1, a1] at h1
  norm_num at h8 h1
  refine add_exactMass_notMem_Icc_of_bounds (s := {8, 1}) (lo := fun q => if q = 8 then 0 else -2)
    (hi := fun q => if q = 8 then 3 else 2) ?_ (Or.inr ?_) hout ?_
  · intro q hq
    simp only [Finset.mem_insert, Finset.mem_singleton] at hq
    rcases hq with rfl | rfl <;> linarith
  · rw [Finset.sum_pair (by decide)]
    norm_num
    linarith
  · intro q hq
    simp only [Finset.mem_insert, Finset.mem_singleton] at hq
    rcases hq with rfl | rfl
    · simpa using hO
    · simpa using hH

/-! ## 5. Every sequence of units -/

/-- **The mass of every peptide, for every residue list and every real mass table**: water plus the
residues. -/
example (m : Qty → ℝ) (p : List AA) :
    exactMass m (peptideFormula p) = exactMass m Chebi.c15377.formula
      + (p.map fun a => exactMass m (peptideChem.residue a).formula).sum :=
  exactMass_chainFormula m peptideChem _ p

/-- **The synthesis of every RNA chain from nucleoside triphosphates has zero net mass**, whatever the
sequence and the mass table. -/
example (m : Qty → ℝ) (init : Species) (s : List RNt) (name : String) :
    netMass m (elongation rnaChem init s name) = 0 :=
  netMass_elongation m rnaChem init s name

/-! ## 6. Mass against composition for a public table -/

/-- A row agrees when the printed mass difference, read to its printed precision, contains the mass of the
printed correction formula within the allowance. -/
def RowAgrees (r : String × String × Formula × Int × Int) : Prop :=
  Nano.Agrees Nano.monoMass Nano.stdAllowance r.2.2.1 ⟨r.2.2.2.1 - r.2.2.2.2, r.2.2.2.1 + r.2.2.2.2⟩
instance (r : String × String × Formula × Int × Int) : Decidable (RowAgrees r) := by
  unfold RowAgrees; infer_instance

def ptmExceptions : List String := ["PTM-0681", "PTM-0672", "PTM-0118", "PTM-0177", "PTM-0503", "PTM-0430", "PTM-0179", "PTM-0186", "PTM-0187", "PTM-0741", "PTM-0638", "PTM-0499", "PTM-0400", "PTM-0636"]
def ptmCharged : List String := ["PTM-0672", "PTM-0118", "PTM-0177", "PTM-0503", "PTM-0430", "PTM-0179", "PTM-0186", "PTM-0187", "PTM-0400", "PTM-0636"]

/-- **Of the 572 rows with a formula and a mass, 558 agree; the 14 exceptions are listed.** Only this is
checked; whether a modification occurs, and where, is not a statement of the library. -/
theorem ptm_table_agrees_except : ∀ r ∈ ptmTable, RowAgrees r ∨ r.1 ∈ ptmExceptions := by decide +kernel
example : ptmTable.length = 572 ∧ ptmExceptions.length = 14 ∧ ptmCharged.length = 10 := by decide

/-- The printed mass of ten exceptions is the mass of the formula with one positive charge (one electron
less): the correction formula of these quaternary ammonium and sulfonium modifications carries no charge. -/
theorem ptm_charged_explained : ∀ r ∈ ptmTable, r.1 ∈ ptmCharged →
    Nano.Agrees Nano.monoMass Nano.stdAllowance (r.2.2.1 ++ [(0, 1)])
      ⟨r.2.2.2.1 - r.2.2.2.2, r.2.2.2.1 + r.2.2.2.2⟩ := by
  decide +kernel

/-! ## False variants, refused

Each claim below is false; the kernel proves its negation. -/

/-- Refused: the calculated mass of protonated caffeine is 195.0882. -/
example : ¬ Nano.Agrees Nano.isoMass Nano.stdAllowance caffeineH ⟨195088150000, 195088250000⟩ := by
  decide +kernel
/-- Refused: six carbon-13 and two nitrogen-15 shift a mass by 8.0100 u. -/
example : Nano.labelShift [(c13, 6), (isoKey 7 15, 2)] ≠ 8010000000 := by decide
/-- Refused: mature insulin keeps the six hydrogen atoms of its disulfide cysteines. -/
example : amount insulinFormula 1 ≠ 389 := by decide +kernel
/-- Refused: 5807.6 (the average mass) agrees with the monoisotopic mass of insulin. -/
example : ¬ Nano.Agrees Nano.isoMass Nano.stdAllowance insulinFormula ⟨5807550000000, 5807650000000⟩ := by
  decide +kernel
/-- Refused: a carbon-13 atom adds exactly 1.0000 u (lactate with one carbon-13 at m/z 90.0244). -/
example : ¬ Nano.Agrees Nano.isoMass Nano.softAllowance (substituteAll lactate [(c13, 1)])
    ⟨90024350000, 90024500000⟩ := by decide +kernel
/-- Refused: one phosphate group adds 80.000 u. -/
example : ¬ Nano.Agrees Nano.isoMass Nano.softAllowance phosphoryl ⟨79998500000, 80001500000⟩ := by
  decide +kernel
/-- Refused: every row of the UniProt modification table agrees with its formula. -/
example : ¬ ∀ r ∈ ptmTable, RowAgrees r := by decide +kernel

end BioCoreTest.Mass
