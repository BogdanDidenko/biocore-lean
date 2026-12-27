# Referee report 1: BioCore manuscript

Basis: the manuscript, `results_model_cycles.md`, `ModelEnergyCycles.lean`, `TecrdbLoops.lean`, `TecrdbCycles.lean`, `BindingTables.lean`, `Axioms.lean`, the source files of all 18 theorems of table 1, both CSV tables, the four figures and `README.md`. I read the Lean statements; I did not run the build. I did not have the cited articles, so statements about their content are unchecked here.

## 1. Claims stronger than their source

### 1.1 Serious

**C1. Binding rows: the theorem refutes one number; the text speaks of a printed value with its rounding interval (4.3.1, table 7).**
"The theorems use the end of the rounding interval of the printed ΔG that lies nearest to the bound".
Source: each theorem says that a single value (−19.75, −66.5, −16.45, −8.55, −7.25) is not `R * T * log K`. Neither the printed value nor the interval occurs in the Lean statement. The extension to the interval is a true one-line monotonicity argument, made outside the kernel.
Best repair: restate the five theorems with `g ≤ −19.75` (or `g ≥ −8.55`) as a hypothesis. Otherwise write: "Each theorem refutes the end of the rounding interval that lies nearest to the bound. Every other value in the interval lies further from the bound, so it is excluded by the same inequality; this last step is made here and is not part of the Lean statement."

**C2. The gold nanoparticle row violates the declared premise (table 7, row 2).**
Table 2 declares "1:1 binding", and table 7 records that "the source fits a sequential binding model". The premise is therefore known not to describe this row. The informative fact is another one: the printed ΔG equals ΔH − (−TΔS), whereas the sum of the same cells agrees with the constant.
Repair: remove the row from the five (and change "five" everywhere), or present it separately as a check of ΔG = ΔH − TΔS among printed cells, with its own theorem.

**C3. "For each cycle found, the Lean file holds three statements ... The rates are integers, and their signs are allowed by the bounds of the file." (4.1.1)**
Source: the bounds occur only in comments of `ModelEnergyCycles.lean`. No Lean statement mentions a bound, and none mentions that exchange reactions are closed. That the file *permits* the cycle, which is the headline finding, is established by the reader and the search program.
Replacement: "The rates are integers. That their signs lie within the bounds of the file is checked by the reader outside Lean; the bounds are listed in the comments of the Lean file."
Better repair: add `lo`, `hi` and a decided statement that the scaled rates lie within them. This is a small addition and would close the most visible gap between text and proof.
Figure 1 has the same gap: "a wrong certificate fails in the kernel" is not true of a rate whose sign the file forbids.

**C4. The pH allowance compares two different quantities (4.2.4, figure 4).**
"the window of ±0.15 alone allows a factor of up to about 2 between two correct records. The largest refused factors of the seven cycles ... lie between 1.55 and 2.35, so a difference in pH within the window may explain these refusals".
The factor 2 (10^0.30) is a ratio between *two records* at opposite ends of the window. The tolerance *f* is a deviation of *one constant* from the value at the common condition. Taking the centre of the window as the common pH, a reaction that releases one proton deviates by at most 10^0.15 = 1.41, which is below 1.5. On this argument the pH window alone explains none of the eleven refusals, provided each reaction exchanges at most one proton. The shaded band "from 1.5 to 2" in figure 4 is then wrong.
Repair: compute, for each cycle, the largest closure gap that the actual pH values of its records can produce, with the proton number of each reaction, and report that number. Until then: "At one released proton, a record at the edge of the pH window differs from the value at its centre by a factor of at most 1.41. Differences in temperature, ionic strength, magnesium and proton number come in addition and are not corrected."

**C5. "In five rows ... the printed Gibbs energy cannot follow from the printed constant within stated bounds." (Abstract)**
The interpretive premises (standard state 1 mol/L, 1:1 binding) are absent. They are also absent from the Lean statements, where they occur only in comments; so are the "one common condition" of the cycles of constants and the matching windows. This contradicts section 2.3: "Each application states its premises in the theorem itself or in the definitions of the bounds that it uses", and the abstract: "Every refusal names its premises".
Replacement for 2.3: "Numerical premises stand in the theorem or in the definitions of its bounds. Premises of interpretation, such as the standard state or the common condition of a set of records, stand in the comment above the theorem and in table 2."

