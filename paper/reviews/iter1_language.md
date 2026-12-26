# Copy-edit review, iteration 1 (language)

Reviewer: copy editor (language only). Read: /home/claude/audit/paper_brief.md and paper/manuscript.md in full. The science, the numbers' sources and the validation status were not judged. Arithmetic in the text was checked only for internal consistency (table sums, percentages, the worked examples in 3.6), not against the sources in the brief.

Counts of items: list 1 = 68, list 2 = 16, list 3 = 18, list 4 = 13, list 5 = 8 (sentences of the abstract), list 6 = 12, list 7 = 6.

Abstract word count (current text, excluding the marker "[TO DO: validation, one sentence, within the limit of 200 words]"): **187**. Including the marker: 198.

---

## 1. Sentences that are unclear, ambiguous, too long, or hard for a non-native reader

1. **Abstract, sentence 2:** "We audited four kinds of such numbers, three of them in 10,335 open-access articles." Problem: it suggests that all three article-based checks covered all 10,335 articles. Masses were parsed in 2,601 articles and elemental analyses in 1,414; the fourth kind (cycles) comes from a database, not from articles. Rewrite: "We audited four kinds of derived numbers printed beside their source data, in 10,335 open-access articles and a curated database."

2. **Abstract, sentence 3:** "do not match the printed molecular formula under any of about one hundred readings." Problem: "readings" is not yet defined and the sentence does not say that the readings are permitted conventions. Rewrite: "do not match any of about one hundred permitted readings of the printed formula."

3. **Abstract, sentence 8:** "In a pre-registered test, database curators had not corrected our suspect records more often than others." Problem: "had not corrected" reads as a claim about curators' behaviour. The test asked whether suspect records were corrected more often. Rewrite: "In a pre-registered test, records that our checks marked as suspect were not corrected by curators more often than other records."

4. **1.1:** "Audits of this kind are established outside chemistry." Rewrite: "Audits of this kind are well established in other fields."

5. **1.1:** "Work on more than 3,400 articles, with manual checking, identified 712 that contained at least one wrongly identified sequence." Problem: "Work on" is vague. Rewrite: "A study of more than 3,400 articles, with manual checking, found 712 with at least one wrongly identified sequence."

6. **1.1:** "after one journal followed up 59 flagged articles, 41 were corrected and 5 were retracted." Problem: "after" reads as a time relation, and the sentence has two subjects. Rewrite: "When one journal followed up 59 flagged articles, 41 were corrected and 5 were retracted."

7. **1.2:** "Crystal structures are validated by program." Rewrite: "Crystal structures are checked by software."

8. **1.2:** "checks made at submission for five journals revealed significant problems in roughly one-third of nearly 1,000 articles per year." Problem: "significant" can be read as a statistical term. Rewrite: "... revealed serious problems in about one-third of the nearly 1,000 articles submitted each year."

9. **1.2:** "an early program compared the items of a pasted characterisation paragraph with one another". Problem: unclear what "the items" are. Rewrite: "an early program checked the characterisation data in a pasted experimental section for internal consistency."

10. **1.2:** "The audit of accurate masses is therefore not new. We extend it ... and count only what remains under a generous set of conventions." Problem: "therefore" does not follow from the previous sentence, and "generous" is an evaluative word for a set of accepted readings. Rewrite: "Audits of accurate masses are thus not new. We extend them to the main text of many journals and count only what remains under a broad set of conventions."

11. **1.2:** "In the two years 30 % and 28 % of the measurements were inconsistent, mainly because the mass of the electron had not been treated as the format requires." Problem: the two rates are not tied to the two years. Rewrite: "In 2023 and 2024 the rates of inconsistent measurements were 30 % and 28 %, respectively, mainly because ..." (state the years in the order of the rates, after checking the source).

12. **1.2:** "For elemental analysis the debate concerns the measurement." Rewrite: "For elemental analysis, the debate concerns the measurement itself."

13. **1.2:** "concluded that the agreement within ±0.4 % which most journals demand is not supported by the performance of the method". Problem: long relative clause; "supported by" is an odd subject for a method's performance. Rewrite: "concluded that the performance of the method does not support the ±0.4 % agreement that most journals require."

