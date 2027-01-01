"""Textbook facts. Third round: a cell counts electron pairs, and the diagonal holds the pairs
a column keeps to itself. Written before the implementation of that round.

Each test states a fact of general chemistry in its docstring and asks the type for it.
The facts the type is known not to express are in test_beyond.py.
"""
import pytest

from conftest import (ammonium, atom, benzene, bonds_unknown, exact, formaldehyde, formate,
                      hydrogen_molecule, hydronium, hydroxide, methane, methanol, together, water)
from site_notation import (NUCLIDES, BOND_AT_MOST_3, NEUTRAL_ATOMS, OCTET, PLACES, Column, Constraint,
                           Param, Site, Type, aff)
from site_notation import NATURALS, NONNEGATIVE, interval, points, steps  # noqa: E402,F401,F811

# Knowledge about a site is written into the record as constraints: `site.knowing(...)`.
HYP = (OCTET, BOND_AT_MOST_3)                       # every shell is full: four pairs around C, N, O; one around H
HYPN = (OCTET, NEUTRAL_ATOMS, BOND_AT_MOST_3)       # and no atom carries a charge


def _elements_of_x(site, facts):
    """Which of N and O column 0 can be, the element being fixed first and the knowledge written after."""
    return [p for p in (7, 8) if site.narrow_types(0, [Type(p, p)]).knowing(*facts).is_possible()]


# ---------- exact, fully known molecules -------------------------------------------------

def test_water_is_a_well_formed_site():
    """Water: oxygen shares one pair with each of two hydrogens and keeps two pairs to itself."""
    w = water()
    assert w.problems() == []
    assert w.bonds[0][0] == 2


def test_water_satisfies_the_octet_rule():
    """Around the oxygen of water there are four pairs, around each hydrogen one."""
    assert water().knowing(*HYP).is_possible()
    assert water().knowing(*HYPN).is_possible()


def test_water_hydroxide_and_hydronium_differ_in_the_pairs_oxygen_keeps_and_in_charge():
    """OH-, H2O and H3O+ all have eight outer electrons. Oxygen keeps three, two and one pair,
    and the charges are -1, 0 and +1. The charge is not written anywhere; it follows."""
    assert hydroxide().charge() == -1
    assert water().charge() == 0
    assert hydronium().charge() == 1
    for s in (hydroxide(), water(), hydronium()):
        assert s.total_pairs_bounds() == (4, 4)
        assert s.knowing(*HYP).is_possible()
    assert hydroxide().column_charge(0) == -1
    assert hydronium().column_charge(0) == 1
    assert not hydroxide().knowing(*HYPN).is_possible()


def test_the_ammonium_ion():
    """NH4+: nitrogen shares four pairs and keeps none; the charge is +1 and sits, by the usual
    bookkeeping, on the nitrogen."""
    a = ammonium()
    assert a.knowing(*HYP).is_possible()
    assert a.charge() == 1
    assert a.column_charge(0) == 1
    assert all(a.column_charge(k) == 0 for k in range(1, 5))


def test_carbon_monoxide():
    """CO: three shared pairs and one pair kept by each atom; neutral as a whole."""
    co = exact(["C", "O"], {(0, 1): 3}, lone={0: 1, 1: 1})
    assert co.knowing(*HYP).is_possible()
    assert co.charge() == 0
    assert co.column_charge(0) == -1 and co.column_charge(1) == 1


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


def test_a_neutral_oxygen_does_not_hold_three_hydrogens():
    """H3O with no charge is not a molecule: its oxygen would have nine electrons around it."""
    h3o = exact(["O", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1})
    assert not h3o.knowing(*HYP).is_possible()


def test_dioxygen_written_with_a_double_bond_satisfies_the_octet_rule():
    """O2 is written O=O, each oxygen keeping two pairs."""
    assert exact(["O", "O"], {(0, 1): 2}).knowing(*HYPN).is_possible()


# ---------- smeared electrons ------------------------------------------------------------

