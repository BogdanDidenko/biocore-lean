# Methods referee report, iteration 2 (statistics and reproducibility)

Read in full: the brief, paper_facts.md, manuscript.md (506 lines), REPORT.md and validation_plan.md. The extraction code, CSV files and Lean sources were not examined. Items below about "not told" refer to the text; some may be answered by the code. paper/reviews/iter2_spotcheck.md did not exist when I looked.

## Priority findings

1. The manuscript still has the pre-revision elemental-analysis numbers (section 0).
2. The Methods do not describe several steps that produce headline numbers: the exclusion of 149 "qualified" mass statements, the extraction and comparison of found values (10 ppm, 0.4 points), the two-parser rule, and the caveat rule for tables.
3. The planned validation cannot by itself support the rates: comparing characters does not test interpretation, and the unflagged samples are too small to bound missed errors.
4. "Changed by curators no more often than others" is worded as equivalence. Only "no difference detected" is supported, against a baseline that should be restricted to eligible records.
5. REPORT.md (25 December) says the audit branch is "Not pushed". The Data accessibility statement says the code is in the public repository. Check this before submission.

## 0. Older numbers still in the manuscript (paper_facts.md, B2, G, H)

| Place | Manuscript | Should be |
|---|---|---|
| Abstract | 678; 3.80 %; 366 articles | 671; 3.76 %; 362 |
| 1.5, item 2 | 3.80 % | 3.76 % |
| 2.3 | one "strict parser"; decimal-subscript rule | two independently written parsers; kept only if both find no reading of the formula within 0.31 |
| 3.2 text | 678 of 1,069; 366 articles | 671; 362 |
| 3.2 median | "about 3", TO DO | 3.08; remove TO DO |
| 3.2 metals | 92 | 90 |
| 3.2 TO DO on E03836, E07426 | open | resolved (seven statements removed); remove |
| Table 3 | 678 (3.80 %); 366 (25.9 %) | 671 (3.76 %); 362 (25.6 %) |
| Found-value paragraph | 544 of 678; 35; 26; 51; 22 | 540 of 671; 35; 26; 51; 19 (sum 671) |
| Table 4, all findings | 678; 258; 395; 25 | 671; 258; 393; 20 |
| Table 4, found = calculation | 544; 221; 304; 19 | 540; 221; 303; 16 |
| 4.3 | 395; 304 | 393; 303 |
| Table 8, list C interval | 3.1–12.7 %, TO DO | 3.2–12.7 %; remove TO DO; add Fisher p values |
| 4.1 TO DO | article-level intervals open | intervals available (section 2); distribution per article still open |
| 3.2 chance level | 6 of 659, from the set of 697 | still not recomputed; keep marker or recompute |

paper_facts.md item I says the marker for an independent recount of the 1,268 mass statements stays. I find no such marker in the manuscript. Add it, and say in 3.1 that only the elemental analyses were recomputed by a second parser.

## 1. Reproducibility: what a reader is not told

**2.1 Corpus**
- Exact query strings, filters (article type, dates, open-access flag), sort order and paging. "First 3,000 hits" cannot be repeated without the order.
- The hit count of the first calorimetry query is given only as the number of articles; the second-round queries and the two smaller sets have no query and the smaller sets no size.
- How duplicates between sets were removed.
- 22 of 7,633 first-round articles were not delivered (REPORT.md). The text omits this.
- Which endpoint and format were downloaded, and how XML became text: tables, superscripts, subscripts, minus signs, special characters.
- Whether the hashed texts will be deposited. A hash detects a change but does not restore the text.

**2.2 Accurate mass**
- The recognition pattern: text window, sentence splitting, several masses in one statement, how "calculated" is told apart from "found", deduplication of repeated statements.
- The full list of adducts, the isotope masses and electron mass used, which charges combine with which adducts and with the dimer, and how many atoms may be another Br, Cl or B isotope.
- Tolerance for values with fewer than three decimals; whether limits are inclusive; whether it applies to m/z.
- The 0.011 limit: whether it applies to all decimal places. It is in effect the flag threshold, but 2.2 introduces it only as "not pursued".
- The metal list; how an isotope symbol is detected.
- **The rule "the sentence itself qualifies the value" (149 statements removed) is absent from Methods.** State the criteria and who applied them.
- Class definitions: the list of small groups, the tolerance per class, the atomic weights for average mass, the order of assignment.
- Extraction of the found mass and the 10 ppm rule are absent from Methods.

