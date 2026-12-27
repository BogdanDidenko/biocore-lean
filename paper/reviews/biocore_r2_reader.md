# Review round 2, reader report: a metabolic modeller who has never used a proof assistant

Read in full: `style_rules.md`, `paper/manuscript_biocore.md` (436 lines, including references), and the four images in `paper/figures/` (`fig1_route.png`, `fig2_recon1_cycle.png`, `fig3_theorem_map.png`, `fig4_cycle_factors.png`). Section and line references are to the manuscript. Arithmetic that I checked by hand is marked "checked".

Overall verdict for my colleagues: the worked examples (the four-reaction cycle of iJN746, the 2-propanol/homoserine cycle, the first binding row) are clear and convincing. The text is largely free of "not X but Y" chains. What stands between a modeller and "this is useful" is: (a) the introduction never says what was found; (b) the word "cycle" carries three meanings; (c) the same premise and the same counts come back five to nine times; (d) nothing tells me how to run the test on my own model; (e) one subsection (4.3.2) is not about the library at all.

---

## 1. What I understood after the abstract and introduction

**My three sentences.** BioCore is a collection of definitions and general theorems, written for the proof-checking program Lean 4, that express conservation of atoms and charge, the rule that reactions run down the Gibbs energy, and the fact that Gibbs energy is a state function. Given numbers taken from a published file or table, plus stated assumptions, it produces a short statement that these numbers cannot all hold, and Lean checks the proof mechanically. It was applied to four metabolic model files that permit ATP synthesis from nothing, to eleven sets of enzyme equilibrium constants that do not close around a cycle, and to four rows of binding tables whose Gibbs energy and dissociation constant disagree.

**Where the text made this hard.**

1. I got sentence three only from the abstract. The introduction (sections 1 to 1.3) contains no result at all. Section 1.3 lists what the paper "describes", "describes" and "applies"; it reads as a table of contents. Rule S1 asks that the reader finish the introduction knowing what the library achieved, and rule S6 allows one summary paragraph. Add it, for example after the list:
   > "The Lean kernel accepts refusals for four published model files (Recon 1, iLB1027_lipid, iLB1025, iJN746), for eleven cycles of enzyme equilibrium constants and for four rows of binding tables. The general theorems behind them are proved once and are reused for each new object."
2. The first sentence of the abstract is the hardest in the paper: "Derived statements in biochemistry, such as the flux directions that a metabolic model permits or a set of equilibrium constants, are constrained by three elementary laws". "Derived statements" is abstract, and a set of equilibrium constants is not obviously "derived". Suggested: "Much published biochemical data must obey three elementary laws: atoms and charge are conserved, reactions run down the Gibbs energy, and Gibbs energy is a function of state. The flux directions that a metabolic model permits, a set of equilibrium constants, and a Gibbs energy printed beside its constant can all be tested against these laws."
3. "proves general theorems about them, several as exact criteria" (abstract). I did not know what an "exact criterion" was until section 2.2. Suggested: "several of them in both directions: the data are impossible if and only if a short list of numbers, a certificate, exists".
4. "A published object becomes a short statement with exact numbers and declared premises, which the Lean kernel checks for all values of the unknowns." "Kernel" is explained only in section 1.2; "the unknowns" are never named in the abstract. Suggested: "From a published file or table we write a short statement with exact numbers and stated assumptions. Lean checks its proof, and the proof covers every possible value of the quantities that the file leaves open, such as chemical potentials."
5. The final sentence of the introduction, "BioCore gives known physics a form that can be checked and reused", closes on a modest note and repeats the abstract. Replace it with the summary paragraph of point 1.
6. The introduction never says what a modeller gains over MEMOTE or the test of Fritzemeier *et al.* The answer is in section 5. One sentence of it belongs in section 1.2, for example: "For a model file, the result is a theorem that names the reactions of the cycle and the single assumption about ATP, and that anyone can re-check without a solver."

---

## 2. Places where I had to reread

Each item: quotation, reason, rewrite.

**R1. Abstract.** "no chemical potentials allow these cycles unless ATP hydrolysis is uphill."
Double negative with "unless". Rewrite: "For every choice of chemical potentials at which ATP hydrolysis releases Gibbs energy, at least one reaction of each cycle would have to run uphill."

**R2. Abstract.** "Eleven cycles of published enzyme equilibrium constants cannot hold if each constant lies within a factor 1.5 of the range of its records, and five of them fail even at a factor 3."
"Within a factor 1.5 of the range of its records" needs section 4.2.1 to be understood. Rewrite: "In eleven cycles of published enzyme equilibrium constants the constants fail to multiply to one, even when each is allowed an error of a factor 1.5 beyond the spread of its records; five fail even with a factor 3."

**R3. Abstract.** "the printed Gibbs energy cannot follow from the printed constant for one-site binding at the usual standard state."
Three qualifiers in a row. Rewrite: "In four rows of binding tables, the printed Gibbs energy differs from the value that the printed dissociation constant gives for one binding site at a standard concentration of 1 mol/L, at any temperature between 0 and 100 °C." (The temperature range is in table 6: 273.15 K and 373.15 K.)

**R4. Section 1.1, last paragraph.** "The premises of such a result (tolerances, standard states, boundaries of the system, assumed directions) are often settings of a program and are missing from the reported statement."
I read "reported statement" twice; it means the sentence in the article. Rewrite: "The assumptions behind such a result (tolerances, standard states, the boundary of the system, assumed directions) are often settings of a program. The published sentence then reports the result without them."

**R5. Section 1.2.** "The statement must name its premises, and it says exactly for which values it holds."
"Values" of what? Rewrite: "A formal statement lists every assumption it uses, and it says for which values of the open quantities, for example all chemical potentials, the conclusion holds."

**R6. Section 2.1, Conservation.** "A chemical step changes the amounts of the species by a vector that leaves the total of every chemical element, and the total electric charge, unchanged. This definition needs no list of allowed reactions, so the steps may be reactions that nobody has described."
"By a vector" is the language of the formalisation. Rewrite: "A chemical step is any change in the amounts of the species that keeps the total of every element and the total charge. The definition covers every balanced change, including reactions that nobody has yet described."

**R7. Section 2.1, last paragraph.** "Each law enters Lean as the definition of an admissible step, an admissible pattern of rates or admissible data. A theorem then speaks about everything that satisfies the definition, and the axioms of Lean stay as they are."
I did not know why the axioms matter here. Rewrite: "Each law is written in Lean as a definition: of an admissible step, of an admissible pattern of rates, or of admissible data. Every theorem is about all objects that meet the definition. The laws are definitions and add no assumption to the logic of Lean."

**R8. Section 2.2, first paragraph.** Six definitions in seven sentences (cycle, pattern of rates, admissible, certificate, witness, refused), then "The word describes numbers and premises only."
Too dense, and the last sentence is cryptic. Set the six terms as a short definition list, add after "pattern of rates" the words "(a flux distribution, in the language of metabolic modelling)", and rewrite the last sentence: "A refusal is a statement about numbers and assumptions."

