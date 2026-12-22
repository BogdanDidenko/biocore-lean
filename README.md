# BioCore

BioCore is a formal framework for deductive reasoning in biochemistry, grounded in fundamental physical laws and designed to remain valid under incomplete biological knowledge. It is written in Lean 4 (release 4.36.0) on Mathlib and reuses proved results of atlas-lean.

The question behind it: how much of biochemistry can be derived deductively from fundamental physical laws alone? Progress is counted in observation models with a proved exact characterisation: an observation is excluded exactly when a certificate exists, and not excluded exactly when a witness exists. Laws enter as definitions of admissible steps, never as Lean axioms. Compositions, mass tables and thermodynamic data are declared premises, and a verdict holds for every world that obeys the stated laws and agrees with the stated data.

A statement here is either derived from stated assumptions and accepted by the Lean kernel, or it is not in the library. The library can say "this cannot be": a state with another total of any element, isotope or charge is reached by no chain of chemical steps, known or unknown. The price is scope: it covers conservation in chemical change, masses of declared compositions and the direction of reactions under the second law, and nothing about what happens in a cell.

## Scope

Statements rest on two admitted laws and on declared data:

- **Law C, conservation in chemical change**: every element, the electric charge, isotopes, nucleon number. With it, the mass of a declared composition under a mass table.
- **Law S, the direction of reactions** (second law at fixed temperature and pressure): a reaction with a nonzero net rate runs down its Gibbs energy of reaction, computed from the chemical potentials of the species. The potentials are unknown real numbers, so a verdict holds for every assignment of them (`BioCore/Laws/Direction.lean`). A verdict about the rates of listed reactions does not depend on the list being complete: other reactions do not change the condition on the listed ones.

- **Law E, enthalpy as a function of state** (first law): declared reaction enthalpies are admissible when some enthalpies of formation give all of them (`BioCore/Laws/StateFunctions.lean`). The same statement for standard Gibbs energies or equilibrium constants gives the Wegscheider conditions of law S. Measured values enter with bounds: declared values within `[lo, hi]` come from species values exactly when no cycle, run forward on `p` and backward on `q`, has `q ⬝ hi < p ⬝ lo` (`fromSpeciesValuesWithin_iff`, Farkas).

Out of scope, because chemistry allows other outcomes or more is needed than chemistry: anything at the level of genes (transcription, the genetic code, decoding), metabolic pathways and any statement that depends on a list of reactions being complete, gene expression, regulation, kinetics (rate laws are empirical), protein function, compartments, rules of valence and bonding.

## Layout

| Path | What it holds | Rule |
|---|---|---|
| `BioCore/Data/` | definitions decided by kernel computation, over the integers: formulas, reactions, balance, polymers, masses in nano-u, isotope labels | no Mathlib import |
| `BioCore/Tables/` | generated data: ChEBI formulas, AME 2020 masses, the UniProt table of residue modifications, measured apparent equilibrium constants (eQuilibrator training data) | generated, do not edit |
| `BioCore/Theory/` | theorems for every reaction and every chain, over rings and the real numbers | on Mathlib |
| `BioCore/Imported/` | the only modules that import atlas-lean, one per topic, re-exported under BioCore names; the map is [docs/reused.md](docs/reused.md) | thin; no proofs |
| `BioCore/Laws/` | admitted laws beyond conservation, as definitions of admissible patterns or data: law S (`Direction.lean`, the loop law), law E and the Wegscheider conditions (`StateFunctions.lean`) | on Mathlib and `Imported` |
| `BioCore/Bridge.lean` | carries a kernel-checked fact of `Data` to a statement of `Theory` | one theorem per notion |
| `BioCore/Rhea/` | every master reaction of Rhea release 143, one theorem per expressible reaction | generated, no Mathlib import |
| `BioCore/Sites/` | proteins as chains of residues with site states | no Mathlib import |
| `BioCore/Plan.lean` | statements that are planned and not proved, as definitions of propositions | asserts nothing; not loaded by `import BioCore` |
| `BioCoreTest/` | the theorems on real material, refused false variants, the axioms check | built by `lake build` |
| `tools/` | generators of the generated files; not trusted | |
| `docs/` | [theory.md](docs/theory.md) (the axiom, the theorems, the limits), [rhea.md](docs/rhea.md) (the reaction library) | |
| `results/` | `rhea_results.parquet`: one row per Rhea reaction with its class, theorem and flags | |

