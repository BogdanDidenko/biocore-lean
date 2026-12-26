# Referee report, iteration 1

Manuscript: "Printed numbers that cannot hold together: an audit of calculated masses, elemental analyses, binding tables and equilibrium cycles, with machine-checked refusals"

Read completely: the manuscript, `literature_review.md`, `prior_art_round2.md`, `validation_plan.md`, `paper_facts.md`, `REPORT.md`, `itc_findings.csv` (158 rows), `tecrdb_cycles_recurated.csv`.
Read in part: `ea_findings.csv` (first 149 of 697 rows) and `hrms_findings.csv` (first 59 of 1,314 rows).
Not read: the audit code, the Lean sources, and the cited articles. All recalculations below were done by hand from the CSV files and must be repeated by program. Rows are cited by internal id only.

## 1. Summary

The paper recomputes derived numbers in 10,335 open-access texts and reports that 3.4 % of calculated accurate masses and 3.9 % of calculated elemental analyses do not match the printed formula, and that 135 and 30 binding-table rows violate two thermodynamic identities. It reports that 11 of 26 matched cycles of enzyme equilibrium constants cannot hold if each constant is within a factor 1.5 of its printed value, and that these cycles and five table rows are theorems checked by Lean. It also reports that the records its checks marked as suspect were not those that database curators later corrected.

## 2. Major concerns

### M1. The "confirmed" findings contain false positives made by the authors' own parser

**Claim.** "In the confirmed set the whole printed formula, including salts and solvates, had to be readable by a strict parser" (2.3); "697 of 1,069 flagged statements were confirmed" (3.2); "135 rows in 43 articles print a Gibbs energy that does not follow from the printed binding constant" (Abstract).

**Why it is not supported.** I found errors of reading in both sets.

*Binding tables.* 17 of the 135 rows come from one article (table id PMC4761961_68, rows ERaptR1 to ERaptR18). The constants are printed in the form "9.20E + 07" M⁻¹. The file gives an expected ΔG of −1.31 kcal/mol for that row, which is RT ln 9.20: the exponent was lost. With 9.20 × 10⁷ the expected value is −10.9, and the printed value is −10.96. The rows agree. The same holds for the other rows of the table (one of them, ERaptR13, prints ΔG with a positive sign, which is a different matter; ERaptR12 still fails closure). Two of these rows were also counted as "agrees if kcal is read as cal".

*Elemental analyses.* In the first 149 rows, five formulas contain a decimal number, and all five are false positives:

| Row | Formula as printed | Printed C, H, N (%) | My calculation (%) | Status in the file |
|---|---|---|---|---|
| E03836 | C18H19N3O3S0.7H2O (0.7 H2O) | 58.42, 5.55, 11.35 | 58.43, 5.56, 11.36 | no nearby formula |
| E03133 | C13H25N2O6.5S | 45.20, 7.29, 8.10 | 45.21, 7.30, 8.11 | no nearby formula |
| E07426 | C42H56N26O10(CF3CO2H)5.15(H2O)0.25(C4H10O) | 38.62, 4.12, 20.80 | 38.62, 4.12, 20.80 | not searched |
| E13707 | C7H11N3InCl2.1Br0.9O2 | 19.53, 2.58, 9.76 | 19.54, 2.58, 9.76 | "resolved" as O−2, S+1 |
| E14350 | C40H40Br4Cl2F6Gd0.005Y0.995N4O8PZn2 | 32.90, 2.76, 3.84 | 32.90, 2.76, 3.84 | "resolved" as H−1 + 0.25 CH3OH |

That is 5 of 149 (3 %) from one cause, visible without any PDF.

*Accurate masses.* The declared isotopologues are those of Br, Cl and B only. Selenium is missing. Row H17791 (three Se) differs by −1.9992, the spacing of ⁷⁸Se and ⁸⁰Se, and is filed as "Cl isotope 37 vs 35" although the formula has no chlorine. Row H29425 (one Se) differs by −5.9935, which is ⁷⁴Se against ⁸⁰Se once the electron mass is counted. Both are other isotopologues of the printed formula and not mismatches of it.

**Fix.** (a) Correct the parsing of decimal coefficients and of exponents with spaces, and add the isotopologues of Se, Sn, Si, S, Ge and Hg, or exclude those elements. (b) Rerun all counts, tables 1 to 5, the nearby-formula test, the abstract and the conclusion. (c) Have a person, or an independent program with its own parser, recompute every confirmed elemental analysis with a decimal, multiplier or bracket and every binding constant with an exponent. (d) Report how many findings each correction removed.

### M2. The second reading does not test the step that failed, and the validation plan would not test it either