14. **1.3:** "Measurements on standards lead to similar caution about the precision that is reported". Rewrite: "Studies with standards urge similar caution about the reported precision."

15. **1.3:** "The identity that joins ΔG, ΔH and TΔS also correlates their errors, so that apparent compensation between enthalpy and entropy is weaker evidence than it seems." Problem: the "so that" clause is long and the main clause is hidden. Rewrite: "The identity that joins ΔG, ΔH and TΔS also correlates their errors. Apparent compensation between enthalpy and entropy is therefore weaker evidence than it seems."

16. **1.3:** "Users of the collection treat inconsistency by fitting." Rewrite: "Users of the collection handle inconsistency by fitting."

17. **1.3:** "A different question, whether a database reproduces the affinity given in the source article, has been studied for protein–protein complexes." Problem: "reproduces" is ambiguous. Rewrite: "... whether a database agrees with the affinity printed in its source article ..."

18. **1.4:** "Work on chemistry in the proof assistant Lean verifies theory or software." Problem: the subject is unclear. Rewrite: "Work that applies the Lean proof assistant to chemistry verifies theory or software."

19. **1.4:** "We found no refutation of published numbers that had been checked by a proof assistant." Rewrite: "We found no case in which a proof assistant had refuted published numbers."

20. **1.5, item 4:** "the records that our cycle and laboratory comparisons marked as suspect were not those that curators later corrected." Problem: it overstates the result (section 3.5 reports a rate comparison, not an absence). Rewrite: "the records that our cycle and laboratory checks marked as suspect were not corrected by curators more often than other records."

21. **2, opening:** "Law S is the second law in the form that a reaction runs only down its Gibbs energy." Rewrite: "Law S is the second law of thermodynamics in the form that a reaction proceeds only in the direction of decreasing Gibbs energy."

22. **2, opening:** "so that the Gibbs energies of reactions, and hence their equilibrium constants, come from values that belong to the species." Rewrite: "so that the Gibbs energies of reactions, and hence their equilibrium constants, are determined by the Gibbs energies of the species."

23. **2, definitions:** "A *refusal* is a finding for which it is shown that no values within declared bounds satisfy the laws." Rewrite: "A refusal is a finding for which it is proved that no values within the declared bounds satisfy the laws."

24. **2.1:** "Two small further sets, on fermentation balances and on respiratory quotients, were retrieved but give no result in this article." Rewrite: "... were retrieved but yield no results in this article."

25. **2.2:** "A statement was recognised by the pattern "calcd for" or "calculated for", a molecular formula, and a mass." Rewrite: "A statement was recognised when it contained the pattern "calcd for" or "calculated for", a molecular formula and a mass."

26. **2.2, bullet 3:** "dimers;" Problem: a fragment that a reader cannot parse as a reading. Rewrite: "the formula taken as a dimer (two copies of it);"

27. **2.2:** "because rounding and different tables of masses may contribute to them." Rewrite: "because rounding and differing tables of atomic masses may account for them."

28. **2.4, closure:** "A row failed if the difference under both signs exceeded the printed errors, three times this rounding tolerance and 0.15 kcal/mol." Problem: a list of three thresholds with no statement of whether the test uses the largest of them or their sum. Rewrite: "A row failed if the difference under both signs exceeded the largest of three limits: the printed errors, three times the rounding tolerance, and 0.15 kcal/mol." (Check the sentence against the code before use.)

29. **2.4, constant:** "where R is the gas constant, T the absolute temperature and K_d is expressed in units of the standard concentration, 1 mol/L" Problem: a list of definitions with a missing verb and a comma splice. Rewrite: "where R is the gas constant, T is the absolute temperature, and K_d, expressed in units of the standard concentration (1 mol/L), ..."

30. **2.4, constant:** "We used the stated temperature ±1 K, or the range 273.15–323.15 K if none was stated" Rewrite: "We took the temperature as the stated value ±1 K, or as the range 273.15–323.15 K if none was stated."

