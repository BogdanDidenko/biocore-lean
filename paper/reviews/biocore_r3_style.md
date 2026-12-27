# Style review, round 3: BioCore manuscript

Basis: `style_rules.md` and `manuscript_biocore.md`, both read in full. Figures, Lean files and data were not opened, so this report judges the text only. Edit numbers (E1 to E26) refer to the list at the end, where the exact replacements stand.

## Verdict per rule

| Rule | Verdict | Reason |
|---|---|---|
| S1 No litany of weaknesses | complies | Limits are concentrated in section 6.1. Abstract, introduction and section 5 are positive. |
| S2 No "not X but Y" | complies | No instance found. The negations that remain carry content. |
| S3 Each fact once | minor | About ten restatements, mostly between captions and text. |
| S4 Logical order | minor | "Refuse" is used before its definition; section 4.2 begins with data before its question; one contradiction in wording between 1.1 and 6.1. |
| S5 Full names | minor | One Python call stands in running text. Other codes are in tables, or are published names. |
| S6 Sections keep to topic | minor | Section 4.3.2 reports work done outside the library; one related-work sentence stands in section 5; literature-search results are split between 6.1 and 6.2. |

## Violations

### S1
None that needs removal. These passages must stay, since they qualify reported results: the withdrawn findings of the first run, the AI authorship of both the code and its check, and the alternative explanations for the binding rows (all in section 6.1).

### S2
None.

### S3
1. Section 2.1: "The laws are definitions and add no assumption to the logic of Lean." The paragraph already opens with "Each law is written in Lean as a definition". See E9.
2. Section 4, table 5 caption: "it is slightly more generous than the exact limit, because ln *K*<sub>d</sub> is rounded to a whole number." Already in table 1. See E10.
3. Figure 1 caption: "For the cycles of constants, all refusals use the spontaneous loop, and the worked example of section 4.2.2, entered by hand, is also proved from the cycle criterion with bounds." Repeated in 4.2.2 and 4.2.3. See E11.
4. Figure 4 caption: "Both rows should give the same value." Already in 4.2.2. See E12.
5. Section 4.1.1: "A separately written program confirmed the reactions, bounds and rates of all four cycles from the source files." Overlaps with 6.1, "All examples were recomputed from the source files or the printed cells with separately written code." See E4.
6. Listing 1 caption: "The hypothesis `hATP` is the premise on ATP, written as: the Gibbs energy of the net change, ATP synthesis, is zero or positive." Acceptable: it translates a Lean symbol.
7. Section 5: "A refusal covers every assignment of the unknowns that meets the premises." Restates 4.1.2. See E5.
8. Section 5: "Exact tools for flux analysis exist as well [32]." Repeated in 6.2. See E7.
9. Table 6 caption: "the one-site premise fits the four rows of table 5." Already in the table 5 caption and in the table 6 cell. See E13.
10. Section 4.3.1: "The result therefore holds whatever the exact temperature of the experiment and the rounding of the constant." Restates the sentence before it. See E14.

### S4
1. Section 1.2: "We found no published use of a proof assistant to refuse numbers printed in the literature." "Refuse" is defined in 2.2. See E15.
2. Section 1.3: "are refused when each constant may be wrong by a factor 1.5". Same reason. See E16.
3. Section 4.2.1 opens with the database; the question comes at the end of the second paragraph. See E3.
4. Section 1.1 calls the energy-generating cycle "a well-known defect"; section 6.1 says it "is not necessarily an error of the reconstruction". See E2.

### S5
1. Section 3.1: "the command `gemcheck.energy_cycle(gemcheck.read_sbml(path))` reads a model file". See E8.

### S6
1. Section 4.3.2 as a whole: the text itself says the counts "come from a separate program outside the library and are given as background". See E6.
2. Section 5: the sentence on exact tools (E7).
3. Section 6.2: "For three quantities we found no published count: ..." is a search result and belongs beside "Prior art" in 6.1. See E17.

## Structural questions

**Abstract.** It says what the library is and what was shown, with the main numbers. One number is missing: the eleven cycles have no denominator, although section 4.2.1 gives it (28). See E1.

**Introduction.** It leads to the contributions in three short steps. The only detour is the sentence on accurate masses in 1.1, which serves section 4.3.2 alone. See E18.

