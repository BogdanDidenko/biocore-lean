# Case study: published metabolic models that make ATP from nothing

26 December 2026. Status: results final for four model files; text for the paper not yet written.

## What is claimed

Four published genome-scale model files contain a cycle of internal reactions that, with every exchange,
demand and sink reaction closed, turns ADP, phosphate and H⁺ into ATP and water and changes nothing else.
For each, `BioCoreTest/ModelEnergyCycles.lean` holds three kernel-checked statements (standard axioms only):

- `conserved` (law C): every reaction of the cycle conserves each element and the charge, by the formulas
  and charges of the file;
- `net_eq` (law C): at the stated rates, whose signs the file's bounds allow, the cycle's only net effect is
  the synthesis of ATP;
- `refused` (laws S and E): for every assignment of chemical potentials under which ATP hydrolysis in the
  cytosol is not uphill, the rates are not admissible.

The only declared premise is that ATP hydrolysis is not uphill. The rates are exact rationals (integers
after scaling); no floating-point number enters a statement.

| Model | Source of the file | Cycle | ATP per turn | Independent support |
|---|---|---|---|---|
| RECON1 (human; Duarte et al. 2007) | BiGG Models 1.6, `RECON1.json` | 5 reactions | 6 | Swainston et al. 2016 (Recon 2.2), table 2: maximum ATP yield of Recon 1 is infinite on every carbon source. In Recon3D the transporter BILGLCURte is irreversible and the test finds no cycle |
| iLB1027_lipid (diatom; Levering et al. 2016) | authors' S3 File | 13 reactions | 1 | none found; not among the models of Fritzemeier et al. 2017 |
| iLB1025 (same article) | authors' S3 File | 13 reactions | 1 | none found |
| iJN746 (*P. putida*; Nogales et al. 2008) | BiGG Models 1.6, `iJN746.json`; reactions and formulas agree with the authors' Additional files 8 and 9 | 4 reactions | 1 | Fritzemeier et al. 2017, S2 Table: energy-generating cycle that generates ATP |

File hashes, the reactions and the rates are in `paper/data/model_energy_cycles.csv` and in the Lean file.

## How the caveats of the first run were settled

1. **Version of the file.** The first run used the 2019 source repository of BiGG (`SBRG/bigg_models_data`).
   Seven of its eight flagged files carry no flux bounds at all (neither `fbc` bounds nor kinetic-law
   parameters), so the reader fell back on the `reversible` attribute. For four of them (iECDH10B,
   iECIAI1_1343, iSF1195, iMM1415) the cycle is absent from the database version (BiGG 1.6) of the same
   model: those four findings were artefacts of the fallback and are withdrawn. This is the failure that
   Ebrahim et al. 2015 documented for MONGOOSE; a refusal is now stated only for a file that states its own
   bounds. The diatom models were then tested on the authors' own supplementary files.
2. **Balance.** With the formulas and charges of the files, every reaction of the four cycles conserves
   each element and the charge (`conserved`). iJN746 in BiGG has formulas but no charges; the charges of the same identifiers
   in iJO1366 were used; formulas and charges are identical to the authors' Additional file 8.
3. **Comparison with Fritzemeier et al. 2017.** Their S2 Table covers 79 BiGG models but has test values
   only for the 65 that grow in their setup; RECON1 and iAT_PLT_636 are among the 14 without values. Of the
   three BiGG models they flag, iJN746 generates ATP (agrees with us); iND750 and iRC1080 generate other
   carriers, which we did not test.
4. **Reader.** Bounds and stoichiometry read by our reader are identical to those read by libSBML for every
   reaction of RECON1 (repository SBML), iLB1027_lipid and iLB1025 (authors' SBML), and four other files.
5. **Scope.** Only ATP in the cytosol was tested. Other energy carriers and the proton gradient were not.

## Not claimed

- iAT_PLT_636 (BiGG 1.6): the "cycle" is one reversible ATP hydrolysis reaction (`ATPM`, bounds −1000 to
  1000). True as stated, trivial, left out of the Lean file.
- Three BioModels entries (Kumar 2011, Chavali 2008, Risso 2009) showed cycles in a partial run (24 testable
  of 45 downloaded). They are copies, not the authors' files, and were not checked further.
- CarveMe collection (`embl_gems`, 5,587 models, explicit `fbc` bounds): no ATP cycle in any model. This is
  what the tool is designed to give and serves as a negative control of the test.
- RECON1: the article (Duarte et al. 2007) states that the entire contents of Recon 1 are available at bigg.ucsd.edu, so the BiGG file is the authors' distribution; the SI of the article was not obtained.
- iJN746: checked against the authors' own tables (Additional files 8 and 9 of Nogales et al. 2008; SHA-256 3fa1410c… and 63b8621a…). All four reactions of the cycle are written there with a reversible arrow (ACALD, ACKr, PTAr, and ALDD2xr, which BiGG lists as ALDD2x_copy2), with the same stoichiometry, and the formulas and charges of all twelve species are identical to those used. The cycle is therefore in the authors' tables, not only in the BiGG file.
- No author has been contacted.

## Reproduction

Reader and test: `gemcheck.py` (not yet in the repository; to be deposited). Sources: BiGG API 1.6
(`bigg.ucsd.edu/static/models/<id>.json`, last updated 2019-10-31); PLoS ONE S3 File of
doi:10.1371/journal.pone.0155038; `cdanielmachado/embl_gems` commit 260d0f1.

## Added 27 December 2026

- **Axiom check.** `BioCoreTest/Axioms.lean` now imports `ModelEnergyCycles`; the build reports 20,657 theorems
  checked, only `propext`, `Classical.choice`, `Quot.sound`.
- **The authors' own test on the diatom files.** Levering et al. write that they "ensured that ATP could not be
  produced without inputs", tested by maximising the ATP maintenance reaction with CO2 and photon uptake
  closed. On the deposited files (`iLB1027_lipid.xml`, `iLB1025.xml`), the maximum flux through the model's own
  maintenance reaction `ATPM_c` (bounds 0 to 1) is 1.0, its upper bound, in three settings: CO2 and photon
  uptake closed; all uptake closed; every boundary reaction closed. The deposited files therefore do not
  behave as the article describes for the tested model; we do not know which bounds the authors' test used.
  This is an independent confirmation of the cycle that uses the file's own reaction instead of ours.
- **Recon 2.2, table 2.** Recon 1's maximum ATP yield is given as infinite for every listed carbon source that
  the model contains (C6:0, C10:0, C12:0 and C22:0 are marked as not present), aerobic and anaerobic.
- **RECON1, JSON against SBML.** Bounds are identical for all 3,570 reactions matched by identifier; the five
  reactions of the cycle have identical bounds and stoichiometry in both. Stoichiometry differs for 154 matched
  reactions after our identifier normalisation, not examined further (species identifiers differ between the
  two files).

## Added 27 December 2026 (after the independent recomputation)

- With every boundary reaction closed, three files have no steady state as deposited because they force a
  flux: the diatom files force cyclic electron flow (`CEF_h`, lower bound 0.3) and iJN746 forces its biomass
  reaction. The test sets every forced minimum flux to zero. No reaction of a reported cycle is one of these.
  The repetition of the authors' ATP test on the diatom files uses the same relaxation.
- The Lean file now states the flux bounds of each cycle reaction (`lower`, `upper`) and proves that they allow
  the direction of every rate (`rates_allowed`).
- An independent recomputation with separate code (paper/reviews/biocore_recompute.md) confirmed, for all four
  files: stoichiometry, bounds, signs, the exact net change, element and charge balance, and every entry of the
  Lean matrices.
