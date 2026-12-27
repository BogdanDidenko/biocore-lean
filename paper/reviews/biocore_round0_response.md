# Integration round before the reviews: response log

There were no review files. The points are those of the task and of `facts_addendum.md`.

| Point | Status | What was done |
|---|---|---|
| Items 1-7: author, funding, acknowledgements, ethics, AI use, contributions, competing interests | accepted | Texts put in as given. A marker asks the author to confirm "has reviewed the manuscript", because earlier notes (`paper_facts.md`, 15) say he had not reviewed individual findings. The author should also confirm the names in the acknowledgements and that access was to a "Claude subscription". |
| Item 8: axiom check | accepted | Section 2.3; old marker removed. |
| Item 9: iJN746 tables | accepted | Section 4.1.3. |
| Item 10: Recon 1 source and JSON against SBML | accepted | Sections 3.2 and 4.1.3. The unexamined difference in 154 reactions is in 6.1. The old marker also asked for iJN746 JSON against SBML; that was not done, and 3.2 says that its cycle was compared with the article's tables. |
| Item 11: Recon 2.2, table 2 | accepted | Section 4.1.4. |
| Item 12: diatom files | accepted | Section 4.1.4, neutral wording. |
| Item 13: figures | accepted | Four figures with captions, cited in the text. Figure 2 stands in section 2 and figure 1 in section 3, as named; figure 1 is therefore cited first in section 1.3. Moving or renumbering them would be cleaner. |
| Item 14: laws in words, no levels | part | Letters and levels removed. For cycles of constants the text says that conservation enters through the condition that the cycle leaves every amount unchanged (the Lean hypothesis), instead of "the balance of each reaction". |
| Item 15: audit paragraph | accepted | One paragraph in 4.3.2; its caveats are in 6.1. |
| Item 16: references | accepted | All 46 verified records are used and numbered by first appearance. Entry 30 (model collection) has no year in its source. |
| Item 17: corrections from the reference check | accepted | KeYmaera X, Zenodo record, years, libSBML version. The MEMOTE correction notice is not cited, since it does not affect the use made here. |
| S1, S6: limits | accepted | Moved to 6.1 and stated once: withdrawn findings (old 4.1.5), three "limits" of old section 5, caveats of the binding rows, shared records and unrecorded conditions. Section 5 is now "What the proofs add", shorter than the title in the plan. The pH window stays in 4.2.4, where the numbers need it. |
| S2, S7: constructions and wording | accepted | Whole text. |
| S3: duplicates | accepted | Column "Independent support" of table 4 removed (content in 4.1.4); closing paragraph of section 7 removed. |
| S4: order | accepted | The form of the cycle theorems (old 4.2.4) now precedes their results (4.2.2). |
| S5: names | accepted | Cycles have names in words; numbers only in tables and figure 4. |
| Statement of refusal | own correction | "At least one reaction would not run down its Gibbs energy" replaces "run against", because the theorem also allows a zero Gibbs energy. |
| Note for the author | accepted | Copied to `biocore_author_note.md`, then deleted from the manuscript. The copy uses the old reference numbers. |

## For the figure maker

- Figure 1: the headings "Certificate search" and "Published object" touch or cross the box edges.
- Figure 3b: the label "Gibbs energy of 6 ATP made" crosses the dotted line.

## Remaining [TO DO] markers

- [TO DO: author to choose the final title; alternative: "Kernel-checked refusals of published biochemical data from conservation, direction and state functions"]
- [TO DO: author]
- [TO DO: author]
- [TO DO: re-measure size and build time at the released commit; these figures were recorded before the model cycles were added]
- [TO DO: commit identifier]
- [TO DO: optional: generate the four theorems at *f* = 3 as well]
- [TO DO: state how the five rows were chosen]
- [TO DO: prepare the supplement from the earlier manuscript]
- [TO DO: read the three works in full and confirm this wording]
- [TO DO: examine the simulation scripts in the S4 File of the diatom article for changed bounds]
- [TO DO: compare the five rows with the version of record and read the source articles in full]
- [TO DO: an adversarial recomputation of all examples from the raw files by a separate checker]
- [TO DO: author: decision on a courtesy notice to the authors of the four models and of the five table rows]
- [TO DO: publish the commits that contain the model cycles of section 4.1 and this manuscript]
- [TO DO: add them, with the scripts that draw the figures, and deposit everything at Zenodo; DOI]
- [TO DO: author to confirm the last sentence before submission]
