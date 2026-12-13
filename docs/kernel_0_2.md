# Kernel 0.2

Kernel 0.2 is kernel 0.1 plus one file, `BioCore/Firing.lean` (219 lines). No file of kernel 0.1 is edited: their hashes in `KERNEL_SHA256.txt` are unchanged, and `KERNEL_0_2_SHA256.txt` lists the same ten files plus the new one. Every theorem and library built on 0.1 stays valid without a rebuild. `import BioCore` gives kernel 0.1; `import BioCore.Firing` adds 0.2.

## Why

Two limits of kernel 0.1 were proved as theorems during the event-class analysis:

- `Feasible` looks at the net change of each species, so a species written on both sides of a reaction (an enzyme, a template, a seed) need not be present for the reaction to fire.
- `Reach` compares states as lists, so a state with the right molecules written in another order is not reached.

## What is added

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

Definitions a reader has to trust in addition to kernel 0.1: `consumed`, `FeasibleS`, `ReachS`, `SameCounts`, `SameAmounts`, `StateEq`, `ReachSC`.

## Check on real molecules

Removed on 2026-12-13. `BioCore/FiringCheck.lean` and `BioCore/FiringMustFail.lean` showed the firing rule
on a kinase and a phosphatase acting on one serine residue. Their statements ("with no enzyme in the state
nothing else is reachable", "the mark cannot be removed without the phosphatase") hold only inside the two
reactions that were listed, so they depend on that list being complete. The library now keeps only
statements that hold for every balanced reaction, listed or not (see `docs/strong_form.md`, Scope). The
definitions and general theorems of `BioCore/Firing.lean` are unchanged.

## What is not in kernel 0.2

Site states, complexes, compartments and indexed species remain library definitions. Time, rates and amounts remain outside. `Feasible` and `Reach` of kernel 0.1 are kept as they are.

Build: `lake build +BioCore.Firing` (seconds).
