# BioCore kernel and data layer 0.4 (2026-12-14)

The data layer is chemistry only: compositions, balance, conservation along any sequence of balanced steps,
the stepwise synthesis of linear polymers, and tables of masses. Everything in it is integer and decided
by kernel computation. It does not import Mathlib. The general theory over the real numbers is in
`BioCore/Chemistry/` and is described in [strong_form.md](strong_form.md).

## Files

| File | Lines | Content |
|---|---|---|
| `BioCore/Core.lean` | 184 | `Qty`, `Formula`, `amount`, `Species`, `FSum`, `net`, `FSum.IsBalanced` with a decision procedure proved correct (`FSum.isBalancedB_eq_true_iff`); `Feasible`, `Reach`; conservation (`net_eq_of_reach`, `not_reach_of_net_ne`) |
| `BioCore/Polymer.lean` | 60 | `PolyChem`: adding one unit to a linear polymer; `elongation_isBalanced` for every sequence of units |
| `BioCore/Alphabet.lean` | 25 | names of the building blocks (`DNt`, `RNt`, `AA`); labels only |
| `BioCore/Synthesis.lean` | 76 | ChEBI species for each building block; `rnaSynthesisRxn_isBalanced`, `dnaSynthesisRxn_isBalanced`, `peptideRxn_isBalanced` |
| `BioCore/Firing.lean` | 224 | strict firing rule and states compared by content (table below) |
| `BioCore/Data/Monomers.lean` | generated | formulas and charges copied from ChEBI release 257 |
| `BioCore/Data/Weights.lean` | 40 | `weightedSum`, `weightedNet` of a composition |
| `BioCore/Data/Masses.lean` | generated | `massNumber`, `Nano.monoMass`: most abundant isotope of each element, mass in nano-u (AME 2020) |
| `BioCore/Data/Isotopes.lean` | generated | `isoKey`, `Nano.isoMass`, `isoMassNumber`, `elementOf`: selected heavy isotopes as quantities of their own |
| `BioCore/Data/Measure.lean` | 100 | `Nano.exactMass`, `nominalMass`, `Nano.Interval`, `Nano.allowance`, `Nano.Misses` (decidable), `Nano.Agrees`, the three allowances, `Nano.exists_formula_exactMass_eq` |
| `BioCore/Data/Labels.lean` | 77 | `substitute`, `le_amount_of_substitute`, `Nano.exactMass_substitute`, `Nano.labelShift` |
| `BioCore/Data/Peptide.lean` | 53 | `peptideFormula`, `neutral`, `protonated`, `Nano.exactMass_protonated` |
| `BioCore/Data/PTM.lean` | generated | the UniProt list of residue modifications with a formula and a mass (572 rows, release 2026_04) |

Hashes: `KERNEL_0_4_SHA256.txt`.

`BioCore/Firing.lean`:

| Definition or theorem | Meaning |
|---|---|
| `consumed`, `FeasibleS` | strict firing rule: every molecule on the left side of the reaction is in the state |
| `ReachS` | reachability under the strict rule |
| `reach_of_reachS` | `ReachS` is contained in `Reach`, so its conservation theorems apply |
| `net_eq_of_reachS`, `not_reachS_of_net_ne` | conservation and impossibility for `ReachS` |
| `SameCounts`, `SameAmounts`, `StateEq` | two states hold the same molecules by name, and the same atoms and charge; each is decidable through a finite check proved correct (`sameCountsB_eq_true_iff`) |
| `reachS_congr` | a derivation can be replayed from any equal state and ends in an equal state |
| `ReachSC` | strict reachability up to equality of states; `reachSC_trans`, `net_eq_of_reachSC`, `not_reachSC_of_net_ne` |
| small additions | decidable equality of `Species`, decidability of `Feasible` and `FeasibleS`, `count_append`, `reach_trans`, `reachS_trans` |

## What has to be trusted

1. The Lean kernel (release 4.36.0). For the theory layer also Mathlib at tag `v4.36.0`, whose proofs the same
   kernel checks.
2. The definitions: `Qty`, `Formula`, `amount`, `Species`, `FSum`, `net`, `FSum.IsBalanced`, `Feasible`, `Reach`,
   `PolyChem`, `consumed`, `FeasibleS`, `ReachS`, `SameCounts`, `SameAmounts`, `StateEq`, `ReachSC`; for masses
   `weightedSum`, `Nano.allowance`, `Nano.Misses`.
3. The data: formulas and charges copied from ChEBI release 257 by `tools/gen_data.py`; masses copied from the
   python package `periodictable` 2.1.0 (AME 2020) by `tools/gen_masses.py` and `tools/gen_isotopes.py`. The
   kernel checks what follows from them, not that they describe the real molecule.

Audit (`BioCoreTest/Audit.lean`): the 38 theorems of the kernel files and the 13 of the data files depend
only on `propext`, `Quot.sound` and `Classical.choice`, or on no axiom; no `sorry`, no `native_decide`, no
`axiom`.

## Changes from kernel 0.3

- **Names.** `Balanced` is now `FSum.IsBalanced`; every theorem `…_balanced` is `…_isBalanced`; the two
  directions of each boolean check are one `…_eq_true_iff` statement (so the kernel has 38 theorems where 0.3
  had 40; no statement was lost). Full table: [rename_table.md](rename_table.md).
- **Module style.** Every file starts with `module`, imports with `public import`, and opens
  `@[expose] public section`. The generators were changed to write this form; `tools/gen_isotopes.py` was rerun
  and reproduces its file byte for byte; the others were not rerun, because their source dumps are not in
  the repository, and the generated files were converted in place by the same function the generators now use.
- **New data files** `BioCore/Data/Weights.lean`, `Masses.lean`, `Isotopes.lean`, `Measure.lean`, `Labels.lean`,
  `Peptide.lean`, `PTM.lean`. They hold the computable part of the former `BioCore/Strong/`; its general
  theorems moved to `BioCore/Chemistry/` and are stated over the real numbers.
- **Build.** `lakefile.toml` requires Mathlib `v4.36.0`, sets `autoImplicit = false`, and builds every module
  under `BioCore/` with `lake build`. The reaction library was rebuilt (all 18,601 theorems) and its hash file
  `docs/reactions/RX_LIBRARY_SHA256.txt` regenerated; 79 of its 81 entries changed, the two rule documents
  did not.

Kernel 0.1 and 0.2 held a sequence layer (maps between the DNA and RNA alphabets, genetic code tables,
decoding). It was removed in kernel 0.3 on 2026-12-13, with everything built on it: these are biological
rules, not chemistry. Older documents (`docs/reactions/`, `reports/rx_report.md`) name `KERNEL_SHA256.txt`
and `KERNEL_0_3_SHA256.txt`, the hash files of earlier kernels; they are in the git history.
