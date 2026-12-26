# Response log, iteration 1

Format: reviewer | point | decision | what was changed or why not. Table numbers are those of the revised manuscript (new: table 5 examples, table 8 suspect lists; binding is now table 6, cycles 7, premises 9, rows 10).

No analysis was run for this revision. Only the corrected program numbers of paper_facts.md were used. Values worked out by hand from printed or deposited numbers: Wilson intervals (table 8), spreads (table 7), the recalculated values of table 5, 36,489 and 3.5 %, the remainder 93, and the bounds 2.87 and 73.5.

## Found during the revision (not in the facts file)

The corrected ea_findings.csv (678 rows) still contains two rows that the referee listed as false positives. By hand, E03836 (C18H19N3O3S·0.7H2O) gives C 58.43 against 58.42 printed, and E07426 (5.15 CF3CO2H, 0.25 H2O, 1 C4H10O) gives C 38.62 against 38.62 printed. The number 678 was not changed; a [TO DO] stands in 3.2. Only about 125 of the 678 rows were looked at, so there may be more.

## Referee

- referee | M1 parser false positives | part | Corrected counts used everywhere; selenium, decimal subscripts and spaced exponents given as handling rules (2.2-2.4); section 5 says that these rules were added after inspection. Independent recomputation not done: TO DO in 2.8. Two residual rows: see above.
- referee | M2 second reading does not test interpretation | accepted | "Confirmed" replaced by "twice-read finding"; 2.5 and 5 say what the second reading cannot detect; 2.8 names interpretation; independent recalculation put into the validation TO DO; failed control TO DO.
- referee | M3 unit readings | part | New unit counts (7, 6, 3, 3; 99 without). The six rows of the table without temperature stay among the 99, as in the program, but 3.3 says that they fit kJ over 273-323 K.
- referee | M4 stated rules differ from applied rules | part | Rules rewritten as coded, unequal strictness stated. One common threshold needs a rerun: not done. TO DO for errors larger than the constant.
- referee | M5 rule for condition windows | part | Rule stated in 2.6; cycles 117 and 183 with their gaps, spread per cycle and loss of power in 3.4. Variant with one value per laboratory not run.
- referee | M6 pH window and tolerance | part | Factor of about 2 stated with the result; only four cycles called robust; "likeliest reason" removed; shared sources listed. pH correction is a TO DO; smallest set of records to remove not computed.
- referee | M7 interpretation of the elemental analyses | part | 4.3 rewritten around ordinary causes, both quoted sentences deleted, "resolved" replaced by "a nearby formula fits". Slip and one-element counts, molar mass as arbiter and harder null: TO DO.
- referee | M8 rate depends on the readings | part | 2.2 and 4.2 say that a contradicted ion label passes; rate over judged statements given; rounding explanation removed. Cumulative and tolerance tables: TO DO.
- referee | M9 classes asserted too firmly | part | Classes described as arithmetic relations; cautions for one-digit and average-mass classes; ion label named as a source. Reclassification not run.
- referee | M10 clustering and uncertainty | part | "In this corpus"; non-independence and repeated rows stated; denominators in the abstract. Bootstrap and distributions: TO DO. Duplicates kept, as counted by the program.
- referee | M11 "pre-registered" and power | accepted | Now "fixed in advance", local hash, not registered; lists defined; counts and intervals; 1.4-fold increase not excluded; inference on causes removed. Kinds of change: TO DO.
- referee | M12 value of the proofs overstated | accepted | Inequality comes first in 3.6.1; 4.6 says that it can be checked by hand; 20,632 removed; examples two and three shortened to one paragraph.
- referee | M13 five named articles | part | The brief allows these five rows. Neutral caption with explanations not excluded, model noted for the sequential row, 4.4 reduced to arithmetic, findings withheld until validation. Comparison, reading and contact with authors: TO DO.
- referee | M14 absence claims on unread papers | part | "No published count" wording; the claim that Olsson et al. gave no count removed; unsearched fields listed; reading TO DO. The marks stay because the brief requires them.
- referee | minor 1 title | accepted | "Printed numbers that disagree".
- referee | minor 2 abstract | part | Denominators given; "no finding compared with the publisher's version". AI role left to 2.5 and the declaration (200-word limit).
- referee | minor 3 charges and tolerance | part | Settled from the facts file; whether the tolerance applies to m/z is a TO DO.
- referee | minor 4 calorimetry overlap | accepted | 2.1.
- referee | minor 5 limits 0.06 and 0.31 | part | Stated as our choice; count at 0.4 not available.
- referee | minor 6 remaining 49 and controls | accepted | 26 and 22 (corrected set); 130 controls, 126 read by the strict parser.
- referee | minor 7 0.4 against 0.31 | accepted | 3.2.
- referee | minor 8 2,523 within 9,394 | part | Not settled by the sources: TO DO.
- referee | minor 9 opposite-sign rows | accepted | 336 rows in 83 articles, taken out of the table, not counted as findings.
- referee | minor 10 denominator in the caption | accepted | Table 1.
- referee | minor 11 pH span of cycle 199 | part | Span in 3.6.1; the premise of one common condition is in table 9.
- referee | minor 12 judgement and false alarms | accepted | Sentence deleted; false alarms in 4.7.
- referee | minor 13 manipulation wording | accepted | Removed from 1.2.
- referee | minor 14 who assessed the caveats | part | AI assistant named; prompts, dates and identifiers TO DO; same vendor visible in the declaration.
- referee | minor 15 versions | part | Lean and Mathlib given; commit TO DO.
- referee | minor 16 grid of 0.05 | accepted | 2.6 and 3.4.
- referee | minor 17 references | part | Grubner corrected; missing authors and titles are not in the sources: TO DO.
- referee | minor 18 human responsibility | accepted | Declaration says that the author has not yet reviewed individual findings; TO DO for the final wording.
- referee | minor 19 style of 3.6.1 | accepted | Heading and "for ever" replaced.
- referee | section 4, smaller article | declined | Scope is the author's decision; binding and cycle parts were shortened.