**R9. The word "cycle" (sections 2.2, 4.1, 4.2).** Section 2.2: "A *cycle* is a combination of reactions that leaves every amount unchanged." Section 4.1 then calls an ATP-making set of reactions a "cycle", and 4.1.2 says "an energy-generating cycle changes ATP, so it is no closed loop". Section 4.2 uses "cycle" for a set of reactions that sums to zero, and table 1 uses "loop" for "a nonzero cycle in which each participating reaction runs in the direction given by the pattern". This was my largest stumbling block. Fix the vocabulary once in section 2.2:
> "A *closed cycle* is a combination of reactions that leaves every amount unchanged. A *loop* is a closed cycle in which every reaction runs. An *energy-generating cycle* is the term of the modelling literature for a set of reactions whose only net effect is to charge an energy carrier; it changes the amounts of ATP and ADP and is therefore not a closed cycle."

Then section 4.1.2 can say simply: "An energy-generating cycle has a net effect, so the loop characterisation does not apply to it. The premise on ATP, together with the theorem that a net conversion runs downhill, gives the refusal."

**R10. Section 2.2.** "A verdict is then always possible in principle, with a certificate on one side and a witness on the other."
Rewrite: "Either the data are impossible and a certificate proves it, or they are possible and a witness shows it. There is no third case."

**R11. Table 1, "Existence of some conserving network".** "…if and only if the change itself conserves and the smallest value of its Gibbs energy within the intervals is negative. No network does more than the change could do in a single step."
The last sentence is the readable one; put it first: "A network of conserving reactions can do nothing that a single conserving step could not do. A given nonzero net change is performed by some such network, at some potentials within their intervals, if and only if the change itself conserves and its Gibbs energy is negative somewhere within the intervals."

**R12. Table 1, "Gibbs energy against its constant".** "A Δ*G* below a computed limit equals *RT* ln *K* for no such values. The limit uses ln *K* rounded outwards to a whole number."
Rewrite: "If *K* is at least a stated bound and *R* and *T* are at most stated maxima, then *RT* ln *K* cannot be lower than a limit computed from these three numbers. A printed Δ*G* below the limit is therefore refused. For the limit, ln *K* is rounded to a whole number on the safe side." Also define *K*, *R*, *T* and Δ*G* here; at present they are defined in section 4.3.1, after two tables have used them.

**R13. Table 1, caption.** "The certificates for a net change and for balances are statements of linear algebra that hold for any matrix of coefficients; the library applies them to conservation."
Unclear why the reader is told this. Either delete or: "Two rows, the certificate for an impossible net change and the balances within intervals, are general results of linear algebra, listed under conservation because the library uses them there."

**R14. Section 2.3 and 2.4, three counts.** "The current build checks 20,732 theorems in this way, most of them generated statements about single reactions of the Rhea database" (2.3); "The core has 32 modules and 160 named theorems"; "18,601 reactions of Rhea (18,595 balanced and 6 unbalanced)" (2.4). I had to reconcile 20,732, 160 and 18,601 myself. Put all three in section 2.4 in one sentence: "The build checks 20,732 theorems: 160 named theorems of the core, one statement for each of 18,601 Rhea reactions (18,595 balanced, 6 unbalanced), and the remaining data statements and tests." (Only if the breakdown is correct; otherwise [TO DO].)

**R15. Section 2.3, "Standard axioms only".** "(propositional extensionality, choice and the soundness of quotients)". Meaningless to a biochemist and not needed. Rewrite: "The proofs use only the three axioms on which ordinary Lean mathematics rests. An automatic check stops the build if any theorem depends on a further assumption or has an unfinished proof."

**R16. Section 3.2, "reader" in two senses.** "**The reader.** The numbers in the Lean file must be those of the published object…" and, in the next paragraph, "The theorem shows the premise, and the reader of the article judges it." Section 3.1 defines "Reader" as a program. Call the program "the file reader" or "the parser" throughout (also in figure 2), and write "the person who reads the theorem judges it".

**R17. Section 4.1.1, first paragraph.** "Three of the four files force a flux: both diatom files give cyclic electron flow a lower bound of 0.3, and the file of iJN746 gives its biomass reaction a lower bound of 1. With the boundary closed, such a file has no steady state at all as deposited. We therefore set every forced minimum flux to zero, here and in the test of the diatom files in section 4.1.3. No reaction of a reported cycle is one of these."
"The four files" have not been introduced (table 4 is in 4.1.3); "diatom files" is unexplained; the last sentence has an unclear "these". Move table 4 to section 4.1.1 and rewrite: "Three of the four files of table 4 contain a reaction with a positive lower bound: cyclic electron flow in the two diatom files (0.3) and the biomass reaction in iJN746 (1). Such a reaction must run, which is impossible once the boundary is closed. We set these lower bounds to zero. None of these reactions takes part in a reported cycle."

**R18. Section 4.1.1, second paragraph.** "Our reader gave the same stoichiometry and bounds as the established library libSBML (python-libsbml 5.22.0) for every reaction of the two diatom files (4,456 and 2,156 reactions), of an SBML version of Recon 1 and of four other files. For Recon 1, the bounds in the two formats are identical for all 3,570 reactions matched by identifier, and the five reactions of the cycle agree in bounds and stoichiometry."
Which "four other files"? Does "3,570" mean all reactions or the matched ones? And section 6.1 later says 154 matched reactions differ in stoichiometry, which I only connected on the second pass. Rewrite: "We checked the file reader in two ways. For seven SBML files (the two diatom files, with 4,456 and 2,156 reactions, an SBML version of Recon 1 and four further files [name them or TO DO]) it gives the same stoichiometry and bounds as libSBML for every reaction. For Recon 1, the JSON file used here and the SBML version give identical bounds for all 3,570 reactions with matching identifiers, and identical stoichiometry for the five reactions of the cycle."

**R19. Section 4.1.2, after table 3.** "If every step ran downhill, the sum would run downhill as well, and ATP hydrolysis, its reverse, would be uphill. This contradicts the premise. In the library, this step is the theorem that a net conversion runs downhill. The premise on ATP is needed: an energy-generating cycle changes ATP, so it is no closed loop, and the loop characterisation alone leaves it possible."
The first three sentences are the best in the paper. The fourth one made me go back to section 2.2 (see R9). Rewrite the fourth as given in R9.

**R20. Section 4.1.2.** "Admissibility depends only on the signs of the rates, so the refusal covers every set of rates with these directions. The potential of an ion in a compartment can include its electrical term, so for cycles that cross a membrane the result holds at any membrane potential."
Both are strong points and both are too compressed. Rewrite: "The theorem uses only the direction of each reaction. It therefore holds for every flux distribution in which these four reactions run in these directions, whatever their magnitudes. For cycles that cross a membrane (Recon 1 and the diatom files) the potential of each ion in each compartment is a free unknown, so the result holds at every membrane potential and every pH difference."