def test_benzene_has_twelve_renamings_when_its_ring_bonds_are_equal():
    """All six carbon-carbon bonds of benzene are equal; the ring has the symmetry of a hexagon (12)."""
    b = benzene([1.5] * 6)
    assert b.renamings() == 12
    assert b.classes() == 2
    assert b.knowing(*HYPN).is_possible()


def test_a_kekule_drawing_has_only_half_of_that_symmetry():
    """A single Kekule drawing, with alternating single and double bonds, has a three-fold ring (6)."""
    assert benzene([1, 2, 1, 2, 1, 2]).renamings() == 6


def test_the_two_oxygens_of_formate_are_interchangeable_and_the_ion_carries_minus_one():
    """In the formate ion the two carbon-oxygen bonds are equal (one and a half pairs each) and each
    oxygen keeps two and a half pairs. Nature does not tell the oxygens apart: the values are exact."""
    f = formate()
    assert f.problems() == []
    assert f.parameters == {}
    assert f.classes() == 3
    assert f.renamings() == 2
    assert f.knowing(*HYP).is_possible()
    assert f.charge() == -1
    assert f.column_charge(2) == -0.5 and f.column_charge(3) == -0.5


def _formamide(t="t"):
    """H-C(=O)-NH2 with one pair smeared unequally over O, C and N. The share is not a number that
    can be measured in pairs between two atoms; it is written with a formal symbol."""
    syms = ["C", "O", "N", "H", "H", "H"]
    b = {(0, 1): aff(2, **{t: -1}), (0, 2): aff(1, **{t: 1}), (0, 3): 1, (2, 4): 1, (2, 5): 1}
    lone = {0: 0, 1: aff(2, **{t: 1}), 2: aff(1, **{t: -1}), 3: 0, 4: 0, 5: 0}
    return exact(syms, b, lone=lone, formal_symbols=[t])


def test_an_unequally_smeared_pair_is_written_with_a_formal_symbol_and_is_exact_knowledge():
    """Formamide: the C-O bond is between double and single, the C-N bond between single and double.
    The record has no parameter: it is one picture, not a set of pictures."""
    f = _formamide()
    assert f.problems() == []
    assert f.parameters == {}
    assert f.is_exact()
    assert f.knowing(*HYP).is_possible()


def test_what_is_counted_does_not_depend_on_the_symbol():
    """Whatever the share, there are four pairs around C, N and O, nine pairs in all, and no net charge."""
    f = _formamide()
    assert f.total_pairs_bounds() == (9, 9)
    assert f.charge() == 0
    assert f.column_charge(1) == aff(0, t=-1)      # oxygen: minus the share
    assert f.column_charge(2) == aff(0, t=1)       # nitrogen: plus the share
    assert f.cell_bounds(0, 1) == (1, 2)


def test_the_same_smearing_written_with_the_complementary_share_is_the_same_site():
    """Writing the share as s = 1 - t describes the same molecule."""
    syms = ["C", "O", "N", "H", "H", "H"]
    b = {(0, 1): aff(1, s=1), (0, 2): aff(2, s=-1), (0, 3): 1, (2, 4): 1, (2, 5): 1}
    lone = {0: 0, 1: aff(3, s=-1), 2: aff(0, s=1), 3: 0, 4: 0, 5: 0}
    other = exact(syms, b, lone=lone, formal_symbols=["s"])
    assert _formamide().same_as(other)


def test_a_smeared_record_is_not_the_same_as_one_of_its_drawings():
    """The drawing with C=O double and C-N single is a different record from the smeared one."""
    drawing = exact(["C", "O", "N", "H", "H", "H"], {(0, 1): 2, (0, 2): 1, (0, 3): 1, (2, 4): 1, (2, 5): 1})
    assert not _formamide().same_as(drawing)