**C6. "The same check accepts a consistent row" (4.3.1)**
Source: the Lean `example` only shows that the numerical hypothesis of the "too high" test is not met for ΔG = −10.35. It does not prove a witness, and it does not run the "too negative" test.
Replacement: "For the first row of the same table (...) the test for a too high value does not apply." Better: prove a witness, as was done for the cycle of 2-propanol and homoserine dehydrogenases.

### 1.2 Moderate

**C7. "in only 3 of 79 models of the BiGG database [2]" (1.1)**
Section 4.1.4 says that the supplementary table has test values for 65 BiGG models; the results file says the other 14 have none.
Replacement: "and flagged 3 of the 65 BiGG models for which test values are given".

**C8. "Numerical solvers work with rounded numbers and a tolerance." (section 5)**
Section 6.1 cites MONGOOSE, an exact-arithmetic tool for the same kind of model.
Replacement: "Flux analysis commonly uses floating-point solvers with a tolerance; exact tools exist [40]. Here the rates are integers ..."

**C9. "It ... reports 20,657 theorems checked." (2.3)**
The README says that the count includes lemmas generated by Lean for definitions, and 18,601 entries are generated Rhea reactions. As printed, the number suggests a library a hundred times larger than its 160 named core theorems.
Replacement: "It covers the 160 named theorems of the core, the generated statements on Rhea reactions and all examples of this article."

**C10. "None was flagged, as expected from a program designed to give models without such cycles." (4.1.4, negative control)**
Zero positives in a collection expected to be clean show a low false-positive rate. They say nothing about sensitivity. The agreement on iJN746 is the only positive control.
Replacement: "None was flagged, so the test gives no false alarm on a collection built to be free of such cycles." Add how many of the 65 BiGG models with published values were tested and how many verdicts agree. The design claim needs its citation at that sentence.

**C11. "The cycle of figure 3 is a mechanism in the file that permits such a yield."**
The link to the published infinite yields is inferred; the published study may have used another version of the model or another cycle.
Replacement: "An unlimited yield is what a file with the cycle of figure 3 permits."

**C12. "A complete search for a certificate then finds every inconsistency of the stated type." (2.2)**
True as mathematics. No example uses it: the published refusals use a sound direction only, and the exact criterion is used once, as a cross-check for one cycle. The sentence invites the belief that the searches in section 4 were complete.
Add: "The searches of section 4 are described there; for the cycles of constants the search was limited to three or four reactions."

**C13. "four still fail at a factor 3" (Abstract; 4.2.3)**
The alanine and glutamate dehydrogenase cycle has a gap of 27.92 against 3³ = 27, so it passes the line by 3 %, less than the rounding of a constant printed as 2.2. The table prints "3.0", which hides this.
Replacement in 4.2.3: "The fourth cycle exceeds the limit by 3 %, less than the rounding of its printed constants; three cycles fail clearly." Abstract: "three still fail clearly at a factor 3", or give the factor 2 count.

**C14. "The refusal of an ATP-generating cycle rests on one assumption" (section 5)**
It also rests on the direction law at one common set of potentials and on the stoichiometry read from the file.
Replacement: "Beyond the laws and the data read from the file, the refusal ... rests on one assumption".

**C15. "whatever the concentrations are" / "for all concentrations" (4.1.2, section 5)**
Correct, but three of the four cycles cross a membrane, and a biochemist will ask about the membrane potential. Because each species has its own unrestricted potential in each compartment, the electrical term is covered. Say so: "The potential of an ion in a compartment includes its electrical term, so the result holds at any membrane potential."

### 1.3 Table 1, row by row

