# Spot check of the three tables of findings (iteration 2)

26 December 2026. Done by an AI assistant from the CSV rows only, without network access and without the archived full texts or the publishers' PDFs. "TRUE" means that the characters in the audited text disagree with each other. It does not mean that the publisher's version does.

**Method.** `random.seed(20261226)`, then `random.sample(rows, 60)`, separately for hrms_findings.csv (1,268 rows) and ea_findings.csv (671 rows). I read every sampled sentence whole, checked that the CSV formula and values are those of the sentence, and recomputed with my own code. For the binding table I took every row above the 2 kcal/mol limit, not a sample.

## Result

| Table | Checked | TRUE | FALSE | UNCLEAR | TRUE share, Wilson 95 % |
|---|---|---|---|---|---|
| Accurate mass | 60 of 1,268 | 58 | 1 | 1 | 96.7 % (88.6 to 99.1) |
| Elemental analysis | 60 of 671 | 56 | 3 | 1 | 93.3 % (84.1 to 97.4) |
| Binding, constant, more than 2 kcal/mol | all 76 | 76 | 0 | 0 | 100 % (95.2 to 100) |

UNCLEAR counts as not TRUE. The intervals treat rows as independent; the two samples cover 53 and 55 articles. The binding rows are a complete set, so their interval is only formal. The 42 constant rows at or below 2 kcal/mol and the rows that fail closure only were not checked.

**The accurate-mass sample looks better than the table is.** After the sample I searched both full tables by program for faults of these kinds. This found 61 accurate-mass rows (4.8 %) that a reasonable reading explains or moves below the flagging limit. None of them was drawn, which had a probability of about 5 %. It also found 23 elemental-analysis rows (3.4 %), including the 4 drawn. Correct the counts from the lists below, not from the sample shares.

## (a) Accurate mass

Readings tried: the formula as an ion and as a neutral molecule; one or two molecules; charges 1 to 4; adducts with H, Na, K, Li, NH4, Cl, Br, I, formate, acetate, trifluoroacetate and solvents; common losses (among them Cl, Br, F, OH, H2O, tert-butyl, Boc); with and without the electron mass; 10B, 37Cl, 81Br, 34S and 13C isotopologues; the average mass.

Sampled rows that are not TRUE:

- **H30693, FALSE** (average mass is legitimate here). C63H108B60O9, MALDI-TOF, printed 1658.148, exactly the average mass. The sentence claims neither high resolution nor an exact mass, and with 60 boron atoms an average mass is a natural choice.
- **H26980, UNCLEAR** (low-resolution instrument). C13H17FN4, printed 249.2993. The parsed found value, 249.1, comes from a single-quadrupole instrument, for which an average mass is appropriate. The average for [M+H]+ is 249.313, so the match is only to 0.014. The same calculated value is also printed for a TOF measurement in that sentence, where it does not fit.

Weakest TRUE rows: H19098 (off by 0.0156, 13 ppm); H28574 and H28277 (the formula is that of the protonated ion, the mass that of the Na and NH4 adduct); H18664 (the mass is that of the labelled [M+H]+, but the formula also contains Na). Eight TRUE rows (H38494, H06220, H00992, H03047, H06224, H07282, H22684, H22042) print an average mass in a sentence that says HRMS or HR-ESI-MS.

### Faults found in the full table, by kind

1. **Look-alike characters, 34 rows.** "CI" (capital i) or "C12" (digit one) stands for Cl or Cl2 but was read as carbon and iodine, or as twelve carbons.
   - 30 rows match to four decimals when read as chlorine: H36962 to H36986 (25 rows, PMC13806269); H05540, H05541, H05549, H05550 (PMC11318567); H32110 (PMC13357038).
   - 4 rows then differ by 0.0073 and belong in the band "0.0016 to 0.011, not pursued": H11956 to H11959 (PMC11847391).
   - H07257 has the same slip but then equals an average mass. It stays a finding and changes class; it is not among the 34.
2. **Boron-10, 25 rows.** H16101 to H16123 (23 rows, one article, PMC12150335) equal the printed formula taken as an anion with 10B, to four decimals. H16127 (same article) is [M-H]- with 10B, and H32759 is [M+H]+ with 10B. Section 2.2 says that ions with another isotope of boron are accepted, so the program does not do what the text states.
3. **13C peak of a large molecule, 1 row.** H17849, C100H128O36, [M+H]+. With 100 carbon atoms the peak with one 13C is the most intense one.
4. **Salt formula with the mass of the cation, 1 row.** H00765, C32H42N7OPF6, label [M+]; the mass is that of the cation without PF6-.
5. **Low-resolution data in the average-mass class, 41 rows.** This is a decision, not a parser fault. The sentence names UPLC-MS, LC-MS, GC-MS, a single quadrupole or MALDI-TOF and not HRMS: 23 rows in PMC12986465, 16 in PMC11439415, 2 in PMC13227497. H26977 and H26980 also quote a TOF value.
6. **Wrong class name, 7 rows, still findings.** "Br isotope 81 vs 79" is assigned to five formulas without bromine (H11681, H24105, H10510, H36527, H27600), and "Cl isotope 37 vs 35" to H06152 and H06175. The difference is a plain 2.00 in all seven, which suggests a digit.

