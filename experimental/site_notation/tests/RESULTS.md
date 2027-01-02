# Results of the first run

30 December 2026. Python 3.13, SciPy 1.18.1, RDKit 2026.09.3, pytest 9.1.1. The tests and `PREDICTIONS.md` were committed first (commit `85e35be`); the implementation was written after that and was run once. **No test and no line of the implementation was changed after the first run.**

267 tests: **230 passed, 37 failed.**

| File | Tests | Passed | Failed | Predicted to fail |
|---|---|---|---|---|
| `test_textbook.py` | 32 | 31 | 1 | 1 |
| `test_beyond.py` | 10 | 1 | 9 | 9 |
| `test_operations.py` | 9 | 9 | 0 | 0 |
| `test_chebi.py`, element counts | 40 | 40 | 0 | 0 |
| `test_chebi.py`, mass numbers | 40 | 40 | 0 | 0 |
| `test_chebi.py`, symmetry classes, stereochemistry ignored | 40 | 40 | 0 | at most 3 |
| `test_chebi.py`, symmetry classes, stereochemistry counted | 40 | 38 | 2 | 10 to 20 |
| `test_chebi.py`, ordinary valences | 40 | 31 | 9 | 8 to 12 |
| `test_chebi.py`, mirror image differs | 15 | 0 | 15 | 15 |
| `test_chebi.py`, charge | 1 | 0 | 1 | 1 |

## Where the predictions were wrong

- **Symmetry classes with stereochemistry counted: 2 failures, not 10 to 20.** RDKit's ranking told more atoms apart than the site does only in two compounds, both inositol phosphates (CHEBI:57798: 34 classes against 22; CHEBI:18345: 39 against 25). In the other chiral compounds the atoms that stereochemistry would separate were already separated by their bonds. I overestimated how often the missing mirror forms show up in this particular quantity.
- **Ordinary valences: the ninth failure was not foreseen.** Eight are the eight charged species (an oxygen with one bond and a negative charge, a nitrogen with four bonds and a positive charge). The ninth is CHEBI:37978, "silicon-32 atom": a single atom with no bonds at all.
- `PREDICTIONS.md` says `test_operations.py` has 10 tests; it has 9. A miscount.

## What the failures say about the notation

Every failure but one goes back to something the draft does not hold:

| Missing | Failures |
|---|---|
| charge | ammonium, formate (two tests), 8 charged ChEBI species, the charge test |
| the shape in space (mirror and cis/trans forms) | L- and D-alanine, but-2-ene, 15 mirror images, 2 symmetry-class tests |
| a bond that leaves the site, or an atom with unused valence | the hydroxyl group as a site, the lone silicon atom |
| weak contacts | the water dimer |
| energy | the energy test |
| a way to state bonds beyond the textbook valence | carbon monoxide |
| geometry | the remainder of an ester group: the type answers "at least 1 atom", chemistry says at least 2 |

The last one is the only failure in `test_textbook.py`. It is a fact that no count of bonds can give: one atom bonded once to one carbon and three times to the other satisfies every valence and is excluded only because the ring it closes cannot exist.

## What passed and was not obvious

- **Diborane** satisfies the ordinary valences when its two bridges are written with half bonds. It was chosen as a counterexample and is not one in this notation.
- **Benzene** written as a one-parameter set contains both Kekule drawings and the equal-bond form; the equal-bond form has 12 renamings, a Kekule drawing 6.
- **From the atoms alone**, with ordinary valences: CH2O is only formaldehyde; CH4O is methanol, or formaldehyde and H2; C2H6 is ethane, ethene and H2, or ethyne and two H2; H2O2 is hydrogen peroxide, or O2 and H2; CH3 is nothing.
- **An atom that is nitrogen or oxygen** is decided by its bonds: with a carbon and two hydrogens it is nitrogen, with a carbon and one hydrogen it is oxygen.
- **The total of bonds is fixed by the atoms** under ordinary valences (5 for CH4O, 7 for C2H6), whatever the structure.
- **All 40 ChEBI compounds**: element counts, mass numbers and symmetry classes (stereochemistry ignored) agree with RDKit.

## Found while writing the tests, before any run

