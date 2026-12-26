# Iteration 2: copy-editing and format check of paper/manuscript.md

Reviewer: final copy editor and format checker (read-only check; no edits made to the manuscript).

Sources read in full: /home/claude/audit/paper_brief.md; paper/manuscript.md (506 lines, read in two passes with no part skipped); paper/references_verified.json (all records). Not read, because the task did not name them: literature_review.md, prior_art_round2.md, validation_plan.md, and the sources of truth listed in the brief. Consequences: the "(not read in full)" marks, the novelty wording (brief rule 5), and the arXiv preprints (brief rule 4, which allows only preprints named in prior_art_round2.md) could not be checked against those files. They are listed below as unverified.

Numbers were recomputed by hand where stated. Nothing was checked against the audit outputs.

---

## (1) Reference list against references_verified.json

### 1a. Entries that match (authors, year, journal, DOI)

All entries with a DOI in the JSON match the in-text citation and the reference list on first author, author list, year and journal, except the items in 1b. The JSON entries for the 1b items are the same records.

### 1b. Mismatches and points to confirm

1. **Du et al. 2018, 10.1016/j.bpj.2018.04.030.** The JSON `authors` field is a malformed string ("Du; Zhang; Grubner et al."), so the six-author list in the reference cannot be checked against this record. The third author is "Grubner" here and in the JSON record, but "Gruber" in the JSON record of the preprint 10.1101/289918 (not cited). Volume and pages are missing (already marked TO DO). Confirm the author spelling and list from the publisher's page.
2. **Fritzemeier et al. 2017, 10.1371/journal.pcbi.1005494.** Authors, year and journal match. The JSON carries a publisher notice of type "new_version" for this DOI. Check that the cited article is the current version.
3. **Adams et al. 2004.** The JSON journal string contains "&amp;". This is an encoding artefact in the JSON only; the manuscript's "Organic & Biomolecular Chemistry" is correct.
4. **Christmann 2024.** Title capitalisation differs from the JSON ("What I learned" versus "What I Learned"). Style only.
5. **Anaya 2016 and Heathers et al. 2018 (preprints).** The JSON journal field is empty. The entries say "Preprint", which is acceptable.
6. **Zenodo records (10.5281/zenodo.25105599, 10.5281/zenodo.5495826).** Found in the JSON, but with no metadata. The reference entries have TO DO markers for creators, year and title.
7. **arXiv preprints not in the JSON:** arXiv:2509.01130, arXiv:2605.16169, arXiv:2612.24774 (no authors given in the list), arXiv:2610.34642 (Manoj et al. 2026) and arXiv:2607.02784 (Simons & Washburn 2026). They cannot be verified here; brief rule 4 requires that they are named in prior_art_round2.md, which I did not read.
8. **Simons & Washburn entry format.** "Simons, Washburn. 2026" uses no initials and a different punctuation pattern from the other entries. It is also marked TO DO.
9. **Sort order.** The three arXiv entries without authors sit between Anaya and Baranauskienė. Their position in the alphabetical list cannot be justified until they have authors.

### 1c. In-text citations without an entry; entries never cited

- In-text author-year citations without an entry: none found.
- Reference entries never cited in the text: none found. Every entry is cited at least once, either by author-year or by DOI (the two Zenodo TECRDB releases are cited by DOI only).
- JSON records not used in the text (this is not an error; they are listed for information): 10.1101/289918 (Du et al. preprint), 10.1002/pro.692 (Olsson et al. 2011, a different paper from the cited Olsson et al. 2008), 10.1080/01942620903579427 (Hubbard 2010), 10.24318/9cdeTy2t (2023, no authors), 10.1021/om4000067 (Drinkel et al. 2013).

### 1d. DOI links in the text against the verified DOIs

All DOIs in the text are in references_verified.json, except these five, which are in the Table 10 rows (Section 3.6.2) and have no reference entry:

- 10.1093/nar/gkaf476
- 10.3390/bios15010016
- 10.1038/nature16481
- 10.1126/sciadv.aau6044
- 10.1093/nar/gkw1215

Brief rule 4 allows citation only of verified DOIs. Either verify these five records and add reference entries, or state that they are data sources and not citations, and leave them out of the citation style.

The arXiv links (arxiv.org/abs/...) are not DOIs. They are covered in 1b item 7.

Other points on citation form:
- The arXiv works are cited in the text by identifier only (for example "on reactors (arXiv:2509.01130)"), with no author-year. The brief asks for author-year links. Either add author names once they are known, or say so in the text.

---