def test_a_condition_with_a_symbol_must_hold_for_every_value_of_it():
    """If the oxygen's own pairs do not follow the share, the count around oxygen depends on the symbol
    and the octet rule fails."""
    syms = ["C", "O", "N", "H", "H", "H"]
    b = {(0, 1): aff(2, t=-1), (0, 2): aff(1, t=1), (0, 3): 1, (2, 4): 1, (2, 5): 1}
    lone = {0: 0, 1: 2, 2: aff(1, t=-1), 3: 0, 4: 0, 5: 0}
    bad = exact(syms, b, lone=lone, formal_symbols=["t"])
    assert not bad.knowing(*HYP).is_possible()


# ---------- from the atoms alone ---------------------------------------------------------

def test_one_carbon_one_oxygen_two_hydrogens_with_no_charged_atom_can_only_be_formaldehyde():
    """CH2O: the only molecule in which no atom carries a charge is H2C=O."""
    sols = bonds_unknown(["C", "O", "H", "H"]).knowing(*HYPN).solutions()
    assert len(sols) == 1
    assert sols[0].same_as(formaldehyde())


def test_without_that_condition_the_same_atoms_have_three_octet_structures():
    """Neutral as a whole and four pairs around C and O: formaldehyde; H-C=O-H with minus on carbon and
    plus on oxygen (a drawing of hydroxycarbene); and C=OH2 with two minus on carbon and two plus on oxygen."""
    sols = bonds_unknown(["C", "O", "H", "H"]).knowing(*HYP).solutions()
    carbene = exact(["C", "O", "H", "H"], {(0, 1): 2, (0, 2): 1, (1, 3): 1}, lone={0: 1, 1: 1})
    oxonium = exact(["C", "O", "H", "H"], {(0, 1): 2, (1, 2): 1, (1, 3): 1}, lone={0: 2, 1: 0})
    assert len(sols) == 3
    for expected in (formaldehyde(), carbene, oxonium):
        assert any(s.same_as(expected) for s in sols)


def test_one_carbon_one_oxygen_four_hydrogens_can_only_be_methanol():
    """A site belongs to one molecule. The only molecule with the atoms CH4O and no charged atom is methanol."""
    sols = bonds_unknown(["C", "O", "H", "H", "H", "H"]).knowing(*HYPN).solutions()
    assert len(sols) == 1
    assert sols[0].same_as(methanol())


def test_two_carbons_and_six_hydrogens_can_only_be_ethane():
    """One molecule with the atoms C2H6: ethane."""
    sols = bonds_unknown(["C", "C", "H", "H", "H", "H", "H", "H"]).knowing(*HYPN).solutions()
    ethane = exact(["C", "C"] + ["H"] * 6,
                   {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1, (1, 5): 1, (1, 6): 1, (1, 7): 1})
    assert len(sols) == 1
    assert sols[0].same_as(ethane)


def test_two_oxygens_and_two_hydrogens_can_only_be_hydrogen_peroxide():
    """One molecule with the atoms H2O2 and no charged atom: HO-OH."""
    sols = bonds_unknown(["O", "O", "H", "H"]).knowing(*HYPN).solutions()
    peroxide = exact(["O", "O", "H", "H"], {(0, 1): 1, (0, 2): 1, (1, 3): 1})
    assert len(sols) == 1
    assert sols[0].same_as(peroxide)


def test_one_carbon_and_three_hydrogens_form_no_closed_shell_molecule():
    """CH3 is a radical: seven outer electrons do not make whole pairs."""
    assert not bonds_unknown(["C", "H", "H", "H"]).knowing(*HYP).is_possible()


def test_one_nitrogen_and_three_hydrogens_can_only_be_ammonia():
    """NH3, the nitrogen keeping one pair."""
    sols = bonds_unknown(["N", "H", "H", "H"]).knowing(*HYPN).solutions()
    ammonia = exact(["N", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1})
    assert len(sols) == 1 and sols[0].same_as(ammonia)
    assert sols[0].charge() == 0


