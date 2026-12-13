# BioCore 0.3

Kernel-checked chemistry bookkeeping for molecular biology in Lean 4 (release 4.36.0, no Mathlib).

A statement here is either derived from stated assumptions and accepted by the Lean kernel, or it is not in the library. The price is scope: the library covers conservation in chemical change and masses of declared compositions, and nothing about what happens in a cell.

## Scope (2026-12-13)

The repository keeps only statements that rest on conservation in chemical change (every element, the electric charge, isotopes, nucleon number), on the molecular mass of a declared composition under a mass table, and on compositions of these.

Removed on 2026-12-13, in two commits:

- **Everything at the level of genes.** The maps between DNA and RNA sequences (`transcribe`, `complement`, `revComp`), the genetic code tables, the decoding of a coding sequence, the reading-frame and substitution theorems built on it (`Strong/Code`, `Strong/Frame`), and the whole gene library (19,450 human coding-sequence records, decoded and compared with their annotated proteins). These are biological rules, not chemistry: polymerase errors, RNA editing, damage, mistranslation, frameshifting, readthrough and recoding give other outcomes, and chemistry allows them.
- **Statements that depend on a list of reactions being complete** ("nothing is reachable without the enzyme", "no route back"), and statements that need a further axiom (valence rules, base pairing, copying per cycle, dimensions, membrane topology).

Gene expression, regulation, kinetics, protein function and the relation between RNA and protein levels were never in the library and are out of scope. The removed files remain in the git history (gene level: last present at commit b7c89d4; the others: 2b9a120).

## What is in it

| Part | Content | Size |
|---|---|---|
| Kernel 0.3 (`BioCore/Core.lean`, `Polymer.lean`, `Alphabet.lean`, `Synthesis.lean`, `Firing.lean`, `Data/Monomers.lean`) | formulas, reactions, balance and its decision procedure, reachability and conservation; stepwise synthesis of RNA, DNA and peptides is balanced for every sequence; a strict firing rule and states compared by content | 543 lines plus one generated data file |
| Reaction library (`BioCore/Library/Reactions/`) | every master reaction of Rhea release 143 with ChEBI release 257 formulas, one theorem per expressible reaction | 19,005 reactions classified |
| Strong form (`BioCore/Strong/`) | impossibility theorems from Axiom C: a state with another amount of any element, isotope or charge cannot be reached by any chain of chemical steps, known or unknown; weighted sums (mass number, monoisotopic mass); yield bound; certificates | 51 theorems, 5 refused false variants |
| Site and damage libraries (`BioCore/Library/Sites/`, `Damage/`), partial | a protein as a chain of residues with site states and a derived formula; a one-site modification is balanced on the protein exactly when it is balanced on the residue; 894 Rhea records of damage and repair chemistry and a set of spontaneous reactions proved balanced | element and charge balance only |

The kernel was changed on 2026-12-13 (version 0.3): see [docs/kernel_0_3.md](docs/kernel_0_3.md) and `KERNEL_0_3_SHA256.txt`. The reaction library imports only kernel files that did not change.

The kernel and the site and damage modules hold 1,531 theorems; all depend only on `propext`, `Quot.sound` and `Classical.choice` (16 on none); there is no `sorry` and no `native_decide`. The partial libraries were not reviewed beyond this build and axioms check. For the strong form see [docs/strong_form.md](docs/strong_form.md).

**Test on published claims (2026-12-13).** An earlier version of the library was run on 45 claims from published papers; the record is in [docs/real_case_test/](docs/real_case_test/). Under the present scope, 2 of the 9 "impossible" verdicts of that test are strong-form verdicts (ion masses); the other 7 rest on notation or string-match conventions, on text consistency, or on decoding, and are out of scope. No case yet shows that a reported experimental result could not have happened. The record names modules that have since been removed.

## Results

**Reaction library** (details: `reports/rx_report.md`, table: `results/rx_results.parquet`)

