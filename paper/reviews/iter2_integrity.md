# Iteration 2: research-integrity and media-law reading

Read in full: `paper_brief.md`, `manuscript.md` (all 506 lines), `prior_art_round2.md`, `literature_review.md`. Not read: `references_verified.json`, the Lean sources, the result files. Anything below that depends on them is marked "not checked". This is an editor's reading, not legal advice.

Overall: the manuscript is careful in its body (sections 4.1, 5, caption of table 10). The risk sits in four places: the abstract, which drops most of the body's qualifications; table 10 and section 4.4, which name five articles before any comparison with the version of record; section 4.3, which raises the question of how found values were obtained; and the gap between "findings will be released only after comparison" and what the manuscript and the public repository already disclose.

Arithmetic I recomputed from the manuscript and found consistent: all percentages in the abstract and tables 1, 3 and 8; the sums of tables 1–4 and 6; the 977 and 678 splits; cycle 199 (14.5; 2.87 to 73.5); the last column of table 7 as the n-th root of the gap; the counts refused at f = 2 and 3; the bounds in table 10 (one rounding point, section 2.3 below).

---

## 1. Headline test

### Headline A: "One in four chemistry papers prints wrong analysis data, audit finds"

Sentences that allow it:

- Abstract: "1,268 of 39,008 calculated accurate masses (3.25 %; 569 of 2,601 articles) match the printed formula under none of about one hundred conventions, and 678 of 17,831 calculated elemental analyses (3.80 %; 366 of 1,414 articles) are not those of the printed formula."
- 4.1: "about a fifth of the articles with calculated masses and a quarter of those with calculated elemental analyses contain at least one case."
- Conclusion: "Between 3 and 4 % of the calculated masses and elemental analyses in this corpus are not those of the printed formula".

Why it misreads: "are not those of the printed formula" is stated as fact about the articles. What was established is a property of the PubMed Central text as read by a program and a language model. Two of the 678 are already known to be false (the TO DO on E03836 and E07426), 9 of 220 controls were transcribed differently by the two readings, and precision is unknown. The article-level shares (21.9 %, 25.9 %) are the most quotable numbers and carry the least support, because one false flag is enough to count an article.

Replacement:

- Abstract: "Of 39,008 calculated accurate masses read from the PubMed Central text, 1,268 (3.25 %) were flagged because they match the formula, as transcribed, under none of about one hundred conventions; of 17,831 calculated elemental analyses, 678 (3.80 %) were flagged because they differ from the percentages computed from the formula as transcribed."
- Remove the article counts from the abstract. In 4.1 write: "Because one article prints many such values, flagged statements occur in 21.9 % and 25.9 % of the articles examined. These shares are sensitive to false flags, since one is enough to count an article, and must not be read as shares of articles with an error until the flags are validated."
- Conclusion: "Between 3 and 4 % ... were flagged as not being those of the formula as transcribed".

### Headline B: "Computer proof shows Nature and Science Advances papers report impossible numbers"

Sentences that allow it:

- Abstract: "These eleven cycles and five table rows are theorems checked by the Lean proof assistant."
- 1.4: "We found no case in which a proof assistant had checked a refutation of published numbers."
- 3.6: "The eleven cycles of table 7 at f = 1.5 and the five rows of table 10 are theorems accepted by the Lean kernel."
- Table 10 with five DOIs, and 4.4: "whereas −38.9 − 28.1 = −67.0 is the printed ΔG."
- Conclusion: "For the cycles and for five table rows the refusals are theorems with explicit premises."

Why it misreads: "theorem", "refutation" and "refusal" next to a DOI read as "proved wrong". The theorem is about numbers transcribed from PubMed Central under premises chosen by the authors (1:1 binding, 1 mol/L standard state, bounds on K_d and T). The manuscript says this in 3.6 and 4.6, but the abstract and conclusion do not.

Replacement:

