# Iteration 1: reader report (synthetic chemist, reads meta-research, no proof-assistant experience)

Read once, start to end: `/home/claude/audit/paper_brief.md`, then `paper/manuscript.md`. I did not open the result files or the Lean sources, so everything below is what a reader of the manuscript alone sees. Where I checked arithmetic, I did it by hand from numbers printed in the manuscript.

---

## 1. What I think the paper found, and where the manuscript made that hard to see

**Three sentences.** In the PubMed Central text of several thousand open-access articles, about 3–4 % of calculated accurate masses and calculated elemental analyses are not the values of the formula printed beside them, and where a found value is printed it mostly agrees with the printed calculation, so the usual cause looks like a mistyped or incomplete formula and not a bad measurement. A smaller number of rows in calorimetry tables print a ΔG that does not follow from the K_d or from ΔH and TΔS in the same row, and eleven of 26 small cycles of enzyme equilibrium constants in a curated database do not close within a factor 1.5 per constant. I should care because a program or reader that takes my formula from the text gets the wrong compound, and because every one of these slips can be caught by a check that costs me a minute before submission.

**Where that was hard to see.**

1. The most useful sentence for a chemist ("the rates describe the print, not the experiments ... the formula is the likely misprint") first appears in section 4.1. The abstract and introduction give counts and never say what the counts most probably are. After the abstract alone I thought the claim was "3.4 % of HRMS data are wrong".
2. The introduction is a literature review until 1.5, and 1.5 lists kinds of contribution, not results. No result is stated in the introduction.
3. The title and the abstract lead with "machine-checked refusals". The word "refusal" is not defined until section 2, and it covers 16 items out of about 2,200 findings. The part that concerns almost every reader (masses and elemental analyses) is not a theorem at all, as 2.7 says in its last sentence.
4. Four heterogeneous objects (masses, elemental analyses, ITC tables, a database of enzyme equilibria) sit under one framework of "three laws". For masses and elemental analyses the manuscript itself says only atom counting is used, so the laws C, S, E are overhead for two-thirds of the results.
5. The abstract says "three of them in 10,335 open-access articles", but the mass denominator is 2,601 articles and the elemental-analysis denominator 1,414. I could not tell from the abstract which number the rates refer to.
6. The repeated "(not read in full)" marks (about forty in the introduction) make the prior-art section hard to read and make me doubt it. I understand they are working marks; as a reader I report that they dominate the introduction.
7. There is not one worked example of a mass finding or an elemental-analysis finding anywhere. I had to imagine what a "small group" or "no reading" case looks like.

---

## 2. Places where I did not understand what was done or why

### Abstract and terms

- "do not match the printed molecular formula under any of about one hundred readings". "Reading" is not explained in the abstract. Missing: one clause such as "(ion or neutral, forty adducts, electron mass counted or not)".
- "These eleven refusals ... are theorems". "Refusal" is undefined here. To me it sounds like a rejection by a referee.
- "In a pre-registered test, database curators had not corrected our suspect records more often than others." I could not tell what was tested, which records, or what it means for me. See also 3.5 below.
- Section 2, definitions: "A *refusal* is a finding for which it is shown that no values within declared bounds satisfy the laws." Missing: who declares the bounds and on what grounds. That turns out to be the authors, by choice (2.6, last sentence); it should be said at the definition.
- "**Law S** is the second law in the form that a reaction runs only down its Gibbs energy." Then 2.4: "Laws S and E require ΔG = RT ln K_d". For me ΔG° = RT ln K_d is the definition of the standard Gibbs energy of binding. I do not see what law S contributes here, or how S and E differ in this use.

### 2.1 Corpus

- "The query for accurate mass ... had 17,783 hits, of which we took the first 3,000." First in what order? If the order is relevance or date, the sample is skewed in a way I cannot judge. (There is a TO DO; I flag that the answer changes how I read every rate.)
- "The first gave 7,611 articles, in which accurate masses and elemental analyses were checked." The two queries took 3,000 + 1,500 = 4,500 articles. Where do the other 3,111 come from? Later, 2,601 articles carry mass statements and 1,414 carry elemental analyses: are these subsets of the 3,000 and 1,500, or of the 7,611?
- "Three queries for calorimetry gave 4,762 distinct articles" but "The second gave 2,724 further articles on calorimetry". Were 2,038 calorimetry articles in the first round, or not delivered?
- Missing entirely: publication years, journals and publishers of the corpus. Without them I cannot tell whether the rates describe 2005 or 2025, or one publisher.
- "Two small further sets, on fermentation balances and on respiratory quotients, were retrieved but give no result in this article." Why tell me?

