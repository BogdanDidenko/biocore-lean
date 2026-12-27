# BioCore: a Lean library that turns published biochemical data into checkable impossibility statements

[TO DO: author to choose the final title; alternative: "Kernel-checked refusals of published biochemical data from conservation, direction and state functions"]

**Author.** Bohdan Didenko

**Affiliation.** Lviv Polytechnic National University, Lviv, Ukraine

**Corresponding author.** Bohdan Didenko, e-mail: [TO DO: author]; ORCID: [TO DO: author]

## Abstract

Derived statements in biochemistry, such as the flux directions that a metabolic model permits or a set of equilibrium constants, are constrained by three elementary laws: conservation of atoms and charge, the direction of reactions down the Gibbs energy, and the existence of state functions. BioCore is a library for the proof assistant Lean 4 that states these laws as definitions and proves general theorems about them, several as exact criteria. A published object becomes a short statement with exact numbers and declared premises, which the Lean kernel checks for all values of the unknowns. We apply the library to three kinds of object. Four metabolic model files permit cycles that make ATP with nothing taken up; no chemical potentials allow these cycles unless ATP hydrolysis is uphill. Eleven cycles of published enzyme equilibrium constants cannot hold if each constant lies within a factor 1.5 of the range of its records, and five of them fail even at a factor 3. In four rows of binding tables, the printed Gibbs energy cannot follow from the printed constant for one-site binding at the usual standard state. Each proof can be checked without trusting the search that found it.

**Keywords:** proof assistant; thermodynamic consistency; metabolic models; equilibrium constants; conservation laws; data quality

## 1. Introduction

Many statements in the biochemical literature are derived from other data. A genome-scale metabolic model permits some directions of flux and forbids others. A collection of equilibrium constants implies the constants of all combined reactions. A table of binding data prints a Gibbs energy beside the constant from which it follows. Such statements can be tested without repeating an experiment, because elementary laws constrain them. If a set of statements breaks a law, at least one of them, or one of the assumptions made in reading them, does not hold.

### 1.1 Existing checks

Checks of this kind exist in several separate fields, as numerical programs.

For metabolic models, a well-known defect is the *energy-generating cycle*: a set of reactions that charges an energy carrier such as ATP while nothing is taken up. Fritzemeier *et al.* [1] started from 350 published networks in three databases and searched for such cycles for 14 energy metabolites and for the proton gradient. They found them in 68 % of the tested models, with large differences between the databases, and proposed a method of removal. The test suite MEMOTE provides standard tests for such models [2]. A related rule, the *loop law*, states that no net flux can run around a closed cycle of internal reactions [3,4]. Other programs detect sets of reactions that cannot conserve mass [5].

For thermodynamic data, the corresponding rule is that the equilibrium constants around a cycle must multiply to one. In kinetics it is known as the Wegscheider conditions, and it is used in the calibration of kinetic models [6]. Gibbs energies of biochemical reactions are made consistent by fitting them to measured equilibrium constants [7,8]. For calculated accurate masses, a large audit of Supporting Information files exists [9].

These checks share a logical form. Exact or bounded data are combined with a law, and the result is that no values of the unknown quantities satisfy both. The premises of such a result (tolerances, standard states, boundaries of the system, assumed directions) are often settings of a program and are missing from the reported statement.

### 1.2 What a proof assistant can add

A proof assistant is a program in which a mathematical statement and its proof are written in a formal language. A small part of it, the *kernel*, accepts a proof only if every step follows from the axioms. The statement must name its premises, and it says exactly for which values it holds.

The published formal proofs in chemistry that we found concern theory or software. In the proof assistant Lean [10] they cover derivations in chemical physics [11] and, as preprints, the calculation of surface areas [12] and general chemical theory [13]. A preprint on isothermal reactors uses another prover, KeYmaera X [14]. Erroneous values in datasets mined from the literature are the subject of a further preprint [15]. We found no published use of a proof assistant to refute numbers printed in the literature.

### 1.3 Contributions

1. We describe BioCore, a library for Lean 4 that states conservation, direction and state functions as definitions and proves general theorems about them, with "if and only if" where possible (section 2).
2. We describe a route from a published file or table to a small checked statement, and say what must be trusted at each step (section 3).
3. We apply the library to metabolic model files, cycles of enzyme equilibrium constants and rows of binding tables (section 4), and discuss what the formal statements add to the arithmetic behind them (section 5).

BioCore gives known physics a form that can be checked and reused: exact numbers, explicit premises, and conclusions that hold for every value of the unknowns.

## 2. The library

### 2.1 Three laws

**Conservation.** A chemical step changes the amounts of the species by a vector that leaves the total of every chemical element, and the total electric charge, unchanged. This definition needs no list of allowed reactions, so the steps may be reactions that nobody has described.

**Direction.** At fixed temperature and pressure, a reaction with a nonzero net rate runs in the direction in which its Gibbs energy falls. The Gibbs energy of a reaction is computed from the chemical potentials of its species. These potentials are treated as unknown real numbers, or as known within declared bounds.

**State functions.** Enthalpy and Gibbs energy are functions of state. Declared values for reactions, such as reaction enthalpies or logarithms of equilibrium constants, must therefore be differences of values that belong to the species.

Each law enters Lean as the definition of an admissible step, an admissible pattern of rates or admissible data. A theorem then speaks about everything that satisfies the definition, and the axioms of Lean stay as they are.

### 2.2 The main theorems

Some terms are needed. A *cycle* is a combination of reactions that leaves every amount unchanged. A *pattern of rates* is one real number per reaction, positive if the reaction runs forwards, negative if it runs backwards and zero if it does not run. A pattern is *admissible* at given potentials if every running reaction goes down its Gibbs energy. A *certificate* is a short list of numbers from which an impossibility follows by addition and multiplication. A *witness* is a set of values that shows a possibility. We say that data or a pattern are *refused* when it is proved that no values of the unknowns, under the stated premises, agree with them. The word describes numbers and premises only.

Table 1 lists the main theorems, and figure 1 shows which laws they use and where the examples of section 4 apply them. For several theorems the condition is exact: the data are refused if and only if a certificate exists. A verdict is then always possible in principle, with a certificate on one side and a witness on the other.

**Table 1.** Main theorems of the library in plain words. All express known physics or known mathematics. The first column names the laws under which a statement is applied. The certificates for a net change and for balances are statements of linear algebra that hold for any matrix of coefficients; the library applies them to conservation.

