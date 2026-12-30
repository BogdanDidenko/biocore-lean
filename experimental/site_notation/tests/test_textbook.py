"""Textbook facts, written before the implementation.

Each test states a fact of general chemistry in its docstring and asks the type for it.
None of these facts was chosen because the type can express it; the ones the type is
known not to express are in test_beyond.py.
"""
import pytest

from conftest import (NUCLIDE, atom, benzene, bonds_unknown, exact, formaldehyde,
                      hydrogen_molecule, methane, methanol, together, water)
from site_notation import (ALL, BOND_AT_MOST_3, STANDARD_VALENCES, Column, Constraint,
                           Param, Site, Type, aff)

HYP = (STANDARD_VALENCES, BOND_AT_MOST_3)


# ---------- exact, fully known molecules -------------------------------------------------

def test_water_is_a_well_formed_site():
    """Water is one oxygen bonded once to each of two hydrogens."""
    assert water().problems() == []


def test_water_satisfies_the_textbook_valences():
    """In water oxygen has two bonds and each hydrogen one."""
    assert water().is_possible(HYP)


def test_the_two_hydrogens_of_water_are_interchangeable():
    """The two hydrogens of water cannot be told apart: two kinds of atom, not three."""
    assert water().classes() == 2
    assert water().renamings() == 2


def test_the_four_hydrogens_of_methane_are_interchangeable():
    """Methane: every permutation of its four hydrogens leaves it unchanged (4! = 24)."""
    assert methane().classes() == 2
    assert methane().renamings() == 24


def test_renumbering_the_atoms_gives_the_same_site():
    """The order in which atoms are listed carries no chemistry."""
    a = exact(["O", "H", "H"], {(0, 1): 1, (0, 2): 1})
    b = exact(["H", "O", "H"], {(1, 0): 1, (1, 2): 1})
    assert a.same_as(b)


def test_ethanol_and_dimethyl_ether_are_different():
    """Ethanol and dimethyl ether have the same formula C2H6O and are different compounds."""
    ethanol = exact(["C", "C", "O", "H", "H", "H", "H", "H", "H"],
                    {(0, 1): 1, (1, 2): 1, (0, 3): 1, (0, 4): 1, (0, 5): 1, (1, 6): 1, (1, 7): 1, (2, 8): 1})
    ether = exact(["C", "O", "C", "H", "H", "H", "H", "H", "H"],
                  {(0, 1): 1, (1, 2): 1, (0, 3): 1, (0, 4): 1, (0, 5): 1, (2, 6): 1, (2, 7): 1, (2, 8): 1})
    assert ethanol.elements() == ether.elements() == {6: 2, 1: 6, 8: 1}
    assert not ethanol.same_as(ether)


def test_propan_1_ol_and_propan_2_ol_are_different():
    """The hydroxyl group on the end carbon or on the middle carbon gives two compounds."""
    one = exact(["C", "C", "C", "O"] + ["H"] * 8,
                {(0, 1): 1, (1, 2): 1, (0, 3): 1, (3, 4): 1,
                 (0, 5): 1, (0, 6): 1, (1, 7): 1, (1, 8): 1, (2, 9): 1, (2, 10): 1, (2, 11): 1})
    two = exact(["C", "C", "C", "O"] + ["H"] * 8,
                {(0, 1): 1, (1, 2): 1, (1, 3): 1, (3, 4): 1,
                 (0, 5): 1, (0, 6): 1, (0, 7): 1, (1, 8): 1, (2, 9): 1, (2, 10): 1, (2, 11): 1})
    assert not one.same_as(two)


def test_an_oxygen_with_three_hydrogens_breaks_the_valences():
    """A neutral oxygen does not hold three hydrogens."""
    h3o = exact(["O", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1})
    assert not h3o.is_possible(HYP)


def test_dioxygen_written_with_a_double_bond_satisfies_the_valences():
    """O2 is written O=O."""
    assert exact(["O", "O"], {(0, 1): 2}).is_possible(HYP)


# ---------- benzene and delocalised bonds ------------------------------------------------

def test_benzene_has_twelve_renamings_when_its_ring_bonds_are_equal():
    """All six carbon-carbon bonds of benzene are equal; the ring has the symmetry of a hexagon (12)."""
    b = benzene([1.5] * 6)
    assert b.renamings() == 12
    assert b.classes() == 2
    assert b.is_possible(HYP)