| Row | Check against Lean | Verdict |
|---|---|---|
| Reachability by conserving steps | Two directions, any composition matrix, amounts of any sign | Agrees |
| Unknown reactions | One direction, any relation whose steps conserve | Agrees |
| Certificate for an impossible net change | Two directions, non-negative real extents. The matrix is arbitrary; conservation is not a hypothesis | Statement agrees; the label "Conservation" does not. Use "Linear algebra; applied with conservation" |
| Balances known within intervals | Two directions, finite bounds, arbitrary matrix | Agrees; same remark on the label |
| Loop characterisation | Two directions; the loop is nonzero and its nonzero entries have the signs of the pattern | Agrees |
| Certificates with bounds on potentials | Two directions; needs lower ≤ upper bound | Agrees ("interval" implies it) |
| Certificates with bounds on activities | Two directions; needs RT > 0 and positive lower bounds | Agrees |
| Net conversion runs downhill | One direction | Agrees |
| Yield ceiling | One direction; rates admissible and not all zero, uphill conversion has positive Gibbs energy | Agrees. Add "at the given potentials" |
| Existence of some conserving network | The potentials are existentially quantified: **some** potentials in the intervals | Incomplete. Write: "is performed, at some potentials within the intervals, by some network ...". Also state that the network in the proof is the single step itself, so the content is the upper bound |
| Cycle criterion for reaction values | Two directions | Agrees |
| Wegscheider conditions | Two directions. Lean has no positivity hypothesis, and its logarithm of a non-positive number is a convention | Write "of positive equilibrium constants" |
| Cycle criterion with bounds | Two directions; the "contradiction" is q·hi < p·lo | Agrees; define "contradicts the bounds" |
| Spontaneous loop against bounded energies | One direction; the cycle must be nonzero | Agrees |
| Closed system | Assumes differentiable amounts, and G **Fréchet differentiable** along the trajectory for t > 0 | "partial derivatives" is weaker than what is assumed. Write "G is differentiable with the potentials as its partial derivatives" and add "at fixed temperature and pressure" |
| No return | One direction, earlier time ≥ 0 | Agrees. "leaves damped oscillation possible" is a remark without a theorem; mark it as such |
| Gibbs energy against its constant | One direction. Also quantifies over R up to a bound; T ≥ 0; the limit uses a whole-number bound on ln K | Add "R up to a stated bound" and "a limit computed with ln K rounded outwards to a whole number" |
| Mirror statement | One direction, lower bounds on R and T | Same additions |

**Law labels are inconsistent.** Net conversion is marked "direction, state functions" and the loop characterisation "direction" only, although both use the same `Admissible`. The closed system assumes that amounts change only by the reactions, yet has no mark for conservation. The spontaneous loop is marked "conservation" because the cycle leaves amounts unchanged, a different condition from the conservation of elements defined in 2.1. For ten of the eleven cycles of constants no element balance is stated in Lean; for the eleventh, C, N, O and P are, and hydrogen is left out. The Lean comments attribute the binding theorems to "laws S and E", the manuscript to state functions. Define what a mark means and apply it uniformly in table 1, table 2 and figure 2.

## 2. Soundness of the examples

### 2.1 Model files
*Proved:* the listed reactions conserve elements and charge; the integer rates give the stated net effect; no potentials with ATP hydrolysis not uphill make the rates admissible.
*Assumed or done outside Lean:* the reading of the file, the bounds, the closure of exchange reactions, the formulas of iJN746 (taken from iJO1366).
*Objections:*
1. The refusal proof does not use the conservation statement; it uses the net effect and the net-conversion theorem. Table 2 lists conservation as a law used for the refusal. The figure 2 caption is accurate; table 2 should follow it.
2. The theorem concerns one rate vector. By `admissible_iff_sign` it extends to every vector with the same signs. This is stronger, already available, and unmentioned.
3. Once the net effect is known, the refusal is immediate. The text should place the value in the exact certificate and the reusable theorem.
4. How were these four files chosen? "a limited first run" (6.1) is not enough. State which files were tested, how many, and the outcome of each.
5. The comparison with the diatom article is neutral in wording, but "Which bounds were used in the published test is not known to us" leaves the reader to infer a contradiction. The open [TO DO] on the S4 scripts must be done before submission.

### 2.2 Cycles of equilibrium constants
*Proved:* no species values reproduce the constants within the declared intervals.
*Assumed:* factor 1.5; one common condition; that records with the same written reaction use the same convention for K′.
*Objections:*
1. The pH argument, see C4.
2. Convention and unit errors: whether a record includes [H⁺], water or a unit factor. With dehydrogenase constants of 10⁻⁸ to 10⁻¹⁰ this is the first explanation a specialist will propose, and the text does not mention it. Check the source of each record in the four cycles of table 5.
3. Within the glutamate and glycolate dehydrogenase cycle, the matched records of glycolate with NAD run from 7.6 × 10⁻¹⁰ to 2.9 × 10⁻⁷, a factor of about 400. The cycle is refused despite this. The spread belongs in the text, since it shows both the strength of the rule and the state of the data.
4. "Four cycles" rest on few independent sources: 38EUL/ADL occurs in three of the four. The present text says only that refusals "are not independent" and does so far from table 5.
5. The four refusals at factor 3 are the strongest claim and the only ones without a theorem. Generate them; the present [TO DO] calls this optional.

