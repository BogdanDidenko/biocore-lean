# Publication plan (draft for discussion)

27 December 2026. Target: *Royal Society Open Science* (author's decision). The paper is about the BioCore
library; published objects are examples that show the approach works. A large screening of model
repositories is a separate, later study.

## Thesis in one paragraph

Derived statements in the biochemical literature (a model's permitted flux directions, a table of
equilibrium constants, a Gibbs energy printed beside its constant) are constrained by three elementary laws:
conservation (C), direction (S) and state functions (E). BioCore states these laws once, as theorems with
"if and only if" where possible, and turns a published object into a small kernel-checked statement:
exact data from the file, one or two declared premises, and a refusal that holds for every assignment of
the unknowns. The paper presents the library and three levels of examples, one per number of laws used.

## Working title (choose later)

- "Kernel-checked refusals of published biochemical data from conservation, direction and state functions"
- "BioCore: a Lean library that turns published biochemical data into checkable impossibility statements"

## Structure

1. **Introduction.** What can be checked without repeating an experiment; existing checks are numerical and
   scattered (MEMOTE, energy-generating cycles, loop law, thermodynamic consistency); what a proof assistant
   adds and what it does not; contributions.
2. **The library.** Laws C, S, E; the main theorems in plain words with their Lean names in a table
   (loop characterisation, certificates with bounds, cycle criterion for state functions, net conversion and
   yield ceiling, closed system); design rules (no external data in the core, declared premises, standard
   axioms only); size and build.
3. **From a published object to a theorem.** Pipeline: reader → exact rational certificate found by ordinary
   software → generated Lean file → kernel. What is trusted (the reader and the declared premise) and how
   each is controlled (reader compared with libSBML reaction by reaction; premise stated in the theorem).
4. **Examples.**
   - 4.1 Three laws: four published metabolic model files that make ATP from nothing
     (`results_model_cycles.md`). Positive control: Recon 1 (later authors report an infinite ATP yield).
     Negative control: 5,587 CarveMe models, none flagged. Lesson: four first findings were artefacts of
     files without bounds and were withdrawn.
   - 4.2 Two laws: cycles of published equilibrium constants (TECRDB). Lead with the four cycles refused at
     a factor 3; give the other seven with the pH-window caveat.
   - 4.3 One law: five binding-table rows (ΔG against the constant for any temperature in a range), and one
     paragraph on formula–mass and formula–composition statements as the simplest level, with the counts of
     the earlier audit moved to the supplement.
5. **What the proofs add.** Explicit premises; "for every potential/every network" quantifiers; exact
   arithmetic; reusability. What they do not add: no new numbers beyond the arithmetic; nothing about why a
   file or table is as it is.
6. **Limitations and related work.** Reader semantics (MONGOOSE/Ebrahim); only ATP in the cytosol; version
   of record of the articles not compared for the audit part; prior counts of energy-generating cycles.
7. **Outlook.** Screening of model repositories; kinetic models (Wegscheider); pH transformation for cycles.
8. Statements required by the journal: ethics, data accessibility, declaration of AI use, authors'
   contributions, competing interests, funding, acknowledgements.

## What is reused from the existing manuscript

Sections 2.6, 3.4, 3.6 (cycles and proofs), table of five binding rows, limitations, AI statement. The audit
statistics (masses, elemental analysis, binding tables) shrink to one paragraph plus supplement, or become a
second paper. Decision needed from the author.

## Control of calculations (the author relies on this)

- Every number in the paper is produced by a program from a file with a recorded SHA-256, and each example
  has two independent checks: exact rational arithmetic outside Lean and the Lean kernel.
- Reader output is compared with libSBML for every file used.
- No statement goes beyond the file: "the file permits", never "the authors simulated".
- Before submission: one adversarial recomputation of all examples by a separate checker from the raw
  files, and a numbers audit of the manuscript against the generated tables (as done for the audit draft).

## To do before submission

| Item | Who | Effort |
|---|---|---|
| Rewrite the manuscript to the structure above | assistant | 1 session + 2 review rounds |
| Table of theorems with plain statements | assistant | small |
| Put `gemcheck.py` and generators into the repository | assistant | small |
| TECRDB: state the pH caveat per cycle; optional pH correction | assistant | medium (optional) |
| Authors' tables of iJN746 (Additional files 8 and 9, .xls) | author (download failed here) | small |
| Read in full the works cited for prior art | assistant | medium |
| Author details, contributions, funding, ethics wording, AI declaration | author | small |
| Deposit (Zenodo) of code and generated files; push to GitHub | author's go-ahead | small |
| Courtesy notice to the authors of the four models (optional before submission) | author's decision | small |

## Journal facts

Checked on the Royal Society's general author guidelines (27 Dec 2026): first submission may be in any
format; abstract at most 200 words; 3 to 6 keywords; numbered Vancouver-style references; a data availability
statement is required; editable source and figure files after acceptance. Not checked today (the journal's
own page did not load): article types and length limits of this journal, its AI-use statement wording, the
chemistry-section route. From the earlier check: full waiver for corresponding authors based in Ukraine
(EIFL agreement), to be confirmed at submission.

Template: `paper/template/` holds `rsos.cls`, `RS.bst` and logos, copied from the public `rstudio/rticles`
repository (commit b4aafcd; the class is the Techset `rsproca` class adapted for this journal), because the
publisher's own download page was not reachable from here. Use of the template is optional at first
submission.
