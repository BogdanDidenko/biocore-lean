# BioCore: a Lean library that turns published biochemical data into checkable impossibility statements

[TO DO: author to choose the final title; alternative: "Kernel-checked refusals of published biochemical data from conservation, direction and state functions"]

**Author.** Bohdan Didenko

**Affiliation.** Lviv Polytechnic National University, Lviv, Ukraine

**Corresponding author.** Bohdan Didenko, e-mail: [TO DO: author]; ORCID: [TO DO: author]

## Abstract

Derived statements in biochemistry, such as the flux directions that a metabolic model permits or a set of equilibrium constants, are constrained by three elementary laws: conservation of atoms and charge, the direction of reactions down the Gibbs energy, and the existence of state functions. BioCore is a library for the proof assistant Lean 4 that states these laws as definitions and proves general theorems about them, several of them as exact criteria. A published object becomes a short statement with exact numbers and declared premises, which the Lean kernel checks for all values of the unknowns. We apply the library to three kinds of object. Four metabolic model files permit cycles that make ATP with nothing taken up; we prove that no chemical potentials allow these cycles unless ATP hydrolysis is uphill. Eleven cycles of enzyme equilibrium constants cannot hold if each constant lies within a factor 1.5 of its records; by exact arithmetic, four still fail at a factor 3. In five rows of binding tables the printed Gibbs energy cannot follow from the printed constant within stated bounds. Every refusal names its premises and can be checked without trusting the search that found it.

**Keywords:** proof assistant; thermodynamic consistency; metabolic models; equilibrium constants; conservation laws; data quality

## 1. Introduction

Many statements in the biochemical literature are derived from other data. A genome-scale metabolic model permits some directions of flux and forbids others. A collection of equilibrium constants implies the constants of all combined reactions. A table of binding data prints a Gibbs energy beside the constant from which it follows. Such statements can be tested without repeating an experiment, because elementary laws constrain them. If a set of statements breaks a law, at least one of them, or one of the assumptions made in reading them, does not hold.

### 1.1 Existing checks

Checks of this kind exist in several separate fields, as numerical programs.

For metabolic models, the best known defect is the *energy-generating cycle*: a set of reactions that charges an energy carrier such as ATP while nothing is taken up. Fritzemeier *et al.* [1] started from 350 published networks in three databases and searched for such cycles for 14 energy metabolites and for the proton gradient. They found them in 68 % of the tested models, but in only 3 of 79 models of the BiGG database [2], and they proposed a method of removal. The test suite MEMOTE also checks models for these cycles [3]. A related rule, the *loop law*, states that no net flux can run around a closed cycle of internal reactions [4,5]. Other programs detect sets of reactions that cannot conserve mass [6].

For thermodynamic data, the corresponding rule is that the equilibrium constants around a cycle must multiply to one. In kinetics it is known as the Wegscheider conditions, and it has been applied to a published kinetic model [7]. Estimates of Gibbs energies for biochemical reactions are made consistent by fitting [8,9]. A fit turns inconsistent records into consistent estimates; which cycles of records cannot hold is a separate question. For calorimetric binding data, the curators of one database tested the identity between Gibbs energy, enthalpy and entropy entry by entry [10]. For calculated accurate masses, a large audit of Supporting Information files exists [11].

These checks share a logical form. Exact or bounded data are combined with a law, and the result is that no values of the unknown quantities satisfy both. The premises of such a result (tolerances, standard states, boundaries of the system, assumed directions) are often settings of a program and are missing from the reported statement.

### 1.2 What a proof assistant can add

A proof assistant is a program in which a mathematical statement and its proof are written in a formal language. A small part of it, the *kernel*, accepts a proof only if every step follows from the axioms. The statement must name all its premises, and it says exactly for which values it holds.

The published formal proofs in chemistry that we found concern theory or software. In the proof assistant Lean [12] they cover derivations in chemical physics [13] and, as preprints, the analysis of adsorption data [14] and general chemical theory [15]. A preprint on isothermal reactors uses another prover, KeYmaera X [16]. Physical identities have been used, without formal proof, to find errors in materials data mined from the literature [17]. We found no published use of a proof assistant to refute numbers printed in the literature.

### 1.3 Contributions

1. We describe BioCore, a library for Lean 4 that states three laws (conservation, direction and state functions) as definitions and proves general theorems about them, with "if and only if" where possible (section 2).
2. We describe a route from a published file or table to a small kernel-checked statement, and say what must be trusted at each step (figure 1, section 3).
3. We apply the library to four metabolic model files, eleven cycles of enzyme equilibrium constants and five rows of binding tables (section 4).
4. We say what the formal statements add to ordinary arithmetic (section 5).

The physics and most of the mathematics are known. The contribution is the form of the statements: exact, with explicit premises, valid for every value of the unknowns, and checked by the kernel.

## 2. The library

### 2.1 Three laws

**Conservation.** A chemical step changes the amounts of the species by a vector that leaves the total of every chemical element, and the total electric charge, unchanged. This definition needs no list of allowed reactions, so the steps may be reactions that nobody has described.

**Direction.** At fixed temperature and pressure, a reaction with a nonzero net rate runs in the direction in which its Gibbs energy falls. The Gibbs energy of a reaction is computed from the chemical potentials of its species. These potentials are treated as unknown real numbers, or as known within declared bounds.

**State functions.** Enthalpy and Gibbs energy are functions of state. Declared values for reactions, such as reaction enthalpies or logarithms of equilibrium constants, must therefore be differences of values that belong to the species.

Each law enters Lean as the definition of an admissible step, an admissible pattern of rates or admissible data. A theorem then speaks about everything that satisfies the definition, and the axioms of Lean stay as they are.

### 2.2 The main theorems

Some terms are needed. A *cycle* is a combination of reactions that leaves every amount unchanged. A *pattern of rates* is one real number per reaction, positive if the reaction runs forwards, negative if it runs backwards and zero if it does not run. A *certificate* is a short list of numbers from which an impossibility follows by addition and multiplication. A *witness* is a set of values that shows a possibility. We say that data or a pattern are *refused* when it is proved that no values of the unknowns, under the stated premises, agree with them. The word describes numbers and premises only.

Table 1 lists the main theorems, and figure 2 shows which laws they use and where the examples of section 4 apply them. For several theorems the condition is exact: the data are refused if and only if a certificate exists. A complete search for a certificate then finds every inconsistency of the stated type.

**Table 1.** Main theorems of the library in plain words. All express known physics or known mathematics.

