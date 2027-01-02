# Predictions, written before the implementation

Written on 30 December 2026 by the assistant that wrote the tests, before any code of `site_notation` existed and before any test was run. The purpose is to make it visible afterwards whether a result was foreseen or not. The tests were not changed after the first run; `RESULTS.md` records what happened.

## `test_textbook.py` (32 tests)

Expected to pass: all but one.

Expected to **fail**:

- `test_the_remainder_of_an_ester_group_has_at_least_two_atoms`. The type will answer 1: one atom bonded once to the first carbon and three times to the second satisfies every count of bonds. Chemistry excludes it by geometry (a four-membered ring with a triple bond), and the type knows no geometry.

Least sure of, among those expected to pass:

- `test_two_carbons_and_six_hydrogens_are_ethane_ethene_or_ethyne_with_hydrogen`: the enumeration is the largest in the file (28 unknown bonds) and may be too slow or may count renamings twice.
- `test_a_group_of_carbons_and_hydrogens_on_a_methyl_carbon_has_at_least_one_carbon_or_is_one_hydrogen`: depends on an unbounded answer being reported as infinity.
- `test_benzene_as_a_set_contains_both_kekule_structures_and_the_equal_one`: depends on fractional bond values being accepted everywhere.

## `test_beyond.py` (10 tests)

Expected to **fail**: nine.

- L- and D-alanine; cis- and trans-but-2-ene: mirror and cis/trans forms have the same matrix.
- ammonium; carbon monoxide; formate: ordinary valences reject ions and CO, and the type has no charge that would explain them.
- charge of formate: the type has no charge.
- water dimer: the type has no weak contact.
- hydroxyl group as a site: the type cannot say that a bond leaves the site.
- measured energy: the type has no energy.

Expected to **pass**, against my first intention when choosing the example: `test_diborane_exists`. Written with half bonds on the two bridges, each boron has three bonds in total and each bridging hydrogen one, so the ordinary valences are satisfied. I chose diborane as a molecule that breaks textbook valences and found, writing it down, that in this notation it does not.

## `test_operations.py` (10 tests)

Expected to pass: all. Least sure of `test_what_holds_for_the_coarse_record_holds_for_the_fine_one` (the hypothesis of valences has to be applied to a merged column in a way that does not exclude anything the fine record allows).

## `test_chebi.py` (40 compounds; 8 charged, 15 chiral, 13 with aromatic atoms)

- Element counts (40): all pass.
- Mass numbers (40): all pass, unless my own table of most common isotopes is wrong for As, Br, Se, Si or Ti.
- Symmetry classes, stereochemistry ignored (40): nearly all pass; I expect at most three mismatches, from groups that RDKit tells apart by charge.
- Symmetry classes, stereochemistry counted (40): between ten and twenty **fail**, the chiral compounds and those with a stereo double bond.
- Ordinary valences (40): between eight and twelve **fail**: the eight charged species, and possibly a few neutral ones with nitrogen or sulfur in a higher valence.
- Mirror image is a different compound (15): all **fail**.
- Charge of every compound (1): **fails**.

## What a failure means

A failure in `test_beyond.py`, in the mirror-image tests or in the charge test is a statement of what the notation does not hold. A failure where a pass was predicted is either a mistake in the implementation or a property of the notation that was not foreseen; `RESULTS.md` says which, test by test.

## Second round, 31 December 2026: a site belongs to one molecule

The author of the library fixed that a site is a part of **one** molecule, so a record cannot stand for several separate molecules. Three tests of the first round asserted the opposite and were rewritten before any change to the implementation; the first-round versions are in the history of this branch (commit `848cb9b`).

- CH4O: was "methanol, or formaldehyde and H2" (2); now "only methanol" (1).
- C2H6: was three (ethane; ethene and H2; ethyne and two H2); now "only ethane" (1).
- H2O2: was "hydrogen peroxide, or O2 and H2" (2); now "only hydrogen peroxide" (1).

Three tests added: two separate molecules are not one site; two islands bonded into R are one site; two islands with no R are not.

Predictions for the second round, written before the implementation was changed:

- the six tests above: pass once the implementation requires one molecule; with the implementation as it is now, all six but "two islands bonded into R" fail;
- `test_beyond.py::test_two_waters_joined_by_a_hydrogen_bond_...` still fails (two waters are two sites; their contact belongs to the level of interactions, which does not exist);
- everything else unchanged: no entry of the ChEBI sample consists of several pieces.

Least sure of: whether "one molecule" can be required for records with parameters without making the bounds wrong. I expect to be able to enforce it exactly only when listing solutions and when a record has no parameters, and to leave the bounds as they are (still correct, possibly wider than necessary).

## Third round, 31 December 2026: electron pairs, the diagonal, formal symbols, charge

Decided by the author of the library, in this order:

