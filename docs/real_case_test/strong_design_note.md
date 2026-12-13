# Design note: did the case-file helpers break the rigour of the strong form?

Date 2026-12-13. Subject: `BioCore/Cases/` of the real-case test (rc_report.md), library biocore-lean at 764fcec.
Nothing in the repository or in the case files was changed for this note; nothing was pushed.

Scope rule applied (project decision, 2026-12-13): the library is only about strict proofs down to the level of
chemistry. Notation conventions, errors in text and string matching are out of scope, and are not a layer
to build.

## 1. Answer in short

1. **No Lean theorem in the case files is false.** Each one compiles on standard axioms, and the facts hold
   up under the checks added for this audit (section 2.3).
2. **The verdict labels over-claim.** Of the 9 "impossible" verdicts reported, 7 are not
   strong-form verdicts: 5 (B1-02, B1-04, B1-05, B1-06, B1-08) are carried by a convention written in the
   case files (range notation, exact string match), and 2 (B1-03, B1-10) are code-table facts
   about the consistency of printed text. Nature forbids nothing in any of the seven.
3. **"8 of 12 detected" over-claims the strong form.** Under the scope rule, 1 of the 12 Pool B1 cases is
   in scope (B1-01, ion masses), and it was detected. The other 11 are out of scope.
4. **The two in-scope "impossible" verdicts (A06, B1-01) stand, with a narrower reading.** Each says that a
   printed mass is not the mass of the stated ion. The margins are large against any rounding question
   (0.00058 u for A06, 2.01 u for B1-01). Both refute a printed calculated or assigned number, not an
   experimental result.
5. **The test has not yet exercised the core claim of the strong form.** No case showed that a reported
   experimental result could not have happened. The collection found no
   isotope-label, reaction-stoichiometry, formula, charge or model error at all (declared by the B1 collector).
6. **The helpers did break the library's own discipline.** The kernel already pairs each Bool check with a
   proved equivalence (`balancedB` with `balanced_of_check` / `check_of_balanced`, `Core.lean` 113-128). The
   case files did not follow it.

## 2. Audit

### 2.1 Per case (23 case files with theorems; the 22 "not expressible / not run" files have none)

