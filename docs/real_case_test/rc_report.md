# rc_report: BioCore on real published biology claims

> **Correction (2026-12-13).** The headline reading of this report is withdrawn. Under the library's scope
> (strict proofs down to the level of chemistry), only 2 of the 9 "impossible" verdicts below are strong-form
> verdicts (A06 and B1-01, ion masses); 7 rest on notation or string-match conventions or on
> text consistency against a code table. "8 of 12 detected" in Pool B1 is not a strong-form detection rate:
> 1 of the 12 cases is in scope. The numbers below are unchanged; see strong_design_note.md for the audit.

Repository under test: biocore-lean `main` at 764fcec (kernel and library unchanged; kernel hash files pass).
Cases: `BioCore/Cases/` (45 case files + `Common.lean`), local only, not pushed. `lake build BioCore.Cases.All`
succeeds; 77 case theorems, all depending only on `propext`, `Quot.sound`, `Classical.choice` (45 on none);
no `sorry`, no `native_decide`, no `axiom` declarations.
Plan: rc_plan.md. Pool B translatability was decided from the claim files alone and saved
(rc_translatability_B1.csv, rc_translatability_B2.csv) before the outcome files were opened.

## Summary

| Pool | Cases | Verdicts | Against expectation |
|---|---|---|---|
| A (believed correct) | 13 | 12 not refuted, 1 impossible | 1 mismatch (A06, a real error, see below); 0 bugs found |
| B1 (later corrected, formal error named) | 12 | 8 impossible, 1 not refuted, 2 not expressible, 1 not run | 8 of 12 known errors detected |
| B2 (unselected retractions/corrections, 2025) | 20 | 19 not expressible, 1 not refuted (formal sub-item) | 0 of 17 errors with a stated reason are formal; all 20 verdicts correct |

## Pool A: false alarms

None that point to a bug in an axiom, the data or a translation.

- **A06** (doi:10.1002/cbdv.71887) returned **impossible**: "calcd for C27H42O6, 463.3060" for the [M+H]+ ion.
  The ion C27H43O6(+) has monoisotopic mass 463.305416 u, so 463.3054 at four decimals. 463.3060 comes from
  adding a hydrogen atom instead of a proton (the electron mass is not removed). This is a real, small error in
  the paper (a common convention error), not a false alarm. It counts as a mismatch only because the pool
  expected "not refuted". The same check passes on A05 (404.17038, electron removed).
- **A03** (HSA): the sentence "35 cysteine residues that participate in the formation of 17 disulfide
  bridges", read literally, is refused by parity (35 is odd). The numeric reading (35 Cys, 17 bridges, one free)
  is consistent and was the pre-set translation.
- Checks that passed on real material include: c.524G>A decodes to exactly p.R175H on NM_000546.6;
  c.1521_1523delCTT decodes to exactly p.Phe508del on NM_000492.4; GAPDH primers match NM_002046.7 exactly;
  the E. coli core model (BiGG) has all 73 internal reactions balanced and cannot make ATP from ADP and
  phosphate with exchanges closed (integer certificate on 26 metabolites).

## Pool B1: detections and misses

Detected (8): B1-01 [M+H]+/[M-H]- columns exchanged (Masses); B1-02 BRCA2 c.2808_2011del range (range
arithmetic); B1-03 APTX p.Asp120 where the reference residue is Asn on every APTX RefSeq transcript with A, C at
c.359-360 (decode); B1-04 BRCA1 c.4300_4301delA (range arithmetic, reference block AG); B1-05 U6 primers absent
from the U6 snRNA (exact match); B1-06 Acer3 primers absent from Acer3, present in Acer2 (exact match); B1-08 a
"16mer" not a block of the N protein (exact match); B1-10 RB1 descriptions mutually inconsistent (decode).
In each detected case the language located the error the correction names, without seeing it.
In B1-10 it cannot tell which printed description is the true one (the correction gives c.869dup).

Missed (4):
- **B1-07** kcat values wrong by a unit conversion (corrected 764 → 0.21 s-1); unit labels were right, so the
  dimension check passes. The error is numeric-with-units, not dimensional.
- **B1-09, B1-11, B1-12** wrong primer or probe sequences. These are formal errors of a kind the language
  can state (exact match). They were missed because the target sequences (AHSV VP2 per serotype, pCMV-G,
  mosquito 18S) were not resolved, and for B1-09 because "specific to serotype" needs a specificity relation.

