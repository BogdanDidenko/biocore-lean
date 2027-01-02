"""The matrix of geometry (SPEC section 12): written before any implementation.

A cell holds the region of the vector from a column to another, seen from the first. Rules are
polynomials in the cells made of three operations: dot(r, r), dot(r, s), det(r, s, t). Distances are in
angstrom. The ranges of lengths and angles are wide textbook ranges chosen for the tests; they are not
sourced data. The names are fetched inside a fixture, so that while they do not exist each test fails
by itself and the rest of the suite runs.
"""
import math

import pytest
from conftest import NUCLIDE, aff, exact, steps
from site_notation import BOND_AT_MOST_3, NONNEGATIVE, Column, Site

C = {NUCLIDE["C"]}


@pytest.fixture
def g():
    from site_notation import geometry_rules            # length, angle, rule, dot, det, r
    return geometry_rules


def carbons(n):
    """n carbons in a chain; only their places matter here."""
    return exact(["C"] * n, {(i, i + 1): 1 for i in range(n - 1)})


# ---------------------------------------------------------------- the space itself

def test_paths_add_up(g):
    """A is 1 from B and B is 1 from C: A cannot be 3 from C."""
    s = carbons(3)
    near = [g.length(0, 1, 1, 1), g.length(1, 2, 1, 1)]
    assert s.placed(*near, g.length(0, 2, 2, 2)).is_possible()
    assert not s.placed(*near, g.length(0, 2, 3, 3)).is_possible()


def test_every_triangle_may_be_right_and_the_whole_impossible(g):
    """Three corners of a triangle of side 1 and a point 0.52 from each: every three distances form a
    triangle, and there is no such point (the nearest it can be to all three is 0.577)."""
    side = [g.length(i, j, 1, 1) for i, j in ((0, 1), (0, 2), (1, 2))]
    assert carbons(4).placed(*side, *[g.length(i, 3, 0.6, 0.6) for i in range(3)]).is_possible()
    assert not carbons(4).placed(*side, *[g.length(i, 3, 0.52, 0.52) for i in range(3)]).is_possible()


def test_five_points_cannot_be_equally_far_apart(g):
    """Space has three dimensions: four points can have all distances equal, five cannot."""
    def all_one(n):
        return carbons(n).placed(*[g.length(i, j, 1, 1) for i in range(n) for j in range(i + 1, n)])
    assert all_one(4).is_possible()
    assert not all_one(5).is_possible()


# ---------------------------------------------------------------- mirror forms and islands

CENTRE = (["C", "N", "C", "C", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1})


def centre(g, *more):
    """An atom with four neighbours, every angle between 100 and 120 degrees."""
    rules = [g.length(0, k, 1.0, 1.6) for k in range(1, 5)]
    rules += [g.angle(a, 0, b, 100, 120) for a in range(1, 5) for b in range(a + 1, 5)]
    return exact(*CENTRE).placed(*rules, *more)


def hand(g, lo, hi):
    return g.rule(g.det(g.r(0, 1), g.r(0, 2), g.r(0, 3)), (lo, hi))


def test_both_hands_exist_and_nothing_lies_between(g):
    """Left and right are two islands: no admissible shape is flat."""
    assert centre(g, hand(g, 0.1, 10)).is_possible()
    assert centre(g, hand(g, -10, -0.1)).is_possible()
    assert not centre(g, hand(g, -0.05, 0.05)).is_possible()


def test_the_two_hands_are_different_records(g):
    """Two of the neighbours are made different (one carbon is carbon-13), so all four differ."""
    def rec(lo, hi):
        syms, b = ["C", "N", "C", "C13", "H"], CENTRE[1]
        return exact(syms, b).placed(hand(g, lo, hi))
    assert rec(0.1, 10).same_as(rec(0.1, 10))
    assert not rec(0.1, 10).same_as(rec(-10, -0.1))


def test_a_centre_with_two_equal_neighbours_has_no_hands(g):
    """With two equal neighbours the mirror image is the same compound: renumbering them undoes it."""
    def rec(lo, hi):
        return exact(*CENTRE).placed(hand(g, lo, hi))
    assert rec(0.1, 10).same_as(rec(-10, -0.1))


# ---------------------------------------------------------------- weak contacts

def acid(g, side):
    """The atoms O, C, C, C, C, O of HOOC-CH=CH-COOH that matter. `side` is +1 when the groups are on
    one side of the double bond (maleic) and -1 when on opposite sides (fumaric); flat at the double bond."""
    s = exact(["O", "C", "C", "C", "C", "O"], {(0, 1): 1, (1, 2): 1, (2, 3): 2, (3, 4): 1, (4, 5): 1})
    x = g.r(2, 3)
    flat = g.rule(g.det(g.r(2, 1), x, g.r(3, 4)), (-0.02, 0.02))
    # the parts of the two vectors across the axis point the same way or opposite ways
    across = g.dot(g.r(2, 1), g.r(3, 4)) * g.dot(x, x) - g.dot(g.r(2, 1), x) * g.dot(g.r(3, 4), x)
    where = g.rule(across, (0.1, 50) if side > 0 else (-50, -0.1))
    return s.placed(g.length(0, 1, 1.16, 1.40), g.length(1, 2, 1.44, 1.54), g.length(2, 3, 1.29, 1.39),
                    g.length(3, 4, 1.44, 1.54), g.length(4, 5, 1.16, 1.40),
                    g.angle(0, 1, 2, 108, 128), g.angle(1, 2, 3, 114, 134),
                    g.angle(2, 3, 4, 114, 134), g.angle(3, 4, 5, 108, 128), flat, where)


