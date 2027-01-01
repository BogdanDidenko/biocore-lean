"""Eighth round, 1 January 2027: the meeting of sites.

An interaction is the sites that meet, as they are, and one more table of pairs over their columns put
side by side: how the pairs lie after the meeting. The sites are ordinary records. Every atom after the
meeting is the atom at the same position before it, so atoms, isotopes and labels are conserved by
construction. What exists after the meeting is read from the table: its connected pieces.

A weak contact that involves electrons is a cell between two sites that holds a formal symbol."""
from site_notation import BOND_AT_MOST_3, NEUTRAL_ATOMS, OCTET, PLACES, aff, interval
from site_notation.interaction import Interaction, side_by_side
from conftest import ammonium, exact, hydronium, hydroxide, methane, water


def _apart(*sites):
    return Interaction(sites, side_by_side(sites))


def _water_dimer():
    """Two waters; the first gives a hydrogen (column 1) to the oxygen of the second (column 3)."""
    sites = [water(), water()]
    m = side_by_side(sites)
    m[0][0] = aff(2, t=1)                       # the donor oxygen keeps more
    m[0][1] = m[1][0] = aff(1, t=-1)            # its bond to the hydrogen gives way
    m[1][3] = m[3][1] = aff(0, t=1)             # the hydrogen shares with the accepting oxygen
    m[3][3] = aff(2, t=-1)                      # which keeps less
    return Interaction(sites, m, symbols={"t"})


def test_two_waters_that_do_not_touch_are_two_pieces_each_equal_to_water():
    apart = _apart(water(), water())
    assert apart.problems() == []
    pieces = apart.pieces()
    assert len(pieces) == 2
    assert all(p.same_as(water()) for p in pieces)
    assert all(x == 0 for row in apart.change() for x in row)


def test_a_hydrogen_bond_is_a_pair_partly_shared_written_with_a_formal_symbol():
    d = _water_dimer()
    assert d.problems() == []
    assert len(d.pieces()) == 1                                        # a complex is one piece
    assert d.knowing(PLACES, OCTET, BOND_AT_MOST_3).is_possible()      # one pair around H, four around each O, for every t
    assert d.state.total_pairs() == 8                                  # as in two waters
    assert d.state.column_charge(0) == aff(0, t=-1)
    assert d.state.column_charge(3) == aff(0, t=1)
    assert d.state.charge() == 0


def test_the_water_dimer_differs_from_two_waters_apart():
    """Failing since the first round as a test on one record; it can be written now."""
    assert not _water_dimer().same_as(_apart(water(), water()))


def test_the_two_ends_of_a_hydrogen_bond_are_no_contact_and_the_transfer_of_a_proton():
    d = _water_dimer()
    assert d.at_symbols(t=0).same_as(_apart(water(), water()))
    moved = d.at_symbols(t=1).pieces()
    assert len(moved) == 2
    small, large = sorted(moved, key=lambda p: len(p.columns))
    assert small.same_as(hydroxide()) and small.charge() == -1
    assert large.same_as(hydronium()) and large.charge() == 1


def _donated_to(acceptor, accepting_atom, kept):
    """Water gives a hydrogen to the given atom of the acceptor, which keeps `kept` pairs before."""
    sites = [water(), acceptor]
    a = 3 + accepting_atom
    m = side_by_side(sites)
    m[0][0] = aff(2, s=1)
    m[0][1] = m[1][0] = aff(1, s=-1)
    m[1][a] = m[a][1] = aff(0, s=1)
    m[a][a] = aff(kept, s=-1)
    return sites, m, a


def test_the_nitrogen_of_ammonium_cannot_accept_a_hydrogen_bond():
    """It keeps no pair to share."""
    sites, m, a = _donated_to(ammonium(), 0, kept=0)
    assert Interaction(sites, m, symbols={"s"}).problems() != []
    unknown_share = Interaction(sites, m, parameters={"s": interval(0, 1)})
    assert unknown_share.cell_bounds(1, a) == (0, 0)


def test_the_carbon_of_methane_cannot_accept_a_hydrogen_bond():
    sites, m, a = _donated_to(methane(), 0, kept=0)
    assert Interaction(sites, m, symbols={"s"}).problems() != []
    assert Interaction(sites, m, parameters={"s": interval(0, 1)}).cell_bounds(1, a) == (0, 0)


def test_the_oxygen_of_water_can():
    sites, m, a = _donated_to(water(), 0, kept=2)
    assert Interaction(sites, m, parameters={"s": interval(0, 1)}).knowing(PLACES).cell_bounds(1, a) == (0, 1)