### 2.2 and 3.1 Accurate mass

- "one of about forty adducts ... with and without the mass of the electron". The list is not given. I need it, because the classes depend on it. In particular: are losses of a counter-ion included ([M − Cl]⁺, [M − Br]⁺, [M − PF₆]⁺, [M − OTf]⁺, [M − BF₄]⁺)? Are [M + NH₄]⁺, [M + K]⁺, [M − H₂O + H]⁺, [M − H]⁻, [M + HCOO]⁻, [M + Cl]⁻, [2M + Na]⁺ included? For salts, the commonest honest "mismatch" is a formula written for the whole salt beside a mass of the cation.
- "taken as an ion with a charge from −3 to +4". Is the mass divided by the charge (m/z)? Not said.
- "The tolerance was 0.0016 mass units for values printed with four decimals". Chemists work in ppm. 0.0016 is 8 ppm at m/z 200 and 1.6 ppm at m/z 1,000. Why an absolute tolerance, and why this value?
- "(ii) it differs from a declared reading by a small group such as O, C or CH₂". What is a "declared reading"? If the program tries all forty adducts whatever label the article prints, then I do not understand the sub-class "an exchange between H⁺ and Na⁺ (25)": such a value would already have matched the other adduct. If the program honours the printed label, that contradicts "matched under any of about one hundred readings".
- The five classes can overlap (a difference of exactly C, 12.0000, is also a one-digit difference in many masses). The order of precedence is not given.
- "Isotope label, not judged | 2,519". That is 6.5 % of all statements. Deuterated or ¹³C-labelled compounds are nowhere near that common. I suspect the parser counts isotope annotations such as "C₁₀H₁₀⁷⁹BrNO" or "³⁵Cl", which are not labels. If so, these are ordinary statements that were dropped, and the text should say so.
- "A further 149 were dropped because the sentence itself qualifies the value". I do not know what "qualifies" means here. An example is needed.
- "No reading gives the printed mass | 721". This is the largest class, 55 % of the findings, and the text says nothing more about it. How large are the differences? Are they concentrated in a few articles, or in heavy molecules?
- "Average molar mass printed as exact mass | 222". For peptides, oligonucleotides, dendrimers and polymers, measured by MALDI or at low resolving power, the average mass is the correct calculated value. Does the class include such cases? A mass distribution of the 222 would tell. This may also bear on the factor of ten against Christmann in 4.2.
- "In 728 of the 1,022 statements ... the found mass lies within 10 ppm of the printed calculated mass. ... so the formula is the likely misprint." What about the other 294: no found value printed, or a found value that disagrees? And a second explanation is not mentioned: formula and calculation are both right in the author's mind but refer to different species (formula of the neutral or of the salt, mass of a fragment or adduct outside the list).
- "22 % of the articles with such statements". How are the 1,314 distributed over the 575 articles? One article with a house convention outside the hundred readings would give many findings.
- "The denominator includes the statements that were not judged." Then the rate among judged statements is higher (1,314 of about 35,400). Which rate do the authors want quoted?
- "An informal check by eye of 14 random confirmed statements ... found 13 real mismatches". Checked against what, by whom? Section 5 then mentions checks of "18 elemental analyses and 5 binding tables" that appear nowhere in the Results.

### 2.3 and 3.2 Elemental analysis

