"""Fourth-round addition, 1 January 2027: every kind of value has a declared set, and a value in a
record is a subset of it. Some of the sets are mathematical (whole numbers from 0), some are constants
of the library (the set of all atoms). "Nothing is known" is the whole set, not a special word."""
import pytest

from site_notation import (ELEMENTS, NATURAL, NATURALS, NONNEGATIVE, NUCLIDES, Column, Param, Site,
                           Type, aff)
from site_notation import NATURALS, NONNEGATIVE, interval, points, steps  # noqa: E402,F401,F811
from conftest import atom, water


def test_the_set_of_all_atoms_is_a_finite_set_of_pairs_that_exist():
    for pair in [(1, 0), (1, 1), (1, 2), (6, 6), (6, 8), (8, 8), (8, 10), (15, 17)]:
        assert pair in NUCLIDES
    assert (8, 0) not in NUCLIDES            # an oxygen without neutrons
    assert (1, 40) not in NUCLIDES
    assert {p for p, n in NUCLIDES} == set(ELEMENTS) == set(range(1, 119))


def test_the_atoms_found_in_nature_are_a_named_subset():
    assert NATURAL < NUCLIDES
    assert {n for p, n in NATURAL if p == 8} == {8, 9, 10}
    assert (6, 8) not in NATURAL             # carbon-14 is a label, made or traced, not part of the natural mix


def test_a_type_is_a_subset_of_the_set_of_all_atoms_however_it_is_written():
    a = Column([Type(8, (8, 10))])
    b = Column([Type(8, 8), Type(8, 9), Type(8, 10)])
    c = Column({(8, 8), (8, 9), (8, 10)})
    assert a.atoms == b.atoms == c.atoms == frozenset({(8, 8), (8, 9), (8, 10)})
    assert a.type_key() == b.type_key() == c.type_key()


def test_a_range_of_protons_and_neutrons_holds_only_atoms_that_exist():
    box = Column([Type((7, 8), (0, 400))])
    assert box.atoms == frozenset(x for x in NUCLIDES if x[0] in (7, 8))


def test_an_atom_that_does_not_exist_cannot_be_written():
    s = Site([Column([Type(8, 0)], 1)], [[3]])
    assert any("exist" in p for p in s.problems())
    assert not s.is_possible()


def _hydroxyl_in(types, k):
    """O-H bonded into a group of k atoms of the given type."""
    cols = [atom("O"), atom("H"), Column(types, count=k)]
    m = [[2, 1, 1], [1, 0, 0], [1, 0, aff(0, d=1)]]
    return Site(cols, m, parameters={"d": NONNEGATIVE})


def test_when_nothing_is_known_of_a_group_its_mass_and_protons_still_have_bounds():
    s = _hydroxyl_in(NUCLIDES, 5)
    heaviest = max(p + n for p, n in NUCLIDES)
    assert s.mass_number_bounds() == (17 + 5, 17 + 5 * heaviest)
    assert s.proton_number_bounds() == (9 + 5, 9 + 5 * 118)


def test_narrowing_a_type_is_taking_a_subset():
    s = _hydroxyl_in(NUCLIDES, 5)
    t = s.narrow_types(2, {x for x in NUCLIDES if x[0] <= 8})     # nothing heavier than oxygen
    assert t.columns[2].atoms < s.columns[2].atoms
    assert t.proton_number_bounds() == (9 + 5, 9 + 5 * 8)


def test_narrowing_cannot_widen_a_type():
    with pytest.raises(ValueError):
        water().narrow_types(0, NUCLIDES)


def test_the_two_sets_without_an_end_are_named_constants():
    """Whole numbers from 0 and numbers from 0 cannot be listed as finitely many intervals; they are
    constants of the library, like the set of all atoms."""
    assert NATURALS != NONNEGATIVE
    assert NATURALS != steps(0, 1000)


# ---------- sixth round: the type of a column is a value like any other ------------------------------
#
# A value is a subset of the possible in a declared set. The set may be a continuum (a cell) or a
# discrete set without order (the atoms). What is written as knowledge may refer to table properties of
# the type of a column (how many outer electrons its element brings), and it tightens by itself when
# the type is narrowed.

from site_notation import BOND_AT_MOST_3, NEUTRAL_ATOMS, OCTET  # noqa: E402

FACTS = (OCTET, NEUTRAL_ATOMS, BOND_AT_MOST_3)


def _x_methyl(types, hydrogens_on_x):
    """X-CH3, where X is one atom of the given type and carries the given number of hydrogens.
    The pairs X keeps are not known."""
    cols = [Column(types, 1), atom("C")] + [atom("H")] * (3 + hydrogens_on_x)
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    m[0][0] = aff(0, k=1)
    for i, j in [(0, 1), (1, 2), (1, 3), (1, 4)] + [(0, 5 + t) for t in range(hydrogens_on_x)]:
        m[i][j] = m[j][i] = 1
    return Site(cols, m, parameters={"k": steps(0, 4)})


def test_a_set_of_elements_that_are_not_neighbours_is_a_value_too():
    """Carbon or oxygen, not nitrogen: a subset without order. Uncharged and with full shells, X with one
    hydrogen is oxygen (methanol) and X with three is carbon (ethane)."""
    c_or_o = {(6, 6), (8, 8)}
    assert _x_methyl(c_or_o, 1).knowing(*FACTS).possible_elements(0) == [8]
    assert _x_methyl(c_or_o, 3).knowing(*FACTS).possible_elements(0) == [6]


def test_elements_from_different_rows_of_the_periodic_table():
    """Oxygen or chlorine: the outer electrons are 6 and 7 and the numbers of protons 8 and 17, so nothing
    here is a straight line in the number of protons. X with no hydrogen is chlorine (chloromethane), with
    one it is oxygen."""
    o_or_cl = {(8, 8), (17, 18)}
    assert _x_methyl(o_or_cl, 0).knowing(*FACTS).possible_elements(0) == [17]
    assert _x_methyl(o_or_cl, 1).knowing(*FACTS).possible_elements(0) == [8]


def test_in_a_group_the_same_value_says_how_many_atoms_of_each_kind():
    """Two atoms, each nitrogen or oxygen, carrying three hydrogens between them, uncharged, shells full,
    no unpaired electron. The electrons only add up for one nitrogen and one oxygen (hydroxylamine)."""
    cols = [Column([Type((7, 8), (7, 8))], 2)] + [atom("H")] * 3
    m = [[aff(0, d=1), 1, 1, 1], [1, 0, 0, 0], [1, 0, 0, 0], [1, 0, 0, 0]]
    s = Site(cols, m, parameters={"d": NATURALS}).knowing(*FACTS)
    assert s.is_possible()
    assert s.element_count_bounds(0, 7) == (1, 1)
    assert s.element_count_bounds(0, 8) == (1, 1)
