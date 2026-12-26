# Printed numbers that disagree: a consistency audit of calculated masses, elemental analyses, binding tables and enzyme equilibrium cycles in open-access texts

**Authors.** Bogdan Didenko¹ [TO DO: co-authors]

¹ Lviv Polytechnic National University, Lviv, Ukraine [TO DO: department and e-mail]

## Abstract

Derived numbers printed beside their source data can be tested without repeating an experiment. We checked the PubMed Central text of open-access articles found by keyword search, not a random sample. Of 39,008 calculated accurate masses, 1,197 (3.07 %) do not match the formula, as transcribed, under any of about one hundred readings. Of 17,831 calculated elemental analyses, 649 (3.64 %) are not those of the formula as transcribed. In 521 of these, the found values agree with the printed calculation, not the formula. In binding tables, the Gibbs energy does not follow from the printed constant in 118 of 4,923 rows, and is not the enthalpy minus the entropy term in 30 of 4,591. Of 26 cycles of enzyme equilibrium constants at similar conditions, 11 do not close within a factor 1.5 per constant and 4 not within a factor 3; unrecorded conditions may explain some. For these eleven cycles and five table rows, the Lean proof assistant checked the inconsistency under stated premises. In a comparison fixed in advance, no difference was detected in curators' changes to suspect and other records. No finding has been compared with the publisher's version [TO DO: validation sentence].

**Keywords:** data quality; characterisation data; isothermal titration calorimetry; thermodynamic consistency; proof assistant; meta-research

## 1. Introduction

Many numbers in a scientific article are not measured but derived from other numbers on the same page. The calculated mass of an ion follows from its formula. The calculated percentages of an elemental analysis follow from the formula of the sample. The Gibbs energy of binding follows from the binding constant and the temperature. If both the source and the derived number are printed, a reader can test whether they agree, and needs neither the sample nor the instrument. A disagreement shows that at least one printed item is wrong or incompletely described. It does not show which one, and it says nothing about the quality of the experiment. For masses and elemental analyses, the found values most often show the pattern expected when the formula string, in the article or in its conversion, differs from the formula used for the calculation.

### 1.1 Audits of printed numbers in other fields