- "accepted if all elements agreed within 0.06 percentage points, and flagged if any element differed by more than 0.31". Why these two numbers?
- "the whole printed formula, including salts and solvates, had to be readable by a strict parser". What does the strict parser reject? How does the text handle the very common case where the solvate is named in the compound name or in a following phrase ("·0.5 H₂O", "with 0.3 equiv. CH₂Cl₂") and not in the formula after "calcd for"?
- "697 of 1,069 flagged statements were confirmed". For masses the loss from 1,802 to 1,314 is itemised; for elemental analysis the 372 lost statements are not.
- "Metals occur in 99 of the confirmed statements." For masses, formulas with metals were excluded from the confirmed set. Why the different treatment?
- "In 555 ... In 35 ... in 58". These sum to 648; 49 are unaccounted for (TO DO noted). Also "within 0.4" is said only in brackets: 0.4 percentage points for every element?
- "After the percentages had been exchanged between statements, a candidate fitted in 6 of 659 cases". Table 4 gives 697 − 30 = 667 searched statements. Why 659?
- "In 161 of them exactly one candidate fits." So in 107 several candidates fit. What is then reported as the "nearby formula"?
- Table 4, "Not resolved | 399". Section 4.3 discusses only the 305 of them where found agrees with the calculation. The other 94 are not discussed.

### 2.4 and 3.3 Binding tables