| Case | Reported | What Lean proved | Helper or assumption the verdict leans on | Chemistry scope | Re-grade | Over-claim |
|---|---|---|---|---|---|---|
| A01 | not refuted | decoding the TP53 CDS with base 524 set to A gives the protein with residue 175 set to H | `List.set` stands for "c.524G>A" (notation rule written in the case file) | no | out of scope: code table and notation, not chemistry | no (fact holds) |
| A02 | not refuted | CFTR CDS decodes to the UniProt protein; removing bases 1521-1523 gives the protein without residue 508 | take/drop stand for the deletion notation; transcript assumed (none printed); data not in a data module | no | out of scope: code table and notation | no (fact holds) |
| A03 | not refuted | mature albumin string has 35 letters C; 2*17 <= 35; 2*b != 35 | String instead of kernel `List AA`; library Parity lemma not used; reading of the sentence chosen by hand | yes | in scope in principle (disulfide = covalent pair of cysteines), not rigorous as written | no |
| A04 | not refuted | 7 crossings from outside end inside; annotation list alternates | `alternates` has no specification lemma (this one is in the pushed library) | no | out of scope under the strict rule (membrane geometry, not chemistry) | no |
| A05 | not refuted | printed calcd 404.17038 rounds to the monoisotopic mass of C21H26NO7(+) | `RoundsTo5` defined locally; slack justified in prose only; ion formula written by hand | yes | in scope: mass of an ion from isotope masses and charge | no |
| A06 | impossible | printed calcd 463.3060 does not round to the mass of C27H43O6(+), 463.305416 u | `RoundsTo4` imported from a Check file; slack justified in prose only; ion formula written by hand | yes | in scope; stands as "printed calculated value is not the mass of the stated ion" (a printed number, not an experiment) | no; label should not read as "the experiment could not have happened" |
| A07 | not refuted | kcat/KM has the dimension of the printed column unit | holds for every paper with these headers: checks the labels, not the values | no | out of scope under the strict rule (metrology); near-vacuous as a test | no |
| A08 | not refuted | `isInfixB fwd gapdh = true`, same for the reverse partner | isInfixB had no specification lemma; exact match is a convention; version of the accession assumed | no | out of scope: string match convention | no (fact holds; spec lemma proved afterwards) |
| A09 | not refuted | the printed hexokinase equation is `Balanced` with ChEBI formulas and charges | species data imported from a Check file, not a data module | yes | in scope: element and charge balance | no |
| A10 | not refuted | lactate has 3 carbons; 3 <= 3; not 4 <= 3 | no conservation theorem is invoked and the labelled input never enters: any M+n with n <= 3 passes | yes | in scope, but the theorem is a count, not a statement about a chain of steps | no |
| A11 | not refuted | TP53 protein has 393 residues; CDS length 3*(393+1) | none | no | out of scope under the strict rule (code table) | no |
| A12 | not refuted | 500000000 <= 2^29 | library theorem `fold_impossible` not invoked; "theoretical cycles" taken as c | no | out of scope under the strict rule (mechanism axiom, not chemistry) | no |
| A13 | not refuted | 146 columns have zero C,H,N,O,P,S,charge weight (a Bool `all ... = true`); certificate theorem: no fluxes make ATP | balance stated as a Bool over weight vectors, not as kernel `Balanced`; columns and formula parsing generated outside Lean; local `svec`/`vec` | yes | in scope: balance (chemistry) and certificate (about the model as written); balance part not linked to `Balanced` | no |
| B1-01 | impossible | printed [M+H]+ and [M-H]- values do not round to the masses of C16H26NO2(+) and C16H24NO2(-); they fit the opposite ions | `RoundsTo5` defined locally (second copy); slack in prose; ion formulas by hand | yes | in scope; stands as "printed ion masses are not the masses of the stated ions" | no; it is an error in a printed table, refuted by physical constants |
| B1-02 | impossible | not (2808 <= 2011 and ...) | the verdict is a notation rule we wrote; the nomenclature text was not read in this session | no | out of scope: notation convention | YES: "impossible" over-claims; Lean proved an inequality between two printed numbers |
| B1-03 | impossible | on NM_001195248.2, residue 120 is N, not D; the deletion gives K then stop | transcript assumed (none printed), other transcripts scanned outside Lean; protein list derived from the same CDS by our own script; `block` helper | no | out of scope: code table + text consistency; conditional on an assumed reference | YES in part: holds only for the assumed transcript; nature forbids nothing here |
| B1-04 | impossible | not (4300 <= 4301 and 4301+1-4300 = 1); reference block is A,G | as B1-02 | no | out of scope: notation convention | YES |
| B1-05 | impossible | `isInfixB` = false for both primers and their reverse partners in NR_004394.2 | isInfixB had no specification lemma; exact match is a convention (primers with mismatches amplify; other U6 loci exist) | no | out of scope: string match convention | YES: proved "absent from this record", reported "impossible" |
| B1-06 | impossible | pair present in Acer2 NM_139306.3, absent from Acer3 NM_025408.3 | as B1-05; only one of four Acer3 transcripts in Lean (the other three checked outside Lean on 2026-12-13: absent) | no | out of scope: string match convention | YES |
| B1-07 | not refuted | kcat/KM has the dimension of the printed column unit | as A07 | no | out of scope under the strict rule; near-vacuous | no |
| B1-08 | impossible | `isInfixB peptide nProtein = false` | isInfixB had no specification lemma; "derived from" read as "is a block of"; `List Char` instead of `List AA` | no | out of scope: string match convention | YES |
| B1-10 | impossible | c.874dup gives Y292L and a stop 18 codons on; residue 290 unchanged; c.864_865insA gives a different protein | take/drop stand for the dup/ins notation; protein lists derived from the same CDS by our own script | no | out of scope: code table + text consistency | YES in part: true fact about the printed strings; nature forbids nothing |
| RB2-10 | not refuted | positions 142 and 654 of the CTNNB1 string are Y | String instead of kernel `List AA` | no | out of scope: sequence lookup | no |

Counts from this table: 7 of 23 cases are in chemistry scope (6 of 13 in Pool A, 1 of 9 in B1 with
theorems, 0 in B2). Of 9 "impossible" verdicts, 2 are in scope and 7 over-claim.
Full text of every cell: strong_audit_cases.csv.

### 2.2 The helpers, one by one

