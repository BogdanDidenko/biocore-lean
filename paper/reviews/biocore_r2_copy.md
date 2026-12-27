# Copy-edit and format check, Royal Society Open Science, BioCore manuscript (round 2)

Files read in full: /home/claude/audit/review2/style_rules.md; paper/manuscript_biocore.md (436 lines); paper/references_final.json (46 entries). The four figure images (fig3_theorem_map.png, fig1_route.png, fig2_recon1_cycle.png, fig4_cycle_factors.png) were also opened to check the captions against the content. Line numbers below refer to manuscript_biocore.md.

## (1) References against references_final.json

All 45 numbered entries match a JSON entry by DOI or title (authors, year, title, container, volume, pages, DOI). No field conflicts in the cited data. Mapping by DOI, where the JSON `n` differs from the manuscript number: ms 9 = JSON 10 (Christmann); ms 10 = JSON 18 (de Moura); ms 11 = 11; ms 12 = 12; ms 13 = 14 (Gong); ms 14 = 13 (Feyzishendi); ms 15 = 15; ms 19 = 23 (LibSBML); ms 20 = 24? (no: Duarte = JSON 20); ms 23 = 19 (Bornstein is ms 23; Nogales = JSON 23 is ms 26); ms 27 = 21 (Swainston); ms 25 = 22 (Levering); ms 30 = 24 (Machado); ms 31 = 25; ms 32 = 26; ms 33 = 27; ms 34 = 28; ms 35 = 30; ms 36 = 31; ms 37 = 32; ms 38 = 35; ms 39 = 34; ms 41 = 36; ms 42 = 37; ms 43 = 9 (Olsson); ms 44 = 33; ms 45 = 38; ms 43 and 40 and 28, 22, 29 and 18 are the "new" JSON entries (Brunk, King, Chindelevitch 2015, Hucka, Olivier, Bansal, mathlib, embl_gems).

- In-text numbers: all of 1 to 45 are cited. No number is missing.
- First-appearance order: correct throughout. Checked: [1]; [2]; [3,4]; [5]; [6]; [7,8]; [9]; [10]-[15] (1.2); [16],[17] (2.2); [18]; [19]; [20]-[23] (4.1.1); [24]-[26] (Table 4); [27],[28] (line 220); [29],[30]; [31],[32]; [33]; [34]-[37] (Table 6); [38] (section 5); [38]-[40] (6.1); [41],[42]; [43],[44]; [45].
- Entries never cited: JSON entry n=29, Ha E, Kang H, Noh H 2025, "Theranostic Contact Lens for Ocular Cystinosis Utilizing Gold Nanoparticles" (Biosensors 15, 16; doi:10.3390/bios15010016). It is not in the manuscript and is unrelated to it. Remove it from references_final.json, or check why it is there.
- Entries that are incomplete or flagged, which the manuscript shows or should show:
  - ms 16 ATLAS: verified=false in JSON. Marked [TO DO] in ms (line 406). OK.
  - ms 29 EMBL GEMs: no year, verified=false. Marked [TO DO] (line 419). The JSON says the account-owner identification is an inference. The manuscript does not name D. Machado, which is correct.
  - ms 21 Olivier and Bergmann 2018: no pages or article number. The JSON note says to cite the version (v2 or v3) that matches the files read. The manuscript does not state which version was read. Not marked.
  - ms 19 mathlib (2020 paper): the JSON note says the 2020 paper is cited for Mathlib v4.36.0, which the paper does not describe. Consider a separate software citation for the version. Not marked.
  - ms 14 Feyzishendi (KeYmaera X): the JSON warning says the manuscript calls this a Lean preprint. The current text (line 35) correctly says KeYmaera X, so the JSON note is stale.
  - ms 33 Zenodo (equilibrator-estimator 0.1.0b3): the JSON says the record is not titled as a TECRDB release. Text line 238 says "Of its 4,013 records" and "its re-curated table"; the JSON says the 4,013 figure was not checked. Not marked. Flag as unverified.
  - ms 34, 35, 36, 37 (Skobelkina, Martinez-Zapien, Kumar, González-Arzola): JSON says bibliographic record only, and that the Table 6 row values were not checked against these articles. Covered only by the TO DO on line 333.
  - ms 23 LibSBML: the libSBML version given in the text (python-libsbml 5.22.0, line 159) is not in the reference. Consider adding it.
  - ms 17 Dvorak and Kolmogorov: the title contains "--" (line 407). Replace with an en dash or colon.
  - ms 31 and 32 (Goldberg): titles contain em dashes (line 421, line 422). Acceptable as source titles, but check the house style.
  - ms 40 (Chindelevitch 2015 reply) and 39 (Ebrahim 2015): the JSON notes page numbers came from PubMed. Fine.