**Claim.** "A finding is called *confirmed* if both readings agree on formula and value and the second transcription leads to the same class" (2.5); "Validation therefore means comparing the flagged characters with the publisher's version" (2.8).

**Why it is overstated.** Both readings used the same text, and the second transcription was passed to the same interpretation and arithmetic. Agreement shows only that the characters were copied alike. All cases in M1 passed it. Comparison of characters with the PDF would also pass them, because the characters are right and their interpretation is wrong. The planned precision would therefore be too high. The argument "No chemical judgement is needed" (2.8) holds for the identity but not for deciding what a printed string denotes, nor for setting aside 156 rows "for a caveat", which section 5 itself calls "a judgement".

The controls do not close the gap. They test whether passed statements are read alike, not whether flagged ones are true. For accurate masses, 1 of 220 controls did not compute as fine; its explanation is not given. The population from which controls were drawn (all unflagged, or only "fine") is not stated.

**Fix.** Replace "confirmed" by "read alike twice" in tables, abstract and text. Add to the validation a second question for each sampled item: does an independent calculation, made by hand or with an independent tool from the version of record, give the printed number? State which steps are independent and which are shared. Explain the one failed control. Limit the sentence in 2.8 to the identities. The article should not be accepted while its only evidence of precision is a check of 14, 18 and 5 items on the same text, made by the AI assistant (facts file, item 12).

### M3. The unit analysis in table 5 is wrong for at least nine further rows

**Claim.** "117 rows in 38 articles agree with the printed constant under no unit reading" (4.4); "agrees if kcal is read as kJ | 13" (table 5).

**Why it is not supported.**
- Table PMC10696883_36 (six rows, −29.1 to −41.0 "kcal/mol", no temperature stated): read as kJ, all six fall inside the interval that section 2.4 prescribes for unstated temperature (273.15–323.15 K), and within 0.5 kcal/mol of the value at 25 °C. They are counted as agreeing under no unit reading.
- Table PMC8138769_17 (three rows): the heading says cal/mol, and −7.6, −6.7 and −6.5 agree with the constant if read as kcal/mol. This direction was apparently not tested.
- Of the 13 rows "if kcal is read as kJ", six (PMC4005666_47) are the reverse: printed kJ, agreeing as kcal.

With M1, my count is about 118 rows failing the constant check in place of 135, about 93 under no unit reading in place of 117, and about 51 by more than 2 kcal/mol in place of 75.

**Fix.** Test all ordered pairs of J, kJ, cal and kcal with one rule, including tables without a temperature. Correct the row labels and all dependent counts.

### M4. Rules stated for binding tables are not the rules applied

**Claim.** "A row failed if the difference under both signs exceeded the printed errors, three times this rounding tolerance and 0.15 kcal/mol"; "A row failed if its ΔG lay outside this interval by more than 0.5 kcal/mol" (2.4).

**Why.** The facts file says 0.15 *in the table's energy unit* and 0.5 kcal/mol *from the expected value*. The first rule is about four times stricter in kJ and a thousand times stricter in cal: row PMC8556258_16 fails closure by 44 cal/mol, that is 0.044 kcal/mol. The second also changes membership: row PMC2718698_15 (0.53 from the expected value, with K_d 7.5 ± 1.0 μM) would pass the rule as printed. Two rows have a printed error larger than the constant (0.203 ± 5.607 μM and 4.35 ± 5.4 μM); widened by its error, K_d then has no positive lower bound, and no ΔG can be too negative. They are nevertheless counted.

**Fix.** Use one threshold in one unit, define the widening when the error exceeds the value, rerun, and print the exact rule.

### M5. "11 of 26 cycles" depends on an undisclosed choice

**Claim.** "26 of the 39 are distinct... at f = 1.5, 11" (3.4).

**Why.** The deposited file contains several condition windows per cycle. Cycle 183 has a closure gap of 168.7 at pH 7.77, and cycle 117 a gap of 61.8 at pH 8.0. Both have four reactions, so the threshold at f = 1.5 is 1.5⁴ = 5.06. By the rule in 2.6 both are refused, yet neither is in table 6. The counts 13, 11, 6 and 4 are reproduced only if a cycle counts as refused when it is refused in *every* window, that is, by its smallest gap. This is not stated. Counting any window gives, by my reckoning, 16, 13, 8 and 5.

The case also exposes a weakness of the premise. Cycle 183 passes f = 1.5 at pH 7.88 because the wider set of records for one reaction then spans a factor of about 380. The interval runs from the smallest to the largest record, so the more the laboratories disagree, the easier the cycle is to accept. The test has least power where the data are worst.