def test_one_nitrogen_and_four_hydrogens_with_charge_plus_one_can_only_be_ammonium():
    """NH4 with one electron fewer: the ammonium ion. With no charge the same atoms form nothing."""
    sols = bonds_unknown(["N", "H", "H", "H", "H"], charge=1).knowing(*HYP).solutions()
    assert len(sols) == 1 and sols[0].same_as(ammonium())
    assert not bonds_unknown(["N", "H", "H", "H", "H"], charge=0).knowing(*HYP).is_possible()


def test_two_separate_molecules_are_not_one_site():
    """Formaldehyde and a hydrogen molecule side by side are two molecules; one record cannot be both."""
    two = together(formaldehyde(), hydrogen_molecule())
    assert two.problems() != []
    assert not two.knowing(*HYP).is_possible()


def _two_hydroxyls(with_r):
    """Two O-H groups that are not bonded to each other, as in a diol; each oxygen has one more bond."""
    cols = [atom("O"), atom("H"), atom("O"), atom("H")]
    m = [[2, 1, 0, 0],
         [1, 0, 0, 0],
         [0, 0, 2, 1],
         [0, 0, 1, 0]]
    if not with_r:
        return Site(columns=cols, bonds=m)
    cols.append(Column(types=NUCLIDES, count=aff(0, u=1)))
    m = [row + [0] for row in m] + [[0, 0, 0, 0, aff(0, p=1)]]
    m[0][4] = m[4][0] = 1
    m[2][4] = m[4][2] = 1
    return Site(columns=cols, bonds=m, parameters={"u": NATURALS, "p": NONNEGATIVE})


def test_two_islands_of_a_site_are_one_molecule_when_both_are_bonded_into_r():
    """The two hydroxyl groups of a diol are not bonded to each other; the rest of the molecule joins them."""
    s = _two_hydroxyls(with_r=True)
    assert s.problems() == []
    assert s.knowing(*HYP).is_possible()


def test_two_islands_with_nothing_between_them_are_not_one_site():
    """The same two groups with no R are two separate pieces."""
    s = _two_hydroxyls(with_r=False)
    assert s.problems() != []
    assert not s.knowing(*HYP).is_possible()


# ---------- an atom whose element is not known -------------------------------------------

def _n_or_o_with(hydrogens_on_x):
    """X-CH3 where X is nitrogen or oxygen and carries the given number of hydrogens.
    The pairs X keeps to itself are not known either."""
    cols = [Column(types=[Type((7, 8), (7, 8))], count=1), atom("C")] + [atom("H")] * (3 + hydrogens_on_x)
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    m[0][0] = aff(0, lx=1)
    pairs = [(0, 1), (1, 2), (1, 3), (1, 4)] + [(0, 5 + k) for k in range(hydrogens_on_x)]
    for i, j in pairs:
        m[i][j] = m[j][i] = 1
    return Site(columns=cols, bonds=m, parameters={"lx": steps(0, 4)})


def test_nitrogen_or_oxygen_with_two_hydrogens_and_a_carbon_is_nitrogen_if_it_is_not_charged():
    """In X-ray structures N and O look alike. An uncharged atom bonded to a carbon and carrying two
    hydrogens is N (methylamine)."""
    assert _elements_of_x(_n_or_o_with(2), HYPN) == [7]


def test_the_same_atom_may_be_a_charged_oxygen():
    """Without the condition that it is uncharged, oxygen is possible too: protonated methanol, CH3-OH2+."""
    assert _elements_of_x(_n_or_o_with(2), HYP) == [7, 8]


def test_nitrogen_or_oxygen_with_one_hydrogen_and_a_carbon_is_oxygen_if_it_is_not_charged():
    """The same atom carrying one hydrogen and no charge is O (methanol)."""
    assert _elements_of_x(_n_or_o_with(1), HYPN) == [8]


def test_that_an_atom_is_uncharged_can_be_written_before_its_element_is_known():
    """The same question as above, with the knowledge written into the record first and the element
    asked after. "This atom is uncharged" is one fact about the atom; the record should be able to
    hold it whatever the element turns out to be."""
    assert _n_or_o_with(2).knowing(*HYPN).possible_elements(0) == [7]