| Helper | Where | Problem | Was the result wrong? |
|---|---|---|---|
| `isInfixB` | Common; A08, B1-05, B1-06, B1-08 | Bool function with no proved link to "p is a block of s" | No. `isInfixB p s = true ↔ p <:+: s` and `isInfixB p s = false ↔ ¬ ∃ a b, s = a ++ p ++ b` were proved in a scratch file for this audit (axioms `propext`, `Quot.sound`). The helper was also unnecessary: Lean core has `List.IsInfix` with a `Decidable` instance (`Init/Data/List/Sublist.lean` 1321). |
| exact-match rule | same four cases | a convention, not a law: primers with mismatches amplify; other loci and transcripts exist | The facts hold ("absent from this record"); the verdict "impossible" does not follow. |
| `DelRangeOK`, `block` | Common; B1-02, B1-04 (and `block` in B1-03, B1-08) | a notation rule written by us; the nomenclature text was not read in the session | Lean proved `¬ (2808 ≤ 2011 ∧ …)`. Not a statement about biology. |
| `residueAt`, `countChar` | Common; RB2-10, A03 | String-typed sequences instead of the kernel's `List AA`; A03 also bypasses the Parity lemma | No. |
| `RoundsTo5` (two copies), `RoundsTo4` (from a Check file) | A05, B1-01, A06 | duplicated predicate; the slack (table rounding) is argued in prose, not proved | No; margins are far larger than the slack. |
| hand-written ion formulas | A05, A06, B1-01 | "[M+H]+ = formula + H, charge +1" is applied by hand in each file | No. |
| take / drop / set for variant notation | A01, A02, B1-03, B1-10 | the edit that a c. description denotes is written by hand in each file | No (out of scope anyway). |
| weight-vector balance | A13 | balance is a Bool `all … = true` over generated columns, not kernel `Balanced` | No, but the link to `Balanced` is not proved. The certificate part does go through `certificate_no_flux`. |
| bare arithmetic as a verdict | A10, A12 | the final theorem does not invoke the library theorem (`yield_bound`, `fold_impossible`) | No, but such a theorem tests nothing in the library. |
| definitions imported from Check files | A06, A07, A09, B1-07 | `RoundsTo4`, species data and kinetic atoms live in `*Check.lean` | n/a |
| derived data | B1-03, B1-10 | the "reference protein" list was produced by our own script from the same CDS, so `reference_decodes` is not an independent check (in A02 it is: NCBI CDS against UniProt) | n/a |

One item is in the pushed library, not in the cases: `alternates` (`Strong/Topology.lean` 51) is a Bool with no
specification lemma.

### 2.3 Checks added for this audit (not part of the verdicts)

- Spec lemma for `isInfixB` proved (scratch file, saved as isInfixB_spec_scratch.lean).
- `decodeCDS` accepts a sequence only if the last codon is a stop and no stop precedes it (`Sequence.lean`),
  so the frameshift theorems of B1-03 and B1-10 do prove where the new stop is.
- B1-06: the printed pair is absent from all four RefSeq NM transcripts of mouse Acer3 (NM_025408.3,
  NM_001360615.1, NM_001360616.1, NM_001360617.1); the corrected pair matches all four exactly.
- B1-05: the corrected U6 pair matches NR_004394.2 exactly; the printed pair does not.
  (Both are post hoc and show only that the exact-match facts are not artefacts.)

## 3. How comparable projects handle this (read in this session)

| Project (source read) | Decision procedures | Specifications | Trusted data | Layering |
|---|---|---|---|---|
| Lean core 4.36.0 (`Init/Data/List/Sublist.lean` 1280, 1321) | properties are Props (`l₁ <:+: l₂`); `Decidable` instances make `decide` work on the Prop | Bool functions carry an equivalence: `isPrefixOf_iff_prefix` | n/a | n/a |
| Lean core, bit-vector decision tactic (`Std/Tactic/BVDecide/Reflect.lean` 174-179) | certificate found by an outside solver; `verifyCert : … → Bool` checks it | `verifyCert_correct : verifyCert cnf cert = true → cnf.Unsat` | the outside solver is not trusted, only the checker's theorem | checker and proof of soundness in the library, certificates in use sites |
| atlas-lean (facebookresearch, commit b00c083, 2026-12-12: README, Domains/README, WantedExt/README, DomainsTest/README, docs/contributing/reviewing.md, docs/infra/checks.md, Domains/Biology/README; greps over Domains and CSLibExt) | Bool checkers exist, each tied to a Prop by an `…_eq_true_iff` theorem and exposed through `decidable_of_iff` (e.g. `testOrders_eq_true_iff`, `LongestRunSubsequenceScaffolding.lean` 430-466); algorithms with correctness proofs go to a separate library | properties are Props (e.g. `IsBalanced : Prop`); review rule: "Unfold new helper definitions. Reject vacuous, contradictory, tautological, stronger or weaker encodings" | no `sorry`, no project axioms, no `native_decide`; CI audits axioms; statements are compared clause by clause with the source passage | reusable maths / algorithms / physics / domain models / wanted statements / mirrored test libraries; production never imports tests; nothing imports the wanted library; a generic result is defined once in the foundation |
| atlas-lean `Domains/Economics/Accounting/BalancedNotCorrect.lean` (header read) | n/a | states and proves that passing the balance check does not make books correct | n/a | the limit of a check is itself a theorem |
| BioCore kernel (`Core.lean` 113-128, `Firing.lean` 124-155) | `balancedB`, `sameCountsB` | `balanced_of_check`, `check_of_balanced`, `decidable_of_iff` | generated data modules | kernel / libraries / check files |
| Coq rfna-verified (from prior_work_verdicts.md; not re-read in this session) | `balancedb` | `balancedb r = true <-> balanced r` | n/a | n/a |