| Laws used | Statement | Lean name |
|---|---|---|
| Conservation | **Reachability by conserving steps.** A state can be reached from another by some chain of conserving steps if and only if the totals of all conserved quantities agree. Steps are any balanced changes, and amounts may become negative. | `reflTransGen_chemStep_iff` |
| Conservation | **Unknown reactions.** If a total differs, the state cannot be reached in any system whose steps all conserve; adding unknown reactions of this kind does not change the verdict. | `IsAdmissible.not_reflTransGen` |
| Conservation | **Certificate for an impossible net change.** For a given list of reactions with non-negative extents, a net change is impossible if and only if there is a weighting of the species that no listed reaction increases and that the net change increases (Farkas' lemma). | `not_exists_flux_iff_exists_certificate` |
| Conservation | **Balances known within intervals.** Rates known within intervals are incompatible with linear balances known within intervals if and only if a certificate exists. | `not_exists_within_iff_certificate` |
| Direction | **Loop characterisation.** A pattern of rates is admissible for no chemical potentials if and only if it contains a loop, that is, a nonzero cycle in which each participating reaction runs in the direction given by the pattern. | `excluded_iff_containsLoop` |
| Direction | **Certificates with bounds on potentials.** If each potential is known within an interval, a pattern is admissible for no potentials within the intervals if and only if a certificate exists. | `excludedWithin_iff_certificate` |
| Direction | **Certificates with bounds on activities.** The same for given standard potentials and temperature, when each activity is known within an interval of positive numbers. | `excludedWithinActivities_iff_certificate` |
| Direction, state functions | **Net conversion runs downhill.** If the rates are admissible and not all zero, the net conversion of the whole network has a negative Gibbs energy. | `dotProduct_net_neg` |
| Direction, state functions | **Yield ceiling of a coupled process.** If a running network turns over one unit of a driving conversion together with *y* units of a conversion that is uphill at the given potentials, then *y* is smaller than the Gibbs energy lost by the first divided by that gained by the second. | `yield_lt` |
| Conservation, direction | **Existence of some conserving network.** If each potential is known within an interval, a given nonzero net change is performed, at some potentials within the intervals, by some network of conserving reactions if and only if the change itself conserves and the smallest value of its Gibbs energy within the intervals is negative. No network does more than the change could do in a single step. | `exists_network_iff` |
| State functions | **Cycle criterion for reaction values.** Values declared for reactions come from values of the species if and only if every cycle sums them to zero. | `fromSpeciesValues_iff_cycles` |
| State functions | **Wegscheider conditions.** The same for the logarithms of positive equilibrium constants. | `equilibriumConstants_consistent_iff` |
| State functions | **Cycle criterion with bounds.** If each reaction value is known only within an interval, no species values fit all intervals if and only if, for some cycle, zero lies outside the range of sums that the intervals allow. | `excludedWithin_iff_cycle` |
| Conservation, direction, state functions | **Spontaneous loop against bounded energies.** If there is a composition at which every reaction of a cycle would run downhill, for all reaction energies within their bounds, then no species values give reaction energies within the bounds. | `not_fromSpeciesValuesWithin_of_spontaneous_loop` |
| Direction, state functions | **Closed system.** Assume fixed temperature and pressure, amounts that change only by the reactions, a differentiable Gibbs energy *G* of the amounts whose partial derivatives are the potentials, the law of direction at every later time, and continuity of *G* at the start. Then *G* never increases. | `ClosedSystem.gibbs_antitoneOn` |
| Direction, state functions | **No return.** Under the same assumptions, if the amounts at two times are equal, no reaction ran in between. | `ClosedSystem.no_return` |
| Relation Δ*G* = *RT* ln *K* | **Gibbs energy against its constant.** Let *K* be at least a stated bound, and *R* and *T* at most stated maxima. A Δ*G* below a computed limit equals *RT* ln *K* for no such values. The limit uses ln *K* rounded outwards to a whole number. | `no_temperature_of_too_negative` |
| Relation Δ*G* = *RT* ln *K* | **The mirror statement** for a Δ*G* that is too high, with an upper bound on *K* and minima for *R* and *T*. | `no_temperature_of_too_small` |

![Figure 1](figures/fig3_theorem_map.png)

**Figure 1.** Thirteen statements of the library, the laws that each uses, and the examples that apply them. Each row is a theorem of table 1; the five further rows of that table are variants of these and are left out. A filled circle marks a law that the statement uses, an open circle one that it does not use. In the last row the filled circle stands for the relation between Gibbs energy and equilibrium constant. A square marks the group of examples in section 4 whose refusals follow from the theorem. For the model files, the balance of every reaction is a separate checked statement. For the cycles of constants, conservation enters through the condition that the cycle leaves every amount unchanged.

The library also contains theorems on partial observation of products, whole-number extents, open systems at a steady state, isotope labels and the masses of declared compositions. The loop characterisation and Farkas' lemma rest on proofs imported from the public library ATLAS [16]. BioCore connects them to the definitions above and derives the versions with bounds. Another Lean development proves Farkas' lemma and duality of linear programming in greater generality [17].

### 2.3 Design rules

**No external data in the core.** The core contains no formula of a real molecule, no mass table, no list of reactions and no measured constant. Data enter only in separate modules. An automatic check stops the build if a core module uses such a module.

**Declared premises.** Numerical premises, such as a tolerance or a range of temperature, stand in the theorem or in the definitions of its bounds. Premises of interpretation, such as a standard state, stand in the comment beside the theorem and in table 2. All of them are our choices.

**Exact numbers.** Data enter the statements as integers or fractions. Where a bound has to be rounded, it is rounded outwards, so that rounding can only make a refusal harder.

**Standard axioms only.** The proofs may use only the three standard axioms of Lean (propositional extensionality, choice and the soundness of quotients). A second automatic check stops the build if a theorem depends on another axiom or has an unfinished proof. It covers the core, the data modules and all examples of this article. The current build checks 20,732 theorems in this way, most of them generated statements about single reactions of the Rhea database [18].

**No rate laws.** Where rates appear, only their signs are constrained, so every statement is independent of a kinetic model.

### 2.4 Size and build

BioCore is written for Lean 4.36.0 and version 4.36.0 of the mathematical library Mathlib [19]. The core has 32 modules and 160 named theorems. Beside the core, the repository holds a collection of statements on data copied from public databases, among them 18,601 reactions of Rhea (18,595 balanced and 6 unbalanced), and a set of tests, which includes the examples of section 4. One command builds everything and runs the checks. After the dependencies have been compiled, a clean build takes about 80 s on 16 processor cores. [TO DO: re-measure size and build time at the released commit; these figures were recorded before the model cycles were added] [TO DO: commit identifier]

## 3. From a published object to a theorem

### 3.1 The route

The route has four steps (figure 2).

1. **Reader.** A program reads the published file or the transcribed table and extracts the numbers needed: stoichiometric coefficients, flux bounds, formulas and charges, or printed constants.
2. **Certificate search.** Ordinary software looks for a certificate, for example a cycle, expresses it in exact fractions and checks the arithmetic.
3. **Lean statement.** The data, the declared premises and the certificate are written into a Lean file. For the larger examples a program writes this file.
4. **Kernel.** Lean checks that the certificate proves the statement.

![Figure 2](figures/fig1_route.png)

**Figure 2.** The route from a published object to a kernel-checked statement, and what has to be trusted at each step. Boxes show the steps from left to right; the text under each box says how the step is controlled. Solid blue boxes are trusted. The dashed box, the certificate search, needs no trust, because the kernel rejects a wrong certificate. The comparison with an independent reader, reaction by reaction, refers to the metabolic model files (section 4.1.1).

### 3.2 What has to be trusted

The kernel guarantees that the conclusion follows from the premises. Three other parts are controlled in other ways.

**The reader.** The numbers in the Lean file must be those of the published object. A misread number leads to a correct theorem about the wrong data. We therefore compare the output of the reader with a second, independent reader or with another published form of the same object, and record a hash (a digital fingerprint) of each source file.

**The premises.** Whether a factor 1.5 is a reasonable tolerance, or whether ATP hydrolysis is not uphill, is a question about biochemistry. The theorem shows the premise, and the reader of the article judges it.

**The statement.** The formal statement must match its description in words. For this reason the definitions behind the examples are few, and every statement is described in words in its source file.

## 4. Examples

Table 2 gives an overview. We begin with the model files, which use all three laws and the most data, and end with single table rows.

**Table 2.** The examples and their Lean sources. All files are in the folder `BioCoreTest`. The file `BindingTables.lean` holds a fifth row, which is left out here because its source describes a sequential binding model, to which the one-site premise does not apply.

| Published object | Laws used | Statement refused | Declared premises | Lean file and theorems |
|---|---|---|---|---|
| Recon 1, BiGG file | direction and state functions for the refusal; conservation for the balance of each reaction | the rates of a cycle of 5 reactions | ATP hydrolysis in the cytosol is not uphill | `ModelEnergyCycles.lean`; `conserved`, `rates_allowed`, `net_eq`, `refused` in `Recon1` |
| iLB1027_lipid, file of the source article | the same | the rates of a cycle of 13 reactions | the same | the same four in `ILB1027_lipid` |
| iLB1025, file of the source article | the same | the rates of a cycle of 13 reactions | the same | the same four in `ILB1025` |
| iJN746, BiGG file | the same | the rates of a cycle of 4 reactions | the same | the same four in `IJN746` |
| 11 cycles of enzyme equilibrium constants | state functions and direction; conservation through the closure of the cycle | the constants of each cycle, taken together | each constant within a factor 1.5 (for five cycles also 3) of the range of its matched records; one common condition | `TecrdbLoops.lean`; `refused` and, for five cycles, `refused3` in the namespaces of table 5 |
| 2-propanol and homoserine dehydrogenases, written by hand | the same | the same, with a proof of consistency at a factor 4 | the same | `TecrdbCycles.lean`; `refused`, `refused_by_cycle`, `wide_admissible` |
| 4 rows of binding tables | relation Δ*G* = *RT* ln *K* | the printed Δ*G* together with the printed *K*<sub>d</sub> | standard state 1 mol/L; one binding site; bounds on *K*<sub>d</sub> and *T* (table 6) | `BindingTables.lean`; `brca2_kif2c`, `e6ap_row1`, `gm_pp1_row2`, `h2a_h2b_nrp1` |

### 4.1 Metabolic model files that permit ATP synthesis without inputs

#### 4.1.1 The test and the files

A genome-scale metabolic model lists reactions with their stoichiometry and gives each a lower and an upper bound on its flux. A negative lower bound permits the reaction to run backwards. We closed every reaction that moves matter into or out of the system (exchange, demand and sink reactions) and asked whether the remaining bounds still permit a combination of internal reactions whose only net effect is

ADP + phosphate + H⁺ → ATP + H₂O

in the cytosol. Fritzemeier *et al.* [1] ask the same question for ATP. Three of the four files force a flux: both diatom files give cyclic electron flow a lower bound of 0.3, and the file of iJN746 gives its biomass reaction a lower bound of 1. With the boundary closed, such a file has no steady state at all as deposited. We therefore set every forced minimum flux to zero, here and in the test of the diatom files in section 4.1.3. No reaction of a reported cycle is one of these.

Metabolic models are exchanged in the format SBML [20], whose extension for flux balance carries the flux bounds [21]. The BiGG database [22] also distributes its models in the format JSON, which we used for Recon 1 and iJN746. Our reader gave the same stoichiometry and bounds as the established library libSBML [23] (python-libsbml 5.22.0) for every reaction of the two diatom files (4,456 and 2,156 reactions), of an SBML version of Recon 1 and of four other files. For Recon 1, the bounds in the two formats are identical for all 3,570 reactions matched by identifier, and the five reactions of the cycle agree in bounds and stoichiometry. A separately written program confirmed the reactions, bounds and rates of all four cycles from the source files.

#### 4.1.2 A worked example

For each cycle found, the Lean file holds four statements.

- *Conservation, reaction by reaction.* Each reaction of the cycle conserves every element and the charge, with the formulas and charges of the source.
- *Permitted directions.* The flux bounds read from the file allow the direction of every rate in the cycle.
- *Net effect.* At the stated rates, which are integers, the cycle makes ATP and water from ADP, phosphate and H⁺ and leaves every other amount unchanged.
- *Refusal.* For every assignment of chemical potentials to the species for which ATP hydrolysis in the cytosol is not uphill, these rates are not admissible: at least one reaction of the cycle would not run down its Gibbs energy.

The shortest cycle, in the model iJN746 of *Pseudomonas putida*, shows the argument (table 3).

**Table 3.** The cycle in iJN746, each reaction written in the direction in which it runs in the cycle. Each runs once.

| Identifier in the file | Step |
|---|---|
| ALDD2x_copy2, backwards | acetate + NADH + 2 H⁺ → acetaldehyde + NAD⁺ + H₂O |
| ACALD, forwards | acetaldehyde + CoA + NAD⁺ → acetyl-CoA + NADH + H⁺ |
| PTAr, forwards | acetyl-CoA + phosphate → acetyl phosphate + CoA |
| ACKr, backwards | acetyl phosphate + ADP → acetate + ATP |
| **Sum** | **ADP + phosphate + H⁺ → ATP + H₂O** |

Because Gibbs energy is a state function, the Gibbs energies of the four steps add up to that of the sum. If every step ran downhill, the sum would run downhill as well, and ATP hydrolysis, its reverse, would be uphill. This contradicts the premise. In the library, this step is the theorem that a net conversion runs downhill. The premise on ATP is needed: an energy-generating cycle changes ATP, so it is no closed loop, and the loop characterisation alone leaves it possible.

Listing 1 shows the complete statement for this cycle. Admissibility depends only on the signs of the rates, so the refusal covers every set of rates with these directions. The potential of an ion in a compartment can include its electrical term, so for cycles that cross a membrane the result holds at any membrane potential.

**Listing 1.** The refusal for iJN746 as it stands in the Lean file, with proofs and comments omitted and line breaks added. Rows of the matrix are the twelve species (acetate, acetaldehyde, acetyl-CoA, acetyl phosphate, ADP, ATP, CoA, water, H⁺, NAD⁺, NADH, phosphate); columns are the four reactions as the file writes them. The letter μ stands for the chemical potentials. The hypothesis `hATP` is the premise: the net conversion, ATP synthesis, does not have a negative Gibbs energy. The sign `¬` means "not".

```lean
def stoich : Matrix (Fin 12) (Fin 4) ℤ :=
  !![1, 0, -1, 0; -1, -1, 0, 0; 0, 1, 0, -1; 0, 0, 1, 1; 0, 0, 1, 0; 0, 0, -1, 0;
     0, -1, 0, 1; -1, 0, 0, 0; 2, 1, 0, 0; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, 0, -1]

def rates : Fin 4 → ℤ := ![-1, 1, -1, 1]
def lower : Fin 4 → ℤ := ![-999999, -999999, -999999, -999999]
def upper : Fin 4 → ℤ := ![999999, 999999, 999999, 999999]
def net : Fin 12 → ℤ := ![0, 0, 0, 0, -1, 1, 0, 1, -1, 0, 0, -1]

theorem rates_allowed :
    ∀ j, (rates j < 0 → lower j < 0) ∧ (0 < rates j → 0 < upper j)

theorem net_eq : stoich *ᵥ rates = net

theorem refused (μ : Fin 12 → ℝ) (hATP : 0 ≤ (fun i => (net i : ℝ)) ⬝ᵥ μ) :
    ¬ Admissible (stoich.map (Int.cast : ℤ → ℝ)) μ (fun j => (rates j : ℝ))
```

#### 4.1.3 Four model files

Table 4 lists the four files.

**Table 4.** Model files that permit an ATP-generating cycle. "ATP per turn" refers to the integer rates in the Lean file.

| Model | Organism and source article | File used | Reactions in the cycle | ATP per turn |
|---|---|---|---|---|
| Recon 1 | human; Duarte *et al.* 2007 [24] | BiGG Models 1.6, `RECON1.json`; the article names the BiGG site as the source of the model | 5 | 6 |
| iLB1027_lipid | the diatom *Phaeodactylum tricornutum*; Levering *et al.* 2016 [25] | S3 File of the article | 13 | 1 |
| iLB1025 | the same article [25] | S3 File of the article | 13 | 1 |
| iJN746 | *Pseudomonas putida*; Nogales *et al.* 2008 [26] | BiGG Models 1.6, `iJN746.json` | 4 | 1 |

**Recon 1.** The cycle consists of five transport reactions (figure 3*a*). Two exchangers of cysteine and serine bring sodium into the cell. Sodium leaves together with bicarbonate, and bicarbonate returns in exchange for bilirubin glucuronide. An ATP-driven exporter of bilirubin glucuronide, which the file permits to run backwards, makes ATP when this compound returns to the cytosol. For one assignment of potentials, figure 3*b* shows why at least one reaction cannot run downhill, and figure 3*c* shows the same for many random assignments. Swainston *et al.* [27] compared maximum ATP yields across human models. For Recon 1 they give an infinite yield, with and without oxygen, for each listed carbon source that the model contains; a file with the cycle of figure 3 permits such a yield. In the BiGG file of the later human model Recon3D [28] the exporter is irreversible, and the test finds no cycle.

![Figure 3](figures/fig2_recon1_cycle.png)

**Figure 3.** The cycle of five transport reactions in the Recon 1 file makes ATP, and at no assignment of potentials allowed by the premise do all its reactions run downhill. (*a*) One turn of the cycle. Two sodium-coupled amino-acid exchangers, which the file permits only forwards, bring 2 Na⁺ in. A cotransporter of Na⁺ and 3 HCO₃⁻, run backwards twice, takes 2 Na⁺ and 6 HCO₃⁻ out. An antiporter, run backwards six times, brings 6 HCO₃⁻ in and takes 6 bilirubin glucuronide out. An ATP-driven exporter, run backwards six times, brings 6 bilirubin glucuronide in and makes 6 ATP. (*b*) Rate times Gibbs energy of each reaction, in kJ per turn of the cycle, and their sum, for one assignment of chemical potentials. Admissible rates need every term to be negative. The sum equals the Gibbs energy of the 6 ATP made, which is not negative when ATP hydrolysis is not uphill. In this assignment the bicarbonate cotransporter runs uphill. (*c*) Number of uphill reactions in random assignments, each potential drawn uniformly between −100 and 100 kJ/mol with a fixed seed. Of 100,000 assignments, 50,310 meet the premise. Among these, 1, 2, 3, 4 and 5 reactions run uphill in 1,542, 14,756, 25,546, 8,178 and 288 cases, and none has zero. The sample illustrates the theorem, which covers all assignments.

**The two diatom files.** Both cycles have the same mechanism. A shuttle of pyruvate, alanine, a branched-chain amino acid (leucine in iLB1027_lipid, isoleucine in iLB1025) and the related keto acids carries protons out of the mitochondrion, and ATP synthase uses their return. The article reports that the authors "ensured that ATP could not be produced without inputs", tested by maximising the ATP maintenance reaction with the uptake of CO₂ and photons closed [25]. We repeated this test on the deposited files with the forced electron flow set to zero. The maximum flux through the maintenance reaction of each file is 1.0, its upper bound, with CO₂ and photon uptake closed, with all uptake closed, and with every boundary reaction closed. The deposited files therefore permit ATP production without inputs, also when it is measured with their own reaction. Which bounds were used in the published test is not known to us. [TO DO: examine the simulation scripts in the S4 File of the article for changed bounds]

**iJN746.** The BiGG file gives formulas but no charges, so the charges are those of the same identifiers in the *Escherichia coli* model iJO1366. For all twelve species, formulas and charges are identical to those in Additional file 8 of the source article. Additional file 9 of that article writes all four reactions with a reversible arrow and the same stoichiometry, so the published tables permit the cycle as well. The supplementary table of Fritzemeier *et al.* [1] agrees: energy-generating cycles are flagged in 3 of the 65 BiGG models with test values, and iJN746 is the one of these that generates ATP.

#### 4.1.4 A control collection

We applied the same test to a public collection of 5,587 bacterial models [29] built by the program CarveMe [30], which state explicit flux bounds. None was flagged.

### 4.2 Cycles of published equilibrium constants

#### 4.2.1 Data, matching and tolerance

The database Thermodynamics of Enzyme-Catalyzed Reactions is a collection of apparent equilibrium constants *K*′ [31,32]. We used its re-curated table, which is distributed with the training data of the program equilibrator-estimator [33]. Of its 4,013 records, 3,975 give an apparent equilibrium constant, a pH and a temperature. They belong to 500 reactions when a reaction and its reverse count once.

We looked for sets of three or four different reactions that sum to zero when each runs once, forwards or backwards, and that contain no smaller cycle. There are 164 such cycles, 40 of three reactions and 124 of four. The product of the constants around a cycle, each inverted where the reaction runs backwards, must be one.

The constants of a cycle can be compared only at one common condition. A condition is the temperature and pH of a record of the cycle, and the records of each reaction within 2.5 K and 0.15 pH units of it (limits included) are matched to it. For 28 cycles there is at least one condition at which every reaction has a matched record. Where several conditions qualify, we used the one at which the constants come closest to closing, which is the choice most favourable to the data. The interval of a reaction runs from its smallest to its largest matched constant, so disagreement between laboratories widens the interval and makes a refusal harder.

The records print no uncertainty. As a premise, the true constant of each reaction lies in its interval, widened on each side by a *tolerance factor*. We use two values, 1.5 and 3. For a constant that depends on one proton, a pH difference of 0.15 changes it by a factor 10<sup>0.15</sup> = 1.41. The tolerance 1.5 covers this, and the tolerance 3 covers it together with a further factor of about 2.1 of experimental error.

The *closure gap* of a cycle is the factor by which the product of the constants misses one when the most favourable value is taken from each interval. A cycle of *n* reactions is refused exactly when its closure gap exceeds the *n*-th power of the tolerance factor. The *largest refused factor* is therefore the *n*-th root of the closure gap.

#### 4.2.2 A worked example, refused and consistent

Four records at 298.15 K and pH 7.9 to 8.02 show both sides of a verdict. For the oxidation of 2-propanol to acetone, *K*′ is 0.53 with NAD and 0.551 with NADP. For the oxidation of homoserine to aspartate 4-semialdehyde, it is 0.0088 with NAD and 0.00063 with NADP. Oxidising 2-propanol with NADP and homoserine with NAD has the same net effect as the opposite pairing, so the two products of constants must be equal. The records give 0.551 × 0.0088 and 0.53 × 0.00063, which differ by a factor 14.5.

Four constants, each uncertain by a factor 1.5, can absorb a factor 1.5⁴ = 5.1. The records are therefore refused at this tolerance. The library proves this in two ways: from the exact cycle criterion with bounds, and from the theorem on a spontaneous loop. The second proof has a physical reading. It names a composition at which every reaction of the cycle would run downhill, for all constants within the bounds, so the records would describe a cycle that runs spontaneously without net conversion.

At a tolerance factor of 4 the verdict changes. A checked witness, one value for each species, reproduces all four constants within the wider bounds.

#### 4.2.3 Eleven refused cycles

Of the 28 cycles, 13 are refused at a tolerance factor of 1.25, 11 at 1.5, 6 at 2 and 5 at 3. Each of the eleven refusals at 1.5 is a theorem of the form just described, and each of the five at 3 has a second theorem for that factor. Table 5 and figure 4 show the eleven cycles.

**Table 5.** The eleven cycles refused at a tolerance factor of 1.5, ordered by the largest refused factor. The first five are also refused at 3. Sources are the codes of the database, which begin with the year. "Records" counts the matched records of all reactions of the cycle.

| Cycle and its reactions | *T* (K), pH | Records | Sources | Closure gap | Largest refused factor | Lean namespace |
|---|---|---|---|---|---|---|
| **Glutamate and homoserine dehydrogenases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 6 | 38EUL/ADL; 55BLA/WRI3; 59FRI | 898 | 5.47 | `Cycle54` |
| **ATP hydrolysis, adenylate kinase and two ADP-glucose reactions.** ATP + H₂O = ADP + phosphate; 2 ADP = AMP + ATP; ADP-glucose + H₂O = glucose 1-phosphate + AMP; ADP + glucose 1-phosphate = ADP-glucose + phosphate | 297.15, 7.0 | 8 | 00ROD/BAR; 06MCC/ARA; 61ATK/BUR; 83KHO/KAR; 85FAG/DEW; 91TEW/GOL2 | 509 | 4.75 | `Cycle26` |
| **ATP sulfurylase, pyrophosphatase and their sum.** ATP + sulfate = adenosine 5′-phosphosulfate + pyrophosphate; pyrophosphate + H₂O = 2 phosphate; ATP + sulfate + H₂O = 2 phosphate + adenosine 5′-phosphosulfate | 303, 7.4 | 7 | 58WIL/BAN; 74FLO/FLE; 86DAL/REN | 65.3 | 4.03 | `Cycle29` |
| **Glutamate dehydrogenases and glyoxylate reductases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; glycolate + NAD = glyoxylate + NADH; the same with NADP | 298.15, 7.92 | 17 | 38EUL/ADL; 55ZEL; 59FRI; 66CAR/HUL; 68KOH/JAK2 | 92.9 | 3.10 | `Cycle48` |
| **Alanine and glutamate dehydrogenases, alanine transaminase.** Alanine + NAD + H₂O = pyruvate + NADH + ammonia; glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; alanine + 2-oxoglutarate = pyruvate + glutamate | 298.15, 7.9 | 7 | 38EUL/ADL; 60PIE/WIA; 65BUL/HAN; 81GRI/CLE | 27.9 | 3.03 | `Cycle40` |
| **Phosphoserine and pyrophosphate hydrolysis.** Pyrophosphate + H₂O = 2 phosphate; phosphoserine + H₂O = serine + phosphate; pyrophosphate + serine = phosphate + phosphoserine | 308.15, 7.8 | 70 | 72CAG/FRI; 82DEM; 84DEM; 89ROM/DEM | 13.8 | 2.40 | `Cycle77` |
| **2-Propanol and homoserine dehydrogenases, NAD and NADP.** 2-Propanol + NAD = acetone + NADH; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15, 7.9 | 4 | 03KIN; 55BLA/WRI3; 80COO/BLA | 14.5 | 1.95 | `Cycle154` |
| **Transhydrogenase and 4-hydroxybutanoate dehydrogenases.** NADH + NADP = NAD + NADPH; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 6.99 | 3 | 60NIR/JAK; 77VEE/KRU; 85HEA/CHU | 5.92 | 1.81 | `Cycle122` |
| **2-Propanol and 4-hydroxybutanoate dehydrogenases.** 2-Propanol + NAD = acetone + NADH; the same with NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15, 7.14 | 10 | 03KIN; 52BUR; 53BUR/WIL; 60NIR/JAK; 85HEA/CHU | 7.44 | 1.65 | `Cycle153` |
| **Glutamate dehydrogenases and glutathione reductases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; 2 reduced glutathione + NAD = oxidised glutathione + NADH; the same with NADP | 311.15, 6.9 | 7 | 63SCO/DUN; 64ROS/RAP; 67ENG/DAL; 68VEE | 7.11 | 1.63 | `Cycle49` |
| **Malate dehydrogenase and aspartate transaminase.** Glutamate + malate + NAD = aspartate + 2-oxoglutarate + NADH; malate + NAD = oxaloacetate + NADH; aspartate + 2-oxoglutarate = oxaloacetate + glutamate | 298.15, 7.37 | 4 | 37EUL/ADL; 53KRE2; 66BER/MOE; 80PET/AMI | 3.79 | 1.56 | `Cycle127` |

![Figure 4](figures/fig4_cycle_factors.png)

**Figure 4.** Largest error factor per constant at which each of the eleven cycles is still refused, on a logarithmic axis. Filled circles mark the five cycles refused beyond a factor 3, open diamonds the six refused only at smaller factors. Dashed lines mark the two tolerance factors for which theorems are proved, 1.5 and 3. The shaded band from 1 to 1.41 is what the pH window of the matched records allows per constant, for a reaction that exchanges one proton.

The cycle of ATP sulfurylase and pyrophosphatase shows how the intervals work. The four matched constants for the hydrolysis of pyrophosphate run from 980 to 3,300. The most favourable of them, 980, multiplied by 4 × 10⁻⁸ for the sulfurylase, is still 65 times the recorded constant of the summed reaction, 6 × 10⁻⁷. Three constants, each uncertain by a factor 3, can absorb only a factor of 27.

A wide spread of records does not prevent a refusal. In the cycle of glutamate dehydrogenases and glyoxylate reductases, the eight matched constants of the reaction of glycolate with NAD span a factor of about 560, and the cycle still fails. This cycle and that of alanine and glutamate dehydrogenases exceed the factor 3 by a small margin, 3 % and 1 %.

### 4.3 A printed Gibbs energy against its constant

#### 4.3.1 Four rows of binding tables

At equilibrium the standard Gibbs energy of binding is Δ*G* = *RT* ln *K*<sub>d</sub>. Here *R* is the gas constant, *T* the absolute temperature and *K*<sub>d</sub> the dissociation constant in units of the standard concentration, 1 mol/L. A table that prints both quantities can be checked row by row. Each theorem states that, for every *K*<sub>d</sub> at least (or at most) a stated bound and every temperature in a stated range, *RT* ln *K*<sub>d</sub> differs from the Gibbs energy of the row. The result therefore does not depend on the exact temperature or on the last digits of the constant.

The first row of table 6 shows the argument. Its printed constant corresponds to −8.5 kcal/mol, and its printed Δ*G* is −19.8 kcal/mol. The theorem allows any *K*<sub>d</sub> down to 0.1 μM and any temperature up to 373.15 K. The certificate shows that Δ*G* then stays above −12.61 kcal/mol. In the last two rows the printed Δ*G* is higher than the constant allows.

**Table 6.** Four rows in which the printed Δ*G* and *K*<sub>d</sub> cannot both be read as describing one-site binding at the standard state 1 mol/L. Cells are as printed in the PubMed Central text; energies are in kcal/mol. The bound on Δ*G* is that of the certificate, which leaves a margin beyond the limit that follows from the premises. The value in the theorem is the end of the rounding interval of the printed Δ*G* that lies nearest to the bound, in the last two rows after allowing for the printed error. The printed value lies further from the bound on the refused side, so the same inequality excludes it.

| Source of the row | Printed *K*<sub>d</sub> | Printed Δ*G* | Δ*G* from *K*<sub>d</sub> | Premises of the theorem | Bound on Δ*G* | Value in the theorem |
|---|---|---|---|---|---|---|
| Article on KIF2C, PLK1 and BRCA2 [34], first row | 0.48 ± 0.04 μM | −19.8 (20 °C) | −8.5 | *K*<sub>d</sub> ≥ 0.1 μM, *T* ≤ 373.15 K | not below −12.61 | −19.75 |
| Article on the E6/E6AP/p53 complex [35], first row | 22.1 ± 4.5 μM | −16.5 (25 °C) | −6.4 | *K*<sub>d</sub> ≥ 10 μM, *T* ≤ 373.15 K | not below −8.90 | −16.45 |
| Article on glycogen protein phosphatase 1 [36], second row | 20.8 ± 2.4 nM | −8.4 ± 0.1 (25 °C) | −10.5 | *K*<sub>d</sub> ≤ 50 nM, *T* ≥ 273.15 K | not above −8.68 | −8.55 |
| Article on the histone chaperone NRP1 [37], row H2A–H2B:NRP1 | 0.1 μM (± 20 %) | −7.1 ± 0.1 (25 °C) | −9.5 | *K*<sub>d</sub> ≤ 0.15 μM, *T* ≥ 273.15 K | not above −8.14 | −7.25 |

Other printed cells help to locate the mismatch in the row on the E6/E6AP/p53 complex. Its printed Δ*G* agrees with the printed Δ*H* = −17.4 and *T*Δ*S* = −0.926, so the mismatch lies between these three cells and the constant. The first row of the table on glycogen protein phosphatase 1 (*K*<sub>d</sub> = 26.5 nM, Δ*G* = −10.3) is an example of a consistent row: the constant gives −10.3 at 25 °C, and the condition for a refusal is not met.

[TO DO: state how the four rows were chosen]

#### 4.3.2 Formula and mass, formula and composition

The simplest statements of this kind use only the fact that a formula fixes a mass and a composition. In an earlier screening of open-access articles found by keyword search, an ordinary program, without Lean, checked two such statements in the PubMed Central text. Of 39,008 calculated accurate masses in 2,601 articles, 1,197 in 559 articles do not match the formula beside them under any accepted reading. Of 17,831 calculated elemental analyses in 1,414 articles, 649 in 360 articles are not those of the formula beside them. Methods and details are given in the supplement. [TO DO: prepare the supplement from the earlier manuscript]

## 5. What the proofs add

The inconsistencies of section 4 were found by arithmetic. The formal statement adds four things to it.

**Explicit premises.** Beyond the laws and the data read from the file, the refusal of an ATP-generating cycle rests on one assumption, and the theorem names it. A reader who rejects a premise knows exactly which conclusion is lost.

**Quantifiers.** A numerical test reports one solution or one failed optimisation. The refusal of a model cycle covers every assignment of potentials that meets the premise, and hence all concentrations. The general theorems go further: the ceiling on a coupled yield holds for every network, known or unknown.

**Exact arithmetic.** Flux analysis commonly uses solvers with rounded numbers and a tolerance, although exact tools exist [38]. In our statements on models the rates are integers and all balances are exact, so the conclusions are independent of solver settings.

**Reuse.** The general theorems were proved once. A new example needs only its data, its certificate and its premises. The eleven cycles of section 4.2 share one theorem, and a program writes their Lean file.

## 6. Limitations and related work

### 6.1 Limitations

**Meaning of a refusal.** A refusal locates an inconsistency in a set of data; finding its cause needs the source. For models, a set of reactions that can form an energy-generating cycle is not necessarily an error of the reconstruction. As Fritzemeier *et al.* note [1], one part of a cycle may be feasible under one condition and the rest under another.

**Reading of published files.** The largest risk lies in interpreting a file. Our first run used a 2019 repository of source files of the BiGG database and flagged eight files, seven of which state no flux bounds; for these, our reader fell back on an attribute that marks a reaction as reversible. In four cases the cycle is absent from the database version of the same model, and we withdrew these findings. A refusal is now stated only for a file that gives its own bounds. There is a precedent: the use of the exact-arithmetic tool MONGOOSE [38] on published models led to a debate on whether such models need exact solvers or clearer standards [39,40]. [TO DO: read the three works in full and confirm this wording] For Recon 1, the stoichiometry of 154 matched reactions outside the cycle differs between the JSON and SBML files after our matching of species identifiers; the cause is open.

**Scope of the model test.** The test covers ATP in the cytosol only, without other energy carriers or the proton gradient. The four files come from a limited first run and give no estimate of how frequent such cycles are. [TO DO: list in the supplement all files tested, with the outcome of each]

**Conditions and independence of the equilibrium constants.** Apparent constants also depend on ionic strength and free magnesium, which are mostly not recorded and are not corrected for. The constants are used as the database gives them. [TO DO: check conventions and units in the original articles for the five cycles refused at a factor 3] The cycles share records: the same three constants for glutamate with NAD, from one source, enter three of these five.

**Version of record.** The binding rows and the formula statements were taken from PubMed Central and await comparison with the publisher's version. For the binding rows, other explanations remain possible: a different binding model, standard state or unit, a constant from another method, or a character changed in the conversion of the text. The articles with formula statements are not a random sample, so the counts are not rates for the literature. [TO DO: compare the four rows with the version of record and read the source articles in full]

**Independence of the checks.** The model cycles were recomputed from the source files, and the arithmetic of the binding rows from the printed cells, with separately written code. That code came from the same AI assistant as the reader, the search and the proofs, and nobody has yet repeated the examples independently. [TO DO: repeat this recomputation for the final list of cycles of equilibrium constants]

**Prior art.** Statements that no published work was found rest on two literature searches, which did not cover quality tests of metabolic models or the curation of binding databases.

### 6.2 Related work

*Metabolic models.* Corrected reconstructions show the constructive side of the same problem: Recon 2.2 [27] gives finite ATP yields where its predecessors gave infinite ones. BioCore adds a statement about a single cycle that can be checked independently of a solver.

*Thermodynamic data.* An updated group-contribution method estimates Gibbs energies at different temperatures [41]. A recent preprint audits Haldane relations, which connect the kinetic constants of an enzyme with its equilibrium constant [42]. We found no published count, with a stated tolerance, of cycles in the enzyme database that fail to close.

*Binding and characterisation data.* The thermodynamics of protein–ligand binding has been analysed across many complexes [43], and elemental analysis has been discussed as a purity control that is open to manipulation [44]. We found no published count of binding tables whose entries contradict each other, and none of calculated elemental analyses that contradict the printed formula.

*Formal proof.* Beside the parts that BioCore uses, ATLAS [16] contains formal versions of stoichiometric balance and of the loop law. Another formal development proves convergence results for reaction networks with mass-action kinetics [45].

## 7. Outlook

Three extensions follow directly.

*Screening of model repositories.* The test of section 4.1 can be applied to whole collections, with other energy carriers and the proton gradient included.

*Kinetic models.* A kinetic model implies an equilibrium constant for each reversible reaction. The Wegscheider conditions (table 1) then decide whether the constants of the model are consistent, so the theorem for this check is already in the library.

*Correction to a common pH.* If the equilibrium constants of a cycle are first converted to one pH, the tolerance no longer has to absorb the matching window. This would show how many of the six cycles refused only below a factor 3 can be refused with a smaller allowance for error.

## 8. Statements

### Ethics

This work used only published articles, databases and model files. It involved no human participants, animals or personal data, and required no ethical approval. The authors of the models and of the binding tables have not been contacted. [TO DO: author: decision on a courtesy notice to them]

### Data accessibility

The BioCore library is public in the repository [https://github.com/BogdanDidenko/biocore-lean](https://github.com/BogdanDidenko/biocore-lean). [TO DO: publish the commits that contain the examples of section 4 and this manuscript] The table of model cycles, with the SHA-256 hash of each file, is `paper/data/model_energy_cycles.csv`. The eleven refused cycles of equilibrium constants are in `paper/data/tecrdb_cycles_refused.csv`, and all 28 cycles with a matched condition in `paper/data/tecrdb_cycles_all_matched.csv`; the records used, and the hash of the source archive, are listed in `BioCoreTest/TecrdbLoops.lean`. The reader of model files, the generators of the Lean files and the scripts of the earlier screening are not yet in the repository. [TO DO: add them, with the scripts that draw the figures, and deposit everything at Zenodo; DOI] The model files are available from the sources given in table 4, and the equilibrium constants at Zenodo [33].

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
2. Lieven C, Beber ME, Olivier BG, Bergmann FT, Ataman M, Babaei P, Bartell JA, Blank LM, Chauhan S, Correia K *et al.* 2020 MEMOTE for standardized genome-scale metabolic model testing. *Nature Biotechnology* **38**, 272–276. (doi:10.1038/s41587-020-0446-y)
3. Beard DA, Liang S, Qian H. 2002 Energy Balance for Analysis of Complex Metabolic Networks. *Biophysical Journal* **83**, 79–86. (doi:10.1016/S0006-3495(02)75150-3)
4. Noor E, Lewis NE, Milo R. 2012 A proof for loop-law constraints in stoichiometric metabolic networks. *BMC Systems Biology* **6**, 140. (doi:10.1186/1752-0509-6-140)
5. Gevorgyan A, Poolman MG, Fell DA. 2008 Detection of stoichiometric inconsistencies in biomolecular models. *Bioinformatics* **24**, 2245–2251. (doi:10.1093/bioinformatics/btn425)
6. Jenkinson G, Goutsias J. 2011 Thermodynamically consistent model calibration in chemical kinetics. *BMC Systems Biology* **5**, 64. (doi:10.1186/1752-0509-5-64)
7. Noor E, Haraldsdóttir HS, Milo R, Fleming RMT. 2013 Consistent Estimation of Gibbs Energy Using Component Contributions. *PLoS Computational Biology* **9**, e1003098. (doi:10.1371/journal.pcbi.1003098)
8. Beber ME, Gollub MG, Mozaffari D, Shebek KM, Flamholz AI, Milo R, Noor E. 2022 eQuilibrator 3.0: a database solution for thermodynamic constant estimation. *Nucleic Acids Research* **50**, D603–D609. (doi:10.1093/nar/gkab1106)
9. Christmann M. 2025 What I Learned from Analyzing Accurate Mass Data of 3000 Supporting Information Files. *Organic Letters* **27**, 4–7. (doi:10.1021/acs.orglett.4c03458)
10. de Moura L, Ullrich S. 2021 The Lean 4 Theorem Prover and Programming Language. In *Automated Deduction – CADE 28 (Lecture Notes in Computer Science)*, pp. 625–635. (doi:10.1007/978-3-030-79876-5_37)
11. Bobbin MP, Sharlin S, Feyzishendi P, Dang AH, Wraback CM, Josephson TR. 2024 Formalizing chemical physics using the Lean theorem prover. *Digital Discovery* **3**, 264–280. (doi:10.1039/D3DD00077J)
12. Ugwuanyi ED, Jones CT, Velkey J, Josephson TR. 2026 LeanBET: Formally-verified surface area calculations in Lean. Preprint, arXiv:2605.16169.
13. Gong J, Qiu Z, Ye S, Fei B, Wang Z, Tang BZ. 2026 ChemLean: Machine-Checked Formalisation and Relation Analysis of Chemical Theories in Lean 4. Preprint, arXiv:2612.24774.
14. Feyzishendi P, Hamer S, Huang J, Josephson TR. 2025 Formal Verification of Isothermal Chemical Reactors. Preprint, arXiv:2509.01130.
15. Manoj A, Aiyer A, Lee A, Saini N, Birla P, Datta D. 2026 No Value Is Better Than a Wrong Value: Finding and Handling Erroneous Data in Literature-Mined Datasets for AI. Preprint, arXiv:2610.34642.
16. ATLAS contributors. 2026 ATLAS: a Lean 4 library of formalized mathematics. GitHub repository facebookresearch/atlas-lean. https://github.com/facebookresearch/atlas-lean/tree/5bb0413ff5c4659cb8c3180ebdc4be76e82d3c6a [TO DO: reference not verified; the repository gives no official citation form]
17. Dvorak M, Kolmogorov V. 2026 Duality theory in linear optimization and its extensions -- formally verified. *Annals of Formalized Mathematics* **2**, 14253. (doi:10.46298/afm.14253)
18. Bansal P, Morgat A, Axelsen KB, Muthukrishnan V, Coudert E, Aimo L, Hyka-Nouspikel N, Gasteiger E, Kerhornou A, Neto TB *et al.* 2022 Rhea, the reaction knowledgebase in 2022. *Nucleic Acids Research* **50**, D693–D700. (doi:10.1093/nar/gkab1016)
19. The mathlib Community. 2020 The lean mathematical library. In *Proceedings of the 9th ACM SIGPLAN International Conference on Certified Programs and Proofs*, pp. 367–381. (doi:10.1145/3372885.3373824)
20. Hucka M, Finney A, Sauro HM, Bolouri H, Doyle JC, Kitano H, Arkin AP, Bornstein BJ, Bray D, Cornish-Bowden A *et al.* 2003 The systems biology markup language (SBML): a medium for representation and exchange of biochemical network models. *Bioinformatics* **19**, 524–531. (doi:10.1093/bioinformatics/btg015)
21. Olivier BG, Bergmann FT. 2018 SBML Level 3 Package: Flux Balance Constraints version 2. *Journal of Integrative Bioinformatics* **15**. (doi:10.1515/jib-2017-0082)
22. King ZA, Lu J, Dräger A, Miller P, Federowicz S, Lerman JA, Ebrahim A, Palsson BO, Lewis NE. 2016 BiGG Models: A platform for integrating, standardizing and sharing genome-scale models. *Nucleic Acids Research* **44**, D515–D522. (doi:10.1093/nar/gkv1049)
23. Bornstein BJ, Keating SM, Jouraku A, Hucka M. 2008 LibSBML: an API Library for SBML. *Bioinformatics* **24**, 880–881. (doi:10.1093/bioinformatics/btn051)
24. Duarte NC, Becker SA, Jamshidi N, Thiele I, Mo ML, Vo TD, Srivas R, Palsson BØ. 2007 Global reconstruction of the human metabolic network based on genomic and bibliomic data. *Proceedings of the National Academy of Sciences* **104**, 1777–1782. (doi:10.1073/pnas.0610772104)
25. Levering J, Broddrick J, Dupont CL, Peers G, Beeri K, Mayers J, Gallina AA, Allen AE, Palsson BO, Zengler K. 2016 Genome-Scale Model Reveals Metabolic Basis of Biomass Partitioning in a Model Diatom. *PLOS ONE* **11**, e0155038. (doi:10.1371/journal.pone.0155038)
26. Nogales J, Palsson BØ, Thiele I. 2008 A genome-scale metabolic reconstruction of Pseudomonas putida KT2440: iJN746 as a cell factory. *BMC Systems Biology* **2**, 79. (doi:10.1186/1752-0509-2-79)
27. Swainston N, Smallbone K, Hefzi H, Dobson PD, Brewer J, Hanscho M, Zielinski DC, Ang KS, Gardiner NJ, Gutierrez JM *et al.* 2016 Recon 2.2: from reconstruction to model of human metabolism. *Metabolomics* **12**, 109. (doi:10.1007/s11306-016-1051-4)
28. Brunk E, Sahoo S, Zielinski DC, Altunkaya A, Dräger A, Mih N, Gatto F, Nilsson A, Preciat Gonzalez GA, Aurich MK *et al.* 2018 Recon3D enables a three-dimensional view of gene variation in human metabolism. *Nature Biotechnology* **36**, 272–281. (doi:10.1038/nbt.4072)
29. cdanielmachado. EMBL GEMs: a collection of genome-scale models for bacterial species. GitHub repository cdanielmachado/embl_gems. https://github.com/cdanielmachado/embl_gems/tree/260d0f1 [TO DO: reference not verified; the source names no author and no year]
30. Machado D, Andrejev S, Tramontano M, Patil KR. 2018 Fast automated reconstruction of genome-scale metabolic models for microbial species and communities. *Nucleic Acids Research* **46**, 7542–7553. (doi:10.1093/nar/gky537)
31. Goldberg RN, Tewari YB, Bhat TN. 2004 Thermodynamics of enzyme-catalyzed reactions—a database for quantitative biochemistry. *Bioinformatics* **20**, 2874–2877. (doi:10.1093/bioinformatics/bth314)
32. Goldberg RN, Tewari YB, Bhat TN. 2007 Thermodynamics of Enzyme-Catalyzed Reactions: Part 7—2007 Update. *Journal of Physical and Chemical Reference Data* **36**, 1347–1397. (doi:10.1063/1.2789450)
33. Noor E, Beber ME. 2026 equilibrator-estimator 0.1.0b3: parameters and training data. Version 0.1.0b3. Zenodo. (doi:10.5281/zenodo.25105599)
34. Skobelkina A, Julien M, Jeannin S, Miron S, Egger T, Chaaban R, Bouvignies G, Alghoul E, Ghouil R, Friel C *et al.* 2025 KIF2C condensation concentrates PLK1 and phosphorylated BRCA2 on kinetochore microtubules in mitosis. *Nucleic Acids Research* **53**, gkaf476. (doi:10.1093/nar/gkaf476)
35. Martinez-Zapien D, Ruiz FX, Poirson J, Mitschler A, Ramirez J, Forster A, Cousido-Siah A, Masson M, Pol SV, Podjarny A *et al.* 2016 Structure of the E6/E6AP/p53 complex required for HPV-mediated degradation of p53. *Nature* **529**, 541–545. (doi:10.1038/nature16481)
36. Kumar GS, Choy MS, Koveal DM, Lorinsky MK, Lyons SP, Kettenbach AN, Page R, Peti W. 2018 Identification of the substrate recruitment mechanism of the muscle glycogen protein phosphatase 1 holoenzyme. *Science Advances* **4**, eaau6044. (doi:10.1126/sciadv.aau6044)
37. González-Arzola K, Díaz-Quintana A, Rivero-Rodríguez F, Velázquez-Campoy A, De la Rosa MA, Díaz-Moreno I. 2017 Histone chaperone activity of Arabidopsis thaliana NRP1 is blocked by cytochrome c. *Nucleic Acids Research* **45**, 2150–2165. (doi:10.1093/nar/gkw1215)
38. Chindelevitch L, Trigg J, Regev A, Berger B. 2014 An exact arithmetic toolbox for a consistent and reproducible structural analysis of metabolic network models. *Nature Communications* **5**, 4893. (doi:10.1038/ncomms5893)
39. Ebrahim A, Almaas E, Bauer E, Bordbar A, Burgard AP, Chang RL, Dräger A, Famili I, Feist AM, Fleming RMT *et al.* 2015 Do genome-scale models need exact solvers or clearer standards? *Molecular Systems Biology* **11**, 831. (doi:10.15252/msb.20156157)
40. Chindelevitch L, Trigg J, Regev A, Berger B. 2015 Reply to “Do genome-scale models need exact solvers or clearer standards?” *Molecular Systems Biology* **11**, 830. (doi:10.15252/msb.20156548)
41. Du B, Zhang Z, Grubner S, Yurkovich JT, Palsson BO, Zielinski DC. 2018 Temperature-Dependent Estimation of Gibbs Energies Using an Updated Group-Contribution Method. *Biophysical Journal* **114**, 2691–2702. (doi:10.1016/j.bpj.2018.04.030)
42. Simons M, Washburn J. 2026 Auditing Haldane Consistency in Reversible Enzyme Kinetics: A Curated Two-Sided Backbone and a Labeled Fold-Error Benchmark. Preprint, arXiv:2607.02784.
43. Olsson TSG, Williams MA, Pitt WR, Ladbury JE. 2008 The Thermodynamics of Protein–Ligand Interaction and Solvation: Insights for Ligand Design. *Journal of Molecular Biology* **384**, 1002–1017. (doi:10.1016/j.jmb.2008.09.073)
44. Kandioller W, Theiner J, Keppler BK, Kowol CR. 2022 Elemental analysis: an important purity control but prone to manipulations. *Inorganic Chemistry Frontiers* **9**, 412–416. (doi:10.1039/D1QI01379C)
45. Lv H, Ni C, Wang M, He S. 2026 Global Convergence of Detailed Balanced Mass Action Systems. Preprint, arXiv:2610.30808.
