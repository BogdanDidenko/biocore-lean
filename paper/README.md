# Paper: audit of printed derived numbers

Target: *Royal Society Open Science*, chemistry section (objective peer review; 100 % APC waiver for corresponding authors based in Ukraine under the EIFL agreement, to be confirmed at submission). Fallback order to be decided.

| File | What it is |
|---|---|
| `manuscript.md` | skeleton of the paper with the numbers of the audit of 25 December 2026 |
| `literature_review.md` | prior art, with DOI links; says what was and was not read |
| `validation_plan.md` | what must be done before submission |
| `data/text_snapshots_manifest.csv` | SHA-256 and retrieval time of the 10,335 audited texts |
| `data/tecrdb_cycles_recurated.csv` | the thermodynamic cycles and their closure |

Not in the repository yet: the finding-level tables (which article, which statement). They name individual articles, so their release is a decision for the authors (after manual validation and, possibly, after notifying authors).

## Before submission
- [ ] manual check of a stratified sample against publishers' PDFs by program and by two careful readers; no chemical judgement is asked (`validation_plan.md`, step 1)
- [ ] seeded-error recall test
- [ ] explain the tenfold difference from Christmann 2024 in average-mass-for-exact-mass statements
- [ ] minimal-factor table for all 26 cycles, with reactions and references
- [ ] redo the curation of table caveats by a written rule, two people
- [ ] deposit code, data and text snapshots on Zenodo
- [ ] read in full the papers the introduction hangs on (list in `literature_review.md`)
- [ ] check the journal's current author guidelines (sections, word limits, reference style)
- [ ] co-author(s), affiliations, AI-use declaration, ethics opinion if authors are contacted