def test_a_hydrogen_bond_in_which_the_bond_of_the_donor_does_not_weaken_is_rejected():
    """A hydrogen has one place: what it takes from the acceptor it gives back to its own bond."""
    sites = [water(), water()]
    m = side_by_side(sites)
    m[1][3] = m[3][1] = aff(0, t=1)
    m[3][3] = aff(2, t=-1)
    wrong = Interaction(sites, m, symbols={"t"})
    assert wrong.problems() == []                       # the pairs are conserved
    assert not wrong.knowing(PLACES).is_possible()      # but the hydrogen would hold more than one pair


def _ammonia():
    return exact(["N", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1})


def test_ammonia_and_borane_give_one_piece_with_charges_plus_one_and_minus_one():
    borane = exact(["B", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1})
    sites = [_ammonia(), borane]
    m = side_by_side(sites)
    m[0][0] = 0                                 # the pair the nitrogen kept
    m[0][4] = m[4][0] = 1                       # is now shared with the boron
    adduct = Interaction(sites, m)
    assert adduct.problems() == []
    assert len(adduct.pieces()) == 1
    assert adduct.knowing(PLACES, OCTET).is_possible()
    assert adduct.state.column_charge(0) == 1 and adduct.state.column_charge(4) == -1
    assert adduct.state.charge() == 0


def test_ammonia_cannot_give_its_pair_to_the_carbon_of_methane():
    sites = [_ammonia(), methane()]
    m = side_by_side(sites)
    m[0][0] = 0
    m[0][4] = m[4][0] = 1
    assert not Interaction(sites, m).knowing(PLACES).is_possible()      # five pairs around the carbon


def test_hydrogen_and_chlorine_give_two_molecules_of_hydrogen_chloride():
    h2 = exact(["H", "H"], {(0, 1): 1})
    cl2 = exact(["Cl", "Cl"], {(0, 1): 1})
    sites = [h2, cl2]
    m = side_by_side(sites)
    m[0][1] = m[1][0] = 0
    m[2][3] = m[3][2] = 0
    m[0][2] = m[2][0] = 1
    m[1][3] = m[3][1] = 1
    r = Interaction(sites, m)
    assert r.problems() == []
    pieces = r.pieces()
    hcl = exact(["H", "Cl"], {(0, 1): 1})
    assert len(pieces) == 2 and all(p.same_as(hcl) for p in pieces)


def test_the_labelled_oxygen_of_hydroxide_ends_in_the_methanol():
    """HO(-) with oxygen-18 and chloromethane give methanol and chloride. Which oxygen is in the product
    is not a separate statement: it is the atom at the same position."""
    labelled_hydroxide = exact(["O18", "H"], {(0, 1): 1}, lone={0: 3})
    chloromethane = exact(["C", "H", "H", "H", "Cl"], {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1})
    sites = [labelled_hydroxide, chloromethane]
    m = side_by_side(sites)
    m[0][0] = 2                                 # the oxygen shares one of the pairs it kept
    m[0][2] = m[2][0] = 1                       # with the carbon
    m[2][6] = m[6][2] = 0                       # whose bond to chlorine breaks
    m[6][6] = 4                                 # and the chlorine keeps that pair
    r = Interaction(sites, m)
    assert r.problems() == []
    chloride, product = sorted(r.pieces(), key=lambda p: len(p.columns))
    assert chloride.charge() == -1 and product.charge() == 0
    labelled_methanol = exact(["C", "O18", "H", "H", "H", "H"],
                              {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1, (1, 5): 1})
    ordinary_methanol = exact(["C", "O", "H", "H", "H", "H"],
                              {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1, (1, 5): 1})
    assert product.same_as(labelled_methanol)
    assert not product.same_as(ordinary_methanol)


def test_pairs_cannot_appear_from_nowhere():
    sites = [water(), water()]
    m = side_by_side(sites)
    m[1][3] = m[3][1] = 1                       # a new bond, and nothing gave the pair
    assert Interaction(sites, m).problems() != []


def test_a_table_over_other_columns_than_those_of_the_sites_is_rejected():
    """An atom cannot be written to disappear: the table after the meeting is over the same columns."""
    sites = [water(), water()]
    m = side_by_side(sites)
    smaller = [row[:5] for row in m[:5]]
    assert Interaction(sites, smaller).problems() != []


def test_two_methanes_in_contact_differ_from_two_methanes_apart():
    """Two methane molecules that touch attract each other and share no electrons. The table of pairs
    after the meeting is the table before, so both are written the same way here."""
    in_contact = _apart(methane(), methane())
    apart = _apart(methane(), methane())
    assert not in_contact.same_as(apart)