| Laws used | Statement | Lean name |
|---|---|---|
| Conservation | **Reachability by conserving steps.** A state can be reached from another by some chain of conserving steps if and only if the totals of all conserved quantities agree. Steps are any balanced changes, and amounts are not required to stay non-negative. | `reflTransGen_chemStep_iff` |
| Conservation | **Unknown reactions.** If a total differs, the state cannot be reached in any system whose steps all conserve; adding unknown reactions of this kind does not change the verdict. | `IsAdmissible.not_reflTransGen` |
| Conservation | **Certificate for an impossible net change.** For a given list of reactions with non-negative extents, a net change is impossible if and only if there is a weighting of the species that no listed reaction increases and that the net change increases (Farkas' lemma). | `not_exists_flux_iff_exists_certificate` |
| Conservation | **Balances known within intervals.** Rates known within intervals are incompatible with linear balances known within intervals if and only if a certificate exists. | `not_exists_within_iff_certificate` |
| Direction | **Loop characterisation.** A pattern of rates is admissible for no chemical potentials if and only if it contains a loop, that is, a nonzero cycle in which each participating reaction runs in the direction given by the pattern. | `excluded_iff_containsLoop` |
| Direction | **Certificates with bounds on potentials.** If each potential is known within an interval, a pattern is admissible for no potentials within the intervals if and only if a certificate exists. | `excludedWithin_iff_certificate` |
| Direction | **Certificates with bounds on activities.** The same for given standard potentials and temperature, when each activity is known within an interval of positive numbers. | `excludedWithinActivities_iff_certificate` |
| Direction, state functions | **Net conversion runs downhill.** If the rates are admissible and not all zero, the net conversion of the whole network has a negative Gibbs energy. | `dotProduct_net_neg` |
| Direction, state functions | **Yield ceiling of a coupled process.** If a running network turns over one unit of a driving conversion together with *y* units of an uphill conversion, then *y* is smaller than the Gibbs energy lost by the first divided by that gained by the second. | `yield_lt` |
| Conservation, direction | **Existence of some conserving network.** If each potential is known within an interval, a given nonzero net change is performed by some network of conserving reactions if and only if the change itself conserves and the smallest value of its Gibbs energy within the intervals is negative. | `exists_network_iff` |
| State functions | **Cycle criterion for reaction values.** Values declared for reactions come from values of the species if and only if every cycle sums them to zero. | `fromSpeciesValues_iff_cycles` |
| State functions | **Wegscheider conditions.** The same for the logarithms of equilibrium constants. | `equilibriumConstants_consistent_iff` |
| State functions | **Cycle criterion with bounds.** If each reaction value is known only within an interval, no species values fit all intervals if and only if some cycle contradicts the bounds. | `excludedWithin_iff_cycle` |
| Conservation, direction, state functions | **Spontaneous loop against bounded energies.** If there is a composition at which every reaction of a cycle would run downhill, for all reaction energies within their bounds, then no species values give reaction energies within the bounds. | `not_fromSpeciesValuesWithin_of_spontaneous_loop` |
| Direction, state functions | **Closed system.** If the amounts change only by the reactions, the potentials are the partial derivatives of a Gibbs energy *G* of the amounts, the law of direction holds at every later time and *G* is continuous at the start, then *G* never increases. | `ClosedSystem.gibbs_antitoneOn` |
| Direction, state functions | **No return.** Under the same assumptions, if the amounts at two times are equal, no reaction ran in between. This excludes exact return and leaves damped oscillation possible. | `ClosedSystem.no_return` |
| State functions, through Δ*G* = *RT* ln *K* | **Gibbs energy against its constant.** If *K* is at least a stated bound and *T* at most a stated maximum, a printed Δ*G* below a computed limit equals *RT* ln *K* for no such *K* and *T*. | `no_temperature_of_too_negative` |
| State functions, through Δ*G* = *RT* ln *K* | **The mirror statement** for a printed Δ*G* that is too high, with an upper bound on *K* and a minimum *T*. | `no_temperature_of_too_small` |

![Figure 2](figures/fig3_theorem_map.png)

**Figure 2.** Thirteen statements of the library, the laws that each uses, and the examples that apply them. Each row is a theorem of table 1; the five further rows of that table are variants of these and are left out. A filled circle marks a law that enters the statement, an open circle one that does not. A square marks the group of examples in section 4 whose refusals follow from the theorem. The model files also use conservation directly: for them the balance of every reaction is a separate checked statement. For the cycles of constants, conservation enters through the condition that the cycle leaves every amount unchanged.

The library also contains theorems on partial observation of products, whole-number extents, open systems at a steady state, isotope labels and the masses of declared compositions. The loop characterisation and Farkas' lemma rest on proofs imported from the public library ATLAS [18]. BioCore connects them to the definitions above and derives the versions with bounds. Another Lean development proves Farkas' lemma and duality of linear programming in greater generality [19].

### 2.3 Design rules

**No external data in the core.** The core contains no formula of a real molecule, no mass table, no list of reactions and no measured constant. Data enter only in separate modules. An automatic check stops the build if a core module uses such a module.

**Declared premises.** Each application states its premises in the theorem itself or in the definitions of the bounds that it uses. Tolerances and ranges are chosen by us and are described as ours.

**Exact numbers.** Data enter the statements as integers or fractions. Where a bound has to be rounded, it is rounded outwards, so that rounding can only make a refusal harder.

**Standard axioms only.** The proofs may use only the three standard axioms of Lean (propositional extensionality, choice and the soundness of quotients). A second automatic check stops the build if a theorem depends on another axiom or has an unfinished proof. It covers the core, the data modules and all examples of this article, and reports 20,657 theorems checked.

**No rate laws.** Where rates appear, only their signs are constrained, so every statement is independent of a kinetic model.

### 2.4 Size and build

BioCore is written for Lean 4.36.0 and version 4.36.0 of the mathematical library Mathlib [20]. The core has 32 modules and 160 named theorems. The repository also contains a separate collection of statements on data copied from public databases, among them 18,601 reactions of the Rhea database [21] (18,595 balanced and 6 unbalanced), and a set of tests, which includes the examples of section 4. One command builds everything and runs the checks. After the dependencies have been compiled, a clean build takes about 80 s on 16 processor cores. [TO DO: re-measure size and build time at the released commit; these figures were recorded before the model cycles were added] [TO DO: commit identifier]

## 3. From a published object to a theorem

### 3.1 The route

The route has four steps (figure 1).

1. **Reader.** A program reads the published file or the transcribed table and extracts the numbers needed: stoichiometric coefficients, flux bounds, formulas and charges, or printed constants.
2. **Certificate search.** Ordinary software looks for a certificate, for example a cycle, expresses it in exact fractions and checks the arithmetic.
3. **Lean statement.** The data, the declared premises and the certificate are written into a Lean file. For the larger examples a program writes this file.
4. **Kernel.** Lean checks that the certificate proves the statement.

The final theorem is short. It contains the data, the premises and the conclusion that no values of the unknowns satisfy both.

![Figure 1](figures/fig1_route.png)

**Figure 1.** The route from a published object to a kernel-checked statement, and what has to be trusted at each step. Boxes show the steps from left to right; the text under each box says how the step is controlled. Solid blue boxes are trusted. The dashed box, the certificate search, needs no trust, because the kernel rejects a wrong certificate. The comparison with an independent reader, reaction by reaction, refers to the metabolic model files (section 3.2).

### 3.2 What has to be trusted

The kernel guarantees that the conclusion follows from the premises. Three other parts are controlled in other ways.

**The reader.** The numbers in the Lean file must be those of the published object. Metabolic models are exchanged in the format SBML [22], whose extension for flux balance carries the flux bounds [23]. We compared our reader with the established library libSBML [24] (python-libsbml 5.22.0). Stoichiometry and bounds were identical for every reaction of the two diatom files of section 4.1 (4,456 and 2,156 reactions), of an SBML version of Recon 1 and of four other files. The BiGG database also distributes its models in a second format, JSON, which we used for Recon 1 and iJN746. For Recon 1, the bounds in the two formats are identical for all 3,570 reactions matched by identifier, and the five reactions of the cycle have the same bounds and stoichiometry in both. For iJN746, the reactions of the cycle were compared with the tables in the source article. The SHA-256 hash (a digital fingerprint) of each model file is recorded, so that others can confirm that the same file is meant.

**The premises.** Whether a factor 1.5 is a reasonable tolerance, or whether ATP hydrolysis is not uphill, is a question about biochemistry. The theorem shows the premise, and the reader of the article judges it.

**The statement.** A formal statement must say what the text says that it says. For this reason the definitions behind the examples are few, and the statements are described in words in the source files.

## 4. Examples

Table 2 gives an overview. We begin with the model files, which use all three laws and the most data, and end with single table rows. Every example says what a file permits or what a table prints.

**Table 2.** The examples and their Lean sources. All files are in the folder `BioCoreTest`.

| Published object | Laws used | Statement refused | Declared premises | Lean file and theorem |
|---|---|---|---|---|
| Recon 1, BiGG file | conservation, direction, state functions | the rates of a cycle of 5 reactions | ATP hydrolysis in the cytosol is not uphill | `ModelEnergyCycles.lean`, `Recon1.refused` |
| iLB1027_lipid, file of the source article | the same | the rates of a cycle of 13 reactions | the same | `ILB1027_lipid.refused` |
| iLB1025, file of the source article | the same | the rates of a cycle of 13 reactions | the same | `ILB1025.refused` |
| iJN746, BiGG file | the same | the rates of a cycle of 4 reactions | the same | `IJN746.refused` |
| 11 cycles of enzyme equilibrium constants | state functions and direction; conservation through the balance of the cycle | the constants of each cycle, taken together | each constant within a factor 1.5 of its matched records; one common condition | `TecrdbLoops.lean`, `Cycle119.refused` and ten others; `TecrdbCycles.lean`, `refused` |
| 5 rows of binding tables | equilibrium relation Δ*G* = *RT* ln *K* | the printed Δ*G* together with the printed *K*<sub>d</sub> | standard state 1 mol/L; 1:1 binding; bounds on *K*<sub>d</sub> and *T* (table 7) | `BindingTables.lean`, `brca2_kif2c`, `cystine_gold_set1`, `e6ap_row1`, `gm_pp1_row2`, `h2a_h2b_nrp1` |

### 4.1 Metabolic model files that permit ATP from nothing

#### 4.1.1 The test

A genome-scale metabolic model lists reactions with their stoichiometry and gives each a lower and an upper bound on its flux. A negative lower bound permits the reaction to run backwards. We closed every exchange, demand and sink reaction, so that nothing can enter or leave, and asked whether the remaining bounds still permit a combination of internal reactions whose only net effect is

ADP + phosphate + H⁺ → ATP + H₂O

in the cytosol. This is the question of Fritzemeier *et al.* [1] for ATP.

For each cycle found, the Lean file holds three statements:

- *Conservation, reaction by reaction.* Each reaction of the cycle conserves every element and the charge, with the formulas and charges of the source.
- *Net effect.* At the stated rates the cycle makes ATP and water from ADP, phosphate and H⁺ and leaves every other amount unchanged. The rates are integers, and their signs are allowed by the bounds of the file.
- *Refusal.* For every assignment of chemical potentials to the species for which ATP hydrolysis in the cytosol is not uphill, these rates are not admissible: at least one reaction of the cycle would not run down its Gibbs energy.

The refusal follows from the net-conversion theorem of table 1. Its premise on ATP hydrolysis is needed, because an energy-generating cycle changes ATP and is therefore no closed loop: with all potentials free, the loop characterisation does not exclude it. Fritzemeier *et al.* make the same point about methods that leave the potentials free [1].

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

Each step conserves all elements and charge. Because Gibbs energy is a state function, the Gibbs energies of the four steps add up to that of the sum. If every step ran downhill, the sum would run downhill as well, and ATP hydrolysis, its reverse, would be uphill. This contradicts the premise. Hence the four reactions cannot all run in these directions at one set of potentials, whatever the concentrations are.

#### 4.1.3 Four model files

Table 4 lists the four files.

**Table 4.** Model files that permit an ATP-generating cycle. "ATP per turn" refers to the integer rates in the Lean file.

| Model | Organism and source article | File used | Reactions in the cycle | ATP per turn |
|---|---|---|---|---|
| Recon 1 | human; Duarte *et al.* 2007 [25] | BiGG Models 1.6, `RECON1.json` | 5 | 6 |
| iLB1027_lipid | the diatom *Phaeodactylum tricornutum*; Levering *et al.* 2016 [26] | S3 File of the article | 13 | 1 |
| iLB1025 | the same article [26] | S3 File of the article | 13 | 1 |
| iJN746 | *Pseudomonas putida*; Nogales *et al.* 2008 [27] | BiGG Models 1.6, `iJN746.json` | 4 | 1 |

**Recon 1.** The article states that the entire content of the model is available from the BiGG site, so the file used is the distribution of its authors. The cycle consists of five transport reactions (figure 3*a*). Two exchangers of cysteine and serine bring sodium into the cell. Sodium leaves together with bicarbonate, and bicarbonate returns in exchange for bilirubin glucuronide. An ATP-driven exporter of bilirubin glucuronide, which the file permits to run backwards, makes ATP when this compound returns to the cytosol. For one assignment of potentials, figure 3*b* shows why at least one reaction cannot run downhill, and figure 3*c* shows the same for many random assignments. In the BiGG 1.6 file of the later human model Recon3D [28] the exporter is irreversible, and the test finds no cycle.

![Figure 3](figures/fig2_recon1_cycle.png)

**Figure 3.** The cycle of five transport reactions in the Recon 1 file makes ATP, and at no assignment of potentials allowed by the premise do all its reactions run downhill. (*a*) One turn of the cycle. Two sodium-coupled amino-acid exchangers bring 2 Na⁺ in. A cotransporter of Na⁺ and 3 HCO₃⁻, run backwards twice, takes 2 Na⁺ and 6 HCO₃⁻ out. An antiporter, run backwards six times, brings 6 HCO₃⁻ in and takes 6 bilirubin glucuronide out. An ATP-driven exporter, run backwards six times, brings 6 bilirubin glucuronide in and makes 6 ATP. (*b*) Rate times Gibbs energy of each reaction, and their sum, for one assignment of chemical potentials. Admissible rates need every term to be negative. The sum equals the Gibbs energy of the 6 ATP made, which is not negative when ATP hydrolysis is not uphill. In this assignment the bicarbonate cotransporter runs uphill. (*c*) Number of uphill reactions in random assignments, each potential drawn uniformly between −100 and 100 kJ/mol with a fixed seed. Of 100,000 assignments, 50,310 meet the premise. Among these, 1, 2, 3, 4 and 5 reactions run uphill in 1,542, 14,756, 25,546, 8,178 and 288 cases, and none has zero. The sample illustrates the theorem, which covers all assignments.

**The two diatom files.** Both cycles have the same mechanism. A shuttle of pyruvate, alanine, a branched-chain amino acid (leucine in iLB1027_lipid, isoleucine in iLB1025) and the related keto acids carries protons out of the mitochondrion, and ATP synthase uses their return.

**iJN746.** The BiGG file gives no formulas for the species of the cycle, so those of the same identifiers in the *Escherichia coli* model iJO1366 were used. For all twelve species they are identical to the formulas and charges in Additional file 8 of the source article. Additional file 9 of that article writes all four reactions with a reversible arrow and the same stoichiometry (it lists ALDD2x_copy2 as ALDD2xr). The published tables thus permit the cycle as well.

#### 4.1.4 Independent evidence and controls

*Recon 1.* Swainston *et al.* [29] compared maximum ATP yields across human models. For Recon 1 they give an infinite yield, with and without oxygen, for each listed carbon source that the model contains. The cycle of figure 3 is a mechanism in the file that permits such a yield.

*The diatom files.* The article reports that the authors "ensured that ATP could not be produced without inputs", tested by maximising the ATP maintenance reaction with the uptake of CO₂ and photons closed [26]. We repeated this test on the deposited files. The maximum flux through the maintenance reaction of each file is 1.0, its upper bound, with CO₂ and photon uptake closed, with all uptake closed, and with every boundary reaction closed. The deposited files therefore permit ATP production without inputs, also when measured with their own reaction. Which bounds were used in the published test is not known to us.

*iJN746.* The supplementary table of Fritzemeier *et al.* [1] gives test values for 65 BiGG models and flags three. One is iJN746, with ATP as the carrier, in agreement with our result. The other two, iND750 and iRC1080, generate other carriers. Recon 1 is listed there without values, and the diatom models were not part of that study.

*Negative control.* We applied the test to a public collection of 5,587 bacterial models [30] built by the program CarveMe [31], which state explicit flux bounds. None was flagged, as expected from a program designed to give models without such cycles.

### 4.2 Cycles of published equilibrium constants

#### 4.2.1 Data and premises

The database Thermodynamics of Enzyme-Catalyzed Reactions (TECRDB) is a collection of apparent equilibrium constants *K*′ [32,33]. We used its re-curated table, which is distributed with the training data of the program equilibrator-estimator [34]. The table has 4,013 records, of which 3,959, for 501 reactions, give *K*′ and a pH. If a set of reactions, run in suitable directions, leaves every amount unchanged, then the product of their constants, each inverted where the reaction runs backwards, must be one.

We listed cycles of three or four reactions with records at matched conditions: temperature within ±2.5 K and pH within ±0.15. If a cycle had records at several conditions, we used only the condition at which the printed constants come closest to closing, which is the choice most favourable to the data. The collection contains 202 such small cycles, of which 39 have records at matched conditions and 26 are distinct.

The records print no uncertainty, so the premise is ours: the true constant of each reaction lies between the smallest and the largest matched record, widened on each side by a factor *f*, and all constants refer to one condition. Disagreement between laboratories on a reaction widens its interval and makes a refusal harder.

#### 4.2.2 The statement

The theorems apply the statement on a spontaneous loop (table 1). Each names a composition at which every reaction of the cycle would run downhill, for all constants within the bounds. The records would then describe a machine that turns for ever and converts nothing, and no values of the species permit this. For the cycle of 2-propanol and homoserine dehydrogenases the library also contains a direct proof from the cycle criterion with bounds, and a proof that the same four records are consistent if each constant may be wrong by a factor 4.

The *closure gap* is the factor by which the product of the constants misses one when the values most favourable to closure are taken from the range of the records. A cycle of *n* reactions, each run once, is refused exactly when its closure gap exceeds *f*ⁿ. The largest refused factor is therefore the *n*-th root of the closure gap.

Of the 26 cycles, 13 are refused at *f* = 1.25, 11 at *f* = 1.5, 6 at *f* = 2 and 4 at *f* = 3. These counts come from exact arithmetic, and the eleven refusals at *f* = 1.5 are also theorems checked by the kernel. [TO DO: optional: generate the four theorems at *f* = 3 as well] Figure 4 shows the largest refused factor of each of the eleven cycles.

![Figure 4](figures/fig4_cycle_factors.png)

**Figure 4.** Largest error factor per constant at which each of the eleven cycles is still refused. The axis is logarithmic, and numbers in brackets are the cycle numbers of tables 5 and 6. Filled circles mark the four cycles still refused at a factor 3, open diamonds the seven refused only at smaller factors. Dashed lines mark the tolerance used in the theorems (1.5) and the factor 3. The shaded band from 1.5 to 2 is the range that the pH window of the matched records can explain alone.

#### 4.2.3 Four cycles refused at a factor 3

Table 5 gives the four cycles with the largest gaps.

**Table 5.** The four cycles that remain refused at *f* = 3. Values in the last column are on a grid of 0.05. Sources are the codes of the database, which begin with the year. A source is listed because a record of it lies on the cycle.

| Cycle (number) | Reactions | *T* (K), pH | Sources | Closure gap | Refused up to *f* |
|---|---|---|---|---|---|
| Glutamate and homoserine dehydrogenases, NAD and NADP (119) | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 38EUL/ADL; 59FRI; 55BLA/WRI3 | 1,746 | 6.45 |
| ATP sulfurylase and pyrophosphatase (12) | ATP + sulfate + H₂O = 2 phosphate + adenosine 5′-phosphosulfate; pyrophosphate + H₂O = 2 phosphate; ATP + sulfate = adenosine 5′-phosphosulfate + pyrophosphate | 303.15, 7.5 | 58WIL/BAN; 74FLO/FLE | 208 | 5.9 |
| Glutamate and glycolate dehydrogenases, NAD and NADP (113) | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; glycolate + NAD = glyoxylate + NADH; the same with NADP | 298.15, 7.88 | 38EUL/ADL; 59FRI; 66CAR/HUL; 55ZEL; 68KOH/JAK2 | 264 | 4.0 |
| Alanine and glutamate dehydrogenases, transaminase (16) | alanine + NAD + H₂O = pyruvate + NADH + ammonia; glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; alanine + 2-oxoglutarate = pyruvate + glutamate | 298.15, 8.0 | 81GRI/CLE; 60PIE/WIA; 38EUL/ADL; 65BUL/HAN | 27.9 | 3.0 |

The cycle of ATP sulfurylase and pyrophosphatase shows the arithmetic. Its first reaction, with *K*′ = 6 × 10⁻⁷, is the sum of the second (*K*′ = 3,120) and the third (*K*′ = 4 × 10⁻⁸). The product of the last two constants is 208 times the first. If each constant may be wrong by a factor 3, the three together can explain a factor of 27, which is too small.

#### 4.2.4 Seven cycles refused only at smaller factors

For a reaction that releases a proton, *K*′ depends on pH, and the window of ±0.15 alone allows a factor of up to about 2 between two correct records. The largest refused factors of the seven cycles in table 6 lie between 1.55 and 2.35, so a difference in pH within the window may explain these refusals, alone or with other unrecorded differences. The four cycles of table 5 fail at factors above this allowance.

**Table 6.** The seven cycles refused at *f* = 1.5 and consistent at *f* = 3. Columns as in table 5.

| Cycle (number) | Reactions | *T* (K), pH | Sources | Closure gap | Refused up to *f* |
|---|---|---|---|---|---|
| Phosphoserine and pyrophosphate hydrolysis (26) | phosphoserine + H₂O = serine + phosphate; pyrophosphate + H₂O = 2 phosphate; pyrophosphate + serine = phosphate + phosphoserine | 310.15, 7.7 | 82GUY/THA; 89ROM/DEM; 82DEM; 84DEM; 72CAG/FRI | 13.8 | 2.35 |
| Glutamate dehydrogenase and glutathione reductase (114) | glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; 2 reduced glutathione + NAD = oxidised glutathione + NADH; the same with NADP | 313.15, 7.0 | 67ENG/DAL; 64ROS/RAP; 68VEE | 23.0 | 2.15 |
| 2-Propanol and homoserine dehydrogenases (199) | 2-propanol + NAD = acetone + NADH; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 80COO/BLA; 03KIN; 55BLA/WRI3 | 14.5 | 1.95 |
| 2-Propanol and 4-hydroxybutanoate dehydrogenases (198) | 2-propanol + NAD = acetone + NADH; the same with NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.0 | 52BUR; 53BUR/WIL; 03KIN; 60NIR/JAK; 85HEA/CHU | 13.3 | 1.9 |
| Lactate and malate dehydrogenases (64) | lactate + NAD = pyruvate + NADH; malate + NAD = oxaloacetate + NADH; lactate + oxaloacetate = malate + pyruvate | 297.15, 7.8 | 37EUL/ADL3; 66BER/MOE; 37EUL/ADL; 52STE/OCH; 69DOL | 6.57 | 1.85 |
| Transhydrogenase and 4-hydroxybutanoate dehydrogenase (54) | NAD + NADPH = NADH + NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.0 | 77VEE/KRU; 60NIR/JAK; 85HEA/CHU | 5.92 | 1.8 |
| Malate dehydrogenase and aspartate transaminase (66) | glutamate + malate + NAD = aspartate + 2-oxoglutarate + NADH; malate + NAD = oxaloacetate + NADH; aspartate + 2-oxoglutarate = oxaloacetate + glutamate | 298.15, 7.4 | 80PET/AMI; 66BER/MOE; 53BUR/WIL; 37EUL/ADL; 53KRE2 | 3.79 | 1.55 |

### 4.3 A printed Gibbs energy against its constant

#### 4.3.1 Five rows of binding tables

At equilibrium the standard Gibbs energy of binding is Δ*G* = *RT* ln *K*<sub>d</sub>. Here *R* is the gas constant, *T* the absolute temperature and *K*<sub>d</sub> the dissociation constant in units of the standard concentration, 1 mol/L. A table that prints both quantities can be checked row by row. The theorems do this for every temperature in a range, so that the result does not depend on a misread temperature, and for every *K*<sub>d</sub> on one side of a generous bound.

The first row of table 7 shows the argument. Its printed constant corresponds to −8.5 kcal/mol, and its printed Δ*G* is −19.8 kcal/mol. The theorem allows any *K*<sub>d</sub> down to 0.1 μM and any temperature up to 373.15 K. Even then Δ*G* cannot be lower than −12.61 kcal/mol. In the last two rows the printed Δ*G* is higher than the constant allows.

**Table 7.** Five rows in which the printed Δ*G* and *K*<sub>d</sub> cannot both be read as describing 1:1 binding at the standard state 1 mol/L. Cells are as printed in the PubMed Central text; energies are in kcal/mol. The bounds on *K*<sub>d</sub> and *T* are premises chosen by us. The theorems use the end of the rounding interval of the printed Δ*G* that lies nearest to the bound and, in the last two rows, also allow for the printed error.

| Source of the row | Printed *K*<sub>d</sub> | Printed Δ*G* | Δ*G* from *K*<sub>d</sub> | Premises of the theorem | Bound on Δ*G* |
|---|---|---|---|---|---|
| Article on KIF2C, PLK1 and BRCA2 [35], first row | 0.48 ± 0.04 μM | −19.8 (20 °C) | −8.5 | *K*<sub>d</sub> ≥ 0.1 μM, *T* ≤ 373.15 K | not below −12.61 |
| Article on cystine and gold nanoparticles [36], set 1 (the source fits a sequential binding model) | 12.2 nM | −67 (25 °C) | −10.8 | *K*<sub>d</sub> ≥ 1 nM, *T* ≤ 373.15 K | not below about −15.57 |
| Article on the E6/E6AP/p53 complex [37], first row | 22.1 ± 4.5 μM | −16.5 (25 °C) | −6.4 | *K*<sub>d</sub> ≥ 10 μM, *T* ≤ 373.15 K | not below −8.90 |
| Article on glycogen protein phosphatase 1 [38], second row | 20.8 ± 2.4 nM | −8.4 ± 0.1 (25 °C) | −10.5 | *K*<sub>d</sub> ≤ 50 nM, *T* ≥ 273.15 K | not above −8.68 |
| Article on the histone chaperone NRP1 [39], row H2A–H2B:NRP1 | 0.1 μM (± 20 %) | −7.1 ± 0.1 (25 °C) | −9.5 | *K*<sub>d</sub> ≤ 0.15 μM, *T* ≥ 273.15 K | not above −8.14 |

Other printed cells help to locate the mismatch in two rows. In the row on cystine and gold nanoparticles the source also prints Δ*H* = −38.9 and −*T*Δ*S* = 28.1. Their sum, −10.8, equals the value expected from *K*<sub>d</sub>, and their difference, −67.0, equals the printed Δ*G*. In the row on the E6/E6AP/p53 complex the printed Δ*G* agrees with the printed Δ*H* = −17.4 and *T*Δ*S* = −0.926, so only the comparison with the constant fails. The same check accepts a consistent row: the first row of the table on glycogen protein phosphatase 1 (*K*<sub>d</sub> = 26.5 nM, Δ*G* = −10.3) is not refused.

[TO DO: state how the five rows were chosen]

#### 4.3.2 Formula and mass, formula and composition

The simplest statements of this kind use only the fact that a formula fixes a mass and a composition. In an earlier screening of open-access articles found by keyword search, an ordinary program checked two such statements in the PubMed Central text. Of 39,008 calculated accurate masses in 2,601 articles, 1,197 in 559 articles do not match the formula beside them under any accepted reading. Of 17,831 calculated elemental analyses in 1,414 articles, 649 in 360 articles are not those of the formula beside them. These findings are results of a program without a Lean proof. Methods and details are given in the supplement. [TO DO: prepare the supplement from the earlier manuscript]

## 5. What the proofs add

Every inconsistency in section 4 was found by ordinary arithmetic before it was proved. The formal statement adds four things.

**Explicit premises.** The refusal of an ATP-generating cycle rests on one assumption, and the theorem names it. The refusal of a cycle of constants rests on the tolerance and on one common condition. A reader who rejects a premise knows exactly which conclusion is lost.

**Quantifiers.** The statements hold for all values of the unknowns. A model cycle is refused for every assignment of chemical potentials that meets the premise, and hence for all concentrations. A binding row is refused for every temperature in the range. The general theorems go further: the ceiling on a coupled yield holds for every network, known or unknown.

**Exact arithmetic.** Numerical solvers work with rounded numbers and a tolerance. In our statements on models the rates are integers, and the balance of every element and of the charge is exact. The conclusions are independent of solver settings.

**Reuse.** The general theorems were proved once. A new example needs only its data, its certificate and its premises, and the same kernel checks it.

## 6. Limitations and related work

### 6.1 Limitations

**Content of a refusal.** The proofs give no numerical result beyond the arithmetic. A refusal does not say which reaction, record or cell should be changed, or why the file or table is as it is. For models, a set of reactions that can form an energy-generating cycle is not necessarily an error of the reconstruction: as Fritzemeier *et al.* note [1], one part of a cycle may be feasible under one condition and the rest under another.

**Reading of published files.** The kernel cannot detect a number that was read wrongly, and the largest risk lies in interpreting a file. Our first run used a repository of source files of the BiGG database from 2019 and flagged eight files, seven of which state no flux bounds. For such files our reader fell back on an attribute that marks a reaction as reversible. For four of the models (iECDH10B, iECIAI1_1343, iSF1195 and iMM1415) the cycle is absent from the database version of the same model, and we withdrew these findings. We now state a refusal only for a file that gives its own bounds. There is a precedent: the exact-arithmetic tool MONGOOSE was used to judge published metabolic models [40], and Ebrahim *et al.* [41] documented that the way in which model files are read affects such verdicts; the authors of the tool replied [42]. [TO DO: read the three works in full and confirm this wording] For Recon 1, the stoichiometry of 154 matched reactions outside the cycle differs between the JSON and SBML files after our matching of species identifiers, and we have not examined these differences.

**Scope of the model test.** We tested only ATP in the cytosol; other energy carriers and the proton gradient remain untested. The four files come from a limited first run, so they give no estimate of how frequent such cycles are. Two results of that run were left out: the model iAT_PLT_636, whose only cycle is a single ATP hydrolysis reaction permitted in both directions, and three of 24 testable files from the BioModels repository, which are copies that we have not compared with the originals. We have not contacted the authors of any model. [TO DO: examine the simulation scripts in the S4 File of the diatom article for changed bounds]

**Conditions of the equilibrium constants.** An apparent constant also depends on ionic strength and on the concentration of free magnesium. These are mostly not recorded, and we corrected for neither them nor pH, so unrecorded conditions may contribute to any of the eleven refusals. The cycles also share records: the reaction of glutamate with NAD, for example, occurs in four of them, so the refusals are not independent.

**Version of record.** The binding rows and the formula statements were taken from PubMed Central and have not been compared with the publisher's version, and the authors of the binding tables have not been contacted. For the binding rows, explanations that we cannot exclude are another binding model or standard state, a constant from another method, a different unit, and a character changed in the conversion of the text. We do not claim that the measurements or conclusions of these articles are in error. The formula statements come from articles that are not a random sample, so their counts are not rates for the literature. [TO DO: compare the five rows with the version of record and read the source articles in full]

**Independence of the checks.** Exact calculation outside Lean and the kernel agree on every example. Reader, search and proofs were, however, written with the same AI assistant (see the declaration below), and nobody has yet repeated the examples independently. [TO DO: an adversarial recomputation of all examples from the raw files by a separate checker]

**Prior art.** Our statements that no published work was found rest on two literature searches with known gaps and, in part, on works that we know only from abstracts or records. The searches did not cover, among others, quality tests of metabolic models and the curation of binding databases.

### 6.2 Related work

*Metabolic models.* The survey of Fritzemeier *et al.* [1] covers many more models and energy carriers than our examples, and it proposes corrections. Recon 2.2 [29] shows how curation of a model can remove an unlimited ATP yield. Our work adds a statement of a single cycle that can be checked independently of a solver.

*Thermodynamic data.* The component-contribution method [8] and eQuilibrator [9] are the right tools when values are needed. Curators of the enzyme data have added missing conditions and corrected errors [43]. A recent preprint examines the relations between equilibrium and kinetic constants for 21 records [44]. We found no published count, with a stated tolerance, of cycles in TECRDB that fail to close.

*Binding data.* The curators of the SCORPIO database annotated entries that fail Δ*G* = Δ*H* − *T*Δ*S* [10]. We found no published count of such failures across articles.

*Characterisation data.* The audit of accurate masses cited in section 1.1 covers the Supporting Information of one journal [11]. For elemental analyses, earlier work compares found with calculated values [45]; we found no published count of calculated values that contradict the printed formula.

*Formal proof.* ATLAS [18] contains formal versions of stoichiometric balance and of the loop law, on which BioCore builds. Another formal development proves results on reaction networks with mass-action kinetics [46]. It assumes a rate law, and BioCore needs none.

## 7. Outlook

Three extensions follow directly.

*Screening of model repositories.* The test of section 4.1 can be applied to whole collections, with other energy carriers and the proton gradient included. The main work lies in the reading of files. Such a screening is a separate study.

*Kinetic models.* A kinetic model implies an equilibrium constant for each reversible reaction. The Wegscheider conditions (table 1) then decide whether the constants of the model are consistent, so the theorem for this check is already in the library.

*Correction to a common pH.* If the equilibrium constants of a cycle are first converted to one pH, the tolerance no longer has to absorb the matching window. This would show how many of the seven cycles of table 6 remain refused.

## 8. Statements

### Ethics

This work used only published articles, databases and model files. It involved no human participants, animals or personal data, and required no ethical approval. [TO DO: author: decision on a courtesy notice to the authors of the four models and of the five table rows]

### Data accessibility

The BioCore library is public in the repository [https://github.com/BogdanDidenko/biocore-lean](https://github.com/BogdanDidenko/biocore-lean). [TO DO: publish the commits that contain the model cycles of section 4.1 and this manuscript] The table of model cycles, with the SHA-256 hash of each file, is `paper/data/model_energy_cycles.csv`, and the table of equilibrium cycles is `paper/data/tecrdb_cycles_recurated.csv`. The reader of model files and the generators of the Lean files are not yet in the repository, and neither are the scripts of the earlier screening. [TO DO: add them, with the scripts that draw the figures, and deposit everything at Zenodo; DOI] The model files are available from the sources given in table 4, and the equilibrium constants at Zenodo [34].

### Declaration of AI use

An AI assistant (Claude, Anthropic) was used throughout this work: to search and read the literature, to write and run the analysis code, to state and prove the Lean theorems, to draw the figures and to draft and revise the text. The author set the questions, chose the direction, and repeatedly corrected both the aims of the study and the standard of rigour applied, including the rule that no external data enter the core of the library and that every example states its premises. All proofs are checked by the Lean kernel, independently of the assistant. The author has reviewed the manuscript and takes responsibility for its content. [TO DO: author to confirm the last sentence before submission]

### Authors' contributions

B.D.: conceptualisation, methodology, supervision of the AI-assisted analysis, validation, writing (review and editing).

### Conflict of interest declaration

The author declares no competing interests.

### Funding

The author received no specific funding for this work.

### Acknowledgements

The author thanks the D. F. Chebotarev Institute of Gerontology of the National Academy of Medical Sciences of Ukraine and Dmytro Krasnienkov, head of its Laboratory of Epigenetics, for access to the Claude subscription used in this research.

## References

1. Fritzemeier CJ, Hartleb D, Szappanos B, Papp B, Lercher MJ. 2017 Erroneous energy-generating cycles in published genome scale metabolic networks: Identification and removal. *PLOS Computational Biology* **13**, e1005494. (doi:10.1371/journal.pcbi.1005494)
2. King ZA, Lu J, Dräger A, Miller P, Federowicz S, Lerman JA, Ebrahim A, Palsson BO, Lewis NE. 2016 BiGG Models: A platform for integrating, standardizing and sharing genome-scale models. *Nucleic Acids Research* **44**, D515–D522. (doi:10.1093/nar/gkv1049)
3. Lieven C, Beber ME, Olivier BG, Bergmann FT, Ataman M, Babaei P, Bartell JA, Blank LM, Chauhan S, Correia K *et al.* 2020 MEMOTE for standardized genome-scale metabolic model testing. *Nature Biotechnology* **38**, 272–276. (doi:10.1038/s41587-020-0446-y)
4. Beard DA, Liang S, Qian H. 2002 Energy Balance for Analysis of Complex Metabolic Networks. *Biophysical Journal* **83**, 79–86. (doi:10.1016/S0006-3495(02)75150-3)
5. Noor E, Lewis NE, Milo R. 2012 A proof for loop-law constraints in stoichiometric metabolic networks. *BMC Systems Biology* **6**, 140. (doi:10.1186/1752-0509-6-140)
6. Gevorgyan A, Poolman MG, Fell DA. 2008 Detection of stoichiometric inconsistencies in biomolecular models. *Bioinformatics* **24**, 2245–2251. (doi:10.1093/bioinformatics/btn425)
7. Jenkinson G, Goutsias J. 2011 Thermodynamically consistent model calibration in chemical kinetics. *BMC Systems Biology* **5**, 64. (doi:10.1186/1752-0509-5-64)
8. Noor E, Haraldsdóttir HS, Milo R, Fleming RMT. 2013 Consistent Estimation of Gibbs Energy Using Component Contributions. *PLoS Computational Biology* **9**, e1003098. (doi:10.1371/journal.pcbi.1003098)
9. Beber ME, Gollub MG, Mozaffari D, Shebek KM, Flamholz AI, Milo R, Noor E. 2022 eQuilibrator 3.0: a database solution for thermodynamic constant estimation. *Nucleic Acids Research* **50**, D603–D609. (doi:10.1093/nar/gkab1106)
10. Olsson TSG, Williams MA, Pitt WR, Ladbury JE. 2008 The Thermodynamics of Protein–Ligand Interaction and Solvation: Insights for Ligand Design. *Journal of Molecular Biology* **384**, 1002–1017. (doi:10.1016/j.jmb.2008.09.073)
11. Christmann M. 2025 What I Learned from Analyzing Accurate Mass Data of 3000 Supporting Information Files. *Organic Letters* **27**, 4–7. (doi:10.1021/acs.orglett.4c03458)
12. de Moura L, Ullrich S. 2021 The Lean 4 Theorem Prover and Programming Language. In *Automated Deduction – CADE 28 (Lecture Notes in Computer Science)*, pp. 625–635. (doi:10.1007/978-3-030-79876-5_37)
13. Bobbin MP, Sharlin S, Feyzishendi P, Dang AH, Wraback CM, Josephson TR. 2024 Formalizing chemical physics using the Lean theorem prover. *Digital Discovery* **3**, 264–280. (doi:10.1039/D3DD00077J)
14. Ugwuanyi ED, Jones CT, Velkey J, Josephson TR. 2026 LeanBET: Formally-verified surface area calculations in Lean. Preprint, arXiv:2605.16169.
15. Gong J, Qiu Z, Ye S, Fei B, Wang Z, Tang BZ. 2026 ChemLean: Machine-Checked Formalisation and Relation Analysis of Chemical Theories in Lean 4. Preprint, arXiv:2612.24774.
16. Feyzishendi P, Hamer S, Huang J, Josephson TR. 2025 Formal Verification of Isothermal Chemical Reactors. Preprint, arXiv:2509.01130.
17. Manoj A, Aiyer A, Lee A, Saini N, Birla P, Datta D. 2026 No Value Is Better Than a Wrong Value: Finding and Handling Erroneous Data in Literature-Mined Datasets for AI. Preprint, arXiv:2610.34642.
18. ATLAS contributors. 2026 ATLAS: a Lean 4 library of formalized mathematics. GitHub repository facebookresearch/atlas-lean. https://github.com/facebookresearch/atlas-lean/tree/5bb0413ff5c4659cb8c3180ebdc4be76e82d3c6a
19. Dvorak M, Kolmogorov V. 2026 Duality theory in linear optimization and its extensions -- formally verified. *Annals of Formalized Mathematics* **2**, 14253. (doi:10.46298/afm.14253)
20. The mathlib Community. 2020 The lean mathematical library. In *Proceedings of the 9th ACM SIGPLAN International Conference on Certified Programs and Proofs*, pp. 367–381. (doi:10.1145/3372885.3373824)
21. Bansal P, Morgat A, Axelsen KB, Muthukrishnan V, Coudert E, Aimo L, Hyka-Nouspikel N, Gasteiger E, Kerhornou A, Neto TB *et al.* 2022 Rhea, the reaction knowledgebase in 2022. *Nucleic Acids Research* **50**, D693–D700. (doi:10.1093/nar/gkab1016)
22. Hucka M, Finney A, Sauro HM, Bolouri H, Doyle JC, Kitano H, Arkin AP, Bornstein BJ, Bray D, Cornish-Bowden A *et al.* 2003 The systems biology markup language (SBML): a medium for representation and exchange of biochemical network models. *Bioinformatics* **19**, 524–531. (doi:10.1093/bioinformatics/btg015)
23. Olivier BG, Bergmann FT. 2018 SBML Level 3 Package: Flux Balance Constraints version 2. *Journal of Integrative Bioinformatics* **15**. (doi:10.1515/jib-2017-0082)
24. Bornstein BJ, Keating SM, Jouraku A, Hucka M. 2008 LibSBML: an API Library for SBML. *Bioinformatics* **24**, 880–881. (doi:10.1093/bioinformatics/btn051)
25. Duarte NC, Becker SA, Jamshidi N, Thiele I, Mo ML, Vo TD, Srivas R, Palsson BØ. 2007 Global reconstruction of the human metabolic network based on genomic and bibliomic data. *Proceedings of the National Academy of Sciences* **104**, 1777–1782. (doi:10.1073/pnas.0610772104)
26. Levering J, Broddrick J, Dupont CL, Peers G, Beeri K, Mayers J, Gallina AA, Allen AE, Palsson BO, Zengler K. 2016 Genome-Scale Model Reveals Metabolic Basis of Biomass Partitioning in a Model Diatom. *PLOS ONE* **11**, e0155038. (doi:10.1371/journal.pone.0155038)
27. Nogales J, Palsson BØ, Thiele I. 2008 A genome-scale metabolic reconstruction of Pseudomonas putida KT2440: iJN746 as a cell factory. *BMC Systems Biology* **2**, 79. (doi:10.1186/1752-0509-2-79)
28. Brunk E, Sahoo S, Zielinski DC, Altunkaya A, Dräger A, Mih N, Gatto F, Nilsson A, Preciat Gonzalez GA, Aurich MK *et al.* 2018 Recon3D enables a three-dimensional view of gene variation in human metabolism. *Nature Biotechnology* **36**, 272–281. (doi:10.1038/nbt.4072)
29. Swainston N, Smallbone K, Hefzi H, Dobson PD, Brewer J, Hanscho M, Zielinski DC, Ang KS, Gardiner NJ, Gutierrez JM *et al.* 2016 Recon 2.2: from reconstruction to model of human metabolism. *Metabolomics* **12**, 109. (doi:10.1007/s11306-016-1051-4)
30. cdanielmachado. [year not available] EMBL GEMs: a collection of genome-scale models for bacterial species. GitHub repository cdanielmachado/embl_gems. https://github.com/cdanielmachado/embl_gems/tree/260d0f1
31. Machado D, Andrejev S, Tramontano M, Patil KR. 2018 Fast automated reconstruction of genome-scale metabolic models for microbial species and communities. *Nucleic Acids Research* **46**, 7542–7553. (doi:10.1093/nar/gky537)
32. Goldberg RN, Tewari YB, Bhat TN. 2004 Thermodynamics of enzyme-catalyzed reactions—a database for quantitative biochemistry. *Bioinformatics* **20**, 2874–2877. (doi:10.1093/bioinformatics/bth314)
33. Goldberg RN, Tewari YB, Bhat TN. 2007 Thermodynamics of Enzyme-Catalyzed Reactions: Part 7—2007 Update. *Journal of Physical and Chemical Reference Data* **36**, 1347–1397. (doi:10.1063/1.2789450)
34. Noor E, Beber ME. 2026 equilibrator-estimator 0.1.0b3: parameters and training data. Version 0.1.0b3. Zenodo. (doi:10.5281/zenodo.25105599)
35. Skobelkina A, Julien M, Jeannin S, Miron S, Egger T, Chaaban R, Bouvignies G, Alghoul E, Ghouil R, Friel C *et al.* 2025 KIF2C condensation concentrates PLK1 and phosphorylated BRCA2 on kinetochore microtubules in mitosis. *Nucleic Acids Research* **53**, gkaf476. (doi:10.1093/nar/gkaf476)
36. Ha E, Kang H, Noh H. 2025 Theranostic Contact Lens for Ocular Cystinosis Utilizing Gold Nanoparticles. *Biosensors* **15**, 16. (doi:10.3390/bios15010016)
37. Martinez-Zapien D, Ruiz FX, Poirson J, Mitschler A, Ramirez J, Forster A, Cousido-Siah A, Masson M, Pol SV, Podjarny A *et al.* 2016 Structure of the E6/E6AP/p53 complex required for HPV-mediated degradation of p53. *Nature* **529**, 541–545. (doi:10.1038/nature16481)
38. Kumar GS, Choy MS, Koveal DM, Lorinsky MK, Lyons SP, Kettenbach AN, Page R, Peti W. 2018 Identification of the substrate recruitment mechanism of the muscle glycogen protein phosphatase 1 holoenzyme. *Science Advances* **4**, eaau6044. (doi:10.1126/sciadv.aau6044)
39. González-Arzola K, Díaz-Quintana A, Rivero-Rodríguez F, Velázquez-Campoy A, De la Rosa MA, Díaz-Moreno I. 2017 Histone chaperone activity of Arabidopsis thaliana NRP1 is blocked by cytochrome c. *Nucleic Acids Research* **45**, 2150–2165. (doi:10.1093/nar/gkw1215)
40. Chindelevitch L, Trigg J, Regev A, Berger B. 2014 An exact arithmetic toolbox for a consistent and reproducible structural analysis of metabolic network models. *Nature Communications* **5**, 4893. (doi:10.1038/ncomms5893)
41. Ebrahim A, Almaas E, Bauer E, Bordbar A, Burgard AP, Chang RL, Dräger A, Famili I, Feist AM, Fleming RMT *et al.* 2015 Do genome-scale models need exact solvers or clearer standards? *Molecular Systems Biology* **11**, 831. (doi:10.15252/msb.20156157)
42. Chindelevitch L, Trigg J, Regev A, Berger B. 2015 Reply to “Do genome-scale models need exact solvers or clearer standards?” *Molecular Systems Biology* **11**, 830. (doi:10.15252/msb.20156548)
43. Du B, Zhang Z, Grubner S, Yurkovich JT, Palsson BO, Zielinski DC. 2018 Temperature-Dependent Estimation of Gibbs Energies Using an Updated Group-Contribution Method. *Biophysical Journal* **114**, 2691–2702. (doi:10.1016/j.bpj.2018.04.030)
44. Simons M, Washburn J. 2026 Auditing Haldane Consistency in Reversible Enzyme Kinetics: A Curated Two-Sided Backbone and a Labeled Fold-Error Benchmark. Preprint, arXiv:2607.02784.
45. Kandioller W, Theiner J, Keppler BK, Kowol CR. 2022 Elemental analysis: an important purity control but prone to manipulations. *Inorganic Chemistry Frontiers* **9**, 412–416. (doi:10.1039/D1QI01379C)
46. Lv H, Ni C, Wang M, He S. 2026 Global Convergence of Detailed Balanced Mass Action Systems. Preprint, arXiv:2610.30808.
