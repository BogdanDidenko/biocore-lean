# BioCore kernel 0.3 (2026-12-13)

The kernel is chemistry only: compositions, balance, conservation along any sequence of balanced steps,
and the stepwise synthesis of linear polymers. It builds in seconds: `lake build`.

## Files

| File | Lines | Content |
|---|---|---|
| `BioCore/Core.lean` | 178 | `Qty`, `Formula`, `amount`, `Species`, `FSum`, `net`, `Balanced` with a decision procedure proved correct; `Feasible`, `Reach`; conservation (`reach_conserves`, `not_reach_of_net_ne`) |
| `BioCore/Polymer.lean` | 55 | `PolyChem`: adding one unit to a linear polymer; `elongation_balanced` for every sequence of units |
| `BioCore/Alphabet.lean` | 20 | names of the building blocks (`DNt`, `RNt`, `AA`); labels only |
| `BioCore/Synthesis.lean` | 71 | ChEBI species for each building block; `rna_synthesis_balanced`, `dna_synthesis_balanced`, `peptide_balanced` |
| `BioCore/Firing.lean` | 219 | strict firing rule and states compared by content (table below) |
| `BioCore/Data/Monomers.lean` | generated | formulas and charges copied from ChEBI release 257 |

Hashes: `KERNEL_0_3_SHA256.txt`.

`BioCore/Firing.lean`:

| Definition or theorem | Meaning |
|---|---|
| `consumed`, `FeasibleS` | strict firing rule: every molecule on the left side of the reaction is in the state |
| `ReachS` | reachability under the strict rule |
| `reach_of_reachS` | `ReachS` is contained in the `Reach` of kernel 0.1, so the old conservation theorems apply |
| `reachS_conserves`, `not_reachS_of_net_ne` | conservation and impossibility for `ReachS` |
| `SameCounts`, `SameAmounts`, `StateEq` | two states hold the same molecules by name, and the same atoms and charge; each is decidable through a finite check proved correct |
| `reachS_congr` | a derivation can be replayed from any equal state and ends in an equal state |
| `ReachSC` | strict reachability up to equality of states; `reachSC_trans`, `reachSC_conserves`, `not_reachSC_of_net_ne` |
| small additions | decidable equality of `Species`, decidability of `Feasible` and `FeasibleS`, `count_append`, `reach_trans`, `reachS_trans` |

## What has to be trusted

1. The Lean kernel (release 4.36.0, no Mathlib).
2. The definitions: `Qty`, `Formula`, `amount`, `Species`, `FSum`, `net`, `Balanced`, `Feasible`, `Reach`,
   `PolyChem`, `consumed`, `FeasibleS`, `ReachS`, `SameCounts`, `SameAmounts`, `StateEq`, `ReachSC`.
3. The data: formulas and charges copied from ChEBI release 257 by `tools/gen_data.py`. The kernel checks
   what follows from them, not that they describe the real molecule.

Audit (`lake env lean Audit.lean` lists the main ones): the 40 theorems of the four hand-written kernel
files with theorems depend only on `propext`, `Quot.sound` and `Classical.choice` (7 on none); no `sorry`,
no `native_decide`, no `axiom`.

## Changes from kernel 0.2

Kernel 0.1 and 0.2 held a sequence layer: maps between the DNA and RNA alphabets (`transcribe`,
`complement`, `revComp`), genetic code tables and the decoding of a coding sequence (`decodeCDS`). These
are biological rules, not chemistry: polymerase errors, RNA editing, damage, mistranslation, frameshifting,
readthrough and recoding all give other outcomes, and chemistry allows them. They were removed on
2026-12-13, with everything built on them.

- Removed: `BioCore/Sequence.lean`, `BioCore/Data/GeneticCodes.lean`, the code-table theorems and
  `gene_transcription_balanced` of the former `BioCore/CentralDogma.lean`.
- `BioCore/CentralDogma.lean` is now `BioCore/Synthesis.lean`. `transcriptionRxn`, `replicationRxn`,
  `transcription_balanced`, `replication_balanced` are now `rnaSynthesisRxn`, `dnaSynthesisRxn`,
  `rna_synthesis_balanced`, `dna_synthesis_balanced`; the statements are unchanged.
- New: `BioCore/Alphabet.lean` holds the three alphabets that used to be defined in `Sequence.lean`.
- `BioCore.lean` now imports `BioCore.Firing` as well.
- Unchanged, with the hashes of kernel 0.2: `BioCore/Core.lean`, `BioCore/Polymer.lean`, `BioCore/Firing.lean`, `BioCore/Data/Monomers.lean`, `lakefile.toml`, `lean-toolchain`.

The reaction library imports only `BioCore/Core.lean` and `BioCore/Data/Monomers.lean`, which are
unchanged, so its theorems and its hash file stay valid. Older documents (`docs/reactions/`,
`reports/rx_report.md`) name `KERNEL_SHA256.txt`, the hash file of kernel 0.1; it is in the git history.
