# Final reading before submission (round 3)

27 December 2026. Read in full: style rules, facts addendum, results note, both recomputations, the manuscript, both CSV files, the reference JSON; also the four Lean example files, `gemcheck.py` and the five figures. Nothing was run; no network. All edits below are applied to `paper/manuscript_biocore.md`.

## Part A. Disagreements and inconsistencies

| No. | Where | Problem | Source | Edit |
|---|---|---|---|---|
| A1 | 4.1.3, diatoms | "We repeated it on the deposited files ... reaches 1.0 in all three settings" and "The deposited files therefore permit ATP production". With bounds as deposited two of the settings are infeasible; the third was not run as deposited. | biocore_recompute.md; item 19 | E7 |
| A2 | Table 4 against Lean headers | 4.03, 2.40, 1.81, 1.56 are rounded up; the Lean headers give 4.02, 2.39, 1.80, 1.55, and "refused up to" requires rounding down (exact 4.0276, 2.3969, 1.8086, 1.5592). CSV values agree with both; item 18 prints the nearest rounding. | recheck_cycles.md; TecrdbLoops.lean | E11-E15 |
| A3 | 6.1 | "The first five cycles of table 4 share records". Only three of them do (glutamate with NAD: the cycles of homoserine, glyoxylate and alanine). | TecrdbLoops.lean | E22 |
| A4 | 4.3.1 | The text says each theorem refuses the Gibbs energy of the row; each Lean theorem refuses one value, the edge nearest the bound. | BindingTables.lean; table 5 | E17 |
| A5 | Listing 1 caption | "as they stand in the Lean file": the order differs and `net_dot` is left out. | ModelEnergyCycles.lean | E6 |
| A6 | 3.1 | A Python function call was named "the command". | gemcheck.py | E4 |
| A7 | 6.1 | "All examples were recomputed": the control collection and the counts of 4.3.2 were not. | biocore_recompute.md | E23 |
| A8 | 7 | "consistent at the larger tolerance factor": only the worked example has a proof of consistency. | TecrdbCycles.lean | E25 |

Checked and in agreement: table 3, listing 1 matrices and vectors, table 4 conditions, record counts, sources, gaps and reactions, the pyrophosphate figures (980 to 3,300; 4e-8; 6e-7; 65), the eight glycolate constants and their span, figure 4 values, table 5 bounds and values, all reference entries against the JSON (volumes, pages, years, DOIs), and figures 1 to 5 against their captions.

Outside the manuscript: `paper/data/tecrdb_cycles_refused.csv`, row of cycle 26, reads "=-D-glucose 1-phosphate" (a character appears to be lost, probably alpha).

Not verifiable from the files read: the counts of 4.3.2; the figures quoted from Fritzemeier et al. in 1.1 (350 networks, 14 metabolites, 68 %); the Rhea counts; and whether reference [45] is a formal (machine-checked) development, as the last sentence of 6.2 implies. Its title does not say so. Check [45] before submission.

## Part B. Style rules

| Rule | Found | Rewrite applied | Complies now |
|---|---|---|---|
| S1 | "A refusal is a statement about numbers and assumptions." (2.2) | deleted; 6.1 states the limit (E3) | yes |
| S2 | none | none | yes |
| S3 | "The theorem uses only the direction of each reaction, so it holds for every flux distribution..." (repeats 2.3) | "Because the theorem uses only directions (section 2.3), the magnitudes of the four fluxes are free." (E5) | yes, apart from table captions that repeat what they need to stand alone |
| S3 | "the refused cycles among the 28" | "among those with a matched condition" (E9) | |
| S4 | none | none | yes |
| S5 | "under the name ALDD2xr" | "where the aldehyde dehydrogenase carries a different identifier" (E8) | yes; Lean identifiers remain in the caption of listing 1, which needs them to be read, and the call in 3.1 is needed to run the test |
| S6 | none | none | yes |
| S7 | "The statements that we found no earlier publication rest on two literature searches" (ungrammatical) | "Our statements that we found no earlier publication rest on..." (E24) | yes |
| S7 (vocabulary) | "energy-generating cycle" reused in 6.1 after the synonym was given | "ATP-generating cycle" (E21) | yes |
| S8 | none | none | yes |
| S9 | no invented value found; unverifiable items listed in Part A | none | yes, subject to those checks |