31. **2.4, constant:** "A row was accepted if it agreed after conversion to the mole-fraction standard state, in which the concentration of water, 55.5 mol/L, is the reference." Problem: "accepted" reads as the opposite of "failed". The sentence is about rows that had failed. Rewrite: "A row that failed was accepted if it agreed after conversion to the mole-fraction standard state, in which the reference concentration of water is 55.5 mol/L."

32. **2.5:** "the flagged items were mixed with unflagged controls: 220 for accurate mass and 130 for elemental analysis." Problem: the numbers are controls, not flagged items. Rewrite: "Unflagged controls were mixed in: 220 for accurate mass and 130 for elemental analysis."

33. **2.6:** "A *thermodynamic cycle* is a set of reactions that, run in suitable directions, changes the amount of no species." Rewrite: "... that, run in suitable directions, leaves the amount of every species unchanged."

34. **2.6:** "must give one." Rewrite: "must multiply to one."

35. **2.6:** "The constants are apparent constants K′, which hold at a given pH." Rewrite: "The constants are apparent constants K′, which apply at a fixed pH."

36. **2.6:** "Slightly above this factor the cycle becomes possible." Problem: "possible" is not defined here; the test is about refusal. Rewrite: "Slightly above this factor the cycle is no longer refused."

37. **2.6:** "We also asked whether such checks predict what curators correct." Rewrite: "... predict which records curators correct."

38. **2.6:** "The premise is ours: the records used print no uncertainty." Rewrite: "The premise is ours, because the records print no uncertainties."

39. **2.7, cycles:** "Suppose also that at some composition every reaction of the loop would run down its Gibbs energy, in its direction in the loop, for all constants within the bounds (law S)." Problem: the scope of "for all constants" is unclear. Rewrite: "Suppose also that there is a composition at which, for every choice of constants within the bounds, each reaction of the loop would run down its Gibbs energy in its direction in the loop (law S)."

40. **2.7, binding rows:** "shows that a printed ΔG is too low for every K_d above a stated bound and every temperature up to a stated maximum." Problem: the subject of "for every" is unclear. Rewrite: "shows that no K_d above a stated bound, and no temperature up to a stated maximum, gives the printed ΔG, which is too low."

41. **2.7:** "The logarithm of K_d is bounded by a whole number" Rewrite: "... bounded by an integer".

42. **3.1:** "The denominator includes the statements that were not judged." Problem: it is unclear which denominator is meant for the 3.4 % rate. Rewrite: "The denominator of 3.4 % includes the statements that were not judged."

43. **3.1:** "Of these, 33,591 were fine under some reading and 1,802 were flagged." Rewrite: "Of these, 33,591 were consistent with some reading and 1,802 were flagged."

44. **3.1:** "An informal check by eye of 14 random confirmed statements, made on the PubMed Central text, found 13 real mismatches and one doubtful sentence." Problem: "real" claims that the mismatches were checked against the publisher's version, which has not been done. Rewrite: "... found 13 mismatches and one doubtful sentence in the PubMed Central text."

45. **3.2:** "Metals occur in 99 of the confirmed statements." Rewrite: "Metals are present in 99 of the confirmed statements."

46. **3.2:** "After the percentages had been exchanged between statements, a candidate fitted in 6 of 659 cases, so chance explains very few of the resolved statements." Problem: the denominator "659 cases" is not explained. Rewrite: "In the control in which percentages were exchanged between statements, a candidate fitted in 6 of 659 statements, so chance accounts for few of the resolved statements."

47. **3.3:** "They were read by the program only." Problem: "read" is used elsewhere for the second reading by the language model. Rewrite: "Only the program read these rows."

48. **3.6.1, Law C:** "Each reaction also conserves carbon, nitrogen, oxygen and phosphorus. Hydrogen is not counted, because the buffer supplies it at fixed pH." Problem: "it" can refer to the buffer or to hydrogen. Rewrite: "Each reaction also conserves carbon, nitrogen, oxygen and phosphorus. Hydrogen is left out of the count, because the buffer supplies hydrogen ions at fixed pH."