**R21. Listing 1 and its caption.** (i) The text announces "four statements" per cycle, but the listing shows three theorems; the conservation statement (`conserved`) is missing without a word. (ii) The caption says "columns are the four reactions as the file writes them" but gives no order. From the matrix the column order is ALDD2x_copy2, ACALD, ACKr, PTAr, which differs from the order of table 3 (checked: acetate is +1 in column 1 and −1 in column 3; phosphate is −1 in column 4). (iii) The premise is named in three ways: "ATP hydrolysis in the cytosol is not uphill" (table 2, text), "the net conversion, ATP synthesis, does not have a negative Gibbs energy" (caption), and `0 ≤ net ⬝ᵥ μ`. (iv) The symbols `*ᵥ`, `⬝ᵥ`, `Fin 12 → ℝ`, `∀ j` and `stoich.map (Int.cast …)` are not explained. Rewrite the caption:
> "**Listing 1.** The refusal for iJN746 as it stands in the Lean file; proofs, comments and the conservation statement are omitted. Rows of `stoich` are the twelve species in the order acetate, acetaldehyde, acetyl-CoA, acetyl phosphate, ADP, ATP, CoA, water, H⁺, NAD⁺, NADH, phosphate. Columns are the reactions ALDD2x_copy2, ACALD, ACKr and PTAr in the direction in which the file writes them; a rate of −1 means that the reaction runs backwards. `lower` and `upper` are the flux bounds of the file. `μ` is any list of twelve real numbers, the chemical potentials. `stoich *ᵥ rates` is the net change produced by the rates, and `net ⬝ᵥ μ` is its Gibbs energy. The hypothesis `hATP` is the premise that ATP hydrolysis is not uphill, written as: the Gibbs energy of ATP synthesis is zero or positive. `¬ Admissible` reads: these rates are not admissible at these potentials. The map `Int.cast` only converts whole numbers to real numbers."

**R22. Section 4.1.3, Recon 1.** "Swainston *et al.* [27] compared maximum ATP yields across human models. For Recon 1 they give an infinite yield, with and without oxygen, for each listed carbon source that the model contains; a file with the cycle of figure 3 permits such a yield."
The semicolon clause is elliptical. Rewrite: "Swainston *et al.* [27] report an infinite maximum ATP yield for Recon 1, with and without oxygen, on every listed carbon source that the model contains. The cycle of figure 3 is sufficient to produce such a yield."

**R23. Section 4.1.3, diatom files.** "The maximum flux through the maintenance reaction of each file is 1.0, its upper bound, with CO₂ and photon uptake closed, with all uptake closed, and with every boundary reaction closed."
Three nested conditions. Rewrite: "In each file the ATP maintenance reaction reaches its upper bound of 1.0 in all three settings: with the uptake of CO₂ and photons closed, with all uptake closed, and with every boundary reaction closed."

**R24. Section 4.1.3, iJN746.** "energy-generating cycles are flagged in 3 of the 65 BiGG models with test values, and iJN746 is the one of these that generates ATP."
Rewrite: "Their supplementary table gives test values for 65 BiGG models and flags three of them. Among the three, iJN746 is the one flagged for ATP."

**R25. Section 4.1.4.** "We applied the same test to a public collection of 5,587 bacterial models [29] built by the program CarveMe [30], which state explicit flux bounds. None was flagged."
"which" hangs between "CarveMe" and "models". Rewrite: "As a control we applied the same test to 5,587 bacterial models built by the program CarveMe [29,30]. All of them state explicit flux bounds. The test found no ATP-generating cycle in any of them."

**R26. Section 4.2.1, second and third paragraphs.** "They belong to 500 reactions when a reaction and its reverse count once." and "A condition is the temperature and pH of a record of the cycle, and the records of each reaction within 2.5 K and 0.15 pH units of it (limits included) are matched to it."
Rewrite: "Counting a reaction and its reverse as one, they cover 500 reactions." and "We take the temperature and pH of one record as the reference condition. A record of another reaction of the cycle is *matched* if it lies within 2.5 K and 0.15 pH units of this reference."

**R27. Section 4.2.1, last paragraph.** "The *closure gap* of a cycle is the factor by which the product of the constants misses one when the most favourable value is taken from each interval."
Is the interval taken before or after widening by the tolerance factor? From table 5 it must be before (checked: 898^(1/4) = 5.47, 65.3^(1/3) = 4.03, 14.5^(1/4) = 1.95). Say so: "…when the most favourable value is taken from each interval of matched records, before any tolerance is applied."

**R28. Section 4.2.2.** "Four records at 298.15 K and pH 7.9 to 8.02 show both sides of a verdict." and "Oxidising 2-propanol with NADP and homoserine with NAD has the same net effect as the opposite pairing, so the two products of constants must be equal."
Rewrite the first: "Four records at 298.15 K and pH 7.9 to 8.02 give an example that is refused at one tolerance and consistent at another." Rewrite the second: "Take 2-propanol with NADP together with homoserine with NAD, or take 2-propanol with NAD together with homoserine with NADP. Both pairs convert the same substrates into the same products, so the product of the two constants must be the same for both pairs."

**R29. Section 4.2.3, first paragraph.** "Each of the eleven refusals at 1.5 is a theorem of the form just described". The text just before described three things (a refusal by the cycle criterion, a refusal by the spontaneous loop, a witness of consistency). Table 2 names `refused`; figure 1 puts the square for the cycles of constants on "Spontaneous loop against bounded energies" only and leaves "Cycle criterion with bounds" empty; section 5 says "The eleven cycles of section 4.2 share one theorem". Which theorem is it? State it once: "Each of the eleven refusals follows from the theorem on [name]" and make figure 1 agree.

**R30. Section 4.2.3, last paragraph.** "This cycle and that of alanine and glutamate dehydrogenases exceed the factor 3 by a small margin, 3 % and 1 %."
Rewrite: "Two of the five cycles pass the factor 3 only narrowly: their largest refused factors are 3.10 and 3.03 (table 5)." Then the percentages are not needed.

**R31. Section 4.3.1, first paragraph.** "Each theorem states that, for every *K*<sub>d</sub> at least (or at most) a stated bound and every temperature in a stated range, *RT* ln *K*<sub>d</sub> differs from the Gibbs energy of the row. The result therefore does not depend on the exact temperature or on the last digits of the constant."
Rewrite: "Each theorem fixes a generous bound on *K*<sub>d</sub> and a range of temperature, and states that *RT* ln *K*<sub>d</sub> differs from the printed Gibbs energy for every *K*<sub>d</sub> beyond the bound and every temperature in the range. The result therefore holds whatever the exact temperature of the experiment and whatever the rounding of the constant."

**R32. Table 6, caption.** "The bound on Δ*G* is that of the certificate, which leaves a margin beyond the limit that follows from the premises. The value in the theorem is the end of the rounding interval of the printed Δ*G* that lies nearest to the bound, in the last two rows after allowing for the printed error. The printed value lies further from the bound on the refused side, so the same inequality excludes it."
I read this four times. Rewrite: "'Bound on Δ*G*' is the limit that the theorem proves from the premises; it is slightly more generous than the exact limit because ln *K*<sub>d</sub> is rounded to a whole number (first row: exact limit −11.95, proved limit −12.61) [confirm −11.95 or omit]. 'Value in the theorem' is the printed Δ*G* moved towards the bound as far as rounding of the last digit, and in the last two rows the printed error, allow. Even this most favourable value lies on the wrong side of the bound."

**R33. Section 4.3.1, last paragraph.** "the constant gives −10.3 at 25 °C, and the condition for a refusal is not met." Rewrite: "the constant gives −10.3 kcal/mol at 25 °C, equal to the printed value."

**R34. Section 4.3.2.** "do not match the formula beside them under any accepted reading". What readings? Rewrite: "differ from the mass of the printed formula for every ion type and rounding convention that we tried (listed in the supplement)" or [TO DO].