def test_only_maleic_acid_can_bring_its_two_groups_into_contact(g):
    """A hydrogen bond needs the two oxygens roughly 2.5 to 3.2 apart."""
    assert acid(g, +1).placed(g.length(0, 5, 2.5, 3.2)).is_possible()
    assert acid(g, -1).is_possible()
    assert not acid(g, -1).placed(g.length(0, 5, 2.5, 3.2)).is_possible()


# ---------------------------------------------------------------- turning

def test_an_atom_that_turns_about_a_bond_stays_on_a_ring(g):
    """A hydrogen of a methyl group: its distance to the next carbon does not change while it turns,
    and it is never on the axis."""
    s = exact(["H", "C", "C"], {(0, 1): 1, (1, 2): 1}).placed(
        g.length(0, 1, 1.09, 1.09), g.length(1, 2, 1.54, 1.54), g.angle(0, 1, 2, 110, 110))
    d = math.sqrt(1.09 ** 2 + 1.54 ** 2 - 2 * 1.09 * 1.54 * math.cos(math.radians(110)))
    lo, hi = s.distance_bounds(0, 2)
    assert lo == pytest.approx(d, abs=0.02) and hi == pytest.approx(d, abs=0.02)


def test_both_ends_of_ethane_turn(g):
    """H on one carbon, H on the other, each turning: nearest when they face each other, farthest when
    opposite. The bounds come out of the paths adding up; nothing about the pair is written."""
    s = exact(["H", "C", "C", "H"], {(0, 1): 1, (1, 2): 1, (2, 3): 1}).placed(
        g.length(0, 1, 1.09, 1.09), g.length(1, 2, 1.54, 1.54), g.length(2, 3, 1.09, 1.09),
        g.angle(0, 1, 2, 110, 110), g.angle(1, 2, 3, 110, 110))
    a = math.radians(110)
    along, out = 1.54 - 2 * 1.09 * math.cos(a), 1.09 * math.sin(a)
    lo, hi = s.distance_bounds(0, 3)
    assert lo == pytest.approx(along, abs=0.05)
    assert hi == pytest.approx(math.hypot(along, 2 * out), abs=0.05)


def test_a_bent_region_leaves_out_its_own_middle(g):
    """The "banana": a piece of a ring, a quarter turn to each side of a direction b at right angles to
    the axis a. The middle of the straight line between its two ends is not in it (an ellipsoid around
    the region would contain it). Columns: 0 our atom, 1 end of a, 2 end of b, 3 the moving atom."""
    def s(*more):
        return carbons(4).placed(
            g.length(0, 1, 1, 1), g.length(0, 2, 1, 1), g.angle(1, 0, 2, 90, 90),
            g.length(0, 3, 0.95, 1.05), g.rule(g.dot(g.r(0, 3), g.r(0, 1)), (-0.05, 0.05)),
            g.rule(g.dot(g.r(0, 3), g.r(0, 2)), (0, 2)), *more)
    assert s().is_possible()
    assert s(g.rule(g.dot(g.r(0, 3), g.r(0, 2)), (0, 0.01))).is_possible()        # an end
    assert not s(g.rule(g.dot(g.r(0, 3), g.r(0, 2)), (0, 0.01)), g.length(0, 3, 0, 0.5)).is_possible()


# ---------------------------------------------------------------- groups of unknown atoms

def chain_group(g, lo, hi, *more):
    """P, Q, a point T and a group of n carbons that is a chain from P to Q. P and Q are 15 apart, T is
    12 off the middle of the line between them."""
    half = math.hypot(7.5, 12)
    n = aff(n=1)
    b = [[0] * 4 for _ in range(4)]
    b[0][3] = b[3][0] = b[1][3] = b[3][1] = b[2][3] = b[3][2] = 1
    b[3][3] = aff(k=1)
    s = Site([Column(C), Column(C), Column(C), Column(C, n)], b, {"n": steps(lo, hi), "k": NONNEGATIVE})
    return s.placed(g.length(0, 1, 15, 15), g.length(0, 2, half, half), g.length(1, 2, half, half),
                    g.chain(0, 3, 1, longest_bond=1.6), *more)


def test_a_group_of_unknown_atoms_reaches_a_point_only_when_it_is_long_enough(g):
    """Any atom x of the chain has |x - P| + |x - Q| <= 1.6 (n + 1). To come within 3.5 of T it needs
    n + 1 >= 2 sqrt(7.5^2 + 8.5^2) / 1.6 = 14.2, so n >= 14."""
    contact = g.length(2, 3, 0, 3.5)
    assert not chain_group(g, 1, 13, contact).is_possible()
    assert chain_group(g, 14, 14, contact).is_possible()


def test_a_measured_distance_limits_the_number_of_unknown_atoms(g):
    """P and Q are 15 apart and the chain between them has bonds of at most 1.6: at least 9 atoms."""
    assert chain_group(g, 1, 99).count_bounds(3)[0] == 9


# ---------------------------------------------------------------- rules that are products of unknowns

def test_pairs_between_two_groups_of_unknown_size_are_limited():
    """Two groups of one or two atoms share at most 3 x 2 x 2 pairs."""
    s = Site([Column(C, aff(n=1)), Column(C, aff(m=1))], [[0, aff(x=1)], [aff(x=1), 0]],
             {"n": steps(1, 2), "m": steps(1, 2), "x": NONNEGATIVE})
    assert s.knowing(BOND_AT_MOST_3).cell_bounds(0, 1) == (0, 12)


def test_pairs_inside_a_group_of_unknown_size_are_limited():
    """One or two atoms: at most 3 pairs between them and 4 kept by each."""
    s = Site([Column(C, aff(n=1))], [[aff(x=1)]], {"n": steps(1, 2), "x": NONNEGATIVE})
    assert s.knowing(BOND_AT_MOST_3).cell_bounds(0, 0) == (0, 11)
