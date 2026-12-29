# Contributing

BioCore takes proofs of the statements it has planned, and proposals of new ones. The working rules for the code are in `AGENTS.md`; how a statement is written is in `docs/statements.md`.

## Tasks

- Each planned statement is a definition of a proposition in `BioCore/Plan.lean` or `BioCoreMaterial/Plan.lean` and a GitHub issue. Every such issue has the label `statement`, which tells it apart from a report of a problem in the library (label `bug`), and one of `open statement` or `not ready`.
- The [project board](https://github.com/users/BogdanDidenko/projects/4) shows where each one stands: Not ready, Unclaimed, Claimed, In review, Completed.

## Taking a task

1. Comment the single word `claim` on its issue. The issue is assigned to you and moves to Claimed at once.
2. Take one task at a time. If you stop, comment `disclaim`, and the issue returns to Unclaimed.
3. A task marked `not ready` has an open form. Propose the restated definition, or a counterexample, before a proof.

## Submitting a proof

- Open a pull request that names the issue ("Closes #N"). The issue moves to In review.
- The pull request holds: the theorem in its layer, the definition removed from the plan file, at least one use on real material and one false variant proved false in the tests.
- A statement speaks about the species and reactions it lists, and its docstring claims no more than its Lean text. If the statement fixes a list of species, the docstring names the list as a premise and says what it leaves out; "for every pathway" and "by conservation alone" are not written for a result that holds only within the list. A number in a docstring or a test comes from a line of Lean or from a cited source read in full. A new statement of law C is written in the universe of compositions (`BioCore/Theory/Universe.lean`, `BioCore/Theory/Pool.lean`), and each premise that names a list of species, a pool or what the end state holds outside them comes with two tests: one case in which all premises hold, one in which the premise fails and the conclusion with it. The build (`BioCoreTest/ClosedLists.lean`) refuses a core theorem that states a result on a written-out matrix or vector together with `mulVec`, `vecMul`, `IsBalanced`, `ChemStep` or `mapDomain`, unless its registry lists the theorem with a twin in the universe, as pending with the place where the twin is tracked, or as having no twin with the reason. See `AGENTS.md` ("A list of species is a premise") and the traps in `docs/statements.md`.
- `lake build` must succeed. It includes the axioms check (only `propext`, `Classical.choice`, `Quot.sound`), the import-boundary check and the closed-list check. No `sorry`, no `axiom`, no `native_decide`.
- Say in the pull request how the proof was written, including any AI assistant used. Lean checks the proof either way.
- A maintainer builds the branch merged onto `main`, reads the statement and the tests against their docstrings, and merges. The issue moves to Completed.

## Proposing a new statement

Open an issue with the form "Propose a statement to prove". It asks for the plain sentence, the laws it uses, a source if the result is known, and if you can the definition in Lean; it sets the labels `statement` and `not ready`, and the issue appears on the board under Not ready. A statement enters the plan after it compiles, has one instance and one false variant checked, and has been read by someone who did not write it.

## Problems in the library

A build failure, a wrong docstring or a misleading statement is reported with the form "Report a problem in the library". These issues are not tasks of the plan and are not on the board.

## A verdict on a network of your own

`tools/find_witness.py` takes a network and a question as JSON and prints the verdict as Lean text that the kernel checks; [docs/witnesses.md](docs/witnesses.md) says how.

## Licence

Contributions are accepted under the licences of the repository: Apache 2.0 for code, CC BY 4.0 for text.
