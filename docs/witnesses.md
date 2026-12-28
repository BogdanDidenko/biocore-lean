# Witnesses and certificates

Many theorems of the library say that a verdict holds exactly when some list of numbers exists. This page says what such a list is, and how `tools/find_witness.py` finds one for a network of your own and prints it as Lean text that the kernel checks.

## What a witness is

A witness is a concrete list of numbers that can be shown, and whose check proves the statement. Finding it may be hard; checking it is easy.

"91 is composite" has the witness 7: divide, and 13 comes out with no remainder. The divisor may be found in any way, by a guess included. Only the division has to be trusted.

The library has two kinds.

| Verdict | What is shown | Called here |
|---|---|---|
| "this is possible" | numbers that do it: chemical potentials, values of the species, extents of the reactions | a witness |
| "this is impossible" | numbers from which a contradiction follows: a loop, a conserved weight, weights of the bounds | a certificate |

The division of labour is the same in both cases. A theorem of the core says that the verdict holds exactly when such numbers exist. A program searches for them and is not trusted. The Lean kernel checks the arithmetic of what the program printed. A wrong search cannot produce a wrong verdict: its output fails to check.

## The tool

    python3 tools/find_witness.py INPUT.json [INPUT.json ...] -o OUTPUT.lean [--namespace NAME]

It needs Python 3 with `numpy` and `scipy`. The input is a JSON file with the species, the reactions and one or more questions. Numbers are integers or fractions written as text (`"3/2"`); floating-point numbers are refused, so that the statement checked is the statement written.

```json
{
  "name": "Respiration",
  "species": ["succinate", "fumarate", "ubiquinone", "ubiquinol", "O2", "H2O"],
  "reactions": [
    {"name": "succinate dehydrogenase", "stoich": {"succinate": -1, "ubiquinone": -1, "fumarate": 1, "ubiquinol": 1}},
    {"name": "fumarate reductase", "stoich": {"fumarate": -1, "ubiquinol": -1, "succinate": 1, "ubiquinone": 1}},
    {"name": "quinol oxidase", "stoich": {"ubiquinol": -2, "O2": -1, "ubiquinone": 2, "H2O": 2}}
  ],
  "questions": [
    {"name": "Respiring", "kind": "direction", "pattern": [1, 0, 1]},
    {"name": "BothForward", "kind": "direction", "pattern": [1, 1, 0]}
  ]
}
```

Names of the network and of the questions become Lean namespaces: a capital letter first, then letters and digits.

## The three kinds of question

| `kind` | You give | The tool prints | Theorem of the core |
|---|---|---|---|
| `direction` | `pattern`: 1, -1 or 0 for each reaction | potentials that admit the pattern (`admitted`), or a loop that refuses it for every potential (`refused`) | `admissible_iff`, `not_admissible_of_loop` in `BioCore/Laws/Direction.lean` |
| `direction` with `potential_bounds` (`lo`, `hi` for each species) | the same, with the potentials known within bounds | potentials within the bounds (`admitted_within`), or weights that refuse the pattern for every potential within them (`refused_within`) | `not_admissible_of_boundsCertificate` in the same file |
| `values` | `lo`, `hi`: bounds on a value of each reaction, for instance `-ln K'` | values of the species that give reaction values within the bounds (`consistent`), or a loop and a composition at which the loop runs for all values within them (`refused`) | `FromSpeciesValuesWithin` in `BioCore/Laws/StateFunctions.lean`, `not_fromSpeciesValuesWithin_of_spontaneous_loop` in `BioCore/Laws/DataLoop.lean` |
| `net_change` | `change`: an amount for each species that changes | extents of the listed reactions that give the change (`produced`), or a conserved weight that the change alters (`forbidden`) | `not_exists_mulVec_eq_iff_exists_certificate` in `BioCore/Theory/Completeness.lean` |

## A worked run

The inputs in `tools/examples/` give the file `BioCoreTest/WitnessExamples.lean`, which is built with the library:

    python3 tools/find_witness.py tools/examples/direction_respiration.json tools/examples/values_cycle.json tools/examples/net_change.json -o BioCoreTest/WitnessExamples.lean --namespace BioCoreTest.WitnessExamples

The tool reports one line for each question:

    Respiration.Respiring: direction: admitted
    Respiration.BothForward: direction: refused by a loop
    Respiration.RespiringWithin: direction: admitted within the bounds
    Respiration.ReverseOxidaseWithin: direction: refused within the bounds
    TecrdbCycle54.Factor547: values: refused by a loop
    TecrdbCycle54.Factor548: values: consistent
    HexoseStart.WithATP: net_change: produced
    HexoseStart.WithoutATP: net_change: forbidden by a conserved weight

For `BothForward` the printed text holds the loop `![1, 1, 0]` (dehydrogenase plus reductase), the lemma that it changes no amount, and

```lean
theorem refused (μ : Fin 6 → ℝ) : ¬ Admissible stoich μ pattern :=
  not_admissible_of_loop loop_ne_zero loop_closed loop_signs μ
```

Check a file of your own with `lake env lean OUTPUT.lean` from the root of the repository.

Each example has its opposite beside it as a false variant: the pattern with a loop next to the admitted one, the reversed oxidase next to the respiring pattern within the same bounds, the ranges widened by a factor 5.48 next to 5.47, the conversion without ATP next to the one with it. The verdicts agree with the hand-written `BioCoreTest/LoopLaw.lean` and with cycle 54 of `BioCoreTest/TecrdbLoops.lean`.

## How the numbers are found

1. Search. For `direction` and `values` a linear program in floating point (`scipy.optimize.linprog`, HiGHS) looks for potentials or species values with the largest margin; if there are none, a second one looks for a loop or for weights. `net_change` needs no search: it is solved in exact arithmetic.
2. Make exact. Where the answer is fixed by equations (a loop, extents, a conserved weight), the equations are solved over the rationals on the reactions that the search selected. Where any nearby point will do (potentials, species values, a composition), the simplest fractions that pass the check are taken, whole numbers first.
3. Check. Every equality and inequality is checked in exact arithmetic. If a check fails, no Lean text is written and the message says which check failed.
4. Print. Definitions of the matrix and of the numbers, and the theorem with its proof.

## Limits

- **Size.** The proofs enumerate the species and the reactions. A ring of 30 species and 30 reactions with six questions checked in about one minute on two cores; at 40 the default limits of Lean were exceeded. Larger networks need another style of proof and are outside this tool.
- **One answer.** The tool prints one witness or one certificate. It does not list all of them, and the one printed need not be the simplest.
- **A failed search is not a verdict.** If the tool finds neither a witness nor a certificate, it says that the search failed and writes nothing.
- **The pattern, not the rates.** `direction` states the verdict for the pattern of signs. Admissibility depends only on the signs of the rates (`admissible_iff_sign`).
- **Strict bounds.** `refused` for `values` needs a loop that runs with room to spare; bounds that only touch are reported as consistent.
- **What the verdict is about.** The listed species and reactions, as written in the input. An unlisted species, such as a proton left out, is outside every verdict.
