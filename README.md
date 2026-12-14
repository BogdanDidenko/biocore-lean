# BioCore 0.4

Proof-checked chemistry bookkeeping for molecular biology in Lean 4 (release 4.36.0) on Mathlib.

A statement here is either derived from stated assumptions and accepted by the Lean kernel, or it is not in the library. The price is scope: the library covers conservation in chemical change and masses of declared compositions, and nothing about what happens in a cell.

## What changed in 0.4 (2026-12-14)

The library was rewritten on Mathlib and over the real numbers.

- **Theory layer** (`BioCore/Chemistry/`): balance as a matrix equation `A *ᵥ ν = 0` over any commutative ring; impossibility for every chain of chemical steps, with chains as `Relation.ReflTransGen`; budgets, certificates and exact masses over ordered rings and the real numbers. Amounts, extents and masses are real numbers; nothing is rounded in prose.
- **Data layer** (`BioCore/Core.lean` … `BioCore/Data/`, the reaction, site and damage libraries): integer formulas and tables, decided by kernel computation. It does not import Mathlib.
- **Bridge** (`BioCore/Bridge/`): one theorem per notion carries a kernel-checked integer fact to the real statement. There is no cost per reaction: every reaction of the library that the kernel checked is balanced over `ℚ` and `ℝ` by `isBalanced_real`.
- **Names** follow Mathlib conventions and, where a notion exists in `facebookresearch/atlas-lean`, its name (`IsBalanced`, `amountAfterExtents`, `exactMass`, `nominalMass`, …). The full table of old and new names is [docs/rename_table.md](docs/rename_table.md).
- Every file is a Lean module (`module`, `public import`, `@[expose] public section`).