**R35. Section 5, "Quantifiers".** The heading is a logician's word, and "and hence all concentrations" is too quick. Heading: "Statements about every case." Rewrite: "…covers every assignment of chemical potentials that meets the premise. Concentrations enter only through the potentials, so the refusal holds at all concentrations."

**R36. Section 7, last item.** "This would show how many of the six cycles refused only below a factor 3 can be refused with a smaller allowance for error."
I could not decide whether more or fewer cycles would be refused. Rewrite: "After conversion to one pH, the tolerance factor has to cover experimental error only. The same six cycles can then be tested against the experimental error alone."

**R37. Section 6.1, "Reading of published files".** "Our first run used a 2019 repository of source files of the BiGG database and flagged eight files, seven of which state no flux bounds; for these, our reader fell back on an attribute that marks a reaction as reversible. In four cases the cycle is absent from the database version of the same model, and we withdrew these findings. A refusal is now stated only for a file that gives its own bounds."
Eight, seven, four, then "four files" of the paper: the arithmetic of what survived is not clear (eight flagged, four withdrawn; are the remaining four the four of table 4? The diatom files are not BiGG files, so apparently not). State the outcome in one sentence or give a small table in the supplement.

---

## 3. Terms, symbols, codes and abbreviations (rule S5)

| # | Place | Quoted | Problem | Replace with |
|---|---|---|---|---|
| T1 | Abstract | "the Lean kernel" | "kernel" is defined in 1.2 | "Lean, which checks every step of a proof" |
| T2 | Abstract | "exact criteria" | undefined | "in both directions (if and only if)" |
| T3 | Abstract, 2.1, 2.2 | "the existence of state functions"; "the law of direction" | internal names of the three laws | "Gibbs energy and enthalpy are functions of state"; "reactions run down the Gibbs energy" |
| T4 | Alternative title (line 3) | "Kernel-checked refusals" | both words are undefined at this point | keep the main title |
| T5 | 2.2 and throughout | "pattern of rates", "rates" beside "flux", "flux bounds" | a modeller says "flux distribution"; two words for one thing | define once: "a pattern of rates (a flux distribution)"; then use "flux" in section 4.1 |
| T6 | Table 1 | "extents" | undefined | "amounts of turnover of each reaction" |
| T7 | Table 1 | "*K*", "*R*", "*T*", "Δ*G*" | defined only in 4.3.1 | define in the row or in the caption |
| T8 | 2.2 | "Farkas' lemma", "duality of linear programming" | named, not explained in text | "Farkas' lemma, the standard result that a system of linear inequalities either has a solution or has a certificate that it has none" |
| T9 | 2.2 | "the public library ATLAS" | no word on what it is | "ATLAS, a public Lean library of formalised mathematics" |
| T10 | 2.2 | "partial observation of products, whole-number extents, open systems at a steady state, isotope labels and the masses of declared compositions" | a list of internal topics | one clause each or drop the list to the supplement |
| T11 | 2.3, 2.4 | "core", "module", "build", "named theorems" | software words used without a gloss | "the core (the part of the library that contains only theory)"; "module (source file)"; "build (compile and check everything)" |
| T12 | 2.3 | "propositional extensionality, choice and the soundness of quotients" | see R15 | "the three standard axioms of Lean" |
| T13 | 2.3 | "the Rhea database [18]" | first mention | "Rhea, a curated database of biochemical reactions [18]" |
| T14 | Figure 2 (image) | "the hash of the file" | "hash" is explained after the figure, in 3.2 | explain in the caption: "a hash (digital fingerprint)" |
| T15 | Table 2 | "BiGG file", "file of the source article" | BiGG is introduced in 4.1.1, after the table | "file from the BiGG database of models" or move table 2 (see 7) |
| T16 | Table 2 | "the same four in `ILB1027_lipid`", "in the namespaces of table 5", "`refused3`", "written by hand", "one common condition" | Lean jargon and forward references in a table meant as overview | "the same four statements, under the name `ILB1027_lipid`"; "(Lean names in table 5)"; "entered manually"; "all at one temperature and pH" |
| T17 | Table 2 caption | "All files are in the folder `BioCoreTest`. The file `BindingTables.lean` holds a fifth row…" | file identifiers in prose | move to Data accessibility; move the fifth row to 4.3.1 |
| T18 | 4.1.1 | "exchange, demand and sink reactions" | fine for modellers | keep |
| T19 | 4.1.1 | "libSBML [23] (python-libsbml 5.22.0)" | package identifier in prose | "the library libSBML [23], version 5.22.0" |
| T20 | 4.1.1, 4.1.3 | "both diatom files", "cyclic electron flow", "the forced electron flow" | used before the files are introduced; two names for one thing | introduce after table 4; use "cyclic electron flow" both times |
| T21 | Table 3 | "ALDD2x_copy2", "ACALD", "PTAr", "ACKr" | identifiers are allowed in a table, but the enzyme names are missing | add a column: aldehyde dehydrogenase, acetaldehyde dehydrogenase (acetylating), phosphotransacetylase, acetate kinase |
| T22 | Listing 1 | `*ᵥ`, `⬝ᵥ`, `Fin 12`, `Int.cast`, `!![ … ]`, `∀ j` | unexplained symbols | see R21 |
| T23 | 4.1.3 | "S3 File", "S4 File", "Additional file 8", "Additional file 9" | file identifiers as the only name | "the model files in the supplement of the article (S3 File)"; "the table of metabolites (Additional file 8)"; "the table of reactions (Additional file 9)" |
| T24 | 4.1.3 | "the *Escherichia coli* model iJO1366" | published name, fine, but no citation | add a citation or [TO DO] |
| T25 | 4.2.1 | "the program equilibrator-estimator [33]" | no word on what it does | "equilibrator-estimator, a program that estimates Gibbs energies of reactions" |
| T26 | 4.2.1 | "*K*′", "apparent" | apparent constant not explained | "apparent equilibrium constants *K*′, that is, constants at a fixed pH written for total concentrations of all ionic forms" |
| T27 | 4.2.1, table 5, figure 4, section 7 | "tolerance factor", "largest refused factor", "largest error factor per constant" (figure axis), "allowance for error" (section 7), "matching window", "pH window" | six names for two ideas | use "tolerance factor" and "largest refused factor" everywhere, also on the axis of figure 4; "matching window" everywhere |
| T28 | Table 5 | "`Cycle54`" etc., "38EUL/ADL" | cycle numbers and database codes, in a table only | acceptable under S5 |
| T29 | 4.3.1 | "certificate" for a single inequality | the word was defined as "a short list of numbers" | "The theorem shows that Δ*G* then stays above −12.61 kcal/mol." |
| T30 | 4.3.1 | "Δ*H*", "*T*Δ*S*" | fine | keep |
| T31 | Section 5 | "Quantifiers" | see R35 | "Statements about every case" |
| T32 | 6.1 | "Version of record" | publishing jargon as a heading | "Text source" |
| T33 | 6.1 | "MONGOOSE [38]" | explained as "the exact-arithmetic tool", fine | keep |
| T34 | Data accessibility | "SHA-256 hash" | acceptable in this section | keep |
| T35 | Figure 3*b* (image) | "exchanger 1", "exchanger 2", "bicarbonate antiporter", "bicarbonate cotransporter" | not the names used in panel *a* or in the text | use the names of panel *a*; name the two amino-acid exchangers |

