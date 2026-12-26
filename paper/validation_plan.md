# Validation plan (to be registered before any manual check starts)

1. **Manual gold standard (primary).** Stratified random samples drawn by a fixed seed: 200 confirmed accurate-mass statements, 150 confirmed elemental analyses, all confirmed binding-table rows (one per table), and the same numbers of unflagged statements. Two chemists, blind to the flag, check each against the publisher's PDF. Outcomes: precision and negative predictive value with Wilson 95 % intervals; agreement between raters (Cohen's κ).
2. **Seeded errors (recall).** Take statements that pass, inject realistic errors (one atom, transposed digits, omitted adduct, average for exact mass, kJ for kcal, sign), run the same pipeline, report recall per class.
3. **Version of record.** For every statement in the manual sample record whether the PubMed Central text equals the PDF.
4. **Later corrections (secondary, exploratory).** Corrections from Crossref update relations and PubMed errata links; a hit only if the correction changes the flagged value; matched controls by journal and year. Also re-download the texts after 6 and 12 months and compare hashes with `data/text_snapshots_manifest.csv` to detect silent replacement.
5. **Author notification (optional, needs an ethics opinion).** Private, neutral notes to corresponding authors of a random half of manually confirmed findings; outcome confirmed / refuted / no reply at 60 days.

Not planned: public posting of findings paper by paper before validation.
