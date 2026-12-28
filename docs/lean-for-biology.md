# Lean for biology: which library covers what

There is no single Lean library for all of biology. There are several, each for a part of it. This page says which one to open for which question. It is kept by the author of BioCore, so read the BioCore row with that in mind. The descriptions follow each project's own README or paper as read on 28 December 2026; the other projects were not built or audited here.

## Start from the question

| You want to state or check | Open |
|---|---|
| that a reaction, a pathway or a whole network conserves every element and the charge | [BioCore](../README.md) |
| that a metabolic network cannot run in a given direction, or makes ATP from nothing | [BioCore](../README.md) (`BioCore/Laws/`, `BioCoreTest/ModelEnergyCycles.lean`) |
| that published equilibrium constants or Gibbs energies contradict each other | [BioCore](../README.md) (`BioCoreTest/TecrdbLoops.lean`, `BioCoreTest/BindingTables.lean`) |
| the dynamics of a reaction network with mass-action kinetics: steady states, stability, oscillation | [crnt-lean](https://github.com/marpaia/crnt-lean) |
| the genetic code, transcription, translation, mutation | [Jones and Josephson, Reasoning about the Genetic Code in Lean](https://arxiv.org/abs/2610.36343); [lean-biology](https://github.com/richardsondx/lean-biology); [FDBLean](https://github.com/KosmoNexus/FDBLean) |
| inheritance and evolution | [lean-biology](https://github.com/richardsondx/lean-biology); [biology-lean](https://github.com/tamnd/biology-lean) |
| phylogenetic trees | [lean4-phylogenetics](https://github.com/formal-phylogenetics/lean4-phylogenetics) |
| enzyme rate laws, epidemic models, clinical formulas | [K-Lean](https://www.researchsquare.com/article/rs-10086537/v1) |
| allometry, morphogenesis, population genetics as candidate laws | [LeanBio](https://github.com/fractastical/leanbio) |
| claims from the literature with their evidence attached | [BioLean](https://github.com/dbolser/BioLean) |
| causal models and flux models with an evidence layer | [BioLib](https://github.com/ForrestGump618/BioLib) |
| physics that biology rests on | [Physlib](https://github.com/leanprover-community/physlib) |

The mathematics under all of them is in [Mathlib](https://github.com/leanprover-community/mathlib4). [atlas-lean](https://github.com/facebookresearch/atlas-lean) also has folders for biology and chemistry; BioCore imports a few proved results from it ([reused.md](reused.md)).

## What BioCore covers

- **Conservation.** A state is reached by some chain of chemical steps exactly when every conserved total agrees. Unknown reactions never overturn a verdict of impossibility.
- **Direction.** A pattern of rates is ruled out for every chemical potential exactly when it contains a loop. With potentials known within bounds, there is an exact certificate.
- **State functions.** Reaction energies, and logarithms of equilibrium constants, are consistent exactly when every cycle sums to zero.
- **Data.** 18,601 reactions of Rhea release 143, each with a theorem that it balances (18,595) or does not (6).

All of this is known physics or known mathematics. What the library adds is the form that the Lean kernel checks, for every network and without a rate law, and its use on published data.

## What a proof here does not say

- A balanced reaction is not a reaction that happens in a cell.
- A formula or a constant copied from a database is an assumption. Lean checks what follows from it, not that it is right.
- A refusal says that a set of data and premises cannot hold together. It does not say which number is wrong.

## Other proof assistants

Formal proofs about biology also exist outside Lean, for example [reasoning about systems biology in higher-order logic](https://pmc.ncbi.nlm.nih.gov/articles/PMC5495343/) (2017).

Is a library missing, or is a line wrong? Open an issue.