49. **3.6.1, Law S:** "where the upper sign belongs to the first species of each pair." Problem: the list of ∓ and ± values is hard to read. Rewrite as a table with one row per species and its natural logarithm of activity, for example: 2-propanol −0.526; acetone +0.526; homoserine +2.192; aspartate 4-semialdehyde −2.192; NAD +0.509; NADH −0.509; NADP +1.158; NADPH −1.158. (Check each sign against the Lean source before use.)

50. **3.6.1, Law E:** "The four steps would then turn for ever, driven at every step, and convert nothing. If the constants came from Gibbs energies of the species, the energy changes around a closed loop would add to zero, and they could not all be negative." Rewrite: "The four steps would then run round the loop indefinitely, each driven forward, and convert nothing net. If the constants came from Gibbs energies of the species, the Gibbs energy changes of the four steps would sum to zero, so they could not all be negative."

51. **3.6.1:** "The library also contains the opposite statement for a wider premise" Rewrite: "The library also contains the converse, for a wider premise: ..."

52. **3.6.2:** "a number just below e" Rewrite: "a rational number just below e".

53. **3.6.2:** "The Gibbs energy can then not lie below −0.0019873 × 373.15 × 17 = −12.61 kcal/mol." Rewrite: "The Gibbs energy then cannot be lower than −0.0019873 × 373.15 × 17 = −12.61 kcal/mol."

54. **3.6.2:** "A more negative value would need a tighter constant or a temperature above the boiling point of water." Rewrite: "A more negative value would need a smaller K_d, or a temperature above the boiling point of water."

55. **3.6.2, premises:** "K_d is at least 0.1 μM, which lies much further from the printed value than the printed error" Rewrite: "K_d is at least 0.1 μM, a value far outside the printed error of 0.48 ± 0.04 μM."

56. **3.6.3:** "if K_d were allowed to be as large as 1 μM, the certificate would fail." Problem: "certificate" is not defined; the rest of the text says "proof" or "theorem". Rewrite: "... the proof would fail."

57. **4.1:** "For the accurate masses the evidence often points to the formula: where a found mass within 10 ppm of the calculated one is printed, the simplest account is that the calculation used the intended formula and an error entered when the formula was typed, converted or typeset." Problem: a long sentence with stacked hedges. Rewrite: "For accurate masses, the printed formula is the likely source of the error: where a found mass within 10 ppm of the calculated value is printed, the simplest account is that the calculation used the intended formula and that the formula was mistyped, converted or typeset incorrectly."

58. **4.1:** "The rates do not measure misidentified compounds, and they do not measure conduct." Rewrite: "... and they do not measure research misconduct."

59. **4.3:** "A nearby formula resolves 227 of them, and 23 were not searched." Rewrite: "A nearby formula explains 227 of them; 23 were not searched."

60. **4.4:** "The third is a true mismatch between numbers: 117 rows in 38 articles agree with the printed constant under no unit reading, and 30 rows in 21 articles violate closure under either sign." Problem: "true" implies validation that has not been done; "agree with the printed constant" is loose. Rewrite: "The third is a mismatch between printed numbers that persists under every unit reading: 117 rows in 38 articles do not match their printed constant under any unit reading, and 30 rows in 21 articles violate closure under either sign."

61. **4.4:** "The printed −67 results if the entropy term is subtracted a second time." Rewrite: "The printed −67 results from subtracting the entropy value again: −38.9 − 28.1 = −67.0."

62. **4.4:** "A table that prints K_d, ΔH and one correctly labelled entropy term already determines ΔG twice, and comparing the two values would reveal every pattern described here." Rewrite: "A table that prints K_d, ΔH and one correctly labelled entropy term gives two values of ΔG by two routes. Comparing them would reveal every pattern described here."

63. **4.5:** "If failed cycles or disagreement between laboratories mainly marked errors of transcription" Rewrite: "... mainly marked transcription errors".

64. **4.5:** "we report how large the tolerance must be before a cycle becomes possible" Rewrite: "we report the tolerance at which a cycle is no longer refused".

65. **4.7:** "Referees and editors can ask for a consistency check in place of a visual inspection." Rewrite: "... instead of visual inspection."

66. **5, sampling and version:** "Extraction from Supporting Information at scale is feasible, as a database of NMR spectra shows" Problem: "as ... shows" attributes a general feasibility claim to one database. Rewrite: "Extraction from Supporting Information at scale appears feasible; the NMRexp database of 3.3 million spectra is one example."

