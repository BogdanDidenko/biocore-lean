# rc_plan: testing the BioCore verification language on real published biology cases

Repository under test: BioCore, biocore-lean `main` at commit 764fcec (kernel unchanged; cases go in a new
folder `BioCore/Cases/` of a local clone; nothing is pushed).

## 1. What is tested

The product is the language. Papers are test inputs. Each case asks: given a formal claim printed in a
published biology paper, does the language return the right verdict?

- **impossible**: a compiled theorem that the claim, as printed, is false (only `propext`, `Quot.sound`,
  `Classical.choice`; no `sorry`, no `native_decide`).
- **not refuted**: the claim was translated and checked; it is consistent (proved or checked by `decide`).
- **not expressible**: the claim cannot be stated with the existing kernel and library; the file records the
  reason and the smallest extension that would be needed.

## 2. Pools and initial target sizes

| Pool | Content | Expected verdict | Target |
|---|---|---|---|
| A | published claims believed correct, translatable | not refuted | 10 |
| B1 | published claims later corrected or refuted where the printed error is formal (formula, mass, charge, sequence, variant, primer, frame, reaction stoichiometry, model) | impossible | 10 |
| B2 | sample of later-refuted, retracted or corrected biology results chosen WITHOUT regard to error type | mostly not expressible | 15 |

B2 measures how much of the real error spectrum the language covers; B1 measures whether it detects the
errors it should cover. The two are reported separately; a detection rate is never computed on B1 alone.

## 3. Selection criteria

All pools: a real publication with a DOI resolved in this session; biology or biochemistry; the claim is
located (table, figure, section) and quoted under 20 words; every value used comes from the paper or a
resolved database record (ChEBI, Rhea, UniProt, RefSeq or MANE, BiGG or BioModels) with release or version.

- **A**: the claim is one of: reaction equation or stoichiometry; molecular formula, charge or calculated
  mass; isotope-label count in a tracer experiment; a statement that a published network or model cannot
  (or can) make a compound; coding length, protein length, residue at a position, variant description
  versus reference; frame effect of an edit; cysteine or disulfide count; membrane topology; amplification
  fold versus cycle number; units of a reported constant; primer or probe versus stated target.
  Preference for widely used reference facts (e.g. TP53 R175H, CFTR F508del, HSA disulfides, a curated
  model) so that "correct" is not in doubt.
- **B1**: an erratum, correction, retraction notice, published model audit, nomenclature audit or public
  comment thread that names a concrete formal error in a printed claim, with the original printed value
  recoverable (original version of record, or quoted in the correction).
- **B2**: retraction or correction notices and replication failures in biology, drawn from searches of the
  Crossref metadata (including the Retraction Watch records) and PubMed publication types, taken in the order
  returned, not selected by error type. Reason recorded from the notice.

## 4. Sources to search

Crossref REST API (works, update-type correction / retraction, Retraction Watch relations); PubMed
E-utilities (publication types Erratum, Retraction of Publication, Published Erratum); Europe PMC full-text
search for open-access text; publisher pages for notices; BiGG Models and BioModels for model files;
UniProt, NCBI nuccore (RefSeq) and MANE, ChEBI, Rhea for identifiers. Published audits of metabolic models
and of variant nomenclature are used as pointers to concrete cases. Comment threads are used only if they
name a concrete, checkable formal error.

## 5. Blinding for Pool B

Case collectors write the original claim (quote, location, values, identifiers) in one file and the
refutation (DOI of the correcting or refuting work, stated reason) in a separate file. The lead reads only
the claim file, records "translatable: yes/no, axiom or lemma" for every Pool B case, saves that decision
table (rc_translatability.csv) BEFORE opening the refutation file, then runs the checks, then compares.
A translation is never changed after the outcome is seen; a wrong translation is recorded as a translation
error.

## 6. Translation rules (claim -> BioCore statement)

| Claim type | Statement | Library part |
|---|---|---|
| reaction equation | the formal sum is (not) `Balanced` over elements and charge | Conservation (C), ChEBI formulas |
| formula of a neutral closed-shell molecule | valence sum parity | Parity |
| calculated m/z | equals `wsum monoMass` of formula and charge, to printed decimals | Masses, Conservation |
| label count in tracer product | labelled atoms in product ≤ labelled atoms reachable from labelled input | Conservation (label weight) |
| network or model cannot make X | integer certificate y with y·S_j ≤ 0 on every allowed reaction and y·X > 0 | Certificate |
| model makes X from nothing (claim of consistency refuted) | explicit flux vector, checked by `decide` | Conservation sums / Certificate data |
| residue at position, variant vs reference | decode of the reference CDS; reference residue; one-substitution reachability | Code (G) |
| frame effect of an edit | 3 ∣ d | Frame |
| disulfides with n cysteines | 2·bonds ≤ n, parity | Parity |
| membrane topology | sides of termini versus number of crossings | Topology |
| fold after c cycles | fold ≤ 2^c | Amplification (P) |
| units of a constant | dimension vector equality | Dimension (D) |
| primer / probe versus target | primer equals a substring of the target or of its reverse complement | Duplex + list search |
| component absent, process reported | reachability in the declared step set | Firing (kernel 0.2), only with a declared boundary |

Boundaries (closed system, declared inputs, exact-match rule for primers, fully paired duplex) are written in
each case file. Claims whose falsity would need statistics, images, kinetics, free energies or biology
outside the axioms are "not expressible".

## 7. Scoring and outputs

rc_cases.csv (all cases with source fields), rc_translatability.csv (pre-registered Pool B decisions),
rc_results.csv (pool, DOI, claim, identifiers, axiom or lemma, translatability decided in advance, verdict,
expected verdict, match, notes), rc_report.md (false alarms in A; detections, misses and not-expressible in
B1 and B2; error kinds covered and missed; ranked list of extensions; what was not done),
rc_cases_lean.tgz (BioCore/Cases/).

## 8. Constraints

Light work only on this machine (Lean builds, small API queries, one or a few model files of a few MB).
Query terms only to outside services. No push. An unanswered approval or a content-safety refusal stops that
step and is reported. Pools smaller than target, papers without full text and skipped cases are declared.
