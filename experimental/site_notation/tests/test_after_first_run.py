"""Tests added after the first run. Each says why it was added. The tests of the first run are unchanged."""
from conftest import atom
from site_notation import NUCLIDES, BOND_AT_MOST_3, OCTET, Column, Param, Site, aff
from site_notation import NATURALS, NONNEGATIVE, interval, points, steps  # noqa: E402,F401,F811

HYP = (OCTET, BOND_AT_MOST_3)


def _hydroxyl_with_remainder():
    cols = [atom("O"), atom("H"), Column(types=NUCLIDES, count=aff(0, u=1))]
    m = [[2, 1, 1],
         [1, 0, 0],
         [1, 0, aff(0, p=1)]]
    return Site(cols, m, {"u": NATURALS, "p": NONNEGATIVE})


def test_a_hydroxyl_group_with_the_group_r_satisfies_the_octet_rule():
    """Added on 30 December 2026. A first-round test wrote the hydroxyl group with nothing around it and failed. The author of the library pointed out that a
    site is a part of a centre; written as a part, with one column for everything else and one bond from
    the oxygen into it, the group is accepted. The earlier claim that the notation cannot say that a bond
    leaves the site was wrong and was removed from SPEC.md."""
    s = _hydroxyl_with_remainder()
    assert s.problems() == []
    assert s.knowing(*HYP).is_possible()


def test_the_remainder_of_a_hydroxyl_group_is_not_empty_and_has_no_upper_size():
    s = _hydroxyl_with_remainder()
    lo, hi = s.knowing(*HYP).count_bounds(2)
    assert lo == 1 and hi == float("inf")
