# Number audit, iteration 1 (manuscript.md)

## How this was checked
Recounted from `hrms_findings.csv`, `ea_findings.csv`, `itc_findings.csv`, `itc_set_aside.csv`, `tecrdb_cycles_recurated.csv` and the snapshot manifest; compared with REPORT.md, paper_facts.md and the Lean files. To settle rules and counts that are not in the CSV files, I also read (not re-ran) the audit notebook `/home/claude/results/notebook.ipynb` and the audit code `chem.py`, `checks.py`, `itc_check.py`, and loaded the audit's own table of parsed rows (`itc_tables_all.pkl`) for row 5 below. Literature numbers were compared with literature_review.md and prior_art_round2.md, not with the papers. Lean was not built.

## Differences and inconsistencies

| # | Location | As printed | Source and value found | Verdict | Fix |
|---|---|---|---|---|---|
| 1 | Abstract | "four kinds of such numbers, three of them in 10,335 open-access articles" | Section 2.1, REPORT: accurate masses and elemental analyses were checked only in the first 7,611 articles; only binding tables in all 10,335 | inconsistent within manuscript | "three of them in open-access articles (masses and elemental analyses in 7,611, binding tables in 10,335)" |
| 2 | 2.1 | "Three queries for calorimetry gave 4,762 distinct articles" | paper_facts 3, notebook: first query 2,176 ids (2,171 delivered); two further queries gave 4,762 distinct ids, 2,038 already on disk, 2,724 new | differs | "A first query for calorimetry gave 2,176 articles; two further queries gave 4,762 distinct articles, of which 2,724 had not yet been retrieved" |
| 3 | 2.4 Closure | difference exceeded "0.15 kcal/mol" | paper_facts 8, code (`cl_best > 0.15` in `cl_unit`): 0.15 in the table's own energy unit (so in kJ/mol for kJ tables) | differs | "0.15 in the energy unit of the table" |
| 4 | 2.4 Constant | "failed if its ΔG lay outside this interval by more than 0.5 kcal/mol" | paper_facts 8, code (`k_ok_with_errors == False` and `k_dev > 0.5`): outside the interval widened by the errors, and more than 0.5 kcal/mol from the expected value (at the stated temperature, else 298.15 K) | differs | State the two conditions separately |
| 5 | 2.4, Table 5, 3.3, 4.4 | "both signs were tried"; "362 rows in 96 articles close only if the heading is read with the opposite sign"; "a column headed −TΔS holds TΔS, or the reverse" | 362 and 96 reproduce, but `itc_check.check_row2` tries all eight sign combinations of ΔG, ΔH and TΔS, not only the sign of TΔS. Of the 362 rows, 336 (83 articles) close by reversing the sign of the entropy term alone; 26 need another sign change | differs (the description of the count) | Either report 336 rows in 83 articles for the heading explanation, or say "close only if the sign of at least one printed term is reversed"; in 2.4 say all sign combinations were tried. The 4.4 sentence "The numbers are consistent, and only the label is not" must be limited accordingly |
| 6 | Table 5 | "agrees if kcal is read as kJ: 13" | `itc_findings.csv` unit_swap: 7 "printed kcal is read as kJ" + 6 "printed kJ is read as kcal" (all six from kJ/mol tables); plus 5 "kcal read as cal". REPORT.md repeats the same merged wording and is wrong too | differs | Two rows: "kcal printed, agrees as kJ: 7"; "kJ printed, agrees as kcal: 6" (13+5+117 = 135 still holds). In 2.4 add the kJ-read-as-kcal reading |
| 7 | 4.4 | "18 of the 135 rows ... agree if kcal is read as kJ or as cal" | Same source: 12 are kcal read as kJ or cal; 6 are kJ read as kcal | differs | "18 ... agree under another unit reading (kJ for kcal, kcal for kJ, or cal for kcal)" |
| 8 | Table 7, row 5 (gkw1215), "ΔG from K_d" | −9.6 | RT ln(10⁻⁷) at 298.15 K = −9.5497 (`itc_findings.csv` k_dG_expected_kcal = −9.54973) | differs (double rounding; REPORT.md has it too) | −9.5. The theorem is not affected |
| 9 | 2.6 | "with 3,959 records and 501 reactions" | Notebook: "current records with K' and pH: 3959, reactions: 501"; the release table read has 4,013 rows | differs in what is counted | "with 3,959 records that give K′ and pH, for 501 reactions" |

## Definitions behind numbers that do not match the code (the counts themselves reproduce)

| Location | Manuscript | Found | Fix |
|---|---|---|---|
| 2.5 | confirmed if "both readings agree on formula and value and the second transcription leads to the same class" | Accurate mass: the second transcription must give some mismatch class, not the same one; the classes of Table 2 are those from the second reading. Elemental analysis: agreement is tested on the calculated percentages only, and the second transcription must again be flagged | Describe the two rules as coded |
| 2.6 / 3.4 | 26 distinct cycles, 11 refused | One matched condition is kept per cycle, the one with the smallest closure gap, then cycles with the same records are merged. This is not stated. At other matched conditions cycles 117 (gap 61.8) and 183 (gap 169) miss by more, but close at their best condition | State the rule in 2.6 |
| 2.6 / 3.5 (TO DO) | names of the four suspect lists | Notebook cell 26: A (141) = records that disagree by more than ×5 with at least one other laboratory and agree within ×2 with none; strong A (25) = the same with two or more laboratories; C (109) = records on a cycle failing by more than ×5 and on no closed cycle; both (8) | Can fill the marker. Note that "strong" is a stricter number of laboratories, not a larger factor |

## Matches worth noting
- Tables 1 to 4, 6 and 8 and all percentages follow from their counts and match the sources; table rows add up. 1,314 = 721+301+222+55+15; 697 = 555+35+58+26+23 (the 49 of the 3.2 marker are 26 "both" and 23 "no found value"); 135 = 117+13+5.
- Cycle counts 13 / 11 / 6 / 4 at f = 1.25 / 1.5 / 2 / 3, all gaps, maximal factors, T, pH, sources and reaction sets of Table 6 match.
- Table 7: K_d, ΔG, premises and bounds match the Lean file and the CSV (except row 5, item 8). Section 3.6 constants and the mixture values match `TecrdbCycles.lean`.
- Reference volumes, pages and years match references_verified.json. No number was found that is wholly untraceable (20,632 theorems and the 18 elemental analyses checked by eye rest on REPORT.md alone).

## Non-numeric points seen on the way (from paper_facts)
- "Pre-registered" (abstract, 1.5, 2.6, 3.5 heading, 4.5): fact 10 says to write "fixed in advance" and that it was not registered publicly.
- Du et al. 2018: the third author is printed "Gruber S"; the journal record has "Grubner" (fact 16).
- Table 7, row 2: the bound is −15.572, so "not below −15.57" is rounded inwards by 0.002 (fact 9 accepts −15.57).
- 2.2: "values with fewer" decimals means three in practice; "four decimals" means four or more. The TO DO on charge range and tolerances can be removed (facts 1, 2; code agrees).
- 2.1: the accurate-mass query also accepted HRESIMS and similar spellings, not only "HRMS"; the exact query strings for the TO DO are in notebook cells 40 and 118.

## Count
Checked: 545 numerals in the body (abstract to declarations, counted by pattern; number words were read as well) and 39 reference entries with a DOI, 584 in all. Affected by items 1 to 9: 13 occurrences. Matching: 571.