- Abstract: "For eleven cycles and five table rows, the statement that the transcribed numbers cannot all hold under premises written out by us was checked in the Lean proof assistant; the proof covers the arithmetic, not the transcription or the premises."
- 1.4: "We found no case in which a proof assistant had been used to check an inconsistency among numbers printed in the literature."
- Conclusion: "For the cycles and for five table rows the inconsistency, under explicit premises, is machine-checked; whether the transcribed numbers are those of the version of record is not."
- Consider replacing "refusal/refused" throughout with "inconsistency under stated premises" or at least defining once that "refused" applies to a set of numbers and premises and never to an article.

### Headline C: "Hundreds of elemental analyses match numbers that no formula explains"

Sentences that allow it:

- Abstract: "Found values mostly agree with the printed calculation, not with the formula."
- Heading 4.3: "Elemental analyses that no nearby formula explains".
- 4.3: "For 395 findings no tested change to the formula reproduces all printed percentages; in 304 of these the found values agree with the printed calculation."
- 4.3: "we draw no conclusion about how any found value was obtained."
- Reference list: Kandioller et al., "Elemental analysis: an important purity control but prone to manipulations".

Why it misreads: a reader who knows the elemental-analysis debate will take "found agrees with a calculation that fits no formula" as a hint of invented values. The sentence "we draw no conclusion about how any found value was obtained" introduces that question by denying it. The abstract sentence can also be read as "the measured values do not fit the compound", which is the opposite of what the authors mean and is what brief rule 3 forbids implying.

Replacement:

- Abstract: "Where a found value is printed, it mostly agrees with the printed calculation; this pattern is expected when the calculation used the intended formula and the formula string in the text is incomplete or altered."
- Heading 4.3: "Elemental analyses for which the nearby-formula test found no candidate".
- 4.3 first sentence: "For 395 flagged statements none of the 1,548 candidates tested reproduces all printed percentages; the test covers only small changes, so this outcome is expected for the ordinary causes listed below."
- Replace the last sentence by: "The audit shows only that the printed calculated values differ from those computed from the formula as we read it. Agreement between found and calculated values is what a correct analysis of the intended compound gives; the audit has no bearing on the measurements."

### Two runners-up

- "Nearly half of enzyme equilibrium data break thermodynamics." Allowed by the abstract ("Of 26 cycles ... 11 do not close") and 4.5 ("Eleven of 26 matched cycles cannot hold"). The body says only four are robust to the matching windows and that unrecorded ionic strength and pMg may explain failures. Put that into the abstract: "11 of 26 fail to close within a factor 1.5 per constant and 4 within a factor 3; differences in unrecorded conditions may explain some." Do not use "law S" or "second law" near the count in any summary.
- "Database curators did not fix the suspect records." Allowed by the abstract ("records that our checks suspected were changed by curators no more often than others") and contribution 4. This reads as a finding about the curators. It is also stronger than section 3.5, which says an increase of up to about 1.4 times is not excluded. Replacement: "A comparison fixed in advance gave no evidence that the records marked by our checks were changed or removed more often in an independent re-curation (lists of 8 to 141 records; intervals wide). The re-curation was not designed to test our checks, so this is a negative result about the checks as predictors."

---

## 2. Attribution of cause, intent or carelessness; identifiable papers

### 2.1 Sentences