**Internal order of the examples.** Not yet uniform.

| Section | What is checked | Statement | Result | Support |
|---|---|---|---|---|
| 4.1 | first | second (4.1.2) | third (4.1.3) | split: file reader in 4.1.1, control collection in 4.1.3 |
| 4.2 | after the data | in 4.2.2 | 4.2.3 | absent in the section; stands in 6.1 |
| 4.3.1 | first | second | third | other printed cells; the choice of rows is an open TO DO |

E3 and E4 repair 4.2 and give all sections their support in one place. The open TO DO on how the four rows were chosen is the largest remaining gap in 4.3.1, and only the author's records can fill it.

**Discussion (section 5).** Positive throughout. "Explicit premises" is concrete. "Statements about every case" and "Reuse" are general and gain from pointing to an example (E5, E19).

## Edits, most valuable first

**E1. Abstract.** replace: "In eleven cycles of published enzyme equilibrium constants, the constants fail to multiply to one even when each may be wrong by a factor 1.5 beyond the range of its records; five fail even at a factor 3." with: "Of 28 cycles of published enzyme equilibrium constants that can be compared at one temperature and pH, eleven fail to multiply to one even when each constant may be wrong by a factor 1.5 beyond the range of its records; five fail even at a factor 3."

**E2. Section 1.1.** replace: "For metabolic models, a well-known defect is the *energy-generating cycle*:" with: "For metabolic models, a well-studied object is the *energy-generating cycle*:"

**E3. Section 4.2.1, new first sentence.** replace: "The database Thermodynamics of Enzyme-Catalyzed Reactions is a collection" with: "We ask whether the constants published for the reactions of a cycle multiply to one, as the Wegscheider conditions require. The database Thermodynamics of Enzyme-Catalyzed Reactions is a collection". Then, in the second paragraph, replace: "The product of the constants around a cycle, each inverted where the reaction runs backwards, must be one." with: "In the product around a cycle, the constant of a reaction that runs backwards is inverted."

**E4. Section 4, opening paragraph.** replace: "Section 4.4 lists their Lean statements." with: "Section 4.4 lists their Lean statements. All examples were recomputed from the source files or the printed cells with separately written code (section 6.1 states who wrote it)." Then delete in 4.1.1: "A separately written program confirmed the reactions, bounds and rates of all four cycles from the source files." Then in 6.1 replace: "All examples were recomputed from the source files or the printed cells with separately written code. The same AI assistant wrote that code, the file reader, the search and the proofs." with: "The same AI assistant wrote the code that recomputed the examples, the file reader, the search and the proofs."

**E5. Section 5.** replace: "A refusal covers every assignment of the unknowns that meets the premises. The general theorems go further: the ceiling on a coupled yield holds for every network, known or unknown." with: "The random assignments of figure 3 are a sample; the theorem for Recon 1 covers all assignments that meet the premise. The ceiling on a coupled yield holds for every network, known or unknown."

**E6. Section 4.3.2.** Move the whole subsection to the supplement, with its counts, its statement that the program lies outside the library, and the sentence from 6.1 "The articles with formula statements are not a random sample, so the counts are not rates for the literature." Then replace the heading "### 4.3 Printed values against the constant or formula beside them" with: "### 4.3 Printed Gibbs energies against the constant beside them", delete the heading "#### 4.3.1 Four rows of binding tables", and in 6.1 replace: "The binding rows and the formula statements were taken from PubMed Central and await comparison with the publisher's version. For the binding rows, other explanations remain possible:" with: "The binding rows were taken from PubMed Central and await comparison with the publisher's version. Other explanations remain possible:". If the author keeps the subsection, leave its caveats in place.

**E7. Section 5.** delete: "Exact tools for flux analysis exist as well [32]."

**E8. Section 3.1.** replace: "In the folder `paper/code` of the repository, the command `gemcheck.energy_cycle(gemcheck.read_sbml(path))` reads a model file that uses BiGG identifiers and returns an ATP-generating cycle in exact fractions, if the file permits one." with: "The file reader in the repository takes a model file that uses BiGG identifiers and returns an ATP-generating cycle in exact fractions, if the file permits one." Put the command in the README of `paper/code`.

