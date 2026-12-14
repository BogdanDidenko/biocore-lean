# BioCore

Proof-checked chemistry bookkeeping for molecular biology, in Lean 4 (release 4.36.0) on Mathlib.

A statement here is either derived from stated assumptions and accepted by the Lean kernel, or it is not in the library. The library can say "this cannot be": a state with another total of any element, isotope or charge is reached by no chain of chemical steps, known or unknown. The price is scope: it covers conservation in chemical change and masses of declared compositions, and nothing about what happens in a cell.

## Scope

Statements rest on conservation in chemical change (every element, the electric charge, isotopes, nucleon number), on the mass of a declared composition under a mass table, and on compositions of these.

Out of scope, because chemistry allows other outcomes or more is needed than chemistry: anything at the level of genes (transcription, the genetic code, decoding), metabolic pathways and any statement that depends on a list of reactions being complete, gene expression, regulation, kinetics, protein function, compartments.

## Layout

| Path | What it holds | Rule |
|---|---|---|
| `BioCore/Data/` | definitions decided by kernel computation, over the integers: formulas, reactions, balance, polymers, masses in nano-u, isotope labels | no Mathlib import |
| `BioCore/Tables/` | generated data: ChEBI formulas, AME 2020 masses, the UniProt table of residue modifications | generated, do not edit |
| `BioCore/Theory/` | theorems for every reaction and every chain, over rings and the real numbers | on Mathlib |
| `BioCore/Bridge.lean` | carries a kernel-checked fact of `Data` to a statement of `Theory` | one theorem per notion |
| `BioCore/Rhea/` | every master reaction of Rhea release 143, one theorem per expressible reaction | generated, no Mathlib import |
| `BioCore/Sites/` | proteins as chains of residues with site states | no Mathlib import |
| `BioCoreTest/` | the theorems on real material, refused false variants, the axioms check | built by `lake build` |
| `tools/` | generators of the generated files; not trusted | |
| `docs/` | [theory.md](docs/theory.md) (the axiom, the theorems, the limits), [rhea.md](docs/rhea.md) (the reaction library) | |
| `results/` | `rhea_results.parquet`: one row per Rhea reaction with its class, theorem and flags | |

`import BioCore` gives everything except the reaction library; `import BioCore.Rhea` adds it. Rules for changing the repository are in [AGENTS.md](AGENTS.md).

## Build and check

Put the Lean 4.36.0 `bin` directory on `PATH` and run

    lake build

This one command builds the library and the tests and runs the axioms check. It succeeds only if every proof is accepted, there is no warning, and every theorem depends on no axiom other than `propext`, `Classical.choice` and `Quot.sound` (so no `sorry`, no `native_decide`, no declared `axiom`).

The first build clones Mathlib (pinned to tag `v4.36.0`) and compiles the part of it that the theory imports: about 2,600 modules, a few minutes on 16 cores (`lake exe cache get` fetches prebuilt files where the network allows). After that, a clean build of this repository takes about 80 s on 16 cores.

## What is checked

| Part | Named theorems |
|---|---|
| Data | 29 |
| Theory | 52 |
| Bridge | 14 |
| Sites | 51 |
| Reaction library | 18,601 reactions (18,595 balanced, 6 unbalanced), plus list theorems |
| Tests | 18, and 48 examples (among them the refused false variants) |

The axioms check reports 20,017 theorems (the count includes the lemmas that Lean generates for definitions).

## How to read the results

- **A data definition is an assumption.** Formulas, charges and masses are copied from the sources named in `NOTICE.md`. The kernel checks what follows from them, not that they describe the real molecule.
- **A balanced reaction is not a reaction that happens.** Nothing here says which reactions occur in a cell, or that a list of reactions is complete.
- **Agreement with Rhea is the expected outcome.** The source is curated, so the confirmations are a check of the library and not a finding. Details and caveats: [docs/rhea.md](docs/rhea.md).
- **A verdict is relative to the declared boundary.** An input that is not declared lifts any conservation verdict (`exists_input_reflTransGen`).
- **The amounts in the tests are illustrations**, labelled as such. No test states that a published result is wrong.

## Prior work

The general theorems have precedents: element balance with a proved boolean check in Coq (`CharlesCNorton/rfna-verified`); balance with a charge coordinate, reaction extents and exact and nominal masses in Lean 4 on Mathlib (`facebookresearch/atlas-lean`, whose names this library uses for those notions); reaction-network theory and kinetics in Lean 4 (`marpaia/crnt-lean`, `humanfia/chemlib`); database-scale balance checks by ordinary programs (for example doi:10.1186/1471-2105-7-517). A search on 2026-11-21 and 22 did not find a curated reaction database checked by a proof-assistant kernel; that is a statement about that search and its limits (its record is in the git history, `docs/prior_work/` at commit `e8ee07d`).

## Licence

- **Code** (`.lean`, `.py`, `.toml` and other build files): Apache License 2.0, see `LICENSE`.
- **Text and result tables written for this project:** Creative Commons Attribution 4.0 International, see `LICENSE-CC-BY-4.0.txt`.
- **Third-party data** embedded in generated files and tables stay under the terms of their sources, see `NOTICE.md`.

Copyright 2026 Bogdan Didenko.