1. **A cell counts electron pairs.** Off the diagonal: the pairs two columns share (the bond, as before). On the diagonal: the pairs a column keeps to itself. For one atom these are its lone pairs; for a group, everything that stays inside it. Electrons are a matter of connections, so they are in the matrix and not in the record of a column.
2. **Charge is not written.** It follows from the outer electrons the atoms bring and the pairs in the matrix.
3. **Groups and parameters are for what is not known and could be found out.** Where nature does not tell atoms apart (the two oxygens of formate) the values are exact and equal. Where a pair is smeared unequally and the share is not a quantity of the notation, the value is an **expression in a formal symbol**, which is exact knowledge, not a set of possibilities. A symbol stands for a share between 0 and 1; a condition that contains one must hold for every value of it; two records that differ by writing `1 - t` for `t` are the same.

Consequences for the tests, all made before the implementation was touched:

- every record now states the pairs each atom keeps; the helper `exact` fills them in for neutral atoms and takes them explicitly for ions;
- the hypothesis `STANDARD_VALENCES` (a number of bonds per element) is replaced by `OCTET` (four pairs around C, N, O, F; one around H; wider ranges for B, P, S) and `NEUTRAL_ATOMS` (no atom carries a charge). The two together say what the old one said;
- "from the atoms alone" needs the total charge, which is now a constraint of the record;
- the tests about ammonium, carbon monoxide, formate and charge moved from `test_beyond.py` to `test_textbook.py`;
- the first-round test "benzene as a set contains both Kekule drawings" is **removed**: it used a parameter for something that is not ignorance (two drawings of one molecule are not two possible states of the world). In its place are five tests on formamide written with a formal symbol;
- the first-round test "a hydroxyl group as a site of its own" is removed from `test_beyond.py`; what it asked is answered by the group R (`test_after_first_run.py`). A test on the hydroxyl radical takes its place.

At this commit the implementation is that of the second round, so the suite does not even import (`OCTET` does not exist).

### Predictions

`test_textbook.py` (45): all pass except `test_the_remainder_of_an_ester_group_has_at_least_two_atoms` (geometry, as before).

Least sure of:

- `test_without_that_condition_the_same_atoms_have_three_octet_structures`: I derived the number three by hand (formaldehyde; H-C=O-H; C=OH2). If I missed a structure the test fails and the type is right.
- the tests with a formal symbol: sameness under `t -> 1 - t`, and "a condition must hold for every value".
- `test_two_carbons_and_six_hydrogens_can_only_be_ethane`: 36 whole parameters now; may be slow.

`test_beyond.py` (6): fail: alanine, but-2-ene, water dimer, energy, **hydroxyl radical** (the octet rule has no place for an unpaired electron). Pass: diborane.

`test_operations.py` (11): all pass.

`test_after_first_run.py` (2): both pass.

`test_chebi.py`:

- element counts (40), mass numbers (40), symmetry classes with stereochemistry ignored (40): all pass;
- symmetry classes with stereochemistry counted: the same 2 fail;
- mirror images (15): all fail;
- **octet rule (40): the 8 charged species now pass.** Fail: the lone silicon atom, and I expect one to three more among compounds of P, S, As, Se or Ti, or a nitro group drawn with five bonds on nitrogen;
- **charge (40): all pass.**

Expected total: about 22 to 26 failures out of 266, against 37 out of 272 in the second round.

## Fourth round, 31 December 2026: no hypotheses passed with a question; knowledge is constraints of the record

Decided by the author of the library: a rule that is switched on with a question is a mode, and the type has an instrument for exactly this already. What limits an unknown value is written into the record as constraints over the parameters, purely as mathematics, and every question is asked of the record alone.

Changes to the tests, made before the implementation:

- every `x.question(HYP)` became `x.knowing(*HYP).question()`: `knowing` returns the record with the constraints written in, each with its reason;
- `PLACES` is new: an atom has no more pairs around it than its shell has places. It is the one condition that is a law; `OCTET` (every shell is full) and `NEUTRAL_ATOMS` are knowledge about a particular site;
- the test on the hydroxyl radical now asks what is true of it: it breaks no law, and its shell is not full. In the third round it asked that the octet rule accept it, which is false of a radical;
- new: no ChEBI compound breaks `PLACES` (40 cases); the three tests in `test_textbook.py` under "what is written as knowledge";
- the three tests on "nitrogen or oxygen" fix the element first and write the knowledge after.

At this commit the suite does not import (`PLACES`, `knowing` do not exist).

### Predictions

Everything that passed in the third round passes, since the conditions are the same and only the place they live in changes.

New failure, expected: `test_that_an_atom_is_uncharged_can_be_written_before_its_element_is_known`. "This atom is uncharged" says: the electrons assigned to it are the outer electrons of its element. While the element is one of two, the constraint that can be written over the parameters is only "between five and six", and learning the element afterwards does not tighten it. The element of a column is not a parameter, so this fact is not linear in the parameters. I expect `[7, 8]` where the test asks `[7]`.