def test_what_is_written_as_knowledge_is_in_the_record():
    """Knowledge is not a mode of the question: it is constraints of the record, each with its reason,
    and every question is then asked of the record alone."""
    s = bonds_unknown(["C", "O", "H", "H"])
    k = s.knowing(OCTET)
    assert len(k.constraints) > len(s.constraints)
    assert all(c.because for c in k.constraints)
    assert k.is_possible() and k.knowing(NEUTRAL_ATOMS).is_possible()


def test_an_exact_record_that_contradicts_what_is_known_stands_for_nothing():
    """Hydroxide is a record; "no atom carries a charge" is false of it, and the two together are empty."""
    assert hydroxide().is_possible()
    assert not hydroxide().knowing(NEUTRAL_ATOMS).is_possible()


def test_the_only_condition_that_is_a_law_is_the_room_in_the_shell():
    """An atom cannot have more pairs around it than its shell has places: one for H, four for C, N, O.
    Radicals and ions satisfy it; a carbon with five bonds does not."""
    ch5 = exact(["C", "H", "H", "H", "H", "H"], {(0, k): 1 for k in range(1, 6)}, lone={0: 0})
    assert not ch5.knowing(PLACES).is_possible()
    for s in (water(), hydroxide(), hydronium(), ammonium(), exact(["O", "H"], {(0, 1): 1})):
        assert s.knowing(PLACES).is_possible()


# ---------- isotopes ---------------------------------------------------------------------

def test_mass_numbers_of_water_heavy_water_and_labelled_water():
    """H2O has mass number 18; D2O 20; water with oxygen-18 20."""
    assert water().mass_number_bounds() == (18, 18)
    assert water(h1="D", h2="D").mass_number_bounds() == (20, 20)
    assert water(o="O18").mass_number_bounds() == (20, 20)


def test_water_with_an_oxygen_of_unknown_isotope_weighs_between_18_and_20():
    """Stable oxygen has 8, 9 or 10 neutrons."""
    s = Site(columns=[Column(types=[Type(8, (8, 10))], count=1), atom("H"), atom("H")],
             bonds=[[2, 1, 1], [1, 0, 0], [1, 0, 0]])
    assert s.mass_number_bounds() == (18, 20)


def test_a_label_changes_the_atom_and_nothing_else():
    """Water with oxygen-18 has the same pairs and the same symmetry as ordinary water, and is a different site."""
    a, b = water(), water(o="O18")
    assert a.bonds == b.bonds
    assert a.classes() == b.classes() == 2
    assert not a.same_as(b)
    assert a.elements() == b.elements()
    assert a.charge() == b.charge() == 0


def test_in_hdo_the_two_hydrogens_are_no_longer_interchangeable():
    """Semi-heavy water HDO: three different atoms."""
    hdo = water(h1="H", h2="D")
    assert hdo.classes() == 3
    assert hdo.renamings() == 1


# ---------- groups of unknown size -------------------------------------------------------

def _methyl_with_group(types, **extra):
    """A carbon with three hydrogens and one pair shared with a group of unknown size."""
    cols = [atom("C"), atom("H"), atom("H"), atom("H"), Column(types=types, count=aff(0, u=1))]
    params = {"u": NATURALS, "p": NONNEGATIVE}
    m = [[0, 1, 1, 1, 1],
         [1, 0, 0, 0, 0],
         [1, 0, 0, 0, 0],
         [1, 0, 0, 0, 0],
         [1, 0, 0, 0, aff(0, p=1)]]
    return Site(columns=cols, bonds=m, parameters=params, **extra)


def test_a_group_that_an_atom_is_bonded_to_is_not_empty():
    """A bond needs an atom at its other end."""
    s = _methyl_with_group(NUCLIDES)
    lo, hi = s.knowing(BOND_AT_MOST_3).count_bounds(4)
    assert lo >= 1