- "A row failed if the difference under both signs exceeded the printed errors, three times this rounding tolerance and 0.15 kcal/mol." All three at once, that is, the largest of the three? What if the table is in kJ/mol? What if it prints ΔS in cal/(mol K) and not TΔS: which temperature is used?
- "Units and scale factors were read separately for each column." Headers such as "K_a × 10⁻⁵ (M⁻¹)" and "K_d (10⁻⁶ M)" are used with both meanings in the literature. A wrong guess gives a mismatch of many kcal/mol. How was this decided, and how many of the "75 rows by more than 2 kcal/mol" have such a header?
- Not said: how the program excludes ΔG values that are not calorimetric (computed or docking ΔG printed beside an experimental K_d; ΔG from van 't Hoff analysis at another temperature; K_d from SPR or fluorescence in a table whose ΔH is from ITC; competition experiments; apparent constants per site). "Not a binding table or a caveat might explain the numbers" is the only rule and it is not written down (TO DO noted).
- "The flagged tables, 213 in 198 articles, were read a second time. After that reading, 156 rows in 59 articles were set aside". How many rows were flagged before this step? I cannot follow the path from 9,394 rows to 135 and 30.
- "9,394 rows in 1,227 articles; 2,523 rows were set aside". Are the 2,523 part of the 9,394?
- "Closes only with the sign opposite to the heading (program reading only) | 362 | 96". A minus sign is exactly the character most often lost or changed (hyphen, en dash, U+2212) in conversion to PubMed Central text. Before any comparison with the publisher's page this row may mostly measure the conversion.
- "135 | 43" and "117 | 38": do articles appear in both the closure and the constant counts? Total distinct articles with any finding is not given.

### 2.6, 3.4, 3.5 Cycles and the pre-registered test

- "The re-curated collection contains 202 small cycles. Of these, 39 have records at matched temperature and pH, and 26 of the 39 are distinct." Distinct in what sense? What makes 13 of them duplicates?
- "temperature within ±2.5 K and pH within ±0.15". Most cycles in table 6 are dehydrogenase reactions that release one proton, so the apparent constant K′ changes tenfold per pH unit. Two records 0.3 pH units apart then differ by a factor 2 for that reason alone, more than the tolerance f = 1.5. In a cycle the protons cancel only if all records are at the same pH. The manuscript names ionic strength and pMg as open conditions but does not discuss the pH and temperature windows it chose itself. In 3.6.1 the records span "pH 7.9 to 8.02" while table 6 prints "7.9".
- "the true constant of each reaction lies between the smallest and the largest matched record, widened on each side by a factor f". So when a reaction has several matched records, the premise already takes the whole spread. Good, but how many records does each reaction of each cycle have? Table 6 does not say.
- Table 6, columns "Closure gap" and "Refused up to f". By my arithmetic the last column is simply the n-th root of the gap for a cycle of n reactions (cycle 199: 1.95⁴ = 14.5; cycle 12: 5.9³ = 205; cycle 119: 6.45⁴ = 1,731). If so, say it in one sentence. As printed I thought these were two independent results.
- "Refused up to f" is given in steps of 0.05, not explained.
- The source codes begin with the year: 38EUL/ADL, 37EUL/ADL, 52BUR, 55BLA/WRI3. A chemist reads this as "measurements from 1937–1960 do not agree with each other to a factor 1.5", which is unsurprising. The text never mentions the age or method of the records.
- 3.5: "the rates were 5.7 % (n = 141), 8.0 % (n = 25), 6.4 % (n = 109) and 12.5 % (n = 8) for the four lists of suspects." The lists are not named or defined (TO DO noted). I cannot evaluate a test whose groups are unnamed.
- "353 of the 3,943 records of the original release", but 2.6 says the re-curated release has 3,959 records. If records were changed or removed, where do the additional ones come from?
- "Pre-registered": the text says the list was fixed with a hash. Where was it registered, and when? A hash kept by the authors is not what readers of meta-research understand by pre-registration.
- The pre-registered test used the original release and the cycle counts use the re-curated one. Do the eleven refused cycles also fail in the original release? Did re-curation remove or create any?

### 2.5 Second reading

- "The model received only the sentence ... It was not told what had been flagged, and the flagged items were mixed with unflagged controls". Good. But "confirmed" then means "an LLM transcribed the same PMC text the same way". The same corrupted character gives the same reading twice.
- "the second transcription leads to the same class". Class as in table 2? Then a finding whose class changed is dropped even if it is still a mismatch?

### 2.7 and 3.6 Machine-checked part: see section 4 of this report.

---

## 3. Places where I felt accused, or where a misleading headline is one step away

For each: quote, the headline it invites, and wording I would find fair.

1. **Title.** "Printed numbers that cannot hold together ... with machine-checked refusals". Headline: "Mathematical proof that published chemistry data are wrong". Suggest: "Consistency of derived numbers printed in chemistry articles: calculated masses, elemental analyses, binding tables and equilibrium cycles".

2. **Abstract.** "1,314 (3.4 %; 575 of 2,601 articles) do not match the printed molecular formula". Headline: "One in five chemistry papers has wrong mass data". Suggest: "In the PubMed Central text of 2,601 articles, 1,314 of 39,008 calculated masses (3.4 %) are not the mass of the formula printed beside them under any of about one hundred conventions; where a found mass is printed it usually agrees with the printed calculation, which points to the printed formula. No statement has yet been compared with the publisher's version."

3. **Abstract.** "697 (3.9 %; 377 of 1,414 articles) are not those of the printed formula". Same problem, and elemental analysis is the one technique for which the manuscript itself cites a paper on "manipulations". Suggest adding in the same sentence that in 555 cases the found values agree with the printed calculation.

4. **Section 1.2.** "The requirement, its value and its openness to manipulation have been discussed ..." followed, in 4.3, by "The found values then agree with a calculation that does not belong to the formula, and the printed items alone do not explain this agreement." Read together these two sentences say: 305 elemental analyses have found values that match a wrong calculation, and manipulation is a known problem. That is how I, as a possible author of one of the 305, read it, and how a journalist will. The next paragraph disclaims it, but the disclaimer comes after the insinuation. Suggest: delete "and the printed items alone do not explain this agreement"; write "In both readings the found values agree with the printed calculated values; the audit shows only that the printed formula is not the one from which those values were calculated." Put the first reading (formula differs by more than the test covers: counter-ion, several solvents, formula copied from a neighbouring compound) first and say it is the ordinary one. Move "openness to manipulation" out of the sentence in 1.2 or cite it as the title of Kandioller et al. only.

5. **Section 3.1.** "Of these, 33,591 were fine under some reading and 1,802 were flagged." and section 2.5 and throughout: "confirmed". "Confirmed errors" is what will be quoted. The manuscript defines the word narrowly, but a defined word still travels without its definition. Suggest "reproduced on second reading" or "twice-read findings", everywhere, including table headings.

6. **Section 4.1.** "About one in thirty calculated masses and one in twenty-five calculated elemental analyses in this corpus does not belong to the formula printed beside it. ... about a fifth of the articles with calculated masses and a quarter of those with calculated elemental analyses contain at least one case." This is the pull quote. Suggest opening the paragraph with the two sentences that are now in the middle ("The rates describe the print, not the experiments ..."), and writing the article-level rate as "at least one such statement among a median of N statements per article".

7. **Table 5 and abstract.** "135 rows in 43 articles print a Gibbs energy that does not follow from the printed binding constant". Headline: "Thermodynamics violated in 43 papers". Eighteen of these are unit labels, and the definition depends on the standard state and number of sites. Suggest: "in 135 rows the printed ΔG and the printed constant are not related by ΔG = RT ln K_d at any temperature from 0 to 50 °C; 18 of these agree if the unit label is read differently".

8. **Abstract.** "30 rows in 21 articles violate ΔG = ΔH − TΔS". "Violate" reads as a violation of thermodynamics by the authors. Suggest "do not satisfy" or "do not add up".

9. **Table 5.** "Closes only with the sign opposite to the heading ... 362 | 96". Not counted as violations, which is right, but 96 articles are still listed in a table of faults on the basis of one automatic reading of a character that conversion often damages. Suggest moving this row out of table 5 into the text until it has been compared with the publisher's pages.

10. **Table 7 and sections 3.6.2, 3.6.3, 4.4.** Five articles are named by DOI (two in *Nucleic Acids Research*, one each in *Nature*, *Science Advances* and *Biosensors*) under the heading "Five table rows refused by theorem". The caption says "The source articles were not read in full; the tables were." If my paper were in that table I would feel accused, and I would ask: did anyone read my Methods to see whether K_d and ΔG come from the same experiment, the same temperature, the same model? Was the row compared with the journal's PDF? Was I contacted? Section 4.4 then goes further for two of them: "Such a pattern is expected if the entropy column holds values of another quantity or on another scale and ΔG was computed from that column" and "The printed −67 results if the entropy term is subtracted a second time." These are hypotheses about how named authors made their tables, whatever the following sentence says. Headline: "Lean theorem prover refutes Nature paper". Suggest: (a) read the five articles in full and compare the five rows with the version of record before naming them; (b) contact the corresponding authors and report the answer or its absence; (c) caption: "Five rows in which the printed ΔG and K_d cannot both be read as a standard Gibbs energy of 1:1 binding at 1 mol/L"; (d) in 4.4 keep the arithmetic ("−38.9 − 28.1 = −67.0"; "−38.9 + 28.1 = −10.8, which is also RT ln K_d") and delete the sentences about how it arose; (e) add a column "explanations not excluded" (other standard state, other model, K_d from another method, unit label, transcription by PubMed Central).

11. **Section 3.6.1 heading.** "A cycle: four constants that would drive a perpetual loop". Headline: "Enzyme database contains perpetual-motion machines". Suggest: "A cycle of four constants that does not close within a factor 1.5".

12. **Abstract and 3.4.** "11 of 26 thermodynamic cycles at matched conditions cannot hold". Headline: "42 % of cycles in the reference database of enzyme thermodynamics are impossible". The 26 are a selection from 202, they share records (the glutamate reaction is in four), and the tolerance is the authors' choice. Suggest: "of 26 cycles for which records at similar temperature and pH exist, 11 do not close if each constant may deviate by a factor 1.5; 6 do not close at a factor 2 and 4 at a factor 3. Ionic strength and magnesium, which are mostly unrecorded, may account for part of this."

13. **Abstract.** "database curators had not corrected our suspect records more often than others". Reads as a reproach to the curators (they failed to correct). The actual meaning is the reverse: the authors' flags did not predict real errors. Suggest: "In a test fixed in advance, records that our cycle checks marked as suspect were changed by an independent re-curation no more often than other records; a failed cycle is therefore a poor guide to which record is wrong."

14. **Section 4.2.** "our classifier may assign to this class statements that belong elsewhere". Fair and welcome. But then the 222 "average molar mass printed as exact mass" should not appear as a result in table 2 without that caveat beside it.

15. **Table 6, column "Sources".** Old measurements are named by author code. The caption is careful ("does not say which of them, if any, is at fault"). I found this acceptable. The word "unsuitable" in "one unsuitable record can contribute to several refusals" is a judgement; suggest "one record".

16. **Corpus as a whole.** The corpus is open-access only. A reader will draw the conclusion "open-access journals are sloppy". Section 5 says the rates describe only this corpus; add a sentence that no comparison with subscription journals is made or implied, and that Supporting Information, where most of these data live, was not read.

17. **Data accessibility.** "[TO DO: decide how the tables of individual findings are released before validation is complete]". For me as a potential flagged author this is the most important undecided sentence in the manuscript. Section 1.1 itself cites the criticism that followed public release of unverified flags. The manuscript should say what will be released (I would accept: per-article findings only after comparison with the version of record, and after authors of named rows were contacted), and how an author can respond.

---

## 4. The machine-checked part

**Did I understand what was proved?**

- Binding rows (3.6.2, 3.6.3): yes. I could follow both arguments with a pocket calculator, and I re-derived all five bounds of table 7 from the stated premises (e.g. 0.0019873 × 373.15 × 17 = 12.61; 0.0019872 × 273.15 × 16 = 8.68). They are correct as printed.
- Cycle (3.6.1): partly. I understood the opening ("the product of constants 1 and 2 must equal the product of constants 0 and 3 ... the first product is 14.5 times the second") and the conclusion. I did not understand step 2. "The natural logarithms of the activities in it are ∓0.526 for 2-propanol and acetone, ±2.192 for homoserine ..." meant nothing to me: where these numbers come from, why a mixture is needed, or why I am told that "nobody needs to prepare it". Step 3 ("would then turn for ever") I understood as a picture, not as an argument.

**Under which assumptions?** Clear for the binding rows (table 7 lists them; good). For the cycles, table 8 is good and should come before the example, not after. Unclear points:
- "the gas constant is at most 0.0019873 kcal/(mol K)". Why is the gas constant a premise? R is a defined constant. I guess the proof needs a rational bound; say that.
- "one binding site per constant" is listed as a premise but nothing in the arithmetic uses it. It is really a statement about what K_d means in the source table; say so.
- Why 373.15 K when the row prints 20 °C? I assume to be generous. Say "we allow any temperature up to the boiling point so that the result cannot depend on a misread temperature".
- "K_d is at least 0.1 μM": chosen by the authors by hand for each row? By what rule?

**What does it add beyond arithmetic?** Honestly, for me as a reader: very little, and section 4.6 half admits this ("a short script would report the same rows and cycles"). Specifically:
- For the binding rows the plain calculation (−8.5 against −19.8) is more convincing than the theorem's weaker bound (−12.61). The theorem shows the conclusion survives any temperature and a five-fold error in K_d; that is one sentence of interval arithmetic.
- For the cycles, as far as I can tell from table 6, "refused at f" is equivalent to "closure gap > fⁿ". For cycle 199: 14.5 > 1.5⁴ = 5.06. If that equivalence is exact, the manuscript must say so plainly, because then the three-step argument with laws C, S, E and the mixture is a second route to an inequality I can check in one line. If it is not exact (cycles sharing species, stoichiometric coefficients of 2), show a case where the simple inequality and the theorem differ; that would be the real argument for the formal method.
- "A theorem cannot depend on a tolerance that is hidden in code" (4.6). This I accept as the actual benefit: the premises are forced into the open. It would convince me more if the manuscript showed one case in which formalising a check exposed a hidden assumption or an error in the script.
- "A full build checks 20,632 theorems. They depend only on the three standard axioms of Lean (`propext`, `Classical.choice` and `Quot.sound`)." Means nothing to me. Sixteen of the 20,632 matter here; what are the others? I cannot judge whether "three standard axioms" is good or bad.
- The theorem names in code font (`not_fromSpeciesValuesWithin_of_spontaneous_loop`) do not help a chemist; they belong in a table in the supplement.

**What would make it clearer.**
1. Begin 3.6 with a box: "What the proof assistant guarantees: if the premises in the table hold, the conclusion follows, with no arithmetic slip and no hidden tolerance. What it does not guarantee: that the numbers were read correctly, or that the premises are reasonable." (4.6 says this well; it comes too late.)
2. Give for each theorem one line in ordinary notation: premises ⟹ conclusion. For cycle 199: "If each K′ᵢ(true) ∈ [K′ᵢ/1.5, 1.5 K′ᵢ], then K′₁K′₂/(K′₀K′₃) ∈ [14.5/5.06, 14.5 × 5.06] = [2.87, 73.5], which does not contain 1."
3. Replace the mixture paragraph by one sentence ("the proof exhibits a composition at which all four steps would be spontaneous in the loop direction; the numbers are in the supplement").
4. State in one place why it is 1.5 and not 2, since the count halves (11 to 6) between them, and who would regard which as realistic for these data.
5. The sentence "The library also contains the opposite statement for a wider premise: if each constant may be wrong by a factor 4, suitable Gibbs energies exist" confused me: table 6 says cycle 199 is refused only up to 1.95, so I expected "factor 2". Use the same number or explain.

---

## 5. Figures and tables I missed

Planned ones (figures 1–3 as TO DO) are needed. In addition:

1. **Table of worked examples, one per class (masses: five classes; elemental analysis: resolved by nearby formula, not resolved; binding: unit, sign, true mismatch).** Each row: the printed string as it stands in the audited text (article not identified), the recomputed value, the difference, the class, and the reading that would repair it. This is the single most useful missing item; with it I would understand table 2 in ten seconds.
2. **Histogram of (printed calculated mass − mass recomputed from the formula) for all flagged statements**, x-axis in Da from −60 to +60 with an inset from −0.02 to +0.02, vertical marks at 1.0078 (H), 12.000 (C), 14.003 (N), 14.016 (CH₂), 15.995 (O), 21.982 (Na − H), 0.00055 (electron). It would show at a glance how much of "no reading" (721) is structured.
3. **Supplementary table of all "about one hundred readings"**: every adduct and loss with its formula and mass, the charge states, and whether m/z is divided by charge.
4. **Corpus table**: articles and statements by publication year (five-year bins) and by publisher or journal (top 15 and "other"), with the flagged rate in each bin. Without it the rates cannot be placed. If per-journal rates are thought too pointed, give years and publishers.
5. **Distribution of findings per article**: histogram of the number of twice-read findings per article, separately for masses and elemental analyses, with the number of statements per article. Shows whether 575 articles means 575 isolated slips or a few articles with a systematic convention.
6. **Scatter plot for binding tables**: printed ΔG (y) against RT ln K_d at the stated temperature (x) for all 4,923 rows, with the identity line, the ±0.5 kcal/mol band, and the lines on which rows fall if kcal is read as kJ or cal; findings in a different symbol. One picture would replace most of table 5.
7. **Plot of printed calculated %C against recomputed %C** (and the same for H and N) for all 17,831 statements, with the 0.06 and 0.31 bands; and a histogram of the largest difference per statement.
8. **Flow diagrams for all three text audits**, not only one: for binding tables in particular, from rows parsed, through set aside at each step with the reason, to 135 and 30.
9. **Per-record table for the eleven cycles** (supplement): for every record entering a cycle its K′, temperature, pH, ionic strength and pMg where given, method, and year. Table 6 gives one T and one pH per cycle, which hides the spread that matters.
10. **Curve of the number of refused cycles against f**, continuous from 1 to 7, instead of four values in a sentence; with a second curve after an allowance for the pH window.
11. **Table for the pre-registered test**: the four lists by name and definition, n, number changed or removed, rate, and an interval. As printed (3.5) it is one sentence of four percentages.
12. **Table of the 220 and 130 controls** and of the reasons for the 310 mass and 372 elemental-analysis statements lost on second reading.

---

## 6. Practical value

**Would the recommendations change what I do?** Partly.

- "compute the calculated mass and the calculated percentages from the formula as it appears in the final manuscript, and not from an earlier drawing or file": yes, this is exactly where my own slips would come from (a formula retyped in the experimental section after the mass was copied from the drawing program). I would add this to our group checklist.
- "print the formula of the ion that was measured, with its charge": I already do; it is the publisher's required format, as the manuscript says of Christmann's audit.
- Binding-table advice: sensible, not my field.
- "Referees and editors can ask for a consistency check": as a referee I will not recompute forty masses by hand. This recommendation has value only if a tool exists.

**What is missing.**

1. **A tool I can use.** Is the checker available as something into which I can paste an experimental section before submission? The introduction cites an earlier program of this kind (Adams et al. 2004); the manuscript does not say whether its own code can be used that way or how it relates to that program. Without this the recommendations are exhortation.
2. **A recommended sentence format** for each kind of statement that a program can read without ambiguity (ion formula, adduct, charge, electron-mass convention for masses; full formula including every solvate and counter-ion, inside the "calcd for" phrase, for elemental analysis; column headings with unit and explicit sign for tables).
3. **Where the slips arise.** The manuscript suggests typing, conversion and typesetting. Which share is which is the practical question, because the remedy differs (author checklist against production check). That needs the comparison with the publisher's version and, ideally, with the Supporting Information of the same article, where the same compound is usually described again.
4. **What a flagged author should do**, and what the authors will do: will corresponding authors be told? Is a correction warranted for a mistyped formula whose mass and found value are right? A sentence of guidance for editors on proportionality (a formula misprint is an erratum at most) would take much of the sting out.
5. **Elemental analysis**: the practical advice that follows from table 4 is "write the solvate into the formula"; it is not stated.
6. **Machine-readable deposition** (formula as a structure file or identifier beside the text) is the obvious systemic remedy and is not mentioned.
7. For **curators**: "publish the tolerance at which each cycle closes" is useful; add "record pH and temperature of each record beside the cycle", for the reason given under 2.6 above.

---

## 7. Three things to cut, three to expand

**Cut**

1. The proof-assistant detail that a chemist cannot use: theorem identifiers in the text, the list of logarithms of activities in 3.6.1 step 2, the powers of 2.7182818283, "20,632 theorems" and the names of the three axioms. Keep premises, conclusion and one line of arithmetic per theorem; move the rest to the supplement.
2. The prior art outside chemistry beyond what the design needs: most of 1.1 (psychology, nucleotide sequences, image duplication can be three sentences), the paragraph on metabolic and kinetic models at the end of 1.3, the list of Lean preprints in 1.4, and the two retrieved-but-unused query sets in 2.1.
3. The three-law framing (C, S, E) as the organising device for the whole Methods. Keep it inside the cycle section where all three are used; for masses and elemental analysis "the formula has the mass of its atoms" is enough. If the pre-registered test cannot be explained with named lists and a registration record, reduce it to a paragraph in 4.5 and drop it from the abstract.

**Expand**

1. The anatomy of the mass and elemental-analysis findings: worked examples, the list of readings, what the 721 "no reading" and 399 "not resolved" cases look like, the "isotope label" group of 2,519, the distribution per article, years and journals. This is what almost every reader of the chemistry section will come for.
2. Validation and the handling of flagged articles: comparison with the version of record (with the specific risk for minus signs, "CI"/"Cl", "0"/"O" and lost subscripts in the PubMed Central text), reading of the five named articles in full, contact with their authors, and a stated release policy for per-article findings. Until this exists the rates should be worded everywhere as properties of the PubMed Central text.
3. The conditions behind the cycles and the choice of tolerance: pH, temperature, ionic strength, year and method of each record; the effect of the ±0.15 pH and ±2.5 K windows on proton-releasing reactions; why 1.5; and the plain statement of how "refused at f" relates to the closure gap.

---

## Small inconsistencies noticed while reading (not searched for)

- 659 (permutation test, 3.2) against 667 searched statements (697 − 30, table 4).
- 555 + 35 + 58 = 648 of 697 (TO DO present).
- 3,943 records (3.5) against 3,959 (2.6): different releases, but the relation is not explained.
- pH "7.9 to 8.02" (3.6.1) against "7.9" (table 6, cycle 199).
- "factor 4" (3.6.1, opposite statement) against "refused up to 1.95" (table 6).
- Checks by eye of "18 elemental analyses and 5 binding tables" appear only in section 5.
- 3,000 + 1,500 retrieved against 7,611 in the first round; 4,762 calorimetry hits against 2,724 in the second round.
- Section 3.6 says it explains "one example of each of the three kinds of statement"; a reader counts two kinds (cycles, binding rows) until the two binding theorems are distinguished.
- Sums that do hold (checked by hand): table 1 (33,591 + 2,519 + 1,096 + 1,802 = 39,008), table 2 (1,314), small groups (301), 1,492 − 149 − 29 = 1,314, table 3 (17,831), table 4 both columns, table 5 (13 + 5 + 117 = 135), counts of refused cycles at f = 2 and 3 against the last column of table 6, and all five bounds of table 7.
