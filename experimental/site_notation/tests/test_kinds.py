"""Sixth round, 1 January 2027: the type of a column is a value of the one type of value, a subset of
the set of atoms, and a constraint may mention what the table says of it (outer electrons, places in
the shell). Narrowing the subset afterwards tightens every constraint that mentions it."""
from site_notation import (BOND_AT_MOST_3, NEUTRAL_ATOMS, OCTET, PLACES, Column, Param, Site, Type, aff)
from site_notation import NATURALS, NONNEGATIVE, interval, points, steps  # noqa: E402,F401,F811
from conftest import atom, hydroxide, water

KNOWN = (OCTET, NEUTRAL_ATOMS, BOND_AT_MOST_3)


def _two_atoms_n_or_o_with(hydrogens):
    """A group of two atoms, each nitrogen or oxygen, carrying the given number of hydrogens in all.
    How many pairs stay inside the group is not known, except that no electron is unpaired."""
    cols = [Column([Type(7, 7), Type(8, 8)], count=2)] + [atom("H")] * hydrogens
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    m[0][0] = aff(0, d=1)
    for k in range(1, n):
        m[0][k] = m[k][0] = 1
    return Site(cols, m, parameters={"d": steps(0, 12)})


def test_a_group_of_two_atoms_with_three_hydrogens_holds_one_nitrogen_and_one_oxygen():
    """N2 brings 10 outer electrons, NO 11, O2 12. With three hydrogens and nothing charged or unpaired,
    the electrons of the group are 3 + 2d, an odd number: only 11 fits. It is hydroxylamine, H2N-OH."""
    s = _two_atoms_n_or_o_with(3).knowing(*KNOWN)
    assert s.element_count_bounds(0, 7) == (1, 1)
    assert s.element_count_bounds(0, 8) == (1, 1)
    assert s.cell_bounds(0, 0) == (4, 4)


def test_the_same_group_with_four_hydrogens_holds_two_atoms_of_one_element():
    """An even number of electrons: N2 (hydrazine) or O2, never one of each."""
    s = _two_atoms_n_or_o_with(4).knowing(*KNOWN)
    assert s.element_count_bounds(0, 7) == (0, 2)
    one_of_each = s.narrow_types(0, [Type(7, 7), Type(8, 8)])      # the same set: nothing learned
    assert one_of_each.element_count_bounds(0, 7) == (0, 2)
    assert s.narrow_types(0, [Type(7, 7)]).cell_bounds(0, 0) == (3, 3)      # hydrazine: one bond, two lone pairs


def test_a_constraint_that_mentions_the_kind_tightens_when_the_kind_is_learned():
    """Written while the group may be nitrogen or oxygen; asked after it is known to be oxygen."""
    s = _two_atoms_n_or_o_with(2).knowing(*KNOWN)
    lo, hi = s.cell_bounds(0, 0)
    assert (lo, hi) == (4, 5)                                       # HN=NH has 4, HO-OH has 5
    assert s.narrow_types(0, [Type(8, 8)]).cell_bounds(0, 0) == (5, 5)
    assert s.narrow_types(0, [Type(7, 7)]).cell_bounds(0, 0) == (4, 4)


def test_of_a_column_with_one_element_the_count_of_that_element_is_its_count():
    assert water().element_count_bounds(0, 8) == (1, 1)
    assert water().element_count_bounds(0, 7) == (0, 0)


def test_merging_keeps_what_is_known_of_the_other_columns():
    """Merging the two hydrogens of water forgets what was written of each of them, and keeps what was
    written of the oxygen."""
    w = water().knowing(NEUTRAL_ATOMS).merge(1, 2)
    assert w.is_possible()
    h = hydroxide().knowing(NEUTRAL_ATOMS)
    assert not h.is_possible()