**2.3 Elemental analysis**
- Recognition pattern; table of atomic weights and its version; minimum number of elements; rounding and inclusiveness at 0.06 and 0.31.
- Grammar of the two parsers (dot, lost separator, fractions, bracketed solvates, abbreviations, look-alike letters).
- Extraction of found values and the 0.4 rule are absent from Methods.
- Counts of the second reading (agreed, differed, unclear), and how many of the 1,069 each later step removed. At present only 1,069 to the final number is given. Give the same flow as for masses.
- The second reading had to agree on percentages; say whether it also had to agree on the formula.
- Nearby-formula test: the list of ten molecules, the list of amounts, what "three atoms changed" counts. I could not reconstruct 1,548 from the text (net changes of one to three atom units among eight elements alone give 832, and the amounts are not listed).
- Exchange of percentages: number of repetitions, random or fixed pairing, seed, pairing rule (the other statement's elements must occur in the formula).

**2.4 Binding tables**
- How a binding table, its columns, units and scale factors are recognised.
- How the stated temperature is obtained (program or second reader).
- How printed errors widen the interval (on K, on ΔG, or both), what happens when none is printed, the value of R.
- Definition of "several values in one cell" and "irregular headers", and whether the 2,523 rows are inside the 9,394.
- Rule for confirming a row after the second reading (what must agree). There are no unflagged controls for tables; say so.
- Whether the 156 set-aside rows remain in the denominators 4,923 and 4,591. If they do, numerator and denominator are selected differently.
- The rule that yields the 336 opposite-sign rows.

**2.5 Second reading**
- Prompts, exact model identifier, dates, batching, settings. A language model is not deterministic, so the outputs must be deposited; the audit can then be re-run from them but the reading itself cannot be exactly repeated.
- How controls were drawn (random, seed, strata); criterion for "unclear"; normalisation used to decide that two formulas or masses "agree".
- The caveat rule. "Case by case" by an AI assistant cannot be repeated. Deposit the decision and reason per row.

**2.6 Cycles and fixed-in-advance test**
- How reactions and species are identified (direction, water, protonation states, cofactors); the cycle enumeration algorithm; whether matching is pairwise or about a centre; records without temperature; definition of "distinct".
- Definitions of "laboratory", "matched conditions" for the lists, "fails by more than a factor 5", "closes".
- How records are matched between releases (3,943 and 4,013 records) and what counts as "changed" (which fields, rounding).

**2.7 and deposit**
- Library commit; whether extraction and checking scripts are in the repository; software versions of the scripts.
- The finding lists are withheld from the public until validation. A reader therefore cannot check any individual finding outside the formal theorems. State this as a limit on reproducibility.

## 2. Statistics

### 2.1 Wilson 95 % intervals

With z = 1.96, p = k/n, centre = (p + z²/2n)/(1 + z²/n), half-width = z·√(p(1−p)/n + z²/4n²)/(1 + z²/n).

| Rate | k/n | p (%) | centre ± half (%) | Interval (%) |
|---|---|---|---|---|
| Mass, statements | 1,268/39,008 | 3.25 | 3.255 ± 0.176 | 3.08–3.43 |
| Mass, articles | 569/2,601 | 21.9 | 21.92 ± 1.59 | 20.3–23.5 |
| Elemental, statements | 671/17,831 | 3.76 | 3.773 ± 0.279 | 3.49–4.05 |
| Elemental, articles | 362/1,414 | 25.6 | 25.67 ± 2.27 | 23.4–27.9 |
| Constant, rows | 118/4,923 | 2.40 | 2.434 ± 0.429 | 2.01–2.86 |
| Constant, articles | 42/733 | 5.7 | 5.96 ± 1.69 | 4.3–7.7 |
| Closure, rows | 30/4,591 | 0.65 | 0.695 ± 0.237 | 0.46–0.93 |
| Closure, articles | 21/682 | 3.1 | 3.34 ± 1.32 | 2.0–4.7 |
| No unit reading, rows | 99/4,923 | 2.01 | 2.048 ± 0.394 | 1.65–2.44 |
| No unit reading, articles | 36/733 | 4.9 | 5.15 ± 1.58 | 3.6–6.7 |
| Elemental, found = calculation not formula | 540/671 | 80.5 | 80.30 ± 3.00 | 77.3–83.3 |
| Mass, found = calculated (two classes) | 685/977 | 70.1 | 70.03 ± 2.87 | 67.2–72.9 |
| Nearby test, chance | 6/659 | 0.91 | 1.20 ± 0.78 | 0.42–1.97 |

The first eight agree with paper_facts.md item G. None of these intervals is in the manuscript.

- "Either finding, 142 rows in 59 articles" has no denominator. Give the number of rows and articles on which at least one check was possible, or give no rate.
- For 11 of 26 cycles (nominal Wilson 25.5–61.1 %) I advise no interval: it is a complete enumeration of one database, and the cycles share records.
- The intervals describe sampling variation only. They do not include false positives, misses, or the choice of readings and tolerance. Say this next to them.

### 2.2 Clustering

- Articles contribute on average 15.0 mass statements and 12.6 elemental analyses (39,008/2,601; 17,831/1,414), and each article with a finding has on average 2.2 and 1.9 (1,268/569; 671/362). Statement-level Wilson intervals are therefore probably too narrow. Use a bootstrap that resamples articles for the statement-level rates.
- Article-level rates mean "at least one finding", which grows with the number of statements per article. Give findings per article and do not read 22 % or 26 % as a per-statement risk.
- Binding rows: one article has 13 rows and two measurements are printed twice. Lead with the article-level rates.
- Records in the fixed-in-advance test also cluster by article and reaction, so its p values assume an independence that does not hold.

### 2.3 Denominators

- Mass: the denominator includes 2,519 statements not judged and all metal and selenium formulas, although these can never be findings. 1,268/36,489 = 3.48 % removes only the first group. Count the eligible statements after all exclusions.
- The 195 read differently, 115 unclear and 1,096 small differences count as non-findings. The headline rate is conservative in this respect only; say so.
- The second reading disagreed or was unclear for 310 of 1,802 flags (17.2 %), against 9 of 220 controls (4.1 %). Parsing problems concentrate among flags, which matters for the expected precision. Report this.
- Table 1 and its flow add up (33,591 + 2,519 + 1,096 + 1,802 = 39,008; 1,492 − 149 − 29 − 46 = 1,268).

### 2.4 Fixed-in-advance test

The counts give the following. The suspects should be compared with the other records, not with a base rate that includes them.

| List | Suspects | Others | Risk ratio (95 %, log method) | Fisher p (facts) |
|---|---|---|---|---|
| A | 8/141 = 5.7 % | 345/3,802 = 9.1 % | 0.63 (0.32–1.23) | 0.23 |
| A-strong | 2/25 = 8.0 % | 351/3,918 = 9.0 % | 0.89 (0.24–3.4) | 1.0 |
| C | 7/109 = 6.4 % | 346/3,834 = 9.0 % | 0.71 (0.35–1.47) | 0.49 |
| A and C | 1/8 = 12.5 % | 352/3,935 = 8.9 % | 1.40 (0.22–8.8) | 0.53 |

Example for A: SE(ln RR) = √(1/8 − 1/141 + 1/345 − 1/3802) = 0.347; ln 0.625 = −0.470 ± 1.96 × 0.347.

As a check on p I used a binomial approximation with rate 0.0895: list A gives lower tail P(X ≤ 8) = 0.108 plus upper tail P(X ≥ 17) = 0.124, so 0.23; "A and C" gives 1 − 0.9105⁸ = 0.53; A-strong observes the modal count, so 1.0. These agree with the stated values.

- Supported: no difference detected. Not supported: equality. Change the Abstract and 1.5 item 4 ("no more often than other records").
- "For list C an increase of up to about 1.4 times is not excluded" picks the narrowest case. From the Wilson limits against 9.0 %, A-strong allows 2.8 times and "A and C" 5.3 times.
- Approximate power to detect a doubling (9 % to 18 %, two-sided 0.05, normal approximation): A about 0.9, C about 0.85, A-strong about 0.4, "A and C" negligible. Say that the last two are uninformative.
- Wrong baseline: a record can enter list A only if another laboratory measured the reaction at matched conditions, and list C only if it lies on a cycle. Such well-studied records may be changed at a different rate. Compare with eligible non-suspects (needs a count not given).
- No correction for four overlapping lists is needed for a null result, but say that they are not four independent tests.
- State the outcome and the test as fixed before the release was opened only if they were; the facts establish this for the lists.

### 2.5 Permutation "chance level"

The text says a candidate fitted 6 of 659 exchanged statements. What this measures is how often a formula near A reproduces the percentages of an unrelated compound B. Those percentages are usually far from A's, often farther than any candidate can reach. The real findings are near misses (median 3.08 points). So the null is too easy, and 0.9 % against 258/671 = 38 % overstates how specific a fit is. A better null keeps the size of the discrepancy: move the difference (printed minus formula) of another finding onto this formula, or exchange within one article. Until then, call it "the rate for unrelated percentages", not "how often a candidate fits by chance" (2.3). State that 1,548 candidates per statement are tried. Recompute on the 671.

### 2.6 Other comparisons

- 4.2: average masses are 222/39,008 = 0.57 % against 42/101,883 = 0.041 %, a ratio of 13.8, not "about ten". The units also differ (statements after a second reading against measurements). Say "more than ten times" and note this.
- Table 7 arithmetic checks: every "refused up to f" equals the n-th root of the gap rounded down to 0.05, and the counts 11, 6 and 4 at f = 1.5, 2 and 3 follow. The counts at f = 1.25 (13) cannot be checked from the table.
- The number of cycles refused depends on f, on the matching windows and on the condition rule. A small table of counts over windows and f would be a more honest headline than one pair of numbers.

## 3. Definitions: Methods against Abstract, Results, Discussion

1. **Binding calorimetry.** Abstract says "tables of binding calorimetry". The selection rule in 2.4 (a ΔG column and ΔH, K_d or K_a) does not require calorimetry. Either add the criterion or say "binding tables".
2. **Found values.** Abstract: "Found values mostly agree with the printed calculation". No definition in Methods. For masses it was computed only on two classes (977 of 1,268; 291 omitted): 685/977 = 70 %, or 685/778 = 88 % of those with a found value. For elements 540/671 = 80 %, or 540/652 = 83 %. State the base used.
3. **Twice-read finding.** Defined as "a second transcription led to the same result". The actual rules differ by track: masses also pass the qualification, metal and selenium filters; elements need two parsers; binding rows pass an AI judgement on caveats. Define per track.
4. **Refusal.** Defined as a proof. In 3.4 the counts "refused" at f = 1.25, 2 and 3 are program results; only those at 1.5 are theorems. Use "fails" for program results.
5. **"May deviate by a factor 1.5".** The premise is the range of matched records widened by 1.5 on each side, at the single most favourable condition. The Abstract and 4.5 ("a factor 1.5 per constant") read as a deviation from one printed value. 3.6.1 says "of its printed value", which holds for single-record cycles only.
6. **"Under none of about one hundred conventions".** The findings also exclude differences up to 0.011, so the operative criterion is not the 0.0016/0.0026 tolerance. Say so where the tolerance is defined.
7. **"Are not those of the printed formula".** Operationally: differ by more than 0.31 points under every reading that two parsers can construct. Carry "as we read it" (used in 4.3) into the Abstract or define it once in Methods.
8. **"No more often than others"** (Abstract, 1.5) against Methods and 3.5, which compare with the base rate of all records.
9. **2.3 and 5** speak of one strict parser and rules added after inspection; update to two parsers and say that the exclusion rules are post hoc (selenium, decimals, exponents).

## 4. Validation plan

**As described.** 200 mass and 150 elemental findings, all binding findings (one row per table), equal numbers of unflagged statements, two blind readers against the PDF, Wilson intervals, κ, seeded errors, and (only in the manuscript, not yet in validation_plan.md) an independent recalculation.

**Not adequate yet, for these reasons.**
- Character comparison measures transcription fidelity. The three parser faults found in round 1 (selenium, decimal subscripts, exponents with spaces) involved correct characters and would have passed. The independent recalculation, including a reading of the sentence or caption for qualifications, must be part of the primary outcome.
- Unflagged samples are too small. Even with 0 errors in 200 the Wilson upper limit is 3.84/203.84 = 1.9 %, and in 150 it is 2.5 %. These are of the order of the rates being reported (3.25 %, 3.76 %), so recall is not bounded. For ±0.5 points at a miss rate of 1 % about 1,520 statements are needed (3.8415 × 0.01 × 0.99/0.005² = 1,521).
- Excluded groups are not sampled: 1,096 small differences, 149 qualified, 195 and 115 lost at second reading, isotope-labelled, and the dropped elemental flags. Draw a sample from each.
- Seeded errors give recall only for statements the program already recognises and only for the error types chosen. Add a hand search of a random set of articles for all statements, to measure the recognition step.
- "One row per table" leaves rows unchecked. There are at most 142 finding rows: check all of them. A census has no sampling error for this corpus.
- Allow for clustering: sample articles first, or bootstrap by article.
- Freeze the code (commit) before drawing samples, and state what happens to the rates if faults are found (correct, recount, draw a new sample).
- "Blind" is limited: a reader can often see a mismatch. Ask readers only to transcribe, and let a program compare.
- State how the headline will be adjusted (for example raw rate × precision, with the interval of precision), and keep this separate from recall.

**Sample size for ±3 points on a precision** (n₀ = 3.8415 p(1−p)/0.03² = 4268 p(1−p); finite population n = n₀/(1 + (n₀−1)/N)):

| Expected precision | n₀ | Mass, N = 1,268 | Elemental, N = 671 |
|---|---|---|---|
| 0.50 (worst case) | 1,068 | 580 | 413 |
| 0.80 | 683 | 445 | 339 |
| 0.90 | 385 | 296 | 245 |
| 0.95 | 203 | 176 | 157 |

The planned 200 and 150 give, at a precision of 0.90 with the finite-population correction, about ±3.8 and ±4.2 points (at 0.50: about ±6.4 and ±7.1). They reach ±3 only for the mass sample if precision is 0.95. I suggest 300 mass and 250 elemental findings. These are simple-random-sample figures; clustering raises them.

## 5. Remaining [TO DO] markers, ranked

### A. Block submission and need more than an hour
1. Validation (Abstract, 2.8, 4.1, 4.2 on the 222 average masses, 4.6, 5).
2. Independent recount of the 1,268 mass statements (marker missing, see section 0).
3. Compare the five named rows with the version of record, read the five articles, inform authors (Table 10 note).
4. Author's review of findings and final AI declaration with responsibility.
5. Read in full or remove the works marked "not read", first those behind the novelty statements.
6. Public repository, commit and Zenodo deposit; confirm the release policy (the decision is quick, the preparation may not be).
7. Written caveat rule and repetition by two people (2.5).
8. Citable source for the openTECR practice, or delete the sentence (quick if deleted).

### B. Can be settled by the authors in about an hour, provided the logs and files exist
- Remove the three resolved markers: median, E03836/E07426, Table 8 intervals; and the article-interval part of 4.1.
- Query strings and hit order (2.1); supplementary table of readings and the m/z statement, class order (2.2); rule for large printed errors (2.4).
- Model identifiers, dates, prompts, outputs (2.5); commit hash (2.7).
- Explain the one remaining control; say whether 2,523 is part of 9,394.
- Recompute the chance level and the 336/83 sign count (one program run each; otherwise delete the sentences).
- Co-authors, department and e-mail, ethics, CRediT, conflicts, funding, acknowledgements.
- Reference details: three arXiv entries, Manoj, Simons and Washburn, Du et al. pages, two TECRDB records; source of the Hartgerink criticism.

### C. Improve the paper; need analysis, not strictly blocking
- pH-corrected or window-inclusive cycle count (4.5): I rank this first here, since only four refusals are robust without it.
- Rate as a function of readings and tolerance, including ppm (3.1): second, because the headline rate is a function of both.
- Flow diagram (Figure 1; I would treat it as required), year and publisher table, Figures 2 and 3.
- Recount of small groups and typing slips; visible slips and one-element cases in 4.3; kinds of re-curation change.
