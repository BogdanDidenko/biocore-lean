"""Eighth round: naphthalene, the known trap of fractional bond orders.

Two benzene rings share one bond. With one and a half pairs on every ring bond, each of the two shared
carbons would have four and a half pairs around it. The same defect is reported for bond-electron
matrices with aromatic bonds of 1.5 in fused rings, as lone pairs of minus one half."""
from site_notation import NEUTRAL_ATOMS, OCTET, PLACES, aff
from conftest import exact

# carbons 0..9: C1 C2 C3 C4 C4a C5 C6 C7 C8 C8a; hydrogens 10..17 on C1..C4 and C5..C8
_WITH_H = [0, 1, 2, 3, 5, 6, 7, 8]


def _naphthalene(x, y, z, w, symbols=()):
    """x: the four bonds C1-C2, C3-C4, C5-C6, C7-C8; y: C2-C3 and C6-C7; z: the four bonds from the
    shared carbons to the rest of the rings; w: the bond the two rings share."""
    b = {(0, 1): x, (2, 3): x, (5, 6): x, (7, 8): x,
         (1, 2): y, (6, 7): y,
         (3, 4): z, (4, 5): z, (8, 9): z, (9, 0): z,
         (4, 9): w}
    for k, c in enumerate(_WITH_H):
        b[(c, 10 + k)] = 1
    return exact(["C"] * 10 + ["H"] * 8, b, lone={i: 0 for i in range(18)}, formal_symbols=symbols)


def test_one_and_a_half_pairs_on_every_ring_bond_is_rejected():
    n = _naphthalene(1.5, 1.5, 1.5, 1.5)
    assert not n.knowing(PLACES).is_possible()          # four and a half pairs around each shared carbon
    assert n.column_charge(4) == -0.5 and n.column_charge(9) == -0.5


def test_naphthalene_with_one_formal_symbol_holds_for_every_value_of_it():
    """How the pairs are spread over the fused rings is not a quantity of the notation: one symbol."""
    n = _naphthalene(aff(2, t=-0.5), aff(1, t=0.5), aff(1, t=0.5), aff(2, t=-1), symbols=("t",))
    assert n.problems() == []
    assert n.knowing(PLACES, OCTET, NEUTRAL_ATOMS).is_possible()
    assert n.total_pairs() == 24
    assert n.charge() == 0
    assert n.classes() == 5                             # three kinds of carbon, two kinds of hydrogen


def test_the_average_of_the_three_kekule_drawings_is_one_value_of_the_symbol():
    t = 2 / 3
    x, y, z, w = 2 - t / 2, 1 + t / 2, 1 + t / 2, 2 - t
    assert abs(x - 5 / 3) < 1e-12 and abs(w - 4 / 3) < 1e-12        # the bond orders the three drawings average to
    averaged = _naphthalene(x, y, z, w)
    assert averaged.knowing(PLACES, OCTET, NEUTRAL_ATOMS).is_possible()
    with_symbol = _naphthalene(aff(2, t=-0.5), aff(1, t=0.5), aff(1, t=0.5), aff(2, t=-1), symbols=("t",))
    assert with_symbol.at_symbols(t=t).same_as(averaged)