## (2) Cross-references

### 2a. Tables

- Tables 1 to 10 all exist and each is cited in the text. Checked for each: Table 1 (3.1), 2 (3.1), 3 (3.2), 4 (3.2), 5 (3.1 and 4.3), 6 (3.3), 7 (3.4, 3.6, 4.5), 8 (3.5), 9 (3.6), 10 (3.6, 3.6.2, 4.4).
- **Order of first citation.** Table 5 is first cited in Section 3.1 ("Table 5 gives examples"), before Tables 3 and 4. In Section 3.6, Table 10 is cited before Table 9 in the same paragraph. Renumber or reorder.
- **Table 2 and "first two classes" (Section 3.1).** The text says "Of the 977 statements in the first two classes of table 2". The first two rows of Table 2 are "None of the classes below" (679) and "Differs from a reading by a small group" (298). Their sum is 977, so the number is right, but "None of the classes below" is not a class. The 685 / 199 / 93 breakdown is consistent with 977. Rewrite the sentence to name the two rows.
- **Table 5, row "Mass, one digit".** The remark "found agrees with printed value" is unclear. The found value 380.1725 differs from the printed calculated value 380.1696 by 0.0029, which is about 8 ppm. State this, for example "found value within 8 ppm of the printed value".
- **Table 6, "Either finding".** The rows read 142 rows (59 articles). The constant check gives 118 rows and the closure check gives 30 rows, so 118 + 30 = 148. The difference of 6 is not explained. The rows that fail both checks must be stated (or the sum explained), since 6 rows are unaccounted for.
- **Table 7, "Refused up to f".** Each of the eleven values was recomputed as the n-th root of the closure gap (n = 3 or 4 reactions, as listed), rounded down to the 0.05 grid. All eleven agree.
- **Table 7, cycle 199 pH.** Table 7 gives pH 7.9; Section 3.6.1 gives "pH 7.9 to 8.02". Make the two consistent or explain the difference.

### 2b. Figures

- Figures 1, 2 and 3 do not exist yet and are marked only inside TO DO markers. The text never cites any figure. When the figures are made, each must be cited in the text in order.

### 2c. Sections

- "section 2.5", "sections 2.2–2.4", "section 5" and "section 4.2" (if used) point to existing sections. The text claims match: 2.5 is the second reading, 2.2–2.4 are the accurate-mass, elemental and binding rules, and 5 is the limitations section.
- Capitalisation is mixed: "section 2.5" and "Section" both appear. See (5).

### 2d. Derived numbers in the text against Tables

- Table 1: 33,591 + 2,519 + 1,096 + 1,802 = 39,008. Correct. 1,268 / 36,489 = 3.47 %, reported as 3.5 %. Correct.
- Section 3.1: 1,492 + 195 + 115 = 1,802; 1,802 − 149 − 29 − 46 = 1,578 is not used; 1,492 − 224 = 1,268. Correct.
- Table 2: 679 + 298 + 222 + 54 + 15 = 1,268. Correct.
- Table 3: 16,581 + 181 + 1,069 = 17,831. Correct. 678 / 17,831 = 3.80 %; 366 / 1,414 = 25.9 %. Correct.
- Table 4: 258 + 395 + 25 = 678; 221 + 304 + 19 = 544. Correct.
- Table 8: Wilson 95 % intervals recomputed by hand for all four rows (A: 2.9–10.8; A-strong: 2.2–25.0; C: 3.1–12.7; A and C: 2.2–47.1). All agree with the table. The base rate 353 / 3,943 = 9.0 %, and all four intervals include it. The TO DO on confirming by program stays.
- Section 3.6.2 bounds: recomputed with R = 0.0019872 kcal/(mol K), the values in Table 10 are obtained when ln K_d is rounded outwards to integers (for example −12.61, −8.90, −15.57, −8.68, −8.14). The numbers are consistent with each other. They should be confirmed against BioCoreTest/BindingTables.lean, which I did not read.
- Table 10 "ΔG from K_d" values: recomputed for the five rows; they agree with the table (−8.5, −10.8, −6.4, −10.5, −9.5).
- Table 5, "Binding, unit label": −33.77 kJ/mol = −8.07 kcal/mol, and RT ln(1.27 µM) at 298.15 K = −8.04 kcal/mol. Both agree with the table.

### 2e. Numbers that need correction

