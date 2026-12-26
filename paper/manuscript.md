# Printed numbers that cannot hold together: an audit of calculated masses, elemental analyses, binding tables and equilibrium cycles, with machine-checked refusals

Working draft for *Royal Society Open Science* (chemistry). Status: skeleton with the numbers of the audit of 25 December 2026. Text in [square brackets] is a note to the authors, not manuscript text.

**Authors.** Bogdan Didenko¹ [co-authors to be decided: at least one practising chemist for the manual check]
¹ Lviv Polytechnic National University, Lviv, Ukraine [confirm department and e-mail]

## Abstract

[Target: 200 words. Draft.]

Derived numbers printed beside the data they derive from can be checked without repeating any experiment. We audited four kinds of such numbers. In 10,335 open-access articles, 1,314 of 39,008 calculated accurate masses (3.4 %; 575 of 2,601 articles) are not the mass of the printed molecular formula under any of about one hundred readings of ion, adduct, charge and isotope, and 697 of 17,831 calculated elemental analyses (3.9 %; 377 of 1,414 articles) are not those of the printed formula. For 268 of the 697 a formula one to three atoms or one solvent molecule away reproduces the printed values, which identifies a misprinted formula. In calorimetric binding tables, 135 rows in 43 articles print a Gibbs energy that does not follow from the printed binding constant, and 30 rows in 21 articles violate ΔG = ΔH − TΔS under either sign convention. In a curated collection of enzyme equilibrium constants, 11 of 26 thermodynamic cycles at matched conditions cannot hold if every constant is within a factor 1.5 of its printed value. Cycle and binding refusals are stated as theorems checked by the Lean kernel. A pre-registered test found that our suspect database records were not corrected by curators more often than others. [One sentence on the manual validation once done.]

**Keywords:** data quality; characterisation data; isothermal titration calorimetry; thermodynamic consistency; proof assistant; meta-research

## 1. Introduction

[Draw on `literature_review.md`. Four paragraphs.]