| # | Where | Quote | Risk | Neutral replacement |
|---|---|---|---|---|
| 1 | 1 Introduction | "For masses and elemental analyses, our results point most often to the printed formula and not to the measurement." | Medium. A causal conclusion in the introduction, before validation; "printed formula" hides that the formula may be altered only in the PubMed Central text. | "For masses and elemental analyses, the pattern of found values is most often the one expected when the formula string, in the article or in its conversion, differs from the formula that was used for the calculation." |
| 2 | 1.1 | "whereas the public release of unverified flags for individual articles met with criticism (Hartgerink 2016)" | High for accuracy. An identifiable author's paper is cited as the source for criticism of that same release; the manuscript's own TO DO says nature and source are unconfirmed. | Delete until a source that states the criticism has been read. If kept: "Flags for individual articles have also been released publicly without prior verification (Hartgerink 2016) (not read in full) [TO DO: source for the reception]". |
| 3 | 1.2 | "revealed serious problems in roughly one-third" | Low to medium. The file says "significant problems"; "serious" is the manuscript's word. | "identified significant problems in roughly one-third". |
| 4 | 1.3 | "The curators of openTECR ... flag single records by fitting the network with one reaction left out" | Medium. A practice is attributed to a named project on the basis of GitHub issues, with no citable source; brief rule 4 does not allow this citation. | Remove, or ask the openTECR maintainers for a citable statement and their agreement with the wording. |
| 5 | 1.3 | "A fit absorbs inconsistent records; it does not name the cycles that cannot hold." | Low. Reads as a defect of Noor et al. and Beber et al. | "A fit is designed to give consistent estimates from inconsistent records; it is not designed to list the cycles that cannot hold." |
| 6 | Abstract, 1.5 item 4 | "records that our checks suspected were changed by curators no more often than others" | Medium. See runner-up above. "Suspected" applied to records of named laboratories is also loaded. | Use "records marked by our checks" and the wording given above. |
| 7 | 3.1 | "the likely source of the disagreement is the formula or the ion label, which may describe different species, and not the mass" | Low to medium. Cause stated as likely without validation; omits text conversion. | "the pattern is the one expected if the formula or ion label in the audited text differs from the species for which the mass was calculated". |
| 8 | Table 5 | "Elemental analysis, visible slip" and "'CI' read as carbon and iodine" | Medium. "Slip" assigns carelessness; section 5 itself says this may arise in conversion. | Kind: "Elemental analysis, character substitution in the audited text". Remark: "string 'CI' in the audited text; computed as carbon and iodine". |
| 9 | 4.1 | "the printed formula was mistyped, incomplete or damaged in conversion or typesetting" | Low. Balanced. | Reorder so that no party comes first by default: "differs from the intended one through typing, omission, typesetting or conversion". |
| 10 | 4.3 | "Finally, the calculated values may belong to an earlier version of the formula or to another compound." | Medium. "Another compound" beside found values that agree invites the misreading of headline C. | "Finally, the calculated values may have been computed for an earlier version of the formula, or the formula string may have been carried over from a neighbouring entry." |
| 11 | 4.3 | "we draw no conclusion about how any found value was obtained" | High. See headline C. | See replacement under headline C. |
| 12 | 4.4 | "In the third row the source prints ΔH = −17.4 and TΔS = −0.926 kcal/mol. Its ΔG of −16.5 equals ΔH − TΔS, so the row passes the closure check, yet K_d gives −6.4." | High. Reconstructs how an identifiable article (a *Nature* article) arrived at a number that the manuscript says disagrees, from a text not compared with the version of record, in an article not read. | Move the two patterns to unnamed, schematic rows ("a row may close and still disagree with its constant; a row may agree with its constant by one sign of the entropy term and with its printed ΔG by the other"). If the named rows stay, describe relations only: "the printed ΔG is numerically equal to ΔH − TΔS; the value computed from K_d at 1 mol/L is −6.4". |
| 13 | 4.4 | "Their sum is −10.8, which is also the value that follows from K_d, whereas −38.9 − 28.1 = −67.0 is the printed ΔG." | High. States, in effect, that the authors of a named article made a sign error. The same row carries the note "the source fits a sequential binding model", which the manuscript's own rule (2.5) treats as a reason to set a row aside. | As for 12. Additionally remove this row from table 10 unless the article has been read and the sequential model shown not to explain the numbers. |
| 14 | 4.7 | "Most of the inconsistencies described here can be avoided with simple checks." | Medium. Presumes the flags are real and arise with authors. | "If the flags are confirmed, most inconsistencies of these kinds could be caught by simple checks." |
| 15 | 4.7 | "and not from an earlier drawing or file" | Low to medium. Suggests a cause that the audit cannot see. | End the sentence after "final manuscript". |
| 16 | 4.7 | "because some of the slips in formulas may arise in production" | Low. Assigns a possible cause to journals; hedged. | "because a formula string can change between the accepted manuscript and the published text". |
| 17 | 4.5 | "The comparison with the re-curation gives no support for using failed cycles ... to choose records for correction." | Low; it is about the checks. Keep. Add: "The lists were small, so a moderate effect is not excluded." | |
| 18 | 3.2 | "far above any rounding" | Low; unverified (TO DO) and emphatic. | "larger than rounding can produce". |