- **Section 3.6.1.** "14.5 × 1.5⁴ = 73.5". The product is 73.41, so write 73.4. (14.5 / 1.5⁴ = 2.86, which rounds to 2.86 rather than 2.87; check which rounding is intended.)
- **Section 4.2.** "Average molar masses are about ten times as frequent in our corpus (222 of 39,008 statements) as in his (42 of 101,883)." 222 / 39,008 = 0.57 % and 42 / 101,883 = 0.041 %, a ratio of about 14. Write "about fourteen times" or "more than ten times".
- **Section 2.3 / Table 3.** The Methods say a statement was accepted if all elements agree within 0.06 points and flagged if any element differs by more than 0.31. The 181 statements in Table 3 "between 0.06 and 0.31" are neither. Say in the Methods what is done with them.

---

## (3) Abstract word count

- The abstract text (the paragraph under "## Abstract", excluding the keywords) has **195 words**, counted as whitespace-separated tokens, with "%" counted as a separate token.
- With the TO DO marker "[TO DO: validation, replaces the last sentence]" included, the count is **202 words**. That is over the 200-word limit.
- The last sentence ("No finding has been compared with the publisher's version.", 9 words) is to be replaced. Any replacement must keep the total at 200 words or fewer, so it may have at most 14 words.

---

## (4) Language problems (sentences still unclear or wrong), most serious first

1. **Abstract, sentence 3.** "match the printed formula under none of about one hundred conventions". Rewrite: "do not match the printed formula under any of about one hundred readings". The Methods use "readings", so use it here too.
2. **Abstract, sentence 4.** "Found values mostly agree with the printed calculation, not with the formula." This is ambiguous as to what is compared. Rewrite: "Where the found values disagree with the printed formula, they mostly agree with the printed calculation."
3. **Section 1.5, item 1.** "3.25 % of the calculated accurate masses in the main text are explained by no accepted reading of the printed formula." Rewrite: "3.25 % of the calculated accurate masses in the main text do not match the printed formula under any accepted reading."
4. **Section 2.3, last sentences.** "statements with decimal subscripts that agreed when read in this way, or that could not be read whole, were excluded." This is contradictory in its present form. Rewrite: "A statement was excluded if its decimal subscripts made it agree with the printed values when the formula was read whole, or if the whole formula could not be read."
5. **Section 2.4, Closure.** "A row failed if, for both signs, the difference exceeded each of three limits". Rewrite: "exceeded all three limits".
6. **Section 2.7, Binding rows.** "The logarithm of K_d is bounded by an integer, by means of powers of rational numbers just below or just above e." This cannot be followed by a reader. Suggested rewrite, to be confirmed by the author against BioCore/Laws/BindingConstant.lean: "The logarithm of K_d is compared with an integer, using rational numbers slightly below and slightly above e, raised to that integer power."
7. **Section 3.1.** "Where found and calculated mass agree with each other and not with the formula, the likely source of the disagreement is the formula or the ion label, which may describe different species, and not the mass." Rewrite without "may describe different species", which comes close to the forbidden claim of misidentification (brief rule 3): "the disagreement lies in the printed formula or ion label, not in the mass".
8. **Section 3.1.** "If a found mass agrees with a printed value of the one-digit class, a slip in that digit is not the explanation." Unclear. State what is being compared and what follows.
9. **Section 3.2.** "Metals, which unlike in accurate mass cause no ambiguity here because atomic weights are averages, occur in 92 of the findings." Rewrite: "Metals occur in 92 findings. Unlike in accurate mass, they cause no ambiguity here, because atomic weights are averages."
10. **Section 3.4, "Only the four cycles still refused at f = 3 ... are robust to the matching windows."** It is not clear what "robust to the matching windows" means. Rewrite to say what was tested, for example: "Only the four cycles still refused at f = 3 remain refused when the pH window allows a factor of about 2." The author must confirm this reading.
11. **Section 6.** "the found values suggest that the formula is most often the source". Rewrite: "the found values suggest that the printed formula, rather than the measurement, is the more usual source of the disagreement".
12. **Section 4.4.** "comparing the two would reveal both patterns". Rewrite: "comparing the two routes would reveal both kinds of discrepancy".
13. **Section 5, "Two readings of one text".** "for the accurate masses it found 13 mismatches and one doubtful sentence" is not clear about the base. Rewrite: "Of the 14 accurate-mass statements it examined, it found 13 mismatches and one doubtful sentence; the results for the 18 elemental analyses and 5 binding tables are not reported here."
14. **Section 2.5.** "The two transcriptions are independent, but they use the same text". Rewrite: "The two transcriptions were made independently, but from the same text".
15. **Section 1.2.** "The closest survey of the literature compares found with calculated values". Rewrite: "compares found values with calculated values".
16. **Section 1.3.** "Similar conditions have been applied to models in place of data". Rewrite: "Similar checks have been applied to models instead of data".
17. **Section 2.1.** "Binding tables were sought in all 10,335 articles, of which 64 had an empty text." Rewrite: "Binding tables were sought in 10,335 articles; 64 of these had an empty text."
18. **Section 2.2.** "Formulas with metals or selenium, elements for which authors quote different isotopes, were excluded from the findings." The apposition is ambiguous. Rewrite: "Formulas containing metals or selenium, elements for which authors may quote different isotopes, were excluded from the findings."
19. **Section 2.1.** "two smaller sets ... which are used here only as further texts". Prefer "additional texts".
20. **Section 4.1.** "Such an error says nothing against the identity of the compound." Prefer "does not bear on the identity of the compound".
21. **Section 1.1.** "Two lessons from this work inform our design." Prefer "This work suggests two lessons for our design."
22. **Section 3.4, "exactly when the gap exceeds fⁿ".** Clear for a reader who has the definitions. Consider adding "(the gap is the factor by which the product falls short of one)" at first use, which is already defined in the sentence before. No change strictly required.
23. **Section 2.6, cycle premise.** "The premise for each cycle was that the true constant of each reaction lies between the smallest and the largest matched record, widened on each side by a factor f." Acceptable. Consider "lies between ... , and is widened ... by the factor f on each side" to make the subject clear.
24. **Section 3.3, "A further 336 rows in 83 articles close only if the sign of the entropy column is taken opposite to its heading."** Acceptable; state the rule in the Methods as well (currently only in the results).
25. **Section 1 (Introduction), "A disagreement shows that at least one printed item is wrong or incompletely described."** Acceptable.

