# Strong form: impossibility theorems (BioCore/Strong)

A strong-form verdict says that something CANNOT be, for every chain of processes, known or unknown,
from a few explicit axioms. It is not statistical, and it is not relative to a knowledge base.
Laws of nature enter as the definition of an admissible step in a `World`, never as a Lean `axiom`.

## Scope (2026-12-13)

The library holds only statements that rest on:

| Basis | Where |
|---|---|
| conservation of every chemical element | `Conservation` (Axiom C) |
| conservation of electric charge | `Conservation` (quantity 0) |
| conservation of isotopes (an isotope is a quantity of its own) | `Conservation`, `ConservationCheck` (`label_conserved`) |
| conservation of nucleon number (a weighted sum of conserved quantities) | `Conservation` (`weight_conserved`), `Masses` (`massNumber`) |
| molecular mass from a declared composition and a mass table | `Masses` (`monoMass`), `ConservationCheck` |
| decoding of a sequence under a declared genetic code | `Code`, `Frame` (Axiom G) |
| composition of these constraints | `Principle`, `Certificate` |

Not in the library, because they need more than this: metabolic pathways and any statement that depends on
a list of reactions being complete; gene expression; regulation, kinetics and protein function; the
relation between RNA and protein levels.

Removed on 2026-12-13 under this rule: `Amplification` (an axiom on copying per cycle), `Dimension`
(dimensional homogeneity), `Topology` (membrane-crossing parity of an annotation), `Duplex` (base-pairing
rule), `Parity` (valence parity and the nitrogen rule need valence rules; pairing of cysteines is a count
over an annotation), and the part of `CertificateCheck` whose certificate was not a conserved quantity.

Build: `lake build BioCore.Strong.All` (Lean 4.36.0, no Mathlib). `BioCore/Strong/MustFail/False.lean`
must NOT compile: it states 9 false variants and each is refused as false.
Audit (`BioCore/Strong/Audit.lean`): 71 theorems; all depend only on `propext`, `Quot.sound`,
`Classical.choice` (12 on none); no `sorry`, no `native_decide`, no `axiom` declarations.

## Axioms (definitions of an admissible step)

| Axiom | Module | Statement |
|---|---|---|
| C | `Conservation` | a chemical step changes the state by a balanced formal sum (every element, every isotope and the charge conserved); no list of reactions is involved |
| G | `Code` | translation reads triplets through a declared code table |

## Modules

| Module | Content | Real material |
|---|---|---|
| `Principle`, `Sums` | three impossibility forms (conserved, non-decreasing, stable quantity); finite sums | none |
| `Conservation`, `Masses` | elements, charge, weighted sums (mass number, monoisotopic mass, isotope labels), yield bound | ChEBI 257, Rhea 143, AME 2020 masses |
| `Code` | decoded length = 3(n+1); amino-acid changes reachable by one substitution | NCBI table 1; MANE TP53 |
| `Frame` | an in-frame deletion or insertion needs 3 to divide the length change | illustration only |
| `Certificate` | Farkas easy direction: a weighting that no reaction gains refuses a net effect; used with a conserved quantity as the weighting | Rhea 17825, 12973, 13065 |

## Limits

- Every verdict is only as good as the declared data: formulas, charges, sequences, the code table and
  the mass table are copied from their sources and not checked against the molecule.
- An open system needs a stated boundary: an input that is not declared lifts any conservation verdict.
- **Axiom G has known biological exceptions.** Decoding under a declared table does not cover programmed
  ribosomal frameshifting, stop-codon readthrough, selenocysteine and pyrrolysine recoding, RNA editing,
  or a lesion that is not one of the four letters. `Code` covers substitutions of one nucleotide; it does
  not cover insertions, deletions, or substitutions of two or more nucleotides. `Frame` assumes one
  reading frame.
- `Certificate` covers whole-number and rational fluxes. With a weighting that is not a conserved
  quantity it would speak only about the listed reactions; that use is not in the library.
