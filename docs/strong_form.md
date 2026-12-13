# Strong form: impossibility theorems (BioCore/Strong)

A strong-form verdict says that something CANNOT be, for every chain of processes, known or unknown,
from one explicit axiom. It is not statistical, and it is not relative to a knowledge base.
The law enters as the definition of an admissible step in a `World`, never as a Lean `axiom`.

## Scope (2026-12-13)

The library holds only statements that rest on:

| Basis | Where |
|---|---|
| conservation of every chemical element | `Conservation` (Axiom C) |
| conservation of electric charge | `Conservation` (quantity 0) |
| conservation of isotopes (an isotope is a quantity of its own) | `Conservation`, `ConservationCheck` (`label_conserved`) |
| conservation of nucleon number (a weighted sum of conserved quantities) | `Conservation` (`weight_conserved`), `Masses` (`massNumber`) |
| molecular mass from a declared composition and a mass table | `Masses` (`monoMass`), `ConservationCheck` |
| composition of these constraints | `Principle`, `Certificate` |

Not in the library, because chemistry allows other outcomes or more is needed than chemistry:

- anything at the level of genes: transcription and base pairing as maps between sequences, the genetic
  code, decoding of a coding sequence, reading frames. Polymerase errors, RNA editing, damage,
  mistranslation, frameshifting, readthrough and recoding all occur, so these are not axioms;
- metabolic pathways and any statement that depends on a list of reactions being complete;
- gene expression; regulation, kinetics and protein function; the relation between RNA and protein levels.

Removed on 2026-12-13 under this rule: `Code`, `Frame` (decoding under a code table), `Amplification`,
`Dimension`, `Topology`, `Duplex`, `Parity`, and the part of `CertificateCheck` whose certificate was not
a conserved quantity. They are in the git history.

Build: `lake build BioCore.Strong.All` (Lean 4.36.0, no Mathlib). `BioCore/Strong/MustFail/False.lean`
must NOT compile: it states 5 false variants and each is refused as false.
Audit (`BioCore/Strong/Audit.lean`): 51 theorems; all depend only on `propext`, `Quot.sound`,
`Classical.choice` (11 on none); no `sorry`, no `native_decide`, no `axiom` declarations.

## The axiom (definition of an admissible step)

| Axiom | Module | Statement |
|---|---|---|
| C | `Conservation` | a chemical step changes the state by a balanced formal sum (every element, every isotope and the charge conserved); no list of reactions is involved |

## Modules

| Module | Content | Real material |
|---|---|---|
| `Principle`, `Sums` | three impossibility forms (conserved, non-decreasing, stable quantity); finite sums | none |
| `Conservation`, `Masses` | elements, charge, weighted sums (mass number, monoisotopic mass, isotope labels), yield bound | ChEBI 257, Rhea 143, AME 2020 masses |
| `Certificate` | Farkas easy direction: a weighting that no reaction gains refuses a net effect; used with a conserved quantity as the weighting | Rhea 17825, 12973, 13065 |

## Limits

- Every verdict is only as good as the declared data: formulas, charges and the mass table are copied
  from their sources and not checked against the molecule.
- An open system needs a stated boundary: an input that is not declared lifts any conservation verdict.
- Nuclear change is outside the admitted steps.
- `Certificate` covers whole-number and rational fluxes. With a weighting that is not a conserved
  quantity it would speak only about the listed reactions; that use is not in the library.
