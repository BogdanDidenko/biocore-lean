# Strong form: impossibility theorems (BioCore/Strong)

A strong-form verdict says that something CANNOT be, for every chain of processes, known or unknown,
from a few explicit axioms. It is not statistical, and it is not relative to a knowledge base.
Kinds: **1a** pure mathematics; **1b** mathematics plus sourced data (sequences, formulas, code table);
**1c** a statement about a published formal object (a reported value, a model, an equation).
Laws of nature enter as the definition of an admissible step in a `World`, never as a Lean `axiom`.

Build: `lake build BioCore.Strong.All` (Lean 4.36.0, no Mathlib). `BioCore/Strong/MustFail/False.lean`
must NOT compile: it states 17 false variants and each is refused as false.
Audit (`BioCore/Strong/Audit.lean`): 126 theorems; all depend only on `propext`, `Quot.sound`,
`Classical.choice` (25 on none); no `sorry`, no `native_decide`, no `axiom` declarations.

## Axioms (definitions of an admissible step)

| Axiom | Module | Statement |
|---|---|---|
| C | `Conservation` | a chemical step changes the state by a balanced formal sum (every element and charge conserved) |
| G | `Code` | translation reads triplets through a declared code table |
| P | `Amplification` | one template gives at most one new copy per cycle |
| D | `Dimension` | quantities carry integer exponents of base dimensions; only equal dimensions add |

## Modules and admission status

"Admitted" = lemma proved, a real-material example compiles, and a false variant is refused.
"Proved, not admitted" = lemma proved; examples are illustrations only, not values from a publication.

| Module | Content | Kind | Real material | Status |
|---|---|---|---|---|
| Principle, Sums | three impossibility forms (conserved, non-decreasing, stable quantity); sums | 1a | - | foundation |
| Conservation + Masses | elements, charge, weights, isotope labels, monoisotopic mass, yield bound | 1b | ChEBI 257, Rhea 143, AME 2020 masses | admitted |
| Parity | handshake lemma, valence parity, nitrogen rule, odd number of cysteines | 1a/1b | UniProt P02768 (albumin) | admitted |
| Code | decoded length = 3(n+1); amino-acid changes reachable by one substitution | 1b | NCBI table 1; MANE TP53 | admitted |
| Frame | in-frame deletion/insertion needs 3 ∣ d | 1b | illustration | proved, not admitted |
| Certificate | Farkas easy direction with integer fluxes | 1c | Rhea 17825, 12973, 13065 | admitted |
| Dimension | dimensional homogeneity | 1c | SABIO-RK kcat/KM unit records | admitted |
| Topology | membrane-crossing parity; alternation of an annotation | 1a/1c | UniProt 2026_04 P02699, P13569 | admitted |
| Amplification | ≤ 2^c-fold after c cycles | 1b | illustration | proved, not admitted |
| Duplex | Chargaff first rule for a fully paired duplex | 1a | illustration | proved, not admitted |

Limits: kind 1b verdicts are only as good as the sourced data; an open system needs a stated boundary;
`Certificate` covers integer or rational fluxes; `Topology` assumes one membrane and one crossing per
transmembrane segment; `Duplex` assumes full Watson-Crick pairing.