Sentences that are already safe and should be kept as they are: 1 ("It does not show which one, and it says nothing about the quality of the experiment"), 4.1 second paragraph, 4.5 first paragraph, 4.6, "Version of the text" in section 5, the caption of table 10 from "A refusal concerns" onwards.

### 2.2 Identifiable papers other than table 10

- **Table 5 is de-anonymisable.** A formula with a calculated and a found mass to four decimals ("C26H16F6N2O2 ... 581.0294 ... 581.0283") is found by one full-text search. Eight articles are thus singled out without being named, with no chance to reply, and without comparison with the version of record. This conflicts with the release policy in the data statement ("made public only after comparison with the version of record") and with the spirit of brief rule 3. Options: compare these eight with the version of record first and say so; or replace them by constructed examples marked as such. Constructed examples need numbers, which brief rule 1 forbids inventing, so the first option is the practical one.
- **Internal identifiers** "E03836 and E07426" appear in 3.2. Remove before submission.
- **Table 7** lists TECRDB source codes, which identify articles. The text says the proof does not say which constant is outside its bound. Add to the caption: "A source is listed because one of its records lies on the cycle. The listing does not mean that this record is in error; at most one record of a cycle need be, and differing conditions may explain the failure without any error." Section 3.4 notes that 38EUL/ADL lies on four cycles; a reader will draw the inference, so the sentence "one record can contribute to several refusals" should be followed by "and this cannot be attributed to a particular record or to the conditions".
- **The public repository.** `BioCoreTest/BindingTables.lean` and the findings files are, by the data statement, in a public GitHub repository. Not checked by me. If they contain DOIs or findings by article, the "available to editors and referees only" policy is already void, and material outside the journal does not have whatever protection a peer-reviewed article has. This is the manuscript's own TO DO; it should be settled before anything else is circulated. Theorem names and comments in the Lean files should be checked for neutral wording.

### 2.3 Table 10

**Is it necessary?** In some form, yes: the claim that inconsistencies in the literature were machine-checked cannot be examined without the instances, and hiding sources that are found by a search of the numbers would look evasive. But the science needs the five rows as instances of a method, not the five articles as cases. One fully worked row in the text and the rest in a supplement would serve the claim equally.

**Is it worded safely?** Mostly. The title ("cannot both be read as describing 1:1 binding at the standard state 1 mol/L") and the list of explanations not excluded are good. Problems:

1. All five articles are "not read in full", and the caption says so. Publishing an inconsistency about a named article that the authors have not read is the single weakest point of the manuscript. No careful journal will accept it and no careless reader will notice the caveat.
2. Row 2 states its own alternative explanation (sequential binding model). Under the rule in 2.5 it belongs among the rows set aside. Its presence shows that the set-aside rule was not applied to the rows chosen for theorems.
3. Section 4.4 goes beyond the caption and reconstructs the arithmetic of rows 2 and 3 (items 12 and 13 above).
4. "Refusal" in the caption and "refutation" in 1.4.
5. The printed cells are paraphrased ("first row", "set 1"), not shown. The reader cannot see headers, units, footnotes, or the ΔH and TΔS columns used in 4.4.
6. The five articles are cited by DOI only and are absent from the reference list. Whether their DOIs are in `references_verified.json` was not checked; brief rule 4 requires it.
7. Minor: row 2, "not below −15.57". With R ≤ 0.0019873, T ≤ 373.15 K and ln K_d > −21 the bound is −15.573, so −15.57 is rounded inwards by 0.003, against the manuscript's statement that bounds are rounded outwards. Print −15.58, or the value as it stands in the Lean file. The other four bounds are rounded outwards.
8. "The first row of the same source table (K_d = 26.5 nM, ΔG = −10.3 kcal/mol)" in 3.6.2: say which source.

**Before publication:**