Removing groups 1 to 4 (61 rows) leaves **1,207 statements in 563 articles**, 3.09 % of 39,008 (2.93 to 3.27). Removing group 5 as well leaves 1,166 statements in 563 articles, 2.99 % (2.82 to 3.16).

## (b) Elemental analysis

Standard atomic weights; salts and solvates included, and also tried absent, halved or single. My largest differences agree with the CSV column in all 60 rows.

Sampled rows that are not TRUE:

- **E08065, E08066, E08071, FALSE** (look-alike character). "CI" for Cl, all in PMC11847391. Read as chlorine, every percentage agrees to 0.00.
- **E10896, UNCLEAR** (element printed twice). "WC34H40F18N2O2W" has W at both ends, and both were counted. With one W all values agree to 0.00. The first W may be a stray symbol or part of a label.

If a wrong letter in the formula is itself counted as an inconsistency, the three FALSE rows become TRUE (59 of 60, 98.3 %, 91.1 to 99.7). The manuscript has to state its rule: table 5 currently shows C20H16CIN3 (E08066) as a finding.

Four TRUE rows are explained by the amount of solvate: E13071 and E09521 (values of the unsolvated compound), E08093 (hemihydrate), E10337 (monohydrate instead of dihydrate).

### Faults found in the full table: 23 rows in 9 articles

- "CI" for Cl, 9 rows: E08062 to E08069, E08071.
- "C1" or "C12" for Cl or Cl2, 8 rows: E03030, E03034, E08502, E08516, E12248, E12250, E14097, E17691.
- Zero for the letter O, 2 rows: E07211 ("N02") and, less certainly, E11639 ("O0S2", which fits as O2).
- W printed at both ends, 4 rows: E10896, E10897, E10898, E10901.

All 23 agree within 0.01 when read this way. E08070 and E08517 contain the same slip but still differ, by 3.61 and 5.00, and remain findings. Removing the 23 leaves **648 statements in 359 articles**, 3.63 % of 17,831 (3.37 to 3.92). Of the 23, 20 are now counted under "found agrees with the printed calculation, not the formula" and 19 under "no nearby formula", so both counts must be redone.

## (c) Binding tables

I recomputed RT ln Kd or -RT ln Ka from the printed cells and stated temperature (298.15 K if none). The 76 rows lie in 26 articles: 73 fail the constant only, and 3 fail both checks. All 76 printed ΔG values disagree with the printed constant in the printed units, so all are TRUE. Line numbers are those of itc_findings.csv, with the header as line 1.

| Explanation tested | Rows | Lines |
|---|---|---|
| Unit label (already recorded in the CSV) | 19 | 3-5, 26-28, 33, 34, 75, 76, 114-119, 120-122 |
| kcal read as kJ, no temperature stated | 6 | 40-45. Five agree at one temperature, 283 to 285 K; line 45 needs 321 K |
| kcal read as cal, plus the printed error of the constant | 1 | 91. In cal ΔG is -0.77 against -2.47 kcal/mol; Ka is 720 ± 1,000 M⁻¹ |
| nM read as μM | 1 | 83. Gives -6.94 against the printed -7.1 ± 0.3 |
| Entropy term added with the wrong sign | 14 | 6-11, 13-17, 97-99 |
| One digit | 1 | 101. Closure and constant both give -6.70; printed -2.7 |
| Exponent off by 100 | 2 | 132 (magnitude only; the printed sign is also positive), 140. May be chance |
| Mole-fraction standard state | 0 | |
| log K printed as K | 0 | |
| None of these | 32 | all others |

Three points for the text:

- **The sign group is a strong result that the manuscript does not report.** In these 14 rows the printed ΔH plus the printed -TΔS equals RT ln Kd within 0.05 kcal/mol; only the printed ΔG is off. The second row of table 10 (Kd = 12.2 nM, ΔG = -67) is one of them: -38.9 + 28.1 = -10.8, the value expected from the constant.
- **A conversion with 55.5 mol/L in the wrong direction** (RT ln(55.5 Kd)) comes within 0.3 kcal/mol of about eight rows. One is the H2A-H2B row of table 10 (-7.17 against the printed -7.1 ± 0.1). This is not a valid standard state and may be chance.
- **Five rows have a printed error larger than the constant** (33, 34, 43, 83, 91). In 33, 34 and 43 the printed ΔG is too negative and the lower limit of Kd is zero, so under the stated rule (interval widened by the printed errors) they should not fail. They are TRUE by their central values. The rule still marked TO DO in section 2.4 decides whether they count.

