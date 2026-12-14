# Working in this repository

For people and for automated agents. Read this before changing anything.

## What the repository is

A Lean 4 library of statements about chemical bookkeeping that the Lean kernel has checked. Its use is to state and prove that something cannot be. Every file exists to support that; nothing else is kept.

## Scope rule

A statement may enter the library only if it follows from

- conservation of every chemical element, of electric charge, of isotopes, of nucleon number;
- the mass of a declared composition under a mass table;
- compositions of these.

Do not add: anything at the level of genes (transcription, complement, the genetic code, decoding, reading frames); metabolic pathways or any statement that depends on a list of reactions being complete; gene expression, regulation, kinetics, protein function; valence or bonding rules; checks of notation or text. If a statement needs a further axiom, it does not belong here.

The law enters as the definition of an admissible step (`ChemStep`), never as a Lean `axiom`.

## Layers and imports

| Layer | Path | May import | Namespace |
|---|---|---|---|
| Data | `BioCore/Data/` | `Data`, `Tables`; never Mathlib | `BioCore`, `BioCore.Nano` (masses in nano-u) |
| Tables | `BioCore/Tables/` | `Data.Core`; never Mathlib | `BioCore`, `BioCore.Chebi` |
| Theory | `BioCore/Theory/` | Mathlib, `Theory`, `Data` | `BioCore.Chemistry.Stoichiometry`, `BioCore.Chemistry.Mass`, `BioCore.Chemistry.Polymer` |
| Bridge | `BioCore/Bridge.lean` | everything above | `BioCore.Bridge` |
| Plan | `BioCore/Plan.lean` | everything above | `BioCore.Plan` |
| Reaction library | `BioCore/Rhea/`, root `BioCore/Rhea.lean` | `Data.Core`, `Tables.Monomers`; never Mathlib | `BioCore.Rhea` |
| Sites | `BioCore/Sites/` | `Data`, `Tables`; never Mathlib | `BioCore.Sites` |
| Tests | `BioCoreTest/` | anything | `BioCoreTest.*` |

Where a new item goes:

- a computable definition or a fact decided by `decide` on integers: `Data`;
- a theorem for every reaction, every chain or every mass table: `Theory`, stated over a ring or over `ℝ`;
- a theorem that turns a `Data` fact into a `Theory` statement: `Bridge.lean`;
- a statement about concrete molecules or numbers: a test in `BioCoreTest/`;
- a statement that is planned and not proved: a `def … : Prop` in `BioCore/Plan.lean`, with a row in the README section "Planned theorems". It asserts nothing and nothing may depend on it. When it is proved, the theorem goes to its layer and the definition and the row are removed. When it turns out to be false, the corrected statement replaces it and the counterexample becomes a test.

Keep the tree flat: one level of directories under `BioCore/`, file names unique in the repository.

## Conventions

- **Names** follow Mathlib. Where a notion exists in `facebookresearch/atlas-lean`, use its name (`IsBalanced`, `amountAfterExtents`, `mulVec_amountAfterExtents_of_isBalanced`, `exactMass`, `nominalMass`, `massNumber`). A balance theorem is `<reaction>_isBalanced`. A boolean check comes with one `…_eq_true_iff` theorem and `decidable_of_iff`.
- **Files** are Lean modules: `module`, `public import …`, a `/-! … -/` header that says what the file states, then `@[expose] public section`. Theory headers have an Overview and a Key results list.
- **Proofs**: no `sorry`, no `native_decide`, no `axiom`. Data facts use `decide` or `decide +kernel`. `autoImplicit` is off and warnings are errors.
- **Docstrings** state what is proved and under which premises. A data definition is an assumption copied from its source; say which source.
- **Tests**: each general theorem gets at least one use on real material and one false variant proved false (`example : ¬ … := by decide`). Amounts that are not public data are labelled as illustrations. Do not put numbers taken from a publication into a test, and do not state that a published result is wrong.

## Generated files

Do not edit these by hand; change the generator and regenerate.

| Files | Generator | Source |
|---|---|---|
| `BioCore/Tables/Monomers.lean` | `tools/gen_monomers.py` (table `tools/monomers_chebi257.tsv`) | ChEBI release 257 flat files |
| `BioCore/Tables/Masses.lean` | `tools/gen_masses.py` (prints the rows) | python package `periodictable` 2.1.0 (AME 2020) |
| `BioCore/Tables/Isotopes.lean` | `tools/gen_isotopes.py` | the same |
| `BioCore/Tables/PTM.lean` | no script in the repository | UniProt `ptmlist.txt`, release 2026_04 |
| `BioCore/Rhea/Species*.lean`, `Chunk*.lean`, `Balanced.lean`, `KernelSpecies.lean`, `BioCore/Rhea.lean` | `tools/gen_rhea.py` | Rhea release 143, ChEBI release 257 |
| `BioCore/Sites/Data.lean` | no script in the repository | ChEBI release 257 |

The source dumps are not in the repository; the generators take their paths as arguments. A generator copies data and predicts which statement to emit. It is not trusted: the kernel accepts or rejects what it wrote.

## Before a change is done

1. `lake build` succeeds. It builds the library and the tests and runs the axioms check (`BioCoreTest/Axioms.lean`).
2. New theorems are used in a test, with a false variant refused.
3. `README.md` and `docs/` say what the code now does, in the present tense.

## What not to add

Hash lists, build logs, audit printouts, reports of a past run, change histories, rename tables, copies of source licences, notes about how the work was done. Git keeps the history. A file that no build step and no reader needs is deleted.