67. **5, missed cases:** "values between the lower and the upper limits of tolerance" Rewrite: "values whose difference lies between the two tolerance limits".

68. **Declaration of AI use:** "to write the Lean proofs, all of which were checked by the Lean kernel, to search the literature and to draft the text of this article." Problem: "all of which" can be read as referring to the literature search or the drafting. Rewrite: "to write the Lean proofs (all of them checked by the Lean kernel), to search the literature and to draft the text of this article."

---

## 2. Terms used before definition, with two meanings, or with two names for one thing

1. **"first law" (1.3):** "The component-contribution method yields estimates that respect the first law." The manuscript defines Law C, Law S and Law E, and "first law" is never defined. Use "law C" if the meaning is conservation of atoms and charge, or define "first law" if it is meant differently.

2. **Symbols in the abstract:** ΔG, ΔH, TΔS and "Gibbs energy" appear in the abstract before any definition. Define them at first use (the abstract is the first use), or define them in the introduction before the abstract's claims are needed.

3. **"matched conditions" and "thermodynamic cycles" (abstract):** both are used before section 2.6 defines them. Define at first use in the abstract, or give a short gloss.

4. **"refusal" (abstract and title):** the abstract and title use "theorems" and "refusals" before the Methods define "refusal". Define once in the abstract or drop from the title.

5. **TECRDB and openTECR (1.3):** TECRDB is not expanded. "openTECR project" is introduced without explanation of its relation to TECRDB. Expand the first and explain the second.

6. **pMg and ionic strength:** both appear first in Table 8 (section 3.6) and in 3.6.1, with ionic strength never defined and pMg defined only in 4.5. Define both at their first use.

7. **"nominal masses" (1.2):** not defined. Define as masses expressed as whole numbers, or cut the term.

8. **"adducts", "dimers", "isotopologues" (2.2):** used as technical terms without gloss, except "adducts". Gloss "dimers" and "isotopologues" at first use.

9. **NMR (5):** used without expansion first in section 5 (and in the reference title). Expand at first use.

10. **Two names for one step:** "second reading" (2.5, 3.1), "second transcription" (2.5), "the second reader's own transcription" (3.1), and "the second reading ... by a language model" (5). Choose "second reading" and define it once.

11. **Two names for one program:** "program", "pipeline" (4.1) and "classifier" (4.2) are used for the same automatic check. Use "program" throughout, or define the other terms.

12. **"calculated" vs "theoretical":** "calculated values" throughout, but "theoretical ones" in 1.2 for the same quantity. Use "calculated".

13. **"read" vs "parsed":** "The program read 39,008 statements" (3.1) and "Parsed" in Table 1. Use one term.

14. **"suspect", "flagged", "finding", "statement", "record", "row":** "flagged" is used for the automatic output, "finding" for a confirmed item, "suspect" for records in 2.6 and 3.5, and "row" for table entries. State the mapping once, in section 2, and keep the terms fixed.

15. **Units and thresholds:** "mass units" (2.2) vs "Da" elsewhere, and "%" vs "percentage points" for the same kind of threshold (2.3, 3.2). Use one unit per quantity and define each threshold at first use.

16. **"ppm":** used in 2.2 and 4.1 without definition. Define as parts per million at first use.

---

## 3. Inconsistencies of notation, units, symbols, number formatting, spelling, tense

1. **TECRDB size:** 1.3 says "about 400 reactions", 2.6 says "501 reactions" for the re-curated release. State the release and the count for each.

2. **Article counts in 2.1:** "It delivered 10,335 articles, 64 of them with empty text." Then "Binding tables were sought in all 10,335". State whether the 64 empty texts are in the 10,335 or excluded.

3. **Calorimetry articles in 2.1:** "Three queries for calorimetry gave 4,762 distinct articles" and "The second gave 2,724 further articles on calorimetry". Explain the gap (overlap with the first round, or a cap).

4. **Agreement thresholds:** 0.06 and 0.31 percentage points (2.3), 0.05 percentage points for the nearby-formula test (2.3), "within 0.4" with no unit (3.2 and 4.3), and "within 0.10 %" (1.2). Use one unit and state each threshold's role.