**Fix.** State the rule for windows, report both counts, and list every refused window. Report the width of each interval in table 6. Add a variant with one value per laboratory (for example the median) and state how many cycles change.

### M6. The tolerance of the cycles is not separated from known differences in condition

**Claim.** "The missing ionic strength and pMg are the likeliest reason" (4.5); pH matched within ±0.15 (2.6).

**Why.** The apparent constant of a reaction that releases one proton changes by a factor 10^ΔpH. Two records at opposite ends of the window can differ by 0.3 pH units, a factor of 2.0, which is larger than f = 1.5. Most reactions in table 6 are dehydrogenase reactions of this kind. In cycle 199 the records span pH 7.90 to 8.02, a factor of 1.3. This known effect is not corrected or mentioned as a cause. The explanation that is offered is not tested: free magnesium should matter little for cycles made only of dehydrogenases, and no estimate is given that ionic strength could produce gaps of 208 or 1,746.

**Fix.** Correct each constant to a common pH where the proton stoichiometry is known, or add the pH and temperature window to the tolerance, and report which of the eleven survive. Replace "likeliest reason" by "a possible reason" unless an estimate of size is supplied. State that the eleven cycles share records (38EUL/ADL in three to four, 55BLA/WRI3 in two, the pair 60NIR/JAK and 85HEA/CHU in two) and give the smallest number of records whose removal clears all eleven.

### M7. The interpretation of 305 elemental analyses invites an accusation that the data do not support

**Claim.** "The found values then agree with a calculation that does not belong to the formula, and the printed items alone do not explain this agreement"; "The laboratory report, or a corrected formula from the authors, would settle a single case" (4.3).

**Why.** After an introduction that cites the "openness to manipulation" of elemental analysis, a reader will take this as a hint of invented found values. The disclaimer that follows does not remove it. The group is also inflated by simple causes that the paper tests for masses but not here. Among the first 49 rows, 22 are "no nearby formula". Of these, two are parser errors (M1); six have a visible slip in the formula ("CI" for Cl, "Cl12" and "C12" where Cl2 fits, "H120", "H1", a missing count of H); and four differ in one element only while the others fit the formula (E06624, E02555, E00518, E15959), which points to one mistyped percentage. So more than half of this small block has an ordinary explanation. The section allows only two readings and omits this third one, a slip in a single printed percentage.

"Resolved" is overstated too. In E07211 the formula prints zero for O ("BN02"), and the test "resolves" it as N−1, S+1. Two correct formulas (M1) were also "resolved".

The chance test is too easy: percentages exchanged between unrelated compounds are usually far apart, so 6 of 659 does not show that a fitted candidate is the intended formula.

**Fix.** Add the slip classes and a "one element only" class. Use the molecular weight that many statements print in brackets as an independent arbiter of the intended formula; it is already in the context column. Say "a nearby formula fits" in place of "resolved". Add a harder null, for example percentages exchanged between compounds of the same article. Rewrite 4.3 around ordinary causes, delete the two quoted sentences, and drop the isolated count of 305 if the residue is small.

### M8. The accurate-mass rate is a function of about one hundred readings, and "fine" is not consistency

**Claim.** "3.4 %... do not match the printed molecular formula under any of about one hundred readings" (Abstract); "count only what remains under a generous set of conventions" (1.2).

**Why.** A statement labelled [M+H]⁺ is "fine" if it matches a sodium adduct, a dimer or a charge of −3. That is a contradiction on the page, yet it is counted as agreement. The ion label was extracted (`ion_as_printed`) but not used. The rate can therefore not be compared with Christmann's 9 % and 10 %, as section 4.2 admits, and no reader can tell how much each extra reading absorbs. Moreover, 1,096 statements (2.8 %), nearly as many as the findings, lie between 0.0016 and 0.011 and appear only in a table row. The explanation offered for them, rounding, cannot account for up to 0.011 in values printed to four decimals.

**Fix.** Give a cumulative table: statements accepted under (i) the printed ion with the electron mass, (ii) plus the electron mass ignored, (iii) plus neutral or ion formula, (iv) plus other adducts, (v) plus the rest. Give the rate for at least three tolerances, including one in ppm. Run a permutation control for accidental acceptance, as was done for the percentages. Give the rate also over judged statements (1,314 of 36,489 = 3.6 %).

### M9. Classes of accurate-mass findings are asserted more firmly than they were tested

**Claim.** "so the formula is the likely misprint" (3.1); "One digit differs | 55".

