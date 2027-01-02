"""Examples from outside this project: what a method for regions must get right.

They run the three methods of comparison/alves_lavor_2026 and not yet the site notation, whose
geometry is not implemented; the same two cases are to be given to it when it is."""
import os
import sys

import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "comparison", "alves_lavor_2026"))
import compare  # noqa: E402

PRINTED = [[4.2, 4.569], [6.023, 6.2], [7.722, 7.776]]      # Alves and Lavor 2026, section 3(a)


def _all(case):
    cs, rs, cj, sh = case
    circle = compare.Circle(*cs, *rs)
    return compare.method_a(cs, rs, cj, sh), compare.method_b(circle, cj, sh)[0], compare.method_c(cs, rs, cj, sh, circle)[0]


def test_the_printed_example_of_alves_and_lavor():
    a, b, c = _all(compare.paper_example())
    for got in (a, b):
        for x, y in zip(got, PRINTED):
            assert x == pytest.approx(y, abs=0.0006)
    assert c == "possible"


def test_three_shells_that_meet_in_pairs_and_not_together():
    """The squares of the three distances add up to 15 on the whole circle; three times 1.84^2 is 10.2."""
    a, b, c = _all(compare.three_shells())
    assert b is None and c == "empty"
    assert a is not None            # comparing pairs does not notice it


def test_every_two_of_those_three_do_meet():
    cs, rs, cj, sh = compare.three_shells()
    circle = compare.Circle(*cs, *rs)
    for i, j in ((0, 1), (0, 2), (1, 2)):
        assert compare.method_c(cs, rs, [cj[i], cj[j]], [sh[i], sh[j]], circle)[0] == "possible"
