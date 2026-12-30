"""Facts of chemistry that the draft type is known not to express.

They are ordinary tests. They are not marked as expected failures, so that what the
notation cannot say stays visible in every run. tests/PREDICTIONS.md says which were
expected to fail before the implementation was written.
"""
from conftest import atom, exact, water, together
from site_notation import BOND_AT_MOST_3, STANDARD_VALENCES, Site

HYP = (STANDARD_VALENCES, BOND_AT_MOST_3)


def _alanine():
    #          0    1    2    3    4    5    then hydrogens
    syms = ["C", "C", "C", "N", "O", "O"] + ["H"] * 7
    b = {(0, 1): 1, (1, 2): 1, (1, 3): 1, (2, 4): 2, (2, 5): 1,
         (0, 6): 1, (0, 7): 1, (0, 8): 1, (1, 9): 1, (3, 10): 1, (3, 11): 1, (5, 12): 1}
    return exact(syms, b)


def _but_2_ene():
    syms = ["C", "C", "C", "C"] + ["H"] * 8
    b = {(0, 1): 1, (1, 2): 2, (2, 3): 1,
         (0, 4): 1, (0, 5): 1, (0, 6): 1, (1, 7): 1, (2, 8): 1, (3, 9): 1, (3, 10): 1, (3, 11): 1}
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


def test_the_ammonium_ion_exists():
    """NH4+ is a stable ion with four N-H bonds."""
    ammonium = exact(["N", "H", "H", "H", "H"], {(0, k): 1 for k in range(1, 5)})
    assert ammonium.is_possible(HYP)


def test_carbon_monoxide_exists():
    """CO is a stable molecule with a triple bond between carbon and oxygen."""
    assert exact(["C", "O"], {(0, 1): 3}).is_possible(HYP)


def test_the_formate_ion_exists():
    """HCOO- is a stable ion; each oxygen has one and a half bonds to carbon and no hydrogen."""
    formate = exact(["C", "H", "O", "O"], {(0, 1): 1, (0, 2): 1.5, (0, 3): 1.5})
    assert formate.is_possible(HYP)


def test_diborane_exists():
    """B2H6 is a stable molecule in which two hydrogens bridge the two borons (each bridge bond one half)."""
    syms = ["B", "B"] + ["H"] * 6
    b = {(0, 2): 1, (0, 3): 1, (1, 4): 1, (1, 5): 1,
         (0, 6): 0.5, (1, 6): 0.5, (0, 7): 0.5, (1, 7): 0.5}
    assert exact(syms, b).is_possible(HYP)


def test_the_charge_of_the_formate_ion_is_minus_one():
    """HCOO- carries one negative charge."""
    formate = exact(["C", "H", "O", "O"], {(0, 1): 1, (0, 2): 1.5, (0, 3): 1.5})
    assert formate.charge() == -1


def test_two_waters_joined_by_a_hydrogen_bond_differ_from_two_separate_waters():
    """In the water dimer a hydrogen of one molecule is held by the oxygen of the other.
    The notation has no value for such a contact, so the dimer is written here as two waters side by side."""
    dimer = together(water(), water())
    apart = together(water(), water())
    assert not dimer.same_as(apart)


def test_a_hydroxyl_group_can_be_written_as_a_site_of_its_own():
    """The O-H group of an alcohol, taken by itself: oxygen has one bond to hydrogen and one bond that
    leaves the site. Written with what the notation has, the leaving bond cannot be stated."""
    hydroxyl = exact(["O", "H"], {(0, 1): 1})
    assert hydroxyl.is_possible(HYP)


def test_a_site_can_carry_a_measured_energy():
    """The atomisation energy of water is a measured number (about 920 kJ/mol)."""
    w = water()
    assert hasattr(w, "energy")
