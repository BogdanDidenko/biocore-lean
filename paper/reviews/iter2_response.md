# Response log, iteration 2

Format: reviewer | point | decision | what was changed or why not. "Facts" is paper_facts.md; "note" is the additional instructions for revision 2.

No analysis was run. Every new number comes from the final section of the facts file (A3, B3, C3, J-N) or its sections C-H, or from a review that shows its arithmetic (planned sample sizes, 310 of 1,802, 9 of 220). Worked out by hand from those: 910, 48, 41 findings with four or more elements, 3.3 % of 36,489, 2.86. "Two articles" for the 14 binding rows was read from itc_findings.csv.

Not checked: the examples of table 5 were not looked up in the final hrms_findings.csv and ea_findings.csv. None contains an element or character that the new readings affect, so they should still be findings; confirm by program.

## Methods referee

- methods | 0 old elemental-analysis numbers | accepted | Superseded by B3: 649 statements, 360 articles, 3.64 %; all dependent counts, tables 3 and 4, median 2.98, 87 with metals. Settled markers removed.
- methods | 0 marker for the independent recount of the masses missing | accepted | Added in 3.1, for the 1,197.
- methods | 1, 2.1 corpus: queries, order, conversion, undelivered articles | part | 7,611 of 7,633 stated; queries, filters, order and conversion TO DO; sizes of the two small sets not in the sources used.
- methods | 1, 2.2 list of readings, pattern, constants, m/z | part | New readings listed; supplementary table and m/z TO DO.
- methods | 1, 2.2 the 0.011 limit is the working threshold | accepted | Stated in 2.2.
- methods | 1, 2.2 exclusion of 149 qualified statements absent from Methods | part | Now in 2.2; written criteria TO DO.
- methods | 1, 2.2 class definitions and order | part | TO DO kept and widened to tolerances.
- methods | 1, 2.2 and 2.3 found values absent from Methods | part | The 10 ppm and 0.4 rules moved to Methods; extraction pattern not documented.
- methods | 1, 2.3 grammar of the two parsers | accepted | 2.3.
- methods | 1, 2.3 flow from 1,069 to the final number | part | 1,069, 697, then minus 19, 7 and 22; the step to 697 is a TO DO.
- methods | 1, 2.3 nearby-formula lists; 1,548 cannot be rebuilt | part | TO DO for the lists of molecules and amounts.
- methods | 1, 2.4 no controls for tables | accepted | 2.5.
- methods | 1, 2.4 are the 156 rows in the denominators; 2,523 in 9,394 | part | Both TO DO in 3.3.
- methods | 1, 2.4 other table rules (headers, errors, temperature) | part | TO DO on large errors widened; the rest needs the code deposit.
- methods | 1, 2.5 prompts, models, caveat rule | part | TO DO markers kept.
- methods | 1, 2.6 definitions for the comparison | part | TO DO: which fields count as changed, eligible records.
- methods | 1, 2.7 commit, scripts not public, findings withheld | accepted | Data accessibility says that the scripts are not yet in the repository and that individual findings cannot be checked; commit TO DO.
- methods | 2.1 Wilson intervals | accepted | Article-level intervals in 3.1-3.3 with the sentence on clustering; not in the abstract. Intervals cover sampling variation only: stated.
- methods | 2.1 "either finding" has no denominator | accepted | No rate is given.
- methods | 2.1 no interval for 11 of 26 | accepted | None given.
- methods | 2.2 clustering | part | Article rates called growing with statements per article; bootstrap not run.
- methods | 2.3 eligible denominator | part | 3.3 % of the 36,489 without isotope label; a full count of eligible statements is not available.
- methods | 2.3 second reading worse on flags than on controls | accepted | 3.1: 310 of 1,802 against 9 of 220.
- methods | 2.4 equality claimed | accepted | "No difference was detected" in abstract, 1.5, 3.5; intervals and exact tests of fact H; 1.4-fold sentence removed; the lists of 25 and 8 called uninformative.
- methods | 2.4 baseline of eligible records | part | TO DO in 2.6; needs a count that does not exist.
- methods | 2.4 risk ratios and power | declined | Not in the binding facts; intervals and p values carry the message.
- methods | 2.4 four overlapping lists | accepted | 2.6.
- methods | 2.5 chance level too easy | accepted | Now "unrelated percentages", not a chance level; recomputation and harder comparison TO DO.
- methods | 2.6 ratio of average masses | accepted | About fourteen times; units of the two counts named.
- methods | 2.6 table of cycles over windows and f | part | Needs a run; TO DO on pH in 4.5 kept.
- methods | 3.1 "binding calorimetry" | accepted | "Binding tables".
- methods | 3.2 base of the found-value statement | part | Bases given in 3.1 and 3.2; abstract kept short.
- methods | 3.3 definition of a finding per check | accepted | Definition refers to the rules of 2.2-2.5.
- methods | 3.4 "refused" for program results | part | Word kept, but defined: sixteen are theorems, all others program results.
- methods | 3.5 meaning of the factor 1.5 | accepted | 4.5 reworded; the abstract keeps the short form.
- methods | 3.6 operative limit | accepted | 2.2.
- methods | 3.7 "as we read it" | accepted | "As transcribed" in abstract, 4.1 and 6.
- methods | 3.8 "no more often" | accepted | Removed.
- methods | 3.9 rules added after inspection | accepted | Section 5.
- methods | 4 validation plan | accepted | 300 and 250 findings (the referee's formula with N = 1,197 and 649 gives about 292 and 242 at 0.90), all 142 rows, unflagged and excluded groups, independent recalculation, hand search, frozen code. All TO DO. validation_plan.md still says 200 and 150 and was not in my remit.
- methods | 5 ranking of the markers | accepted | Used below.

## Spot check

- spotcheck | look-alike characters, boron-10, carbon-13, salt cation, repeated symbol | accepted | Readings listed in 2.2 and 2.3; final counts of the pipeline (71 and 22 removed, not 61 and 23).
- spotcheck | rule for a wrong character must be stated | accepted | General rule at the start of section 2.
- spotcheck | C20H16CIN3 in table 5 | accepted | Row removed; shown in section 2 as an accepted reading.
- spotcheck | low-resolution data among average masses | accepted | 41 of 218 in 3 articles, kept and explained.
- spotcheck | wrong isotope class names | part | Class row now "small group or small fixed difference"; the five cases not described singly.
- spotcheck | 14 rows with a consistent constant, enthalpy and entropy term | accepted | 3.3, as the checker's result, with TO DO.
- spotcheck | one digit, nM as μM, six rows in kJ | accepted | 3.3.
- spotcheck | row where cal plus the printed error suffices | part | Not in the facts file; covered by the TO DO on errors larger than the constant.
- spotcheck | 55.5 mol/L in the wrong direction | declined | The checker calls it possibly chance; it would be a guess about a named article.
- spotcheck | errors larger than the constant | part | TO DO in 2.4 now asks for the effect on the counts.
- spotcheck | faults in four stored values | accepted | Section 5, with TO DO for the deposited table.
- spotcheck | program corrections | part | Results used; I did not touch the code.
- spotcheck | sentences to change | accepted | All rewritten with final numbers.

## Integrity

- integrity | headline A, flags stated as facts | accepted | "As transcribed" in the abstract; article shares removed from the abstract and qualified in 4.1; conclusion changed.
- integrity | headline B, theorem and refutation | accepted | Premises named in abstract, 1.5 and 6; "refutation" gone; "refused" defined as a property of numbers and premises, never of an article.
- integrity | headline C, elemental analyses | accepted | Abstract sentence, heading, first sentence and ending of 4.3 rewritten; plain list of ordinary explanations; "no conclusion" sentence removed.
- integrity | runner-up, cycles | accepted | Unrecorded conditions named in abstract and conclusion.
- integrity | runner-up and item 6, curators | accepted | Reworded; "not designed to test our checks" added.
- integrity | 2.1 item 1 introduction | accepted | Reworded.
- integrity | item 2 Hartgerink | accepted | Sentence and reference deleted.
- integrity | item 3 Chirico | accepted | "Significant problems".
- integrity | item 4 openTECR | part | Sentence kept so that prior practice is credited; TO DO for a source or the curators' agreement.
- integrity | item 5 fitting | accepted | Reworded.
- integrity | item 7 likely source | accepted | Reworded as a pattern.
- integrity | items 8-10 "slip", order of causes, "another compound" | accepted | Changed.
- integrity | items 11-13 sentences in 4.3 and 4.4 | accepted | Removed; 4.4 no longer reconstructs named rows.
- integrity | items 14-18 | accepted | Changed; 16 as proposed.
- integrity | 2.2 table 5 can be traced by search | part | Not anonymised (not required by the brief); caption says not compared with the publisher's version.
- integrity | 2.2 internal identifiers | accepted | Removed.
- integrity | 2.2 table 7 names sources | accepted | Caption and 3.4.
- integrity | 2.2 public repository | part | The statement now says what is public; the release decision is the author's.
- integrity | 2.3 row 2 should be removed | declined | The note keeps all five rows; the sequential model is stated, and the caption says that only the printed ΔG cell is off.
- integrity | 2.3 caption: compared, contacted, not claimed, how chosen | accepted | Caption, with TO DO.
- integrity | 2.3 cells verbatim with headers | part | Caption says that printed cells are shown; full transcription belongs to the comparison (TO DO).
- integrity | 2.3 bound -15.57 rounded inwards | accepted | "About -15.57" (fact N).
- integrity | 2.3 which source table | accepted | 3.6.2.
- integrity | 2.3 keep table 10 out of circulation | declined | The rows are already public test cases; decision of the author.
- integrity | 3.1 novelty claims 1, 3, 5, 6, 7, 9 | accepted | "We found no published count" wording; "in TECRDB"; unsearched fields added.
- integrity | 3.1 arXiv preprints without authors | part | TO DO kept in the reference list.
- integrity | 3.2 Kandioller, Olsson | accepted | Described as in prior_art_round2.md.
- integrity | 3.2 second kind of reading mark | declined | The note keeps "(not read in full)".
- integrity | 3.2 Du, Christmann year | part | Du TO DO kept; Christmann follows the verified record (2024).
- integrity | 4.2 title | part | Scope (open-access texts, enzyme cycles, consistency) added; main title kept.
- integrity | 4.3 abstract | part | Most elements adopted; curator sentence kept as "no difference was detected"; unit-label count left to table 6.
- integrity | 5.1 ethics | part | Identifiable authors named; opinion before contact, procedure and text-mining terms TO DO.
- integrity | 5.2 data | part | As above; excluded items, prompts and outputs added to the deposit TO DO.
- integrity | 5.3 AI use | part | Spot check, same provider and what the author must verify added; the final statement is the author's.
- integrity | 6 priority list | part | Text points done; comparison, reading and contact are TO DO.

## Copy-editing

- copy | 1b reference details | part | TO DO markers kept where the record is incomplete.
- copy | 1d table 10 DOIs not in the verified list | part | Brief rule 3 allows these rows; the caption calls them sources of data.
- copy | 2a order of tables 5 and 9/10 | accepted | First citations now in order.
- copy | 2a "first two classes" | accepted | "First two rows"; first row renamed "No relation found".
- copy | 2a one-digit remark | accepted | "Within 8 ppm".
- copy | 2a 142 against 148 | accepted | Six rows fail both checks (table 6 caption).
- copy | 2a pH of cycle 199 | accepted | Table 7 caption.
- copy | 2b figures not cited | part | Figures do not exist yet; TO DO.
- copy | 2e 73.5 and 2.87 | accepted | 73.4 and 2.86.
- copy | 2e about fourteen times | accepted | 4.2.
- copy | 2e the 181 statements in between | accepted | 2.3.
- copy | 3 abstract length | accepted | 198 words by hand count with the placeholder; 199 if a 14-word sentence replaces the last sentence and placeholder.
- copy | 4 language, 25 items | part | Applied where the sentence survives; 2, 7 and 13 replaced by wordings that follow the other reviews; 22, 23 and 25 need no change; 24: the rule stays in Results.
- copy | 5 undefined terms | part | Haldane relations, Wilson interval, SHA-256, ionic strength and Cohen's kappa explained.
- copy | 5 capitals, K_d notation, sulfate | declined | Lower case is used consistently; subscripts are left to typesetting; "sulfate" is the IUPAC form.
- copy | 6 [M+H]+ brackets | declined | Standard notation.
- copy | 7 "may describe different species" | accepted | Removed.

## Length

Repetition was cut in 2.1, 3.6, 4.1, 4.4-4.6 and 5, but the additions asked for (spot check, intervals, further readings, two parsers, binding relations) are longer, so by estimate the main text is a few hundred words longer. It was not measured.

## Remaining [TO DO] markers

Block submission:
- validation against the publishers' versions (abstract, 2.8, 4.1, 4.2 on the 218 average masses, 4.6, 5);
- independent recount of the 1,197 accurate-mass findings;
- table 10: comparison with the version of record, reading of the articles, contact with authors, how the rows were chosen;
- ethics opinion, procedure for notice and reply, text-mining terms;
- the author's review of findings, AI declaration and responsibility;
- works not read in full; source for the openTECR practice; missing reference data (three Lean preprints, Du, Manoj, Simons, two TECRDB releases);
- deposit of scripts, data, prompts and outputs; Zenodo DOI; library commit; release policy; corrected binding table;
- written caveat rule with repetition by two people; criteria for the 149 qualified statements; model identifiers and dates;
- query strings, filters, order of hits, text conversion; table of readings and m/z; class order;
- co-authors, department and e-mail, contributions, competing interests, funding, acknowledgements.

Need a program run or a look at the code:
- losses from 1,069 to 697; lists for the nearby-formula test; unrelated-percentage comparison on the 649 and a harder one;
- relations in the binding rows; 336/83 sign count; 2,523 within 9,394; the 156 rows in the denominators; errors larger than the constant;
- one remaining control; comparison limited to eligible records and fields counted as changed; kinds of change;
- cycles with corrected pH; rate by readings and tolerance; findings per article; molar mass as arbiter.

Presentation: figures 1 to 3; table of articles by year and publisher.
