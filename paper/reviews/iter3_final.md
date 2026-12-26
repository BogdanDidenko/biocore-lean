# Final reading before the manuscript goes to the author (iteration 3)

26 December 2026. Read in full: the brief, the facts file (its last section taken as final) and `manuscript.md`. To check numbers that the facts file does not give, also read: `REPORT.md`, `iter2_spotcheck.md`, `itc_findings.csv`, `tecrdb_cycles_recurated.csv` and the three Lean instance files. No analysis was run; percentages and sums were recomputed by hand. One shell `cat` was used to open the review prompt, before its tool restriction was known.

## Part A. Numbers

**No number in the manuscript differs from the final facts. No edit was made to `manuscript.md`.**

| Check | Result |
|---|---|
| Table 1 | 33,591 + 2,519 + 1,096 + 1,802 = 39,008; 1,492 + 195 + 115 = 1,802; 1,492 - (149 + 29 + 46 + 71) = 1,197 |
| Table 2 | 614 + 296 + 218 + 54 + 15 = 1,197; 625 + 196 + 89 = 910 |
| Table 3 | 16,581 + 181 + 1,069 = 17,831; 697 - (19 + 7 + 22) = 649 |
| Table 4 and text | 254 + 375 + 20 = 649; 217 + 288 + 16 = 521; 521 + 35 + 26 + 49 + 18 = 649; 212 + 211 + 185 + 41 = 649 |
| Table 6 | 7 + 6 + 3 + 3 + 99 = 118; 118 + 30 - 6 = 142; 57 + 19 = 76. The CSV gives 142 rows, 30 closure rows and 6 with both |
| Table 7 | Gaps, sources and spreads agree with the cycle table; each last-column value is the n-th root of the gap on the 0.05 grid; counts at f = 1.5, 2 and 3 are consistent |
| Table 8 | 8/141 = 5.7 %, 2/25 = 8.0 %, 7/109 = 6.4 %, 1/8 = 12.5 %, 353/3,943 = 9.0 % |
| Table 10 | RT ln K_d values and theorem bounds agree with `BindingTables.lean` |
| Percentages | 3.07, 21.5, 3.3, 3.64, 25.5, 5.7, 3.1, 0.56, 0.04 all follow from their counts |
| Not in the facts file, confirmed from sources | 13 rows from one article; the 14 rows come from two articles; 61.8 and 169 for cycles 117 and 183; pH 7.9 to 8.02 |

Abstract: about 199 words by my count, limit 200. The validation sentence will not fit without cuts.

Not checked: the rows of table 5 against the final mass and elemental-analysis CSVs (their arithmetic is right, and none shows a pattern that the last exclusion rules remove); numbers quoted from the literature; reference metadata. Optional wording: in section 2.1, "gave 2,176 articles" could read "2,176 identifiers (2,171 delivered)".

**One inconsistency between Methods and counts (not editable from the facts).** Section 2.4 says the interval is widened by the printed errors. In `itc_findings.csv` lines 33, 34 and 43 (header = line 1) the printed error of K_d exceeds K_d and the printed ΔG is too negative, so under that rule these rows should not fail. The spot check reports the same. The counts 118, 99, 57, 19, 7, 76 and 142, and probably the article counts, depend on this. The existing TO DO in section 2.4 covers it; it must be settled by program before submission.

## Part B. Ten sentences a referee would attack first

**1. Section 2.4:** "We took the stated temperature ±1 K, or the range 273.15–323.15 K if none was stated, and widened the resulting interval by the printed errors."
Why: at least three counted rows should pass under this rule (see Part A).
Replacement (add after it): "Three rows whose printed error exceeds the constant are counted on their central values. [TO DO: apply the rule to them and recount.]"

**2. Table 10 caption:** "their sum, −10.8, equals the value expected from K_d, so only the printed ΔG cell is off."
Why: the printed -67 is exactly ΔH - (-TΔS) = -38.9 - 28.1. "Only the cell is off" passes over the evident sign relation, and the closure check accepts the row for that reason.
Replacement: "their sum, −10.8, equals the value expected from K_d, whereas their difference, −67.0, equals the printed ΔG; this is consistent with a sign error in deriving ΔG."

**3. Section 3.3:** "so three printed quantities agree and only the printed ΔG differs."
Why: the same point for all 14 rows. They pass closure only with the entropy column read against its heading, the pattern that the next paragraph declines to count, and "A further 336 rows" does not say whether these 14 are apart from them.
Replacement: "so three printed quantities agree and the printed ΔG differs; these rows satisfy the closure check only with the sign of the entropy column reversed."

**4. Section 4.1:** "Such a difference does not bear on the identity of the compound."
Why: nothing in the audit establishes this; no spectrum or article was examined.
Replacement: "The print alone does not show whether such a difference bears on the identity of the compound."

**5. Section 2.8:** "No chemical judgement is needed to decide whether two numbers satisfy such an identity."
Why: deciding that two numbers should satisfy it needed judgement: the accepted readings, metals and selenium, sentences that qualify a value, table captions.
Replacement: "The identities are elementary, but deciding whether a printed number is subject to them needed judgement: which readings of a formula to accept, which sentences qualify a value and which captions explain a row."

**6. Abstract:** "Found values mostly agree with the printed calculation, as expected if only the formula string was altered."
Why: "only" and "altered" assert a cause that was not tested.
Replacement: "In 521 of these 649, the found values agree with the printed calculation, not the formula."

**7. Abstract:** "Of 39,008 calculated accurate masses, 1,197 (3.07 %) do not match the formula, as transcribed, under any of about one hundred readings."
Why: the headline rate rests on two readings of one text, with no independent recount and no validation.
Replacement: "Of 39,008 calculated accurate masses, 1,197 (3.07 %), transcribed twice from one text, match none of about one hundred readings."

**8. Section 4.5:** "Eleven of 26 matched cycles cannot hold if each constant lies within its matched records widened by a factor 1.5."
Why: the pH window alone allows about a factor 2, so seven of the eleven are not robust.
Replacement: add "Only four of them are refused at factors well above the factor of about 2 that the pH window alone allows."

**9. Section 4.6:** "A theorem cannot depend on a tolerance that is hidden in code."
Why: the premises were generated by code, and section 3.4 shows that the refusals reduce to an n-th root. A referee will ask what Lean adds.
Replacement: "The theorem states its bounds explicitly, so that a reader can see each tolerance; it adds no numerical result to the arithmetic."

**10. Section 1.5:** "We found no published count of any of the three; section 5 gives the limits of our search."
Why: many of the nearest works are marked "not read in full".
Replacement: "In two literature searches, which relied in part on works not read in full, we found no published count of any of the three."

## Part C. Verdict

Safe to show the author as a draft: numbers, tables and percentages are consistent with the final facts. Tell him about the three binding rows above. It is not ready to submit.

Blocking markers:
- **Author:** co-authors, affiliation, openTECR wording, ethics, contacting cited authors, release policy, Zenodo DOI, AI declaration, CRediT, interests, funding, acknowledgements.
- **Program:** recounts and recomputations (masses, error rule, chance level, sign rows, relations), losses and denominators, methods details, figures, deposit.
- **Reading:** unread works, incomplete references, two-person caveat review.
- **Validation:** all comparisons with the version of record.