Partial miss inside a detected case: in B1-02 the printed p.Lys936fs was not translated. A post-hoc decode,
run after the correction was read and not used for the verdict, gives Ala938 as the first changed residue,
so a full translation would have refused it too.

Detection rate on B1: 8 of 12 (67%). This pool was selected for formal errors, and 8 of 12 cases are sequence
or variant errata found through open-access erratum searches. The rate is a property of this enriched sample,
not of published biology.

## Pool B2: coverage of the real error spectrum

20 notices from 2025, taken in the order returned. Reasons: image manipulation or duplication 12, authorship or
ethics 1, contamination 1, statistical or analysis error 1, other 2, not determined 3. None of the 17 stated
reasons is a formal error of the kinds the language covers. All 20 claims come from abstracts and are
biological effects (associations, mechanisms, therapeutic effects). The only formal item found (β-catenin
Tyr142 and Tyr654, RB2-10) is consistent with UniProt P35222; that paper was retracted for blot duplication.
On this sample the strong form covers **0 of 17** errors with a stated reason. "Not expressible" is the
correct verdict for all 20.

## What the language covers and what it misses

Covered on real material: ion and adduct masses; range arithmetic of variant descriptions; reference
residue and base checks; frameshift and in-frame consequences by decoding; primer, probe and peptide exact
match against a stated reference; dimensional consistency of kinetic units; balance and certificates for a
published model.

Missed: numeric values carried with units (conversion errors); claims whose reference sequence is not in
a resolvable database; specificity claims (matches A and not B); record-level contradictions (the same
primer set printed for two targets: B1-06, B1-09, B1-11); and everything empirical, which is most of the
real error spectrum (images, fabrication, contamination, statistics).

## Ranked extensions (by cases they would have added, on this test)

1. **Sequence data resolution for primers and probes**, including GenBank non-RefSeq records and plasmids, plus
   IUPAC degenerate bases: B1-09, B1-11, B1-12 (3 misses). This is data and tooling, not new axioms.
2. **HGVS description semantics as a library module** (c. and p. grammar, range rules, 3'-shift rule, protein
   consequence by decoding): would make B1-02 complete and automate B1-03, B1-04 and B1-10. These cases are
   now done by hand-written translation.
3. **Quantities with units and values** (a number carried with its unit, with exact rational conversion):
   B1-07; also the numeric parts of A07 and B1-07 that were left unchecked.
4. **Record non-contradiction** (one record cannot assert two different values; one primer set cannot be
   specific to two targets): B1-06 (also caught by exact match), B1-09, B1-11.
5. **Average (standard atomic weight) masses** with stated uncertainty: the unchecked "Molecular Weight
   263.27234" in B1-01.
6. Nothing in the strong form reaches the B2 spectrum (images, fabrication, contamination); no extension
   is proposed for it.

## What was not done

- Pool sizes: A 13 (target 10), B1 12 (target 10), B2 20 (target 15).
- B1 discovery used only open-access erratum searches in Europe PMC (16 queries). Published model audits,
  Crossref update-type filters, Retraction Watch and comment threads were not used. B1 has no reaction,
  formula-only, charge, topology, isotope-label or model case, and 8 of 12 cases are sequences or variants.
- For B1-08, B1-09, B1-10 and B1-12 the online original has been corrected in place. The original values rest
  on the correction notice's quotation.
- Transcript choice is an assumption where the paper prints none: A02, B1-02, B1-03, B1-04 (MANE Select),
  A08 (current version of an unversioned accession).
- B2 claims were read from abstracts only. Three notice reasons were not obtained (publisher pages refused).
  The sample is 2025 notices, latest first, not random over time.
- The B2 collector logged 12 skips in the returned order: 11 non-biology, review articles or notices with
  no linked original paper (e.g. doi:10.3390/cancers3032955, a review), and 1 duplicate. Skipping reviews
  and unlinked notices goes beyond the stated skip rule (non-biology and duplicates only), so B2 is not
  strictly unselected. The translator did not re-check the reason quotes.
- Pool A is a convenience sample of 2025-2026 open-access papers (first hits per query), not landmark papers.
- A07 and B1-07 numeric agreement and B1-01 average mass were not checked.
- The case collection was done by three separate collectors. One author did the translation, the Lean files and the
  verdicts. The collectors knew which papers had been corrected, so B1 was selected with that knowledge.
  Blinding applied only to the translator's translatability decisions.
- Nothing was pushed.