Mathlib is a dependency pinned to tag `v4.36.0` (commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`). Only the part of Mathlib that the theory layer imports is compiled.

## Scope

The repository keeps only statements that rest on conservation in chemical change (every element, the electric charge, isotopes, nucleon number), on the molecular mass of a declared composition under a mass table, and on compositions of these.

Not in the library, because chemistry allows other outcomes or more is needed than chemistry:

- **Everything at the level of genes**: maps between DNA and RNA sequences, the genetic code, decoding, reading frames. Polymerase errors, RNA editing, damage, mistranslation, frameshifting, readthrough and recoding give other outcomes.
- **Statements that depend on a list of reactions being complete**, and statements that need a further axiom (valence rules, base pairing, dimensions, membrane topology).
- Gene expression, regulation, kinetics, protein function and the relation between RNA and protein levels.

Files removed under this rule on 2026-12-13 remain in the git history (gene level: last present at commit b7c89d4; the others: 2b9a120).

## What is in it

| Part | Content | Size |
|---|---|---|
| Kernel (`BioCore/Core.lean`, `Polymer.lean`, `Alphabet.lean`, `Synthesis.lean`, `Firing.lean`, `Data/Monomers.lean`) | formulas, reactions, balance and its decision procedure, reachability and conservation; stepwise synthesis of RNA, DNA and peptides is balanced for every sequence of units; a strict firing rule and states compared by content | 38 theorems |
| Data (`BioCore/Data/`) | mass table and isotope table in nano-u (AME 2020), weighted sums, printed masses as intervals with a decidable miss, isotope-labelled compositions, peptide compositions and ions, the UniProt table of residue modifications | 13 theorems |
| Theory (`BioCore/Chemistry/`) | Axiom C as the admissible step; a state with another total of any element, isotope or charge is unreachable by every chain of chemical steps, known or unknown; conservation is all that Axiom C says; verdicts hold in every admissible world and are relative to the declared boundary; budgets for products next to an unknown remainder; certificates for constraints of different kinds; exact mass under every real mass table within a stated allowance; two masses that share an unknown composition; bounded unknown composition changes; mass of every linear polymer | 52 theorems |
| Bridge (`BioCore/Bridge/`) | list form and matrix form of balance agree; kernel-checked inequalities of totals and kernel-checked mass misses become statements over `ℝ` | 14 theorems |
| Reaction library (`BioCore/Library/Reactions/`) | every master reaction of Rhea release 143 with ChEBI release 257 formulas, one theorem per expressible reaction | 19,005 reactions classified |
| Site and damage libraries (`BioCore/Library/Sites/`, `Damage/`), partial | a protein as a chain of residues with site states and a derived formula; a one-site modification is balanced on the protein exactly when it is balanced on the residue; 894 Rhea records of damage and repair chemistry and a set of spontaneous reactions proved balanced | 1491 theorems, element and charge balance only |
| Tests (`BioCoreTest/`, `MustFail/`) | the theorems on real material (ChEBI, UniProt, AME 2020) and on labelled illustrations; 18 false variants that must be refused; the axioms audit | 18 theorems, 33 examples |

The 1,626 named theorems outside the reaction library depend only on `propext`, `Quot.sound` and `Classical.choice` (24 on none). There is no `sorry`, no `native_decide` and no `axiom` declaration. The law enters as the definition of an admissible step, never as a Lean axiom. The partial site and damage libraries were not reviewed beyond this build and axioms check. Notes: [docs/strong_form.md](docs/strong_form.md) (theory), [docs/kernel_0_4.md](docs/kernel_0_4.md) (kernel and data).

## Results

**Reaction library** (details: `reports/rx_report.md`, table: `results/rx_results.parquet`)

| Class | Reactions |
|---|---|
| Proved balanced (kernel, `decide`) | 18,595 |
| Proved unbalanced (kernel, `decide`) | 6 |
| Not expressible in the kernel's grammar | 404 |

The generated theorems depend only on Lean's standard axioms (`propext`, `Quot.sound`, `Classical.choice`). The library was rebuilt and its axioms audit rerun on 2026-12-14 after the rename (`results/rx_axioms_audit.txt`); the statements and counts are unchanged. The report was written before the rename and uses the old theorem names.

## How to read these results

- **Agreement with Rhea is the expected outcome.** The source is curated, so the confirmations are a check of the library and not a finding.
- **A data definition is an assumption.** Formulas, charges and masses are copied from the sources named in `NOTICE.md`. The kernel checks what follows from them, not that they describe the real molecule.
- **The six unbalanced reactions:** three are Preliminary records that Rhea itself flags as unbalanced; three are Approved iron-sulfur cluster reactions (RHEA:16585, 22076, 71239) where the ChEBI 257 formula carries a different hydrogen count from Rhea's own copy. That is a mismatch between two databases.
- **1,249 reactions balance trivially** because the same species stand on both sides (mostly transport). The kernel has no compartments, so these theorems carry no information.
- **A rule was changed after counts were known.** ChEBI's symbol `A` (generic hydrogen acceptor) was admitted as a pseudo-element after the generator had shown that 477 reactions were excluded by it, and before any of them reached the kernel. Under the original rules the counts are 18,119 / 5 / 881 (`docs/reactions/rx_choices_amendment_1.md`).
- **A balanced reaction is not a reaction that happens.** Nothing here says which reactions occur in a cell, or that a list of reactions is complete.
- **The amounts in the tests are illustrations**, labelled as such. No test states that a published result is wrong.

## What is not covered

Sequences as information (transcription, translation, the genetic code), rates, time, regulation, compartments, and whether a reaction occurs in a cell at all. Nuclear change is outside the admitted steps. Mass defects of chemical binding are outside the mass model.

## Prior work

A search on 2026-11-21 and 22 (`docs/prior_work/prior_work_verdicts.md`, 361 source rows) found that the general theorems of the chemistry layer have precedents:

- element balance with a proved boolean check in Coq (`CharlesCNorton/rfna-verified`);
- balance with a charge coordinate, reaction extents and exact and nominal masses in Lean 4 on Mathlib (`facebookresearch/atlas-lean`); version 0.4 takes its names for these notions;
- reaction-network theory and kinetics in Lean 4, far broader than anything here (`marpaia/crnt-lean`, `humanfia/chemlib`);
- database-scale balance checks by ordinary programs (for example doi:10.1186/1471-2105-7-517).

Not found with that effort: a curated reaction database checked by a proof-assistant kernel, and a theorem that stepwise synthesis of a linear polymer of any sequence is element- and charge-balanced. "Not found" is a statement about that search and its limits, which the file lists. The search also covered the sequence layer that has since been removed.

## Build

Put the Lean 4.36.0 `bin` directory on `PATH`. The first build clones Mathlib and compiles the modules that the theory layer imports (about 2,600; a few minutes on 16 cores without a prebuilt cache; `lake exe cache get` fetches one where the network allows).

    lake build                                    # kernel, data, theory, bridge and the three libraries
    lake build BioCoreTest                        # tests and the axioms audit (printed as build messages)
    lake env lean MustFail/False.lean             # must fail: 18 false claims, an error at each
    python tools/gen_audit.py                     # regenerates BioCoreTest/Audit.lean

With Mathlib compiled, a clean build of everything in this repository took 76 s on 16 cores (2026-12-14).

## Layout

| Path | Content |
|---|---|
| `BioCore/Core.lean`, `Polymer.lean`, `Alphabet.lean`, `Synthesis.lean`, `Firing.lean` | kernel of the data layer |
| `BioCore/Data/` | generated tables and the computable mass and label definitions |
| `BioCore/Chemistry/` | theory layer on Mathlib: `Stoichiometry`, `Mass`, `Polymer` |
| `BioCore/Bridge/` | from the data layer to the theory layer |
| `BioCore/Library/` | reaction, site and damage libraries |
| `BioCoreTest/`, `MustFail/` | tests, axioms audit, the file that must not compile |
| `tools/` | generators (`gen_data.py`, `rx_gen.py`, `gen_masses.py`, `gen_isotopes.py`, `gen_audit.py`); they copy data and predict which statement to emit, and are not trusted |
| `sources/` | ChEBI README and licence, hashes of the source files |
| `docs/` | theory note, kernel note, rename table, rules declared before the results with their dated amendments, prior-work search |
| `reports/`, `results/` | report and tables of the reaction library, axioms audit |

Some log archives named in the report are not in this repository; the report marks them. Documents written before 2026-12-14 (`reports/rx_report.md`, `docs/reactions/`, `docs/damage/`) use the names of kernel 0.1 to 0.3; `docs/rename_table.md` maps them.

## Licence

- **Code** (`.lean`, `.py`, `.toml` and other build files): Apache License 2.0, see `LICENSE`.
- **Text, reports and result tables written for this project:** Creative Commons Attribution 4.0 International, see `LICENSE-CC-BY-4.0.txt`.
- **Third-party data** embedded in generated files and tables stay under the terms of their sources, see `NOTICE.md`.

Copyright 2026 Bogdan Didenko.