## (2) Cross-references

- Table 1 (line 63): cited at line 61 before it appears. Content matches. It has 18 rows. Figure 1 caption says "Thirteen statements" plus "five further rows", so 13 + 5 = 18. Consistent.
- Figure 1 (line 86): cited at line 61. Matches the caption and the image (13 rows, 3 law columns, 3 example columns).
- Figure 2 (line 119): cited at line 112. Matches. The caption's "section 4.1.1" reference is correct (the reader comparison is described there).
- Table 2 (line 139): cited at line 135. Matches. Its "table 6" reference (line 147) and "table 5" reference (line 145) are correct.
- Table 3 (line 174): cited at line 170. Matches. The directions agree with the Lean rates vector ![-1, 1, -1, 1] and with the stoichiometry matrix.
- Table 4 (line 213): cited at line 209. Matches. The "5, 13, 13, 4" cycle lengths agree with Table 2 and the figures.
- Listing 1 (line 188): cited at line 184. Matches. The net vector and rates were checked by hand against the matrix and are consistent.
- Figure 3 (line 224): cited at line 220 (a, b, c). Panel labels and text agree with the image. Panel c counts (1,542; 14,756; 25,546; 8,178; 288; 50,310 total) sum correctly, and the image shows the same values.
- Table 5 (line 262): cited at line 145 and line 258 before it appears. Its "largest refused factor" column equals the n-th root of the closure gap in every row (checked, all 11 rows). Ordering is descending. The five cycles with factor at least 3 are the first five, consistent with line 258.
- Figure 4 (line 276): cited at line 258. Matches the image: 5 filled circles, 6 open diamonds, shaded band 1 to 1.41, dashed lines at 1.5 and 3. Minor: figure row label "alanine and glutamate dehydrogenases, transaminase" differs from Table 5 "Alanine and glutamate dehydrogenases, alanine transaminase".
- Table 6 (line 292): cited at line 147 and line 290 before it appears. The four rows match the text (line 290: -19.8 printed, -8.5 from Kd, bound -12.61; line 301: E6AP row -16.5 and Delta H -17.4 with T Delta S -0.926 are consistent). Recomputed the RT ln Kd values: -8.5, -6.4, -10.5, -9.5 are correct at the stated temperatures.
- Section references: "section 2", "section 3", "section 4", "section 4.1.1", "section 4.1.3", "section 4.2", "section 5" all exist and say what the text claims.
- Table references in text: "table 1" (line 355, Wegscheider conditions, which is row 12 of Table 1) correct; "table 2" (line 96) correct; "table 4" (line 367) correct.
- Figure 1 vs figure text: line 61 says "figure 1" and line 63 says "Table 1" in the same sentence. See item (6).

## (3) Abstract and keywords

- Abstract (line 13): 197 words (whitespace-delimited tokens; "Lean 4" and "1.5" each count as one word). Limit 200: within limit, 3 words to spare.
- Keywords (line 15): 6 keywords (proof assistant; thermodynamic consistency; metabolic models; equilibrium constants; conservation laws; data quality). Within the 3 to 6 range, at the upper limit.

## (4) Language

Ordered by severity. Each has the quote and a suggested rewrite.

