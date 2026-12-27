# Number and fact audit of manuscript_biocore.md (round 1)

## Verdict

No numeric value, name, file name, hash, commit prefix or reference entry in the manuscript contradicts a source. No table row fails to add up. No figure caption contradicts facts_addendum item 13. There are a few wording and logic problems (section 3), some numbers with no source (section 2) and two citations whose records are unverified (section 6).

## 1. Mismatches (manuscript value against source value)

| Place | Manuscript | Source | Source file |
|---|---|---|---|
| Ref. [18], ref. [30] | listed as ordinary references | "verified": false for both; addendum item 16 says to remove such a citation or keep it as [TO DO: reference not verified] | references_final.json; facts_addendum.md |
| Fig. 2 and Table 1, "Gibbs energy against its constant" | state functions only (direction open) | "Law S at equilibrium and law E give ΔG = R T ln K_d"; "laws S and E" | BioCoreTest/BindingTables.lean (module docstring); README.md says the same. facts_addendum item 14 ("equilibrium relation") is compatible with the manuscript, so this is a presentation conflict, not a number |
| Section 2.3, 20,657 theorems | 20,657 | 20,657 in facts_addendum 8 and results_model_cycles.md; README.md of the public repository still says 20,632 (plus 81 atlas-lean) | The manuscript is right by the listed sources; the README looks stale and a reader of the repository will see the difference |

## 2. Numbers and facts not found in any listed source

| Place | Item | Status |
|---|---|---|
| 4.2.1 | "for 501 reactions" | not found |
| 4.2.1 | "202 such small cycles" | not found (39 and 26 were reproduced, see section 4; 202 cannot be, the CSV holds only matched-condition rows) |
| Table 7, cystine row | "the source fits a sequential binding model" | not found. It bears on the "1:1 binding" premise and should be checked against the article |
| 6.2, [44] | "21 records" | not found (the record holds only the title) |
| 6.1, Prior art | "two literature searches with known gaps"; what they did not cover | not found |
| 6.2, [11] | the audit covers "one journal" | not found |
| 2.4 | 32 modules, 160 named theorems, 18,601 = 18,595 + 6, about 80 s on 16 cores | not in the listed sources; all match README.md |

## 3. Internal contradictions and imprecisions

1. **4.2.4 against Figure 4.** The text says the seven factors lie between 1.55 and 2.35, "so a difference in pH within the window may explain these refusals, alone or with other unrecorded differences". Two of them, 2.35 (cycle 26) and 2.15 (cycle 114), lie above the "about 2" allowance and outside the shaded band, so pH alone cannot explain them. The next sentence ("The four cycles of table 5 fail at factors above this allowance") implies that only those four do.
2. **4.3.1 and Table 7, bounds are not sharp.** The bounds are correct but are those of the Lean certificates (R T n with integer n = 17, 21, 12, 16, 15), not the limits that follow from the stated premises. "Even then ΔG cannot be lower than −12.61" reads as the limit.

| Row | Printed bound | Limit from the premises (recomputed) |
|---|---|---|
| KIF2C/BRCA2 | not below −12.61 | −11.95 |
| cystine–gold | not below −15.57 | −15.37 |
| E6/E6AP/p53 | not below −8.90 | −8.54 |
| GM-PP1 | not above −8.68 | −9.13 |
| NRP1 | not above −8.14 | −8.53 |

All five refusals still hold with the sharper limits.
3. **1.1 against 4.1.4.** "only 3 of 79 models of the BiGG database" against "test values for 65 BiGG models and flags three". Both follow the sources (the article says 3 of 79; results_model_cycles.md says 14 of the 79 have no values), but the text does not connect 79 and 65.
4. **6.1, first run.** Eight files flagged, four withdrawn. RECON1, iJN746 and iAT_PLT_636 can account for three of the other four; the eighth is not explained in the manuscript or the sources.
5. **Ref. [30]** contains "[year not available]", a placeholder in the reference list.
6. **Figure 3 caption** (no contradiction): omits that the amino-acid exchangers are "forward only" and that panel b is in kJ per turn (both in item 13 and in the image).

## 4. Recomputations (all agree)