- **Merging columns of different types forgets the composition.** A column has one count, so after merging an oxygen and a hydrogen the record says "two atoms, each oxygen or hydrogen" and no longer "one of each". The formula is therefore the record merged by type, not the record merged into one column. The README was corrected before the first commit.

## Cost

The whole suite runs in about 22 seconds; 19 of them are the enumeration for C2H6 (28 unknown bonds, one small integer programme per step). The enumeration does not scale; it is a way to check small cases, not a method.

## Addendum, same day, after the first run

The author of the library asked how a site, which is a part of a reaction centre, can come out as several molecules. Two corrections followed.

1. **The "from the atoms alone" tests are about closed sets of atoms**, not about parts. A record that lists atoms and nothing else claims that they are everything, so "methanol, or formaldehyde and H2" is a correct answer to the question asked there. For a part of a centre the question is a different one.
2. **A bond that leaves a site can be written**: as a cell between an atom and one more column, `ALL` with an unknown count, that stands for everything else. `SPEC.md` said it could not; that was wrong and section 3.3 now says how. `test_beyond.py::test_a_hydroxyl_group_can_be_written_as_a_site_of_its_own` still fails, unchanged, because it writes the group with nothing around it; `test_after_first_run.py` writes it with a remainder and passes (2 tests added, both pass: 269 tests, 232 passed, 37 failed).

So "a bond that leaves the site" leaves the table of missing things above. The lone silicon atom stays: it is a whole with unused valence, not a part.

## Second round, 31 December 2026: a site belongs to one molecule

The author of the library fixed that a site is a part of one molecule; a record cannot stand for several separate molecules. The order was the same as in the first round: the tests and the predictions were changed first (commit `900d7db`, where five of the six affected tests fail against the old implementation), the implementation after.

Changed in the implementation: a record whose columns fall into separate pieces is rejected (`problems`, rule 8 of SPEC.md); `is_possible` also rejects a record in which the cells that can be positive do not join the columns; `solutions` keeps only one-molecule records.

272 tests: **235 passed, 37 failed**. The 37 failures are the same 37 as in the first round. The six rewritten or added tests pass, as predicted:

| From the atoms alone, ordinary valences | First round (any set of molecules) | Now (one molecule) |
|---|---|---|
| CH2O | formaldehyde | formaldehyde |
| CH4O | methanol; formaldehyde and H2 | methanol |
| C2H6 | ethane; ethene and H2; ethyne and two H2 | ethane |
| H2O2 | hydrogen peroxide; O2 and H2 | hydrogen peroxide |

As predicted, "one molecule" is enforced exactly only for records without parameters and when solutions are listed; the bounds do not take it into account (SPEC.md, section 9).

`test_beyond.py::test_two_waters_joined_by_a_hydrogen_bond_...` still fails, unchanged. Its premise is now outside the type twice over: two waters are two sites, and their contact belongs to the level of interactions.

## Third round, 31 December 2026: electron pairs, the diagonal, formal symbols, charge

Tests and predictions first (commit `9b56f07`, where the suite does not import), implementation after. The implementation was run once; nothing was changed after the run.

319 tests: **295 passed, 24 failed** (second round: 235 of 272 passed, 37 failed).

| File | Tests | Passed | Failed | Predicted to fail |
|---|---|---|---|---|
| `test_textbook.py` | 45 | 44 | 1 | 1 |
| `test_beyond.py` | 6 | 1 | 5 | 5 |
| `test_operations.py` | 11 | 11 | 0 | 0 |
| `test_after_first_run.py` | 2 | 2 | 0 | 0 |
| `test_chebi.py`, element counts, mass numbers, symmetry classes (stereochemistry ignored) | 120 | 120 | 0 | 0 |
| `test_chebi.py`, symmetry classes, stereochemistry counted | 40 | 38 | 2 | 2 |
| `test_chebi.py`, octet rule | 40 | 39 | 1 | 2 to 4 |
| `test_chebi.py`, charge follows from the site | 40 | 40 | 0 | 0 |
| `test_chebi.py`, mirror image differs | 15 | 0 | 15 | 15 |

What the third round closed:

- **Charge.** For all 40 ChEBI compounds the charge that follows from the matrix is the charge in the database. The eight charged species satisfy the octet rule. Ammonium, hydroxide, hydronium, formate and carbon monoxide are written and checked in `test_textbook.py`; none needs a rule that depends on charge.
- **From the atoms alone**, the answers of the second round hold under `OCTET` with `NEUTRAL_ATOMS`. Under `OCTET` and total neutrality only, the atoms of CH2O have exactly the three structures derived by hand before the run: formaldehyde, H-C=O-H with charged carbon and oxygen, and C=OH2.
- **Formal symbols.** Formamide with an unequally smeared pair is a record without parameters; four pairs around each of C, N, O, nine pairs in all and zero charge hold whatever the share; the same record written with the complementary share is recognised as the same site; a record in which the symbol does not cancel around an atom is rejected.

Where the prediction was off: the octet rule rejected only the lone silicon atom; I expected one to three further failures among compounds of P, S, As, Se and Ti, and there were none.

The 24 failures, by what is missing:

| Missing | Failures |
|---|---|
| the shape in space (mirror and cis/trans forms) | alanine, but-2-ene, 15 mirror images, 2 symmetry-class tests |
| weak contacts, and the level of interactions | the water dimer |
| energy | the energy test |
| unpaired electrons under a hypothesis | the hydroxyl radical, the lone silicon atom |
| geometry | the remainder of an ester group |

The whole suite runs in about 30 seconds.

## Fourth round, 31 December 2026: knowledge is constraints of the record

Tests and predictions first (commit `92c4336`), implementation after.

363 tests: **339 passed, 24 failed**. (The prediction said 364 tests; I miscounted by one.)

The suite was run twice. The first run gave 32 failures: eight came from one call in the prototype where my mechanical removal of the `hypotheses` argument left an extra positional argument (`TypeError`). That line was corrected and the suite run again; nothing else was changed after the first run.

Against the predictions:

| | Predicted | Happened |
|---|---|---|
| everything that passed in the third round | passes | passes |
| the hydroxyl radical (breaks no law; its shell is not full) | passes | passes |
| `PLACES` on the 40 ChEBI compounds, the lone silicon atom included | passes | 40 of 40 |
| the three new tests on written knowledge | pass | pass |
| "uncharged" written before the element is known | fails with `[7, 8]` | fails with `[7, 8]` |

The 24 failures: 15 mirror images, 2 symmetry-class tests, alanine, but-2-ene, the water dimer, energy, the remainder of an ester group, the lone silicon atom under `OCTET` (true of it: its shell is not full), and the new limit above.

What changed in substance: nothing is passed with a question any more. The radical and the single atom are no longer "rejected by the notation"; they are records of which one piece of knowledge ("every shell is full") is false.

## Fifth round, 1 January 2027: every kind of value has a declared set

Tests and predictions first (commit `3c276ea`), implementation after; the suite was run once.

372 tests: **348 passed, 24 failed**, as predicted: the 9 new tests pass and the 24 failures are those of the fourth round.

The word `ALL` is gone. The type of a column is a subset of `NUCLIDES` however it is written; a box of protons and neutrons no longer holds atoms that do not exist; a group of which nothing is known has computable bounds (five such atoms: 5 to 590 protons); narrowing a type to something that is not a subset of it is an error.

The table behind `NUCLIDES` has 2939 pairs and covers elements 1 to 118; 286 of them are marked as found in nature. It was taken from a software package, not from the original evaluation.

Not done in this round: the number of protons is still not a value that a constraint can mention, so the failing test of the fourth round ("uncharged" written before the element is known) still fails.

## Sixth round, 1 January 2027: the type of a column is a value; constraints may mention it

380 tests: **357 passed, 23 failed**.

The tests of this round were committed before the implementation in two commits, `49cf2c0` (three tests in `test_domains.py`) and `69fa894` (five in `test_kinds.py`), because the step was started twice; each has its own section of predictions above, and both are left as written. The second section counted 377 tests, not knowing of the first three. The suite was run once.

Against the predictions:

| | Predicted | Happened |
|---|---|---|
| "uncharged" written before the element is known (failing since the fourth round) | passes, unchanged | passes |
| carbon or oxygen; oxygen or chlorine | pass | pass |
| two atoms, nitrogen or oxygen, three hydrogens: one of each | passes | passes |
| the same with two hydrogens: 4 to 5 pairs inside, 5 if oxygen, 4 if nitrogen | passes | passes |
| existing tests on groups of several kinds | pass unchanged | pass unchanged |