1. Line 61: "A verdict is then always possible in principle, with a certificate on one side and a witness on the other." Unclear. Rewrite: "In principle every case then has a verdict: a certificate or a witness."
2. Line 76: "No network does more than the change could do in a single step." Unclear what "does more" means. Rewrite to state the inequality meant, for example "No network yields more than the change itself yields in one step."
3. Line 27: "For calculated accurate masses, a large audit of Supporting Information files exists [9]." Rewrite: "A large audit of Supporting Information files has checked calculated accurate masses [9]."
4. Line 35: "We found no published use of a proof assistant to refute numbers printed in the literature." "refute" conflicts with the defined term "refused" (line 59). Rewrite: "to refuse numbers printed in the literature."
5. Line 238: "They belong to 500 reactions when a reaction and its reverse count once." Rewrite: "Counting a reaction and its reverse once, they cover 500 reactions."
6. Line 226: "The maximum flux ... is 1.0, its upper bound, with CO₂ and photon uptake closed, with all uptake closed, and with every boundary reaction closed." Three parallel "with" phrases. Rewrite: "The maximum flux through the maintenance reaction is 1.0 (its upper bound) when CO₂ and photon uptake are closed, when all uptake is closed, and when every boundary reaction is closed."
7. Line 282: "This cycle and that of alanine and glutamate dehydrogenases exceed the factor 3 by a small margin, 3 % and 1 %." Ambiguous. Rewrite: "These two cycles exceed the factor 3 by 3 % and 1 %, respectively."
8. Line 331: "The cycles share records: the same three constants for glutamate with NAD, from one source, enter three of these five." Unclear which "five". Rewrite: "The five cycles refused at a factor 3 share records: three constants for glutamate with NAD, all from one source, appear in three of them."
9. Line 337: "Statements that no published work was found rest on two literature searches, which did not cover quality tests of metabolic models or the curation of binding databases." Ungrammatical. Rewrite: "The claim that no published work exists rests on two literature searches, which did not cover quality tests of metabolic models or the curation of binding databases."
10. Line 288: "Each theorem states that, for every Kd at least (or at most) a stated bound and every temperature in a stated range, RT ln Kd differs from the Gibbs energy of the row." Hard to parse. Rewrite: "Each theorem states that, for every Kd within a stated bound and every temperature within a stated range, RT ln Kd differs from the Gibbs energy printed in the row."
11. Line 292 (Table 6 caption): "The bound on ΔG is that of the certificate, which leaves a margin beyond the limit that follows from the premises." Rewrite: "The bound on ΔG is the one the certificate gives. It lies beyond the limit that follows from the premises."
12. Line 292 (Table 6 caption): "The printed value lies further from the bound on the refused side, so the same inequality excludes it." Rewrite: "The printed value lies on the refused side of the bound, so the same inequality excludes it."
13. Line 357: "how many of the six cycles refused only below a factor 3 can be refused" — "refused only below a factor 3" is ambiguous. Rewrite: "how many of the six cycles refused at 1.5 but not at 3 can be refused with a smaller allowance for error."
14. Line 327: "for these, our reader fell back on an attribute that marks a reaction as reversible." Long sentence in a long paragraph. Rewrite: "For these files our reader used the attribute that marks a reaction as reversible."
15. Line 327: "There is a precedent: the use of the exact-arithmetic tool MONGOOSE [38] on published models led to a debate on whether such models need exact solvers or clearer standards [39,40]." Long. Split after "precedent": "There is a precedent. The use of the exact-arithmetic tool MONGOOSE [38] on published models led to a debate on whether such models need exact solvers or clearer standards [39,40]."
16. Line 335: "That code came from the same AI assistant as the reader, the search and the proofs, and nobody has yet repeated the examples independently." Rewrite: "The separate code was written by the same AI assistant that wrote the reader, the search and the proofs. No one has yet repeated the examples independently."
17. Line 371: "The author set the questions, chose the direction, and repeatedly corrected both the aims of the study and the standard of rigour applied, including the rule that no external data enter the core of the library and that every example states its premises." Overlong. Split after "applied".
18. Line 226: "The article reports that the authors 'ensured that ATP could not be produced without inputs', tested by maximising the ATP maintenance reaction with the uptake of CO₂ and photons closed [25]." Participle "tested" is loosely attached. Rewrite: "The article reports that the authors 'ensured that ATP could not be produced without inputs'. They tested this by maximising the ATP maintenance reaction with CO₂ and photon uptake closed [25]."
19. Line 25: "They found them in 68 % of the tested models, with large differences between the databases, and proposed a method of removal." Acceptable; flag as S9 check only (the source counts are not in the reference list JSON).
20. Line 43: "BioCore gives known physics a form that can be checked and reused: exact numbers, explicit premises, and conclusions that hold for every value of the unknowns." Acceptable.
21. Line 90: "BioCore connects them to the definitions above and derives the versions with bounds." Acceptable; "derives the versions with bounds" could read "derives bounded versions".
22. Line 186 (Listing caption): "The hypothesis `hATP` is the premise: the net conversion, ATP synthesis, does not have a negative Gibbs energy." Apposition unclear. Rewrite: "The hypothesis `hATP` is the premise that the net conversion, ATP synthesis, does not have a negative Gibbs energy."
23. Line 357: "This would show how many ..." covered in item 13.
24. Line 96: "Premises of interpretation, such as a standard state, stand in the comment beside the theorem and in table 2. All of them are our choices." Acceptable. Note "table 2" should be "Table 2" with other table references? See item (6).
25. Line 157: "We therefore set every forced minimum flux to zero, here and in the test of the diatom files in section 4.1.3. No reaction of a reported cycle is one of these." Acceptable.
26. Line 220: "For one assignment of potentials, figure 3b shows why at least one reaction cannot run downhill, and figure 3c shows the same for many random assignments." "shows the same" is vague. Rewrite: "figure 3c shows the same property for many random assignments."
27. Line 252: "The second proof has a physical reading. It names a composition at which every reaction of the cycle would run downhill, for all constants within the bounds, so the records would describe a cycle that runs spontaneously without net conversion." Long. Split at "so".
28. Line 280: "The most favourable of them, 980, multiplied by 4 × 10⁻⁸ for the sulfurylase, is still 65 times the recorded constant of the summed reaction, 6 × 10⁻⁷." Long but correct. Split: "The most favourable of them, 980, multiplied by 4 × 10⁻⁸ for the sulfurylase, is still 65 times the recorded constant of the summed reaction (6 × 10⁻⁷)."
29. Line 90: "The library also contains theorems on partial observation of products, whole-number extents, open systems at a steady state, isotope labels and the masses of declared compositions." Long list; acceptable.
30. Line 159: "Our reader gave the same stoichiometry and bounds as the established library libSBML [23] (python-libsbml 5.22.0) for every reaction of the two diatom files (4,456 and 2,156 reactions), of an SBML version of Recon 1 and of four other files." Overlong. Split after "(4,456 and 2,156 reactions)".
31. Line 307: "In an earlier screening of open-access articles found by keyword search, an ordinary program, without Lean, checked two such statements in the PubMed Central text." Acceptable; move "without Lean" to the end.