New passes, expected: the hydroxyl radical; all 40 cases of `PLACES` on ChEBI, the lone silicon atom included; the other three new tests.

Unsure: `PLACES` for the ChEBI compounds of P, S, As, Se, where the number of places is a range in the table and the upper end is used.

Expected total: 24 failures out of 364 (the 24 of the third round, less the radical, plus the new one).

## Fifth round, 1 January 2027: every kind of value has a declared set

Decided by the author of the library: the word `ALL` is not a value and no mathematics follows from it; "no upper bound" written as an absent number is not a set either. Every kind of value gets a declared set; a value in a record is a subset of it. Some sets are mathematical (whole numbers from 0, an interval), some are constants of the library: `ELEMENTS` (1 to 118) and `NUCLIDES`, the set of all atoms, as pairs (protons, neutrons) that exist.

Changes to the tests, before the implementation:

- `ALL` is replaced by `NUCLIDES` everywhere;
- new file `test_domains.py` (9 tests).

At this commit the suite does not import.

### Predictions

All 9 new tests pass, and nothing else changes: 24 failures out of 372.

Unsure of: the exact content of the table of nuclides (whether hydrogen with 40 neutrons is absent is certain; whether every pair I assert is present depends on the table chosen); and whether any existing test narrows a type to something that is not a subset, which would now raise.

## Sixth round, 1 January 2027: the type of a column is a value of the one type

Decided by the author of the library: there is one type of value for every cell and every header. A value is a subset of the possible in a declared set; the set may be a continuum or a discrete set without order, and for a discrete set narrowing means that fewer elements remain. The type of a column is such a value, and what is written as knowledge may refer to its table properties (the outer electrons of its element). I had read "interval" as "interval of numbers" and treated the type of a column as something outside the type of values; that was my narrowing, not the design.

Tests added before the implementation: three in `test_domains.py`. No existing test is changed.

### Predictions

- `test_that_an_atom_is_uncharged_can_be_written_before_its_element_is_known` (failing since the fourth round) passes without being changed;
- the three new tests pass;
- nothing else changes: 23 failures out of 375.

Unsure of: the group test. Whether "one nitrogen and one oxygen" is forced depends on the pairs inside the group being whole; I made that explicit in the record. And I know of a neighbouring case that would not come out right (the same group with four hydrogens also admits two oxygens, because a group is not examined inside); it is not asserted here and will be written down in the results.

## Sixth round, 1 January 2027: the type of a column is a value; constraints may mention it

Decided by the author of the library: there is one type of value, a subset of what is possible in a declared set. The set may be a continuum (numbers; more exactly, expressions in formal symbols over the rationals, which have no letters except where a pair is smeared unequally) or a discrete set without order (the atoms). For a discrete set, narrowing means that fewer elements remain. The type of a column is such a value, and a constraint may mention what the table says of it. How many atoms of each kind a column holds is computed inside and is not written.

Tests added before the implementation: `test_kinds.py` (5 tests). No existing test was changed. At this commit the suite does not import (`element_count_bounds`).

### Predictions

- `test_that_an_atom_is_uncharged_can_be_written_before_its_element_is_known`, which failed in the fourth and fifth rounds, passes.
- The 5 new tests pass. Least sure of the bounds `(4, 5)` in the third: I derived them by hand from the electron count (N2H2: 2 + 2d = 10; H2O2: 2 + 2d = 12; one of each gives an odd total and is excluded).
- Existing tests with a group of several kinds (`test_textbook.py`, the section on groups) used the weakest form of each condition; with the exact form their bounds can only tighten. I expect them to pass unchanged, but have not worked each one out.

Expected total: 23 failures out of 377.

## Seventh round, 1 January 2027: the set of a parameter is a list of intervals

Decided by the author of the library: a parameter written with one pair of bounds and a flag "whole" is wrong in form. A cell is not limited to one interval; it may have N intervals, and intervals of one point hug the discrete values from both sides. So the set of a parameter is a finite list of intervals, or a named constant where a finite list cannot do (`NATURALS`, `NONNEGATIVE`), like the constant for the set of all atoms.

Changes to the tests, before the implementation: every `Param(min=..., max=..., whole=...)` is rewritten (`steps(0, 4)`, `interval(0, 3)`, `NATURALS`, `NONNEGATIVE`); one test of `test_domains.py` that compared the constants with the old form is replaced; new file `test_sets.py` (9 tests). At this commit the suite does not import.

### Predictions

The 9 new tests pass and nothing else changes: 23 failures out of 389. The sets are the same sets as before, written differently, except the two that the flag could not say (points that are not whole numbers; intervals apart from each other).