5. **Section 3.2 and 4.3:** 3.2 says "The other 399 statements are discussed in section 4.3". Section 4.3 discusses 305 statements (plus 23 unsearched), not 399. Correct the cross-reference or the count.

6. **Table 8 and Table 6:** Table 8 gives the premise "Records: those of table 6". Table 6 lists only the eleven refused cycles, but the premise applies to all 26 matched cycles. Change to "those of the 26 matched cycles (section 3.4)". Table 8 is also never cited in the text.

7. **Cycles containing glutamate (3.4):** "The glutamate reaction ... occurs in cycles 119, 113, 16 and 114". Table 6 also lists cycle 66 with glutamate. Add 66 or write "for example".

8. **pH of cycle 199:** 3.6.1 gives "pH 7.9 to 8.02", but Table 6 gives "7.9". Show the range in Table 6, or give the same value in both places.

9. **Reaction arrows:** 3.6.1 uses "⇌" and Table 6 uses "=". Use one symbol.

10. **Subscript formatting:** K_d and K_a are written with underscores, which the Markdown renders as literal characters. Use K_d and K_a with proper subscripts in the final file, and check the same for ΔH, TΔS and K′.

11. **Table 2 notation:** "two H (34), H (26)" should read "2 H" or "H₂" and "H" consistently; also "an exchange between H⁺ and Na⁺" is clear.

12. **"table" vs "Table":** the text uses "table 1", "table 3", "table 4", "table 6", "table 7", and the captions use "Table 1." etc. Use "Table" in both places.

13. **Capitalisation of "law":** "Law C" and "Law E" at the start of sentences, but "(law C)", "(law S)" in 2.7 and 3.6.1. Use "law" in lower case throughout, except at the start of a sentence.

14. **Number style:** the abstract has "Eleven cycle results" and "11 of 26 thermodynamic cycles" in consecutive sentences. Elsewhere, "four kinds", "five table rows", "eleven refusals" alongside "11 of 26", "5 binding tables", "13 real mismatches". Adopt one rule (for example, spell out numbers below ten, and use numerals for counts in the Results) and apply it everywhere, including the abstract.

15. **Table 6 numbers:** "1,746", "263.9", "27.92", "6.575" use different decimal places and a thousands separator in some cells but not others. Use one format per column.

16. **Table 7 DOIs:** the source column uses "[doi:10.xxxx](https://doi.org/...)" while the reference list uses "(doi:...)". Use one form.

17. **Citation names:** inline "Chirico et al. 2013" vs the reference "Chirico RD *et al.*"; "Simons & Washburn" vs "Simons, Washburn."; "Manoj et al., arXiv" vs "Manoj *et al.* 2026". Make the names identical in both places.

18. **Model name:** "Claude Sonnet 5.6" (2.5) and "Claude (Anthropic)" (Declaration). Use the same identifier in both places.


---

## 4. Hype, filler, hedging stacks, rhetorical flourishes, process sentences

1. **3.6.2:** "The argument is short." Filler. Delete.

2. **3.6.1:** "The mixture is a device of the proof; nobody needs to prepare it." Rhetorical. Rewrite: "The mixture is a device of the proof and need not be prepared."

3. **3.6.3:** "The refusal also depends on its premise, as it should:" Rhetorical flourish. Rewrite: "The refusal depends on its premise."

4. **4.7:** "The inconsistencies described here can be prevented at little cost." Unsupported and promotional. Rewrite: "Most of the inconsistencies described here can be avoided with simple checks."

5. **6 (Conclusion):** "The checks are simple enough to be made before publication." Mildly promotional. Rewrite: "The checks use only arithmetic and can be run before publication."

6. **1.2:** "a large audit already exists." Use "an extensive audit already exists" or "an audit already exists".

7. **5, main text only:** "although most characterisation data are published there" is a general claim with no citation. Hedge ("much characterisation data are published there") or cite a source.

8. **5:** "and would be a natural extension." Filler. Delete "natural".

9. **1.1:** "Two lessons from this work shaped our design." Process sentence. Rewrite: "Two lessons from this work inform our design."