1. Compare each row, character by character, with the version of record (PDF and HTML), and look for published corrections or errata to the five articles. Record date and source.
2. Read each article's methods, table footnotes and Supporting Information for binding model, stoichiometry, standard state, units, temperature, and whether K_d and the thermodynamic values come from the same experiment and fit.
3. Remove any row for which step 2 finds an explanation, starting with row 2.
4. Write to the corresponding authors with the verbatim cells and the calculation, ask whether the reading is correct, and allow a stated time (four to six weeks is usual). SCORPIO is a precedent in the manuscript's own sources: its curators' comments read "Authors contacted" (`prior_art_round2.md`, item 2). Report in the article how many replied and what they said, with their agreement; if a correction is issued, cite it. Decide in advance what is done when there is no reply.
5. Show the cells verbatim, with column headers, units and footnotes, as a transcription or image (subject to licence), and all columns used.
6. Add a plain statement of what is not claimed: "We do not claim that the measurements, the fitted constants or the conclusions of these articles are in error, nor which of the two numbers is misprinted. The rows were chosen because the difference is large enough to state with wide bounds, not because the articles differ from others in the corpus."
7. Say how the five were chosen out of the 99, and that journal names played no part.
8. Until steps 1 to 4 are done, keep the table out of any preprint, repository or circulated draft. A public preprint or repository is outside journal peer review and should be treated as carrying the full risk.

---

## 3. Novelty

### 3.1 Claims against the verdict table

| # | Where | Quote | Verdict table | Assessment |
|---|---|---|---|---|
| 1 | 1.2 | "We found no work that compares the calculated values with the printed formula." | Stands as "no published count of calculated elemental-analysis values that contradict the printed formula". | **Stronger than allowed.** "No work that compares" is not "no published count". The manuscript itself, four sentences earlier, describes a program that "checked the characterisation data in a pasted experimental paragraph for internal consistency" (Adams et al. 2004, not read in full); such a checker plausibly recomputes elemental analysis from the formula. Replace: "We found no published count of calculated values that disagree with the printed formula; tools that make this comparison for a single paragraph exist (Adams et al. 2004) (not read in full)." Confirm in Adams et al. before submission. |
| 2 | 1.3 | "We found no published count, across articles, of table rows that fail the identities joining their own columns." | "Only as 'no published count'"; SCORPIO must be credited. | Complies. SCORPIO is credited in the preceding sentence. |
| 3 | 1.3 | "We found no published count of violated cycles with a stated tolerance." | "Only as 'no published count with a stated tolerance'". | Complies. Add "in TECRDB", since Active Thermochemical Tables and other thermochemical networks were not searched. |
| 4 | 1.4 | "We found no case in which a proof assistant had checked a refutation of published numbers." | Stands. | Complies on novelty; reword "refutation" (headline B). |
| 5 | 1.5 item 2 | "To our knowledge no such count has been published before." | As 1 to 3. | Complies, because (c) carries "within a stated tolerance". Add "see section 5 for the limits of the search". |
| 6 | 1.3 | "The published concern about isothermal titration calorimetry (ITC) is likewise the error of measurement." | Not in the table. | An implicit "none" claim. BindingDB, MOAD and PDBcal curation were not searched. Write "The published concern that we found ...". |
| 7 | 1.4 | "Work that applies the proof assistant Lean to chemistry verifies theory or software" | Supported for the four works named. | Write "The work that we found ...". Three of the four are preprints not read and cited without authors or titles; they cannot be cited in that state. |
| 8 | 1.2 | "Audits of accurate masses are thus not new." | Consistent with both files. | Good; keep. |
| 9 | 5, Prior art | "The searches did not cover, among others, ..." | Round 2 lists eight areas not searched. | Four are named. Add checkCIF alert rates, Active Thermochemical Tables, MEMOTE and Carlisle-type checks, or at least Active Thermochemical Tables, which bears on claim 3. |

The abstract and the conclusion contain no novelty claim. That is correct and should stay so.

### 3.2 Prior work described more weakly or more strongly than the two files allow