`import BioCore` gives everything except the reaction library; `import BioCore.Rhea` adds it. Rules for changing the repository are in [AGENTS.md](AGENTS.md).

## Build and check

Put the Lean 4.36.0 `bin` directory on `PATH` and run

    lake build

This one command builds the library and the tests and runs the axioms check. It succeeds only if every proof is accepted, there is no warning, and every theorem depends on no axiom other than `propext`, `Classical.choice` and `Quot.sound` (so no `sorry`, no `native_decide`, no declared `axiom`).

The first build clones Mathlib (pinned to tag `v4.36.0`) and atlas-lean (pinned to commit `2e04be2`, which brings its own dependencies cslib and Physlib at the same Lean release) and compiles the part of them that the theory imports: about 3,700 modules, a few minutes on 16 cores (`lake exe cache get` fetches prebuilt files where the network allows). After that, a clean build of this repository takes about 80 s on 16 cores.

## What is checked

| Part | Named theorems |
|---|---|
| Data | 32 |
| Theory | 73 |
| Laws | 12 |
| Bridge | 27 |
| Sites | 51 |
| Reaction library | 18,601 reactions (18,595 balanced, 6 unbalanced), plus list theorems |
| Tests | 43, and 74 examples (among them the refused false variants) |

The axioms check reports 20,230 BioCore theorems and 80 theorems of the imported atlas-lean modules, 50 of them private helpers (the count includes the lemmas that Lean generates for definitions). It selects theorems by the module that declares them, so imported proofs are checked too.

The import-boundary check (`BioCoreTest/Boundary.lean`) fails the build unless every loaded atlas-lean module is on its allowlist, only `BioCore/Imported/` imports atlas-lean, and the imported physics definitions (law S, law E) are used directly only in the law that admits them. It follows every BioCore constant into atlas-lean proofs: 57 atlas-lean constants are reached, 46 of them private helpers, all from allowlisted modules.

**Law S in the tests** (`BioCoreTest/LoopLaw.lean`, an illustrative network of succinate dehydrogenase, fumarate reductase and quinol oxidase): any rates in which the dehydrogenase and the reductase both run forward are refused for every assignment of chemical potentials, because the two form a loop through the quinone pool; dehydrogenase and oxidase forward is admissible, with an integer potential vector checked by the kernel as witness; the oxidase run backward is admissible too, which shows what law S without bounds on the potentials cannot refuse.

**Law S at equilibrium on measured data** (`BioCoreTest/Aconitase.lean`, pre-registered): the three aconitate hydratase reactions at 298.15 K and pH 7.4 form a cycle (citrate ⇌ cis-aconitate + H₂O, isocitrate ⇌ citrate, isocitrate ⇌ cis-aconitate + H₂O). With the measured `K'` and an allowance of 25 % on each, species values exist and the kernel checks them. Within the rounding of their printed digits (two or three significant figures) the values are consistent as well, again with species values checked by the kernel. Only when the printed values are read as exact are they refused: the cycle misses by 0.0008 in `ln K'`, far inside that rounding (half-widths 0.016, 0.003 and 0.011). The refusal shows what reading a printed value as exact does; it is not evidence that the values disagree, and it says nothing about the measurements.

## Planned theorems

Statements that the library does not prove yet. Each is a definition of a proposition in [`BioCore/Plan.lean`](BioCore/Plan.lean), so the build checks that it is well formed against the current library and nothing more. A definition there asserts nothing, no theorem depends on it, and `import BioCore` does not load the file. None of these is an open problem of mathematics: each is expected to follow from known results that are not formalised here. The work is the formalisation, and for some the right statement.