Unsure of: speed. Intervals apart from each other cost one 0-or-1 unknown each in the solver; the tests "from the atoms alone" have up to 36 parameters of five points each.

## Eighth round, 1 January 2027: the meeting of sites, weak contacts, fused rings

Approved plan: an interaction is the sites that meet, as they are, and one more table of pairs over their columns put side by side. A weak contact that involves electrons is a cell between two sites that holds a formal symbol. Pairs are conserved as a rule of the object. A contact with no shared electrons is left for a second quantity, not built in this round.

Tests written before the implementation: `test_interactions.py` (15 tests), `test_fused_rings.py` (3 tests). The old test on the water dimer in `test_beyond.py` is removed; it is written properly in the new file. The test "every compound of the database satisfies the octet rule" is reworded to leave out records of one atom, of which the statement is false (the lone silicon-32 atom); it is skipped for that entry. At this commit the suite does not import (`site_notation.interaction` does not exist).

### Predictions

`test_interactions.py`: 14 pass, 1 fails.

- Fails, and stays: two methanes in contact differ from two methanes apart. Nothing is shared, so the table after the meeting is the table before.
- Least sure of: the two ends of the hydrogen bond (at `t = 1` the pieces must come out as hydroxide and hydronium exactly); the unknown share with ammonium and methane, where I expect the bounds (0, 0) because the diagonal cell of the acceptor may not be negative; the same with water as acceptor, where I expect (0, 1).

`test_fused_rings.py`: all 3 pass. Derived by hand before the run: with a formal symbol t the ring bonds are 2 - t/2 and 1 + t/2 and the shared bond 2 - t; four pairs around every carbon for every t; 24 pairs. Least sure of the number of classes (5) and of the comparison of numbers at t = 2/3, which are not exact in floating point.

`test_chebi.py`: the reworded test is skipped for the silicon atom and passes for the other 39.

Expected total: 406 tests; 21 fail (15 mirror images, 2 symmetry classes, alanine, but-2-ene, energy, the remainder of an ester group, the two methanes: that is 22, less none... counted: 15 + 2 + 1 + 1 + 1 + 1 + 1 = 22), 1 skipped. So: 22 failed, 1 skipped, 383 passed.

## The eighth round, withdrawn in part on the same day

The object for the meeting of sites (`site_notation/interaction.py`, `tests/test_interactions.py`, section 9 of the specification) was built under a plan that the author of the library had approved by mistake, without reading it. He rejected it on sight: the format is column identifiers and one matrix of pairs, and nothing beside it; no second object, no file beside the record. It is removed. The old test on the water dimer is back in `test_beyond.py`, failing as before. What stays of the round: the tests on naphthalene, the reworded test on full shells, `RELATED_WORK.md`, and `Site.at_symbols`.

Prediction after the removal: 392 tests; 22 fail (19 about shape in space, the water dimer, energy, the remainder of an ester group), 1 skipped, 369 pass.

## 2 January 2027: the test on the water dimer is replaced

On the author's word. The old test put two molecules into one record, which the design does not allow. The new one stays within one molecule: maleic and fumaric acid have the same atoms and bonds, and only in maleic acid can the two acid groups form a hydrogen bond with each other. The cause is the arrangement at the double bond, so the test belongs with those about shape in space.

Prediction: it fails on its last line (the two records are equal), not on the checks of charge and of full shells before it. Totals unchanged: 392 tests, 22 fail (20 about shape in space, energy, the remainder of an ester group), 1 skipped, 369 pass.

## 2 January 2027: the matrix of geometry, tests before any implementation

Design decided by the author in discussion on 2 January: a second table over the same columns, a cell being the region of a vector, rules made of `dot(r, r)`, `dot(r, s)`, `det(r, s, t)`. Written in SPEC section 12. Tests: `test_geometry.py`, 14 tests (first counted as 15 and corrected after the run below).

At this commit nothing is implemented. Prediction: all 14 fail, 12 because `geometry_rules` does not exist and 2 because the prototype sets no limit on products of unknowns (it answers infinity; seen in a trial on 2 January). Total 406: 36 do not pass, 1 skipped, 369 pass.

After an implementation, predicted in advance:

- Should pass: paths, triangle, mirror forms (three tests), ring, bent region, the group that must be long enough, the number of atoms from a distance, the two limits on pairs. A trial outside this repository on 2 January gave the islands, n >= 14 and a separation of at least 3.66 for fumaric acid, by cutting boxes.
- Least sure of: five equal distances (an equality with no slack: cutting boxes may end in "not decided"); the acids with all lengths free at once (a first trial with every variable together was too slow, and only building the region of one atom first worked); ethane to within 0.05.
- The old failing tests on mirror forms, but-2-ene and the acids do not turn green by this alone: their records carry no geometry. They need the converter to read it, which is a further step.