**Why.** When the found mass agrees with the printed calculated mass, an error of a single digit in the calculated mass is not the explanation. Rows H06044 (difference 100.0000) and H19357 (difference 50.0000) are in this class although the found mass agrees with the printed value. For other rows the ion label, not the formula, may be the slip (for example H30664, where the formula already contains Na and the mass lacks it). Some rows come from low-resolution work (H26978: "GC-MS, single quadrupole"; H15243: found 341.20), so the 222 average-mass statements are not all accurate-mass claims. This may explain part of the tenfold excess that section 4.2 leaves open.

**Fix.** Require for the digit classes that the found mass agrees with the reading and not with the print. Separate formula, ion label and mass as candidate sources of error. Drop statements that do not claim high resolution. Give the number of articles for each class.

### M10. The rates have no uncertainty and ignore clustering and selection

**Claim.** "About one in thirty calculated masses and one in twenty-five calculated elemental analyses in this corpus" (4.1); "the prevalence... of articles from many journals" (1.5).

**Why.** Findings cluster: a few tables supply many of the 135 binding rows (17 false ones from one table; at least 13 from one other article). One wild-type row is counted twice within an article (PMC11061236), and one appears in two articles (PMC4018254, PMC3962391). The corpus is the first hits of a search whose order is unknown. Accurate masses were read in all 7,611 first-round articles, so articles found through the calorimetry and elemental-analysis queries enter that denominator. "Prevalence" suggests a population that was not sampled.

**Fix.** Make the article the primary unit, with a bootstrap over articles for the statement rates. Give the distribution of findings per article, journal, publisher and year. Remove duplicate rows. Say "frequency in this corpus". Give denominators for the binding rows in the abstract. If the search order is by date or relevance, say so, and draw a random sample of the remaining 14,783 and 6,573 hits as a check.

### M11. "Pre-registered" is not true, and the negative result is stated without its power

**Claim.** "In a pre-registered test, database curators had not corrected our suspect records more often than others" (Abstract; also 1.5, 2.6, 3.5, 4.5); "the checks did not predict which records the curators would correct" (3.5).

**Why.** The list was fixed and hashed in a local file; nothing was registered (facts file, item 10). The four lists overlap: two are subsets of others. The rates correspond to about 8 of 141, 2 of 25, 7 of 109 and 1 of 8. For 7 of 109 a Wilson 95 % interval is roughly 3 to 13 %, which includes both no effect and a moderate enrichment over 9.0 %. The curators' aim was to check records against sources and to add conditions, so the outcome may not measure physical error at all.

**Fix.** Write "a comparison fixed in advance (list hashed locally, not registered)". Give counts, intervals and definitions of the lists. Conclude "no evidence of enrichment; an increase of up to about 1.4-fold is not excluded". State what kinds of change the re-curation made. In 4.5 remove the inference from this test to the cause of the failed cycles.

### M12. The added value of the proofs is overstated

**Claim.** "For a cycle, this replaces a judgement that a product of constants is 'too far' from one by a proof" (4.6); "A full build checks 20,632 theorems" (2.7).

**Why.** The refusal of cycle 199 is the inequality 14.52 > 1.5⁴ = 5.06. "Refused up to f" is the third or fourth root of the closure gap, rounded down to the grid. The judgement sits in f, not in the comparison, and the proof does not remove it. The build number concerns the whole library; sixteen instances belong to this paper. M1 shows where the risk lies: in reading, which the kernel does not touch.

**Fix.** Give the one-line inequality before the three-step proof in 3.6.1. Say plainly that the proof certifies an inequality that can be checked by hand, and that its benefit is the explicit list of premises. Replace 20,632 by the count of theorems used here. Move the second and third worked examples to the supplement.

### M13. Five named articles, not compared with the version of record

**Claim.** Table 7 names five articles by DOI; "The printed −67 results if the entropy term is subtracted a second time" (4.4).

**Why.** The authors themselves cite criticism of publishing unverified flags (1.1), and the plan excludes "public posting of findings paper by paper before validation". Table 7 does this for five articles, and Data accessibility says that the tables of results "are in" the public repository, with DOIs. The second row comes from a *sequential* binding model, whereas the theorem assumes "one site per constant"; elsewhere rows with such model caveats were set aside. Sentences on how a number may have arisen read as statements about the authors' work.

**Fix.** Compare these five rows with the publishers' versions before submission; this is a few minutes' work and removes the objection. Inform the corresponding authors, or replace the DOIs by codes. Replace the sequential-model row or justify the premise. Withhold the DOI-level lists until validation, or give them to editors and referees only, and make the Data accessibility statement agree.

### M14. Claims of absence rest on papers that were not read

