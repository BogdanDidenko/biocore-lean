# Working in this repository

For people and for automated agents. Read this before changing anything.

## What the repository is

A Lean 4 library of statements about chemical change that the Lean kernel has checked, derived from three admitted laws: conservation (C), the direction of reactions (S), values that are functions of state (E). Its use is to state and prove that something cannot be, for every network of reactions, known or unknown. Every file exists to support that; nothing else is kept.

## Scope rule

A statement may enter the library only if it follows from

- conservation of every chemical element, of electric charge, of isotopes, of nucleon number;
- the mass of a declared composition under a mass table;
- the direction of reactions under the second law (law S): a reaction with a nonzero net rate runs down its Gibbs energy of reaction, computed from chemical potentials that are unknown or declared;
- enthalpy, and standard Gibbs energy, as functions of state (law E and the Wegscheider conditions), with declared values;
- compositions of these, including several laws in one statement (a network seen from outside, a closed system). A model beyond the laws (an ideal solution, a continuous rate function) may appear only as a named hypothesis of a theorem.

Do not add: anything at the level of genes (transcription, complement, the genetic code, decoding, reading frames); metabolic pathways or any statement that depends on a list of reactions being complete; gene expression, regulation, rate laws (where rates appear, only their signs are constrained, by law S), protein function; valence or bonding rules; checks of notation or text. If a statement needs a further axiom, it does not belong here.

A list of species is a premise as much as a list of reactions. The core carries this premise itself, and the build checks a part of it:

- a new statement of law C is written in the universe of compositions ([`BioCore/Theory/Universe.lean`](BioCore/Theory/Universe.lean)): its mixtures range over all compositions, and a list enters only as a premise about the boundary (`uptakeOutside`) or about a state. A molecule followed by a label is a `pool` ([`BioCore/Theory/Pool.lean`](BioCore/Theory/Pool.lean)), all its labelled forms at once, never an enumeration. A matrix written out in a statement is a proof device; `of_matrix` carries its result to the universe;
- `BioCoreTest/ClosedLists.lean` refuses a core theorem that states a result on a written-out matrix or vector together with `mulVec`, `vecMul`, `IsBalanced`, `ChemStep` or `mapDomain`, unless its registry lists the theorem with a twin in the universe, as pending with the place where the twin is tracked, or as having no twin with the reason;
- each premise that names a list of species, a pool or what the end state holds outside them has two tests: mixtures in which all the premises hold together, and a case in which that premise fails and the conclusion fails with it.

Nothing checks that a list holds every species that matters, that a set names a pool where a molecule is meant and not one single form, that a hypothesis on the support of a mixture is not a list in disguise, or that prose says what the statement says. So, for a statement whose matrix has named columns, which speaks about those species and no others:

- the docstring names the list as a premise and says what it leaves out; it does not say "by conservation alone", "for every pathway" or "whatever the steps are" for a result that holds only within the list;
- when a quantity is followed as a label (an isotope, the atoms of one compound), every labelled form of each listed species is a column, or the docstring names the forms left out and the reason;
- a species that may only be formed, or only be consumed, has that sign as a hypothesis in the Lean statement, and the docstring says why;
- every sentence of a docstring claims no more than the Lean statement beside it. A number in a docstring or a test is given by a line of Lean or by a source that was read in full and is cited; a number worked out from a reported percentage is not the source's number.

A law enters as the definition of an admissible step or pattern (`ChemStep`, `Laws.Direction.Admissible`), never as a Lean `axiom`.

## Reuse before proving

The library depends on `facebookresearch/atlas-lean`, pinned to one commit in `lakefile.toml`. Before proving a result, search atlas-lean at that commit (and Mathlib). If it is there and public, import it through a module in `BioCore/Imported/` (the only place that may import atlas-lean; the build enforces it), add it to the allowlist and classification in `BioCoreTest/Boundary.lean` and to `docs/reused.md`, and change only what is needed (names, index types, ring, sign convention) and state each change in the docstring. A ported or imported result is labelled as a known result, with its classical name, a reference, and the atlas module and commit. Many atlas helper lemmas are private: use the public theorems. Changing the pinned commit is a change of its own: run `tools/upstream_modules.py <old commit> <new commit>` to list the new, removed and renamed modules in the areas BioCore draws on, then a full build. An imported physics definition (a law) may be used directly only in the BioCore law that admits it; everything else goes through that law.

## Layers and imports

The core is `BioCore/`. It never imports `BioCoreMaterial/` or `BioCoreTest/`, and no core constant uses a constant of either; `BioCoreTest/Boundary.lean` fails the build otherwise. Nothing copied from an external database goes into the core: no formula of a real molecule, no mass, no reaction, no measured value.

| Layer | Path | May import | Namespace |
|---|---|---|---|
| Data (core) | `BioCore/Data/` | `Data`; never Mathlib, never `BioCoreMaterial` | `BioCore`, `BioCore.Nano` |
| Theory (core) | `BioCore/Theory/` | Mathlib, `Imported`, `Theory`, `Data` | `BioCore.Chemistry.Stoichiometry`, `BioCore.Chemistry.Mass`, `BioCore.Chemistry.Polymer` |
| Imported (core) | `BioCore/Imported/` | atlas-lean (allowlisted modules only) | re-exports into `BioCore.*` |
| Laws (core) | `BioCore/Laws/` | Mathlib, `Imported`, `Theory`, `Laws` | `BioCore.Laws.*` |
| Bridge (core) | `BioCore/Bridge.lean` | everything above | `BioCore.Bridge` |
| Plan (core) | `BioCore/Plan.lean` | everything above | `BioCore.Plan` |
| Tables (material) | `BioCoreMaterial/Tables/` | `BioCore.Data.Core`; never Mathlib | `BioCore`, `BioCore.Chebi` |
| Molecules (material) | `BioCoreMaterial/Mass.lean`, `Labels.lean`, `Synthesis.lean`, `Peptide.lean`, `PeptideMass.lean`, `Plan.lean` | the core, `Tables` | `BioCore`, `BioCore.Nano`, `BioCore.Plan` |
| Reaction library (material) | `BioCoreMaterial/Rhea/`, root `BioCoreMaterial/Rhea.lean` | `BioCore.Data.Core`, `Tables.Monomers`; never Mathlib | `BioCore.Rhea` |
| Sites (material) | `BioCoreMaterial/Sites/` | `BioCore.Data`, material; never Mathlib | `BioCore.Sites` |
| Tests | `BioCoreTest/` | anything | `BioCoreTest.*` |