No bare letter codes (C/S/E), "T1" or "level 1" labels remain in the text.

---

## 4. Repetitions (rule S3)

For each: all places, and the one to keep.

**D1. The premise "ATP hydrolysis is not uphill".** Abstract; section 3.2 ("whether ATP hydrolysis is not uphill"); table 2 (four rows); section 4.1.2 fourth bullet; section 4.1.2 paragraph after table 3 (twice: "contradicts the premise", "The premise on ATP is needed"); caption of listing 1; caption of figure 3 (twice); section 5 "Explicit premises". **Keep:** abstract, table 2, the bullet in 4.1.2. Elsewhere write "the premise on ATP".

**D2. Eleven cycles at 1.5, five at 3.** Abstract; table 2 ("a factor 1.5 (for five cycles also 3)" and "for five cycles, `refused3`"); 4.2.3 first sentence; 4.2.3 second sentence ("Each of the eleven … each of the five"); caption of table 5 ("The eleven cycles … The first five are also refused at 3"); caption of figure 4 ("the five cycles refused beyond a factor 3 … the six refused only at smaller factors"); section 5 ("The eleven cycles"); section 6.1 ("the five cycles refused at a factor 3", "three of these five"); section 7 ("the six cycles refused only below a factor 3"). **Keep:** abstract, first sentence of 4.2.3, caption of table 5. Elsewhere "the refused cycles".

**D3. A pH difference of 0.15 is a factor 1.41.** Section 4.2.1; caption of figure 4 (and the band in the image); section 7 by implication. **Keep:** 4.2.1; the caption can say "the matching window of section 4.2.1".

**D4. "How much error a cycle can absorb".** General rule at the end of 4.2.1 (*n*-th power); 4.2.2 ("1.5⁴ = 5.1"); 4.2.3 last-but-one paragraph ("each uncertain by a factor 3, can absorb only a factor of 27"). **Keep:** the rule in 4.2.1 and the worked case in 4.2.2. In the sulfurylase paragraph keep the numbers of the records and drop the explanation.

**D5. The 2-propanol and homoserine cycle.** Row of table 2 ("written by hand"); section 4.2.2 (gap 14.5); row 7 of table 5 (gap 14.5, factor 1.95); figure 4. A reader cannot tell from table 2 that the hand-entered example is one of the eleven. **Keep:** 4.2.2 and table 5; in table 2 merge the two rows and say "one of them also entered manually, with a proof of consistency at a factor 4".

**D6. The search need not be trusted because the kernel checks the certificate.** Abstract (last sentence); section 3.1 step 4; figure 2 image ("not trusted: a wrong certificate fails in the kernel"); caption of figure 2; section 3.2 first sentence. **Keep:** abstract and caption of figure 2.

**D7. Exact numbers and independence of solvers.** Abstract ("exact numbers"); 1.3 last sentence; 2.3 "Exact numbers"; 3.1 step 2 ("exact fractions"); 5 "Exact arithmetic" ("independent of solver settings"); 6.2 ("checked independently of a solver"). **Keep:** 2.3 for the rule, 5 for the consequence.

**D8. Declared premises.** Abstract; 1.1 last paragraph; 1.2 ("must name its premises"); 1.3 last sentence ("explicit premises"); 2.3 "Declared premises"; 3.2 "The premises"; 5 "Explicit premises"; AI declaration ("every example states its premises"). **Keep:** 1.2 (motivation), 2.3 (rule), 5 (consequence). Merge the paragraph of 3.2 into 2.3 or reduce it to its example.

**D9. "For every value of the unknowns".** Abstract; 1.3 last sentence; 2.2 definition of "refused"; 4.1.2 fourth bullet; caption of figure 3 last sentence; 5 "Quantifiers". **Keep:** 2.2 and 5.

**D10. Only the signs of the rates matter.** 2.3 "No rate laws"; 4.1.2 ("Admissibility depends only on the signs of the rates"). **Keep:** 4.1.2, where it has a consequence; shorten 2.3.

**D11. Forced fluxes set to zero.** 4.1.1 (which also announces 4.1.3); 4.1.3 diatom paragraph ("with the forced electron flow set to zero"). **Keep:** 4.1.1.

**D12. Rhea counts.** 2.3 ("most of them generated statements about single reactions of the Rhea database"); 2.4 ("18,601 reactions of Rhea"). **Keep:** 2.4.

**D13. Infinite ATP yield of Recon 1 and Recon 2.2.** 4.1.3 Recon 1 paragraph; 6.2 "Metabolic models". **Keep:** 4.1.3; in 6.2 keep only the sentence on Recon 2.2 giving finite yields.

**D14. The Recon 1 cycle described three times.** Text of 4.1.3 (five sentences); caption of figure 3, panel *a* (five sentences); labels in the image. **Keep:** the caption. In the text: "The cycle consists of five transport reactions that return sodium, bicarbonate and bilirubin glucuronide to their starting compartments and make six ATP through an ATP-driven exporter that the file permits to run backwards (figure 3*a*)."

**D15. Source files of Recon 1 and iJN746.** 4.1.1 ("JSON, which we used for Recon 1 and iJN746"); table 2; table 4. Also the reaction counts 5, 13, 13, 4 in table 2 and table 4. **Keep:** table 4.

**D16. A program writes the Lean file.** 3.1 step 3; 5 "Reuse"; Data accessibility ("generators"). **Keep:** 3.1.

**D17. One-site binding at 1 mol/L.** Abstract; table 2; 4.3.1 first paragraph; caption of table 6; 6.1 "Version of record" (list of alternative explanations). **Keep:** 4.3.1 and table 6; 6.1 keeps the alternatives.

**D18. "Known physics".** 1.3 last sentence ("gives known physics a form"); caption of table 1 ("All express known physics or known mathematics"); 2.2 last paragraph (proofs imported from ATLAS). **Keep:** caption of table 1.

**D19. "We found no published …".** 1.2; 6.2 "Thermodynamic data"; 6.2 "Binding and characterisation data" (twice in one sentence); 6.1 "Prior art". **Keep:** 1.2 and one sentence in 6.2 that covers all three counts; 6.1 keeps the caveat.

**D20. Fritzemeier *et al.*** 1.1 (350 networks, 68 %); 4.1.1 ("ask the same question for ATP"); 4.1.3 (3 of 65); 6.1 (quotation). Four different facts, so no deletion, but 4.1.1 and 4.1.3 can be joined.

---

## 5. "Not X but Y", and descriptions of what the work does not do, outside the limitations section (rules S1, S2)

The manuscript has no "rather than" or "instead of" chain. The instances below are negative formulations that can be turned round.