| # | Definition | Statement | Speaks about |
|---|---|---|---|
| 1 | `IntegerCertificateComplete` | whole-number extents through listed reactions with net effect `b` exist exactly when every rational weighting of the rows that is whole on every reaction is whole on `b` | a listed set of reactions |
| 2 | `BalancedSpanOfCertificate` | `k` balanced whole-number vectors with a non-zero `k × k` minor, and a non-zero `d × d` minor of the composition matrix of `k + d` species, show that the balanced real vectors over these species are exactly the combinations of the `k` vectors | every balanced vector over a declared species list; no list of reactions |
| 3 | `ReachIffExtentsUpToPool` | a change of amounts is reached by firing listed reactions, from a start enlarged by some pool of molecules, exactly when it is a combination of the reactions with non-negative whole extents | a listed set of reactions |
| 4 | `IsBalancedIffOnKeySet` | a real vector over a species list is balanced exactly when it is balanced in the quantities named in the formulas | any vector; no reactions |
| 5 | `PairsDoNotDecideWithAllowance` | there are three readings of ions with declared formulas, taken in one run with one unknown calibration offset (bounded) and a relative tolerance (ppm), such that every two hold together for some mass table within the allowance and some offset, and the three do not | measured masses; no reactions |
| 6 | `CombinationCertificateComplete` | observations that share one unknown real mass, under a mass table within an allowance, are jointly impossible exactly when some real weights with zero sum refuse them | measured masses; no reactions |
| 7 | `PeptideCompositionLattice` | two peptides have the same composition exactly when their residue counts differ by a whole-number combination of fourteen listed relations (Leu = Ile, Gln = Ala + Gly, and twelve more; Asn = 2 Gly is not one of them, it is the difference of relations 4 and 5) | the declared residue formulas |
| 8 | `DirectionWithBoundsComplete` | a pattern of rates is admissible under law S for no chemical potentials within given bounds exactly when a combination of the active reactions and two non-negative vectors give a certificate (Motzkin's alternative) | listed reactions, bounds on potentials |

What is known, and where the difficulty is expected:

1. **Whole-number extents.** The integer counterpart of `exists_mulVec_eq_iff_forall_conserved`; a classical result on systems of linear Diophantine equations (the integer analogue of the Farkas lemma). Its certificates are invariants modulo a number, for example a parity. The usual proof goes through the Hermite or Smith normal form of an integer matrix with explicit unimodular transformations. Mathlib `v4.36.0` has the Smith normal form for submodules of free modules over a principal ideal domain, not this statement for matrices; atlas-lean adds the divisibility chain (`Submodule.exists_smith_normal_form_dvd_chain`), the expected base of the proof.
2. **Forced stoichiometry.** `BioCoreTest.Harder.combustion_forced` is one instance (`k = 1`, `d = 3`), proved by hand. The statement follows from rank and nullity, both available in atlas-lean (the kernel of `S` has dimension `r - rank S`; a non-zero minor of order `k` gives rank at least `k`). The work is to connect the two minors to `Matrix.rank` when the rows are an infinite type (`Qty`), and to make the premises convenient to discharge by kernel computation.
3. **Reachability with whole molecules.** `reflTransGen_of_reach` goes from the data layer to the real theory. The plain converse is false: a chain of chemical steps needs no reaction list and ignores whether a molecule is there. The statement here is a candidate; it may need further premises, and finding its right form is part of the work. Without the added pool the question is reachability in a Petri net, which is decidable but has no elementary bound on its cost, so no simple exact criterion is expected.
4. **Finitely many rows.** Small. The rows outside `keySet sp` are zero. Once proved, the theorems that need finitely many rows (weighted sums, both completeness theorems) apply to `speciesMatrixReal`; today `stateMass_eq_of_reflTransGen` carries its own argument for this.
5. **Pairs do not decide under an allowance.** Small. With an exact table, pairs decide (`exists_shared_iff_pairwise`). A witness to try: observations of the unknown species with 0, 1 and 2 added hydrogen atoms, intervals of zero width at `a`, `a + w - e` and `a + 2 w`, where `w` is the library mass of hydrogen and `e > 0` its allowance.
6. **Completeness of combination certificates.** Expected from `exists_nonneg_mulVec_eq_iff`: write the observations and the allowance as one system of linear inequalities and read the weights off the multipliers. The allowance enters through the combined composition, which is sharper than the bound of `not_forall_mem_Icc_of_combination` (that theorem is sound and not complete). Evidence so far: a numerical comparison on random instances by linear programming agreed in every case; that is not a proof. The shared mass is a real number, so this is the statement for the relaxed problem.
7. **Coincidences of composition between peptides.** The statement uses residue formulas with declared charges. For neutral residues the relations span a space of dimension 15, not 14: Lys-Tyr and Pro-Pro-Pro have the same neutral composition and different declared compositions. What a mass spectrometer compares is neutral residues plus protons, so the statement is to be restated for neutral residues and protonated ions before it is proved. The converse of `amount_chainFormula_perm` is false: Asn and Gly-Gly are not rearrangements of each other and have the same composition. The fourteen relations were computed outside Lean by lattice reduction. The kernel checks that each is a relation and that the residues name no other quantity (two `example`s in the file); that they generate every relation is the planned theorem. Expected route: a whole-number matrix with a whole-number inverse that carries the composition matrix of the 21 residues to a triangular form, checked by kernel computation.

8. **Law S with bounds.** Motzkin's transposition theorem, expected from the linear-programming duality of atlas-lean. Without bounds it is the loop law, which is proved (`BioCore.Laws.Direction.excluded_iff_containsLoop`).

**Not planned as a theorem: non-negative whole extents.** Whether listed reactions reach a net effect with non-negative whole extents is the feasibility problem of integer programming, which is NP-complete in general, so no family of short certificates that is complete for it is expected. `BioCoreTest.Harder.whole_nonneg_gap` is a proved instance in which non-negative real extents exist, whole extents exist, and non-negative whole extents do not: neither kind of certificate refuses it.

## How to read the results

- **A data definition is an assumption.** Formulas, charges and masses are copied from the sources named in `NOTICE.md`. The kernel checks what follows from them, not that they describe the real molecule.
- **A balanced reaction is not a reaction that happens.** Nothing here says which reactions occur in a cell, or that a list of reactions is complete.
- **Agreement with Rhea is the expected outcome.** The source is curated, so the confirmations are a check of the library and not a finding. Details and caveats: [docs/rhea.md](docs/rhea.md).
- **A verdict is relative to the declared boundary.** An input that is not declared lifts any conservation verdict (`exists_input_reflTransGen`).
- **The amounts in the tests are illustrations**, labelled as such. No test states that a published result is wrong.

## Prior work

The general theorems have precedents: element balance with a proved boolean check in Coq (`CharlesCNorton/rfna-verified`); balance with a charge coordinate, reaction extents and exact and nominal masses in Lean 4 on Mathlib (`facebookresearch/atlas-lean`, now a dependency: BioCore imports its stoichiometric balance, its linear-programming duality, its loop law and its feasible-flux definition, and its thermochemistry module (Hess, Kirchhoff) is the planned base of law E); Farkas' lemma and linear-programming duality over linearly ordered fields in Lean 4 (`madvorak/duality`, Dvorak and Kolmogorov, Annals of Formalized Mathematics 2026, doi:10.46298/afm.14253); reaction-network theory and kinetics in Lean 4 (`marpaia/crnt-lean`, `humanfia/chemlib`); database-scale balance checks by ordinary programs (for example doi:10.1186/1471-2105-7-517). A search on 2026-11-21 and 22 did not find a curated reaction database checked by a proof-assistant kernel; that is a statement about that search and its limits (its record is in the git history, `docs/prior_work/` at commit `e8ee07d`).

## Licence

- **Code** (`.lean`, `.py`, `.toml` and other build files): Apache License 2.0, see `LICENSE`.
- **Text and result tables written for this project:** Creative Commons Attribution 4.0 International, see `LICENSE-CC-BY-4.0.txt`.
- **Third-party data** embedded in generated files and tables stay under the terms of their sources, see `NOTICE.md`.
- **atlas-lean** is a build dependency, fetched by `lake`; no file of it is included here. Its `LICENSE` is the Apache License 2.0 preceded by one line of its own: "Codebase is not intended for use to train, fine-tune, distill, evaluate, or otherwise develop ML models". Users of BioCore should read it; see `NOTICE.md`.

Copyright 2026 Bogdan Didenko.