def test_an_empty_group_has_no_pairs():
    """Nothing can be shared with, or kept by, a group with no atoms in it."""
    cols = [atom("O"), atom("H"), atom("H"), Column(types=NUCLIDES, count=0)]
    ok = Site(columns=cols, bonds=[[2, 1, 1, 0], [1, 0, 0, 0], [1, 0, 0, 0], [0, 0, 0, 0]])
    bad = Site(columns=cols, bonds=[[2, 1, 1, 1], [1, 0, 0, 0], [1, 0, 0, 0], [1, 0, 0, 0]])
    worse = Site(columns=cols, bonds=[[2, 1, 1, 0], [1, 0, 0, 0], [1, 0, 0, 0], [0, 0, 0, 1]])
    assert ok.problems() == []
    assert bad.problems() != []
    assert worse.problems() != []


def test_water_with_an_empty_group_is_water():
    """Adding an empty group changes nothing."""
    cols = [atom("O"), atom("H"), atom("H"), Column(types=NUCLIDES, count=0)]
    s = Site(columns=cols, bonds=[[2, 1, 1, 0], [1, 0, 0, 0], [1, 0, 0, 0], [0, 0, 0, 0]])
    assert s.elements() == {8: 1, 1: 2}
    assert s.knowing(*HYP).is_possible()
    assert s.same_as(water())


def test_a_group_of_hydrogens_on_a_methyl_carbon_holds_exactly_one_hydrogen_if_it_keeps_no_pairs_inside():
    """CH3-X where X is hydrogens only and holds no pair inside: X is one hydrogen, the molecule is methane."""
    s = _methyl_with_group([Type(1, 0)], constraints=[Constraint({"p": 1}, "==", 0, "no pair inside the group")])
    assert s.knowing(*HYP).count_bounds(4) == (1, 1)


def test_a_group_of_carbons_and_hydrogens_on_a_methyl_carbon_is_not_empty_and_has_no_upper_size():
    """CH3-R with R made of carbon and hydrogen: R is not empty, and with nothing known of its inside it has no upper size."""
    s = _methyl_with_group([Type(6, 6), Type(1, 0)])
    lo, hi = s.knowing(*HYP).count_bounds(4)
    assert lo == 1
    assert hi == float("inf")


def _ester(x, y, extra_params=None):
    """R-C(=O)-O-C: four known atoms and the group R, with x and y pairs from the two carbons into R."""
    cols = [atom("C"), atom("O"), atom("O"), atom("C"), Column(types=NUCLIDES, count=aff(0, k=1))]
    params = {"k": NATURALS, "p": NONNEGATIVE}
    params.update(extra_params or {})
    m = [[0, 2, 1, 0, x],
         [2, 2, 0, 0, 0],
         [1, 0, 2, 1, 0],
         [0, 0, 1, 0, y],
         [x, 0, 0, y, aff(0, p=1)]]
    return Site(columns=cols, bonds=m, parameters=params)


def test_the_ester_group_shares_one_pair_and_three_pairs_with_r():
    """R-C(=O)-O-C: the carbonyl carbon has one pair left for R, the other carbon three."""
    s = _ester(aff(0, x=1), aff(0, y=1), {"x": NONNEGATIVE, "y": NONNEGATIVE})
    assert s.knowing(*HYP).cell_bounds(0, 4) == (1, 1)
    assert s.knowing(*HYP).cell_bounds(3, 4) == (3, 3)


def test_the_remainder_of_an_ester_group_has_at_least_two_atoms():
    """The smallest ester, methyl formate, has four atoms outside the group. One single atom cannot be the
    whole remainder: it would be bonded once to the carbonyl carbon and three times to the other carbon,
    closing a four-membered ring that contains a triple bond."""
    s = _ester(1, 3)
    lo, hi = s.knowing(*HYP).count_bounds(4)
    assert lo >= 2