| # | Place | Quoted | Positive rewrite |
|---|---|---|---|
| N1 | Abstract | "Each proof can be checked without trusting the search that found it." | "Lean checks each proof independently of the program that found it." |
| N2 | 1.1 | "…are often settings of a program and are missing from the reported statement." | see R4 |
| N3 | 2.1 | "This definition needs no list of allowed reactions, so the steps may be reactions that nobody has described." | "The definition covers every balanced change, including reactions that nobody has yet described." |
| N4 | 2.1 | "…and the axioms of Lean stay as they are." | "The laws are definitions and add no assumption to the logic." |
| N5 | 2.2 | "The word describes numbers and premises only." | "A refusal is a statement about numbers and assumptions." |
| N6 | Table 1 | "Steps are any balanced changes, and amounts may become negative." | "The theorem holds for all balanced changes and for amounts of either sign." |
| N7 | Table 1 | "No network does more than the change could do in a single step." | "A network achieves exactly what a single conserving step can achieve." |
| N8 | 2.3 | "**No external data in the core.** The core contains no formula of a real molecule, no mass table, no list of reactions and no measured constant." | "**Theory and data are separate.** The core holds only definitions and general theorems. Formulas, masses, reactions and measured constants live in data modules, and an automatic check stops the build if a core module uses one." |
| N9 | 2.3 | "**No rate laws.** Where rates appear, only their signs are constrained, so every statement is independent of a kinetic model." | "**Directions only.** The theorems use only the direction of each reaction, so they hold for every kinetic model." |
| N10 | Figure 2 caption and image | "needs no trust"; "not trusted" | "is checked: the kernel rejects a wrong certificate" |
| N11 | Table 2 caption | "which is left out here because its source describes a sequential binding model, to which the one-site premise does not apply." | move to 4.3.1 or delete; table 2 should list what is shown |
| N12 | 4.1.1 | "With the boundary closed, such a file has no steady state at all as deposited." | "Such a reaction must run, which is impossible once the boundary is closed." |
| N13 | 4.1.2 | "so it is no closed loop, and the loop characterisation alone leaves it possible." | see R9 |
| N14 | 4.1.3 | "Which bounds were used in the published test is not known to us." | a limit; move to 6.1, or keep one clause: "The article does not list the bounds of that test." |
| N15 | 4.2.3 | "A wide spread of records does not prevent a refusal." | "A cycle can be refused even when the records of one reaction scatter widely." |
| N16 | 4.3.1 | "The result therefore does not depend on the exact temperature or on the last digits of the constant." | see R31 |
| N17 | 4.3.2 | "an ordinary program, without Lean" | "a program outside the library" (and see section 7 below: the whole subsection is off-topic) |
| N18 | 5, opening | "The inconsistencies of section 4 were found by arithmetic. The formal statement adds four things to it." | "The formal statement adds four things to the arithmetic that finds an inconsistency." |
| N19 | 5 | "A numerical test reports one solution or one failed optimisation. The refusal of a model cycle covers every assignment…" | an implicit "not X but Y". "The refusal of a model cycle covers every assignment of potentials that meets the premise. A numerical test gives one solution for one setting." Or drop the contrast. |
| N20 | 5 | "Flux analysis commonly uses solvers with rounded numbers and a tolerance, although exact tools exist [38]. In our statements…" | "In the statements on models the rates are whole numbers and all balances are exact, so the conclusion is the same on every computer and with every solver. Exact tools for flux analysis exist as well [38]." |
| N21 | 6.2 | "We found no published count…" (twice) | belongs to limits or gap; say once (D19) |

**Weakness-listing by another route: the TO DO markers.** The main text between the abstract and section 6 carries nine bracketed "[TO DO …]" notes (lines 106 (two), 226, 303, 307, and more in 6.1). In sections 2 and 4 they read as admissions of unfinished work beside results, for example "[TO DO: state how the four rows were chosen]" directly under table 6. They must be resolved before submission; until then, collect them in one list at the end of the file.

---

## 6. Figures

### Figure 1 (theorem map, `fig3_theorem_map.png`)

*Does it help?* Partly. I can see at a glance that most theorems use one law and a few combine them. But the right-hand half is almost empty: three squares in a grid of 39 cells. To a modeller that picture says "ten of thirteen theorems have no application", which is the opposite of what the paper wants me to feel.

*Changes.*
1. Either drop the right half and say in the caption which three theorems the examples use, or fill it honestly: mark also the theorems that the examples rely on indirectly (the cycle criterion with bounds for the cycles of constants, see R29; the Wegscheider conditions) and use a second symbol for "used in the test collection of the repository".
2. Text and figure disagree for the cycles of constants. Section 4.2.2 says the refusal is proved "from the exact cycle criterion with bounds, and from the theorem on a spontaneous loop"; the figure puts the square only on the spontaneous loop. Add the square on "Cycle criterion with bounds".
3. The last row has its filled circle under "state functions", and the caption says that there it "stands for the relation between Gibbs energy and equilibrium constant". A symbol with a special meaning in one row is a trap. Give this row its own symbol (for example a filled triangle) or a fourth column "Δ*G* = *RT* ln *K*", as table 1 already does.
4. Open circles for "not used" add 24 marks of no information. Leave these cells empty.
5. Group the rows by a light band or bracket: conservation only, direction only, state functions only, combinations.
6. The file is called `fig3_theorem_map.png` but it is Figure 1; `fig1_route.png` is Figure 2; `fig2_recon1_cycle.png` is Figure 3. Rename the files to match.

*Caption, proposed.* "**Figure 1.** The main theorems of the library and the laws on which each rests. Rows are thirteen theorems of table 1; five variants are omitted. A filled circle marks a law that the theorem uses. A square marks a theorem from which the refusals of one group of examples in section 4 follow."

### Figure 2 (route, `fig1_route.png`)

*Does it help?* Yes; it is the figure that tells me what I must believe. It is plain, which is acceptable for a pipeline.

*Changes.*
1. Every box says "trusted" except one that says "not trusted". For an outsider "trusted" sounds like "unverified". Label what controls each step: "checked against a second parser", "checked by the kernel", "assumption stated in the theorem", "small, widely used program".
2. The image would be much stronger with the iJN746 example running through it: under the boxes, a second row with the concrete content at each step ("iJN746.json, 4 of N reactions" → "12 × 4 matrix of integers, bounds ±999999" → "rates −1, +1, −1, +1" → "theorem `refused`" → "accepted"). Then the figure shows the library at work.
3. "Reader" has two meanings in the text (R16); rename the box "File reader".
4. The caption sentence "The comparison with an independent reader, reaction by reaction, refers to the metabolic model files (section 4.1.1)" is needed only because the image text is specific to one example. With change 1 it can go.
5. "Solid blue boxes are trusted." The first box is black with a beige fill and is not covered by the legend. Say what it is.

### Figure 3 (Recon 1 cycle, `fig2_recon1_cycle.png`)

*Does it help?* Panel *b* is the best picture in the paper: one red bar that has to exist because the sum is positive. Panel *a* is necessary and almost works. Panel *c* adds little.