**E9. Section 2.1.** replace: "Every theorem is about all objects that meet the definition. The laws are definitions and add no assumption to the logic of Lean." with: "Every theorem is about all objects that meet the definition, and the logic of Lean needs no added axiom."

**E10. Table 5 caption.** replace: "is the limit that the theorem proves from the premises; it is slightly more generous than the exact limit, because ln *K*<sub>d</sub> is rounded to a whole number." with: "is the limit that the theorem proves from the premises, with the rounding described in table 1."

**E11. Figure 1 caption.** delete: "For the cycles of constants, all refusals use the spontaneous loop, and the worked example of section 4.2.2, entered by hand, is also proved from the cycle criterion with bounds."

**E12. Figure 4 caption.** delete: "Both rows should give the same value."

**E13. Table 6 caption.** replace: "The file of binding rows holds a fifth row, whose source describes a sequential binding model; the one-site premise fits the four rows of table 5." with: "The file of binding rows holds a fifth row, left out of table 5 because its source describes a sequential binding model."

**E14. Section 4.3.1.** delete: "The result therefore holds whatever the exact temperature of the experiment and the rounding of the constant."

**E15. Section 1.2.** replace: "We found no published use of a proof assistant to refuse numbers printed in the literature." with: "We found no published use of a proof assistant to show that numbers printed in the literature contradict each other."

**E16. Section 1.3.** replace: "Eleven cycles of published enzyme equilibrium constants are refused when each constant may be wrong by a factor 1.5, and five of them also at a factor 3." with: "Eleven cycles of published enzyme equilibrium constants are inconsistent even if each constant may be wrong by a factor 1.5, and five of them also at a factor 3."

**E17. Section 6.2 to 6.1.** Move "For three quantities we found no published count: cycles in the enzyme database that fail to close at a stated error factor, binding tables whose entries contradict each other, and calculated elemental analyses that contradict the printed formula." to the start of "Prior art" in 6.1. If E6 is applied, use: "For two quantities we found no published count: cycles in the enzyme database that fail to close at a stated error factor, and binding tables whose entries contradict each other."

**E18. Section 1.1.** If E6 is applied, move "A large audit of Supporting Information files has examined calculated accurate masses [9]." to the paragraph "Binding and characterisation data" in 6.2 and renumber the references.

**E19. Section 5.** replace: "The general theorems were proved once. A new example needs only its data, its certificate and its premises." with: "The general theorems were proved once. One of them, on the spontaneous loop, gives every refusal of table 4; each cycle adds only its data, its certificate and its premises."

**E20. Section 2.3.** replace: "Where rates appear, the theorems use only their signs, so they hold for every kinetic model." with: "The law of direction uses only the signs of the rates, so the theorems built on it hold for every kinetic model." (The yield ceiling in table 1 also uses amounts.)

**E21. Section 6.** Put related work before limitations, so that the limits lead into the outlook. replace: "## 6. Limitations and related work" with: "## 6. Related work and limitations", swap 6.1 and 6.2, and update the pointer "(section 6.2)" in 1.2 and the pointer added by E4.

**E22. Section 4.1.3.** replace: "**A control collection.** We applied the same test" with: "**A collection without such cycles.** We applied the same test". ("Control" suggests a designed control experiment.)

**E23. Section 6.1.** replace: "The largest risk lies in interpreting a file. Our first run" with: "The result depends on how a file is interpreted. Our first run"

**E24. Section 7.** replace: "The Wegscheider conditions (table 1) then decide whether the constants of the model are consistent, so the theorem for this check is already in the library." with: "The Wegscheider conditions (table 1) then decide whether the constants of the model are consistent."

**E25. Section 4.2.2.** replace: "Four records at 298.15 K and pH 7.9 to 8.02 give a cycle that is refused at one error factor and consistent at another (figure 4)." with: "Four records at 298.15 K and pH 7.9 to 8.02 form a cycle that shows both verdicts (figure 4)."

**E26. Whole text.** Resolve every "[TO DO: ...]" before submission. Those that affect how a reader weighs a result come first: how the four binding rows were chosen (4.3.1), the comparison of those rows with the version of record (6.1), the units and conventions of the five cycles refused at a factor 3 (6.1), and the list of all model files tested (6.1).
