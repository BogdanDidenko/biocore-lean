"""Facts of chemistry that the draft type is known not to express.

They are ordinary tests. They are not marked as expected failures, so that what the
notation cannot say stays visible in every run. tests/PREDICTIONS.md says, round by round,
which were expected to fail before the implementation of that round was written.

Third round: the tests about ions and charge moved to test_textbook.py, since a cell now counts
electron pairs and charge follows from the record.
"""
from conftest import exact, water
from site_notation import BOND_AT_MOST_3, OCTET, PLACES

HYP = (OCTET, BOND_AT_MOST_3)


def _alanine():
    syms = ["C", "C", "C", "N", "O", "O"] + ["H"] * 7
    b = {(0, 1): 1, (1, 2): 1, (1, 3): 1, (2, 4): 2, (2, 5): 1,
         (0, 6): 1, (0, 7): 1, (0, 8): 1, (1, 9): 1, (3, 10): 1, (3, 11): 1, (5, 12): 1}
    return exact(syms, b)


def _but_2_ene():
    syms = ["C", "C", "C", "C"] + ["H"] * 8
    b = {(0, 1): 1, (1, 2): 2, (2, 3): 1,
         (0, 4): 1, (0, 5): 1, (0, 6): 1, (1, 7): 1, (2, 8): 1, (3, 9): 1, (3, 10): 1, (3, 11): 1}
    return exact(syms, b)


def _butenedioic_acid():
    syms = ["C", "C", "C", "C", "O", "O", "O", "O"] + ["H"] * 4
    b = {(0, 1): 1, (1, 2): 2, (2, 3): 1, (0, 4): 2, (0, 5): 1, (3, 6): 2, (3, 7): 1,
         (1, 8): 1, (2, 9): 1, (5, 10): 1, (7, 11): 1}
    return exact(syms, b)


def test_l_alanine_and_d_alanine_are_different_compounds():
    """L- and D-alanine are mirror images and are different compounds (only L is built into proteins).
    The notation offers no place to write which one is meant, so both are written the same way here."""
    l_form, d_form = _alanine(), _alanine()
    assert not l_form.same_as(d_form)


def test_cis_and_trans_but_2_ene_are_different_compounds():
    """cis- and trans-but-2-ene have the same bonds and different shapes, boiling points and energies."""
    cis, trans = _but_2_ene(), _but_2_ene()
    assert not cis.same_as(trans)


def test_diborane_exists():
    """B2H6 is a stable molecule in which two hydrogens bridge the two borons (each bridge half a pair
    to each boron)."""
    syms = ["B", "B"] + ["H"] * 6
    b = {(0, 2): 1, (0, 3): 1, (1, 4): 1, (1, 5): 1,
         (0, 6): 0.5, (1, 6): 0.5, (0, 7): 0.5, (1, 7): 0.5}
    d = exact(syms, b)
    assert d.knowing(*HYP).is_possible()
    assert d.charge() == 0


def test_the_hydroxyl_radical_exists():
    """OH with seven outer electrons is a real, very reactive species; one electron is unpaired."""
    radical = exact(["O", "H"], {(0, 1): 1})            # oxygen keeps two and a half pairs
    assert radical.charge() == 0
    assert radical.knowing(PLACES, BOND_AT_MOST_3).is_possible()     # it breaks no law
    assert not radical.knowing(OCTET).is_possible()                  # and its shell is not full


def test_maleic_and_fumaric_acid_are_different_compounds():
    """Maleic and fumaric acid, HOOC-CH=CH-COOH, have the same atoms and the same bonds. In maleic acid the
    two acid groups are on one side of the double bond and one can hold the other by a hydrogen bond
    inside the molecule; in fumaric acid they are on opposite sides and cannot reach each other. They
    are two compounds with very different melting points. What differs is the arrangement, which the
    notation does not write, so both are written the same way here."""
    maleic, fumaric = _butenedioic_acid(), _butenedioic_acid()
    for acid in (maleic, fumaric):                       # the record itself is sound
        assert acid.charge() == 0
        assert acid.knowing(*HYP).is_possible()
    assert not maleic.same_as(fumaric)


def test_a_site_can_carry_a_measured_energy():
    """The atomisation energy of water is a measured number (about 920 kJ/mol)."""
    w = water()
    assert hasattr(w, "energy")
