"""Real compounds: a frozen random sample of ChEBI entries, with RDKit as the reference.

The sample is in chebi_sample.json together with how it was drawn. The reference values
(element counts, mass numbers, symmetry classes, mirror images) are computed by RDKit here,
at test time; none of them was written by hand.
"""
import json
import os
from collections import Counter

import pytest
from rdkit import Chem

from site_notation import BOND_AT_MOST_3, OCTET, PLACES
from site_notation.convert import from_smiles

HYP = (OCTET, BOND_AT_MOST_3)
SAMPLE = json.load(open(os.path.join(os.path.dirname(__file__), "chebi_sample.json")))["compounds"]
IDS = [c["chebi"] for c in SAMPLE]
PT = Chem.GetPeriodicTable()


def _mol(c):
    return Chem.AddHs(Chem.MolFromSmiles(c["smiles"]))


def _mirror(smiles):
    return smiles.replace("@@", "\0").replace("@", "@@").replace("\0", "@")


CHIRAL = [c for c in SAMPLE
          if Chem.CanonSmiles(c["smiles"]) != Chem.CanonSmiles(_mirror(c["smiles"]))]


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_element_counts_agree_with_rdkit(c):
    expected = dict(Counter(a.GetAtomicNum() for a in _mol(c).GetAtoms()))
    assert from_smiles(c["smiles"]).elements() == expected


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_mass_number_agrees_with_rdkit(c):
    expected = sum(a.GetIsotope() or round(PT.GetMostCommonIsotopeMass(a.GetAtomicNum())) for a in _mol(c).GetAtoms())
    assert from_smiles(c["smiles"]).mass_number_bounds() == (expected, expected)


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_symmetry_classes_agree_with_rdkit(c):
    """Atoms that RDKit ranks as equivalent (stereochemistry ignored) are the classes of the site.
    Aromatic bonds are written as one and a half, because a Kekule drawing is an arbitrary choice."""
    ranks = Chem.CanonicalRankAtoms(_mol(c), breakTies=False, includeChirality=False)
    assert from_smiles(c["smiles"], kekulize=False).classes() == len(set(ranks))


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_symmetry_classes_agree_with_rdkit_when_stereochemistry_counts(c):
    ranks = Chem.CanonicalRankAtoms(_mol(c), breakTies=False, includeChirality=True)
    assert from_smiles(c["smiles"], kekulize=False).classes() == len(set(ranks))


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_no_compound_from_the_database_has_more_pairs_around_an_atom_than_its_shell_holds(c):
    """The law, as opposed to the rule below: it should hold for everything that exists."""
    assert from_smiles(c["smiles"]).knowing(PLACES).is_possible()


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_a_molecule_from_the_database_has_full_shells(c):
    """Every entry of more than one atom is a compound that exists; "every shell is full" (with the wider
    ranges for P, S and B) should be true of it. An entry that is a single atom is left out: the
    statement is false of a lone atom, which is why lone atoms do not stay lone."""
    site = from_smiles(c["smiles"])
    if len(site.columns) == 1:
        pytest.skip("a single atom: its shell is not full")
    assert site.knowing(*HYP).is_possible()


@pytest.mark.parametrize("c", SAMPLE, ids=IDS)
def test_the_charge_that_follows_from_the_site_is_the_charge_in_the_database(c):
    assert from_smiles(c["smiles"]).charge() == c["charge"]


@pytest.mark.parametrize("c", CHIRAL, ids=[c["chebi"] for c in CHIRAL])
def test_the_mirror_image_is_a_different_compound(c):
    assert not from_smiles(c["smiles"]).same_as(from_smiles(_mirror(c["smiles"])))
