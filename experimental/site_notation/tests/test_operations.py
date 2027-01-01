"""The algebra of the notation: merge, split, narrow. Third round: cells count electron pairs."""
import pytest

from conftest import atom, bonds_unknown, exact, formaldehyde, methanol, water
from site_notation import (NUCLIDES, BOND_AT_MOST_3, NEUTRAL_ATOMS, OCTET, Column, Constraint,
                           Param, Site, Type, aff)
from site_notation import NATURALS, NONNEGATIVE, interval, points, steps  # noqa: E402,F401,F811

HYP = (OCTET, BOND_AT_MOST_3)
HYPN = (OCTET, NEUTRAL_ATOMS, BOND_AT_MOST_3)


def test_merging_the_two_hydrogens_of_water_gives_a_group_of_two():
    m = water().merge(1, 2)
    assert len(m.columns) == 2
    assert m.count_bounds(1) == (2, 2)
    assert m.cell_bounds(0, 1) == (2, 2)      # two pairs shared with oxygen in total
    assert m.cell_bounds(1, 1) == (0, 0)      # the hydrogens keep nothing between themselves
    assert m.elements() == {8: 1, 1: 2}
    assert m.charge() == 0


def test_splitting_one_hydrogen_back_out_gives_water_again():
    m = water().merge(1, 2)
    back = m.split(1, atom("H"), with_others={0: 1}, inside_part=0, part_with_rest=0)
    assert back.same_as(water())


def test_grouping_by_type_gives_the_formula_and_the_totals_between_kinds():
    g = methanol().by_type()
    assert g.elements() == {6: 1, 8: 1, 1: 4}
    assert len(g.columns) == 3
    assert g.total_pairs_bounds() == (7, 7)
    assert g.charge() == 0


def test_merging_keeps_charge_and_the_total_of_pairs():
    """Forgetting which atom is which changes neither the electrons nor the charge."""
    from conftest import formate
    f = formate()
    m = f.merge(2, 3)                           # the two oxygens as one group
    assert m.cell_bounds(0, 2) == (3, 3)        # three pairs between carbon and the two oxygens
    assert m.cell_bounds(2, 2) == (5, 5)        # five pairs kept inside the group
    assert m.charge() == f.charge() == -1
    assert m.total_pairs_bounds() == f.total_pairs_bounds() == (9, 9)
    assert m.knowing(*HYP).is_possible()


def test_merging_atoms_of_different_elements_forgets_how_many_of_each():
    """A column is `count` atoms each of one of the listed types; after merging an oxygen and a
    hydrogen the record no longer says that there is one of each. (Knowledge is never merged; a column
    with several types exists only where it is missing.)"""
    m = water().merge(0, 1)
    with pytest.raises(ValueError):
        m.elements()


def test_the_total_of_pairs_is_fixed_by_the_atoms_and_the_charge():
    """Half the outer electrons, whatever the structure. No hypothesis is needed."""
    assert bonds_unknown(["C", "O", "H", "H", "H", "H"]).total_pairs_bounds() == (7, 7)
    assert bonds_unknown(["C", "C", "H", "H", "H", "H", "H", "H"]).total_pairs_bounds() == (7, 7)
    assert bonds_unknown(["N", "H", "H", "H", "H"], charge=1).total_pairs_bounds() == (4, 4)
    assert methanol().total_pairs_bounds() == (7, 7)


def test_the_total_of_shared_pairs_is_fixed_under_the_octet_rule():
    """With four pairs around C and O and one around H, the number of bonds follows from the atoms."""
    assert bonds_unknown(["C", "O", "H", "H", "H", "H"]).knowing(*HYP).shared_pairs_bounds() == (5, 5)
    assert bonds_unknown(["C", "C", "H", "H", "H", "H", "H", "H"]).knowing(*HYP).shared_pairs_bounds() == (7, 7)


def test_split_keeps_the_three_equalities():
    cols = [atom("C"), atom("H"), Column(types=NUCLIDES, count=aff(0, k=1))]
    params = {"k": NATURALS, "p": NONNEGATIVE, "x": interval(0, 3)}
    m = [[0, 1, aff(0, x=1)],
         [1, 0, 0],
         [aff(0, x=1), 0, aff(0, p=1)]]
    s = Site(columns=cols, bonds=m, parameters=params,
             constraints=[Constraint({"k": 1}, ">=", 1, "the group holds at least the atom split from it")])
    t = s.split(2, atom("O"), with_others={0: 1, 1: 0}, inside_part=2, part_with_rest=aff(0, q=1),
                new_parameters={"q": interval(0, 3)})
    for k in (1, 2, 5):
        vals = {"k": k, "p": 4.0, "x": 2.0, "q": 1.0}
        assert t.value(t.columns[2].count, vals) + t.value(t.columns[3].count, vals) == s.value(s.columns[2].count, vals)
        for y in (0, 1):
            assert t.value(t.bonds[2][y], vals) + t.value(t.bonds[3][y], vals) == s.value(s.bonds[2][y], vals)
        assert (t.value(t.bonds[2][2], vals) + t.value(t.bonds[3][3], vals) + t.value(t.bonds[2][3], vals)
                == s.value(s.bonds[2][2], vals))


def test_merge_undoes_split():
    cols = [atom("C"), atom("H"), Column(types=NUCLIDES, count=aff(0, k=1))]
    params = {"k": NATURALS, "p": NONNEGATIVE, "x": interval(0, 3)}
    m = [[0, 1, aff(0, x=1)],
         [1, 0, 0],
         [aff(0, x=1), 0, aff(0, p=1)]]
    s = Site(columns=cols, bonds=m, parameters=params,
             constraints=[Constraint({"k": 1}, ">=", 1, "the group holds at least the atom split from it")])
    t = s.split(2, atom("O"), with_others={0: 1, 1: 0}, inside_part=2, part_with_rest=1)
    u = t.merge(2, 3)
    vals = {"k": 3, "p": 5.5, "x": 1.0}
    assert u.value(u.columns[2].count, vals) == s.value(s.columns[2].count, vals)
    for i in range(3):
        for j in range(3):
            assert u.value(u.bonds[i][j], vals) == s.value(s.bonds[i][j], vals)


def test_narrowing_never_adds_possibilities():
    wide = bonds_unknown(["C", "O", "H", "H"])
    narrow = wide.narrow(Constraint({"l0": 1}, "==", 0, "the carbon keeps no pair to itself"))
    a = wide.knowing(*HYP).solutions()
    b = narrow.knowing(*HYP).solutions()
    assert len(b) == 1
    assert all(any(x.same_as(y) for y in a) for x in b)


def test_what_holds_for_the_coarse_record_holds_for_the_fine_one():
    """Bounds computed on a merged record contain the bounds of the record it was merged from."""
    fine = bonds_unknown(["C", "O", "H", "H"])
    coarse = fine.merge(2, 3)
    lo_c, hi_c = coarse.knowing(*HYP).cell_bounds(0, 2)       # carbon to the pair of hydrogens
    lo_f1, hi_f1 = fine.knowing(*HYP).cell_bounds(0, 2)
    lo_f2, hi_f2 = fine.knowing(*HYP).cell_bounds(0, 3)
    assert lo_c <= lo_f1 + lo_f2 and hi_f1 + hi_f2 <= hi_c