Other language notes: no British-spelling violations found in running text (checked: characterisation, favourable, oxidised, maximising, optimisation, rigour, analysed, conceptualisation). Reference titles keep source spelling ("Formalized", "Standardized", "Labeled", "catalyzed", "analyzing") and must not be changed. Hyphenation: "one-site binding" (line 13, 292) vs "one binding site" (Table 2, line 147); see item (6).

## (5) Style rules S2, S3, S5, S7

**S2 ("not X but Y" and variants).** No instance of "not X but Y", "rather than", "instead of", "it is not ... it is" or "X, not Y" in the text. Borderline, not counted: line 288 "does not depend on the exact temperature or on the last digits of the constant"; line 59 "The word describes numbers and premises only."

**S3 (each fact and number once).** Repetitions, quoted:
- Premise "ATP hydrolysis ... is not uphill": line 13 ("unless ATP hydrolysis is uphill"), line 129 ("whether ATP hydrolysis is not uphill"), line 145 (Table 2 row), line 168 ("for which ATP hydrolysis in the cytosol is not uphill"), line 182 ("This contradicts the premise"), line 186 (Listing caption), Figure 3 caption ("when ATP hydrolysis is not uphill"). Keep one full statement (4.1.2) and the Table 2 cell.
- Tolerance factors 1.5 and 3: line 13, line 145, line 244 ("We use two values, 1.5 and 3"), line 252 ("each uncertain by a factor 1.5"), line 258 ("11 at 1.5 ... 5 at 3"), Table 5 caption, Figure 4 caption, line 282 ("exceed the factor 3"), line 357 ("refused only below a factor 3").
- Counts of 11 and 28 cycles: line 13 ("Eleven cycles"), line 145, line 242 ("For 28 cycles"), line 258 ("Of the 28 cycles, 13 ... 11 ... 6 ... 5"), Table 5 caption ("The eleven cycles"), line 319 ("The eleven cycles of section 4.2"), line 367 ("all 28 cycles").
- Recon 1 cycle of five reactions: Table 2 (line 141), Table 4 (line 215), line 220 ("consists of five transport reactions"), Figure 3 caption.
- Value 1.41 (pH window): line 244 ("10^0.15 = 1.41") and Figure 4 caption ("from 1 to 1.41").
- Swainston et al. yields: line 220 ("infinite yield") and line 341 ("gives finite ATP yields where its predecessors gave infinite ones").
- Fritzemeier et al. [1]: line 25, line 153, line 228, line 325.
- "No published work" claims: line 35, line 337, line 343 ("We found no published count"), line 345 ("We found no published count"). Keep one statement in Section 6.1.
- Independent recomputation: line 159 ("A separately written program confirmed ...") and line 335.
- Lean use of ATP sum and balance: line 165 and line 167 are a list in 4.1.2; no duplication beyond that.

