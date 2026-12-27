# BioCore: a Lean library that turns published biochemical data into checkable impossibility statements

**Author.** Bohdan Didenko

**Affiliation.** Lviv Polytechnic National University, Lviv, Ukraine

**Corresponding author.** Bohdan Didenko, e-mail: bohdan.didenko.asp.2025@lpnu.ua

## Abstract

Much published biochemical data must obey three elementary laws: atoms and charge are conserved, reactions run down the Gibbs energy, and Gibbs energy is a function of state. BioCore is a library for the proof assistant Lean 4 that states these laws as definitions and proves general theorems about them. From a published file or table we write a short statement with exact numbers and stated assumptions. Lean checks its proof, which covers every value of the quantities left open, such as chemical potentials. We apply it to three kinds of object. Four metabolic model files permit cycles whose only net effect is making ATP; whenever ATP hydrolysis runs downhill or is at equilibrium, at least one reaction of each cycle fails to run downhill. Of 28 cycles of published enzyme equilibrium constants comparable at one temperature and pH, 18 fail to multiply to one within the ranges of their records; two theorems per cycle bracket the error that one of its constants must carry, up to a factor 5.47. In four rows of binding tables, the printed Gibbs energy differs from the value that the printed dissociation constant gives for one-site binding at a standard concentration of 1 mol/L.

**Keywords:** proof assistant; thermodynamic consistency; metabolic models; energy-generating cycles; equilibrium constants; conservation laws

## 1. Introduction

Many statements in the biochemical literature are derived from other data. A genome-scale metabolic model permits some directions of flux and forbids others. A collection of equilibrium constants implies the constants of all combined reactions. A table of binding data prints a Gibbs energy beside the constant from which it follows. Elementary laws constrain such statements, so they can be tested at the desk. If a set of statements breaks a law, at least one of them, or one of the assumptions made in reading them, is wrong.

### 1.1 Existing checks

Checks of this kind exist in several separate fields, as numerical programs.

For metabolic models, a well-studied object is the *energy-generating cycle*: a set of reactions that charges an energy carrier while nothing is taken up. When the carrier is ATP we call it an *ATP-generating cycle*, a set of reactions of a model whose only net effect is ATP synthesis. Fritzemeier *et al.* [1] started from 350 published networks in three databases and searched for energy-generating cycles for 14 energy metabolites and for the proton gradient. They found them in 68 % of the tested models, with large differences between the databases, and proposed a method of removal. The test suite MEMOTE provides standard tests for such models [2]. A related rule, the *loop law*, states that no net flux can run around a closed cycle of internal reactions [3,4]. Other programs detect sets of reactions that cannot conserve mass [5].

For thermodynamic data, the corresponding rule is that the equilibrium constants around a cycle must multiply to one. In kinetics it is known as the Wegscheider conditions, and it is used in the calibration of kinetic models [6]. Gibbs energies of biochemical reactions are made consistent by fitting them to measured equilibrium constants [7,8].

These checks share a logical form. Exact or bounded data are combined with a law, and the result is that no values of the unknown quantities satisfy both. The assumptions behind such a result (tolerances, standard states, the boundary of the system, assumed directions) are often settings of a program, and the published sentence reports the result without them.

### 1.2 What a proof assistant can add

A proof assistant is a program in which a mathematical statement and its proof are written in a formal language. A small part of it, the *kernel*, accepts a proof only if every step follows from the axioms. A formal statement lists every assumption it uses and says for which values of the open quantities the conclusion holds. For a model file, the result is a theorem that names the reactions of the cycle and the one assumption about ATP, and that anyone can check again.

The published formal proofs in chemistry that we found concern theory or software (section 6.1). We found no published use of a proof assistant to show that numbers printed in the literature contradict each other.

### 1.3 Contributions and results

We describe BioCore, a library for the proof assistant Lean [9] (section 2), a route from a published file or table to a small checked statement (section 3), and examples from published data (section 4). The examples give three results. Each of four published model files (Recon 1, iLB1027_lipid, iLB1025 and iJN746) permits an ATP-generating cycle, and no chemical potentials with ATP hydrolysis downhill or at equilibrium let all its reactions run downhill. Eighteen cycles of published enzyme equilibrium constants fail to close within the ranges of their records; for each, a refusal and a witness bracket the error factor that at least one constant must carry, which runs from 1.006 to 5.47. Four rows of binding tables print a Gibbs energy that differs from the value that the constant beside it gives for one-site binding, at every temperature in a wide range.

## 2. The library

### 2.1 Three laws

**Conservation.** A chemical step is any change in the amounts of the species that keeps the total of every chemical element and the total electric charge. The definition covers every balanced change, including reactions that nobody has yet described.

**Direction.** At fixed temperature and pressure, a reaction with a nonzero net rate runs in the direction in which its Gibbs energy falls. The Gibbs energy of a reaction is computed from the chemical potentials of its species. These potentials are treated as unknown real numbers, or as known within declared bounds.

**State functions.** Enthalpy and Gibbs energy are functions of state. Declared values for reactions, such as reaction enthalpies or logarithms of equilibrium constants, must therefore be differences of values that belong to the species.

Each law is written in Lean as a definition: of a chemical step, of an admissible pattern of rates, or of admissible data. Every theorem is about all objects that meet the definition, and the logic of Lean needs no added axiom.

### 2.2 The main theorems

Six terms are needed.

- A *cycle* is a set of reactions, each with a rate, whose net change is zero: every amount stays as it was.
- A *pattern of rates* (a flux distribution, in the language of metabolic modelling) is one real number per reaction: positive if the reaction runs forwards, negative if it runs backwards, zero if it stands still.
- A pattern is *admissible* at given potentials if every running reaction goes down its Gibbs energy.
- A *certificate* is a short list of numbers from which an impossibility follows by addition and multiplication.
- A *witness* is a set of values that shows a possibility.
- Data or a pattern are *refused* when it is proved that no values of the unknowns, under the stated premises, agree with them.

Table 1 lists the main theorems, and figure 1 shows which laws they use and where the examples of section 4 apply them. Several theorems are exact, with "if and only if": either the data are impossible and a certificate proves it, or they are possible and a witness shows it.

**Table 1.** Main theorems of the library in plain words; appendix B gives their names in Lean. All express known physics or known mathematics. The first column names the laws under which a statement is applied. The certificate for an impossible net change and the balances known within intervals are general results of linear algebra, listed under conservation because the library uses them there. *K* is an equilibrium constant, *R* the gas constant, *T* the absolute temperature and Δ*G* a standard Gibbs energy.