*Changes.*
1. Panel *a* does not show the amino acids. The grey note says "the amino acids are swapped back", the text says "Two exchangers of cysteine and serine". A modeller will ask at once how two exchangers bring in 2 Na⁺ with no net amino-acid movement. Draw the two exchangers separately with their substrates (which amino acid goes in and which comes out in each), so that the cancellation is visible.
2. Panel *a* places the label "2 Na⁺ + 6 HCO₃⁻" between the first and second transporters at the bottom; it is not obvious that it belongs to the upward arrow of the cotransporter. Put the label beside the arrow head, outside the cell.
3. Panel *a* does not show ATP at the exporter. The red equation sits apart at the lower right. Attach "6 ADP + 6 P*i* → 6 ATP" to the fourth transporter on the cytosolic side.
4. Panel *b* uses the names "exchanger 1", "exchanger 2", "bicarbonate antiporter", "bicarbonate cotransporter", which differ from panel *a*. Use the same names and the same left-to-right order as panel *a*. At present the bars are sorted by value.
5. Panel *b*: the assignment gives single-reaction values of −350 and +650 kJ per turn. These are not physiological magnitudes, and the caption does not say how the assignment was chosen. Either choose an assignment with realistic values (for example ATP synthesis at about +50 kJ/mol, so the sum is about +300 kJ for 6 ATP) or state: "an arbitrary assignment, chosen for illustration".
6. Panel *c*: random potentials between −100 and 100 kJ/mol are not a model of a cell, and a histogram with an empty first bin shows what the theorem already proves. The caption has to add "The sample illustrates the theorem, which covers all assignments", which shows that the panel may mislead. I would replace panel *c* by the same bar picture as *b* for two further assignments in which a different reaction is the uphill one. That shows the real content of the theorem: one cannot say which reaction fails, only that one must. If panel *c* stays, move the five counts (1,542; 14,756; 25,546; 8,178; 288) out of the caption into the bars as labels.
7. The caption is 190 words and repeats the text (D14). Proposed: "**Figure 3.** The cycle of five transport reactions that the Recon 1 file permits. (*a*) One turn: sodium, bicarbonate and bilirubin glucuronide return to their starting compartments, and the ATP-driven exporter, run backwards, makes 6 ATP. Numbers are molecules per turn. (*b*) Gibbs energy of each reaction per turn for one arbitrary assignment of chemical potentials. All five would have to be negative. Their sum is the Gibbs energy of making 6 ATP, which is positive under the premise on ATP, so at least one bar is positive. (*c*) …"

### Figure 4 (cycle factors, `fig4_cycle_factors.png`)

*Does it help?* Yes. It shows clearly which cycles survive which tolerance, and the grey band answers the pH objection in one look.

*Changes.*
1. Axis label "largest error factor per constant at which the cycle is still refused" against "largest refused factor" in table 5 and "tolerance factor" in the text (T27). Use: "largest refused tolerance factor (per constant)".
2. The lines all start at 1, which suggests a range. That is in fact correct (a cycle is refused for every tolerance from 1 up to the marker); say so in the caption: "Each line spans the tolerance factors at which the cycle is refused."
3. Two markers sit almost on the dashed line at 3 (3.10 and 3.03). Print the value beside each marker; then the narrow margin is visible and the sentence "exceed the factor 3 by a small margin, 3 % and 1 %" can go.
4. Add at the right edge the number of reactions (3 or 4) and of matched records per cycle, from table 5. The reader can then see that the top cycle rests on 6 records and the phosphoserine cycle on 70.
5. The label "pH window" should read "effect of the pH matching window (one proton)".
6. Table 5 and figure 4 show the same ordering and the same factors. Keep both, but remove the column "Largest refused factor" from one of them or accept the duplication knowingly.

### A missing figure

The idea of the library is "a published number, plus a law, gives an impossibility for all unknowns". Two figures would show this better than the theorem map.

1. **The square of the 2-propanol/homoserine cycle (section 4.2.2).** Four corners (the four substrate and cofactor combinations), four edges labelled with the recorded constants 0.53, 0.551, 0.0088, 0.00063; going round gives a factor 14.5 where it should give 1. Beside it a bar on a logarithmic scale: the gap 14.5 against what four constants can absorb at tolerance 1.5 (5.1, refused) and at tolerance 4 (256, consistent). This is the picture a biochemist understands without any formal language, and it shows a refusal and a consistent verdict in one image.
2. **The binding rows (section 4.3.1).** Δ*G* against log *K*<sub>d</sub> with the band *RT* ln *K*<sub>d</sub> for 0 to 100 °C; the four printed pairs lie outside the band and the consistent row of the same table lies inside. One panel, and section 4.3 would have a figure of its own.

If only one can be added, add the first. I would give up panel *c* of figure 3 for it.

---

## 7. Do sections keep to their headings (rule S6)?

| Section | Finding | What to move |
|---|---|---|
| Title block, line 3 | A TO DO with an alternative title stands in the manuscript. | Remove before review. |
| 1 Introduction | Matches. Lacks the one summary paragraph of results that S6 permits (see part 1). "Loop law" (1.1) and "loop characterisation" (2.2) are never connected. | Add the summary paragraph; in table 1 add "(the loop law of [3,4])". |
| 1.2 | The second paragraph is a survey of formal proofs in chemistry: prior work, acceptable in an introduction, but it overlaps with "Formal proof" in 6.2. | Keep two sentences here; move the list of preprints to 6.2. |
| 2.2 The main theorems | Last paragraph: "The library also contains theorems on…" (inventory), ATLAS (provenance) and "Another Lean development proves Farkas' lemma… [17]" (related work). | Move the sentence on [17] to 6.2. Keep ATLAS here. |
| 2.3 Design rules | "The current build checks 20,732 theorems…" is a size figure. | Move to 2.4. |
| 2.4 Size and build | Matches. Two TO DOs. | — |
| 3.2 What has to be trusted | Matches. "The premises" duplicates 2.3 and 5 (D8). | Shorten. |
| 4, opening and table 2 | Table 2 stands before the examples and uses terms defined later (BiGG, common condition, tolerance, *K*<sub>d</sub>, namespaces). Breaks S4. | Move table 2 to the end of section 4 as a summary, or reduce it to three columns (object, statement refused, section). |
| 4.1.1 "The test and the files" | The files themselves (table 4) come in 4.1.3, but 4.1.1 already speaks of "three of the four files" and "both diatom files". | Move table 4 to 4.1.1. |
| 4.1.3 "Four model files" | Contains: the repeated test of the diatom article (a result, fine); "Which bounds were used… is not known to us" (a limit); Recon3D and Swainston (context that reappears in 6.2). | Limit to 6.1; keep context here and delete its duplicate in 6.2. |
| 4.1.4 "A control collection" | Two sentences under their own heading. | Merge into 4.1.3 as a last paragraph, or expand (which version, how many models read without error). |
| 4.2.1 "Data, matching and tolerance" | Matches; it is the method. | — |
| 4.2.3 | Matches. | — |
| 4.3.1 | The last paragraph (location of the mismatch through Δ*H* and *T*Δ*S*; a consistent row) fits. The TO DO on selection of rows marks a missing method. | State the selection in one sentence. |
| **4.3.2 "Formula and mass, formula and composition"** | **Does not match its parent heading** ("A printed Gibbs energy against its constant"), and does not match the paper: by its own words the check was run by "an ordinary program, without Lean". It reports large counts (39,008; 1,197; 17,831; 649) that appear in no theorem, no table, no figure, not in the abstract and not in the contributions. A reader meets the biggest numbers of the paper in a place where the library did nothing. | Remove from this paper, or move to a short section "Related screening outside the library" after section 5, or to the supplement. If the library has theorems on "the masses of declared compositions" (2.2), show one such theorem on one row; then the subsection earns its place as 4.4. |
| 5 "What the proofs add" | Matches. "the ceiling on a coupled yield holds for every network, known or unknown" refers to a theorem with no example; a modeller would like one (for instance the maximum ATP per glucose at given potentials). | Optional: one numerical illustration in section 2.2 or 5. |
| 6 "Limitations and related work" | Two topics under one heading. | Make them sections 6 and 7. |
| 6.1 | "Reading of published files" contains a history of the first run (eight flagged, four withdrawn): this is partly method (the rule "a refusal is stated only for a file that gives its own bounds" belongs in 4.1.1) and partly result. The MONGOOSE debate is related work. | Rule to 4.1.1; MONGOOSE sentence to 6.2. |
| 6.1 "Prior art" | A caveat on the literature search, placed among limits of the method. | Join with the "we found no published…" sentences (D19). |
| 6.2 | "BioCore adds a statement about a single cycle that can be checked independently of a solver." is discussion (section 5). | Delete here (D7). |
| 7 Outlook | Matches. | — |
| 8 Statements | Matches. Data accessibility says that the file reader, the generators and the scripts "are not yet in the repository". See objection O1 below. | — |