Audits of this kind are well established in other fields. In psychology, p-values recomputed from the printed test statistics showed at least one mismatch in half of the articles with such tests, and a gross one in one article in eight ([Nuijten et al. 2015](https://doi.org/10.3758/s13428-015-0664-2)) (not read in full). Related tests ask whether a printed mean or measure of variability is possible at all for the reported sample size ([Brown & Heathers 2016](https://doi.org/10.1177/1948550616673876)) (not read in full) ([Anaya 2016](https://doi.org/10.7287/peerj.preprints.2400v1), preprint) (not read in full) ([Heathers et al. 2018](https://doi.org/10.7287/peerj.preprints.26968v1), preprint) (not read in full). In biomedicine, printed nucleotide sequences are compared with their stated targets by a semi-automated tool ([Labbé et al. 2019](https://doi.org/10.1371/journal.pone.0213266)) (not read in full). A study of more than 3,400 articles, with manual checking, found 712 with at least one wrongly identified sequence ([Park et al. 2022](https://doi.org/10.26508/lsa.202101203)) (not read in full). Visual screening of 20,621 articles gave a rate of 3.8 % for inappropriate image duplication ([Bik et al. 2016](https://doi.org/10.1128/mBio.00809-16)) (not read in full).

This work suggests two lessons for our design. First, an automated flag needs a check by people. When one journal followed up 59 flagged articles, 41 were corrected and 5 were retracted ([Bik et al. 2018](https://doi.org/10.1128/MCB.00309-18)) (not read in full). Second, journals respond unevenly to reported errors ([Byrne et al. 2021](https://doi.org/10.1007/s11192-021-03871-9)) (not read in full), so the later fate of a flagged article reflects editorial practice as well as the validity of the flag.

### 1.2 Characterisation data in chemistry

Chemistry has its own tradition of automated checking. Crystal structures are checked by software ([Spek 2003](https://doi.org/10.1107/S0021889802022112)) (not read in full). An automated review of 10,039 published ¹³C nuclear magnetic resonance (NMR) spectra gave gross deviations for 1.3–3.4 % of compounds, depending on the journal ([Robien 2021](https://doi.org/10.3390/molecules26113413)) (not read in full). For thermophysical data, checks of submissions to five journals identified significant problems in roughly one-third of nearly 1,000 articles per year ([Chirico et al. 2013](https://doi.org/10.1021/je400569s)) (not read in full). For organic chemistry, an early program checked the characterisation data in a pasted experimental paragraph for internal consistency; its authors judged the published data mostly accurate, with occasional errors ([Adams et al. 2004](https://doi.org/10.1039/B411699M)) (not read in full).

For accurate masses, an extensive audit already exists. [Christmann 2024](https://doi.org/10.1021/acs.orglett.4c03458) recomputed 101,883 measurements from 3,028 Supporting Information files of *Organic Letters* from 2023 and 2024. About 40 % of the files with such data were both consistent and in the format that the publisher asks for. In the two years 30 % and 28 % of the measurements were inconsistent, mainly because the mass of the electron had not been treated as the format requires. When this convention was set aside, 9 % and 10 % remained, and most of these lacked the atoms of the adduct in the printed formula. Errors that no convention explains were rare: 42 average masses in place of exact masses, 238 nominal (whole-number) masses, 100 typographical errors and 15 transposed digits. Audits of accurate masses are thus not new. We extend them to the main text of many journals and count only what remains under a broad set of conventions.

For elemental analysis, the debate concerns the measurement itself. An international comparison of 18 service providers concluded that the performance of the method does not support the agreement within ±0.4 % that most journals demand ([Kuveke et al. 2022](https://doi.org/10.1021/acscentsci.2c00325)) (not read in full). Editorials, commentaries and a news feature have discussed the requirement ([Gabbaï et al. 2016](https://doi.org/10.1021/acs.organomet.6b00720)) (not read in full) ([Proctor et al. 2022](https://doi.org/10.1021/acscentsci.2c00761)) (not read in full) ([Hayton et al. 2023](https://doi.org/10.1021/acs.inorgchem.3c02524)) (not read in full) ([Katsnelson 2022](https://doi.org/10.1021/acscentsci.2c01438)) (not read in full). A one-paragraph survey reports that in about 5–10 % of publications most or all found values lie within 0.10 % of the calculated ones ([Kandioller et al. 2022](https://doi.org/10.1039/D1QI01379C)) (not read in full). It compares found with calculated values, not calculated values with the formula. We found no published count of calculated values that disagree with the printed formula.

### 1.3 Binding data and equilibrium constants

The published concern that we found about isothermal titration calorimetry (ITC) is likewise the error of measurement. Most of the spread between laboratories in one comparison was traced to errors of about 10 % in concentration ([Tellinghuisen & Chodera 2011](https://doi.org/10.1016/j.ab.2011.03.024)) (not read in full). Studies with standards urge similar caution about the reported precision ([Baranauskienė et al. 2009](https://doi.org/10.3390/ijms10062752)) (not read in full), and a benchmark with nine laboratories has quantified the uncertainty within and between them ([Velazquez-Campoy et al. 2021](https://doi.org/10.1007/s00249-021-01523-7)) (not read in full). The identity that joins the Gibbs energy ΔG, the enthalpy ΔH and the entropy term TΔS also correlates their errors. Apparent compensation between enthalpy and entropy is therefore weaker evidence than it seems ([Chodera & Mobley 2013](https://doi.org/10.1146/annurev-biophys-083012-130318)) (not read in full).

The same identity has been used for checking. The curators of the SCORPIO database of calorimetric data tested ΔG = ΔH − TΔS entry by entry, annotated failures and noted where authors had been contacted ([Olsson et al. 2008](https://doi.org/10.1016/j.jmb.2008.09.073)) (not read in full). A different question, whether a database agrees with the affinity printed in its source article, has been studied for protein–protein complexes ([Gans et al. 2025](https://doi.org/10.1093/database/baaf061)) (not read in full). We found no published count, across articles, of table rows that fail the identities joining their own columns.

Apparent equilibrium constants of enzyme-catalysed reactions are collected in the database TECRDB (Thermodynamics of Enzyme-Catalyzed Reactions Database), which was described as drawing on about 1,000 articles and about 400 reactions ([Goldberg et al. 2004](https://doi.org/10.1093/bioinformatics/bth314)) (not read in full) ([Goldberg et al. 2007](https://doi.org/10.1063/1.2789450)) (not read in full). Users of the collection handle inconsistency by fitting. The component-contribution method gives estimates that do not violate the first law of thermodynamics ([Noor et al. 2013](https://doi.org/10.1371/journal.pcbi.1003098)) (not read in full), and eQuilibrator adds corrections for magnesium ([Beber et al. 2021](https://doi.org/10.1093/nar/gkab1106)) (not read in full). The data were also curated for missing conditions and errors during work on a temperature-dependent method ([Du et al. 2018](https://doi.org/10.1016/j.bpj.2018.04.030)) (not read in full). The curators of openTECR, a project that re-curates TECRDB, flag single records by fitting the network with one reaction left out [TO DO: citable source, or the curators' agreement with this wording; currently known only from GitHub issues], and a preprint audits, for 21 records, the Haldane relations, which link the equilibrium constant of a reaction to the kinetic constants of its enzyme ([Simons & Washburn, arXiv:2607.02784](https://arxiv.org/abs/2607.02784), preprint) (not read in full). A fit is designed to give consistent estimates from inconsistent records, not to list the cycles that cannot hold. We found no published count of violated cycles in TECRDB with a stated tolerance.

Similar checks have been applied to models instead of data: to cycles that generate energy from nothing in 350 metabolic models ([Fritzemeier et al. 2017](https://doi.org/10.1371/journal.pcbi.1005494)) (not read in full), to the stoichiometry of reaction sets ([Gevorgyan et al. 2008](https://doi.org/10.1093/bioinformatics/btn425)) (not read in full) and to a kinetic model ([Jenkinson & Goutsias 2011](https://doi.org/10.1186/1752-0509-5-64)) (not read in full).

### 1.4 Proof assistants

A proof assistant is a program in which a mathematical statement and its proof are written in a formal language. A small part of the program, the kernel, accepts the proof only if every step follows from the axioms. The work that we found on the proof assistant Lean in chemistry verifies theory or software: derivations in chemical physics ([Bobbin et al. 2024](https://doi.org/10.1039/D3DD00077J)) (not read in full) and three preprints, on LeanBET ([arXiv:2605.16169](https://arxiv.org/abs/2605.16169)), on reactors ([arXiv:2509.01130](https://arxiv.org/abs/2509.01130)) and on ChemLean ([arXiv:2612.24774](https://arxiv.org/abs/2612.24774)) (none read in full). Physical identities have been used to detect errors in materials data mined from the literature, without formal proof ([Manoj et al., arXiv:2610.34642](https://arxiv.org/abs/2610.34642), preprint) (not read in full). We found no published use of a proof assistant to check an inconsistency among printed numbers.

[TO DO: before submission, read in full the works marked "not read in full" or remove them, first of all those on which our statements about earlier counts depend (Adams et al. 2004, Olsson et al. 2008, Kandioller et al. 2022, Du et al. 2018, Simons & Washburn), and confirm the statements known to us only from a search summary (Robien 2021, Chirico et al. 2013, Katsnelson 2022, Gans et al. 2025, Fritzemeier et al. 2017, Gevorgyan et al. 2008, Jenkinson & Goutsias 2011, all arXiv preprints).]

### 1.5 Contributions

1. In a corpus from many journals, 3.07 % of the calculated accurate masses in the main text do not match the printed formula under any accepted reading.
2. We count (a) calculated elemental analyses that are not those of the printed formula (3.64 %), (b) rows of binding tables that fail the identities joining their columns (142 rows in 59 articles), and (c) cycles in TECRDB that do not close within a stated tolerance (11 of 26 at a factor 1.5). In two literature searches, which relied in part on works not read in full, we found no published count of any of the three; section 5 gives the limits of our search.
3. For eleven cycles and five table rows the inconsistency is stated as a theorem with every premise written out, and is checked by the Lean kernel.
4. A comparison fixed in advance had a negative result: no difference was detected between the rates at which curators changed the records marked by our checks and other records.

## 2. Methods

A *statement* is a printed formula together with the calculated value or values given for it. A statement, table row or cycle is *flagged* if it fails a check by program. A *twice-read finding* is a flagged item for which a second transcription of the same text led to the same result (section 2.5) and which no exclusion rule of sections 2.2–2.5 removed. It has not been compared with the publisher's version. A set of numbers is *refused* if no values within bounds declared by us satisfy the identities. The word applies to numbers and premises, never to an article. Sixteen refusals are proved as theorems (section 2.7); all others are results of a program.

For masses and elemental analyses one rule holds throughout: a statement is a finding only if no reading of the printed characters reproduces the printed value. A wrong character that an obvious reading repairs is therefore not counted. "C20H16CIN3" with 71.96 % carbon, for example, is read as C20H16ClN3 and accepted.

### 2.1 Corpus

We searched Europe PMC on 25 December 2026 for open-access articles with full text. The query for accurate mass ("HRMS" and similar terms with "calcd for") had 17,783 hits, of which we took the first 3,000. The query for elemental analysis ("Anal. Calcd for") had 8,073 hits, of which we took the first 1,500. A query for calorimetry gave 2,176 articles. Together with two smaller sets, on fermentation balances and on respiratory quotients, which are used here only as additional texts, this first round delivered 7,611 of 7,633 articles. Accurate masses and elemental analyses were sought in all of them. A second round added two queries for calorimetry. They gave 4,762 distinct articles, of which 2,038 had already been retrieved and 2,724 were new. Binding tables were sought in 10,335 articles; 64 of these had an empty text. [TO DO: exact query strings, filters and the order in which Europe PMC returned the hits; how the texts were converted]

The texts come from the full-text service of PubMed Central. The SHA-256 hash (a digital fingerprint) of every text and the time of its retrieval are listed in `data/text_snapshots_manifest.csv`, so that a later change of a text can be detected.

[TO DO: Figure 1, flow diagrams for masses, elemental analyses and binding tables, from articles found to twice-read findings] [TO DO: table of articles and statements by year and publisher]

### 2.2 Accurate mass

A statement was recognised when it contained "calcd for" or "calculated for", a molecular formula and a mass. For each statement a program computed the mass of the formula from the exact masses of the isotopes and compared it with the printed value. The value was accepted if it matched under any of about one hundred readings:

- the formula as it stands, taken as an ion with a charge from −3 to +4;
- the formula as a neutral molecule with one of about forty adducts (atoms or groups gained or lost on ionisation, such as H⁺ or Na⁺, with up to six added protons), with and without the mass of the electron;
- the formula taken twice (a dimer);
- ions with another isotope of bromine or chlorine, with boron-10 for any number of the boron atoms, or, for formulas with 90 or more carbon atoms, with one carbon-13;
- the cation of a salt, that is, the formula without PF₆, BF₄, ClO₄, CF₃SO₃, NO₃, Cl, Br or I;
- the formula with look-alike characters exchanged: "CI" or "C1" read as Cl, and the digit 0 as the letter O.

All readings were tried whatever ion label the article prints. A value that matches a reading other than the printed label is therefore not flagged. The tolerance was 0.0016 for values printed with four or more decimals and 0.0026 for values with three. [TO DO: supplementary table of all readings; state whether the tolerance applies to m/z]

Statements that matched no reading were placed in one of five classes, which describe an arithmetic relation and not its cause: (i) the printed value is the average molar mass, which uses the natural mixture of isotopes; (ii) it differs from a reading by a small group such as O, C or CH₂, or by a small fixed difference; (iii) one digit differs; (iv) two digits are transposed; (v) none of these. [TO DO: order and tolerances of the classes] Where the statement also prints a mass found by experiment, we noted whether it lies within 10 parts per million (ppm) of the printed calculated mass.

The following were not judged or not counted. Differences between 0.0016 and 0.011 were tabulated but not flagged, so the working limit for a finding is 0.011. Formulas that contain an isotope symbol were set aside; these include ordinary labels such as ⁷⁹Br or ³⁵Cl. Formulas containing metals or selenium, elements for which authors may quote different isotopes, were excluded from the findings. So were statements in which the sentence itself qualifies the value [TO DO: written criteria for this exclusion].

### 2.3 Elemental analysis

A statement was recognised when it contained "Anal. calcd for", a formula with its salts and solvates, and percentages by mass, usually of carbon, hydrogen and nitrogen. The percentages were recomputed with standard atomic weights. A statement was accepted if all elements agreed within 0.06 percentage points, and flagged if any element differed by more than 0.31 percentage points; those in between were counted and not pursued. Both limits are our choice.

Each finding was computed by two independently written parsers, which had to read the whole printed formula. A statement was kept only if both found no reading of the formula within the limit. The second parser tries a dot as a decimal point (as in C₁₁H₁₂.₄N₄O₆.₂) or as a separator, a lost separator before a solvate, fractions, bracketed solvates with multipliers, and common abbreviations. Look-alike characters were read as for the masses, and an element symbol printed at both ends of a formula was counted once. The found values were compared with the printed calculation and with the formula, taking agreement within 0.4 percentage points for every element.

For each finding we asked whether a slightly different formula would give the printed values. This *nearby-formula test* tried 1,548 candidates per statement: formulas with up to three atoms changed among C, H, N, O, S, Cl, Br and F; formulas with one of ten solvent or acid molecules added in amounts from 0.25 to 2; and combinations of a single-atom change with such a molecule. A candidate fitted if every printed percentage was reproduced within 0.05 percentage points. Formulas with brackets were not searched. [TO DO: list of the solvent and acid molecules and amounts] For comparison, we repeated the test with the percentages of an unrelated statement whose elements all occur in the formula. This is an easy comparison, because unrelated percentages usually lie much farther from the formula than those of a finding.

### 2.4 Binding tables

Binding tables print a dissociation constant K_d or an association constant K_a, the enthalpy of binding ΔH, the entropy term TΔS (or −TΔS) and the Gibbs energy of binding ΔG. We took tables with a column for ΔG and at least one column for ΔH, K_d or K_a. Units and scale factors were read separately for each column; an exponent printed with spaces, such as "9.20E + 07", was read as a power of ten. Two identities were tested.

*Closure.* Gibbs energy is a state function, so ΔG = ΔH − TΔS. Because a column headed TΔS may hold −TΔS and the reverse, both signs were tried. The rounding tolerance was the sum of half-units of the last printed digits. A row failed if, for both signs, the difference exceeded all three limits: the sum of the printed errors, three times the rounding tolerance, and 0.15 in the energy unit of the table. The last limit is therefore stricter for tables in kJ/mol or cal/mol than for those in kcal/mol.

*Constant.* At equilibrium ΔG = RT ln K_d, where R is the gas constant, T is the absolute temperature and K_d is expressed in units of the standard concentration, 1 mol/L; for K_a the sign is reversed. We took the stated temperature ±1 K, or the range 273.15–323.15 K if none was stated, and widened the resulting interval by the printed errors. Three rows whose printed error exceeds the constant are counted on their central values. [TO DO: apply the rule to them and recount.] A row failed if its ΔG lay outside this interval and also differed by more than 0.5 kcal/mol from the value expected at the stated temperature (298.15 K if none was stated). A row that failed was nevertheless accepted if it agreed after conversion to the mole-fraction standard state, in which the reference is the concentration of water, 55.5 mol/L. [TO DO: rule for rows whose printed error exceeds the constant itself, and its effect on the counts]

For rows that failed the constant check we also tried whether the numbers agree if the unit label is exchanged among kcal, kJ and cal. Rows with several values in one cell and tables with irregular headers were set aside.

### 2.5 Second reading

Flagged statements and tables were transcribed a second time by a language model (Claude Sonnet 5.6, Anthropic). The model received only the sentence, or the table with its caption. It was not told what had been flagged. Unflagged controls were mixed in: 220 for accurate mass and 130 for elemental analysis, but none for tables. An accurate-mass statement became a twice-read finding if both readings agreed on formula and mass and the second transcription again matched no reading; its class is that of the second transcription. For elemental analysis the two readings had to agree on the calculated percentages, and the second transcription had to be flagged again.

The two transcriptions were made separately, but from the same text, and the same arithmetic follows both. The extraction code was also written with a model of the same provider. The second reading therefore detects errors of copying. It does not detect errors in the text itself or errors in how the program interprets correctly copied characters.

For tables, the reader also recorded the stated temperature and any caveat in the caption or notes, such as a two-site model or a constant taken from another method. The AI assistant that ran the audit then assessed the caveats case by case, and set rows aside where the table was not a binding table or where a caveat might explain the numbers. [TO DO: written rule for caveats and independent repetition by two people] [TO DO: model identifiers, dates, prompts and outputs in the deposit]

### 2.6 Equilibrium cycles

The check of cycles combines three laws, for which we use short names. **Law C** is the conservation of atoms and charge. **Law S** is the second law of thermodynamics in the form that a reaction proceeds only in the direction of decreasing Gibbs energy. **Law E** states that Gibbs energy is a state function, so that the Gibbs energies of reactions, and hence their equilibrium constants, are determined by values that belong to the species.

We used TECRDB in its re-curated release ([doi:10.5281/zenodo.25105599](https://doi.org/10.5281/zenodo.25105599)). It has 4,013 records, of which 3,959, for 501 reactions, give an apparent equilibrium constant K′ and a pH. A *thermodynamic cycle* is a set of reactions that, run in suitable directions, leaves the amount of every species unchanged. By law E the constants, multiplied around the cycle with each constant inverted where its reaction runs backwards, must give one.

We listed cycles of three or four reactions whose records had been measured at matched conditions: temperature within ±2.5 K and pH within ±0.15. If a cycle had records at several matched conditions, we used only the condition at which the printed constants come closest to closing, the choice most favourable to the data. Cycles with the same records were counted once. The premise for each cycle was that the true constant of each reaction lies between the smallest and the largest matched record, widened on each side by a factor f. The cycle is refused at f if no values of the species give constants within these bounds. The premise is ours, because the records used print no uncertainty. We report the number of refused cycles at f = 1.25, 1.5, 2 and 3 and, for each cycle refused at 1.5, the largest f on a grid of 0.05 at which it is still refused.

*Comparison fixed in advance.* We also asked whether such checks predict which records curators change. Suspect records were listed on the original release of TECRDB ([doi:10.5281/zenodo.5495826](https://doi.org/10.5281/zenodo.5495826)). The lists were fixed and their SHA-256 hash (beginning d046460b53d31e86) was recorded in a local file before the re-curated release was opened. They were not registered publicly. List A holds records that differ by more than a factor 5 from the record of at least one other laboratory for the same reaction at matched conditions, and agree within a factor 2 with none. List A-strong is the part of A in which the disagreement is with two or more laboratories. List C holds records on a cycle that fails by more than a factor 5 and on no cycle that closes. The fourth list is the overlap of A and C. The outcome was the share of records that the re-curation had changed or removed. Each list was tested with Fisher's exact test (two-sided), which treats records as independent; the lists overlap, so these are not four separate tests. [TO DO: comparison limited to records that could have entered a list; which fields count as changed]

### 2.7 Machine-checked statements

The refusals of the eleven cycles at f = 1.5 and of five table rows were written as sixteen theorems in the BioCore library for the proof assistant Lean (version 4.36.0, with the mathematical library Mathlib v4.36.0). [TO DO: commit of the library] The general theorems are in `BioCore/Laws/DataLoop.lean` and `BioCore/Laws/BindingConstant.lean`, the instances in the folder `BioCoreTest`. They depend only on the three standard axioms of Lean.

*Cycles.* Suppose that a loop of reactions changes no amount (law C). Suppose also that there is a composition at which, for every choice of constants within the bounds, each reaction of the loop would run down its Gibbs energy in its direction in the loop (law S). Then no values of the species give constants within the bounds (law E). Each instance gives the loop and such a composition explicitly.

*Binding rows.* One theorem shows that a printed ΔG is lower than any value possible for K_d above a stated bound and temperatures up to a stated maximum. The other shows that a printed ΔG is higher than any value possible for K_d below a stated bound and temperatures from a stated minimum upwards. To bound the logarithm of K_d, the proof compares K_d with an integer power of a rational number slightly below or slightly above e.

Bounds are rounded outwards, so that rounding can only make a refusal harder. The findings on masses and elemental analyses, and the other findings in binding tables, were obtained by ordinary arithmetic in a program and are not theorems.

### 2.8 Validation

Every check reduces to a fundamental identity: a formula has the mass of its atoms, and the Gibbs energy is a state function. The identities are elementary, but deciding whether a printed number is subject to them needed judgement: which readings of a formula to accept, which sentences qualify a value and which captions explain a row. The audit does not establish that the audited text equals the version of record, or that the program interpreted every string as it was meant. Validation therefore means comparing the flagged characters with the publisher's version, by program and by any careful reader, and repeating the calculation from that version by independent means.

[TO DO: validation. None of this has been done. Plan, to be registered first, with the code frozen: random samples with a fixed seed of 300 accurate-mass and 250 elemental-analysis findings, and all 142 binding rows. These sizes estimate a precision (the share of findings that are true) of 0.90 to within ±3 percentage points in a simple random sample from a finite set; clustering in articles requires more. Samples of unflagged statements (about 1,520 to estimate a miss rate of 1 % to within ±0.5 points) and of every excluded group. Two readers who do not know the flag transcribe the publisher's PDF and a program compares; every sampled item is also recalculated independently, including what its sentence or caption says. Outcomes: precision, negative predictive value and agreement between readers (Cohen's κ). Recall: realistic errors inserted into statements that pass, and a hand search of random articles.]

## 3. Results

Intervals in this section are Wilson 95 % intervals, a standard approximation for a proportion. For masses, elemental analyses and binding tables we give them for the share of articles with at least one finding. Statements from one article are not independent, so an interval for the share of statements would be too narrow; the intervals for articles do not have this problem. All intervals express sampling variation only, not the effect of false or missed findings.

### 3.1 Accurate mass

The program parsed 39,008 statements in 2,601 articles (table 1). Of these, 33,591 agreed with some reading and 1,802 were flagged. The second reading agreed with the program on formula and mass for 1,492 of the flagged statements; it read 195 differently and found 115 unclear. We excluded 149 because the sentence itself qualifies the value, 29 because the formula contains a metal, 46 because it contains selenium, and 71 that a further reading explains (look-alike character 34, boron-10 31, cation of a salt 5, carbon-13 1). This leaves 1,197 twice-read findings in 559 articles, or 21.5 % of the articles (interval 20.0–23.1 %). [TO DO: independent recount of the 1,197 with a second parser, as was done for the elemental analyses]

**Table 1.** Calculated accurate masses. The percentage of statements refers to all parsed statements; of the 36,489 without an isotope label it is 3.3 %.

| Quantity | Statements | Articles |
|---|---|---|
| Parsed | 39,008 | 2,601 |
| Agree with some reading | 33,591 | |
| Isotope label, not judged | 2,519 | |
| Differ by 0.0016–0.011, not pursued | 1,096 | |
| Flagged | 1,802 | |
| Twice-read findings | 1,197 (3.07 %) | 559 (21.5 %) |

**Table 2.** Classes of the 1,197 twice-read findings.

| Class | Statements |
|---|---|
| No relation found | 614 |
| Differs from a reading by a small group or a small fixed difference | 296 |
| Equals the average molar mass | 218 |
| One digit differs | 54 |
| Two digits transposed | 15 |

Many articles also print the mass found by experiment. In the first two rows of table 2 (910 statements), the found mass lies within 10 ppm of the printed calculated mass in 625, no found mass was read in 196, and the two differ by more in 89. Where found and calculated mass agree with each other and not with the formula, the pattern is the one expected if the formula or ion label in the audited text differs from the one used for the calculation.

Two classes need caution. In some statements of the one-digit class the found mass agrees with the printed calculated mass; the difference from the formula is then not a misprinted digit. Of the 218 average masses, 41 (in 3 articles) stand in sentences that name a method of low mass resolution, for which an average mass can be appropriate, and no method of high resolution. We kept them, because the sentence announces a calculated mass for the formula.

Of the 220 unflagged controls, 219 also agreed with a reading when computed from the second transcription, and for 211 the two readings agreed on both formula and mass. The second reading was thus different or unclear more often for flagged statements (310 of 1,802) than for controls (9 of 220). [TO DO: explain the one remaining control]

[TO DO: Figure 2, distribution of the differences and number of findings per article] [TO DO: rate as a function of the set of readings and of the tolerance, including one in ppm]

### 3.2 Elemental analysis

The program parsed 17,831 statements in 1,414 articles (table 3). Of the 1,069 flagged statements, 697 remained after the second reading and a first parser that had to read the whole formula. Of these, 48 were removed: 19 with decimal subscripts, 7 that the second parser explained, and 22 that a further reading explains (look-alike character 19, element symbol printed twice 3). This leaves 649 twice-read findings in 360 articles, or 25.5 % of the articles (interval 23.3–27.8 %). [TO DO: itemise the losses from 1,069 to 697]

Most findings print three elements (480 of 649). One element differs by more than 0.31 percentage points in 212 findings, two in 211, three in 185, and four or more in 41. The median of the largest difference within a statement is 2.98 percentage points, more than rounding can produce. Metals occur in 87 findings; unlike in accurate mass they cause no ambiguity here, because atomic weights are averages. For all 130 controls the two readings agreed; the first parser read 126 of them, and all of these agreed with the formula.

**Table 3.** Calculated elemental analyses.

| Quantity | Statements | Articles |
|---|---|---|
| Parsed | 17,831 | 1,414 |
| Within 0.06 percentage points | 16,581 | |
| Between 0.06 and 0.31 percentage points | 181 | |
| Flagged | 1,069 | |
| Twice-read findings | 649 (3.64 %) | 360 (25.5 %) |

In 521 of the 649 statements the found percentages agree with the printed calculation and not with the formula, in 35 with the formula and not with the printed calculation, in 26 with both, which is possible because the two may differ by less than 0.4, and in 49 with neither. In 18 no found value was read.

**Table 4.** Nearby-formula test.

| Quantity | All findings | Found agrees with printed calculation, not formula |
|---|---|---|
| Statements | 649 | 521 |
| A nearby formula fits | 254 | 217 |
| No candidate fits | 375 | 288 |
| Not searched (brackets) | 20 | 16 |

A nearby formula fits in 254 statements in 176 articles (table 4), and in 157 of them exactly one candidate fits. A candidate that fits is a possible intended formula, not an established one. With percentages of unrelated statements, a candidate fitted in 6 of 659 cases. This is not a chance level for near misses such as our findings. [TO DO: computed on an earlier set of 697 findings; recompute on the 649, and add a comparison that keeps the size of the difference] Table 5 gives examples of findings.

**Table 5.** Examples of twice-read findings from the checks of sections 3.1 to 3.3, as printed in the audited text. They illustrate the classes, were not chosen at random and have not been compared with the publisher's version.

| Kind | Printed formula | Printed calculated value | Printed found value | Value of the printed formula | Remark |
|---|---|---|---|---|---|
| Mass, no class | C26H16F6N2O2, [M+H]⁺ | 581.0294 | 581.0283 | 503.119 | |
| Mass, small group | C21H24ClN4O, [M+H]⁺ | 369.1482 | 369.1475 | 383.1633 | differs by CH₂ |
| Mass, average | C25H30N4O3, [M+H]⁺ | 435.5413 | 435.2304 | 435.239 | average mass 435.548 |
| Mass, one digit | C19H22NO, [M+H]⁺ | 380.1696 | 380.1725 | 280.1696 | found value within 8 ppm of the printed calculated value |
| Elemental analysis, nearby formula | C18H16ClN2O4S | C 60.66 % | C 60.62 % | C 55.17 % | fits with one Cl fewer |
| Elemental analysis, one percentage | C13H12ClNO | H 15.17 % | H 5.11 % | H 5.18 % | printed C and N agree with the formula |
| Binding, unit label | K_d = 1.27 ± 0.24 μM | ΔG = −33.77 "kcal/mol" | | −8.04 kcal/mol | −33.77 kJ/mol = −8.07 kcal/mol |

### 3.3 Binding tables

The program parsed 9,394 rows in 1,227 articles; 2,523 rows were set aside for several values in a cell or irregular headers. [TO DO: state whether these are part of the 9,394] The flagged tables, 213 in 198 articles, were read a second time. After that reading, 156 rows in 59 articles were set aside because the table was not a binding table or a caveat might explain the numbers. [TO DO: state whether these rows remain in the denominators of table 6] The constant check fails in 42 of 733 articles (5.7 %, interval 4.3–7.7 %) and the closure check in 21 of 682 (3.1 %, interval 2.0–4.7 %; table 6).

**Table 6.** Binding tables. Six rows fail both checks, so 118 + 30 − 6 = 142 rows have either finding.

| Check | Rows | Articles |
|---|---|---|
| Constant check possible | 4,923 | 733 |
| ΔG does not follow from the printed constant | 118 | 42 |
| – agrees if printed kcal is read as kJ | 7 | |
| – agrees if printed kJ is read as kcal | 6 | |
| – agrees if printed kcal is read as cal | 3 | |
| – agrees if printed cal is read as kcal | 3 | |
| – agrees under no unit reading | 99 | 36 |
| – under no unit reading, by more than 2 kcal/mol | 57 | 20 |
| Closure check possible | 4,591 | 682 |
| ΔG ≠ ΔH − TΔS under either sign | 30 | 21 |
| Either finding | 142 | 59 |

The median difference in the 99 rows without a unit reading is 2.5 kcal/mol. At 25 °C, 2 kcal/mol corresponds to a factor of about 30 in the binding constant. Rows are counted as printed and are not independent: one article contributes 13 rows, and two measurements are printed in two tables each.

A separate checker (section 5) recomputed the 76 rows that differ by more than 2 kcal/mol, the 57 above and the 19 with a unit reading, and all 76 disagree with the constant in the printed units. It also looked for simple relations in the 57 rows. In 14 rows, which come from two articles, the printed ΔH plus the printed −TΔS equals RT ln K_d within 0.05 kcal/mol, so three printed quantities agree and the printed ΔG differs; these rows satisfy the closure check only with the sign of the entropy column reversed. One further row is explained by one digit and one by nM read as μM. Six rows of a table that states no temperature fit if kcal is read as kJ and the temperature is 283–285 K (five rows) or 321 K (one row). [TO DO: recompute these relations in the pipeline]

A further 336 rows in 83 articles close only if the sign of the entropy column is taken opposite to its heading. [TO DO: recompute by program] We do not count them as findings. They rest on a single reading, by program, of the minus sign, a character that text conversion often damages.

### 3.4 Equilibrium cycles

The re-curated collection contains 202 small cycles. Of these, 39 have records at matched temperature and pH, and 26 of the 39 are distinct. At f = 1.25, 13 of the 26 cycles are refused; at f = 1.5, 11; at f = 2, 6; and at f = 3, 4.

Table 7 lists the eleven cycles refused at f = 1.5. The *closure gap* is the factor by which the product of constants around the cycle differs from one when, within the range of the matched records, the values most favourable to closure are chosen. In all eleven cycles each reaction runs once. A cycle of n reactions is then refused exactly when the gap exceeds fⁿ, so the last column is the n-th root of the gap, rounded down to the grid, and not a second result.

**Table 7.** Cycles refused at f = 1.5. T and pH are the conditions about which records were matched; single records may differ from them within the windows. Sources are the codes of TECRDB, which begin with the year. A source is listed because a record of it lies on the cycle, not because that record is in error; different conditions may explain a failure without any error. Spread is the largest ratio between matched records of one reaction in the cycle.

| Cycle | Reactions | T (K), pH | Sources | Spread | Closure gap | Refused up to f |
|---|---|---|---|---|---|---|
| 119 | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 38EUL/ADL; 59FRI; 55BLA/WRI3 | 1.5 | 1,746 | 6.45 |
| 12 | ATP + sulfate + H₂O = 2 phosphate + adenosine 5′-phosphosulfate; pyrophosphate + H₂O = 2 phosphate; ATP + sulfate = adenosine 5′-phosphosulfate + pyrophosphate | 303.15, 7.5 | 58WIL/BAN; 74FLO/FLE | 1 | 208 | 5.9 |
| 113 | glutamate reaction with NAD; with NADP; glycolate + NAD = glyoxylate + NADH; the same with NADP | 298.15, 7.88 | 38EUL/ADL; 59FRI; 66CAR/HUL; 55ZEL; 68KOH/JAK2 | about 380 | 264 | 4.0 |
| 16 | alanine + NAD + H₂O = pyruvate + NADH + ammonia; glutamate reaction with NAD; alanine + 2-oxoglutarate = pyruvate + glutamate | 298.15, 8.0 | 81GRI/CLE; 60PIE/WIA; 38EUL/ADL; 65BUL/HAN | 2.0 | 27.9 | 3.0 |
| 26 | phosphoserine + H₂O = serine + phosphate; pyrophosphate + H₂O = 2 phosphate; pyrophosphate + serine = phosphate + phosphoserine | 310.15, 7.7 | 82GUY/THA; 89ROM/DEM; 82DEM; 84DEM; 72CAG/FRI | about 49 | 13.8 | 2.35 |
| 114 | glutamate reaction with NAD; with NADP; 2 reduced glutathione + NAD = oxidised glutathione + NADH; the same with NADP | 313.15, 7.0 | 67ENG/DAL; 64ROS/RAP; 68VEE | 1 | 23.0 | 2.15 |
| 199 | 2-propanol + NAD = acetone + NADH; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 80COO/BLA; 03KIN; 55BLA/WRI3 | 1 | 14.5 | 1.95 |
| 198 | 2-propanol + NAD = acetone + NADH; the same with NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.0 | 52BUR; 53BUR/WIL; 03KIN; 60NIR/JAK; 85HEA/CHU | 1.0 | 13.3 | 1.9 |
| 64 | lactate + NAD = pyruvate + NADH; malate + NAD = oxaloacetate + NADH; lactate + oxaloacetate = malate + pyruvate | 297.15, 7.8 | 37EUL/ADL3; 66BER/MOE; 37EUL/ADL; 52STE/OCH; 69DOL | 2.3 | 6.57 | 1.85 |
| 54 | NAD + NADPH = NADH + NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.0 | 77VEE/KRU; 60NIR/JAK; 85HEA/CHU | 1 | 5.92 | 1.8 |
| 66 | glutamate + malate + NAD = aspartate + 2-oxoglutarate + NADH; malate + NAD = oxaloacetate + NADH; aspartate + 2-oxoglutarate = oxaloacetate + glutamate | 298.15, 7.4 | 80PET/AMI; 66BER/MOE; 53BUR/WIL; 37EUL/ADL; 53KRE2 | 1.5 | 3.79 | 1.55 |

Four points limit the reading of table 7. First, the window of ±0.15 in pH alone allows a factor of up to about 2 between two records of a reaction that releases a proton, which is more than 1.5. Only the four cycles still refused at f = 3 (largest refused factors 6.45, 5.9, 4.0 and 3.0) fail at factors well above this allowance. Second, the cycles share records. The glutamate reaction with NAD occurs in cycles 119, 113, 16 and 114, and the sources 55BLA/WRI3, 60NIR/JAK and 85HEA/CHU each occur in two cycles, so one record can contribute to several refusals; they cannot be attributed to a particular record or to the conditions. Third, the count depends on the rule for conditions: cycles 117 and 183 miss closure by factors of 61.8 and 169 at one matched condition, but are not among the eleven because they come closer at another. Fourth, the more the laboratories disagree on a reaction, the wider is its interval and the easier the cycle passes, so the test is weakest where the data scatter most.

### 3.5 Comparison fixed in advance

The re-curation changed or removed 353 of the 3,943 records of the original release, a base rate of 9.0 % (interval 8.1–9.9 %). No difference was detected for any of the four lists (table 8).

**Table 8.** Suspect records changed or removed by the re-curation, with Wilson 95 % intervals and p values of Fisher's exact test (two-sided).

| List | Records | Changed or removed | Rate | Interval | p |
|---|---|---|---|---|---|
| A, disagreement with another laboratory | 141 | 8 | 5.7 % | 2.9–10.8 % | 0.23 |
| A-strong, with two or more laboratories | 25 | 2 | 8.0 % | 2.2–25.0 % | 1.0 |
| C, only on failed cycles | 109 | 7 | 6.4 % | 3.2–12.7 % | 0.49 |
| Both A and C | 8 | 1 | 12.5 % | 2.2–47.1 % | 0.53 |

This does not show that the rates are equal: the intervals do not exclude a modest enrichment, and the lists of 25 and 8 records are too small to be informative. [TO DO: kinds of change made by the re-curation]

### 3.6 Machine-checked refusals

The refusals of the eleven cycles of table 7 at f = 1.5 and of five table rows (section 3.6.2) are theorems accepted by the Lean kernel. The kernel guarantees that the conclusion follows from the premises, not that the numbers were read correctly or that the premises are reasonable. Table 9 gives the premises for the cycles.

**Table 9.** Premises common to the theorems on cycles.

| Item | Premise |
|---|---|
| Records | those of table 7, at temperature within ±2.5 K and pH within ±0.15 |
| Constants | the true K′ of each reaction lies between the smallest and the largest matched record, widened by a factor 1.5 on each side |
| Rounding | bounds on −ln K′ rounded outwards to 10⁻⁴ |
| Common condition | all constants of a cycle refer to one condition; ionic strength (a measure of the concentration of ions) and pMg (the negative logarithm of the concentration of free magnesium), mostly not recorded, are not corrected for |

#### 3.6.1 A cycle of four constants that does not close within a factor 1.5

Cycle 199 contains four records measured at 298.15 K and pH 7.9 to 8.02:

- (0) 2-propanol + NAD = acetone + NADH, K′ = 0.53;
- (1) homoserine + NAD = aspartate 4-semialdehyde + NADH, K′ = 0.0088;
- (2) 2-propanol + NADP = acetone + NADPH, K′ = 0.551;
- (3) homoserine + NADP = aspartate 4-semialdehyde + NADPH, K′ = 0.00063.

Reactions 1 and 2 together have the same net change as reactions 0 and 3 together, so K′₁K′₂/(K′₀K′₃) must be 1. The printed values give 14.5. If each true constant lies within a factor 1.5 of the printed one, the ratio lies between 14.5/1.5⁴ = 2.86 and 14.5 × 1.5⁴ = 73.4, which excludes 1. This line of arithmetic is the whole numerical content of the refusal.

The theorem derives the same conclusion from the three laws. Law C: with reactions 1 and 2 run forwards and reactions 0 and 3 backwards, no amount changes, and each reaction conserves carbon, nitrogen, oxygen and phosphorus. (Hydrogen is left out of the count, because the buffer supplies hydrogen ions at fixed pH.) Law S: the proof names one composition at which each of the four steps would run down its Gibbs energy, for every choice of the constants within the premise. Law E: if the constants came from Gibbs energies of the species, the four energy changes would sum to zero, so they could not all be negative. Hence no Gibbs energies of the eight species give the four constants.

At least one of the four true constants, at one common condition, therefore lies outside a factor 1.5 of its printed value. The proof does not say which one. The refusal depends on its premise: at a factor 2 the cycle is no longer refused, and the library contains a proof that suitable Gibbs energies exist at a factor 4. Ionic strength is known for only one of the four records, so a difference in conditions remains a possible cause.

#### 3.6.2 Five rows of binding tables

The first row of table 10 prints K_d = 0.48 ± 0.04 μM and ΔG = −19.8 kcal/mol at 20 °C, whereas RT ln K_d is −8.5 kcal/mol. The theorem allows any K_d down to 0.1 μM, far outside the printed error, and any temperature up to 373.15 K, so that the result cannot depend on a misread temperature. Even then ΔG cannot be lower than −0.0019873 × 373.15 × 17 = −12.61 kcal/mol, because ln 10⁻⁷ is above −17 and R is at most 0.0019873 kcal/(mol K). In the fourth row ΔG is instead higher than the constant allows: for any K_d up to 50 nM and any temperature from 273.15 K upwards, ΔG is at most −8.68 kcal/mol, whereas the printed value with its error and rounding is at least −8.55. The first row of the source table that contains the fourth row (K_d = 26.5 nM, ΔG = −10.3 kcal/mol) is consistent and is not refused.

**Table 10.** Five rows in which the printed ΔG and K_d cannot both be read as describing 1:1 binding at the standard state 1 mol/L. The rows show the printed cells of the PubMed Central text; energies are in kcal/mol. The bounds on K_d and T are premises chosen by us. No row has been compared with the version of record, and the source articles, listed as sources of data, were not read in full. We do not claim that the measurements, the fitted constants or the conclusions of these articles are in error, nor, except in the second row, which printed number is off. Explanations not excluded are another binding model or standard state, a constant from another method, a different unit, and a change of characters in the PubMed Central text. In the second row the source also prints ΔH = −38.9 and −TΔS = 28.1; their sum, −10.8, equals the value expected from K_d, whereas their difference, −67.0, equals the printed ΔG; this is consistent with a sign error in deriving ΔG. [TO DO: the authors have not yet been contacted; before submission, compare the rows with the version of record, read the articles, contact the corresponding authors, and state how the five rows were chosen]

| Source of the row | Printed K_d | Printed ΔG | ΔG from K_d | Premises of the theorem | Bound on ΔG |
|---|---|---|---|---|---|
| [doi:10.1093/nar/gkaf476](https://doi.org/10.1093/nar/gkaf476) (not read in full), first row | 0.48 ± 0.04 μM | −19.8 (20 °C) | −8.5 | K_d ≥ 0.1 μM, T ≤ 373.15 K | not below −12.61 |
| [doi:10.3390/bios15010016](https://doi.org/10.3390/bios15010016) (not read in full), set 1 (the source fits a sequential binding model) | 12.2 nM | −67 (25 °C) | −10.8 | K_d ≥ 1 nM, T ≤ 373.15 K | not below about −15.57 |
| [doi:10.1038/nature16481](https://doi.org/10.1038/nature16481) (not read in full), first row | 22.1 ± 4.5 μM | −16.5 (25 °C) | −6.4 | K_d ≥ 10 μM, T ≤ 373.15 K | not below −8.90 |
| [doi:10.1126/sciadv.aau6044](https://doi.org/10.1126/sciadv.aau6044) (not read in full), second row | 20.8 ± 2.4 nM | −8.4 ± 0.1 (25 °C) | −10.5 | K_d ≤ 50 nM, T ≥ 273.15 K | not above −8.68 |
| [doi:10.1093/nar/gkw1215](https://doi.org/10.1093/nar/gkw1215) (not read in full), row H2A–H2B:NRP1 | 0.1 μM (± 20 %) | −7.1 ± 0.1 (25 °C) | −9.5 | K_d ≤ 0.15 μM, T ≥ 273.15 K | not above −8.14 |

[TO DO: Figure 3, the loop of cycle 199 with its four reactions and their printed constants, and the number of refused cycles as a function of f]

## 4. Discussion

### 4.1 What the rates mean and what they do not

The rates describe the print, not the experiments. In this corpus between 3 and 4 % of the calculated masses and elemental analyses are not those of the formula beside them, as transcribed. Because one article prints many such values, findings occur in 21.5 % and 25.5 % of the articles examined. These shares grow with the number of statements per article, and one false finding is enough to count an article; until validation they must not be read as shares of articles with an error. Where a found value agrees with the printed calculation, the simplest account is that the calculation used the intended formula and that the string in the text differs from it through conversion, typesetting, omission or typing. The print alone does not show whether such a difference bears on the identity of the compound. It does affect readers and programs that take the formula from the text.

The rates do not measure misidentified compounds or research misconduct. Because the articles were not sampled at random, they are not estimates for chemistry as a whole and allow no comparison between open-access and subscription journals. How many findings are false and how many errors are missed is not yet known. [TO DO: validation, precision and recall] [TO DO: distribution of findings per article]

### 4.2 Comparison with the earlier audit of accurate masses

Our rate of 3.07 % cannot be set directly beside the rates of 30 %, 28 %, 9 % and 10 % reported by [Christmann 2024](https://doi.org/10.1021/acs.orglett.4c03458). He measured agreement with one prescribed format, whereas we accept each convention that he counts as a deviation. Our rate is therefore a function of the set of readings. A value that contradicts its own ion label but matches another reading passes. He examined the Supporting Information of one journal, whereas we examined the main text of open-access articles from many.

One difference is not explained by these choices. Average molar masses are about fourteen times as frequent in our corpus (218 of 39,008 statements, 0.56 %) as in his (42 of 101,883 measurements, 0.04 %). The 41 statements from work at low mass resolution explain only a small part of this. The mix of journals may differ, or the program may assign to this class statements that belong elsewhere. We cannot decide between these explanations with the present data. [TO DO: validation of the 218 average-mass statements]

### 4.3 Elemental analyses for which the nearby-formula test found no candidate

For 375 findings none of the tested candidates reproduces all printed percentages; in 288 of these the found values agree with the printed calculation. The test covers only small changes, so ordinary causes can lead to this result:

- the formula differs from the intended one by more than the test covers, for example by a larger fragment, several solvents or another counter-ion;
- characters were lost or changed in a way that our readings do not cover;
- a single percentage is misprinted while the others fit the formula, as in the last elemental analysis of table 5 (in 212 of all 649 findings only one element differs);
- the calculated values were computed for an earlier version of the formula, or the formula string was carried over from a neighbouring entry.

The audit compares printed characters only: the printed calculated values with those computed from the formula as we read it. It cannot tell these causes apart and has no bearing on the measurements. Agreement between found and calculated values is what a correct analysis of the intended compound gives. [TO DO: use the molar mass, where it is printed in brackets, to identify the intended formula]

### 4.4 Binding tables

The findings in binding tables are of different kinds and should not be added together. In 19 of the 118 rows that fail the constant check, the numbers agree and only the unit label does not.

The two identities also test different things. A row can satisfy closure and still disagree with its constant. In another row the constant, the enthalpy and the entropy term can agree with each other while the printed ΔG differs, as in the 14 rows of section 3.3. A table that prints K_d, ΔH and one correctly labelled entropy term gives ΔG by two routes, and comparing the two routes would reveal both kinds of discrepancy.

### 4.5 Cycles and the negative result

Eleven of 26 matched cycles cannot hold if each constant lies within its matched records widened by a factor 1.5. Only four of them are refused at factors well above the factor of about 2 that the pH window alone allows. It would be wrong to conclude that eleven or more records are in error. An apparent equilibrium constant depends on pH, on ionic strength and on pMg. The matching windows leave some freedom in pH and temperature, and ionic strength and pMg are mostly missing from the records. Two correct constants measured under different conditions may therefore fail to close a cycle. We have not estimated how large these effects are for the cycles of table 7. The refusal shows that the records cannot all be used together, as printed, as values for one condition. The factor 1.5 has no special standing, which is why table 7 gives the factor up to which each cycle is refused. [TO DO: repeat the count with K′ corrected to a common pH, or with the pH window added to the tolerance]

The comparison with the re-curation gives no support for using failed cycles or disagreement between laboratories to choose records for correction. The lists were small, so a moderate effect is not excluded. The re-curation was not designed to test our checks, and its changes may concern other matters than the value of a constant.

### 4.6 What machine checking adds, and what it does not

Every finding in this article was first made by ordinary arithmetic, and a short script would report the same rows and cycles. The benefit of the kernel is that a refusal must be stated together with its premises (the bounds, the standard state, the range of temperature) and covers all values within the bounds. The theorem states its bounds explicitly, so that a reader can see each tolerance; it adds no numerical result to the arithmetic.

The kernel does not make the reading of an article more reliable. If a number was misread, the theorem is true of the wrong number. Nor does it justify the premises: whether a factor 1.5 is reasonable, or whether one site per constant is the right model, is a question about the experiment. The step from the publisher's page to the transcribed numbers remains to be closed by comparison. [TO DO: validation]

### 4.7 Recommendations

If the findings are confirmed, most inconsistencies of these kinds could be caught by simple checks.

*Authors* can compute the calculated mass and percentages from the formula as it appears in the final manuscript. For a mass they can print the formula of the ion that was measured, with its charge. For an elemental analysis they can write every solvate and counter-ion into the formula. In binding tables they can compute ΔG from the printed K_d and the stated temperature, compare it with ΔH − TΔS, and state the temperature, the units and the sign of the entropy column. For equilibrium constants they can report pH, ionic strength and free magnesium.

*Journals* can run such checks at submission and again after typesetting, because a formula string can change between the accepted manuscript and the published text. The checks made for thermophysical data ([Chirico et al. 2013](https://doi.org/10.1021/je400569s)) (not read in full) and for crystal structures ([Spek 2003](https://doi.org/10.1107/S0021889802022112)) (not read in full) are precedents. A program also raises false alarms, so a flag should lead to a question to the authors and not to a verdict.

*Curators of databases* can record missing conditions explicitly and publish the tolerance at which each cycle closes.

## 5. Limitations

**Sampling.** The articles are open access, were found by search phrases, and are the first hits of each search. The rates describe this corpus and no larger population.

**Main text only.** Supporting Information was not read, although much characterisation data is published there. Extraction at scale appears feasible; a database of 3.3 million NMR spectra is an example ([Wang et al. 2025](https://doi.org/10.1038/s41597-025-06245-5)) (not read in full).

**Version of the text.** The audited texts are the rendering of PubMed Central. A changed character may have arisen in the conversion and not in the article. No statement has been compared with the publisher's version. [TO DO: validation]

**Two readings of one text.** An error of interpretation, for example in an unusual formula or in the scale factor of a column heading, passes both readings. The rules for selenium, decimal subscripts, exponents with spaces and the further readings (sections 2.2–2.4) were added after findings had been inspected, and other strings may still be misinterpreted.

**Spot check of the arithmetic.** Before the last exclusions, a separate AI checker recomputed random samples with its own code, from the extracted sentences and cells. It confirmed the disagreement for 58 of 60 accurate-mass findings; one other was a legitimate average mass of a cluster with 60 boron atoms, and one was unclear. It confirmed 56 of 60 elemental analyses; three of the others had look-alike characters and one a repeated element symbol. It confirmed all 76 binding rows that differ from their constant by more than 2 kcal/mol. The checker then searched the full tables for faults of the kinds it had met and found 61 accurate-mass and 23 elemental-analysis findings. The rules made in response removed 71 and 22, which are no longer counted. In two binding rows our stored value lost the sign of a positive ΔG, and two others were computed at 308 K where a note to the table gives 338 K; no verdict changes [TO DO: correct the deposited table]. Earlier, the AI assistant had looked at 14 accurate-mass statements, 18 elemental analyses and 5 binding tables in the PubMed Central text. These checks concern the arithmetic within the audited text. They are not a validation against the version of record, and no human has repeated them.

**Curation of tables.** The decision that a caveat may explain a row is a judgement of the AI assistant. The 156 rows set aside are listed separately, so that others can decide differently.

**Missed cases.** Statements in unusual formats, values whose difference lies between the two tolerance limits, formulas with isotope labels and tables with irregular headers were not judged. A misprint that happens to agree with one of the accepted readings is not detected.

**Prior art.** Our statements that no published count was found rest on two literature searches and, in part, on works that we have not read in full. The searches did not cover, among others, error studies of chemical databases, the curation of binding databases, the Active Thermochemical Tables, alert rates of crystallographic checks, quality tests of metabolic models, content analyses of published corrections in chemistry, and comparisons of PubMed Central texts with publishers' versions.

## 6. Conclusion

Four kinds of derived numbers were tested against the numbers printed beside them, by identities that need no new experiment. Between 3 and 4 % of the calculated masses and elemental analyses in this corpus are not those of the formula as transcribed, and the found values suggest that the formula string, rather than the measurement, is the more usual source of the disagreement. A smaller number of binding-table rows fail the thermodynamic identities that join their columns, and 11 of 26 matched cycles of equilibrium constants cannot hold within a factor 1.5, four of them not within a factor 3; unrecorded conditions may explain some of these. For the eleven cycles and five table rows the inconsistency, under explicit premises, is machine-checked. Whether the transcribed numbers are those of the version of record is not yet known. The checks use only arithmetic and can be run before publication.

## Ethics

This study used published texts and a public database. It involved no human participants and no animals. It does make statements about the published work of identifiable authors (tables 7 and 10). [TO DO: ethics opinion, obtained before any author is contacted; procedure for notice, reply and later correction; compliance with the text-mining terms of Europe PMC and PubMed Central and with article licences]

## Data accessibility

The Lean library, including the five rows of table 10, and the folder of this article are public in the GitHub repository `BogdanDidenko/biocore-lean` ([https://github.com/BogdanDidenko/biocore-lean](https://github.com/BogdanDidenko/biocore-lean)). The audit scripts (parsers and checks) are not yet in the repository [TO DO: deposit them with the data, the excluded items and the prompts and outputs of the language models]. Everything will be deposited, with the text snapshots as far as their licences permit, at Zenodo [TO DO: Zenodo DOI]. The equilibrium constants are available at Zenodo in the original release ([doi:10.5281/zenodo.5495826](https://doi.org/10.5281/zenodo.5495826)) and the re-curated release ([doi:10.5281/zenodo.25105599](https://doi.org/10.5281/zenodo.25105599)). Lists of findings by article will be available to editors and referees, and will be made public only after comparison with the version of record. Until then a reader cannot check individual findings other than those in tables 5, 7 and 10. [TO DO: author to confirm this release policy and to agree it with the editor]

## Declaration of AI use

Claude (Anthropic) was used to write and run the code for extraction and checking, to assess the caveats of binding tables, to make the spot check described in section 5, to write the Lean proofs (all of them checked by the Lean kernel), to search the literature and to draft the text of this article. Claude Sonnet 5.6 performed the second reading (section 2.5), and Claude Haiku was used for downloads. The human author directed the work and has not yet reviewed individual findings. [TO DO: final wording after the author's review, with model identifiers and dates, what the author verified personally (findings, references, and that each theorem says what the text says), and a true statement of responsibility for the content]

## Authors' contributions

[TO DO: contributions by CRediT role]

## Conflict of interest declaration

[TO DO: declaration of competing interests]

## Funding

[TO DO: funding statement]

## Acknowledgements

[TO DO: acknowledgements]

## References

Adams SE, Goodman JM, Kidd RJ, McNaught AD, Murray-Rust P, Norton FR, Townsend JA, Waudby CA. 2004 Experimental data checker: better information for organic chemists. *Organic & Biomolecular Chemistry* **2**, 3067. (doi:10.1039/B411699M)

Anaya J. 2016 The GRIMMER test: a method for testing the validity of reported measures of variability. Preprint. (doi:10.7287/peerj.preprints.2400v1)

arXiv:2509.01130. Preprint on reactors in Lean. [TO DO: authors and title]

arXiv:2605.16169. Preprint on LeanBET. [TO DO: authors and title]

arXiv:2612.24774. Preprint on ChemLean. [TO DO: authors and title]

Baranauskienė L, Petrikaitė V, Matulienė J, Matulis D. 2009 Titration calorimetry standards and the precision of isothermal titration calorimetry data. *International Journal of Molecular Sciences* **10**, 2752–2762. (doi:10.3390/ijms10062752)

Beber ME, Gollub MG, Mozaffari D, Shebek KM, Flamholz AI, Milo R, Noor E. 2021 eQuilibrator 3.0: a database solution for thermodynamic constant estimation. *Nucleic Acids Research* **50**, D603–D609. (doi:10.1093/nar/gkab1106)

Bik EM, Casadevall A, Fang FC. 2016 The prevalence of inappropriate image duplication in biomedical research publications. *mBio* **7**, e00809-16. (doi:10.1128/mBio.00809-16)

Bik EM, Fang FC, Kullas AL, Davis RJ, Casadevall A. 2018 Analysis and correction of inappropriate image duplication: the *Molecular and Cellular Biology* experience. *Molecular and Cellular Biology* **38**, e00309-18. (doi:10.1128/MCB.00309-18)

Bobbin MP, Sharlin S, Feyzishendi P, Dang AH, Wraback CM, Josephson TR. 2024 Formalizing chemical physics using the Lean theorem prover. *Digital Discovery* **3**, 264–280. (doi:10.1039/D3DD00077J)

Brown NJL, Heathers JAJ. 2016 The GRIM test. *Social Psychological and Personality Science* **8**, 363–369. (doi:10.1177/1948550616673876)

Byrne JA, Park Y, West RA, Capes-Davis A, Favier B, Cabanac G, Labbé C. 2021 The thin ret(raction) line: biomedical journal responses to incorrect non-targeting nucleotide sequence reagents in human gene knockdown publications. *Scientometrics* **126**, 3513–3534. (doi:10.1007/s11192-021-03871-9)

Chirico RD *et al.* 2013 Improvement of quality in publication of experimental thermophysical property data: challenges, assessment tools, global implementation, and online support. *Journal of Chemical & Engineering Data* **58**, 2699–2716. (doi:10.1021/je400569s)

Chodera JD, Mobley DL. 2013 Entropy-enthalpy compensation: role and ramifications in biomolecular ligand recognition and design. *Annual Review of Biophysics* **42**, 121–142. (doi:10.1146/annurev-biophys-083012-130318)

Christmann M. 2024 What I learned from analyzing accurate mass data of 3000 Supporting Information files. *Organic Letters* **27**, 4–7. (doi:10.1021/acs.orglett.4c03458)

Du B, Zhang Z, Grubner S, Yurkovich JT, Palsson BO, Zielinski DC. 2018 Temperature-dependent estimation of Gibbs energies using an updated group-contribution method. *Biophysical Journal*. (doi:10.1016/j.bpj.2018.04.030) [TO DO: volume and pages; confirm the last three authors, taken from the record of the preprint]

Fritzemeier CJ, Hartleb D, Szappanos B, Papp B, Lercher MJ. 2017 Erroneous energy-generating cycles in published genome scale metabolic networks: identification and removal. *PLOS Computational Biology* **13**, e1005494. (doi:10.1371/journal.pcbi.1005494)

Gabbaï FP, Chirik PJ, Fogg DE, Meyer K, Mindiola DJ, Schafer LL, You S-L. 2016 An editorial about elemental analysis. *Organometallics* **35**, 3255–3256. (doi:10.1021/acs.organomet.6b00720)

Gans JD, Miller JE, Sokullu E, Velappan N, Jha RK. 2025 The impact of curation errors in the PDBBind Database on machine learning predictions of protein–protein binding affinity. *Database* **2025**, baaf061. (doi:10.1093/database/baaf061)

Gevorgyan A, Poolman MG, Fell DA. 2008 Detection of stoichiometric inconsistencies in biomolecular models. *Bioinformatics* **24**, 2245–2251. (doi:10.1093/bioinformatics/btn425)

Goldberg RN, Tewari YB, Bhat TN. 2004 Thermodynamics of enzyme-catalyzed reactions—a database for quantitative biochemistry. *Bioinformatics* **20**, 2874–2877. (doi:10.1093/bioinformatics/bth314)

Goldberg RN, Tewari YB, Bhat TN. 2007 Thermodynamics of enzyme-catalyzed reactions: part 7—2007 update. *Journal of Physical and Chemical Reference Data* **36**, 1347–1397. (doi:10.1063/1.2789450)

Hayton TW, Humphrey SM, Cossairt BM, Brutchey RL. 2023 We need to talk about new materials characterization. *Inorganic Chemistry* **62**, 13165–13167. (doi:10.1021/acs.inorgchem.3c02524)

Heathers JA, Anaya J, van der Zee T, Brown NJL. 2018 Recovering data from summary statistics: Sample Parameter Reconstruction via Iterative TEchniques (SPRITE). Preprint. (doi:10.7287/peerj.preprints.26968v1)

Jenkinson G, Goutsias J. 2011 Thermodynamically consistent model calibration in chemical kinetics. *BMC Systems Biology* **5**, 64. (doi:10.1186/1752-0509-5-64)

Kandioller W, Theiner J, Keppler BK, Kowol CR. 2022 Elemental analysis: an important purity control but prone to manipulations. *Inorganic Chemistry Frontiers* **9**, 412–416. (doi:10.1039/D1QI01379C)

Katsnelson A. 2022 Chemists debate the value of elemental analysis. *ACS Central Science* **8**, 1569–1572. (doi:10.1021/acscentsci.2c01438)

Kuveke REH, Barwise L, van Ingen Y, Vashisth K, Roberts N, Chitnis SS, Dutton JL, Martin CD, Melen RL. 2022 An international study evaluating elemental analysis. *ACS Central Science* **8**, 855–863. (doi:10.1021/acscentsci.2c00325)

Labbé C, Grima N, Gautier T, Favier B, Byrne JA. 2019 Semi-automated fact-checking of nucleotide sequence reagents in biomedical research publications: the Seek & Blastn tool. *PLOS ONE* **14**, e0213266. (doi:10.1371/journal.pone.0213266)

Manoj *et al.* 2026 Preprint, arXiv:2610.34642. [TO DO: full author list and title]

Noor E, Haraldsdóttir HS, Milo R, Fleming RMT. 2013 Consistent estimation of Gibbs energy using component contributions. *PLoS Computational Biology* **9**, e1003098. (doi:10.1371/journal.pcbi.1003098)

Nuijten MB, Hartgerink CHJ, van Assen MALM, Epskamp S, Wicherts JM. 2015 The prevalence of statistical reporting errors in psychology (1985–2013). *Behavior Research Methods* **48**, 1205–1226. (doi:10.3758/s13428-015-0664-2)

Olsson TSG, Williams MA, Pitt WR, Ladbury JE. 2008 The thermodynamics of protein–ligand interaction and solvation: insights for ligand design. *Journal of Molecular Biology* **384**, 1002–1017. (doi:10.1016/j.jmb.2008.09.073)

Park Y, West RA, Pathmendra P, Favier B, Stoeger T, Capes-Davis A, Cabanac G, Labbé C, Byrne JA. 2022 Identification of human gene research articles with wrongly identified nucleotide sequences. *Life Science Alliance* **5**, e202101203. (doi:10.26508/lsa.202101203)

Proctor S, Lovera S, Tomich A, Lavallo V. 2022 Searching for the truth: elemental analysis–a powerful but often poorly executed technique. *ACS Central Science* **8**, 874–876. (doi:10.1021/acscentsci.2c00761)

Robien W. 2021 The advantage of automatic peer-reviewing of ¹³C-NMR reference data using the CSEARCH-protocol. *Molecules* **26**, 3413. (doi:10.3390/molecules26113413)

Simons, Washburn. 2026 Preprint, arXiv:2607.02784. [TO DO: initials and title]

Spek AL. 2003 Single-crystal structure validation with the program *PLATON*. *Journal of Applied Crystallography* **36**, 7–13. (doi:10.1107/S0021889802022112)

TECRDB, original release used here. Zenodo. (doi:10.5281/zenodo.5495826) [TO DO: creators, year and title]

TECRDB, re-curated release. Zenodo. (doi:10.5281/zenodo.25105599) [TO DO: creators, year and title]

Tellinghuisen J, Chodera JD. 2011 Systematic errors in isothermal titration calorimetry: concentrations and baselines. *Analytical Biochemistry* **414**, 297–299. (doi:10.1016/j.ab.2011.03.024)

Velazquez-Campoy A *et al.* 2021 A multi-laboratory benchmark study of isothermal titration calorimetry (ITC) using Ca²⁺ and Mg²⁺ binding to EDTA. *European Biophysics Journal* **50**, 429–451. (doi:10.1007/s00249-021-01523-7)

Wang J-J *et al.* 2025 NMRexp: a database of 3.3 million experimental NMR spectra. *Scientific Data* **12**, 1954. (doi:10.1038/s41597-025-06245-5)