**S5 (full names, not codes).** Instances:
- Line 186 (Listing 1 caption): "The hypothesis `hATP` is the premise ..." Lean identifier in prose. Not in a theorem or examples table. Replace with "The premise hypothesis of the listing".
- Line 226: "the S4 File of the article" and line 228: "Additional file 8", "Additional file 9" and "S3 File of the article" in Table 4 (line 216, 217). These are the published names of the article's supplementary files, so they are probably acceptable. Flag as borderline; confirm with the authors.
- Table 4 (lines 215, 218): `RECON1.json`, `iJN746.json` in the "File used" column. Model file identifiers in a model table, not a theorem or example table. Borderline.
- Line 367: `paper/data/model_energy_cycles.csv`, `paper/data/tecrdb_cycles_refused.csv`, `paper/data/tecrdb_cycles_all_matched.csv`, `BioCoreTest/TecrdbLoops.lean`. File identifiers in running text. Replace with "the table of model cycles in the data folder of the repository" and so on, or move to a footnote-style data note.
- Table 2 caption (line 137): folder `BioCoreTest` and file `BindingTables.lean`. Permitted (examples table), but the folder name is a file identifier; check.
- Table 5 header (line 262): "Lean namespace" column with `Cycle54`, `Cycle26` etc. Permitted (examples table).
- No bare C/S/E letters, no "T1" or "level 1", and no cycle numbers as the only name in running text were found.

**S7 (plain English, British spelling, no hype, no rhetorical questions, no em-dash chains).**
- Hype words (novel, powerful, comprehensive, robust, crucially, importantly, notably): none found.
- Rhetorical questions: none found.
- Em-dash chains in running text: none. Em dashes occur only in reference titles (lines 421, 422).
- Long sentences (over about 45 words) that conflict with "short sentences": line 88 (Figure 1 caption, one long sentence cluster), line 224 (Figure 3 caption, "The cycle of five transport reactions ... " and the panel c sentence), line 292 (Table 6 caption), line 327 (first paragraph, "Our first run used ..."), line 335, line 371. Items 14, 15, 17, 27, 30 in section (4) give rewrites for the worst cases.
- Passive voice: many instances (for example "are constrained by", "is refused", "are matched"). Not quoted individually; S7 asks for "active voice where natural", so revise where natural in the next pass.

## (6) Consistency of terms, symbols, units, number formats, hyphenation, headings

- Figure/table references: "figure 1" (line 61), "figure 3a" (line 220), "figure 4" (line 258) in lower case in running text, but "Figure 1" in captions and "Table 1" in the same sentence (line 61: "Table 1 lists ... and figure 1 shows"). Choose one form.
- "tolerance factor" (line 244 and throughout) vs "error factor" (Figure 4 caption, line 278 "Largest error factor per constant"; Figure 4 axis label "largest error factor per constant"). Use "tolerance factor" or define the change.
- "refused" (defined, line 59) vs "refute" (line 35). See language item 4.
- "energy-generating cycle" (line 25), "ATP-generating cycle" (Table 4 caption, line 211), "ATP synthesis without inputs" (heading 4.1, line 149). Choose one term for the concept or define the link.
- "one-site binding" (line 13, line 292) vs "one binding site" (Table 2, line 147). Hyphenate consistently.
- "Kd" in running text (line 288: "*K*<sub>d</sub>") vs "K<sub>d</sub>" in tables. Mixed HTML subscripts and Unicode. Also "10<sup>0.15</sup>" (line 244) vs "10⁻⁸" (line 280) vs "10⁻⁷". Use one method for subscripts and superscripts.
- Formula/ion notation: "H⁺" (line 155, 167), "H+" in Figure 1 image, "NAD+" (Table 3) vs "NAD" (Table 5). Choose one form; Table 5 is a naming table, so "NAD" alone may be acceptable there, but state it.
- Gibbs energy units: kJ/mol (Figure 3 caption, line 224) and kcal/mol (Table 6, lines 290 and 292). Acceptable because the source units differ, but state it once.
- Temperature: "298.15 K" and "25 °C" both used; consistent style. Degree sign with a space before "°C" (line 296 "(20 °C)"). Consistent.
- Percent: "68 %" (line 25), "3 %" and "1 %" (line 282), "20 %" (Table 6). Consistent (space before percent sign).
- Numbers: thousands separators with commas consistently ("3,570", "4,456", "50,310", "18,601"). Decimal points consistent.
- Minus sign: "−" (Unicode minus) used for negative energies; consistent in the text reviewed.
- Hyphenation: "energy-generating" and "ATP-generating" consistent. "one-site" and "two-site" not present. "re-curated" (line 238) vs "recurated" in JSON note; use "re-curated" consistently.
- Heading capitalisation: all headings are in sentence case (for example "### 4.1 Metabolic model files that permit ATP synthesis without inputs", "#### 4.2.3 Eleven refused cycles"). Consistent. Run-in heads ("**Reader.**", "**Recon 1.**") are sentence case.
- Name spelling: "Recon 1" (text) vs "Recon1" (Lean namespace, Table 2) is fine (code). "libSBML" (text) vs "LibSBML" (reference title) is fine.
- Figure 1 vs image: the image labels read "Closed system: Gibbs energy never rises", the text (line 81) uses "Closed system". Acceptable.
- Figure 4 image label "alanine and glutamate dehydrogenases, transaminase" vs Table 5 "Alanine and glutamate dehydrogenases, alanine transaminase". Align.
- Table 5 row label "Glutamate dehydrogenases and glyoxylate reductases" vs image "glutamate dehydrogenases and glyoxylate reductases" consistent in case; the image uses lowercase for the cycle names and the table uses capitalised first word. Minor.