No rhetorical questions were found. No hype was found in the body beyond the words "extensive audit" (Section 1.2), which can stay.

---

## (5) Consistency of terms, symbols, units, number formats, spelling and hyphenation

- **Table and section references.** "Table N" (capitalised at the start of a sentence) and "table N" (in parentheses) are both used. "Section" and "section" are also mixed. Choose one form for each: "Table N" and "Section N" at the start of a sentence, and the same in parentheses.
- **Symbols for binding constants.** K_d is written with a raw underscore (K_d), while K′ is written with the prime and subscripts in Section 2.6 and K′₁ in Section 3.6.1, and K_a appears once. Choose one notation (for example K<sub>d</sub>, or escaped underscores) and use it throughout. The apostrophe in K′ is the prime character; check it is the same in every place.
- **Undefined terms at first use (brief rule 7).** "Haldane relations" (Section 1.3) is not defined. "Wilson 95 % interval" (Section 2.8 and Table 8) is not defined. "Cohen's κ" (Section 2.8) is not defined. "SHA-256" (Section 2.6) is not defined. "ionic strength" is used without definition (it is standard, but a short gloss helps a non-native reader). "pMg" is defined in Table 9, which is after its first use in the caption of Table 9 only; this is acceptable.
- **Law names.** "law C", "law S", "law E" are defined in Section 2.6 and used consistently afterwards. Section 1 uses none of them. Acceptable.
- **Units.** "kcal/mol", "kJ/mol", "µM"/"μM", "nM", "ppm", "°C" and "K" are used consistently. Check one symbol for micro: the text uses the Greek mu (U+03BC) throughout; the brief allows either, but use one.
- **Minus sign.** The true minus (U+2212) is used in the tables and in most of the text. Check that the hyphen-minus is not used for any negative number.
- **Number formats.** Thousands separators are used consistently ("39,008", "17,831", "4,923"). Decimal points are used throughout. Percentages are written "3.25 %" with a space before the percent sign throughout. The three-digit "3000" in the Christmann reference title is part of the original title and is correct.
- **Spelling (British).** The body is consistently British: "characterisation", "recognised", "catalysed", "judgement", "favourable", "labelled". The reference titles keep the original spelling, which is correct. Table 7 uses "sulfate" and "adenosine 5′-phosphosulfate" (cycle 12) and "sulfur" appears in the text where it applies. British usage is "sulphate"; the editor should decide whether the IUPAC form is kept.
- **Hyphenation.** "re-curated" and "re-curation" are used consistently. "open-access", "two-site", "nearby-formula test", "standard state" (noun) and "mole-fraction standard state" are consistent.
- **Capitalisation.** "Supporting Information" is consistent. "Lean kernel" and "Lean proof assistant" are used correctly.
- **Pairs of terms.** "statement" (accurate mass and elemental analysis) and "finding" (flagged and twice-read) are used with their definitions in Section 2. "matched" for records is consistent.
- **Table 7 and text.** Cycle 199 pH: see (2a).
- **Table 3 and Methods.** The "between 0.06 and 0.31" class is not defined in the Methods: see (2e).
- **Keywords.** No problem.
- **Abstract and body.** Every number in the abstract agrees with the body: 1,268 / 39,008; 569 / 2,601; 678 / 17,831; 366 / 1,414; 118 / 4,923; 30 / 4,591; 11 / 26; 4 at f = 3; five table rows; 3.25 % and 3.80 %.