Faults in stored values, none of which changes a verdict:

- Lines 99 and 132 print a positive ΔG (95.8 kcal/mol and 26.31 kJ/mol), but the CSV stores a negative one. The true differences are 107.4 and 15.3 kcal/mol, not 84.2 and 2.7.
- Lines 18 and 19 were computed at 308 K, but the table note gives 338 K for these rows. The expected values become -9.67 and -9.79 kcal/mol.

## What to correct in the program

1. Accurate mass and elemental analysis: before parsing, also try CI, C1 and C1n as Cl and Cln, and 0 as O. Keep a finding only if no such reading fits, or count these rows separately as "wrong character in the formula".
2. Accurate mass: apply 10B to every ion and adduct reading. Allow one 13C when it gives the most intense peak. Allow the cation of a salt when PF6, BF4 or a similar anion is in the formula.
3. Accurate mass: assign an isotope class only if the element is in the formula. Set aside or label average masses from low-resolution methods.
4. Elemental analysis: when an element symbol appears twice, at the start and the end, try the formula with one of them.
5. Binding: keep the sign of ΔG, use the temperature of the row, and test ΔH + (-TΔS) against the constant.

## Sentences of the manuscript that would have to change

I read the abstract and section 3 as they stood at 17:34. The elemental-analysis numbers there (678, 366 articles, 3.80 %) are already older than the current table (671, 362). If the listed rows are removed, these sentences change. In the **abstract**: "1,268 of 39,008 calculated accurate masses (3.25 %; 569 of 2,601 articles) match the printed formula under none of about one hundred conventions" becomes 1,207, 3.09 % and 563, and "678 of 17,831 ... (3.80 %; 366 of 1,414 articles)" becomes 648, 3.63 % and 359. The sentence on found values still holds in direction, and the binding count of 118 is not contradicted. In **section 3.1**: "This leaves 1,268 twice-read findings in 569 articles", the last row of table 1 and its caption, and table 2 (the class without a reading loses 59 rows, the small-group and average classes one each, and H07257 moves to average masses). The counts 977, 685, 199 and 93 must be recomputed. "The class of average masses includes statements from work at low mass resolution" can now be given a number, 41 of 222. In **section 3.2**: the opening count, table 3, the paragraph beginning "In 544 of the 678 statements", table 4 and the text on it, the number with metals, and the "visible slip" row of table 5, which should be presented as a wrong character and not as an example of a finding. The TO DO on E03836 and E07426 is settled, because those rows are no longer in the table. In **section 3.3**: "agrees under no unit reading" (99, and 57 above 2 kcal/mol) stays correct as defined, but it should be followed by the 14 rows explained by the sign of the entropy term and by the one row (line 91) for which cal and the printed error together suffice. If the counts are not corrected, the text should at least say that about 5 % of the accurate-mass findings and 3 % of the elemental-analysis findings are known to come from look-alike characters, boron-10 and similar readings. Neither correction changes the main conclusion that a few per cent of the statements disagree with their formula.

## Rows sampled

Accurate mass, TRUE (58): H08364, H19098, H38494, H03162, H08393, H03806, H10457, H06220, H07382, H29150, H23216, H11694, H10038, H28830, H37799, H30440, H30369, H03804, H24274, H08351, H15305, H00992, H27989, H32488, H01538, H35665, H13642, H18664, H29345, H02330, H27464, H01103, H04464, H01873, H05252, H03047, H38233, H06224, H26150, H08436, H15243, H18123, H11702, H24773, H01542, H07282, H22684, H26711, H08367, H23773, H22673, H28277, H31363, H01107, H15541, H28574, H22042, H21554.

Elemental analysis, TRUE (56): E15700, E13255, E17740, E12088, E16310, E06244, E07087, E07500, E16620, E16621, E13071, E03251, E11176, E16469, E08317, E02350, E15958, E08212, E11931, E04894, E03385, E03861, E03945, E15273, E10621, E11426, E15278, E14406, E06685, E15628, E14377, E09521, E06760, E05210, E10457, E06605, E02539, E14506, E08093, E05910, E10946, E14251, E09308, E07309, E17167, E04352, E09582, E10337, E01164, E01263, E09105, E05209, E04448, E16993, E09367, E02135.