The 23 failures are the 24 of the fifth round less that one: 15 mirror images, 2 symmetry-class tests, alanine, but-2-ene, the water dimer, energy, the remainder of an ester group, the lone silicon atom under `OCTET`.

A case that does not come out right, as the first section of predictions said: two atoms, each nitrogen or oxygen, with four hydrogens are admitted as two oxygens as well as two nitrogens. The totals allow it; a group is not examined inside.

Housekeeping: compiled Python files had been committed since the first round by mistake; they are removed from the repository and ignored.

## Seventh round, 1 January 2027: the set of a parameter is a list of intervals

389 tests: **366 passed, 23 failed**, as predicted. The tests were committed before the implementation in two commits: `bb88fc1`, and a second one for three places the first rewrite missed (my script stopped on an assertion after writing most of the files). The suite was run once.

The 9 new tests pass: two points; points that are not whole numbers (one pair, one and a half, two); one interval; two intervals apart, and a constraint that picks between them; the two named constants; and the old form with `min`, `max`, `whole` is refused. The 23 failures are those of the sixth round.

Speed did not suffer: the suite takes about 40 seconds as before. Inside the solver a list of consecutive whole numbers is still one whole unknown.

## Eighth round, 1 January 2027: the meeting of sites, weak contacts, fused rings

Tests and predictions first (commit `c1a884f`), implementation after; the suite was run once and nothing was changed after the run.

406 tests: **383 passed, 22 failed, 1 skipped**, which is the prediction exactly.

| | Predicted | Happened |
|---|---|---|
| `test_interactions.py` (15) | 14 pass; the two methanes fail | 14 pass; the two methanes fail |
| `test_fused_rings.py` (3) | all pass | all pass |
| full shells, ChEBI (40) | 39 pass, the silicon atom skipped | 39 pass, 1 skipped |

What the round showed:

- **The water dimer**, failing since the first round, is written and differs from two waters apart. At the two ends of its symbol it is two waters, and hydroxide with hydronium, exactly.
- **The acceptor must keep a pair**: with ammonium or methane as acceptor the unknown share is bounded to (0, 0); with water to (0, 1).
- **The bond of the donor must give way**: a table in which it does not conserves pairs and is rejected by the room in the shell of the hydrogen.
- **Ammonia and borane** give one piece with charges +1 and -1; ammonia and methane do not (five pairs around the carbon).
- **H2 and Cl2** give two pieces, each equal to HCl.
- **The labelled oxygen**: hydroxide with oxygen-18 and chloromethane give a piece equal to methanol with oxygen-18 and not equal to ordinary methanol, and chloride with charge -1.
- **Naphthalene**: 1.5 on every ring bond is rejected (charge -0.5 on each shared carbon); with one formal symbol it holds for every value, with 24 pairs, no charge and five classes of atoms; the average of the three Kekule drawings is the record at t = 2/3.

The 22 failures: 15 mirror images, 2 symmetry-class tests, alanine, but-2-ene (19 about shape in space); energy; the remainder of an ester group; the two methanes in contact.

The whole suite runs in about 50 seconds.

## The eighth round, withdrawn in part on the same day

The interaction object was removed on the author's word (see `PREDICTIONS.md`): it was a second structure beside the record, which the design does not allow. Its 15 tests went with it; what they showed is in the section above and in the history of the branch, and is not part of the format.

After the removal: 392 tests, 369 pass, 22 fail, 1 skipped, as predicted.

How weak contacts and the meeting of two sites are written is open again, to be decided step by step with the author, inside the one record: column identifiers and the matrix of pairs.

## 2 January 2027: maleic and fumaric acid in place of the water dimer

392 tests, 369 pass, 22 fail, 1 skipped, as predicted. The new test fails on its last line: the two records are equal. The checks before it (no charge, full shells possible) hold.

## 2 January 2027: the matrix of geometry, before any implementation

406 tests: 369 pass, 24 fail, 12 stop with an error (the module of rules does not exist), 1 skipped. All 14 new tests are among the 36 that do not pass, for the two reasons predicted. The number of new tests had been miscounted by one in the prediction.

## 2 January 2027: examples from outside

`test_outside_examples.py`, 3 tests of the comparison code (not of the site notation): all pass. Written after the comparison had been run, so there is no prediction for them.