- **Chirico et al. 2013**: "serious problems"; the file has "significant problems". Stronger. Use the file's word.
- **Kandioller et al. 2022**: "The closest survey of the literature compares found with calculated values". Round 2 says the survey is one paragraph, gives no number of papers or journals, and reports that about 5–10 % of publications show values deviating ≤ 0.10 % from theory. "Survey" overstates its weight, and the direction of its finding (agreement that looks too good) is omitted. Suggested: "A short survey within a paper on the method reports found values that lie very close to the calculated ones (Kandioller et al. 2022) (not read in full); it compares found with calculated values, not calculated values with the formula." Note that this finding sits close to the manuscript's "found agrees with printed calculation" result and feeds headline C; the two should be explicitly distinguished.
- **Hartgerink 2016**: used as the source of a criticism; the file marks this [check]. Unsupported as written (2.1, item 2).
- **Du et al. 2018**: "curated for missing conditions and errors". Round 2 supports this; `literature_review.md` is weaker ("reports adding and curating thermodynamic data", [check]) and cites the preprint DOI 10.1101/289918, whereas the manuscript cites 10.1016/j.bpj.2018.04.030. The statement is supported by one file and not by the other, and the reference itself carries a TO DO on authors. Confirm in the published version.
- **openTECR**: matches the verdict table but has no citable source (2.1, item 4).
- **Olsson et al. 2008**: matches. The file adds "Authors contacted" and "No aggregate count"; both are worth stating, the first as a precedent for the authors' own procedure.
- **Gans et al. 2025**: described as studying "whether a database agrees with the affinity printed in its source article"; the file says "curation errors in PDBbind". Weaker but accurate in scope. Acceptable.
- **Jenkinson & Goutsias 2011**: the file says a published kinetic model "violates its Wegscheider conditions"; the manuscript says only that the conditions were "applied ... to a kinetic model". Weaker; acceptable and safer.
- **Wang et al. 2025**: "3.3 million NMR spectra" comes from the title; the file gives "about 200,000 Supporting Information files" and "benchmark for extraction accuracy". "Extraction at scale appears feasible" is the manuscript's inference; acceptable if the title figure is in `references_verified.json` (not checked).
- **Nine works** (Nuijten, Labbé, Park, Bik 2016, Kuveke, Baranauskienė, Chodera & Mobley, Noor, Beber) are marked "(not read in full)" although `literature_review.md` records "full text obtained; the cited statement checked in it". The mark is literally true but describes the authors' knowledge more weakly than the file. A second mark, "(cited statement checked in the full text)", would be more exact and would shorten the TO DO list in 1.4.
- **Christmann**: cited as 2024, volume 27, pages 4–7; round 2 has "2024/2025". Settle the year from the verified record. All numbers quoted from it match `literature_review.md`.
- **Drinkel et al. 2013** is in round 2 and is not cited. Keep it out. If it is ever cited, the editors' finding of no evidence of falsified analyses must accompany it.
- `literature_review.md` still says "our 3.4 %"; the manuscript says 3.25 %. The file is out of date, not the manuscript.

---

## 4. Title and abstract

### 4.1 Do they promise what the results deliver?

Title: "Printed numbers that disagree: an audit of calculated masses, elemental analyses, binding tables and equilibrium cycles".

- "Printed numbers that disagree" asserts the result. What is delivered is flags in a rendering of the text, not yet compared with the printed version. "Printed" is the one word the study has not earned.
- No corpus is named. A reader takes it as "the chemical literature".
- "Equilibrium cycles" promises more than 26 cycles in one database.
- The proof assistant, contribution 3, is absent.

Abstract (within 200 words as it stands):

- States flags as facts ("are not those of the printed formula", "does not follow").
- Gives article-level shares, the most quotable and least robust figures.
- Omits: the corpus is not a random sample; main text only; PubMed Central rendering; the second reading was by a language model; 19 of the 118 rows agree after a change of unit label; only four cycles are robust to the matching windows; conditions may explain cycle failures.
- "Theorems" without "under premises chosen by us".
- The curator sentence is stronger than section 3.5.
- The count 678 is known to include at least two false flags (TO DO in 3.2). A number known to be wrong should not stand in an abstract; mark it [TO DO: recount].
- The last sentence is honest and essential. Its replacement after validation must not be written before the validation exists (brief rule 2).