- ATP sulfurylase cycle: 3,120 × 4e-8 / 6e-7 = 208; 3^3 = 27.
- Cycle 199: 0.0088 × 0.551 / (0.53 × 0.00063) = 14.5.
- Largest refused factors, n-th root of the gap on the 0.05 grid: 119: 6.45; 12: 5.9; 113: 4.0; 16: 3.0 (27.92 > 27); 26: 2.35; 114: 2.15; 199: 1.95; 198: 1.9; 64: 1.85; 54: 1.8; 66: 1.55.
- From tecrdb_cycles_recurated.csv: 39 cycles with matched records; 13 are doubled copies, leaving 26 distinct; refused at 1.25 / 1.5 / 2 / 3: 13 / 11 / 6 / 4. "Two cycles miss by more at other conditions" (117, 183) also reproduces.
- ΔG from K_d: −8.5, −10.8, −6.4, −10.5, −9.5; consistent row −10.3.
- Table 7 cells: −38.9 + 28.1 = −10.8; −38.9 − 28.1 = −67.0; −17.4 + 0.926 = −16.47; theorem values −19.75, −66.5, −16.45, −8.55, −7.25.
- pH window: 10^0.3 = 2.0.
- Figure 3c: 1,542 + 14,756 + 25,546 + 8,178 + 288 = 50,310. Figure 3b bars sum to the plotted total (about +148 kJ).
- Model cycles: rates, bounds signs, net vectors and the Table 3 sum agree with the Lean file and the CSV.
- 18,595 + 6 = 18,601; Table 1: 13 + 5 = 18 rows.

## 5. Figures against facts_addendum item 13

All four images were viewed. Captions of Figures 1 to 4 agree with item 13 and with the images (Figure 2: 13 rows, the five omitted variants, law circles and squares; Figure 4: values, dashed lines, band). The only remarks are point 6 of section 3 and, for Figure 4's text, point 1. Item 14 says conservation enters through "the balance of each reaction"; the Figure 2 caption says "the condition that the cycle leaves every amount unchanged", which is what the Lean statements use.

## 6. Citations

- Numbering: 1 to 46 in order of first appearance; every number points to the intended work. All 46 entries match references_final.json (authors, year, title, container, volume, pages, DOI or arXiv id). [18] and [30] are unverified records (section 1). Commit prefixes 5bb0413ff5… and 260d0f1 match.
- Content confirmed in full text: all statements on [1] (350, 14 plus proton, 68 %, 3 of 79, removal method, potentials, one part of a cycle feasible per condition); [26] (quotation, CO2 and photon test); [29] (infinite ATP yield of Recon 1, with and without oxygen, curation); [27] (supplement 8 = metabolites, 9 = reactions). The content of the supplements rests on paper_facts/facts_addendum.
- Content confirmed by the repository: [18] (loop law, Farkas, balance; docs/reused.md), [19], [46] (README.md).
- Content that goes beyond the bibliographic record and could not be checked here: [3] MEMOTE checks for these cycles; [7] applied to a published kinetic model; [10] curators tested ΔG = ΔH − TΔS entry by entry; [11] "one journal"; [17] "materials" data; [31] CarveMe designed to avoid such cycles; [40], [41] what they are said to show (manuscript has a TO DO); [43] "curators of the enzyme data have added missing conditions and corrected errors" (the title is about a group-contribution method; check this one first); [44] "21 records"; [45] compares found with calculated values.

## 7. Counts

| Category | Checked | Matched |
|---|---|---|
| Reference entries against the JSON | 46 | 46 (2 of them unverified records) |
| Theorem names (README.md and Lean files) | 18 | 18 |
| Tables 5 and 6 (number, T and pH, sources, gap, factor) | 55 | 55 |
| Table 7 (cells) | 30 | 30 |
| Table 4 (file, reactions, ATP, source) | 16 | 16 |
| Table 3 (four steps and sum) | 5 | 5 |
| Cycle counts 39, 26, 13, 11, 6, 4 | 6 | 6 |
| Other numbers and facts in text and captions (approximate tally) | about 100 | all but the items of section 2 |

Not covered: docs other than reused.md and Lean sources of the core were not read; theorem statements in Table 1 were checked against README.md descriptions, not against the Lean signatures.