| Laws used | Statement |
|---|---|
| Conservation | **Reachability by conserving steps.** A state can be reached from another by some chain of conserving steps if and only if the totals of all conserved quantities agree. The theorem covers all balanced changes and amounts of either sign. |
| Conservation | **Unknown reactions.** If a total differs, the state is out of reach in every system whose steps all conserve; adding unknown reactions of this kind leaves the verdict unchanged. |
| Conservation | **Certificate for an impossible net change.** For a given list of reactions, each running forwards by some amount or standing still, a net change is impossible if and only if there is a weighting of the species that no listed reaction increases and that the net change increases (Farkas' lemma). |
| Conservation | **Balances known within intervals.** Rates known within intervals are incompatible with linear balances known within intervals if and only if a certificate exists. |
| Direction | **Loop characterisation.** A pattern of rates is admissible for no chemical potentials if and only if it contains a loop, that is, a nonzero cycle in which each participating reaction runs in the direction given by the pattern. |
| Direction | **Certificates with bounds on potentials.** If each potential is known within an interval, a pattern is admissible for no potentials within the intervals if and only if a certificate exists. |
| Direction | **Certificates with bounds on activities.** The same for given standard potentials and temperature, when each activity is known within an interval of positive numbers. |
| Direction, state functions | **Net conversion runs downhill.** If the rates are admissible and at least one is nonzero, the net conversion of the whole network has a negative Gibbs energy. |
| Direction, state functions | **Yield ceiling of a coupled process.** If a running network turns over one unit of a driving conversion together with *y* units of a conversion that is uphill at the given potentials, then *y* is smaller than the Gibbs energy lost by the first divided by that gained by the second. |
| Conservation, direction | **Existence of some conserving network.** A network of conserving reactions achieves exactly what a single conserving step can achieve. If each potential is known within an interval, a given nonzero net change is performed by some such network, at some potentials within the intervals, if and only if the change itself conserves and the smallest value of its Gibbs energy within the intervals is negative. |
| State functions | **Cycle criterion for reaction values.** Values declared for reactions come from values of the species if and only if every cycle sums them to zero. |
| State functions | **Wegscheider conditions.** The same for the logarithms of positive equilibrium constants. |
| State functions | **Cycle criterion with bounds.** If each reaction value is known only within an interval, no species values fit all intervals if and only if, for some cycle, zero lies outside the range of sums that the intervals allow. |
| Conservation, direction, state functions | **Spontaneous loop against bounded energies.** If there is a composition at which every reaction of a cycle would run downhill, for all reaction energies within their bounds, then no species values give reaction energies within the bounds. |
| Direction, state functions | **Closed system.** Assume fixed temperature and pressure, amounts that change only by the reactions, a differentiable Gibbs energy *G* of the amounts whose partial derivatives are the potentials, the law of direction at every later time, and continuity of *G* at the start. Then *G* never increases. |
| Direction, state functions | **No return.** Under the same assumptions, if the amounts at two times are equal, no reaction ran in between. |
| Relation Δ*G* = *RT* ln *K* | **Gibbs energy against its constant.** If *K* is at least a stated bound and *R* and *T* are at most stated maxima, *RT* ln *K* is at least a limit computed from these three numbers. A printed Δ*G* below the limit is therefore refused. For the limit, ln *K* is rounded to a whole number on the safe side. |
| Relation Δ*G* = *RT* ln *K* | **The mirror statement** for a Δ*G* that is too high, with an upper bound on *K* and minima for *R* and *T*. |

![Figure 1](figures/fig3_theorem_map.png)

**Figure 1.** The main theorems of the library, the laws on which they rest, and the examples that apply them. Rows are thirteen theorems of table 1; the five further rows of that table are variants of these. A filled circle marks a law that the theorem uses; an open circle marks a law outside it. In the last row the filled circle stands for the relation between Gibbs energy and equilibrium constant. A square marks a theorem from which refusals of section 4 follow. The cycles of constants have two squares: the spontaneous loop for all refusals, and the cycle criterion with bounds, which fixes the required error factor (section 4.2.1) and gives a second proof for the worked example of section 4.2.2.

The loop characterisation and Farkas' lemma, the standard result that a system of linear inequalities has either a solution or a certificate that it has none, rest on proofs imported from ATLAS, a public Lean library of formalised mathematics [10]. BioCore connects them to the definitions above and derives the versions with bounds.

### 2.3 Design rules

**Theory and data are separate.** The core of the library holds only definitions and general theorems. Formulas, masses, reactions and measured constants live in separate source files, and an automatic check stops the build if a file of the core uses one of them.

**Declared premises.** Numerical premises, such as a range of temperature, stand in the theorem or in the definitions of its bounds. Premises of interpretation, such as a standard state, stand in the comment beside the theorem and in the tables of section 4.

**Exact numbers.** Data enter the statements as integers or fractions. Where a bound has to be rounded, it is rounded outwards, so that rounding can only make a refusal harder.

**Standard axioms only.** A second automatic check covers the core, the data and all examples of this article. It stops the build if a theorem has an unfinished proof or depends on more than the three standard axioms of Lean.

**Directions only.** The law of direction uses only the signs of the rates, so the theorems built on it hold for every kinetic model.

### 2.4 Size and build

BioCore is written for Lean 4.36.0 and version 4.36.0 of the mathematical library Mathlib [11]. The core has 33 source files and 168 named theorems. Beside it, the repository holds statements on data copied from public databases, among them 18,601 reactions of Rhea, a database of biochemical reactions [12] (18,595 balanced and 6 unbalanced), and a set of tests, which includes the examples of section 4. The axiom check covers 21,004 theorems, most of them generated statements about single Rhea reactions. One command compiles everything and runs the checks. Appendix B describes the parts of the repository.

## 3. From a published object to a theorem

### 3.1 The route

The route has four steps (figure 2).

1. **File reader.** A program reads the published file or the transcribed table and extracts the numbers needed: stoichiometric coefficients, flux bounds, formulas and charges, or printed constants. It records a hash (a digital fingerprint) of the source file.
2. **Certificate search.** Ordinary software looks for a certificate, for example a cycle, and expresses it in exact fractions.
3. **Lean statement.** The data, the declared premises and the certificate are written into a Lean file. For the larger examples a program writes this file.
4. **Kernel.** Lean checks that the certificate proves the statement.

Readers can take the first two steps with their own model. The file reader in the repository takes a model file that uses BiGG identifiers and returns an ATP-generating cycle in exact fractions, if the file permits one.

![Figure 2](figures/fig1_route.png)

**Figure 2.** The route from a published object to a kernel-checked statement, and what controls each step. The dashed box, the certificate search, is controlled by the kernel, which rejects a wrong certificate. The result relies on the solid blue boxes; "Reader" is the file reader.

### 3.2 What has to be trusted

The kernel guarantees that the conclusion follows from the premises. Three other parts need their own control.

**The file reader.** A misread number leads to a correct theorem about the wrong data. We therefore compare the output of the file reader with a second, independent program or with another published form of the same object.

**The premises.** Whether a premise holds is a question of biochemistry, for the person who reads the theorem to judge: for example, whether records taken within 0.15 pH units of each other may be compared as records at one pH.

**The statement.** The formal statement must match its description in words. The definitions behind the examples are therefore few, and each source file describes its statements in words.

## 4. Examples

The examples run from the model files, which use all three laws and the most data, to single table rows. Appendix B names their Lean statements. The numbers in these statements were recomputed with separately written code from the source files, the database table or the transcribed cells (section 6.2 states who wrote it).

### 4.1 Metabolic model files that permit an ATP-generating cycle

#### 4.1.1 The test and the files

A genome-scale metabolic model lists reactions with their stoichiometry and gives each a lower and an upper bound on its flux. A negative lower bound permits the reaction to run backwards. We closed every reaction that moves matter into or out of the system (exchange, demand and sink reactions) and asked whether the remaining bounds still permit a combination of internal reactions whose only net effect is

ADP + phosphate + H⁺ → ATP + H₂O

in the cytosol. Fritzemeier *et al.* [1] ask the same question for ATP. The test is applied to files that state their own flux bounds. Metabolic models are exchanged in the format SBML [13], whose extension for flux balance carries these bounds [14]; the BiGG database [15] also distributes its models in the format JSON.

Table 2 lists the four files of this section. Three of them contain a reaction with a positive lower bound: cyclic electron flow in the two diatom files (0.3) and the biomass reaction in iJN746 (1). Such a reaction must run, which is impossible once the boundary is closed. We therefore set these lower bounds to zero, here and in the test of the diatom files in section 4.1.3. The reactions of the reported cycles keep their stoichiometry and bounds as deposited.

**Table 2.** Model files that permit an ATP-generating cycle.

| Model | Organism and source article | File used | Reactions in the cycle |
|---|---|---|---|
| Recon 1 | human; Duarte *et al.* 2007 [16] | BiGG Models 1.6, `RECON1.json`; the article names the BiGG site as the source of the model | 5 |
| iLB1027_lipid | the diatom *Phaeodactylum tricornutum*; Levering *et al.* 2016 [17] | model file in the supplement of the article (S3 File) | 13 |
| iLB1025 | the same article [17] | model file in the same supplement | 13 |
| iJN746 | *Pseudomonas putida*; Nogales *et al.* 2008 [18] | BiGG Models 1.6, `iJN746.json` | 4 |

We checked the file reader in two ways. For the two diatom files (4,456 and 2,156 reactions), an SBML version of Recon 1 and four further files, it gives the same stoichiometry and bounds as the library libSBML [19], version 5.22.0, for every reaction. For Recon 1, the JSON file used here and the SBML version give identical bounds for all 3,570 reactions matched by identifier, and identical stoichiometry for the five reactions of the cycle.

#### 4.1.2 A worked example

For each file, Lean checks four statements.

- *Conservation, reaction by reaction.* Each reaction of the ATP-generating cycle conserves every element and the charge, with the formulas and charges of the source.
- *Permitted directions.* The flux bounds read from the file allow the direction of every rate.
- *Net effect.* At the stated rates, which are integers, the reactions make ATP and water from ADP, phosphate and H⁺ and leave every other amount unchanged.
- *Refusal.* The premise on ATP is that ATP hydrolysis in the cytosol runs downhill or is at equilibrium. For every assignment of chemical potentials that meets this premise, the rates are refused: at least one reaction fails to run down its Gibbs energy.

The shortest cycle, in iJN746, shows the argument (table 3).

**Table 3.** The ATP-generating cycle in iJN746. The rows follow the order of the columns in listing 1. A rate of −1 means that the reaction runs backwards; each step is written in the direction in which it runs.

| Identifier in the file | Enzyme | Rate | Step |
|---|---|---|---|
| ALDD2x_copy2 | aldehyde dehydrogenase | −1 | acetate + NADH + 2 H⁺ → acetaldehyde + NAD⁺ + H₂O |
| ACALD | acetaldehyde dehydrogenase (acetylating) | 1 | acetaldehyde + CoA + NAD⁺ → acetyl-CoA + NADH + H⁺ |
| ACKr | acetate kinase | −1 | acetyl phosphate + ADP → acetate + ATP |
| PTAr | phosphotransacetylase | 1 | acetyl-CoA + phosphate → acetyl phosphate + CoA |
| **Sum** | | | **ADP + phosphate + H⁺ → ATP + H₂O** |

Because Gibbs energy is a state function, the Gibbs energies of the four steps add up to that of the sum. If every step ran downhill, the sum would run downhill as well (in the library, the theorem that a net conversion runs downhill), and ATP hydrolysis, its reverse, would be uphill. This contradicts the premise. An ATP-generating cycle has a net effect, so it lies outside the loop characterisation, and the premise on ATP supplies what the refusal needs.

Listing 1 shows the four statements for iJN746. Because the theorem uses only directions (section 2.3), the magnitudes of the four fluxes are free. The potentials are arbitrary real numbers, so the refusal covers all concentrations and every pH. For cycles that cross a membrane, the potential of an ion in a compartment can include its electrical term, and the refusal covers every membrane potential.

**Listing 1.** The definitions and four statements for iJN746 from the Lean file, regrouped, with proofs, comments and one auxiliary lemma omitted and line breaks added. Rows of `stoich` are the twelve species in the order acetate, acetaldehyde, acetyl-CoA, acetyl phosphate, ADP, ATP, CoA, water, H⁺, NAD⁺, NADH, phosphate; its columns are the reactions of table 3, in the same order, in the direction in which the file writes them. The columns of `comp` are the same species, and its rows are C, H, N, O, P, S and the charge. `lower` and `upper` are the flux bounds of the file, `stoich *ᵥ rates` is the net change produced by the rates, and μ stands for any twelve real numbers, the chemical potentials. The hypothesis `hATP` is the premise on ATP, written as: the Gibbs energy of the net change, ATP synthesis, is zero or positive. The sign `¬` means "not", `∀ j` means "for every reaction", and `Int.cast` converts integers to real numbers.

```lean
def stoich : Matrix (Fin 12) (Fin 4) ℤ :=
  !![1, 0, -1, 0; -1, -1, 0, 0; 0, 1, 0, -1; 0, 0, 1, 1; 0, 0, 1, 0; 0, 0, -1, 0;
     0, -1, 0, 1; -1, 0, 0, 0; 2, 1, 0, 0; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, 0, -1]
def comp : Matrix (Fin 7) (Fin 12) ℤ :=
  !![2, 2, 23, 2, 10, 10, 21, 0, 0, 21, 21, 0;
     3, 4, 34, 3, 12, 12, 32, 2, 1, 26, 27, 1;
     0, 0, 7, 0, 5, 5, 7, 0, 0, 7, 7, 0;
     2, 1, 17, 5, 10, 13, 16, 1, 0, 14, 14, 4;
     0, 0, 3, 1, 2, 3, 3, 0, 0, 2, 2, 1;
     0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0;
     -1, 0, -4, -2, -3, -4, -4, 0, 1, -1, -2, -2]
def rates : Fin 4 → ℤ := ![-1, 1, -1, 1]
def lower : Fin 4 → ℤ := ![-999999, -999999, -999999, -999999]
def upper : Fin 4 → ℤ := ![999999, 999999, 999999, 999999]
def net : Fin 12 → ℤ := ![0, 0, 0, 0, -1, 1, 0, 1, -1, 0, 0, -1]

theorem conserved : comp * stoich = 0

theorem rates_allowed :
    ∀ j, (rates j < 0 → lower j < 0) ∧ (0 < rates j → 0 < upper j)

theorem net_eq : stoich *ᵥ rates = net

theorem refused (μ : Fin 12 → ℝ) (hATP : 0 ≤ (fun i => (net i : ℝ)) ⬝ᵥ μ) :
    ¬ Admissible (stoich.map (Int.cast : ℤ → ℝ)) μ (fun j => (rates j : ℝ))
```

#### 4.1.3 What each file permits

**Recon 1.** All five reactions are transport steps (figure 3). ATP is made by an ATP-driven exporter of bilirubin glucuronide that the file permits to run backwards. Swainston *et al.* [20] report an infinite maximum ATP yield for Recon 1, with and without oxygen, on every listed carbon source that the model contains; the cycle of figure 3 permits such a yield. In the BiGG file of the later human model Recon3D [21] the exporter is irreversible, and the test finds no ATP-generating cycle.

![Figure 3](figures/fig2_recon1_cycle.png)

**Figure 3.** The ATP-generating cycle of five transport reactions that the Recon 1 file permits. (*a*) One turn. Two exchangers of cysteine and serine bring 2 Na⁺ in, a cotransporter takes 2 Na⁺ and 6 HCO₃⁻ out, an antiporter brings 6 HCO₃⁻ in and 6 bilirubin glucuronide out, and an exporter, run backwards, brings 6 bilirubin glucuronide in and makes 6 ATP. (*b*) Rate times Gibbs energy of each reaction for one example assignment of chemical potentials. Admissible rates need all five bars to be negative. Their sum is the Gibbs energy of the 6 ATP made, which is positive in this example, so at least one bar is positive. The bicarbonate cotransporter and antiporter are the second and third transporters of panel *a*; exchangers 1 and 2 are the first. (*c*) Number of uphill reactions in 100,000 random assignments, each potential drawn uniformly between −100 and 100 kJ/mol with a fixed seed, as an illustration of the theorem. The bars show the 50,310 assignments that meet the premise on ATP; each has at least one uphill reaction.

**The two diatom files.** Both cycles have the same mechanism. A shuttle of pyruvate, alanine, a branched-chain amino acid (leucine in iLB1027_lipid, isoleucine in iLB1025) and the related keto acids carries protons out of the mitochondrion, and ATP synthase uses their return. The article reports that the authors "ensured that ATP could not be produced without inputs", in a test that maximises the ATP maintenance reaction with the uptake of CO₂ and photons closed [17]. We repeated it on the deposited files with the forced lower bound set to zero (section 4.1.1); without this change the files have no steady state when the uptake of CO₂ and photons, or every boundary reaction, is closed. With the change, the maintenance reaction of each file reaches its upper bound of 1.0 in all three settings tried: with the uptake of CO₂ and photons closed, with all uptake closed, and with every boundary reaction closed. Apart from that one bound, the deposited files therefore permit ATP production without inputs, measured with their own reaction.

**iJN746.** The BiGG file gives formulas; the charges, which only the conservation statement uses, are those of the same identifiers in the *Escherichia coli* model iJO1366. For all twelve species, formulas and charges are identical to those in the source article (Additional file 8). The reaction table of that article (Additional file 9) writes all four reactions with a reversible arrow and the same stoichiometry, where the aldehyde dehydrogenase carries a different identifier, so the published tables permit the cycle as well. The supplementary table of Fritzemeier *et al.* [1] agrees: it has test values for 65 BiGG models and flags three of them, and iJN746 is the one flagged for ATP.

**A collection without such cycles.** We applied the same test to 5,587 bacterial models built by the program CarveMe [22,23], which all state explicit flux bounds. It found no ATP-generating cycle in any of them.

### 4.2 Cycles of published equilibrium constants

#### 4.2.1 Data, matching and the required error

We ask whether the constants published for the reactions of a cycle multiply to one, as the Wegscheider conditions require. The database Thermodynamics of Enzyme-Catalyzed Reactions is a collection of apparent equilibrium constants *K*′ [24,25], that is, constants at a stated pH, written for the total concentrations of all ionic forms. We used its re-curated table, which is distributed with the training data of the program equilibrator-estimator [26]. Of its 4,013 records, 3,975 give an apparent equilibrium constant, a pH and a temperature. Counting a reaction and its reverse as one, they cover 500 reactions.

We looked for cycles of three or four different reactions in which each runs once, forwards or backwards, and which contain no smaller cycle. There are 164 of them, 40 of three reactions and 124 of four. In the product around a cycle, the constant of a reaction that runs backwards is inverted.

The constants of a cycle can be compared only at one common condition. The temperature and pH of one record of the cycle serve as the reference condition, and the records of each reaction within 2.5 K and 0.15 pH units of it (limits included) are matched to it. For 28 cycles there is at least one condition at which every reaction has a matched record. Where several conditions qualify, we used the one at which the constants come closest to closing, which is the choice most favourable to the data; of equally close conditions, the one with the lowest temperature and then the lowest pH. The interval of a reaction runs from its smallest to its largest matched constant, so disagreement between laboratories widens the interval and makes a refusal harder. The records print no uncertainty, and we assume none.

The *closure gap* of a cycle is the factor by which the product of the constants misses one when the most favourable value is taken from each interval. Ten of the 28 cycles have no gap: values within the intervals multiply to one. For the other 18, the cycle closes only if some constant lies outside the interval of its records.

How far outside follows from the law alone. Suppose that every constant may lie outside its interval by a factor of at most *f*, so that each interval is widened on both sides by *f*. By the cycle criterion with bounds (table 1), a cycle of *n* reactions then closes exactly when *f*<sup>*n*</sup> reaches the closure gap. The *n*-th root of the closure gap is therefore the *required error factor* of the cycle: unless at least one of its constants lies outside the interval of its records by this factor or more, the constants cannot be those of one set of species. No tolerance is chosen. For each of the 18 cycles two Lean statements bracket the number from the data: the constants are refused when the intervals are widened by a factor just below it, and a witness shows them consistent at a factor just above. The two factors differ by 0.01 or 0.02.

One comparison helps to read these numbers. For a constant that depends on one proton, the pH window of 0.15 corresponds to a factor 10<sup>0.15</sup> = 1.41.

#### 4.2.2 A worked example

Four records at 298.15 K and pH 7.9 to 8.02 form a cycle that shows both statements (figure 4). They are the constants for the oxidation of 2-propanol to acetone and of homoserine to aspartate 4-semialdehyde, each with NAD and with NADP. For either substrate, the constant with NAD divided by the constant with NADP is the constant of one and the same reaction, NAD + NADPH = NADH + NADP. The records for 2-propanol give 0.962 for it and those for homoserine give 14.0, a factor 14.5 apart.

![Figure 4](figures/fig5_worked_cycle.png)

**Figure 4.** A cycle of four published equilibrium constants. Each row divides the recorded constant with NAD by the recorded constant with NADP and so gives a value for the constant of NAD + NADPH = NADH + NADP. Grey codes are the database's codes of the sources.

The closure gap is 14.5 and the cycle has four reactions, so its required error factor is the fourth root of 14.5, which is 1.952. Lean checks both sides of this number. If each constant may lie outside its record by a factor 1.95, four constants together absorb 1.95⁴ = 14.46, just less than the gap, and the records are refused. The proof uses the theorem on a spontaneous loop and has a physical reading. It names a composition at which, for all constants within the bounds, every reaction of the cycle would run downhill, so that the cycle would turn spontaneously without net conversion. A second proof of the same refusal applies the cycle criterion with bounds directly.

At a factor 1.96 the four constants absorb 1.96⁴ = 14.76, and a checked witness gives values for the eight species that reproduce all four constants within the widened intervals. At least one of the four published constants is therefore off by a factor of more than 1.95, and a factor 1.96 is enough to reconcile them. Which constant it is, the law cannot say.

#### 4.2.3 The cycles that fail to close

Figure 5 shows the 18 cycles with a closure gap. Their required error factors run from 1.006 to 5.47. In eleven cycles the factor exceeds 1.41, the effect of the pH window on a constant with one proton; table 4 lists these, and appendix A the other seven. Each refusal follows from the theorem on a spontaneous loop, and each witness is a list of species values that Lean checks against the definition.

**Table 4.** The eleven cycles whose required error factor exceeds 1.41, ordered by that factor. The last column gives the two factors of the Lean statements, which enclose the required error factor: the cycle is refused at the first and consistent at the second. Sources are the codes of the database, which begin with the year. The number of matched records of all reactions of the cycle follows the sources. "Gap" is the closure gap.

| Cycle and its reactions | *T*, pH | Sources | Gap | Required error factor, between |
|---|---|---|---|---|
| **Glutamate and homoserine dehydrogenases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15 K pH 7.9 | 38EUL/ADL; 55BLA/WRI3; 59FRI (6 records) | 898 | 5.47–5.48 |
| **ATP hydrolysis, adenylate kinase and two ADP-glucose reactions.** ATP + H₂O = ADP + phosphate; 2 ADP = AMP + ATP; ADP-glucose + H₂O = glucose 1-phosphate + AMP; ADP + glucose 1-phosphate = ADP-glucose + phosphate | 297.15 K pH 7.0 | 00ROD/BAR; 06MCC/ARA; 61ATK/BUR; 83KHO/KAR; 85FAG/DEW; 91TEW/GOL2 (8 records) | 509 | 4.74–4.76 |
| **ATP sulfurylase, pyrophosphatase and their sum.** ATP + sulfate = adenosine 5′-phosphosulfate + pyrophosphate; pyrophosphate + H₂O = 2 phosphate; ATP + sulfate + H₂O = 2 phosphate + adenosine 5′-phosphosulfate | 303 K pH 7.4 | 58WIL/BAN; 74FLO/FLE; 86DAL/REN (7 records) | 65.3 | 4.02–4.03 |
| **Glutamate dehydrogenases and glyoxylate reductases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; glycolate + NAD = glyoxylate + NADH; the same with NADP | 298.15 K pH 7.92 | 38EUL/ADL; 55ZEL; 59FRI; 66CAR/HUL; 68KOH/JAK2 (17 records) | 92.9 | 3.10–3.11 |
| **Alanine and glutamate dehydrogenases, alanine transaminase.** Alanine + NAD + H₂O = pyruvate + NADH + ammonia; glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; alanine + 2-oxoglutarate = pyruvate + glutamate | 298.15 K pH 7.9 | 38EUL/ADL; 60PIE/WIA; 65BUL/HAN; 81GRI/CLE (7 records) | 27.9 | 3.03–3.04 |
| **Phosphoserine and pyrophosphate hydrolysis.** Pyrophosphate + H₂O = 2 phosphate; phosphoserine + H₂O = serine + phosphate; pyrophosphate + serine = phosphate + phosphoserine | 308.15 K pH 7.8 | 72CAG/FRI; 82DEM; 84DEM; 89ROM/DEM (70 records) | 13.8 | 2.39–2.40 |
| **2-Propanol and homoserine dehydrogenases, NAD and NADP.** 2-Propanol + NAD = acetone + NADH; the same with NADP; homoserine + NAD = aspartate 4-semialdehyde + NADH; the same with NADP | 298.15 K pH 7.9 | 03KIN; 55BLA/WRI3; 80COO/BLA (4 records) | 14.5 | 1.95–1.96 |
| **Transhydrogenase and 4-hydroxybutanoate dehydrogenases.** NADH + NADP = NAD + NADPH; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15 K pH 6.99 | 60NIR/JAK; 77VEE/KRU; 85HEA/CHU (3 records) | 5.92 | 1.80–1.81 |
| **2-Propanol and 4-hydroxybutanoate dehydrogenases.** 2-Propanol + NAD = acetone + NADH; the same with NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 298.15 K pH 7.14 | 03KIN; 52BUR; 53BUR/WIL; 60NIR/JAK; 85HEA/CHU (10 records) | 7.44 | 1.65–1.66 |
| **Glutamate dehydrogenases and glutathione reductases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; 2 reduced glutathione + NAD = oxidised glutathione + NADH; the same with NADP | 311.15 K pH 6.9 | 63SCO/DUN; 64ROS/RAP; 67ENG/DAL; 68VEE (7 records) | 7.11 | 1.63–1.64 |
| **Malate dehydrogenase and aspartate transaminase.** Glutamate + malate + NAD = aspartate + 2-oxoglutarate + NADH; malate + NAD = oxaloacetate + NADH; aspartate + 2-oxoglutarate = oxaloacetate + glutamate | 298.15 K pH 7.37 | 37EUL/ADL; 53KRE2; 66BER/MOE; 80PET/AMI (4 records) | 3.79 | 1.55–1.56 |

![Figure 5](figures/fig4_cycle_factors.png)

**Figure 5.** Required error factor of each of the 18 cycles with a closure gap, on a logarithmic axis. Each line spans the factors at which the cycle is refused, and the circle marks the factor at which it becomes consistent. The shaded band shows the effect of the pH matching window on a constant with one proton (section 4.2.1).

The cycle of ATP sulfurylase and pyrophosphatase shows how the intervals work. The four matched constants for the hydrolysis of pyrophosphate run from 980 to 3,300. The most favourable of them, 980, multiplied by 4 × 10⁻⁸ for the sulfurylase, is still 65 times the recorded constant of the summed reaction (6 × 10⁻⁷).

A cycle can fail to close even when the records of one reaction scatter widely. In the cycle of glutamate dehydrogenases and glyoxylate reductases, the eight matched constants of the reaction of glycolate with NAD span a factor of about 560, and the required error factor is still 3.10. Two of the seven cycles of appendix A rest on a single source each, so their gaps lie within one article.

### 4.3 Printed Gibbs energies against the constant beside them

At equilibrium the standard Gibbs energy of binding is Δ*G* = *RT* ln *K*<sub>d</sub>, where *K*<sub>d</sub> is the dissociation constant in units of the standard concentration, 1 mol/L. A table that prints both quantities can be checked row by row. Each theorem fixes a generous bound on *K*<sub>d</sub> and a range of temperature. It states that *RT* ln *K*<sub>d</sub> differs from one value, the end of the printed Gibbs energy nearest to the bound (table 5), for every *K*<sub>d</sub> on the stated side of the bound and every temperature in the range.

The first row of table 5 shows the argument. Its printed constant corresponds to −8.5 kcal/mol, and its printed Δ*G* is −19.8 kcal/mol. The theorem allows any *K*<sub>d</sub> down to 0.1 μM and any temperature up to 373.15 K, and shows that Δ*G* then stays above −12.61 kcal/mol. In the last two rows the printed Δ*G* is higher than the constant allows.

**Table 5.** Four rows in which the printed Δ*G* and *K*<sub>d</sub> are incompatible for one-site binding at the standard state 1 mol/L. Cells are as printed in the PubMed Central text; energies are in kcal/mol, the unit of the articles. "Bound on Δ*G*" is the limit that the theorem proves from the premises, with the rounding described in table 1. "Value in the theorem" is the printed Δ*G* moved towards the bound as far as the rounding of its last digit and, in the last two rows, its printed error allow. Even this value lies on the refused side of the bound.

| Source of the row | Printed *K*<sub>d</sub> | Printed Δ*G* | Δ*G* from *K*<sub>d</sub> | Premises of the theorem | Bound on Δ*G* | Value in the theorem |
|---|---|---|---|---|---|---|
| Article on KIF2C, PLK1 and BRCA2 [27], first row | 0.48 ± 0.04 μM | −19.8 (20 °C) | −8.5 | *K*<sub>d</sub> ≥ 0.1 μM, *T* ≤ 373.15 K | at least −12.61 | −19.75 |
| Article on the E6/E6AP/p53 complex [28], first row | 22.1 ± 4.5 μM | −16.5 (25 °C) | −6.4 | *K*<sub>d</sub> ≥ 10 μM, *T* ≤ 373.15 K | at least −8.90 | −16.45 |
| Article on glycogen protein phosphatase 1 [29], second row | 20.8 ± 2.4 nM | −8.4 ± 0.1 (25 °C) | −10.5 | *K*<sub>d</sub> ≤ 50 nM, *T* ≥ 273.15 K | at most −8.68 | −8.55 |
| Article on the histone chaperone NRP1 [30], row H2A–H2B:NRP1 | 0.1 μM (± 20 %) | −7.1 ± 0.1 (25 °C) | −9.5 | *K*<sub>d</sub> ≤ 0.15 μM, *T* ≥ 273.15 K | at most −8.14 | −7.25 |

Other printed cells help to locate the mismatch in the row on the E6/E6AP/p53 complex. Its printed Δ*G* agrees with the printed Δ*H* = −17.4 and *T*Δ*S* = −0.926, so the mismatch lies between these three cells and the constant. The first row of the table on glycogen protein phosphatase 1 is consistent: its constant, 26.5 nM, gives −10.3 kcal/mol at 25 °C, equal to the printed value.

The four rows are illustrations of the theorem, chosen by stated criteria. They come from an earlier screening of binding tables (section 7), in which a program parsed the tables of 10,335 open-access texts and tested the relation on 4,923 rows, and every flagged table was transcribed a second time, independently. Rows were set aside where the table states a caveat, such as another binding model or a constant taken from another method, or where another reading of the unit label reconciles the two cells. Of the 118 rows that remained, the rows of table 5 meet three further conditions: the printed Δ*G* differs from the value given by the constant by more than 2 kcal/mol, the energies of the row have magnitudes usual for binding, and we read the table ourselves in the source text. Crossref lists no correction or retraction for the four articles (27 December 2026). Rows chosen in this way show what the theorem does; they say nothing about how often such rows occur.

## 5. What the proofs add

The formal statement adds five things to the arithmetic that finds an inconsistency.

**Explicit premises.** Beyond the laws and the data read from the file, the refusal of an ATP-generating cycle rests on one assumption, and the theorem names it, together with the reactions and their directions. A curator can read from it that blocking any one of these reactions in its direction removes this cycle; other cycles may remain.

**Statements about every case.** The random assignments of figure 3 are a sample; the theorem for Recon 1 covers all assignments that meet the premise. The ceiling on a coupled yield holds for every network, known or unknown.

**Exact arithmetic.** In the statements on models all balances are exact, so the conclusion is independent of solver settings.

**Verdicts in both directions.** For each cycle of section 4.2 that fails to close, a refusal and a witness enclose the required error factor. The number is fixed by the data and two checked statements, without a tolerance chosen by the analyst.

**Reuse.** The general theorems were proved once. One of them, on the spontaneous loop, gives every refusal of section 4.2; each cycle adds only its data, its certificate and its premises.

## 6. Related work and limitations

### 6.1 Related work

*Metabolic models.* The corrected reconstruction Recon 2.2 gives finite ATP yields [20]. MONGOOSE analyses the structure of metabolic models in exact rational arithmetic and returns with each result a certificate that can be checked independently of the solver [31]. It also applies energy balance constraints, a form of the direction law, to find reactions that can carry no flux. For 44 of 89 published models with a defined biomass reaction it reported that the model cannot grow [31]. A correspondence attributed most of these reports to the reading of the model files, in which boundary metabolites had been treated as balanced, and proposed that models be published in one unambiguous format, SBML with its extension for flux balance [32]. After a new analysis with the reading convention of the correspondence, the authors of MONGOOSE reported 36 of the 89 models as unable to grow, and described one model for which most of the floating-point solvers they tried report growth that exact arithmetic excludes [33]. Like MONGOOSE, BioCore works with exact numbers and certificates; it adds the statement of each result as a theorem that a proof assistant checks. The exchange also shows how strongly a result on a model depends on the reading of its file, the step discussed in sections 3 and 6.2.

*Thermodynamic data.* An updated group-contribution method estimates Gibbs energies at different temperatures [34]. A recent preprint audits Haldane relations, which connect the kinetic constants of an enzyme with its equilibrium constant [35].

*Binding and characterisation data.* The thermodynamics of protein–ligand binding has been analysed across many complexes [36], and elemental analysis has been discussed as a purity control that is open to manipulation [37]. A large audit of Supporting Information files has examined calculated accurate masses [38]. Erroneous values in datasets mined from the literature are the subject of a preprint [39].

*Formal proof.* In Lean, published work covers derivations in chemical physics [40] and, as preprints, the calculation of surface areas [41] and general chemical theory [42]. A preprint on isothermal reactors uses another prover, KeYmaera X [43]. ATLAS [10] also contains formal versions of stoichiometric balance and of the loop law. A further formal development proves Farkas' lemma and duality of linear programming in greater generality [44].

### 6.2 Limitations

**Meaning of a refusal.** A refusal locates an inconsistency in a set of data; finding its cause needs the source. For models, a set of reactions that can form an ATP-generating cycle is not necessarily an error of the reconstruction. As Fritzemeier *et al.* note [1], one part of a cycle may be feasible under one condition and the rest under another.

**Reading of published files.** The result depends on how a file is interpreted. Our first run used a 2019 repository of source files of the BiGG database and flagged eight files. Seven of these state no flux bounds, and for them our file reader used the attribute that marks a reaction as reversible. Four of the eight findings are absent from the database version of the same model, and we withdrew them. For Recon 1, the stoichiometry of 154 matched reactions outside the cycle differs between the JSON and SBML files after our matching of species identifiers; the cause is open. For the diatom models, the bounds used in the published test are unknown to us; we did not examine the simulation scripts of the article (its S4 File), which may change bounds.

**Scope of the model test.** The test covers ATP in the cytosol only, without other energy carriers or the proton gradient. The four files come from a limited first run and give no estimate of how frequent such cycles are. The repository lists every file tested, with its outcome (appendix B).

**Conditions and independence of the equilibrium constants.** Apparent constants also depend on ionic strength and free magnesium, which are mostly not recorded and are not corrected for. The constants are used as the database gives them; their conventions and units were not checked in the original articles. Three of the five cycles with the largest required error factors share records: the same three constants for glutamate with NAD, all from one source, enter each of them.

**Source of the printed values.** The binding rows were taken from PubMed Central and await comparison with the publisher's version. Other explanations remain possible: a different binding model, standard state or unit, a constant from another method, or a character changed in the conversion of the text.

**Independence of the checks.** The same AI assistant wrote the code that recomputed the numbers in the Lean statements, the file reader, the search and the proofs. An independent repetition by other people is still to be done.

**Prior art.** For two quantities we found no published count: cycles in the enzyme database that fail to close, and binding tables whose entries contradict each other. Our statements that we found no earlier publication rest on two literature searches, which did not cover quality tests of metabolic models or the curation of binding databases.

## 7. Outlook

*Checks against the sources.* The examples of section 4 have not yet been taken back to their sources. The binding rows are to be compared with the publisher's version and read in the context of their articles, the constants of the five cycles with the largest required error factors with the original articles, and the test of the diatom models with the simulation scripts of its article. The authors concerned can then be informed.

*Screening of model repositories.* The test of section 4.1 can be applied to whole collections, with other energy carriers and the proton gradient included.

*Kinetic models.* A kinetic model implies an equilibrium constant for each reversible reaction. The Wegscheider conditions (table 1) then decide whether the constants of the model are consistent.

*Correction to a common pH.* If the equilibrium constants of a cycle are first converted to one pH, the matching window for pH is no longer needed, and the required error factor of a cycle then reflects experimental error alone.

*Formulas, masses and compositions.* An earlier screening of printed formulas against the masses and elemental compositions beside them, made with a separate program, is left to a separate report.

## Appendix A. The seven further cycles

Table 6 lists the cycles with a closure gap whose required error factor is at most 1.41. The pH window alone could explain a gap of this size in a constant with one proton.

**Table 6.** The seven cycles with a closure gap whose required error factor does not exceed 1.41, in the form of table 4. A lower factor of 1.00 means the intervals without widening.

| Cycle and its reactions | *T*, pH | Sources | Gap | Required error factor, between |
|---|---|---|---|---|
| **Hypoxanthine phosphoribosyltransferase with hypoxanthine and guanine.** Hypoxanthine + 5-phosphoribosyl diphosphate = IMP + pyrophosphate; guanine + 5-phosphoribosyl diphosphate = GMP + pyrophosphate; GMP + hypoxanthine = IMP + guanine | 310.15 K pH 7.4 | 82SAL/GIA; 92KIM/KIN (3 records) | 2.63 | 1.38–1.39 |
| **D-Alanine 2-hydroxymethyltransferase with two substrates.** 2-Methylserine + tetrahydrofolate = 5,10-methylenetetrahydrofolate + D-alanine + H₂O; 2-hydroxymethylserine + tetrahydrofolate = 5,10-methylenetetrahydrofolate + D-serine + H₂O; 2-methylserine = D-alanine + formaldehyde; 2-hydroxymethylserine = D-serine + formaldehyde | 311.15 K pH 7.5 | 62WIL/SNE (4 records) | 2.67 | 1.27–1.28 |
| **Glutamate and methylenetetrahydrofolate dehydrogenases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; 5,10-methylenetetrahydrofolate + NAD = 5,10-methenyltetrahydrofolate + NADH; the same with NADP | 300.15 K pH 6.79 | 67ENG/DAL; 67UYE/RAB; 84RAG/LJU (27 records) | 1.96 | 1.18–1.19 |
| **Purine and pyrimidine nucleoside phosphorylases.** 5-Methyluridine + phosphate = thymine + ribose 1-phosphate; inosine + thymine = 5-methyluridine + hypoxanthine; inosine + phosphate = hypoxanthine + ribose 1-phosphate | 311.15 K pH 7.0 | 63DEV/GOU; 75JEN/NYG; 82SAL/JOR; 91HOR/UEH; 92KIM/KIN (6 records) | 1.26 | 1.07–1.09 |
| **2-Propanol dehydrogenases and glyoxylate reductases, NAD and NADP.** Glycolate + NAD = glyoxylate + NADH; the same with NADP; 2-propanol + NAD = acetone + NADH; the same with NADP | 298.15 K pH 7.85 | 03KIN; 55ZEL; 66CAR/HUL; 68KOH/JAK2; 80COO/BLA (13 records) | 1.16 | 1.03–1.04 |
| **Glutamate and 4-hydroxybutanoate dehydrogenases, NAD and NADP.** Glutamate + NAD + H₂O = 2-oxoglutarate + NADH + ammonia; the same with NADP; 4-hydroxybutanoate + NAD = 4-oxobutanoate + NADH; 4-oxobutanoate + NADPH = 4-hydroxybutanoate + NADP | 300.15 K pH 7.06 | 38EUL/ADL; 53OLS/ANF; 60NIR/JAK; 67ENG/DAL; 85HEA/CHU (42 records) | 1.08 | 1.02–1.03 |
| **Hydrolysis of fructose phosphates.** Fructose 1,6-bisphosphate + H₂O = fructose 6-phosphate + phosphate; fructose 6-phosphate + H₂O = fructose + phosphate; fructose 1-phosphate + H₂O = fructose + phosphate; fructose 1,6-bisphosphate + H₂O = fructose 1-phosphate + phosphate | 311.15 K pH 5.8 | 49MEY/GRE (4 records) | 1.03 | 1.00–1.01 |

## Appendix B. The repository

The library is public at [https://github.com/BogdanDidenko/biocore-lean](https://github.com/BogdanDidenko/biocore-lean). It has four parts.

- *The core* (folder `BioCore`). Its subfolder `Laws` holds the laws of direction and of state functions and the theorems that use several laws; `Theory` holds conservation, balances and certificates; `Data` holds the definitions of formulas and reactions; `Imported` holds the links to ATLAS. The core contains no data.
- *Data from public databases* (folder `BioCoreMaterial`): formulas, masses and the reactions of Rhea, with the statements that follow from them.
- *Tests and examples* (folder `BioCoreTest`): the examples of section 4 (table 8) and the two automatic checks of section 2.3.
- *Material of this article* (folder `paper`). Its subfolder `data` holds four tables: the ATP-generating cycles with the SHA-256 hash of each model file; every model file tested, with its outcome; the cycles of equilibrium constants that fail to close, with the two factors of each; and all 28 cycles with a matched condition. Its subfolder `code` holds the file reader with the test for ATP-generating cycles, the program that enumerates and matches the cycles of equilibrium constants, and the notebook cells that wrote the Lean file of these cycles and drew the figures.

**Table 7.** Names in Lean of the theorems of table 1, in the same order.

| Statement of table 1 | Name in Lean |
|---|---|
| Reachability by conserving steps | `reflTransGen_chemStep_iff` |
| Unknown reactions | `IsAdmissible.not_reflTransGen` |
| Certificate for an impossible net change | `not_exists_flux_iff_exists_certificate` |
| Balances known within intervals | `not_exists_within_iff_certificate` |
| Loop characterisation | `excluded_iff_containsLoop` |
| Certificates with bounds on potentials | `excludedWithin_iff_certificate` |
| Certificates with bounds on activities | `excludedWithinActivities_iff_certificate` |
| Net conversion runs downhill | `dotProduct_net_neg` |
| Yield ceiling of a coupled process | `yield_lt` |
| Existence of some conserving network | `exists_network_iff` |
| Cycle criterion for reaction values | `fromSpeciesValues_iff_cycles` |
| Wegscheider conditions | `equilibriumConstants_consistent_iff` |
| Cycle criterion with bounds | `excludedWithin_iff_cycle` |
| Spontaneous loop against bounded energies | `not_fromSpeciesValuesWithin_of_spontaneous_loop` |
| Closed system | `ClosedSystem.gibbs_antitoneOn` |
| No return | `ClosedSystem.no_return` |
| Gibbs energy against its constant | `no_temperature_of_too_negative` |
| The mirror statement | `no_temperature_of_too_small` |

**Table 8.** The examples and their Lean sources, all in the folder `BioCoreTest`. The file of binding rows holds a fifth row, left out of table 5 because its source describes a sequential binding model.

| Published object | Laws used | Statement refused | Declared premises | Lean file and theorems |
|---|---|---|---|---|
| Model files of table 2 | direction and state functions for the refusal; conservation for the balance of each reaction | the rates of the ATP-generating cycle | ATP hydrolysis in the cytosol is downhill or at equilibrium | `ModelEnergyCycles.lean`; `conserved`, `rates_allowed`, `net_eq`, `refused` under the names `Recon1`, `ILB1027_lipid`, `ILB1025`, `IJN746` |
| Cycles of table 4 and table 6 | state functions and direction; conservation, because the cycle leaves every amount unchanged | the constants of each cycle, taken together, within intervals widened by the lower factor; a witness shows consistency at the upper factor | one temperature and pH for all constants of a cycle | `TecrdbLoops.lean`; `refused` and `consistent` under the names listed below |
| Worked example of section 4.2.2, written by hand with a comment on each law | the same | the same, refused at a factor 1.95 by two routes and consistent at 1.96 | the same | `TecrdbCycles.lean`; `refused`, `refused_by_cycle`, `wide_admissible` |
| Binding rows of table 5 | relation Δ*G* = *RT* ln *K* | the printed Δ*G* together with the printed *K*<sub>d</sub> | standard state 1 mol/L; one binding site; the bounds of table 5 | `BindingTables.lean`; `brca2_kif2c`, `e6ap_row1`, `gm_pp1_row2`, `h2a_h2b_nrp1` |

The cycles of table 4 and table 6 carry, in the order of the tables, the names `Cycle54`, `Cycle26`, `Cycle29`, `Cycle48`, `Cycle40`, `Cycle77`, `Cycle154`, `Cycle122`, `Cycle153`, `Cycle49`, `Cycle127`, `Cycle158`, `Cycle100`, `Cycle51`, `Cycle11`, `Cycle138`, `Cycle53`, `Cycle88`. The records of each cycle, and the hash of their source archive, are listed in the Lean file.

## 8. Statements

### Ethics

This work used only published articles, databases and model files. It involved no human participants, animals or personal data, and required no ethical approval. The authors of the models and of the binding tables have not been contacted.

### Data accessibility

The BioCore library, the Lean statements of the examples, the tables of results and the programs are public in the repository [https://github.com/BogdanDidenko/biocore-lean](https://github.com/BogdanDidenko/biocore-lean); appendix B describes its parts. A snapshot of the repository will be deposited at Zenodo when the article is accepted. The model files are available from the sources given in table 2, and the equilibrium constants at Zenodo [26].

### Declaration of AI use

An AI assistant (Claude, Anthropic) was used throughout this work: to search and read the literature, to write and run the analysis code, to state and prove the Lean theorems, to draw the figures and to draft and revise the text. The author set the questions, chose the direction, and repeatedly corrected both the aims of the study and the standard of rigour applied. These corrections include the rules that no external data enter the core of the library and that every example states its premises. All proofs are checked by the Lean kernel, independently of the assistant. The author has reviewed the manuscript and takes responsibility for its content.

### Authors' contributions

B.D.: conceptualisation, methodology, supervision of the AI-assisted analysis, validation, writing (review and editing).

### Conflict of interest declaration

The author declares no competing interests.

### Funding

The author received no specific funding for this work.

### Acknowledgements

The author thanks the D. F. Chebotarev Institute of Gerontology of the National Academy of Medical Sciences of Ukraine and Dmytro Krasnienkov, head of its Laboratory of Epigenetics, for access to the Claude Science subscription used in this research.

## References

1. Fritzemeier CJ, Hartleb D, Szappanos B, Papp B, Lercher MJ. 2017 Erroneous energy-generating cycles in published genome scale metabolic networks: Identification and removal. *PLOS Computational Biology* **13**, e1005494. (doi:10.1371/journal.pcbi.1005494)
2. Lieven C, Beber ME, Olivier BG, Bergmann FT, Ataman M, Babaei P, Bartell JA, Blank LM, Chauhan S, Correia K *et al.* 2020 MEMOTE for standardized genome-scale metabolic model testing. *Nature Biotechnology* **38**, 272–276. (doi:10.1038/s41587-020-0446-y)
3. Beard DA, Liang S, Qian H. 2002 Energy Balance for Analysis of Complex Metabolic Networks. *Biophysical Journal* **83**, 79–86. (doi:10.1016/S0006-3495(02)75150-3)
4. Noor E, Lewis NE, Milo R. 2012 A proof for loop-law constraints in stoichiometric metabolic networks. *BMC Systems Biology* **6**, 140. (doi:10.1186/1752-0509-6-140)
5. Gevorgyan A, Poolman MG, Fell DA. 2008 Detection of stoichiometric inconsistencies in biomolecular models. *Bioinformatics* **24**, 2245–2251. (doi:10.1093/bioinformatics/btn425)
6. Jenkinson G, Goutsias J. 2011 Thermodynamically consistent model calibration in chemical kinetics. *BMC Systems Biology* **5**, 64. (doi:10.1186/1752-0509-5-64)
7. Noor E, Haraldsdóttir HS, Milo R, Fleming RMT. 2013 Consistent Estimation of Gibbs Energy Using Component Contributions. *PLoS Computational Biology* **9**, e1003098. (doi:10.1371/journal.pcbi.1003098)
8. Beber ME, Gollub MG, Mozaffari D, Shebek KM, Flamholz AI, Milo R, Noor E. 2022 eQuilibrator 3.0: a database solution for thermodynamic constant estimation. *Nucleic Acids Research* **50**, D603–D609. (doi:10.1093/nar/gkab1106)
9. de Moura L, Ullrich S. 2021 The Lean 4 Theorem Prover and Programming Language. In *Automated Deduction – CADE 28 (Lecture Notes in Computer Science)*, pp. 625–635. (doi:10.1007/978-3-030-79876-5_37)
10. ATLAS contributors. 2026 ATLAS: a Lean 4 library of formalized mathematics. GitHub repository facebookresearch/atlas-lean. https://github.com/facebookresearch/atlas-lean/tree/5bb0413ff5c4659cb8c3180ebdc4be76e82d3c6a (accessed 27 December 2026)
11. The mathlib Community. 2020 The lean mathematical library. In *Proceedings of the 9th ACM SIGPLAN International Conference on Certified Programs and Proofs*, pp. 367–381. (doi:10.1145/3372885.3373824)
12. Bansal P, Morgat A, Axelsen KB, Muthukrishnan V, Coudert E, Aimo L, Hyka-Nouspikel N, Gasteiger E, Kerhornou A, Neto TB *et al.* 2022 Rhea, the reaction knowledgebase in 2022. *Nucleic Acids Research* **50**, D693–D700. (doi:10.1093/nar/gkab1016)
13. Hucka M, Finney A, Sauro HM, Bolouri H, Doyle JC, Kitano H, Arkin AP, Bornstein BJ, Bray D, Cornish-Bowden A *et al.* 2003 The systems biology markup language (SBML): a medium for representation and exchange of biochemical network models. *Bioinformatics* **19**, 524–531. (doi:10.1093/bioinformatics/btg015)
14. Olivier BG, Bergmann FT. 2018 SBML Level 3 Package: Flux Balance Constraints version 2. *Journal of Integrative Bioinformatics* **15**. (doi:10.1515/jib-2017-0082)
15. King ZA, Lu J, Dräger A, Miller P, Federowicz S, Lerman JA, Ebrahim A, Palsson BO, Lewis NE. 2016 BiGG Models: A platform for integrating, standardizing and sharing genome-scale models. *Nucleic Acids Research* **44**, D515–D522. (doi:10.1093/nar/gkv1049)
16. Duarte NC, Becker SA, Jamshidi N, Thiele I, Mo ML, Vo TD, Srivas R, Palsson BØ. 2007 Global reconstruction of the human metabolic network based on genomic and bibliomic data. *Proceedings of the National Academy of Sciences* **104**, 1777–1782. (doi:10.1073/pnas.0610772104)
17. Levering J, Broddrick J, Dupont CL, Peers G, Beeri K, Mayers J, Gallina AA, Allen AE, Palsson BO, Zengler K. 2016 Genome-Scale Model Reveals Metabolic Basis of Biomass Partitioning in a Model Diatom. *PLOS ONE* **11**, e0155038. (doi:10.1371/journal.pone.0155038)
18. Nogales J, Palsson BØ, Thiele I. 2008 A genome-scale metabolic reconstruction of Pseudomonas putida KT2440: iJN746 as a cell factory. *BMC Systems Biology* **2**, 79. (doi:10.1186/1752-0509-2-79)
19. Bornstein BJ, Keating SM, Jouraku A, Hucka M. 2008 LibSBML: an API Library for SBML. *Bioinformatics* **24**, 880–881. (doi:10.1093/bioinformatics/btn051)
20. Swainston N, Smallbone K, Hefzi H, Dobson PD, Brewer J, Hanscho M, Zielinski DC, Ang KS, Gardiner NJ, Gutierrez JM *et al.* 2016 Recon 2.2: from reconstruction to model of human metabolism. *Metabolomics* **12**, 109. (doi:10.1007/s11306-016-1051-4)
21. Brunk E, Sahoo S, Zielinski DC, Altunkaya A, Dräger A, Mih N, Gatto F, Nilsson A, Preciat Gonzalez GA, Aurich MK *et al.* 2018 Recon3D enables a three-dimensional view of gene variation in human metabolism. *Nature Biotechnology* **36**, 272–281. (doi:10.1038/nbt.4072)
22. cdanielmachado. EMBL GEMs: a collection of genome-scale models for bacterial species. GitHub repository cdanielmachado/embl_gems. https://github.com/cdanielmachado/embl_gems/tree/260d0f1 (accessed 27 December 2026)
23. Machado D, Andrejev S, Tramontano M, Patil KR. 2018 Fast automated reconstruction of genome-scale metabolic models for microbial species and communities. *Nucleic Acids Research* **46**, 7542–7553. (doi:10.1093/nar/gky537)
24. Goldberg RN, Tewari YB, Bhat TN. 2004 Thermodynamics of enzyme-catalyzed reactions—a database for quantitative biochemistry. *Bioinformatics* **20**, 2874–2877. (doi:10.1093/bioinformatics/bth314)
25. Goldberg RN, Tewari YB, Bhat TN. 2007 Thermodynamics of Enzyme-Catalyzed Reactions: Part 7—2007 Update. *Journal of Physical and Chemical Reference Data* **36**, 1347–1397. (doi:10.1063/1.2789450)
26. Noor E, Beber ME. 2026 equilibrator-estimator 0.1.0b3: parameters and training data. Version 0.1.0b3. Zenodo. (doi:10.5281/zenodo.25105599)
27. Skobelkina A, Julien M, Jeannin S, Miron S, Egger T, Chaaban R, Bouvignies G, Alghoul E, Ghouil R, Friel C *et al.* 2025 KIF2C condensation concentrates PLK1 and phosphorylated BRCA2 on kinetochore microtubules in mitosis. *Nucleic Acids Research* **53**, gkaf476. (doi:10.1093/nar/gkaf476)
28. Martinez-Zapien D, Ruiz FX, Poirson J, Mitschler A, Ramirez J, Forster A, Cousido-Siah A, Masson M, Pol SV, Podjarny A *et al.* 2016 Structure of the E6/E6AP/p53 complex required for HPV-mediated degradation of p53. *Nature* **529**, 541–545. (doi:10.1038/nature16481)
29. Kumar GS, Choy MS, Koveal DM, Lorinsky MK, Lyons SP, Kettenbach AN, Page R, Peti W. 2018 Identification of the substrate recruitment mechanism of the muscle glycogen protein phosphatase 1 holoenzyme. *Science Advances* **4**, eaau6044. (doi:10.1126/sciadv.aau6044)
30. González-Arzola K, Díaz-Quintana A, Rivero-Rodríguez F, Velázquez-Campoy A, De la Rosa MA, Díaz-Moreno I. 2017 Histone chaperone activity of Arabidopsis thaliana NRP1 is blocked by cytochrome c. *Nucleic Acids Research* **45**, 2150–2165. (doi:10.1093/nar/gkw1215)
31. Chindelevitch L, Trigg J, Regev A, Berger B. 2014 An exact arithmetic toolbox for a consistent and reproducible structural analysis of metabolic network models. *Nature Communications* **5**, 4893. (doi:10.1038/ncomms5893)
32. Ebrahim A, Almaas E, Bauer E, Bordbar A, Burgard AP, Chang RL, Dräger A, Famili I, Feist AM, Fleming RMT *et al.* 2015 Do genome-scale models need exact solvers or clearer standards? *Molecular Systems Biology* **11**, 831. (doi:10.15252/msb.20156157)
33. Chindelevitch L, Trigg J, Regev A, Berger B. 2015 Reply to “Do genome-scale models need exact solvers or clearer standards?” *Molecular Systems Biology* **11**, 830. (doi:10.15252/msb.20156548)
34. Du B, Zhang Z, Grubner S, Yurkovich JT, Palsson BO, Zielinski DC. 2018 Temperature-Dependent Estimation of Gibbs Energies Using an Updated Group-Contribution Method. *Biophysical Journal* **114**, 2691–2702. (doi:10.1016/j.bpj.2018.04.030)
35. Simons M, Washburn J. 2026 Auditing Haldane Consistency in Reversible Enzyme Kinetics: A Curated Two-Sided Backbone and a Labeled Fold-Error Benchmark. Preprint, arXiv:2607.02784.
36. Olsson TSG, Williams MA, Pitt WR, Ladbury JE. 2008 The Thermodynamics of Protein–Ligand Interaction and Solvation: Insights for Ligand Design. *Journal of Molecular Biology* **384**, 1002–1017. (doi:10.1016/j.jmb.2008.09.073)
37. Kandioller W, Theiner J, Keppler BK, Kowol CR. 2022 Elemental analysis: an important purity control but prone to manipulations. *Inorganic Chemistry Frontiers* **9**, 412–416. (doi:10.1039/D1QI01379C)
38. Christmann M. 2025 What I Learned from Analyzing Accurate Mass Data of 3000 Supporting Information Files. *Organic Letters* **27**, 4–7. (doi:10.1021/acs.orglett.4c03458)
39. Manoj A, Aiyer A, Lee A, Saini N, Birla P, Datta D. 2026 No Value Is Better Than a Wrong Value: Finding and Handling Erroneous Data in Literature-Mined Datasets for AI. Preprint, arXiv:2610.34642.
40. Bobbin MP, Sharlin S, Feyzishendi P, Dang AH, Wraback CM, Josephson TR. 2024 Formalizing chemical physics using the Lean theorem prover. *Digital Discovery* **3**, 264–280. (doi:10.1039/D3DD00077J)
41. Ugwuanyi ED, Jones CT, Velkey J, Josephson TR. 2026 LeanBET: Formally-verified surface area calculations in Lean. Preprint, arXiv:2605.16169.
42. Gong J, Qiu Z, Ye S, Fei B, Wang Z, Tang BZ. 2026 ChemLean: Machine-Checked Formalisation and Relation Analysis of Chemical Theories in Lean 4. Preprint, arXiv:2612.24774.
43. Feyzishendi P, Hamer S, Huang J, Josephson TR. 2025 Formal Verification of Isothermal Chemical Reactors. Preprint, arXiv:2509.01130.
44. Dvorak M, Kolmogorov V. 2026 Duality theory in linear optimization and its extensions – formally verified. *Annals of Formalized Mathematics* **2**, 14253. (doi:10.46298/afm.14253)