10. **Table 7 caption:** "The source articles were not read in full; the tables were." Process note. Move to the Methods or delete (see L7 item 2).

11. **Repetition of "We found no":** 1.2 ("We found none that compares"), 1.3 ("We found no published count" twice), 1.4 ("We found no refutation"), 3.5 ("We found no enrichment"). Vary the wording and keep the sentences that report the search.

12. **Hedging stack, 4.4:** "Such a pattern is expected if the entropy column holds values of another quantity or on another scale and ΔG was computed from that column." Rewrite: "Such a pattern would arise if the entropy column held values of another quantity or on another scale, and ΔG was computed from that column."

13. **Evaluative adjective, 2.2 and 1.2:** "generous" (1.2 and 4.2) describes the authors' own choice of readings. Use "broad" or describe the set.

---

## 5. Abstract: word count and whether each sentence is needed

Word count: 187 words excluding the marker; 198 including "[TO DO: validation, one sentence, within the limit of 200 words]". The validation sentence, when written, must be short, or the abstract will exceed the 200-word limit of the brief.

1. **Sentence 1 ("Derived numbers printed beside the data they come from can be checked without repeating an experiment.", 16 words):** needed as the framing, but it can be merged into sentence 2 to free words (see the proposed abstract below).

2. **Sentence 2 ("We audited four kinds of such numbers, three of them in 10,335 open-access articles.", 14 words):** needed for scope; the scope is misleading (see L1 item 1). Replace.

3. **Sentence 3 (accurate masses, 26 words):** needed. Shorten "under any of about one hundred readings" to "any of about one hundred permitted readings" (see L1 item 2).

4. **Sentence 4 (elemental analyses, 31 words):** needed. The clause "for 268 of them a slightly different formula reproduces the printed values" is the nearby-formula result and is worth keeping, but it is the first place a reader meets "slightly different formula", so keep it.

5. **Sentence 5 (binding tables, 37 words):** needed. Define ΔG, ΔH and TΔS in brackets, which adds about six words, or define them in the introduction and accept an undefined symbol in the abstract.

6. **Sentence 6 (cycles, 30 words):** needed. Define "thermodynamic cycles" and "matched conditions" (about four words), and replace "every constant is within a factor 1.5" with "each constant may differ from its printed value by at most a factor of 1.5".

7. **Sentence 7 (Lean theorems, 17 words):** needed; it states the one novelty that is machine-checked. "These eleven refusals and five of the binding rows" should become "Eleven cycle results and five binding-table results" (refusal is defined only in the Methods).

8. **Sentence 8 (pre-registered test, 16 words):** needed as the honest negative result, but its wording is ambiguous (see L1 item 3). Replace.

Proposed abstract (without the marker): 187 words. Sentence 1 is merged into sentence 2, so the count is the same as the current draft after the replacements above, with definitions added and the validation sentence still to come.

> We audited four kinds of derived numbers printed beside their source data, in 10,335 open-access articles and a curated database. Of 39,008 calculated accurate masses, 1,314 (3.4 %) in 575 of 2,601 articles do not match any of about one hundred permitted readings of the printed formula. Of 17,831 calculated elemental analyses, 697 (3.9 %) do not match the printed formula; for 268 of these a slightly different formula reproduces the printed values. In binding tables, 135 rows in 43 articles report a Gibbs energy (ΔG) that does not follow from the printed binding constant, and 30 rows in 21 articles violate ΔG = ΔH − TΔS (enthalpy ΔH, entropy ΔS, temperature T) under either sign convention. In a curated database of enzyme equilibrium constants, 11 of 26 thermodynamic cycles at matched conditions cannot hold if each constant may differ from its printed value by at most a factor of 1.5. Eleven cycle results and five binding-table results are theorems checked by the Lean proof assistant. In a pre-registered test, records that our checks marked as suspect were not corrected by curators more often than other records. [TO DO: validation, one sentence]

Count of the proposed text without the marker: 187 words. Any validation sentence must fit in the remaining words, so it should be at most about 12 words, or one clause of the test results should be cut.

---

## 6. Headings, table captions, reference list