| Class | Reactions |
|---|---|
| Proved balanced (kernel, `decide`) | 18,595 |
| Proved unbalanced (kernel, `decide`) | 6 |
| Not expressible in the kernel's grammar | 404 |

The generated theorems depend only on Lean's standard axioms (`propext`, `Quot.sound`, `Classical.choice`). There is no `sorry` and no `native_decide`.

## How to read these results

- **Agreement with Rhea is the expected outcome.** The source is curated, so the confirmations are a check of the library and not a finding.
- **A data definition is an assumption.** Formulas and charges are copied from the sources named in `NOTICE.md`. The kernel checks what follows from them, not that they describe the real molecule.
- **The six unbalanced reactions:** three are Preliminary records that Rhea itself flags as unbalanced; three are Approved iron-sulfur cluster reactions (RHEA:16585, 22076, 71239) where the ChEBI 257 formula carries a different hydrogen count from Rhea's own copy. That is a mismatch between two databases.
- **1,249 reactions balance trivially** because the same species stand on both sides (mostly transport). The kernel has no compartments, so these theorems carry no information.
- **A rule was changed after counts were known.** ChEBI's symbol `A` (generic hydrogen acceptor) was admitted as a pseudo-element after the generator had shown that 477 reactions were excluded by it, and before any of them reached the kernel. Under the original rules the counts are 18,119 / 5 / 881 (`docs/reactions/rx_choices_amendment_1.md`).
- **A balanced reaction is not a reaction that happens.** Nothing here says which reactions occur in a cell, or that a list of reactions is complete.

## What is not covered

Sequences as information (transcription, translation, the genetic code), amounts, rates, time, regulation, compartments, and whether a reaction occurs in a cell at all.

## Prior work

A search on 2026-11-21 and 22 (`docs/prior_work/prior_work_verdicts.md`, 361 source rows) found that the general theorems of the chemistry layer have precedents:

- element balance with a proved boolean check in Coq (`CharlesCNorton/rfna-verified`);
- balance with a charge coordinate in Lean 4 (`facebookresearch/atlas-lean`);
- reaction-network theory and kinetics in Lean 4, far broader than anything here (`marpaia/crnt-lean`, `humanfia/chemlib`);
- database-scale balance checks by ordinary programs (for example doi:10.1186/1471-2105-7-517).

Not found with that effort: a curated reaction database checked by a proof-assistant kernel, and a theorem that stepwise synthesis of a linear polymer of any sequence is element- and charge-balanced. "Not found" is a statement about that search and its limits, which the file lists. The search also covered the sequence layer that has since been removed.

## Build

Put the Lean 4.36.0 `bin` directory on `PATH`.

    lake build                                    # kernel, seconds
    lake env lean Audit.lean                      # axioms of the kernel theorems
    lake build BioCore.Strong.All                 # strong form, seconds
    lake build +BioCore.Library.Reactions.All     # reaction library, about 23 minutes on 4 virtual CPUs

## Layout

| Path | Content |
|---|---|
| `BioCore/` | kernel and libraries |
| `tools/` | generators (`gen_data.py`, `rx_gen.py`, `strong_gen_masses.py`); they copy data and predict which statement to emit, and are not trusted |
| `sources/` | ChEBI README and licence, hashes of the source files |
| `docs/` | kernel note, strong-form note, rules declared before the results with their dated amendments, prior-work search |
| `reports/`, `results/` | report and tables of the reaction library, axioms audit |

Some log archives named in the report are not in this repository; the report marks them. Older documents name files of kernel 0.1 and 0.2 (`Sequence.lean`, `CentralDogma.lean`, `KERNEL_SHA256.txt`); see `docs/kernel_0_3.md` for what replaced them.

## Licence

- **Code** (`.lean`, `.py`, `.toml` and other build files): Apache License 2.0, see `LICENSE`.
- **Text, reports and result tables written for this project:** Creative Commons Attribution 4.0 International, see `LICENSE-CC-BY-4.0.txt`.
- **Third-party data** embedded in generated files and tables stay under the terms of their sources, see `NOTICE.md`.

Copyright 2026 Bogdan Didenko.
