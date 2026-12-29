# BioCore: a Lean 4 library for biochemistry

**Statements open for a proof:** [project board](https://github.com/users/BogdanDidenko/projects/4) · [how to take one](CONTRIBUTING.md) · [the table below](#planned-theorems)

BioCore (`biocore-lean`) is an open library for the Lean 4 proof assistant (theorem prover), built on Mathlib, for the part of biology and biochemistry that follows from physical law: conservation of chemical elements and charge, the direction of reactions under the second law, and Gibbs energy and enthalpy as functions of state. It applies them to metabolic networks, published equilibrium constants and the reactions of the Rhea database. It does not cover genes, the genetic code, regulation, kinetics or protein function; [Lean for biology: which library covers what](docs/lean-for-biology.md) says where to look for those.

**Try it on a network of your own:** [`tools/find_witness.py`](docs/witnesses.md) takes a reaction network and a question as JSON and prints the verdict, "possible" with a witness or "impossible" with a certificate, as Lean text that the kernel checks.

BioCore is a formal framework for deductive reasoning in biochemistry, designed to remain valid under incomplete biological knowledge. It is written in Lean 4 (release 4.36.0) and reuses proved results of Mathlib and atlas-lean.

The question behind it: how much of biochemistry can be derived deductively from fundamental physical laws alone? A statement here is either derived from stated assumptions and accepted by the Lean kernel, or it is not in the library. The library can say "this cannot be", for every chain of chemical steps and every network of reactions, known or unknown. Where it can, a result is an exact characterisation: an observation is excluded exactly when a certificate exists, and not excluded exactly when a witness exists.

The price is scope. The library covers conservation in chemical change, masses of declared compositions, the direction of reactions under the second law, and values that are functions of state. It says nothing about what happens in a cell.

## The three laws

Laws enter as definitions of admissible steps or data, never as Lean axioms. A verdict holds for every world that obeys the stated laws and agrees with the stated data.

- **Law C, conservation in chemical change**: every element, the electric charge, isotopes, nucleon number. A chemical step changes the amounts by a vector with zero total of every conserved quantity; no list of reactions is involved (`ChemStep`, `BioCore/Theory/Conservation.lean`).
- **Law S, the direction of reactions** (second law at fixed temperature and pressure): a reaction with a nonzero net rate runs down its Gibbs energy of reaction, computed from the chemical potentials of the species (`Admissible`, `BioCore/Laws/Direction.lean`). The potentials are unknown real numbers or are known within declared bounds.
- **Law E, values that are functions of state** (first law): declared reaction enthalpies are admissible when some enthalpies of formation give all of them; the same form for standard Gibbs energies gives the Wegscheider conditions (`BioCore/Laws/StateFunctions.lean`).

Out of scope, because chemistry allows other outcomes or more is needed than chemistry: anything at the level of genes, metabolic pathways and any statement that depends on a list of reactions being complete, gene expression, regulation, rate laws (kinetics is empirical; where rates appear, only their signs are constrained, by law S), protein function, compartments, rules of valence and bonding.

## What is proved

All of this is known physics or known mathematics. What the library adds is the kernel-checked form, for every network and without a rate law. Details: [docs/theory.md](docs/theory.md).

| Law | Result | Theorem |
|---|---|---|
| C | a state is reached by some chain of chemical steps exactly when every conserved total agrees; adding unknown reactions never overturns a verdict | `reflTransGen_chemStep_iff`, `IsAdmissible.not_reflTransGen` |
| C | a net change is an effect of listed reactions exactly when no certificate exists: extents of any sign, non-negative extents (Farkas), whole-number extents | `exists_mulVec_eq_iff_forall_conserved`, `not_exists_flux_iff_exists_certificate`, `exists_int_mulVec_eq_iff` |
| C | products observed next to an unknown remainder fit the budget of every conserved quantity, and nothing more follows | `budget_bound`, `exists_observed_iff` |
| C | in every admissible world, non-negative observed products whose species each hold at most `m` units (`0 ≤ m`) of one coordinate per unit of another coordinate with non-negative entries hold at most `m` times the starting total of that other | `budget_bound_of_ratio` |
| C | an open system at a steady state: what enters equals what leaves, for every set of reactions | `mulVec_inflow_eq_mulVec_outflow` |
| C | measured rates within intervals are inconsistent with linear balances exactly when a certificate exists | `not_exists_within_iff_certificate` |
| C | for a compound of C, H and O, a net change of the amounts of the compound, O₂, CO₂ and H₂O is balanced exactly when it is a multiple of one reaction; the four species are a premise, and a product with no column, such as CO, is not covered | `oxidation_balanced_iff` |
| C | a compound of C, H and O with its own oxygen followed as a label, within nine listed species (the compound with all of its oxygen labelled, and every labelled form of O₂, CO₂ and water; one unit of the compound consumed and no other species but unlabelled O₂ consumed): a balanced change with `L` of its oxygen atoms in CO₂ exists exactly when `0 ≤ y` and `0 ≤ L ≤ min z (2 * x)`, and exactly when `max 0 (z - y / 2) ≤ L ≤ min z (2 * x)` if the amounts of labelled O₂ do not change; under the hypotheses of the first, and for `0 ≤ mO`, the mass of its carbon and of its oxygen found in CO₂ lies between `x * mC` and `x * mC + min z (2 * x) * mO` | `oxidation_labelled_oxygen_iff`, `oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen`, `oxidation_labelled_mass_mem_Icc` |
| C, masses | a measured mass against a declared composition under any mass table within an allowance; several masses that share an unknown composition; a mass never fixes a sequence | `exactMass_notMem_Icc`, `exists_shared_iff_pairwise`, `not_exists_iff_exists_combination_allowance`, `exactMass_chainFormula_perm` |
| S | a pattern of rates is admissible for no potentials exactly when it contains a loop | `excluded_iff_containsLoop` |
| S | with potentials, or standard potentials and activities, known within bounds: refused for every value in the box exactly when a certificate exists | `excludedWithin_iff_certificate`, `excludedWithinActivities_iff_certificate` |
| S | every running network has a net conversion of negative Gibbs energy; so the yield of an uphill conversion driven by another is below the ratio of their Gibbs energies, for every pathway | `dotProduct_net_neg`, `yield_lt` |
| C + S | with potentials within bounds, a net conversion is performed by some network exactly when it is balanced and one inequality holds | `exists_network_iff` |
| C + S | verdicts of law S do not depend on the potentials assigned to the elements | `admissible_add_conserved_iff` |
| S + state function | in a closed system the Gibbs energy never increases, and the system never returns to a state it has left (it can oscillate for a while; exact return is what is excluded) | `ClosedSystem.gibbs_antitoneOn`, `ClosedSystem.no_return` |
| S + ideal dilute model | at most one equilibrium per composition class | `ideal_equilibrium_unique` |
| S + ideal dilute model | an equilibrium in every composition class, with or without a conservation law; with the row above, exactly one | `ideal_equilibrium_exists`, `ideal_equilibrium_existsUnique` |
| E | declared reaction values come from species values exactly when every cycle sums them to zero; with bounds, exactly when no cycle certificate exists | `fromSpeciesValues_iff_cycles`, `fromSpeciesValuesWithin_iff`, `equilibriumConstants_consistent_iff` |

## Layout

The repository has three Lean libraries, and only the first is the core.

**The core, `BioCore/`.** Definitions, theorems for every reaction and every chain, and the admitted laws. It contains no data from external databases: no formula of a real molecule, no mass table, no reaction list, no measured constant. Its trust base is the Lean kernel, Mathlib, the allowlisted atlas-lean modules and the admitted laws.

| Path | What it holds | Rule |
|---|---|---|
| `BioCore/Data/` | definitions decided by kernel computation, over the integers: formulas, reactions, balance, polymers, weighted sums, mass intervals | no Mathlib import, no tables |
| `BioCore/Theory/` | theorems for every reaction and every chain, over rings and the real numbers | on Mathlib |
| `BioCore/Imported/` | the only modules that import atlas-lean, one per topic, re-exported under BioCore names; the map is [docs/reused.md](docs/reused.md) | thin; no proofs |
| `BioCore/Laws/` | admitted laws beyond conservation, as definitions of admissible patterns or data: law S (`Direction.lean`, the loop law), law E and the Wegscheider conditions (`StateFunctions.lean`); laws used together: a network seen from outside (`NetConversion.lean`), a closed system (`ClosedSystem.lean`), existence and uniqueness of an ideal equilibrium (`IdealEquilibrium.lean`) | on Mathlib and `Imported` |
| `BioCore/Bridge.lean` | carries a kernel-checked fact of `Data` to a statement of `Theory` | one theorem per notion |
| `BioCore/Plan.lean` | statements that are planned and not proved, as definitions of propositions | asserts nothing; not loaded by `import BioCore` |

**What the core is applied to, `BioCoreMaterial/`. Not part of the core.** Everything here depends on data copied from external databases. The kernel checks what follows from the copied data; it cannot check that a copied formula describes the real molecule. Most of these data are well-established facts (the formula of glucose is not in doubt), but they are established by experiment and curated by people, not derived, so every theorem here is conditional on its data, and no core theorem uses any of it.

| Path | What it holds | Rule |
|---|---|---|
| `BioCoreMaterial/Tables/` | generated data: ChEBI formulas, AME 2020 masses, the UniProt table of residue modifications, measured apparent equilibrium constants (eQuilibrator training data) | generated, do not edit |
| `BioCoreMaterial/Mass.lean`, `Labels.lean` | masses and isotope labels under the library mass table; the allowances | no Mathlib import |
| `BioCoreMaterial/Synthesis.lean`, `Peptide.lean`, `PeptideMass.lean` | RNA, DNA and peptides built from ChEBI monomer formulas | |
| `BioCoreMaterial/Sites/` | proteins as chains of residues with site states | no Mathlib import |
| `BioCoreMaterial/Rhea/` | every master reaction of Rhea release 143, one theorem per expressible reaction | generated, no Mathlib import |
| `BioCoreMaterial/Plan.lean` | a planned statement about the declared residue formulas | asserts nothing |

**Tests and the rest.**

| Path | What it holds | Rule |
|---|---|---|
| `BioCoreTest/` | the theorems on real material, refused false variants, the axioms check, the boundary checks | built by `lake build` |
| `tools/` | generators of the generated files; not trusted; `find_witness.py` finds a witness or a certificate for a network of your own and prints it as Lean text ([docs/witnesses.md](docs/witnesses.md)) | |
| `docs/` | [theory.md](docs/theory.md) (the laws, the theorems, the limits), [reused.md](docs/reused.md) (what comes from atlas-lean), [rhea.md](docs/rhea.md) (the reaction library), [priorities.md](docs/priorities.md) (which theorems to prove next), [statements.md](docs/statements.md) (how a theorem is stated), [lean-for-biology.md](docs/lean-for-biology.md) (other Lean libraries for biology and chemistry) | |
| `results/` | `rhea_results.parquet`: one row per Rhea reaction with its class, theorem and flags | |

The separation is enforced by the build: `BioCoreTest/Boundary.lean` fails if a core module imports a module of `BioCoreMaterial` or `BioCoreTest`, or if a core constant uses a constant declared there.

`import BioCore` gives the core. `import BioCoreMaterial` adds the material except the reaction library; `import BioCoreMaterial.Rhea` adds that. Rules for changing the repository are in [AGENTS.md](AGENTS.md).

## Build and check

Put the Lean 4.36.0 `bin` directory on `PATH` and run

    lake build

This one command builds the core, the material and the tests and runs the axioms and boundary checks. It succeeds only if every proof is accepted, there is no warning, and every theorem depends on no axiom other than `propext`, `Classical.choice` and `Quot.sound` (so no `sorry`, no `native_decide`, no declared `axiom`).

The first build clones Mathlib (pinned to tag `v4.36.0`) and atlas-lean (pinned to commit `5bb0413`, which brings its own dependencies cslib and Physlib at the same Lean release) and compiles the part of them that the theory imports: about 4,000 modules, a few minutes on 16 cores (`lake exe cache get` fetches prebuilt files where the network allows). After that, a clean build of this repository takes about 80 s on 16 cores.

## What is checked

| Part | Named theorems |
|---|---|
| **Core** | **177** |
| Data | 16 |
| Theory | 86 |
| Laws | 45 |
| Bridge | 30 |
| **Material (not core; conditional on copied data)** | |
| Molecules (`Mass`, `Labels`, `Synthesis`, `Peptide`, `PeptideMass`) | 17 |
| Sites | 51 |
| Reaction library | 18,601 reactions (18,595 balanced, 6 unbalanced), plus list theorems |
| **Tests** | 200 (125 of them in the generated `TecrdbLoops.lean`, `ModelEnergyCycles.lean` and `WitnessExamples.lean`), and 108 examples (among them the refused false variants) |

The table counts the lines that begin with `theorem` or `lemma` in the files of each part, and for the tests also the lines that begin with `example`; lines that begin with an attribute or with `private` are not counted.

The axioms check reports 21,116 theorems of the core, the material and the tests together and 81 theorems of the imported atlas-lean modules, 51 of them private helpers (the count includes the lemmas that Lean generates for definitions). It selects theorems by the module that declares them, so imported proofs are checked too.

The boundary check (`BioCoreTest/Boundary.lean`) has two parts. First, the core against data: the build fails if any of the 34 core modules imports a module of `BioCoreMaterial` or `BioCoreTest`, or if any of the 548 core constants (generated ones included) uses a constant declared there. Second, atlas-lean: the build fails unless every loaded atlas-lean module is on its allowlist, only `BioCore/Imported/` imports atlas-lean, and the imported physics definitions (law S, law E) are used directly only in the law that admits them. It follows every BioCore constant into atlas-lean proofs: 59 atlas-lean constants are reached, 47 of them private helpers, all from allowlisted modules.

## Tests

`BioCoreTest/` applies the theorems to real material and refuses a false variant of each claim.

- **Conservation and masses**: ChEBI formulas, the two chains of human insulin, the UniProt table of residue modifications, AME 2020 masses (`Species.lean`, `Stoichiometry.lean`, `Mass.lean`, `Harder.lean`).
- **Law S** (`LoopLaw.lean`, an illustrative network of succinate dehydrogenase, fumarate reductase and quinol oxidase): rates in which the dehydrogenase and the reductase both run forward are refused for every assignment of potentials, because the two form a loop through the quinone pool; dehydrogenase and oxidase forward is admissible, with a potential vector checked by the kernel as witness. With potentials within illustrative bounds, the oxidase run backward is refused for every vector in the box.
- **Law S at equilibrium on measured data** (`Aconitase.lean`, pre-registered): the three aconitate hydratase reactions at 298.15 K and pH 7.4 form a cycle. With the measured `K'` and an allowance of 25 % on each, species values exist and the kernel checks them; within the rounding of the printed digits they are consistent as well. Only when the printed values are read as exact are they refused: the cycle misses by 0.0008 in `ln K'`, far inside that rounding. The refusal shows what reading a printed value as exact does; it says nothing about the measurements.
- **Law E** (`StateFunctions.lean`): an illustrative cycle, with a broken variant refused.
- **Published data refused by several laws at once** (audit of December 2026). `TecrdbCycles.lean` and the generated `TecrdbLoops.lean`: cycles of published enzyme equilibrium constants (TECRDB, re-curated release) at matched temperature and pH. For each of eighteen cycles that fail to close, `TecrdbLoops.lean` brackets the error factor that some constant must carry between a refusal and a witness; the hand-written `TecrdbCycles.lean` states one of these cycles law by law, with a second proof from the cycle criterion. Within the refused bounds, the records describe a loop of reactions that changes no amount (law C) and runs down its Gibbs energy in every step (law S), so no species values give those constants (law E, `Laws/DataLoop.lean`). `BindingTables.lean`: five rows of published calorimetry tables whose printed ΔG equals `R T ln K_d` for no temperature of liquid water (laws S and E, `Laws/BindingConstant.lean`). The premises (tolerance, standard state, temperature range) are ours and are stated in each file; a refusal does not say which printed number is wrong.
- **Laws together** (`Combined.lean`): glucose and a fat C₅₅H₁₀₄O₆: the balanced net changes of the compound, O₂, CO₂ and H₂O are the multiples of one reaction (78 O₂, 55 CO₂ and 52 H₂O per fat), and with a fifth column for CO the change `fat + 77.5 O₂ → 54 CO₂ + CO + 52 H₂O` is balanced, so the four species are a premise; with atom masses 12, 1 and 16 every balanced change of the four keeps the total mass; with the fat's own oxygen followed as a label within nine listed species, 0 to 6 of its six oxygen atoms can be found in CO₂ and not 7, so 660 to 756 of its 860 mass units, both ends attained and 757 refused; with no list of species, in every admissible world, from a start that holds 55 carbon atoms and 6 followed oxygen atoms in all (rows with non-negative entries), the observed products hold at most 55 and 6 of them (756 mass units), 55 and 6 attained in one world, and products with 56 carbon atoms are refused; oxalic acid and carbonic acid for the other two bounds; with no list, for a start with one carbon atom, non-negative observed products whose species hold at most two followed oxygen atoms per carbon hold at most two; an illustrative carbon balance refused with a certificate; a ceiling of 5/2 on an illustrative coupled yield, with 2 attained by some network and 3 by none; one equilibrium of an isomerisation; a closed system with a running reaction that satisfies the hypotheses of the closed-system theorems.
- **Verdicts found by a tool** (the generated `WitnessExamples.lean`, from the inputs in `tools/examples/`; see [docs/witnesses.md](docs/witnesses.md)): `tools/find_witness.py` finds the witness or the certificate and the kernel checks it. The respiratory network of `LoopLaw.lean`: the respiring pattern admitted, with and without bounds on the potentials; dehydrogenase and reductase both forward refused by a loop; the oxidase run backward refused within the bounds. Cycle 54 of `TecrdbLoops.lean`: refused with the ranges widened by a factor 5.47, consistent at 5.48. Two steps from glucose to fructose 6-phosphate: the conversion with ATP produced, the one without ATP forbidden by a conserved weight.

## Planned theorems

Statements that the library does not prove yet, and the planned statements proved since; the last column says which. Each open one is a definition of a proposition, so the build checks that it is well formed against the current library and nothing more. A definition there asserts nothing, no theorem depends on it, and `import BioCore` does not load the file. None is an open problem: each is expected to follow from known results. How to take one is in [CONTRIBUTING.md](CONTRIBUTING.md). Where each one stands is on the [project board](https://github.com/users/BogdanDidenko/projects/4). How a statement is to be written is in [docs/statements.md](docs/statements.md); the ranking and the routes are in [docs/priorities.md](docs/priorities.md).

| # | Definition | Where | Statement | Effort | Proof |
|---|---|---|---|---|---|
| 1 | `ClosedSystemComesToRest` | core, [`BioCore/Plan.lean`](BioCore/Plan.lean) | a closed system whose amounts stay away from zero approaches the states where no reaction runs; laws C and S and a Gibbs energy that is a function of state, rates any continuous function of the amounts | about 3 days | open, [#3](https://github.com/BogdanDidenko/biocore-lean/issues/3) |
| 2 | `PeptideCompositionLattice` | material, [`BioCoreMaterial/Plan.lean`](BioCoreMaterial/Plan.lean) | two peptides have the same composition exactly when their residue counts differ by a whole-number combination of fourteen listed relations; to be restated for neutral residues and protonated ions first | 2 to 3 days | open, [#4](https://github.com/BogdanDidenko/biocore-lean/issues/4) |
| 3 | `ReachIffExtentsUpToPool` | core, [`BioCore/Plan.lean`](BioCore/Plan.lean) | a change of amounts is reached by firing listed reactions, from a start enlarged by some pool of molecules, exactly when it is a combination of the reactions with non-negative whole extents | form open; lowest priority | open, [#5](https://github.com/BogdanDidenko/biocore-lean/issues/5) |
| 4 | `YieldCeilingByElectronBalance` | core, [`BioCore/Plan.lean`](BioCore/Plan.lean) | with no oxidant among the species, the products observed next to an unknown remainder hold at most the available electrons (degree of reduction) of the start, for every pathway; so at most 2 ethanol or 24/14 succinic acid per glucose; an upper bound, not claimed to be attained | under a day | open, [#6](https://github.com/BogdanDidenko/biocore-lean/issues/6) |
| 5 | `KineticModelConsistentIffCycles` | core, [`BioCore/Plan.lean`](BioCore/Plan.lean) | a kinetic model that declares a Haldane ratio for each reaction, with rates that run forward below it and backward above it, obeys law S for some standard potentials exactly when every cycle sums the logarithms of the ratios to zero; no rate formula is assumed | 2 to 3 days | open, [#7](https://github.com/BogdanDidenko/biocore-lean/issues/7) |
| – | `IdealEquilibriumExists` | core, [`BioCore/Laws/IdealEquilibrium.lean`](BioCore/Laws/IdealEquilibrium.lean); the definition is removed from `Plan.lean` | an ideal dilute mixture has an equilibrium in every composition class; with `ideal_equilibrium_unique`, exactly one | about 2 days | proved, in a stronger form without conserved weights: `ideal_equilibrium_exists`, `ideal_equilibrium_existsUnique`; by [lupazazaza](https://github.com/lupazazaza), [#1](https://github.com/BogdanDidenko/biocore-lean/pull/1) and [#2](https://github.com/BogdanDidenko/biocore-lean/pull/2) |
| – | `OxidisedMassInCarbonDioxideRange` | core, [`BioCore/Theory/Oxidation.lean`](BioCore/Theory/Oxidation.lean); the definition is removed from `Plan.lean` | a compound of carbon, hydrogen and oxygen is oxidised to CO₂ and water and its own oxygen is followed as a label: within the listed species, how many of its oxygen atoms can be found in CO₂ | half a day | proved, restated: the planned Lean statement was true but had no column for labelled O₂, and its description claimed conservation only. Within nine listed species a balanced change with `L` of the compound's oxygen atoms in CO₂ exists exactly when `0 ≤ y` and `0 ≤ L ≤ min z (2 * x)` (`oxidation_labelled_oxygen_iff`); if the amounts of labelled O₂ do not change, exactly when `max 0 (z - y / 2) ≤ L ≤ min z (2 * x)` (`oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen`); under the hypotheses of the first, and for `0 ≤ mO`, the mass found in CO₂ lies between `x * mC` and `x * mC + min z (2 * x) * mO` (`oxidation_labelled_mass_mem_Icc`). [#11](https://github.com/BogdanDidenko/biocore-lean/issues/11), [#12](https://github.com/BogdanDidenko/biocore-lean/pull/12) |

**Not planned as a theorem: non-negative whole extents.** Whether listed reactions reach a net effect with non-negative whole extents is the feasibility problem of integer programming, which is NP-complete in general, so no family of short certificates that is complete for it is expected. `BioCoreTest.Harder.whole_nonneg_gap` is a proved instance in which non-negative real extents exist, whole extents exist, and non-negative whole extents do not.

## How to read the results

- **A data definition is an assumption.** Formulas, charges and masses are copied from the sources named in `NOTICE.md`. The kernel checks what follows from them, not that they describe the real molecule.
- **A balanced reaction is not a reaction that happens.** Nothing here says which reactions occur in a cell, or that a list of reactions is complete.
- **Agreement with Rhea is the expected outcome.** The source is curated, so the confirmations are a check of the library and not a finding. Details and caveats: [docs/rhea.md](docs/rhea.md).
- **A verdict is relative to the declared boundary.** An input that is not declared lifts any conservation verdict (`exists_input_reflTransGen`).
- **The amounts in the tests are illustrations**, labelled as such. No test states that a published result is wrong.

## Prior work

The general theorems have precedents. Element balance with a proved boolean check in Coq (`CharlesCNorton/rfna-verified`). Balance with a charge coordinate, reaction extents, thermochemistry, the loop law and the feasible-flux definition in Lean 4 on Mathlib (`facebookresearch/atlas-lean`, a dependency; what BioCore takes from it is listed in [docs/reused.md](docs/reused.md)). Farkas' lemma and linear-programming duality over linearly ordered fields in Lean 4 (`madvorak/duality`, Dvorak and Kolmogorov, Annals of Formalized Mathematics 2026, doi:10.46298/afm.14253). Reaction-network theory with mass-action kinetics in Lean 4 (`marpaia/crnt-lean`, `humanfia/hoa-qed`; global convergence for detailed-balanced systems, arXiv:2610.30808): these assume a rate law, which BioCore does not. Database-scale balance checks by ordinary programs (for example doi:10.1186/1471-2105-7-517). A search on 2026-11-21 and 22 did not find a curated reaction database checked by a proof-assistant kernel; that is a statement about that search and its limits (its record is in the git history, `docs/prior_work/` at commit `e8ee07d`).

## Licence

- **Code** (`.lean`, `.py`, `.toml` and other build files): Apache License 2.0, see `LICENSE`.
- **Text and result tables written for this project:** Creative Commons Attribution 4.0 International, see `LICENSE-CC-BY-4.0.txt`.
- **Third-party data** embedded in generated files and tables stay under the terms of their sources, see `NOTICE.md`.
- **atlas-lean** is a build dependency, fetched by `lake`; no file of it is included here. Its `LICENSE` is the Apache License 2.0 preceded by one line of its own: "Codebase is not intended for use to train, fine-tune, distill, evaluate, or otherwise develop ML models". Users of BioCore should read it; see `NOTICE.md`.

Copyright 2026 Bogdan Didenko.

## How to cite

Didenko B. 2026 BioCore: a Lean library that turns published biochemical data into checkable impossibility statements. Manuscript submitted for publication. https://github.com/BogdanDidenko/biocore-lean

The file `CITATION.cff` holds the same entry in machine-readable form; GitHub shows it under "Cite this repository". It will be updated with the DOI of the preprint and of the journal article when they are available. The manuscript is in `paper/`: the journal layout in `paper/submission/` and a plain preprint layout in `paper/preprint/`.