## Numbers

- numbers | 1 scope in the abstract | accepted | Statement on 10,335 articles removed; 2.1 gives 7,611 and 10,335.
- numbers | 2 calorimetry queries | accepted | 2.1.
- numbers | 3 closure limit unit | accepted | 2.4.
- numbers | 4 opposite-sign rows | accepted | 336 in 83, with TO DO.
- numbers | 5, 6 unit readings | accepted | Corrected counts in table 6 and 4.4.
- numbers | 7 H2A-H2B row | accepted | -9.5.
- numbers | 8 record count | accepted | 4,013 and 3,959.
- numbers | constant rule | accepted | Two conditions stated separately.
- numbers | definition of "confirmed" | accepted | Both rules as coded (2.5).
- numbers | cycle rule | accepted | 2.6.
- numbers | four suspect lists | accepted | Definitions in 2.6, names in table 8.
- numbers | pre-registered; Grubner; tolerance wording; HRMS variants | accepted | Changed.
- numbers | -15.572 rounded inwards | declined | Facts file item 9 fixes -15.57.
- numbers | exact query strings | part | TO DO kept; the reviewer places them in notebook cells 40 and 118.

## Reader

- reader | 1 main message comes late | accepted | Abstract, end of the introduction's first paragraph, start of 4.1.
- reader | 1 contributions without results | accepted | 1.5.
- reader | 1, 7 three-law framing | accepted | Laws moved to 2.6.
- reader | 1, 6 "not read in full" marks | declined | Required by the brief until the works are read; the longer process note was removed.
- reader | 1, 5.1 worked examples | part | Table 5; no example of transposed digits.
- reader | 2 terms in the abstract and "refusal" | accepted | "Conventions"; bounds "declared by us".
- reader | 2 corpus arithmetic, order of hits, years, journals | part | Rounds explained; order and corpus table TO DO.
- reader | 2 list of adducts, m/z, ppm, class order | part | Rule on ion labels explained; table, m/z, class order and ppm rate TO DO.
- reader | 2 H+/Na+ exchange class | part | Group list removed until recounted.
- reader | 2 isotope labels | accepted | Ordinary labels named.
- reader | 2 "qualifies the value" example | declined | No example in the sources that were read.
- reader | 2 largest class unexplained | part | Example added; distribution TO DO (figure 2).
- reader | 2 average-mass class | part | Caution in 3.1 and 4.2; mass distribution not available.
- reader | 2 remaining 294 of 1,022 | accepted | Now 199 without a found value and 93 that differ.
- reader | 2 checks by eye only in section 5 | accepted | All in section 5, with who made them.
- reader | 2 elemental-analysis losses, metals, 659, several candidates | part | Metals, 659 and "possible, not established" explained; losses not itemised in the sources.
- reader | 2 the other 94 unresolved | accepted | 4.3 covers all 395.
- reader | 2 binding rules, headers, non-ITC values | part | Three limits explained; scale factors named in section 5; rule for caveats TO DO.
- reader | 2 path from 9,394 rows | part | Flow diagrams TO DO.
- reader | 2 distinct articles with any finding | accepted | 142 rows, 59 articles.
- reader | 2 cycles: distinct, windows, n-th root, grid, age of data | accepted | 2.6 and 3.4; codes said to begin with the year.
- reader | 2 3,943 against 3,959 | accepted | Different releases, stated.
- reader | 2 do the cycles also fail in the original release | declined | Not in the sources; not claimed.
- reader | 3.1-3.3, 3.5-3.9 headline risks | accepted | Title, abstract, "twice-read", "fail" for "violate", 4.1 reordered, sign rows out of the table.
- reader | 3.6 median statements per article | part | Not available; TO DO in 4.1.
- reader | 3.4 insinuation in 1.2 and 4.3 | accepted | Rewritten.
- reader | 3.10 table 10 | part | As referee M13.
- reader | 3.11-3.16 loop heading, cycles, curators, classifier, "unsuitable", open access | accepted | Reworded; no comparison with subscription journals.
- reader | 3.17 release policy | part | Policy proposed; author must confirm.
- reader | 4 proof section | accepted | What the kernel guarantees comes first; premises table before the example; one-line inequality; composition numbers and theorem names removed; factor 2 and factor 4 explained; temperature bound explained.
- reader | 4 why 1.5 | part | "No special standing"; other factors given.
- reader | 5.2-5.10, 5.12 further figures and tables | part | TO DO markers for the main ones; not made.
- reader | 5.11 table of the comparison | accepted | Table 8.
- reader | 6 tool for authors | declined | No such tool is documented in the sources; nothing promised.
- reader | 6 sentence format, solvates, handling of flags | part | 4.7; machine-readable deposition left out for length.
- reader | 7 cut the prior art | part | 1.1 and the end of 1.3 shortened; references kept.