Common pattern: the claim is always a Prop over the library's own types; a Bool function is only a way to
decide it and never appears in a final statement without its proved equivalence; outside tools supply
certificates, not verdicts; tests and wanted statements sit in libraries that the proved library cannot
import.

## 4. Proposed rules (for decision; nothing implemented)

1. **Scope gate.** A verdict enters only if the refuted statement is about matter: elements, charge,
   isotopes and nucleon number, mass, covalent bonds and valence, or the stoichiometry of a stated network.
   Notation, text consistency and string matching are out, and are not built as a layer.
2. **Props first.** Every claim is a Prop over kernel types. A Bool function may exist only as a decision
   procedure, in the library, with a proved equivalence (or soundness for `true` and for `false`) before any
   verdict uses it; it reaches users as a `Decidable` instance. No final theorem has the form `f x = true`.
3. **Kernel types only.** `Species`, `Formula`, `FSum`, `List AA`, `List DNt`. No `String` or `Char` sequences.
4. **One definition, in the library, with its lemmas.** Rounding of a mass to d decimals with a proved bound
   on the table error; ion formation (formula plus adduct and charge) with its mass lemma; balance of a
   weight-vector column proved equal to kernel `Balanced`. No local copies.
5. **Check files export nothing.** Data (species, constants) lives in data modules; `*Check.lean` and case
   files are never imported by anything.
6. **A case file holds three things only:** sourced data, one translation definition, and the final theorem
   obtained by applying a library theorem. No new predicates, no instances.
7. **An "impossible" verdict must invoke an axiom.** It is `¬ Chain world start claimed` or an instance of a
   library impossibility theorem. A bare `decide` on numbers is not a verdict. A script lists, per verdict,
   the library theorems it depends on, next to the axiom audit.
8. **Assumptions are hypotheses, not docstrings.** Boundary of the system, choice of reference record, and
   reading of an ambiguous sentence appear in the theorem statement.
9. **Trusted base stated per verdict.** Each data value carries accession, version, retrieval date and a
   hash of the fetched record; generator scripts are named; an independent second source is used where one
   exists.
10. **Certificates from outside, checker inside.** As now for `certificate_no_flux`.
11. **Vocabulary.** "Impossible" is reserved for rule 7. A refuted printed number is reported as "printed
    value is not the value fixed by the constants" (kind 1c). Out-of-scope claims are not run.
12. **A wanted list** (statements not yet proved, candidates not yet in scope) kept in a place the library
    cannot import.

## 5. What this means for the test and the library

- rc_report.md now carries a correction block that points here; its numbers are unchanged, its headline
  reading is withdrawn.
- A test of the strong form on real papers still has to be run on chemistry-level claims: tracer labelling
  against the labelled input, yields against element balance, printed reaction equations, published models
  with unbalanced reactions or energy-generating cycles, formulas and ion masses. The B1 collector found no
  isotope-label, stoichiometry, formula, charge or model case; published model audits were not searched.
- **Open decision.** Read strictly, "down to the level of chemistry" also excludes modules that
  are in the pushed library by an earlier decision: Code and Frame (code table), Topology, Duplex,
  Amplification, Dimension. They are not conventions about text, but they are not chemistry either. This note
  does not remove or change them.

## 6. Limits of this note

- atlas-lean was read at the level of its rule documents, directory layout and targeted searches; no file was
  compiled and its 55,183 Lean files were not reviewed.
- Other comparable projects named in the request ("and similar") were covered only through Lean core and the
  earlier prior-work record; no new search was run.
- The audit covers the case files and one item of the pushed library (`alternates`); the pushed library was
  not re-audited as a whole against the proposed rules.