### 2.3 Binding rows
*Proved:* see C1. *Assumed:* standard state, 1:1 model, ranges.
*Objections:* selection of the rows is an open [TO DO] and is essential, because five rows from an unknown number of tables support no statement beyond themselves; the version of record is unchecked; row 2 violates the premise (C2). For the E6/E6AP/p53 row, ΔG agrees with ΔH and TΔS, which points to a mismatch between constant and enthalpy fit; say this in one sentence.

### 2.4 Formula and mass (4.3.2)
There is no Lean proof, no method and no supplement. It does not support the central claim. Remove it or move it entirely to the supplement.

## 3. Central claim

The abstract and introduction say clearly what the library is. What it achieves is less clear. The paper emphasises exact criteria, while the examples use three one-directional theorems with their mirror. Fourteen of the 18 rows of table 1 play no part in a refusal of section 4 beyond one cross-check, and figure 2 shows this as an almost empty right half.

Missing for conviction:
1. One Lean statement printed in the paper, for example the refusal for iJN746 with its data. A paper on formal statements that shows none asks the reader to take the form on trust.
2. One example that uses an exact criterion in both directions: refused with a certificate, and admissible with a witness. The cycle of 2-propanol and homoserine dehydrogenases already has both (refused at 1.5, consistent at 4). Move it to the centre of 4.2.
3. One example where potentials or activities have bounds, since those theorems are presented as main results.
4. The effort for a new example: lines of data, time to check.
5. A public commit, the reader and the generators. Without them a referee cannot reproduce the route of figure 1.

## 4. Structure

- Section 3.2 mixes method with results (counts of compared reactions, comparison of formats). Keep the principle in 3.2 and move the counts to 4.1.
- Section 4.1.4 mixes evidence, a re-run of a published test and a control. Put each model's evidence beside the model in 4.1.3 and keep one short paragraph on controls.
- Section 4.2.2 introduces the closure gap after the theorem and before its use; it belongs in 4.2.1 with the tolerance.
- Section 5 ("What the proofs add") repeats 1.2 and 3.2. Merge it into a short discussion after the examples.
- Section 6 joins limitations and related work, and related work repeats 1.1. Fold 6.2 into 1.1 and 1.2.
- The history of withdrawn findings in 6.1 is method: one sentence in 4.1.1 ("Only files that state their own bounds were used") and the details in the supplement.
- Figures are cited out of order: figure 2 before figure 1 in the body (2.2 and 3.1). Renumber.
- About sixteen [TO DO] notes remain, several of them on evidence (selection of rows, S4 scripts, version of record, three unread references).

## 5. Style rules

**Does it read as a presentation of a working library?** Sections 1 to 5 do, for the most part. Section 6.1 reads as a list of things that were not done: seven paragraphs, with "not compared", "not examined", "not contacted", "untested", "not known" in close succession. Cut it to about four short paragraphs.

