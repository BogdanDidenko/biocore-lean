# BioCore: a Lean library that turns published biochemical data into checkable impossibility statements

[TO DO: author to choose the final title; alternative: "Kernel-checked refusals of published biochemical data from conservation, direction and state functions"]

**Authors.** Bogdan Didenko [TO DO: author: co-authors, affiliation, e-mail, ORCID]

## Abstract

Derived statements in biochemistry, such as the flux directions that a metabolic model permits or a table of equilibrium constants, are constrained by three elementary laws: conservation of atoms and charge, the direction of reactions down the Gibbs energy, and the existence of state functions. BioCore is a library for the proof assistant Lean 4 that states these laws as definitions and proves general theorems about them. A published object becomes a small statement with exact numbers and declared premises, checked by the Lean kernel for all values of the unknowns. Four published metabolic model files permit cycles that make ATP with nothing taken up; no chemical potentials for which ATP hydrolysis is not uphill allow these cycles. Eleven cycles of enzyme equilibrium constants cannot hold if each constant lies within a factor 1.5 of its records; by arithmetic, four still fail at a factor 3. In five binding-table rows the printed Gibbs energy cannot follow from the printed constant. Inconsistencies of these kinds were known and need only arithmetic to detect. The proofs add explicit premises and validity for all values of the unknowns, but do not explain why a file or table is as it is.

**Keywords:** proof assistant; thermodynamic consistency; metabolic models; equilibrium constants; conservation laws; data quality

## 1. Introduction

Many statements in the biochemical literature are derived and not measured. A genome-scale metabolic model permits some directions of flux and forbids others. A collection of equilibrium constants implies the constants of all combined reactions. A table of binding data prints a Gibbs energy beside the constant from which it follows. Such statements can be tested without repeating an experiment, because elementary laws constrain them. If a set of statements breaks a law, at least one of them, or one of the assumptions made in reading them, does not hold.

### 1.1 Existing checks

Checks of this kind exist, but they are numerical and scattered over separate fields.

For metabolic models, the best known defect of this kind is the *energy-generating cycle*: a set of reactions that charges an energy carrier such as ATP while nothing is taken up. Fritzemeier *et al.* [1] started from 350 published networks in three databases and searched for such cycles for 14 energy metabolites and for the proton gradient. They found them in 68 % of the tested models, but in only 3 of 79 models of the BiGG database, and they proposed a method of removal. The test suite MEMOTE also checks models for these cycles [2]. Energy-generating cycles in models are thus a known phenomenon, and we do not claim their discovery. A related rule, the *loop law*, states that no net flux can run around a closed cycle of internal reactions [3,4]. Other programs detect sets of reactions that cannot conserve mass [5].

For thermodynamic data, the corresponding rule is that the equilibrium constants around a cycle must multiply to one. In kinetics it is known as the Wegscheider conditions, and it has been applied to a published kinetic model [6]. Estimates of Gibbs energies for biochemical reactions are made consistent by fitting [7,8]. A fit gives consistent estimates from inconsistent records; it is not designed to list the cycles that cannot hold. For calorimetric binding data, the curators of one database tested the identity between Gibbs energy, enthalpy and entropy entry by entry [9]. For calculated accurate masses, a large audit of Supporting Information files exists [10].

These checks share a logical form. Exact or bounded data are combined with a law, and the result is that no values of the unknown quantities satisfy both. The premises of such a result (tolerances, standard states, boundaries of the system, assumed directions) are often settings of a program and are not part of the reported statement.

### 1.2 What a proof assistant can add

A proof assistant is a program in which a mathematical statement and its proof are written in a formal language. A small part of it, the *kernel*, accepts a proof only if every step follows from the axioms. The statement must name all its premises, and it says exactly for which values it holds.

Published work with the proof assistant Lean in chemistry that we found concerns theory or software: derivations in chemical physics [11] and preprints on adsorption analysis, reactors and general chemistry [12–14]. Physical identities have been used, without formal proof, to find errors in materials data mined from the literature [15]. We found no published use of a proof assistant to refute numbers printed in the literature. Our searches had limits, which section 6 describes, and they were not aimed at metabolic model files.

A proof assistant does not make data more reliable. If a number was read wrongly, the theorem is true of the wrong number. It also cannot say whether a premise is reasonable, or which of several conflicting numbers is wrong.

### 1.3 Contributions

1. We describe BioCore, a Lean 4 library that states three laws (conservation, direction and state functions) as definitions and proves general theorems about them, with "if and only if" where possible (section 2).
2. We describe a route from a published file or table to a small kernel-checked statement, and say what must be trusted at each step (section 3).
3. We show the approach on published objects at three levels, by the number of laws needed: four metabolic model files, eleven cycles of enzyme equilibrium constants and five rows of binding tables (section 4).
4. We say what the proofs add to ordinary arithmetic and what they do not (section 5).

The physics and most of the mathematics are known. The contribution is the form of the statements: exact, with explicit premises, valid for every value of the unknowns, and checked by the kernel. The examples show that the approach works. They are not a survey, and they permit no conclusion about how frequent such inconsistencies are.

## 2. The library

### 2.1 Three laws

Three laws enter the library, and we use short names for them.

**Law C (conservation).** A chemical step changes the amounts of the species by a vector that leaves the total of every chemical element, and the total electric charge, unchanged. No list of allowed reactions is involved, so the steps may be reactions that nobody has described.

**Law S (direction).** At fixed temperature and pressure, a reaction with a nonzero net rate runs in the direction in which its Gibbs energy falls. The Gibbs energy of a reaction is computed from the chemical potentials of its species. These potentials are treated as unknown real numbers, or as known within declared bounds.

**Law E (state functions).** Enthalpy and Gibbs energy are functions of state. Declared values for reactions, such as reaction enthalpies or logarithms of equilibrium constants, must therefore be differences of values that belong to the species.

The laws are not added to Lean as axioms. Each is a definition of an admissible step, an admissible pattern of rates or admissible data. A theorem then speaks about everything that satisfies the definition.

### 2.2 The main theorems

