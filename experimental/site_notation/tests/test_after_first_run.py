"""Tests added after the first run. Each says why it was added. The tests of the first run are unchanged."""
from conftest import atom
from site_notation import ALL, BOND_AT_MOST_3, STANDARD_VALENCES, Column, Param, Site, aff

HYP = (STANDARD_VALENCES, BOND_AT_MOST_3)


def _hydroxyl_with_remainder():
    cols = [atom("O"), atom("H"), Column(types=ALL, count=aff(0, u=1))]
    m = [[0, 1, 1],
         [1, 0, 0],
         [1, 0, aff(0, p=1)]]
    return Site(cols, m, {"u": Param(min=0, whole=True), "p": Param(min=0)})


def test_a_hydroxyl_group_with_a_remainder_column_satisfies_the_valences():
    """Added on 30 December 2026. `test_beyond.py::test_a_hydroxyl_group_can_be_written_as_a_site_of_its_own`
    fails because it writes the group with nothing around it. The author of the library pointed out that a
    site is a part of a centre; written as a part, with one column for everything else and one bond from
    the oxygen into it, the group is accepted. The earlier claim that the notation cannot say that a bond
    leaves the site was wrong and was removed from SPEC.md."""
    s = _hydroxyl_with_remainder()
    assert s.problems() == []
    assert s.is_possible(HYP)


def test_the_remainder_of_a_hydroxyl_group_is_not_empty_and_has_no_upper_size():
    s = _hydroxyl_with_remainder()
    lo, hi = s.count_bounds(2, HYP)
    assert lo == 1 and hi == float("inf")