1. S1, 6.1: "The proofs give no numerical result beyond the arithmetic. A refusal does not say which reaction, record or cell should be changed, or why the file or table is as it is." → "A refusal locates an inconsistency in a set of data; finding its cause needs the source."
2. S1, 6.1: "We have not contacted the authors of any model." and "the authors of the binding tables have not been contacted" → one sentence in the ethics statement.
3. S1, 6.1: "Two results of that run were left out: the model iAT_PLT_636 ..." → supplement.
4. S1, 6.1: "and we have not examined these differences" → examine them, or move the count to the supplement.
5. S1, 6.1: "Our statements that no published work was found rest on two literature searches with known gaps and, in part, on works that we know only from abstracts or records." → "Statements on prior work rest on two literature searches described in the supplement." Read the cited works.
6. S1/S6, 4.3.2: "These findings are results of a program without a Lean proof." → remove with the subsection.
7. S1, 1.3: "The physics and most of the mathematics are known. The contribution is the form of the statements" → "BioCore gives known physics a form that can be checked: exact, with explicit premises, valid for every value of the unknowns."
8. S1, section 5: "Every inconsistency in section 4 was found by ordinary arithmetic before it was proved. The formal statement adds four things." → "The formal statement adds four things to the arithmetic that found each inconsistency."
9. S3: tolerances "are chosen by us and are described as ours" (2.3), "so the premise is ours" (4.2.1), "premises chosen by us" (table 7) → keep 2.3 only.
10. S3: absence of a rate law in 2.3 ("No rate laws") and 6.2 ("It assumes a rate law, and BioCore needs none") → keep 2.3.
11. S3: the misreading risk in 3.2 ("The numbers in the Lean file must be those of the published object") and 6.1 ("The kernel cannot detect a number that was read wrongly") → keep 3.2.
12. S3: "checked by the kernel" as a benefit in the abstract, 1.2, 1.3, 3.1, 3.2 and 5 → abstract, 1.2 and 3.2.
13. S3: quantification over all unknowns in 1.2, 1.3, 3.1, 4.1.2 and 5 → 1.2 and once in 4.1.
14. S3: the audit of accurate masses in 1.1 and 6.2; the component-contribution method and eQuilibrator in 1.1 and 6.2; Fritzemeier *et al.* in 1.1, 4.1.1 (twice), 4.1.4, 6.1 and 6.2 → once each in the introduction, and where a result is compared.
15. S3: "one common condition" in table 2, 4.2.1 and 5 → 4.2.1 and table 2.
16. S2, 6.2: "are the right tools when values are needed" (implied contrast) → "give consistent estimates of the values."
17. S2, 1.1: "A fit turns inconsistent records into consistent estimates; which cycles of records cannot hold is a separate question." → "Section 4.2 lists cycles of records that cannot hold together."
18. S5, 4.2.2 and 4.2.3: bare *f* in prose and headings ("refused at *f* = 1.25") → "refused at a tolerance factor of 1.25".
19. S5, tables 5 and 6: "38EUL/ADL" and similar codes → keep in the tables, with the full references in the supplement.
20. S5, table 3 and 4.1.4: "ALDD2x_copy2 as ALDD2xr" in prose → "lists the first reaction under a slightly different identifier".
21. S5, 6.1: "iECDH10B, iECIAI1_1343, iSF1195 and iMM1415" → "four of the models", names in the supplement.
22. S5, 4.1.1: "sink", "demand" and "exchange" reactions are used without definition → "every reaction that moves matter into or out of the system (exchange, demand and sink reactions)".
23. S4, abstract and 1.3: "factor 1.5 of its records" appears before the interval rule → "within a factor 1.5 of the range of its records".
24. S4, 4.1.1: "Recon3D ... the test finds no cycle" and iJO1366 appear without saying that further files were tested → list the tested files first.
25. S6, 4.1.3: "The article states that the entire content of the model is available from the BiGG site, so the file used is the distribution of its authors." → table 4, column "File used".
26. S6, 1.3, item 3 repeats abstract counts → "We apply the library to three kinds of published object (section 4)."
27. S6, section 7: "The main work lies in the reading of files. Such a screening is a separate study." → delete.
28. S7, 4.2.2: "describe a machine that turns for ever and converts nothing" → "describe a cycle that runs spontaneously without net conversion".
29. S7, 4.1 heading: "permit ATP from nothing" → "permit ATP synthesis without inputs".
30. S7, 3.2: "A formal statement must say what the text says that it says." → "The formal statement must match its description in words."
31. S8, 4.1.4: "in agreement with our result. ... Which bounds were used in the published test is not known to us." → "The article does not list the bounds used in its test", if the article confirms it.
32. S8, 6.1: "documented that the way in which model files are read affects such verdicts; the authors of the tool replied" → confirm from the full texts, then paraphrase with citations.
33. S9: "[TO DO: state how the five rows were chosen]" and the unread references 40 to 42 → resolve before submission.

## 6. Verdict

**Major revision.** The Lean statements that I read are correct as statements, and table 1 matches them with the small corrections above. The gaps lie between the statements and the prose: bounds outside Lean, one refuted value for an interval, a row that violates its premise, and a pH argument that compares unlike quantities.

Five changes that would most improve the paper:
1. Close the gaps in Lean: put the flux bounds of the four models into the statements, restate the binding theorems for the whole rounding interval, and generate the refusals at a factor 3.
2. Redo the pH argument for each cycle with the proton number and recorded pH values, correct figure 4 and 4.2.4, and check conventions and units at the source for the four cycles of table 5.
3. Remove or recast the gold nanoparticle row; state how all rows and all model files were selected; remove section 4.3.2.
4. Print one complete Lean statement, and make the refused-and-consistent pair for 2-propanol and homoserine dehydrogenases the worked example of an exact criterion.
5. Cut and merge sections 5 and 6, apply the law labels uniformly, resolve every [TO DO], and release the reader, the generators and the commit.