1. **Title:** "Printed numbers that cannot hold together: an audit of calculated masses, elemental analyses, binding tables and equilibrium cycles, with machine-checked refusals" is long and uses "refusals" before definition. Shorter option: "Printed numbers that cannot hold together: an audit of calculated masses, elemental analyses, binding tables and equilibrium cycles".

2. **Heading levels:** "#### 3.6.1" to "#### 3.6.3" are level-4 headings, while every other subsection of Results is level 3. Keep, or promote them and say why.

3. **Heading wording, 3.6.2 and 3.6.3:** "too negative" and "not negative enough" describe the theorems that the Methods (2.7) name "too low" and "too small". Use one set of words.

4. **Table 1, 3, 5 headers:** empty top-left cells. Add a label such as "Quantity", or leave the cell blank but say so in the caption.

5. **Table 4 and Table 3:** "Found agrees with printed calculation, not with formula" is a long column header. Shorten to "Found agrees with calculated value, not formula" with a note in the caption.

6. **Table 6 caption:** the second sentence ("They show which records enter a cycle; ...") is useful but belongs in the body text. The caption should say what the columns are.

7. **Table 7 caption:** "The source articles were not read in full; the tables were." Process note. Also the DOIs in Table 7 lack the "(not read in full)" mark, which brief rule 4 requires where the papers are not read in full. Either add the marks or state the reading once in the Methods.

8. **Table 8:** the caption "Premises common to the theorems on cycles." is accurate, but the table is placed after the binding-table section and is never cited (see L3 item 6).

9. **Reference list, format:** the in-text citations are author–year, while the list has no numbers. Check the journal's reference style; Royal Society journals normally number references in the order of citation.

10. **Reference list, incomplete entries:** "Du B ... 2018 ... *Biophysical Journal*. (doi:...) [TO DO: volume and pages ...]"; "Simons, Washburn. 2026 Preprint ... [TO DO: initials and title]"; "arXiv:2509.01130. Preprint on reactors in Lean." and the other two arXiv entries begin with the arXiv number, not the authors. Order and format them like the other entries.

11. **Reference list, "et al." form:** "Velazquez-Campoy A *et al.*", "Chirico RD *et al.*", "Wang J-J *et al.*" have initials and italics; "Manoj *et al.* 2026 Preprint" and "Anaya J. 2016 ... Preprint." differ in how the preprint status is shown. Use one pattern for preprints.

12. **Reference list, TECRDB entries:** "TECRDB, original release used here. Zenodo. (doi:...)" has no creators, year or title. Complete them (already a TO DO).

---

## 7. Leftover notes and markers not of the form [TO DO: ...]

1. **Process notes inside citations:** about a dozen citations carry "(not read in full; cited statement checked in the full text)" (for example 1.1, 1.2, 1.3). The phrase "cited statement checked in the full text" is a process note, not a reading mark, and it sits oddly with "not read in full". Remove it from the body, and keep only the marks that brief rule 4 requires. Record the checks in the validation plan, not the manuscript.

2. **Table 7 caption:** "The source articles were not read in full; the tables were." Process note (see L4 item 10 and L6 item 7). Remove from the table caption.

3. **Marker wording, 1.3:** "[TO DO: citable source for this practice, now known from GitHub issues]". The form is correct, but "now known" refers to a past state. Reword: "[TO DO: citable source for this practice; currently known only from GitHub issues]".

4. **Marker wording, 2.8:** "[TO DO: validation. ... The plan in `validation_plan.md` is to be registered first ...]". The form is correct, but the marker quotes an internal file name. Strip the file name when the marker is replaced.

5. **Marker wording, abstract:** "[TO DO: validation, one sentence, within the limit of 200 words]". The form is correct; delete "within the limit of 200 words" once the sentence is written, since the limit is a rule for the writer and not for the reader.

6. **Internal path in the text:** 2.1 gives `data/text_snapshots_manifest.csv` as the place where hashes are listed. This is a deposit path, not a note, but confirm that the file will exist in the public repository before submission.

Checked: every other marker in the manuscript has the form [TO DO: ...]. I found no bare "TODO", "XXX", "??" or HTML comments.