Some terms are needed. A *cycle* is a combination of reactions that leaves every amount unchanged. A *pattern of rates* is one real number per reaction, positive if the reaction runs forwards, negative if it runs backwards and zero if it does not run. A *certificate* is a short list of numbers from which an impossibility follows by addition and multiplication. A *witness* is a set of values that shows a possibility. We say that data or a pattern are *refused* when it is proved that no values of the unknowns, under the stated premises, agree with them. The word applies to numbers and premises, never to an article or its authors.

Table 1 lists the main theorems. For several of them the condition is exact: the data are refused if and only if a certificate exists. In these cases the search for a certificate cannot miss an inconsistency of the stated type, provided that the search itself is complete.

**Table 1.** Main theorems of the library in plain words. All express known physics or known mathematics.

| Law | Statement | Lean name |
|---|---|---|
| C | A state can be reached from another by some chain of conserving steps if and only if the totals of all conserved quantities agree. Steps are any balanced changes, and amounts are not required to stay non-negative. | `reflTransGen_chemStep_iff` |
| C | If a total differs, the state cannot be reached in any system whose steps all conserve; adding unknown reactions of this kind does not change the verdict. | `IsAdmissible.not_reflTransGen` |
| C | For a given list of reactions with non-negative extents, a net change is impossible if and only if there is a weighting of the species that no listed reaction increases and that the net change increases (Farkas' lemma). | `not_exists_flux_iff_exists_certificate` |
| C | Rates known within intervals are incompatible with linear balances known within intervals if and only if a certificate exists. | `not_exists_within_iff_certificate` |
| S | **Loop characterisation.** A pattern of rates is admissible for no chemical potentials if and only if it contains a loop, that is, a nonzero cycle in which each participating reaction runs in the direction given by the pattern. | `excluded_iff_containsLoop` |
| S | **Certificates with bounds.** If each potential is known within an interval, a pattern is admissible for no potentials within the intervals if and only if a certificate exists. | `excludedWithin_iff_certificate` |
| S | The same for given standard potentials and temperature, when each activity is known within an interval of positive numbers. | `excludedWithinActivities_iff_certificate` |
| S, potentials as state functions | **Net conversion.** If the rates are admissible and not all zero, the net conversion of the whole network has a negative Gibbs energy. | `dotProduct_net_neg` |
| S, potentials as state functions | **Yield ceiling.** If a running network turns over one unit of a driving conversion together with *y* units of an uphill conversion, then *y* is smaller than the Gibbs energy lost by the first divided by that gained by the second. | `yield_lt` |
| C, S | If each potential is known within an interval, a given nonzero net change is performed by some network of conserving reactions if and only if the change itself conserves and the smallest value of its Gibbs energy within the intervals is negative. | `exists_network_iff` |
| E | **Cycle criterion.** Values declared for reactions come from values of the species if and only if every cycle sums them to zero. | `fromSpeciesValues_iff_cycles` |
| E | The same for the logarithms of equilibrium constants (Wegscheider conditions). | `equilibriumConstants_consistent_iff` |
| E | **Cycle criterion with bounds.** If each reaction value is known only within an interval, no species values fit all intervals if and only if some cycle contradicts the bounds. | `excludedWithin_iff_cycle` |
| C, S, E | If there is a composition at which every reaction of a cycle would run downhill, for all reaction energies within their bounds, then no species values give reaction energies within the bounds. | `not_fromSpeciesValuesWithin_of_spontaneous_loop` |
| S, *G* a state function | **Closed system.** If the amounts change only by the reactions, the potentials are the partial derivatives of a Gibbs energy *G* of the amounts, law S holds at every later time and *G* is continuous at the start, then *G* never increases. | `ClosedSystem.gibbs_antitoneOn` |
| S, *G* a state function | Under the same assumptions, if the amounts at two times are equal, no reaction ran in between. Exact return is excluded; damped oscillation is not. | `ClosedSystem.no_return` |
| Equilibrium relation Δ*G* = *RT* ln *K* | If *K* is at least a stated bound and *T* at most a stated maximum, a printed Δ*G* below a computed limit equals *RT* ln *K* for no such *K* and *T*. | `no_temperature_of_too_negative` |
| Equilibrium relation Δ*G* = *RT* ln *K* | The mirror statement for a printed Δ*G* that is too high, with an upper bound on *K* and a minimum *T*. | `no_temperature_of_too_small` |

The library also contains theorems on partial observation of products, whole-number extents, open systems at a steady state, isotope labels and the masses of declared compositions. The loop characterisation and Farkas' lemma rest on proofs imported from the public library atlas-lean [16]. BioCore connects them to the definitions above and derives the versions with bounds. Another Lean development proves Farkas' lemma and duality of linear programming in greater generality [17].

### 2.3 Design rules

**No external data in the core.** The core contains no formula of a real molecule, no mass table, no list of reactions and no measured constant. Data enter only in separate modules. An automatic check stops the build if a core module uses such a module.

**Declared premises.** Each application states its premises in the theorem itself or in the definitions of the bounds that it uses. Tolerances and ranges are chosen by us and are described as ours.

**Exact numbers.** Data enter the statements as integers or fractions. Where a bound has to be rounded, it is rounded outwards, so that rounding can only make a refusal harder.

**Standard axioms only.** The proofs may use only the three standard axioms of Lean. A second automatic check stops the build if any theorem within its scope depends on another axiom or has an unfinished proof. [TO DO: add the file with the model cycles of section 4.1 to the scope of this check; at present it is compiled with the library but is not listed there]

**No rate laws.** Where rates appear, only their signs are constrained. No statement depends on a kinetic model.

### 2.4 Size and build

BioCore is written for Lean 4.36.0 and the mathematical library Mathlib v4.36.0 [18]. The core has 32 modules and 160 named theorems. The repository also contains a separate collection of statements on data copied from public databases, among them 18,601 reactions of the Rhea database (18,595 balanced and 6 not), and a set of tests. One command builds everything and runs the checks. After the dependencies have been compiled, a clean build takes about 80 s on 16 processor cores. [TO DO: re-measure size and build time at the released commit; these figures were recorded before the model cycles were added] [TO DO: commit identifier]

## 3. From a published object to a theorem

### 3.1 The route

The route has four steps (figure 1).

1. **Reader.** A program reads the published file or the transcribed table and extracts the numbers needed: stoichiometric coefficients, flux bounds, formulas and charges, or printed constants.
2. **Search.** Ordinary software looks for a certificate, for example a cycle, and expresses it in exact fractions. The search is not trusted; a wrong certificate would be rejected later.
3. **Generation.** The data and the certificate are written into a Lean file. For the larger examples a program writes this file.
4. **Kernel.** Lean checks that the certificate proves the statement.

Before generation, the arithmetic is also checked outside Lean in exact fractions. The final theorem is short. It contains the data, the premises and the conclusion that no values of the unknowns satisfy both.

[TO DO: Figure 1, the route from file to theorem, with the trusted parts marked]

### 3.2 What has to be trusted

The kernel guarantees that the conclusion follows from the premises. Three things remain outside its reach.

**The reader.** The kernel cannot know whether the numbers in the Lean file are those of the published object. For metabolic models written in the exchange format SBML, we compared our reader with the established library libSBML [19]. Stoichiometry and bounds were identical for every reaction of the two diatom files of section 4.1 (4,456 and 2,156 reactions), of an SBML version of RECON1 and of four other files. The BiGG files used for RECON1 and iJN746 are in another format (JSON), to which this comparison does not apply directly. For iJN746, the reactions of the cycle were compared with the authors' own tables instead. [TO DO: compare the JSON files of RECON1 and iJN746 with their SBML counterparts reaction by reaction]

**The premises.** Whether a factor 1.5 is a reasonable tolerance, or whether ATP hydrolysis is not uphill, is a question about biochemistry. The theorem shows the premise; the reader of the article judges it.

**The statement.** A formal statement must say what the text says that it says. For this reason the definitions behind the examples are few, and the statements are described in words in the source files.

The SHA-256 hash (a digital fingerprint) of each model file is recorded, so that a reader can confirm that the same file is meant.

## 4. Examples

Table 2 gives an overview. We order the examples by the number of laws that the argument needs. All examples say what a file permits or what a table prints. None says what the authors computed or intended.

**Table 2.** The examples and their Lean sources. All files are in the folder `BioCoreTest`.

| Level | Published object | Statement refused | Declared premises | Lean file and theorem |
|---|---|---|---|---|
| Three laws (C, S, E) | RECON1, BiGG file | the rates of a cycle of 5 reactions | ATP hydrolysis in the cytosol is not uphill | `ModelEnergyCycles.lean`, `Recon1.refused` |
| | iLB1027_lipid, authors' file | the rates of a cycle of 13 reactions | the same | `ILB1027_lipid.refused` |
| | iLB1025, authors' file | the rates of a cycle of 13 reactions | the same | `ILB1025.refused` |
| | iJN746, BiGG file | the rates of a cycle of 4 reactions | the same | `IJN746.refused` |
| Two laws (C, E) | 11 cycles of equilibrium constants from TECRDB | the constants of each cycle, taken together | each constant within a factor 1.5 of its matched records; one common condition | `TecrdbLoops.lean`, `Cycle119.refused` and ten others; `TecrdbCycles.lean`, `refused` |
| One relation (Δ*G* = *RT* ln *K*) | 5 rows of binding tables | the printed Δ*G* together with the printed *K*<sub>d</sub> | standard state 1 mol/L; 1:1 binding; bounds on *K*<sub>d</sub> and *T* (table 7) | `BindingTables.lean`, `brca2_kif2c`, `cystine_gold_set1`, `e6ap_row1`, `gm_pp1_row2`, `h2a_h2b_nrp1` |

### 4.1 Three laws: metabolic model files that permit ATP from nothing

#### 4.1.1 The test

A genome-scale metabolic model lists reactions with their stoichiometry and gives each a lower and an upper bound on its flux. A negative lower bound permits the reaction to run backwards. We closed every exchange, demand and sink reaction, so that nothing can enter or leave, and asked whether the remaining bounds still permit a combination of internal reactions whose only net effect is

ADP + phosphate + H⁺ → ATP + H₂O

in the cytosol. This is the question of Fritzemeier *et al.* [1], restricted to ATP.

For each cycle found, the Lean file holds three statements:

- *Conservation, reaction by reaction (law C).* Each reaction of the cycle conserves every element and the charge, with the formulas and charges of the source.
- *Net effect (law C).* At the stated rates the cycle changes nothing except that it makes ATP and water from ADP, phosphate and H⁺. The rates are integers, and their signs are allowed by the bounds of the file.
- *Refusal (laws S and E).* For every assignment of chemical potentials to the species for which ATP hydrolysis in the cytosol is not uphill, these rates are not admissible: at least one reaction of the cycle would have to run against its Gibbs energy.

The only declared premise is that ATP hydrolysis is not uphill. It cannot be dropped. An energy-generating cycle is not a closed loop, because it changes ATP. Methods that leave the potentials free therefore do not guarantee its removal, as Fritzemeier *et al.* point out [1].

#### 4.1.2 A worked example

The shortest cycle, in the model iJN746 of *Pseudomonas putida*, shows the argument (table 3).

**Table 3.** The cycle in iJN746, each reaction written in the direction in which it runs in the cycle. Each runs once.

| Identifier in the file | Step |
|---|---|
| ALDD2x_copy2, backwards | acetate + NADH + 2 H⁺ → acetaldehyde + NAD⁺ + H₂O |
| ACALD, forwards | acetaldehyde + CoA + NAD⁺ → acetyl-CoA + NADH + H⁺ |
| PTAr, forwards | acetyl-CoA + phosphate → acetyl phosphate + CoA |
| ACKr, backwards | acetyl phosphate + ADP → acetate + ATP |
| **Sum** | **ADP + phosphate + H⁺ → ATP + H₂O** |

Each step conserves all elements and charge (law C). Because Gibbs energy is a state function, the Gibbs energies of the four steps add up to that of the sum (law E). If every step ran downhill (law S), the sum would run downhill as well, and ATP hydrolysis, its reverse, would be uphill. This contradicts the premise. Hence the four reactions cannot all run in these directions at one set of potentials, whatever the concentrations are. The argument does not say which step should be restricted.

#### 4.1.3 Four model files

**Table 4.** Model files that permit an ATP-generating cycle. "ATP per turn" refers to the integer rates in the Lean file.

| Model | Organism and source article | File used | Reactions in the cycle | ATP per turn | Independent support |
|---|---|---|---|---|---|
| RECON1 | human; Duarte *et al.* 2007 [20] | BiGG Models 1.6, `RECON1.json` | 5 | 6 | later authors report an infinite maximum ATP yield for this model [21] |
| iLB1027_lipid | the diatom *Phaeodactylum tricornutum*; Levering *et al.* 2016 [22] | authors' S3 File | 13 | 1 | none found |
| iLB1025 | the same article [22] | authors' S3 File | 13 | 1 | none found |
| iJN746 | *Pseudomonas putida*; Nogales *et al.* 2008 [23] | BiGG Models 1.6, `iJN746.json` | 4 | 1 | Fritzemeier *et al.* list this model with a cycle that generates ATP [1] |

**RECON1.** The cycle combines three transport systems. An ATP-driven exporter of bilirubin glucuronide, which the file permits to run backwards, makes ATP when the compound returns to the cytosol. The compound leaves again in exchange for bicarbonate, and bicarbonate leaves together with sodium. Two exchangers of cysteine and serine bring the sodium back. In the BiGG 1.6 file of the later human model Recon3D the exporter is irreversible, and the test finds no cycle.

**The two diatom files.** Both cycles have the same mechanism. A shuttle of pyruvate, alanine, a branched-chain amino acid (leucine in one file, isoleucine in the other) and the related keto acids carries protons out of the mitochondrion, and ATP synthase uses their return. The source article reports a quality check in which ATP could not be produced without inputs; it was made by optimising the ATP maintenance reaction with the uptake of CO₂ and photons closed [22]. Our statement concerns only the bounds in the deposited file. We do not know the reason for the difference. [TO DO: author to examine the simulation scripts in S4 File of that article for changed bounds, and to consider asking the authors]

**iJN746.** The BiGG file gives no formulas for the species of the cycle. Those of the same identifiers in the *Escherichia coli* model iJO1366 were used. They are identical, for all twelve species, to the formulas and charges in the authors' Additional file 8. In Additional file 9 all four reactions are written with a reversible arrow and the same stoichiometry. The cycle is therefore permitted by the authors' tables and not only by the BiGG file.

#### 4.1.4 Controls

*Positive control.* For Recon 1 the defect was reported before by others. Swainston *et al.* [21] compared maximum ATP yields across human models. For Recon 1 they give an infinite yield, with and without oxygen, for each of the listed carbon sources that the model contains. They did not name our cycle. Their result shows the symptom, an ATP yield not limited by the carbon source, and not its cause.

*Agreement with an earlier survey.* The supplementary table of Fritzemeier *et al.* [1] covers 79 BiGG models but has test values only for the 65 that could grow in their set-up. Three of these are flagged. For iJN746 the carrier is ATP, in agreement with our result. The other two, iND750 and iRC1080, generate other carriers, which we did not test. RECON1 is among the 14 models without values. The diatom models were not among the models of that study.

*Negative control.* We applied the test to a collection of 5,587 bacterial models built by the program CarveMe [24], which state explicit flux bounds. None was flagged. This is the expected result, because the program is designed to give models without such cycles. It shows that the test does not flag models indiscriminately; it does not measure a rate of false alarms.

#### 4.1.5 Four findings that were withdrawn

Our first run used a repository of source files of the BiGG database from 2019. It flagged eight files, and seven of them state no flux bounds. In such a case our reader fell back on an attribute that marks a reaction as reversible. For four of the models (iECDH10B, iECIAI1_1343, iSF1195 and iMM1415) the cycle is absent from the database version (BiGG 1.6) of the same model. These four findings were artefacts of the fallback, and we withdrew them. We now state a refusal only for a file that gives its own bounds. A fifth flagged model, iAT_PLT_636, contains a single ATP hydrolysis reaction that its file permits to run in both directions. The statement is true but trivial, and we left it out. A partial run on another repository, BioModels, flagged three of 24 testable files. These are copies that we have not compared with the authors' files, and we make no statement about them.

### 4.2 Two laws: cycles of published equilibrium constants

#### 4.2.1 Data and premises

TECRDB is a collection of apparent equilibrium constants *K*′ of enzyme-catalysed reactions [25,26]. We used a re-curated release [27] with 4,013 records, of which 3,959, for 501 reactions, give *K*′ and a pH. If a set of reactions, run in suitable directions, leaves every amount unchanged (law C), then the product of their constants, each inverted where the reaction runs backwards, must be one (law E).

We listed cycles of three or four reactions with records at matched conditions: temperature within ±2.5 K and pH within ±0.15. If a cycle had records at several conditions, we used only the condition at which the printed constants come closest to closing, which is the choice most favourable to the data. The collection contains 202 such small cycles, of which 39 have records at matched conditions and 26 are distinct.

The premise is that the true constant of each reaction lies between the smallest and the largest matched record, widened on each side by a factor *f*, and that all constants refer to one condition. This premise is ours, because the records print no uncertainty. The *closure gap* is the factor by which the product of the constants misses one when the values most favourable to closure are taken from the range of the records. A cycle of *n* reactions, each run once, is refused exactly when its closure gap exceeds *f*ⁿ. The largest refused factor is therefore the *n*-th root of the closure gap.

Of the 26 cycles, 13 are refused at *f* = 1.25, 11 at *f* = 1.5, 6 at *f* = 2 and 4 at *f* = 3. These counts come from ordinary arithmetic. The eleven refusals at *f* = 1.5 are theorems checked by the kernel. [TO DO: optional: generate the four theorems at *f* = 3 as well]

#### 4.2.2 Four cycles refused at a factor 3

**Table 5.** The four cycles that remain refused at *f* = 3. Values in the last column are on a grid of 0.05. Sources are the codes of TECRDB, which begin with the year. A source is listed because a record of it lies on the cycle, not because that record is in error.

| Cycle | Reactions | *T* (K), pH | Sources | Closure gap | Refused up to *f* |
|---|---|---|---|---|---|
| 119 | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 38EUL/ADL; 59FRI; 55BLA/WRI3 | 1,746 | 6.45 |
| 12 | ATP + sulfate + H₂O = 2 phosphate + adenosine 5′-phosphosulfate; pyrophosphate + H₂O = 2 phosphate; ATP + sulfate = adenosine 5′-phosphosulfate + pyrophosphate | 303.15, 7.5 | 58WIL/BAN; 74FLO/FLE | 208 | 5.9 |
| 113 | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; glycolate + NAD = glyoxylate + NADH; the same with NADP | 298.15, 7.88 | 38EUL/ADL; 59FRI; 66CAR/HUL; 55ZEL; 68KOH/JAK2 | 264 | 4.0 |
| 16 | alanine + NAD + H₂O = pyruvate + NADH + ammonia; glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; alanine + 2-oxoglutarate = pyruvate + glutamate | 298.15, 8.0 | 81GRI/CLE; 60PIE/WIA; 38EUL/ADL; 65BUL/HAN | 27.9 | 3.0 |

Cycle 12 shows the arithmetic. The first reaction, with *K*′ = 6 × 10⁻⁷, is the sum of the second (*K*′ = 3,120) and the third (*K*′ = 4 × 10⁻⁸). The product of the last two constants is 208 times the first. If each constant may be wrong by a factor 3, the three together can explain a factor of 27, which is not enough.

#### 4.2.3 Seven cycles refused only at smaller factors

The other seven cycles (table 6) need more caution. For a reaction that releases a proton, *K*′ depends on pH, and the window of ±0.15 alone allows a factor of up to about 2 between two correct records. This is more than the tolerance of 1.5. The largest refused factors of these cycles lie between 1.55 and 2.35, so a difference in pH within the window may explain the failure, alone or with other unrecorded differences. The four cycles of table 5 fail at factors well above this allowance.

**Table 6.** The seven cycles refused at *f* = 1.5 but not at *f* = 3.

| Cycle | Reactions | *T* (K), pH | Sources | Closure gap | Refused up to *f* |
|---|---|---|---|---|---|
| 26 | phosphoserine + H₂O = serine + phosphate; pyrophosphate + H₂O = 2 phosphate; pyrophosphate + serine = phosphate + phosphoserine | 310.15, 7.7 | 82GUY/THA; 89ROM/DEM; 82DEM; 84DEM; 72CAG/FRI | 13.8 | 2.35 |
| 114 | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; 2 reduced glutathione + NAD = oxidised glutathione + NADH; the same with NADP | 313.15, 7.0 | 67ENG/DAL; 64ROS/RAP; 68VEE | 23.0 | 2.15 |
| 199 | 2-propanol + NAD = acetone + NADH; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 80COO/BLA; 03KIN; 55BLA/WRI3 | 14.5 | 1.95 |
| 198 | 2-propanol + NAD = acetone + NADH; the same with NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.0 | 52BUR; 53BUR/WIL; 03KIN; 60NIR/JAK; 85HEA/CHU | 13.3 | 1.9 |
| 64 | lactate + NAD = pyruvate + NADH; malate + NAD = oxaloacetate + NADH; lactate + oxaloacetate = malate + pyruvate | 297.15, 7.8 | 37EUL/ADL3; 66BER/MOE; 37EUL/ADL; 52STE/OCH; 69DOL | 6.57 | 1.85 |
| 54 | NAD + NADPH = NADH + NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.0 | 77VEE/KRU; 60NIR/JAK; 85HEA/CHU | 5.92 | 1.8 |
| 66 | glutamate + malate + NAD = aspartate + 2-oxoglutarate + NADH; malate + NAD = oxaloacetate + NADH; aspartate + 2-oxoglutarate = oxaloacetate + glutamate | 298.15, 7.4 | 80PET/AMI; 66BER/MOE; 53BUR/WIL; 37EUL/ADL; 53KRE2 | 3.79 | 1.55 |

Three further points apply to both tables. First, an apparent constant also depends on ionic strength and on the concentration of free magnesium, which are mostly not recorded, and no correction was made for them. Unrecorded conditions may thus contribute to any of the eleven refusals. A refusal says only that the records cannot all be used together, as printed, as values for one condition within the stated factor. Second, the cycles share records. The reaction of glutamate with NAD, for example, occurs in cycles 119, 113, 16 and 114, so the refusals are not independent. Third, the more the laboratories disagree on a reaction, the wider is its interval and the easier the cycle passes.

#### 4.2.4 Form of the theorems

Laws C and E suffice for these refusals. The generated theorems take a longer route, which shows the physical meaning. Each names a composition at which every reaction of the cycle would run downhill (law S), for all constants within the bounds. The records would then describe a machine that turns for ever and converts nothing, which no values of the species permit. For cycle 199 the library also contains the direct proof from laws C and E, and a proof that the same four records are consistent if each constant may be wrong by a factor 4.

### 4.3 One law: a printed Gibbs energy against its constant

#### 4.3.1 Five rows of binding tables

At equilibrium the standard Gibbs energy of binding is Δ*G* = *RT* ln *K*<sub>d</sub>. Here *R* is the gas constant, *T* the absolute temperature and *K*<sub>d</sub> the dissociation constant in units of the standard concentration, 1 mol/L. A table that prints both quantities can be checked row by row. The theorems do this for every temperature in a range, so that the result cannot depend on a misread temperature, and for every *K*<sub>d</sub> on one side of a generous bound.

The first row of table 7 prints *K*<sub>d</sub> = 0.48 ± 0.04 μM and Δ*G* = −19.8 kcal/mol at 20 °C, whereas *RT* ln *K*<sub>d</sub> is −8.5 kcal/mol. The theorem allows any *K*<sub>d</sub> down to 0.1 μM and any temperature up to 373.15 K. Even then Δ*G* cannot be lower than −12.61 kcal/mol. In the last two rows the printed Δ*G* is instead higher than the constant allows.

**Table 7.** Five rows in which the printed Δ*G* and *K*<sub>d</sub> cannot both be read as describing 1:1 binding at the standard state 1 mol/L. Energies are in kcal/mol. The bounds on *K*<sub>d</sub> and *T* are premises chosen by us. The theorems use the end of the rounding interval of the printed Δ*G* that lies nearest to the bound and, in the last two rows, also allow for the printed error.

| Source of the row | Printed *K*<sub>d</sub> | Printed Δ*G* | Δ*G* from *K*<sub>d</sub> | Premises of the theorem | Bound on Δ*G* |
|---|---|---|---|---|---|
| [28], first row | 0.48 ± 0.04 μM | −19.8 (20 °C) | −8.5 | *K*<sub>d</sub> ≥ 0.1 μM, *T* ≤ 373.15 K | not below −12.61 |
| [29], set 1 (the source fits a sequential binding model) | 12.2 nM | −67 (25 °C) | −10.8 | *K*<sub>d</sub> ≥ 1 nM, *T* ≤ 373.15 K | not below about −15.57 |
| [30], first row | 22.1 ± 4.5 μM | −16.5 (25 °C) | −6.4 | *K*<sub>d</sub> ≥ 10 μM, *T* ≤ 373.15 K | not below −8.90 |
| [31], second row | 20.8 ± 2.4 nM | −8.4 ± 0.1 (25 °C) | −10.5 | *K*<sub>d</sub> ≤ 50 nM, *T* ≥ 273.15 K | not above −8.68 |
| [32], row H2A–H2B:NRP1 | 0.1 μM (± 20 %) | −7.1 ± 0.1 (25 °C) | −9.5 | *K*<sub>d</sub> ≤ 0.15 μM, *T* ≥ 273.15 K | not above −8.14 |

The rows show the printed cells of the PubMed Central text. No row has been compared with the publisher's version of record, and the authors have not been contacted. We do not claim that the measurements, the fitted constants or the conclusions of these articles are in error, nor do we say which printed number is off. Explanations that we cannot exclude are another binding model or standard state, a constant from another method, a different unit, and a change of characters in the PubMed Central text. In the second row the source also prints Δ*H* = −38.9 and −*T*Δ*S* = 28.1. Their sum, −10.8, equals the value expected from *K*<sub>d</sub>, whereas their difference, −67.0, equals the printed Δ*G*; this is consistent with a sign error in deriving Δ*G*. In the third row the printed Δ*G* is consistent with the printed Δ*H* = −17.4 and *T*Δ*S* = −0.926, so only the comparison with the constant fails. The first row of the table that contains the fourth row (*K*<sub>d</sub> = 26.5 nM, Δ*G* = −10.3) is consistent and is not refused.

[TO DO: compare the five rows with the version of record, read the source articles in full, state how the rows were chosen, and decide whether to contact the corresponding authors before submission]

#### 4.3.2 Formula and mass, formula and composition

The simplest statements of this kind use only the fact that a formula fixes a mass and a composition. In an earlier screening of open-access articles found by keyword search, two such statements were checked by an ordinary program. Of 39,008 calculated accurate masses in 2,601 articles, 1,197 in 559 articles do not match the formula beside them, as transcribed, under any accepted reading. Of 17,831 calculated elemental analyses in 1,414 articles, 649 in 360 articles are not those of the formula beside them. For accurate masses, an extensive audit by another author exists [10]. For elemental analyses, earlier work compares found with calculated values [33]; we found no published count of calculated values that contradict the printed formula. The numbers describe the PubMed Central text and have not been validated against the version of record. The articles were not a random sample, so the numbers are not rates for the literature. These findings are results of a program and not theorems. Methods and details are given in the supplement. [TO DO: prepare the supplement from the earlier manuscript]

## 5. What the proofs add, and what they do not

Every inconsistency in section 4 can be found by ordinary arithmetic, and each was found in this way before it was proved. It is therefore fair to ask what the formal statement adds. We see four things.

**Explicit premises.** The refusal of an ATP-generating cycle rests on one assumption, that ATP hydrolysis is not uphill, and the theorem names it. The refusal of a cycle of constants rests on the factor *f* and on one common condition. A reader who rejects a premise knows exactly which conclusion is lost.

**Quantifiers.** The statements hold for all values of the unknowns and not only for those that were tried. A model cycle is refused for every assignment of chemical potentials that meets the premise, and hence for all concentrations. A binding row is refused for every temperature in the range. The general theorems go further: the ceiling on a coupled yield holds for every network, known or not.

**Exact arithmetic.** Numerical solvers work with rounded numbers and a tolerance. In our statements the rates are integers, and the balance of every element and of the charge is exact. No conclusion depends on a solver setting.

**Reuse.** The general theorems were proved once. A new example needs only its data, its certificate and its premises, and the same kernel checks it.

The limits are equally clear.

**No new numbers.** The proofs give no numerical result beyond the arithmetic. The largest factor at which a cycle of constants is refused is the *n*-th root of its closure gap, and a pocket calculator gives it. The theorem adds the premises and the validity for all values within the bounds, not a different number.

**No explanation.** A refusal does not say which reaction, record or cell should be changed, nor why the file or table is as it is. For models, a set of reactions that can form an energy-generating cycle is not necessarily an error of the reconstruction. As Fritzemeier *et al.* note [1], one part of a cycle may be feasible under one condition and the rest under another. Our theorem excludes only that all reactions of the cycle run in these directions at one set of potentials.

**No better reading.** The kernel does not check that the numbers were read correctly. The four withdrawn findings of section 4.1.5 make this concrete: a proof about them would have been accepted, and it would have described our reader and not the published models.

## 6. Limitations and related work

### 6.1 Limitations

**Meaning of a file.** The largest risk lies in interpreting a file. There is a precedent. The exact-arithmetic tool MONGOOSE was used to judge published metabolic models, and Ebrahim *et al.* [34] later documented that the way in which model files had been read affected such verdicts [35]. [TO DO: read both works in full and confirm this wording] Our four withdrawn findings are of the same kind: files without bounds were read with an assumption that the database version of the model does not share. We now accept only files that state their bounds, but other conventions may still be misread.

**Scope of the model test.** Only ATP in the cytosol was tested. Other energy carriers and the proton gradient were not. A model in which we found no cycle may contain one of another type. The four files are examples from a limited first run, not the result of a systematic survey.

**Source of the model files.** The files of RECON1 and iJN746 come from the BiGG database. The article on Recon 1 states that the contents of the model are available there, but we did not obtain its supplementary information. We have not contacted the authors of any of the four models.

**Conditions of the equilibrium constants.** Constants were matched within windows and not corrected to a common pH, ionic strength or magnesium concentration. Section 4.2.3 states the consequence.

**Version of record.** The binding rows and the formula statements were taken from PubMed Central and not compared with the publisher's version. A changed character may have arisen in the conversion of the text.

**Independence of the checks.** The arithmetic was checked twice, by exact calculation outside Lean and by the kernel. Reader, search and proofs were, however, written with the same AI assistant (see the declaration below), and no person has yet reviewed every example. [TO DO: an adversarial recomputation of all examples from the raw files by a separate checker]

**Prior art.** Our statements that no published work was found rest on two literature searches with stated gaps and, in part, on works that we know only from abstracts or records. The searches did not cover, among others, quality tests of metabolic models and the curation of binding databases.

### 6.2 Related work

*Metabolic models.* The survey of Fritzemeier *et al.* [1] is much broader than our examples: it covers more models and more energy carriers, and it proposes corrections. Recon 2.2 [21] shows how curation of a model can remove an unlimited ATP yield. Our work adds a statement of a single cycle that can be checked independently of a solver.

*Thermodynamic data.* The component-contribution method [7] and eQuilibrator [8] produce consistent estimates and are the right tools when values are needed. Curators of the TECRDB data have added missing conditions and corrected errors [36]. A recent preprint examines the relations between equilibrium and kinetic constants for 21 records [37]. We found no published count, with a stated tolerance, of cycles in TECRDB that fail to close.

*Binding data.* The curators of the SCORPIO database annotated entries that fail Δ*G* = Δ*H* − *T*Δ*S* [9]. We found no published count of such failures across articles.

*Formal proof.* Besides the work cited in section 1.2, atlas-lean [16] contains formal versions of stoichiometric balance and of the loop law, on which BioCore builds. Another formal development proves results on reaction networks with mass-action kinetics [38]. It assumes a rate law, which BioCore does not.

## 7. Outlook

Three extensions follow directly.

*Screening of model repositories.* The test of section 4.1 can be applied to whole collections, with other energy carriers and the proton gradient included. The main work is not the proof but the reading of files, and the lesson of section 4.1.5 applies. Such a screening is a separate study.

*Kinetic models.* A kinetic model implies an equilibrium constant for each reversible reaction. The Wegscheider conditions (table 1) then decide whether the constants of the model are consistent, so the theorem for this check is already in the library.

*Correction to a common pH.* If the equilibrium constants of a cycle are first converted to one pH, the tolerance no longer has to absorb the matching window. This would show how many of the seven cycles of table 6 remain refused.

BioCore does not decide whether an article is right. It states what cannot hold together, and under which premises, in a form that others can check without trusting the program that found it.

## 8. Statements

### Ethics

This work used published files and texts and a public database. It involved no human participants and no animals. It makes statements about published objects of identifiable authors. [TO DO: author: ethics wording; decision on a courtesy notice to the authors of the four models and of the five table rows]

### Data accessibility

The BioCore library is public in the repository [https://github.com/BogdanDidenko/biocore-lean](https://github.com/BogdanDidenko/biocore-lean). [TO DO: publish the commits that contain the model cycles of section 4.1 and this manuscript] The table of model cycles, with the SHA-256 hash of each file, is `paper/data/model_energy_cycles.csv`, and the table of equilibrium cycles is `paper/data/tecrdb_cycles_recurated.csv`. The reader of model files and the generators of the Lean files are not yet in the repository, and neither are the scripts of the earlier screening. [TO DO: add them and deposit everything at Zenodo; DOI] The model files are available from the sources given in table 4, and the equilibrium constants at Zenodo [27].

### Declaration of AI use

The analysis, the code, the Lean statements and proofs, the literature search and the drafting of this article were done with an AI assistant (Claude, Anthropic) under the author's direction. The proofs were checked by the Lean kernel. The author has not yet independently reviewed every example. [TO DO: author to complete: model versions and dates, what the author verified personally, and a statement of responsibility for the content]

### Authors' contributions

[TO DO: author: contributions by CRediT role]

### Conflict of interest declaration

[TO DO: author]

### Funding

[TO DO: author]

### Acknowledgements

[TO DO: author]

## References

1. Fritzemeier CJ, Hartleb D, Szappanos B, Papp B, Lercher MJ. 2017 Erroneous energy-generating cycles in published genome scale metabolic networks: identification and removal. *PLOS Computational Biology* **13**, e1005494. (doi:10.1371/journal.pcbi.1005494)
2. MEMOTE, test suite for metabolic models. [TO DO: full reference; not in the verified list]
3. Beard DA, Liang S, Qian H. 2002 *Biophysical Journal* **83**, 79–86. [TO DO: title, DOI; confirm initials]
4. Noor E, Lewis NE, Milo R. 2012 *BMC Systems Biology* **6**, 140. [TO DO: title, DOI; confirm initials]
5. Gevorgyan A, Poolman MG, Fell DA. 2008 Detection of stoichiometric inconsistencies in biomolecular models. *Bioinformatics* **24**, 2245–2251. (doi:10.1093/bioinformatics/btn425)
6. Jenkinson G, Goutsias J. 2011 Thermodynamically consistent model calibration in chemical kinetics. *BMC Systems Biology* **5**, 64. (doi:10.1186/1752-0509-5-64)
7. Noor E, Haraldsdóttir HS, Milo R, Fleming RMT. 2013 Consistent estimation of Gibbs energy using component contributions. *PLoS Computational Biology* **9**, e1003098. (doi:10.1371/journal.pcbi.1003098)
8. Beber ME, Gollub MG, Mozaffari D, Shebek KM, Flamholz AI, Milo R, Noor E. 2021 eQuilibrator 3.0: a database solution for thermodynamic constant estimation. *Nucleic Acids Research* **50**, D603–D609. (doi:10.1093/nar/gkab1106)
9. Olsson TSG, Williams MA, Pitt WR, Ladbury JE. 2008 The thermodynamics of protein–ligand interaction and solvation: insights for ligand design. *Journal of Molecular Biology* **384**, 1002–1017. (doi:10.1016/j.jmb.2008.09.073)
10. Christmann M. 2024 What I learned from analyzing accurate mass data of 3000 Supporting Information files. *Organic Letters* **27**, 4–7. (doi:10.1021/acs.orglett.4c03458)
11. Bobbin MP, Sharlin S, Feyzishendi P, Dang AH, Wraback CM, Josephson TR. 2024 Formalizing chemical physics using the Lean theorem prover. *Digital Discovery* **3**, 264–280. (doi:10.1039/D3DD00077J)
12. LeanBET. Preprint, arXiv:2605.16169. [TO DO: authors, title, year; confirm subject]
13. Preprint on reactors in Lean, arXiv:2509.01130. [TO DO: authors, title, year]
14. ChemLean. Preprint, arXiv:2612.24774. [TO DO: authors, title, year]
15. Manoj *et al.* 2026 Preprint, arXiv:2610.34642. [TO DO: authors, title]
16. atlas-lean. Lean 4 library, repository facebookresearch/atlas-lean, commit 5bb0413. [TO DO: citation form]
17. Dvorak M, Kolmogorov V. 2026 *Annals of Formalized Mathematics*. (doi:10.46298/afm.14253) [TO DO: title; confirm initials]
18. Lean 4 and Mathlib, version 4.36.0. [TO DO: references for both]
19. libSBML. [TO DO: reference and version used]
20. Duarte *et al.* 2007 (doi:10.1073/pnas.0610772104) [TO DO: authors, title, journal, pages]
21. Swainston *et al.* 2016 (doi:10.1007/s11306-016-1051-4) [TO DO: authors, title, journal, pages]
22. Levering *et al.* 2016 *PLoS ONE*, e0155038. (doi:10.1371/journal.pone.0155038) [TO DO: authors, title, volume]
23. Nogales *et al.* 2008 *BMC Systems Biology* **2**, 79. (doi:10.1186/1752-0509-2-79) [TO DO: authors, title]
24. CarveMe, and the model collection cdanielmachado/embl_gems, commit 260d0f1. [TO DO: full reference; not in the verified list]
25. Goldberg RN, Tewari YB, Bhat TN. 2004 Thermodynamics of enzyme-catalyzed reactions—a database for quantitative biochemistry. *Bioinformatics* **20**, 2874–2877. (doi:10.1093/bioinformatics/bth314)
26. Goldberg RN, Tewari YB, Bhat TN. 2007 Thermodynamics of enzyme-catalyzed reactions: part 7—2007 update. *Journal of Physical and Chemical Reference Data* **36**, 1347–1397. (doi:10.1063/1.2789450)
27. TECRDB, re-curated release. Zenodo. (doi:10.5281/zenodo.25105599) [TO DO: creators, year, title]
28. Source of a table row. (doi:10.1093/nar/gkaf476) [TO DO: full reference]
29. Source of a table row. (doi:10.3390/bios15010016) [TO DO: full reference]
30. Source of a table row. (doi:10.1038/nature16481) [TO DO: full reference]
31. Source of a table row. (doi:10.1126/sciadv.aau6044) [TO DO: full reference]
32. Source of a table row. (doi:10.1093/nar/gkw1215) [TO DO: full reference]
33. Kandioller W, Theiner J, Keppler BK, Kowol CR. 2022 Elemental analysis: an important purity control but prone to manipulations. *Inorganic Chemistry Frontiers* **9**, 412–416. (doi:10.1039/D1QI01379C)
34. Ebrahim *et al.* 2015 [TO DO: full reference; not in the verified list]
35. MONGOOSE. [TO DO: full reference; not in the verified list]
36. Du B, Zhang Z, Grubner S, Yurkovich JT, Palsson BO, Zielinski DC. 2018 Temperature-dependent estimation of Gibbs energies using an updated group-contribution method. *Biophysical Journal*. (doi:10.1016/j.bpj.2018.04.030) [TO DO: volume, pages; confirm the last three authors]
37. Simons, Washburn. 2026 Preprint, arXiv:2607.02784. [TO DO: initials, title]
38. Preprint on detailed-balanced reaction networks in Lean, arXiv:2610.30808. [TO DO: authors, title, year]

[TO DO: add references for the BiGG database, Recon3D, SBML and the Rhea database]

---

## Note for the author (remove before submission)

**Read in full** (main text as extracted from PubMed Central, without figures and supplementary files): Fritzemeier *et al.* 2017 [1], Swainston *et al.* 2016 [21], Levering *et al.* 2016 [22], Nogales *et al.* 2008 [23]. Christmann 2024 [10] was read in full according to the prior-art notes.

**Cited but not read in full:** [2] MEMOTE; [3] Beard *et al.*; [4] Noor *et al.* 2012; [5] Gevorgyan *et al.*; [6] Jenkinson & Goutsias; [7] Noor *et al.* 2013 and [8] Beber *et al.* (only the cited statements were checked in the full text); [9] Olsson *et al.*; [11] Bobbin *et al.*; [12–15] preprints; [17] Dvorak & Kolmogorov; [20] Duarte *et al.* (no full text on disk; the statement on availability comes from the case-study notes); [24] CarveMe; [25, 26] Goldberg *et al.*; [28–32] the five sources of binding rows; [33] Kandioller *et al.*; [34] Ebrahim *et al.*; [35] MONGOOSE; [36] Du *et al.*; [37] Simons & Washburn; [38] preprint.

**Places where the sources disagreed, and what this text does:**

1. *Axiom check.* The case-study notes say that the model-cycle theorems use standard axioms only. The automatic check (`BioCoreTest/Axioms.lean`) does not import `ModelEnergyCycles.lean`, so it does not cover them. Section 2.3 says so.
2. *Reader comparison.* The plan says that reader output is compared with libSBML for every file used. The case-study notes list the two diatom files, an SBML version of RECON1 and four others, but not the two JSON files that the examples use. Section 3.2 follows the notes.
3. *Number of laws.* The plan counts two laws for the TECRDB cycles and one for the binding rows. The Lean files describe them as laws C, S and E, and as laws S and E. The text keeps the levels of the plan and explains the difference in section 4.2.4; for binding rows it names the relation used.
4. *Factor 3.* The Lean theorems for the cycles are at a factor 1.5 only. The refusals at a factor 3 are ordinary arithmetic, and the text says so.
5. *Recon 1.* The case-study notes say that the ATP yield is infinite "on every carbon source". Table 2 of Swainston *et al.* marks several fatty acids as not present in Recon 1. The text says "each of the listed carbon sources that the model contains".
6. *Levering* et al. The article reports that ATP could not be produced without inputs; the deposited file permits it. The case-study notes do not mention this. Section 4.1.3 reports both.
7. *Withdrawn files.* The Lean header says that the four files carry no bounds. The notes add that seven of the eight files flagged at first had none. The text gives both facts.
8. *MONGOOSE and Ebrahim* et al. The sources name this precedent in one sentence only, and neither work is in the verified reference list.
