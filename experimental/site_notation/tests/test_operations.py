"""The algebra of the notation: merge, split, narrow. Written before the implementation."""
import pytest

from conftest import atom, bonds_unknown, exact, formaldehyde, methanol, water
from site_notation import (ALL, BOND_AT_MOST_3, STANDARD_VALENCES, Column, Constraint,
                           Param, Site, Type, aff)

HYP = (STANDARD_VALENCES, BOND_AT_MOST_3)


def test_merging_the_two_hydrogens_of_water_gives_a_group_of_two():
    m = water().merge(1, 2)
    assert len(m.columns) == 2
    assert m.count_bounds(1) == (2, 2)
    assert m.cell_bounds(0, 1) == (2, 2)      # two O-H bonds in total
    assert m.cell_bounds(1, 1) == (0, 0)      # no bond between the hydrogens
    assert m.elements() == {8: 1, 1: 2}


def test_splitting_one_hydrogen_back_out_gives_water_again():
    m = water().merge(1, 2)
    back = m.split(1, atom("H"), with_others={0: 1}, inside_part=0, part_with_rest=0)
    assert back.same_as(water())


def test_grouping_by_type_gives_the_formula_and_the_bond_totals_between_kinds():
    g = methanol().by_type()
    assert g.elements() == {6: 1, 8: 1, 1: 4}
    assert len(g.columns) == 3
    assert g.total_bonds_bounds() == (5, 5)


def test_merging_atoms_of_different_elements_forgets_how_many_of_each():
    """A column is `count` atoms each of one of the listed types; after merging an oxygen and a
    hydrogen the record no longer says that there is one of each."""
    m = water().merge(0, 1)
    with pytest.raises(ValueError):
        m.elements()


def test_the_total_of_bonds_is_fixed_by_the_atoms_under_the_valences():
    """With ordinary valences the total of bond orders is half the sum of the valences, whatever the structure."""
    assert bonds_unknown(["C", "O", "H", "H", "H", "H"]).total_bonds_bounds(HYP) == (5, 5)
    assert bonds_unknown(["C", "C", "H", "H", "H", "H", "H", "H"]).total_bonds_bounds(HYP) == (7, 7)
    assert methanol().total_bonds_bounds() == (5, 5)


def test_split_keeps_the_three_equalities():
    cols = [atom("C"), atom("H"), Column(types=ALL, count=aff(0, k=1))]
    params = {"k": Param(min=1, whole=True), "p": Param(min=0), "x": Param(min=0, max=3)}
    m = [[0, 1, aff(0, x=1)],
         [1, 0, 0],
         [aff(0, x=1), 0, aff(0, p=1)]]
    s = Site(columns=cols, bonds=m, parameters=params)
    t = s.split(2, atom("O"), with_others={0: 1, 1: 0}, inside_part=0, part_with_rest=aff(0, q=1),
                new_parameters={"q": Param(min=0, max=3)})
    # count: rest + part = before
    for k in (1, 2, 5):
        vals = {"k": k, "p": 4.0, "x": 2.0, "q": 1.0}
        assert t.value(t.columns[2].count, vals) + t.value(t.columns[3].count, vals) == s.value(s.columns[2].count, vals)
        for y in (0, 1):
            assert t.value(t.bonds[2][y], vals) + t.value(t.bonds[3][y], vals) == s.value(s.bonds[2][y], vals)
        assert (t.value(t.bonds[2][2], vals) + t.value(t.bonds[3][3], vals) + t.value(t.bonds[2][3], vals)
                == s.value(s.bonds[2][2], vals))


def test_merge_undoes_split():
    cols = [atom("C"), atom("H"), Column(types=ALL, count=aff(0, k=1))]
    params = {"k": Param(min=1, whole=True), "p": Param(min=0), "x": Param(min=0, max=3)}
    m = [[0, 1, aff(0, x=1)],
         [1, 0, 0],
         [aff(0, x=1), 0, aff(0, p=1)]]
    s = Site(columns=cols, bonds=m, parameters=params)
    t = s.split(2, atom("O"), with_others={0: 1, 1: 0}, inside_part=0, part_with_rest=1)
    u = t.merge(2, 3)
    vals = {"k": 3, "p": 2.5, "x": 1.0}
    assert u.value(u.columns[2].count, vals) == s.value(s.columns[2].count, vals)
    for i in range(3):
        for j in range(3):
            assert u.value(u.bonds[i][j], vals) == s.value(s.bonds[i][j], vals)


def test_narrowing_never_adds_possibilities():
    wide = bonds_unknown(["C", "O", "H", "H", "H", "H"])
    narrow = wide.narrow(Constraint({"b0_1": 1}, "==", 1, "the carbon-oxygen bond is single"))
    a = wide.solutions(HYP)
    b = narrow.solutions(HYP)
    assert len(b) == 1
    assert all(any(x.same_as(y) for y in a) for x in b)


def test_what_holds_for_the_coarse_record_holds_for_the_fine_one():
    """Bounds computed on a merged record contain the bounds of the record it was merged from."""
    fine = bonds_unknown(["C", "O", "H", "H"])
    coarse = fine.merge(2, 3)
    lo_c, hi_c = coarse.cell_bounds(0, 2, HYP)       # carbon to the pair of hydrogens
    lo_f1, hi_f1 = fine.cell_bounds(0, 2, HYP)
    lo_f2, hi_f2 = fine.cell_bounds(0, 3, HYP)
    assert lo_c <= lo_f1 + lo_f2 and hi_f1 + hi_f2 <= hi_c