def test_a_kekule_structure_has_only_half_of_that_symmetry():
    """A single Kekule drawing, with alternating single and double bonds, has a three-fold ring (6)."""
    assert benzene([1, 2, 1, 2, 1, 2]).renamings() == 6


def test_benzene_as_a_set_contains_both_kekule_structures_and_the_equal_one():
    """The two Kekule drawings and the equal-bond picture describe one molecule."""
    syms = ["C"] * 6 + ["H"] * 6
    n = 12
    m = [[0] * n for _ in range(n)]
    for k in range(6):
        i, j = k, (k + 1) % 6
        v = aff(0, a=1) if k % 2 == 0 else aff(3, a=-1)
        m[i][j] = v
        m[j][i] = v
        m[k][6 + k] = 1
        m[6 + k][k] = 1
    s = Site(columns=[atom(x) for x in syms], bonds=m, parameters={"a": Param(min=1, max=2)})
    assert s.is_possible(HYP)
    for value in (1, 1.5, 2):
        assert s.admits(a=value)
    assert s.at(a=1).same_as(benzene([1, 2, 1, 2, 1, 2]))
    assert s.at(a=2).same_as(benzene([2, 1, 2, 1, 2, 1]))
    assert s.at(a=1.5).same_as(benzene([1.5] * 6))
    assert not s.admits(a=2.5)


# ---------- from the atoms alone ---------------------------------------------------------

def test_one_carbon_one_oxygen_two_hydrogens_can_only_be_formaldehyde():
    """CH2O with ordinary valences has one structure: H2C=O."""
    sols = bonds_unknown(["C", "O", "H", "H"]).solutions(HYP)
    assert len(sols) == 1
    assert sols[0].same_as(formaldehyde())


def test_one_carbon_one_oxygen_four_hydrogens_can_only_be_methanol():
    """A site belongs to one molecule. The only molecule with the atoms CH4O and ordinary valences is methanol.
    (Formaldehyde together with a hydrogen molecule has the same atoms and is two molecules, so two sites.)"""
    sols = bonds_unknown(["C", "O", "H", "H", "H", "H"]).solutions(HYP)
    assert len(sols) == 1
    assert sols[0].same_as(methanol())


def test_two_carbons_and_six_hydrogens_can_only_be_ethane():
    """One molecule with the atoms C2H6: ethane. (Ethene with H2, and ethyne with two H2, are several molecules.)"""
    sols = bonds_unknown(["C", "C", "H", "H", "H", "H", "H", "H"]).solutions(HYP)
    ethane = exact(["C", "C"] + ["H"] * 6,
                   {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1, (1, 5): 1, (1, 6): 1, (1, 7): 1})
    assert len(sols) == 1
    assert sols[0].same_as(ethane)


def test_two_oxygens_and_two_hydrogens_can_only_be_hydrogen_peroxide():
    """One molecule with the atoms H2O2: HO-OH. (O2 with H2 is two molecules.)"""
    sols = bonds_unknown(["O", "O", "H", "H"]).solutions(HYP)
    peroxide = exact(["O", "O", "H", "H"], {(0, 1): 1, (0, 2): 1, (1, 3): 1})
    assert len(sols) == 1
    assert sols[0].same_as(peroxide)


def test_two_separate_molecules_are_not_one_site():
    """Formaldehyde and a hydrogen molecule side by side are two molecules; one record cannot be both."""
    two = together(formaldehyde(), hydrogen_molecule())
    assert two.problems() != []
    assert not two.is_possible(HYP)


def _two_hydroxyls(with_r):
    """Two O-H groups that are not bonded to each other, as in a diol; each oxygen has one more bond."""
    cols = [atom("O"), atom("H"), atom("O"), atom("H")]
    m = [[0, 1, 0, 0],
         [1, 0, 0, 0],
         [0, 0, 0, 1],
         [0, 0, 1, 0]]
    if not with_r:
        return Site(columns=cols, bonds=m)
    cols.append(Column(types=ALL, count=aff(0, u=1)))
    m = [row + [0] for row in m] + [[0, 0, 0, 0, aff(0, p=1)]]
    m[0][4] = m[4][0] = 1
    m[2][4] = m[4][2] = 1
    return Site(columns=cols, bonds=m, parameters={"u": Param(min=0, whole=True), "p": Param(min=0)})