---

## (6) Square-bracket markers

Markers of the form [TO DO: ...] found: 52 in total (counted by hand; the count is approximate). Listed by line number of manuscript.md:

3 (co-authors); 5 (department and e-mail); 9 (validation, replaces the last sentence of the abstract); 21 (criticism); 37 (citable source); 45 (read in full or remove); 60 (query strings); 64 (Figure 1; table of articles by year and publisher); 77 (supplementary table; m/z); 79 (order of classes); 95 (rule for rows whose error exceeds the constant); 105 (caveat rule; model identifiers); 119 (commit); 131 (validation); 160 (recount of groups and typing slips); 166 (one control); 168 (Figure 2; rate by readings and tolerance); 172 (recompute on 678; decimal coefficients E03836, E07426); 195 (chance level); 212 (9,394 rows); 232 (recompute by program); 262 (confirm intervals); 271 (kinds of change); 305 (validation of the five rows); 315 (Figure 3); 323 (validation, precision and recall; intervals); 329 (validation of 222 average-mass statements); 335 (count slips); 347 (repeat count with corrected K′); 355 (validation); 373 (validation); 391 (ethics opinion); 395 (Zenodo DOI; release policy); 399 (final wording, model identifiers, responsibility); 403 (CRediT); 407 (competing interests); 411 (funding); 415 (acknowledgements); 423, 425, 427 (authors and title of the three arXiv preprints); 449 (Du volume, pages, authors); 479 (Manoj authors and title); 493 (Simons initials and title); 497, 499 (TECRDB creators, year and title).

Bracketed items that are not TO DO markers:

- "[M+H]⁺" (Table 5, four rows, lines 201–204). This is adduct notation in a chemical formula, not a marker. It is correct, but it looks like a marker in plain text. Consider writing "(M+H)⁺" or noting it in a legend.
- Markdown link brackets ("[Author Year](https://doi.org/...)", "[doi:...](...)", "[https://...](...)") are links, not markers. They are not problems.

No square-bracket marker in the manuscript is outside the form [TO DO: ...].

---

## (7) Other points found while checking

- The validation TO DO (lines 9, 131, 305, 323, 355, 373) is consistent with brief rule 2. The manuscript nowhere states that validation was done. Section 5 says "This is not a validation", which is correct.
- Brief rule 3: no paper is named as erroneous in the text beyond the five binding-table rows. The phrase "may describe different species" (Section 3.1) comes close to a misidentification claim and should be removed (see (4), item 7).
- Brief rule 5 (novelty wording): the sentence "To our knowledge no such count has been published before" (Section 1.5, item 2) could not be checked against prior_art_round2.md, which I did not read. Its wording must follow that file's table.
- Brief rule 4: the "(not read in full)" marks could not be checked against literature_review.md, which I did not read.
- The Declaration of AI use names "Claude Sonnet 5.6" and "Claude Haiku", consistent with Section 2.5 ("Claude Sonnet 5.6"). Section 2.5 says the second reading was done "by a language model"; these two are consistent.

---

## Summary of required changes (short list)

1. Verify or remove the five Table 10 DOIs, which are not in references_verified.json (1d).
2. Correct "first two classes of table 2" (2a).
3. Correct 73.5 to 73.4 in Section 3.6.1 (2e).
4. Correct "about ten times" to about fourteen times in Section 4.2 (2e).
5. Explain the 6-row difference in Table 6 ("Either finding" 142 against 148) (2a).
6. Reorder the first citations of Tables 5, 3, 4 and 9, 10 (2a).
7. Rewrite the abstract, Section 1.5 item 1, and Sections 2.3, 2.4, 2.7 and 6 as in (4).
8. Keep the abstract at 200 words or fewer when the validation sentence replaces the last sentence (3).
9. Fix the table and section capitalisation and the K_d notation (5).
10. Resolve the 52 TO DO markers before submission (6).