## Language

- language | list 1 (68 sentences) | part | Applied where the sentence survives; many were rewritten or deleted for other reasons. Not used: 11 (order of years not in the sources), 28 (the row must exceed each limit), 49 (numbers removed).
- language | list 2 terms | part | First law, ITC, NMR, ppm, pMg, openTECR, TECRDB, nominal mass, dimer, "parsed", "calculated" and one name for the second reading done. ΔG symbols removed from the abstract.
- language | list 3.1-3.6, 3.8, 3.9 | part | Done, except table 9: its records are those of the eleven theorems, so table 7 is the right reference.
- language | list 3.7 cycle 66 has the glutamate reaction | declined | Cycle 66 contains a different, combined reaction; the text now says "with NAD".
- language | list 3.10 subscripts, 3.16 DOI form | declined | Left to typesetting.
- language | list 3.12 capital in "table" | declined | Lower case used consistently in the text.
- language | list 3.11, 3.13-3.15, 3.17, 3.18 | part | Group list removed; closure gaps to three figures except 1,746; author names wait for the full records.
- language | list 4 filler and hype | accepted | Removed or reworded.
- language | list 5 abstract | part | Rewritten with corrected numbers; about 195 words by hand count.
- language | list 6 headings, captions, references | part | Title, headings, first-column labels and captions done; numbered references and preprint form left to final formatting.
- language | list 7 leftover notes | part | Process notes and plan file name removed; the reading note for table 10 is kept because the brief requires it.

## Remaining [TO DO] markers

Need the author: co-authors, department and e-mail; ethics opinion; release policy; Zenodo DOI; AI declaration; contributions; competing interests; funding; acknowledgements.

Need checking against the publisher or reading: validation (abstract, 2.8, 4.1, 4.2 average masses, 4.6, 5); the five rows of table 10; works not read in full; Hartgerink criticism; source for the openTECR practice; missing reference data (three Lean preprints, Du, Manoj, Simons, two TECRDB releases).

Need the program or code: E03836 and E07426 and a recount of tables 3 and 4; median difference on the 678; chance level and harder comparison; small groups and typing slips; slip, one-element and molar-mass counts; 336/83; 2,523 within 9,394; rows whose error exceeds the constant; one failed control; m/z; class order; rate by readings and tolerance; intervals by article; Wilson intervals; pH allowance for cycles; kinds of change in the re-curation.

Need documents or figures: query strings and order of hits; rule for caveats and repetition; prompts, dates and model identifiers; library commit; list of readings; corpus table; figures 1 to 3.