### 4.2 Proposed title

"Internal consistency of derived numbers in the PubMed Central text of open-access articles: calculated masses, elemental analyses, binding tables and enzyme equilibrium cycles"

Shorter alternative: "Do derived numbers agree with the data printed beside them? A consistency audit of open-access chemistry texts, with machine-checked instances". The journal brief excludes rhetorical questions, so the first form is preferred.

### 4.3 Proposed abstract (about 199 words by my count; recount before use)

> Derived numbers printed beside their source data can be tested without repeating an experiment. We applied such tests to the PubMed Central text of open-access articles found by keyword search; the corpus is not a random sample and excludes Supporting Information. Of 39,008 calculated accurate masses, 1,268 (3.25 %) matched the formula as transcribed under none of about one hundred conventions; of 17,831 calculated elemental analyses, 678 (3.80 %) [TO DO: recount] differed from the percentages computed from the formula as transcribed. Where found values were printed, they mostly agreed with the printed calculation, which is consistent with a formula string that is incomplete or altered in the text. In binding tables, the Gibbs energy differed from that implied by the printed constant in 118 of 4,923 rows (19 agree after a change of unit label) and from enthalpy minus entropy term in 30 of 4,591. Of 26 cycles of enzyme equilibrium constants at matched temperature and pH, 11 fail to close within a factor 1.5 per constant and 4 within a factor 3; unrecorded conditions may explain some. Sixteen of these inconsistencies are stated with explicit premises and checked in Lean. No item has yet been compared with the publisher's version. [TO DO: validation, replaces the last sentence]

The curator comparison is left out for space and because it is the sentence most easily misread. If it must stay, use the wording under "runners-up" in section 1 and cut the unit-label parenthesis.

---

## 5. Ethics, data accessibility and AI use: what a Royal Society journal will ask

### 5.1 Ethics

