"""From a structure in a chemical file format to an exact site. Needs RDKit."""
from rdkit import Chem

from . import OUTER_ELECTRONS, Column, Site, Type

# neutrons of the most common isotope, written by hand (not taken from RDKit)
COMMON_NEUTRONS = {
    1: 0, 5: 6, 6: 6, 7: 7, 8: 8, 9: 10, 11: 12, 12: 12, 14: 14, 15: 16, 16: 16, 17: 18,
    19: 20, 20: 20, 22: 26, 26: 30, 27: 32, 29: 34, 30: 34, 33: 42, 34: 46, 35: 44, 53: 74,
}


def from_smiles(smiles, kekulize=True):
    """Every atom, hydrogens included, as a column of one atom; every bond as a cell; on the diagonal
    the pairs the atom keeps, computed from its outer electrons, its formal charge in the file and
    its bonds. With `kekulize` an aromatic ring is written with alternating single and double bonds,
    otherwise with one and a half on every aromatic bond."""
    mol = Chem.AddHs(Chem.MolFromSmiles(smiles))
    if kekulize:
        Chem.Kekulize(mol, clearAromaticFlags=True)
    cols = []
    for a in mol.GetAtoms():
        z = a.GetAtomicNum()
        neutrons = a.GetIsotope() - z if a.GetIsotope() else COMMON_NEUTRONS[z]
        cols.append(Column(types=[Type(z, neutrons)], count=1))
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    for b in mol.GetBonds():
        i, j = b.GetBeginAtomIdx(), b.GetEndAtomIdx()
        v = b.GetBondTypeAsDouble()
        v = int(v) if v == int(v) else v
        m[i][j] = m[j][i] = v
    for a in mol.GetAtoms():
        i = a.GetIdx()
        kept = (OUTER_ELECTRONS[a.GetAtomicNum()] - a.GetFormalCharge() - sum(m[i][j] for j in range(n) if j != i)) / 2
        m[i][i] = int(kept) if kept == int(kept) else kept
    return Site(columns=cols, bonds=m)