Namespaces did not change when the material was moved out of `BioCore/`; what tells core from material is the module path, and that is what the boundary check reads.

Where a new item goes:

- a computable definition or a fact decided by `decide` on integers: `Data`;
- a theorem for every reaction, every chain or every mass table: `Theory`, stated over a ring or over `ℝ`;
- a theorem that turns a `Data` fact into a `Theory` statement: `Bridge.lean`;
- anything that needs a formula, a mass or a value copied from a database: `BioCoreMaterial/`, never the core. If a theorem is true for every table, state it in the core with the table as a variable and instantiate it in the material;
- a statement about concrete molecules or numbers: a test in `BioCoreTest/`;
- a statement that is planned and not proved: a `def … : Prop` in `BioCore/Plan.lean` (or in `BioCoreMaterial/Plan.lean` when it speaks about copied data), written as [docs/statements.md](docs/statements.md) says, with a GitHub issue labelled `statement` (the project board shows where it stands) and its place in [docs/priorities.md](docs/priorities.md). It asserts nothing and nothing may depend on it. When it is proved, the theorem goes to its layer, the definition is removed and the pull request closes the issue. When it turns out to be false, the corrected statement replaces it and the counterexample becomes a test.

Keep the tree flat: one level of directories under `BioCore/` and under `BioCoreMaterial/`, file names unique in the repository.

## Conventions

- **Names** follow Mathlib. Where a notion exists in `facebookresearch/atlas-lean`, import it or use its name (`IsBalanced`, `amountAfterExtents`, `mulVec_amountAfterExtents_of_isBalanced` are imported; `exactMass`, `nominalMass`, `massNumber` are BioCore's own on its formula type). A balance theorem is `<reaction>_isBalanced`. A boolean check comes with one `…_eq_true_iff` theorem and `decidable_of_iff`.
- **Files** are Lean modules: `module`, `public import …`, a `/-! … -/` header that says what the file states, then `@[expose] public section`. Theory headers have an Overview and a Key results list.
- **Proofs**: no `sorry`, no `native_decide`, no `axiom`. Data facts use `decide` or `decide +kernel`. `autoImplicit` is off and warnings are errors.
- **Docstrings** state what is proved and under which premises. A data definition is an assumption copied from its source; say which source.
- **Tests**: each general theorem gets at least one use on real material and one false variant proved false (`example : ¬ … := by decide`). Amounts that are not public data are labelled as illustrations. Do not put numbers taken from a publication into a test, and do not state that a published result is wrong.

## Generated files

Do not edit these by hand; change the generator and regenerate.

| Files | Generator | Source |
|---|---|---|
| `BioCoreMaterial/Tables/Monomers.lean` | `tools/gen_monomers.py` (table `tools/monomers_chebi257.tsv`) | ChEBI release 257 flat files |
| `BioCoreMaterial/Tables/Masses.lean` | `tools/gen_masses.py` (prints the rows) | python package `periodictable` 2.1.0 (AME 2020) |
| `BioCoreMaterial/Tables/Isotopes.lean` | `tools/gen_isotopes.py` | the same |
| `BioCoreMaterial/Tables/PTM.lean` | no script in the repository | UniProt `ptmlist.txt`, release 2026_04 |
| `BioCoreMaterial/Rhea/Species*.lean`, `Chunk*.lean`, `Balanced.lean`, `KernelSpecies.lean`, `BioCoreMaterial/Rhea.lean` | `tools/gen_rhea.py` | Rhea release 143, ChEBI release 257 |
| `BioCoreMaterial/Sites/Data.lean` | no script in the repository | ChEBI release 257 |
| `BioCoreMaterial/Tables/Equilibrium.lean` | `tools/gen_equilibrium.py` | eQuilibrator training data, Zenodo 10.5281/zenodo.5495826 v1.1 (`TECRDB.csv`) |
| `BioCoreTest/WitnessExamples.lean` | `tools/find_witness.py` (inputs `tools/examples/*.json`; see `docs/witnesses.md`) | the networks named in the inputs |

The source dumps are not in the repository; the generators take their paths as arguments. A generator copies data and predicts which statement to emit. It is not trusted: the kernel accepts or rejects what it wrote.

## Before a change is done

1. `lake build` succeeds. It builds the core, the material and the tests and runs the axioms check (`BioCoreTest/Axioms.lean`) and the boundary checks (`BioCoreTest/Boundary.lean`). A new core file is imported in `BioCore.lean`; a new test file is imported in both check files.
2. New theorems are used in a test, with a false variant refused.
3. `README.md` and `docs/` say what the code now does, in the present tense.

## What not to add

Hash lists, build logs, audit printouts, reports of a past run, change histories, rename tables, copies of source licences, notes about how the work was done. Git keeps the history. A file that no build step and no reader needs is deleted.
