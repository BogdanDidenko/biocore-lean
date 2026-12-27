# Response to the round 3 style review

Edits to `paper/manuscript_biocore.md`; numbers E1 to E26 are those of `biocore_r3_style.md`. No analysis was run.

## Applied as written
E2, E3, E5, E7, E9, E10, E12 to E16, E18 to E20, E22 to E25.

## Applied with a change
- **E1.** The denominator "eleven of 28" was already in the abstract. "With matched records" became "comparable at one temperature and pH", shorter than the referee's wording, to stay within 200 words.
- **E4.** The referee's "All examples were recomputed" had been corrected by the final reading (A7: only the numbers in the Lean statements were). The corrected wording was moved to the opening of section 4.
- **E6 (decision 1).** The subsection on formula, mass and composition, its counts and its caveat in the limitations are removed, not moved to a supplement. One sentence in the outlook leaves the earlier screening to a separate report.
- **E8.** The Python call is removed from section 3.1. `paper/code/README.md` already gives it; it was not edited.
- **E11.** The caption sentence of figure 1 was shortened, not deleted: `facts_addendum.md` item 30 requires the caption to explain both squares.
- **E17.** Moved to "Prior art" in the two-quantity version.
- **E21.** Related work is now 6.1 and limitations 6.2; pointers updated.

## Skipped
- **E26** (resolve every [TO DO]): the sources read do not answer the open items.

## References
- The preprint arXiv:2610.30808 (old [45]) was removed with its clause, since it has not been read (decision 2).
- Old [9] (accurate masses) is now cited in 6.1 and is [38]; old [10] to [38] are now [9] to [37]; [39] to [44] are unchanged. The list has 44 entries, all cited, in order of first appearance (checked by script).
- `references_final.*` and the LaTeX in `submission` were not changed; the LaTeX has to be rebuilt.

## Abstract
199 words (`wc -w`).

## Remaining [TO DO] markers (15)
1. Corresponding author's e-mail.
2. ORCID.
3. Section 2.4: re-measure size and build time at the released commit.
4. Section 4.3: how the four binding rows were chosen.
5. Section 6.1: read the three works on MONGOOSE and confirm the wording.
6. Section 6.2: examine the S4 File scripts for changed bounds.
7. Section 6.2: supplement list of all model files tested, and the four further files.
8. Section 6.2: conventions and units for the cycles refused at the larger tolerance factor.
9. Section 6.2: compare the four binding rows with the version of record; read the source articles.
10. Ethics: author's decision on a courtesy notice.
11. Data accessibility: publish the commits.
12. Data accessibility: add generators, figure scripts and the scripts of the earlier screening; Zenodo DOI. The screening scripts may now belong to the separate report; author to decide.
13. AI declaration: author to confirm the last sentence.
14. Reference [10] (ATLAS): no official citation form.
15. Reference [22] (EMBL GEMs): no author or year in the source.

The marker "prepare the supplement from the earlier manuscript" went with the removed subsection.