**Claim.** "tested ΔG = ΔH − TΔS entry by entry and annotated failures, but published no count (Olsson et al. 2008) (not read in full)" (1.3); "We found none that compares the calculated values with the printed formula" (1.2); "the first published counts" (1.5).

**Why.** That a paper contains no count can be said only after reading it. The four "first" claims depend on Olsson 2008, Kandioller 2022, Du 2018 and Simons & Washburn, and none was read in full. `prior_art_round2.md` lists fields not searched, among them BindingDB, MOAD and PDBcal curation, chemistry errata, and PubMed Central against publisher PDF. The first two bear directly on claim (b). The wording "first published counts" does follow the project's own table; the evidence under it is what is missing.

**Fix.** Read the four works in full before submission, search the listed gaps, and until then write "we found no published count". No "(not read in full)" mark may remain in the submitted version: a referee will not accept a reference list of which the authors have read one item.

## 3. Minor concerns

1. Title: "cannot hold together" is stronger than the content for masses, where another convention may exist. "Printed numbers that disagree" would be exact.
2. Abstract: give 135 of 4,923 and 30 of 4,591; state that "confirmed" means two readings of one text; state the AI role.
3. 2.2: the two TO DO items are settled (charges −3 to +4 for the formula as it stands; tolerance 0.0016 for four or more decimals, 0.0026 for three). Add the readings up to [M+6H]⁶⁺ and say whether the tolerance applies to m/z or to mass.
4. 2.1: "Three queries for calorimetry gave 4,762 distinct articles" needs the overlap: 2,038 of them were already on disk, 2,724 were new.
5. 2.3: explain the limits 0.06 and 0.31, and give the number of flagged statements at 0.4, the limit in common use.
6. 3.2: the remaining 49 statements are 26 within 0.4 of both and 23 without a found value. All 130 controls agreed; 126 passed the strict parser and 4 could not be parsed by it. Those 4 are relevant to M1.
7. 3.2: "found agrees with the printed calculation" uses 0.4, while the printed calculation may differ from the formula by as little as 0.31. The 26 ambiguous cases follow from this; say so.
8. 3.3: say whether the 2,523 rows set aside are among the 9,394 rows read.
9. 3.3 and 4.4: "The numbers are consistent, and only the label is not" is too strong for 362 rows read by program only. The sign of the cells may equally be wrong. After M1, a count that rests on the program alone should not be reported as a result.
10. 3.1: "The denominator includes the statements that were not judged" should stand in the table caption.
11. 3.6.1: state the span of pH and temperature of the four records beside the premise of one common condition.
12. 4.7: "Such checks need no judgement about the chemistry" conflicts with the 156 rows set aside by judgement. The recommendations should mention false alarms, since the authors' own program produced them.
13. 1.2: "its value and its openness to manipulation have been discussed" is cited to works not read; keep to what their records support.
14. 2.5: state that the AI assistant assessed the caveats. Give prompts, dates and the exact model identifier. Say whether the reader model and the writer of the parser come from the same vendor, since they may share habits of reading.
15. 2.7: give Lean 4.36.0, Mathlib v4.36.0 and the commit.
16. Table 6: "Refused up to f" is the last refused point on a grid of 0.05; say so.
17. References: the third author of Du et al. is "Grubner" in the journal record; six entries lack authors or titles.
18. Declaration of AI use: the human author has not yet reviewed individual findings (facts file, item 15). The journal will need a true statement of human responsibility.
19. Style: "drive a perpetual loop" (heading 3.6.1) and "turn for ever" are more vivid than the rest of the text and suggest a claim about real mixtures.

## 4. What I would need to see to recommend acceptance

1. Corrected parsers and a full rerun, with a list of the findings removed (M1, M3, M4).
2. A validation against the version of record that includes an independent recalculation, with precision for each of the four tracks and recall from inserted errors (M2).
3. The cumulative table of readings and the tolerance analysis for accurate masses (M8), and article-level rates with intervals (M10).
4. The rule for condition windows, both counts of cycles, and a correction or allowance for pH (M5, M6).
5. Section 4.3 rewritten after the slip and one-element classes have been separated (M7).
6. "Pre-registered" removed everywhere (M11), the key prior art read (M14), and the five rows of table 7 checked against the publishers' versions (M13).

A smaller article that keeps the masses and elemental analyses, with corrected and validated counts, would already be sound and useful. The binding tables and cycles could follow as shorter sections.

## 5. Verdict

**Major revision.** The question is sound and the limits are mostly stated with care, but the headline counts contain demonstrable errors of the authors' own parsers, which the reported confirmation step did not catch and the planned validation would not catch.
