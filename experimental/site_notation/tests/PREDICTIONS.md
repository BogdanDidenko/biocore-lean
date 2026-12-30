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