## Part C. The ten sentences a referee would attack first

| No. | Sentence attacked | Replacement (applied) | Edit |
|---|---|---|---|
| 1 | "In eleven cycles ... the constants fail to multiply to one" (no denominator) | "Of 28 cycles ... with matched records, eleven fail to multiply to one even when each constant may be wrong by a factor 1.5 ..." | E2 |
| 2 | "Four metabolic model files permit cycles that make ATP while nothing is taken up" (three files have no steady state as deposited) | "... permit cycles whose only net effect is making ATP" | E1 |
| 3 | "We repeated it on the deposited files." | "We repeated it on the deposited files with the forced lower bound set to zero (section 4.1.1); without this change the files have no steady state when ..." | E7 |
| 4 | "The deposited files therefore permit ATP production without inputs" | "Apart from that one bound, the deposited files therefore permit ..." | E7 |
| 5 | "The first five cycles of table 4 share records" | "Three of these cycles share records: the same three constants for glutamate with NAD ... enter each of them." | E22 |
| 6 | "This cycle and that of alanine ... pass the larger tolerance factor by a small margin" ("pass" reads as "are consistent") | "... are refused at the larger tolerance factor by a small margin: their largest refused error factors exceed 3 by only 3 % and 1 %." | E16 |
| 7 | "differs from the Gibbs energy of the row" | "differs from one value, the end of the printed Gibbs energy nearest to the bound (table 5)" | E17 |
| 8 | "blocking any one of these reactions ... removes the cycle" | "removes this cycle; other cycles may remain." | E18 |
| 9 | "All examples were recomputed ..." | "The numbers in the Lean statements of table 6 were recomputed with separately written code from the source files, the database table or the transcribed cells." | E23 |
| 10 | "The statements that we found no earlier publication rest on ..." | see S7 | E24 |

## Part D. Verdict

Submittable after the [TO DO] items are closed. The Lean matrices, table 4 and table 5 agree with their sources. The one material error was the diatom sentence, now corrected. The open risks are unread source articles behind the refusals, unchecked journal versions of the four binding rows, the missing supplement, unpublished commits and the unverified nature of reference [45].

### [TO DO] markers by who resolves them

**Author (decisions and identity):** corresponding e-mail; ORCID; courtesy notice to the authors; publish the commits; confirm the last sentence of the AI declaration.

**Analysis and repository work:** re-measure size and build time and give the commit; examine the S4 File scripts; supplement list of files tested; supplement for masses and elemental analyses; add the generators, figure scripts and screening scripts and deposit at Zenodo (DOI, author's account).

**Whoever ran the screening:** state how the four binding rows were chosen.

**Reading of source articles:** conventions and units for the cycles refused at 3; the four rows against the version of record; the three works on MONGOOSE.

**References:** ATLAS [11] and EMBL GEMs [23] have no official citation form (author to decide the form with the journal).

## Edits made

- E1, E2 abstract (also "the library" to "it"); 200 words by hand count.
- E3 2.2, sentence deleted. E4 3.1, "Python call". E5 4.1.2, direction sentence. E6 listing 1 caption. E7 4.1.3, diatom test. E8 4.1.3, iJN746 identifier.
- E9 4.2.3, "among those with a matched condition". E10 table 4 caption, "Largest refused error factors are rounded down." E11 to E15 table 4 values: 4.03 to 4.02, 2.40 to 2.39, 1.81 to 1.80, 1.56 to 1.55 (the range E11-E15 covers these four edits; E19 and E20 are unused numbers).
- E16 4.2.3, margin sentence. E17 4.3.1. E18 section 5. E21 6.1, vocabulary. E22 6.1, shared records (and the [TO DO] there no longer repeats the count). E23 6.1, independence. E24 6.1, prior art. E25 section 7, "not refused".

Figures were not edited.