---

## 8. What a metabolic modeller would object to in the model-file example, and whether the text answers it

**O1. "Can I run this on my model?"** The paper never says how. Data accessibility states that "the reader of model files, the generators of the Lean files and the scripts of the earlier screening are not yet in the repository". For the question I was asked (would this convince colleagues that the library is useful?) this is the main gap. *Answered: no.* Needed: one paragraph in section 3 or 4.1 with the command and the time it takes for one model, and the code in the repository.

**O2. "This is a known cycle in a model already flagged in 2017."** The text is open about it: "iJN746 is the one of these that generates ATP" (4.1.3), and Swainston *et al.* for Recon 1. Then what is new? Section 5 answers in general terms. *Answered: partly.* Needed, right after listing 1: "The theorem names the four reactions, the bounds that permit them and the single assumption used. A curator can see from it that making any one of the four reactions irreversible in the right direction removes this cycle." Also say whether the diatom files had been flagged before; if they had not, that is the freshest finding of the section and it should be said plainly.

**O3. "You changed the model."** All exchange, demand and sink reactions are closed and forced lower bounds are set to zero. A modeller will say the theorem is then about a modified file. The text states the changes (4.1.1) and says that no changed reaction is in a cycle. *Answered: mostly.* Make it explicit that the three statements `conserved`, `rates_allowed` and `net_eq` concern only reactions and bounds exactly as deposited, so the refusal does not depend on the changes; the changes matter only for the search.

**O4. "Reversible bounds of ±999999 on aldehyde dehydrogenase and acetate kinase are a default, not a claim."** Listing 1 shows `lower = −999999` for all four reactions. A modeller sees default bounds and concludes that the file never asserted these directions. The text says that "Additional file 9 of that article writes all four reactions with a reversible arrow", which is a good answer, and section 6.1 says that a refusal locates an inconsistency and "finding its cause needs the source". *Answered: partly.* Say in 4.1.2 that ±999999 are the numbers in the BiGG file, and that the same reversibility is printed in the reaction table of the article.

**O5. "What is ALDD2x_copy2?"** A "_copy2" identifier is a BiGG duplicate. Is the reaction in the original reconstruction, and does the cycle also exist with the other copy? *Answered: no.* One sentence is needed.

**O6. "What is the chemical potential of a model metabolite?"** Model species are pools of protonation states with formulas for one pH; H⁺ in the cytosol is a species like any other; the acetaldehyde step has 2 H⁺. Is "any assignment of potentials to the twelve species" a meaningful universe? I believe the answer is yes and that it is a strength: the theorem holds for any numbers attached to the species, hence also for transformed Gibbs energies at any pH. The text says this only for the electrical term. *Answered: no.* Add one sentence (see R20).

**O7. "Charges were borrowed from another model."** The text addresses this directly: charges from iJO1366, and "for all twelve species, formulas and charges are identical to those in Additional file 8 of the source article". *Answered: yes.* Also note that the refusal itself does not use charges; only the conservation statement does. Saying so would remove the worry.

**O8. "The conservation statement is not shown."** The text lists four statements; listing 1 shows three. *Answered: no* (see R21). Either show `conserved` or say that it is omitted and what it contains.

**O9. "Which reaction is wrong?"** The theorem says that at least one reaction must run uphill and does not say which. Section 6.1 ("Meaning of a refusal") covers it. *Answered: yes*, and a second and third assignment in figure 3 would turn this into a feature (figure 3, change 6).

**O10. "Loopless flux balance analysis and thermodynamic flux analysis already exist."** The introduction mentions the loop law [3,4] but not that loopless methods do not remove energy-generating cycles, which is exactly the point of the sentence about the loop characterisation in 4.1.2. *Answered: implicitly.* One plain sentence in 4.1.2: "Loop-law methods remove closed loops; an energy-generating cycle has a net effect and passes them."

**O11. "Is the control a control?"** 5,587 CarveMe models, none flagged (4.1.4). This shows a low rate of findings on that collection. It does not show that the test finds cycles where they are known to exist. The supplementary table of Fritzemeier *et al.* names models with ATP-generating cycles; iJN746 is the only one used. *Answered: partly.* State how many of the models flagged for ATP in that table the test reproduces, or mark as [TO DO]. Also, section 6.1 asks for a list of all files tested with outcomes; a modeller wants this number in section 4.1 ("N files tested, 4 refused"), since otherwise "four files" has no denominator.

**O12. "Six ATP per turn, one ATP per turn: does the number matter?"** Table 4 has a column "ATP per turn". It is a property of the smallest whole-number rates and has no physical meaning for the model; a modeller might read it as a yield. *Answered: partly* (caption: "refers to the integer rates in the Lean file"). Consider dropping the column.

**O13. "The diatom article says the authors tested this."** The text quotes the article, repeats the test on the deposited files and reports the outcome, then adds that the bounds of the published test are unknown. This follows rule S8 and is fair. *Answered: yes.* The TO DO on the S4 File should be resolved before submission, because this is the claim most likely to be contested by the authors of the model.

**O14. "Recon 1 from BiGG is not the Recon 1 of 2007."** The text says the article names the BiGG site as source, compares JSON and SBML for bounds, and admits in 6.1 that 154 matched reactions differ in stoichiometry between the formats. *Answered: partly.* The five reactions of the cycle agree; say that in the same sentence as the 154, so that the reader does not have to combine sections 4.1.1 and 6.1.

---

## Small points noticed in passing

- Section 4.2.1: "a further factor of about 2.1" (3 / 1.41 = 2.13, checked).
- Table 5: the three constants for "glutamate with NAD" enter three of the five strongest cycles (said in 6.1). In table 5 the sources 38EUL/ADL and 59FRI recur; a footnote mark in the table would make the dependence visible where the reader looks.
- Section 4.2.3: "13 are refused at a tolerance factor of 1.25". This factor is smaller than the pH allowance of 1.41 given two paragraphs earlier, so the number has no reading under the paper's own premise. Drop it or explain it.
- Section 4.1.3: "In the BiGG file of the later human model Recon3D [28] the exporter is irreversible, and the test finds no cycle." Good, concrete, and useful to a modeller; it deserves to be the last sentence of the paragraph.
- Figure 1 caption says "Thirteen statements"; the image has thirteen rows and table 1 has eighteen (checked: consistent with "the five further rows").
- Keywords: "data quality" is vague; "energy-generating cycles" is the term a modeller would search for.