def test_two_islands_of_a_site_are_one_molecule_when_both_are_bonded_into_r():
    """The two hydroxyl groups of a diol are not bonded to each other; the rest of the molecule joins them."""
    s = _two_hydroxyls(with_r=True)
    assert s.problems() == []
    assert s.is_possible(HYP)


def test_two_islands_with_nothing_between_them_are_not_one_site():
    """The same two groups with no R are two separate pieces."""
    s = _two_hydroxyls(with_r=False)
    assert s.problems() != []
    assert not s.is_possible(HYP)


def test_one_carbon_and_three_hydrogens_form_no_closed_shell_molecule():
    """CH3 is a radical: no molecule, and no set of molecules, with ordinary valences has these atoms."""
    assert not bonds_unknown(["C", "H", "H", "H"]).is_possible(HYP)


def test_one_nitrogen_and_three_hydrogens_can_only_be_ammonia():
    """NH3."""
    sols = bonds_unknown(["N", "H", "H", "H"]).solutions(HYP)
    ammonia = exact(["N", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1})
    assert len(sols) == 1 and sols[0].same_as(ammonia)


# ---------- an atom whose element is not known -------------------------------------------

def _n_or_o():
    return Column(types=[Type((7, 8), (7, 8))], count=1)


def test_nitrogen_or_oxygen_with_two_hydrogens_and_a_carbon_is_nitrogen():
    """In X-ray structures N and O look alike. An atom bonded to a carbon and carrying two hydrogens is N."""
    cols = [_n_or_o(), atom("C")] + [atom("H")] * 5
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    for i, j in [(0, 1), (0, 2), (0, 3), (1, 4), (1, 5), (1, 6)]:
        m[i][j] = m[j][i] = 1
    s = Site(columns=cols, bonds=m)
    assert s.possible_elements(0, HYP) == [7]


def test_nitrogen_or_oxygen_with_one_hydrogen_and_a_carbon_is_oxygen():
    """The same atom carrying one hydrogen is O (as in methanol)."""
    cols = [_n_or_o(), atom("C")] + [atom("H")] * 4
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    for i, j in [(0, 1), (0, 2), (1, 3), (1, 4), (1, 5)]:
        m[i][j] = m[j][i] = 1
    s = Site(columns=cols, bonds=m)
    assert s.possible_elements(0, HYP) == [8]


# ---------- isotopes ---------------------------------------------------------------------

def test_mass_numbers_of_water_heavy_water_and_labelled_water():
    """H2O has mass number 18; D2O 20; water with oxygen-18 20."""
    assert water().mass_number_bounds() == (18, 18)
    assert water(h1="D", h2="D").mass_number_bounds() == (20, 20)
    assert water(o="O18").mass_number_bounds() == (20, 20)


def test_water_with_an_oxygen_of_unknown_isotope_weighs_between_18_and_20():
    """Stable oxygen has 8, 9 or 10 neutrons."""
    s = Site(columns=[Column(types=[Type(8, (8, 10))], count=1), atom("H"), atom("H")],
             bonds=[[0, 1, 1], [1, 0, 0], [1, 0, 0]])
    assert s.mass_number_bounds() == (18, 20)


def test_a_label_changes_the_atom_and_nothing_else():
    """Water with oxygen-18 has the same bonds and the same symmetry as ordinary water, and is a different site."""
    a, b = water(), water(o="O18")
    assert a.bonds == b.bonds
    assert a.classes() == b.classes() == 2
    assert not a.same_as(b)
    assert a.elements() == b.elements()


def test_in_hdo_the_two_hydrogens_are_no_longer_interchangeable():
    """Semi-heavy water HDO: three different atoms."""
    hdo = water(h1="H", h2="D")
    assert hdo.classes() == 3
    assert hdo.renamings() == 1


# ---------- groups of unknown size -------------------------------------------------------

def _methyl_with_group(types, **extra):
    """A carbon with three hydrogens and one bond into a group of unknown size."""
    cols = [atom("C"), atom("H"), atom("H"), atom("H"), Column(types=types, count=aff(0, u=1))]
    params = {"u": Param(min=0, whole=True), "p": Param(min=0)}
    m = [[0, 1, 1, 1, 1],
         [1, 0, 0, 0, 0],
         [1, 0, 0, 0, 0],
         [1, 0, 0, 0, 0],
         [1, 0, 0, 0, aff(0, p=1)]]
    return Site(columns=cols, bonds=m, parameters=params, **extra)