## (7) Square-bracketed markers

All markers are of the form [TO DO: ...]. None is flagged. Total: 19 markers.

1. Line 3: [TO DO: author to choose the final title; alternative: "Kernel-checked refusals ..."]
2. Line 9: [TO DO: author] (e-mail)
3. Line 9: [TO DO: author] (ORCID)
4. Line 106: [TO DO: re-measure size and build time at the released commit; ...]
5. Line 106: [TO DO: commit identifier]
6. Line 226: [TO DO: examine the simulation scripts in the S4 File of the article for changed bounds]
7. Line 303: [TO DO: state how the four rows were chosen]
8. Line 307: [TO DO: prepare the supplement from the earlier manuscript]
9. Line 327: [TO DO: read the three works in full and confirm this wording]
10. Line 329: [TO DO: list in the supplement all files tested, with the outcome of each]
11. Line 331: [TO DO: check conventions and units in the original articles for the five cycles refused at a factor 3]
12. Line 333: [TO DO: compare the four rows with the version of record and read the source articles in full]
13. Line 335: [TO DO: repeat this recomputation for the final list of cycles of equilibrium constants]
14. Line 363: [TO DO: author: decision on a courtesy notice to them]
15. Line 367: [TO DO: publish the commits that contain the examples of section 4 and this manuscript]
16. Line 367: [TO DO: add them, with the scripts that draw the figures, and deposit everything at Zenodo; DOI]
17. Line 371: [TO DO: author to confirm the last sentence before submission]
18. Line 406: [TO DO: reference not verified; the repository gives no official citation form]
19. Line 419: [TO DO: reference not verified; the source names no author and no year]

Numbered citations in square brackets ([1] to [45]) are citations, not markers, and are not listed.

## (8) Required statements

- Ethics: present (lines 361-363). Has one TO DO on a courtesy notice.
- Data accessibility: present (lines 365-367). Has TO DO markers on commits, scripts and the Zenodo DOI.
- Declaration of AI use: present (lines 369-371). Has a TO DO on the final sentence.
- Authors' contributions: present (lines 373-375), "B.D.:" only.
- Conflict of interest: present (lines 377-379).
- Funding: present (lines 381-383), "The author received no specific funding for this work." Conflict: the author's instruction in the coordinator's copy says funding is not to be stated. Royal Society Open Science requires a funding statement, so the author should confirm this wording before submission.
- Acknowledgements: present (lines 385-387). Checks:
  - The institute name is "D. F. Chebotarev Institute of Gerontology of the National Academy of Medical Sciences of Ukraine". The instruction said to check the correct formal name. Verify against the institute's own site.
  - The surname is spelled "Krasnienkov". The instruction spelled it differently ("Kransenkov" or similar). Verify the spelling with the person.
  - The text says "access to the Claude subscription". The instruction said the subscription is to Claude Science. Confirm the correct product name.

## Summary of items needing an author decision

- Funding statement versus the instruction not to state funding.
- Acknowledgement wording and the spelling of the institute and of the person's name.
- Removal of the unused reference n=29 from references_final.json.
- Unverified counts: the 4,013 records of the TECRDB-derived table (line 238), and the Table 6 contents of refs 34 to 37.
- Term choices: tolerance vs error factor; energy-generating vs ATP-generating; "refute" vs "refuse".