1. Recomputation audits work and find substantial rates (statcheck, GRIM, Seek & Blastn, image screening). They were accepted when flags were verified by people.
2. In chemistry the accurate-mass audit exists (Christmann 2024, one journal's Supporting Information). Elemental analysis is debated as a measurement; nobody has counted calculated values that contradict the formula. Binding tables and equilibrium collections are discussed as measurement error or are fitted; nobody has counted identity violations.
3. What a proof assistant adds: a refusal is a statement with its premises (tolerance, standard state, temperature range) and holds for every value within the bounds. Prior Lean work in chemistry formalises theory, not audits.
4. Contributions, stated narrowly: (i) prevalence under the most generous reading, across journals; (ii) first counts for elemental analysis, binding tables and cycles; (iii) machine-checked refusals; (iv) a pre-registered negative result.

## 2. Methods

### 2.1 Corpus
- Europe PMC searches on 25 December 2026, open access with full text: accurate mass ("HRMS" … "calcd for"; first 3,000 of 17,783 hits), elemental analysis ("Anal. Calcd for"; first 1,500 of 8,073), calorimetry (three queries; 4,762 distinct), plus two small sets not analysed (fermentation balances, respiratory quotient). Full texts through the PubMed Central full-text service; 10,335 delivered, 64 with empty text. SHA-256 of every text and retrieval time: `data/text_snapshots_manifest.csv`.
- [Flow diagram: searched → delivered → with statements → parsed → flagged → second reading → confirmed.]
- Limits to state here: not a random sample; main text only, no Supporting Information; PubMed Central rendering, not the version of record.

### 2.2 Accurate mass
- Statement = "calcd/calculated for ⟨formula⟩ … ⟨mass⟩". Readings accepted: formula as it stands with charge −3…+4; neutral molecule with about forty adducts, with and without electron mass; dimers; other Br/Cl/B isotopologues. Tolerance 0.0016 (four decimals) or 0.0026.
- Classes for the rest: average mass printed as exact mass; differs by a small group from a declared reading; one digit differs; two digits transposed; no reading. Differences of 0.0016–0.011 are counted and not pursued. Formulas with isotope labels are not judged; metals are excluded from the confirmed set.

### 2.3 Elemental analysis
- Statement = "Anal. calcd for ⟨formula with salts/solvates⟩: C, …; H, …; N, …". Standard atomic weights; flagged if any element differs by more than 0.31 percentage points; fine within 0.06.
- Nearby-formula test: 1,548 candidates per statement (up to three atoms changed among C, H, N, O, S, Cl, Br, F; or one of ten solvent/acid molecules in amounts 0.25–2; or both for single-atom changes); a candidate fits if every printed percentage is within 0.05. Chance level by swapping the percentages between statements.

### 2.4 Binding tables
- Tab-separated tables with a ΔG column and at least one of ΔH, K_d, K_a. Units and scale factors read per column. Two checks: closure ΔG = ΔH − TΔS under both signs (tolerance = sum of half-units of the last printed digits); ΔG against R T ln K with the stated temperature ±1 K, or 273.15–323.15 K when none is stated, widened by the printed errors. "Major" = beyond printed errors and more than 0.5 kcal/mol (constant) or more than three times the rounding and 0.15 (closure). Rows with several values in a cell or irregular headers are set aside. A mole-fraction (55.5 M) reading is accepted.

### 2.5 Second reading
- Every flagged statement or table was transcribed again by a language model (Claude Sonnet 5.6) given only the sentence or the table with its caption, not told what was flagged, mixed with unflagged controls (220 mass, 130 elemental analysis). A finding is confirmed if both readings agree on formula and value and the reader's own transcription gives the same class. For tables the reader also recorded the stated temperature and caveats; caveats were curated by hand [to be redone by two people with a written rule].
- [State model, version, prompts; deposit prompts and outputs.]

### 2.6 Equilibrium cycles
- TECRDB as re-curated (Zenodo 10.5281/zenodo.25105599), 3,959 records, 501 reactions. Cycles of three or four reactions with records at matched temperature (±2.5 K) and pH (±0.15). Premise: each constant lies between the smallest and largest matched record widened by a factor f. Report the minimal f at which each cycle becomes possible.
- Pre-registered test on the original release (Zenodo 10.5281/zenodo.5495826): suspects by cycles and by between-laboratory disagreement, fixed (SHA-256 of the list) before comparison with the re-curation.

### 2.7 Machine-checked statements
- Library, version, commit. Theorems: `not_fromSpeciesValuesWithin_of_spontaneous_loop` (conservation, direction, state function); `no_temperature_of_too_negative`, `no_temperature_of_too_small` (bounds on R T ln K with ln K certified by powers of rational bounds on e). Instances: eleven cycles, five table rows. Axioms: propext, Classical.choice, Quot.sound only.

### 2.8 Manual validation [NOT DONE: see `validation_plan.md`]

## 3. Results

### 3.1 Accurate mass
| | Statements | Articles |
|---|---|---|
| Parsed | 39,008 | 2,601 |
| Fine under some reading | 33,591 | |
| Isotope label, not judged | 2,519 | |
| Differ by 0.0016–0.011 | 1,096 | |
| Flagged | 1,802 | |
| Confirmed by second reading | 1,314 (3.4 %) | 575 (22 %) |

Confirmed classes: no reading 721; average mass 222; small group 301; one digit 55; transposed 15. In 728 of the 1,022 "no reading" and "small group" cases the found mass is within 10 ppm of the printed calculated mass. Controls: 219 of 220 fine from the reader's transcription.

### 3.2 Elemental analysis
17,831 statements in 1,414 articles; 1,069 flagged; 697 confirmed in 377 articles (3.9 %; 27 %). Found values agree with the printed calculation and not with the formula in 555. Nearby-formula test: 268 resolved (186 articles; unique candidate in 161), 399 not, 30 not searched (brackets). Chance level 6 of 659. Among the 555: 227 resolved, 305 not, 23 not searched.

### 3.3 Binding tables
9,394 rows in 1,227 articles; 2,523 set aside. Constant check on 4,923 rows (733 articles): 135 rows in 43 articles confirmed; 13 match if kcal is read as kJ, 5 as cal; 117 rows in 38 articles under no unit reading; 75 rows in 22 articles by more than 2 kcal/mol. Closure check on 4,591 rows (682 articles): 30 rows in 21 articles. Sign convention: 362 rows in 96 articles close only with the sign opposite to the heading (single reading). Set aside after the second reading: 156 rows in 59 articles.

### 3.4 Equilibrium cycles
202 small cycles; 39 with matched conditions; 26 distinct. Refused at f = 1.25: 13; 1.5: 11; 2: 6; 3: 4. Minimal factors of the eleven: 6.45, 5.9, 4.0, 3.0, 2.35, 2.15, 1.95, 1.9, 1.85, 1.8, 1.55. [Table with reactions and references.]

### 3.5 Pre-registered test
Base rate of records changed or removed by the re-curation 9.0 % (353 of 3,943); among suspects 5.7 % (n = 141), 8.0 % (n = 25), 6.4 % (n = 109), 12.5 % (n = 8). No enrichment.

### 3.6 Machine-checked refusals
[Table: eleven cycles and five rows with the premise of each.]

## 4. Discussion

- What the rates mean: inconsistency of print, not of experiment; mostly the formula is the misprint (found agrees with calculated). No claim about misidentified compounds or about conduct.
- Comparison with Christmann 2024: different definition (we accept conventions), different corpus; the average-mass discrepancy to be explained.
- Elemental analysis: 305 unresolved cases where found agrees with a calculation the formula cannot produce. State both readings; say that the test covers small changes only.
- Binding tables: three different phenomena (heading sign, unit label, genuine mismatch); typical mechanism where "TΔS" holds ΔS-like values and ΔG = ΔH − "TΔS".
- Cycles: the negative result; unknown ionic strength and pMg; why a minimal factor is the right report.
- What the kernel adds and what it does not.
- Recommendations for authors, referees and journals: compute calculated values from the formula at typesetting; print the ion formula; print ΔG from K.

### Limitations
[From REPORT section 7; add the manual validation outcome.]

## Ethics
No human or animal subjects. [If authors are contacted as part of validation, seek an ethics opinion first.]

## Data accessibility
Code, the Lean library and the tables: GitHub `BogdanDidenko/biocore-lean` and a Zenodo deposit [to be made; includes the text snapshots]. [Decide how finding-level tables are released: see README.]

## Declaration of AI use
[Draft, to be made exact.] Claude (Anthropic) was used to write and run the extraction and checking code, to perform the second reading of flagged statements, to write Lean proofs (all checked by the Lean kernel) and to draft text. The authors reviewed all results and take responsibility for the content.

## Authors' contributions
[CRediT.]

## Conflict of interest declaration
[ ]

## Funding
[ ]

## Acknowledgements
[ ]

## References
[From `literature_review.md`; journal style at the end.]