def test_a_group_that_an_atom_is_bonded_to_is_not_empty():
    """A bond needs an atom at its other end."""
    s = _methyl_with_group(ALL)
    lo, hi = s.count_bounds(4, (BOND_AT_MOST_3,))
    assert lo >= 1


def test_an_empty_group_has_no_bonds():
    """Nothing can be bonded to a group with no atoms in it."""
    cols = [atom("O"), atom("H"), atom("H"), Column(types=ALL, count=0)]
    ok = Site(columns=cols, bonds=[[0, 1, 1, 0], [1, 0, 0, 0], [1, 0, 0, 0], [0, 0, 0, 0]])
    bad = Site(columns=cols, bonds=[[0, 1, 1, 1], [1, 0, 0, 0], [1, 0, 0, 0], [1, 0, 0, 0]])
    assert ok.problems() == []
    assert bad.problems() != []


def test_water_with_an_empty_group_is_water():
    """Adding an empty group changes nothing."""
    cols = [atom("O"), atom("H"), atom("H"), Column(types=ALL, count=0)]
    s = Site(columns=cols, bonds=[[0, 1, 1, 0], [1, 0, 0, 0], [1, 0, 0, 0], [0, 0, 0, 0]])
    assert s.elements() == {8: 1, 1: 2}
    assert s.is_possible(HYP)


def test_a_group_of_hydrogens_on_a_methyl_carbon_bonded_once_holds_exactly_one_hydrogen_if_it_has_no_inner_bonds():
    """CH3-X where X is hydrogens only, with no H-H bond among them: X is one hydrogen, the molecule is methane."""
    s = _methyl_with_group([Type(1, 0)], constraints=[Constraint({"p": 1}, "==", 0, "no bond inside the group")])
    assert s.count_bounds(4, HYP) == (1, 1)


def test_a_group_of_carbons_and_hydrogens_on_a_methyl_carbon_has_at_least_one_carbon_or_is_one_hydrogen():
    """CH3-R with R made of carbon and hydrogen: R is not empty, and with no hypothesis on its inside it has no upper size."""
    s = _methyl_with_group([Type(6, 6), Type(1, 0)])
    lo, hi = s.count_bounds(4, HYP)
    assert lo == 1
    assert hi == float("inf")


def test_the_ester_group_with_one_unknown_remainder():
    """R-C(=O)-O-C: the carbonyl carbon has one bond left for the remainder, the other carbon three."""
    cols = [atom("C"), atom("O"), atom("O"), atom("C"), Column(types=ALL, count=aff(0, k=1))]
    params = {"k": Param(min=0, whole=True), "p": Param(min=0), "x": Param(min=0), "y": Param(min=0)}
    m = [[0, 2, 1, 0, aff(0, x=1)],
         [2, 0, 0, 0, 0],
         [1, 0, 0, 1, 0],
         [0, 0, 1, 0, aff(0, y=1)],
         [aff(0, x=1), 0, 0, aff(0, y=1), aff(0, p=1)]]
    s = Site(columns=cols, bonds=m, parameters=params)
    assert s.cell_bounds(0, 4, HYP) == (1, 1)
    assert s.cell_bounds(3, 4, HYP) == (3, 3)


def test_the_remainder_of_an_ester_group_has_at_least_two_atoms():
    """The smallest ester, methyl formate, has four atoms outside the group. One single atom cannot be the
    whole remainder: it would be bonded once to the carbonyl carbon and three times to the other carbon,
    closing a four-membered ring that contains a triple bond."""
    cols = [atom("C"), atom("O"), atom("O"), atom("C"), Column(types=ALL, count=aff(0, k=1))]
    params = {"k": Param(min=0, whole=True), "p": Param(min=0)}
    m = [[0, 2, 1, 0, 1],
         [2, 0, 0, 0, 0],
         [1, 0, 0, 1, 0],
         [0, 0, 1, 0, 3],
         [1, 0, 0, 3, aff(0, p=1)]]
    s = Site(columns=cols, bonds=m, parameters=params)
    lo, hi = s.count_bounds(4, HYP)
    assert lo >= 2


def test_the_two_oxygens_of_formate_are_interchangeable():
    """In the formate ion the two carbon-oxygen bonds are equal (one and a half each)."""
    formate = exact(["C", "H", "O", "O"], {(0, 1): 1, (0, 2): 1.5, (0, 3): 1.5})
    assert formate.classes() == 3
    assert formate.renamings() == 2