1. **Identifiable third parties.** "No human participants" does not settle it. The study makes statements about the work of identifiable authors (table 10, table 5 by search, table 7 by source code). The journal will ask what assessment of reputational harm was made, by whom, and what safeguards exist: verification, notice, right of reply, a route for correction after publication.
2. **Contact with authors.** The TO DO foresees an ethics opinion "if authors are contacted". Contact is an integrity requirement here, not an option, so the question is from which body the opinion comes (the institution's research-ethics or research-integrity office) and whether it is obtained before contact.
3. **Policy on findings.** Who decides when a finding is released, how authors are informed, how long they have, how replies are reported, how a withdrawn or corrected finding is recorded.
4. **Text and data mining.** Whether retrieval followed the terms of Europe PMC and PubMed Central (open-access subset, bulk-download rules) and the licences of the individual articles, some of which forbid derivatives or commercial use. The manuscript says nothing on this.
5. **Referees.** "Lists of findings by article will be available to editors and referees" gives confidential, unvalidated flags about named authors to people who may know them or be among them. The journal will want a procedure, or will refuse the restriction (5.2, item 2).
6. **Registration.** The validation plan is "to be registered first": where and when. The lists of the comparison "fixed in advance" were "not registered publicly"; what evidence beyond a local hash file shows the order of events (commit history, a timestamping service). Without that, "fixed in advance" rests on the authors' word and should be worded so. Since the validation is not done, the journal's Registered Report route may suit the validation stage better than a standard article; worth asking the editor.

### 5.2 Data accessibility

1. **Availability at submission.** Royal Society journals expect data and code to be accessible to editors and referees at submission and public on publication, with a persistent identifier. "Will be deposited" and "[TO DO: Zenodo DOI]" do not meet this. A GitHub address alone is not an archive.
2. **Restricted findings.** The findings lists are the data of the paper. Withholding them until validation is defensible, but it must be requested and justified to the editor, and the final statement must say what is public at publication. As written, the paper would be published with its central data closed.
3. **Consistency with the public repository.** Does the repository already hold the findings by article and the Lean file with the five DOIs? The statement and the repository must agree (the manuscript's own TO DO).
4. **Exact versions.** Commit hash of the library and of the audit code (TO DO in 2.7); Lean toolchain and Mathlib revision; command that rebuilds the sixteen theorems; output of the axiom check.
5. **Reproducibility of the corpus.** Exact query strings, date, order of hits, list of article identifiers (TO DO in 2.1). "The first 3,000 hits" cannot be reproduced without the order.
6. **Text snapshots.** "As far as their licences permit" must be resolved per licence. For texts that cannot be redistributed, the identifiers, hashes and retrieval times must be enough to re-fetch and verify. The manifest path `data/text_snapshots_manifest.csv` must exist in the deposit.
7. **Set-aside items.** The 156 rows set aside and the reasons; the 149 mass statements excluded "because the sentence itself qualifies the value"; the 2,523 rows with irregular cells. These exclusions were judgements and are part of the data.
8. **Language-model material.** Prompts, raw outputs, model identifiers and dates of the second reading and of the caveat assessment (TO DO in 2.5).
9. **Third-party data.** Creators, year, title and licence of the two TECRDB releases (references carry TO DOs). The re-curated release should be cited to its creators, who may also be asked to comment on sections 3.5 and 4.5.
10. **Supplementary items promised by TO DO**: the table of about one hundred readings, the three figures, the table by year and publisher.

### 5.3 Declaration of AI use

1. **Accountability.** "The human author directed the work and has not yet reviewed individual findings." The journal requires that the authors take full responsibility for all content. In its present state the manuscript cannot be submitted, and the declaration says so honestly. The final statement must say what the author verified personally: which findings, which calculations, which references.
2. **Judgements made by the AI.** The caveat assessment that set aside 156 rows, and the inspection of 14, 18 and 5 items in section 5, were made by the AI assistant. The journal will ask for human repetition (the TO DO foresees two people) and for agreement statistics. "We" in "It led us to set aside" should match who decided.
3. **Literature.** The search and the summaries were produced by the AI, and most cited works are not read in full. The journal will ask the author to confirm that every reference exists, says what is claimed, and was read by a human. Three arXiv preprints, Manoj et al. and Simons & Washburn have no authors or titles in the reference list; unverifiable references in an AI-drafted text are precisely what editors now check first.
4. **Text.** The whole draft was written by the AI. Say so plainly (the declaration does) and state the extent of human revision.
5. **Model identification.** Exact identifiers, versions and dates for each model, including the one called only "Claude" and the one called "Claude Haiku"; settings; whether outputs are deterministic or archived.
6. **Independence.** The second reading and the first extraction code come from models of one provider. The claim of "independent" transcription in 2.5 should state this limit.
7. **Proofs.** "All of them checked by the Lean kernel" covers the proofs, not the statements. Who checked that each theorem statement says what the text says it does? That is a human task and the declaration should name who did it.
8. **Authorship.** With one human author and "[TO DO: co-authors]", the CRediT statement must show that the listed authors meet the authorship criteria; an AI system cannot be an author. Contributions, competing interests (any relation to Anthropic, to openTECR or to the journals of the five articles) and funding are all still TO DO and will be required at submission.

---

## 6. Priority list

1. Do not circulate table 10, section 4.4's named examples or table 5 outside the author group until the rows are compared with the version of record, the five articles are read, and the authors have been contacted. Check now what the public repository discloses.
2. Remove row 2 of table 10 unless reading the article rules out its own stated caveat.
3. Rewrite the abstract and conclusion so that every count is a count of flags in a transcribed text; remove article-level shares from the abstract; weaken the curator sentence.
4. Rewrite 4.3 (heading, first and last sentences).
5. Change novelty claim 1 in section 1.2 to "no published count" and reconcile it with Adams et al. 2004.
6. Correct "serious" (Chirico), remove or source the Hartgerink criticism and the openTECR practice.
7. Replace "refutation"; define "refusal" as a property of numbers and premises.
8. Complete the ethics, data and AI statements as listed in section 5; the author's personal review of findings is a precondition for submission.
