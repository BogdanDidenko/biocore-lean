"""Shared helpers for the tests.

Everything here builds sites through the public names of `site_notation` only.
The small table of common nuclides below belongs to the tests: it is written
here by hand so that the tests do not take the answer from the code under test.
"""
import itertools
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from site_notation import Column, Param, Site, Type, aff  # noqa: E402

# (protons, neutrons) of the nuclides used in the tests
NUCLIDE = {
    "H": (1, 0), "D": (1, 1),
    "B": (5, 6),
    "C": (6, 6), "C13": (6, 7),
    "N": (7, 7), "N15": (7, 8),
    "O": (8, 8), "O18": (8, 10),
    "F": (9, 10),
    "Cl": (17, 18),
}


def atom(symbol):
    p, n = NUCLIDE[symbol]
    return Column(types=[Type(p, n)], count=1)


def exact(symbols, bonds):
    """A site of single known atoms. `bonds` maps (i, j) to the bond between atoms i and j."""
    n = len(symbols)
    m = [[0] * n for _ in range(n)]
    for (i, j), v in bonds.items():
        m[i][j] = v
        m[j][i] = v
    return Site(columns=[atom(s) for s in symbols], bonds=m)


def bonds_unknown(symbols, most=3):
    """The same atoms with every bond unknown: one whole parameter per pair, from 0 to `most`."""
    n = len(symbols)
    m = [[0] * n for _ in range(n)]
    params = {}
    for i, j in itertools.combinations(range(n), 2):
        name = f"b{i}_{j}"
        params[name] = Param(min=0, max=most, whole=True)
        m[i][j] = aff(0, **{name: 1})
        m[j][i] = aff(0, **{name: 1})
    return Site(columns=[atom(s) for s in symbols], bonds=m, parameters=params)


def water(o="O", h1="H", h2="H"):
    return exact([o, h1, h2], {(0, 1): 1, (0, 2): 1})


def methane():
    return exact(["C", "H", "H", "H", "H"], {(0, k): 1 for k in range(1, 5)})


def formaldehyde():
    return exact(["C", "O", "H", "H"], {(0, 1): 2, (0, 2): 1, (0, 3): 1})


def methanol():
    return exact(["C", "O", "H", "H", "H", "H"],
                 {(0, 1): 1, (0, 2): 1, (0, 3): 1, (0, 4): 1, (1, 5): 1})


def hydrogen_molecule():
    return exact(["H", "H"], {(0, 1): 1})


def together(*sites):
    """Several exact sites side by side as one site with no bond between them."""
    cols, sizes = [], []
    for s in sites:
        cols.extend(s.columns)
        sizes.append(len(s.columns))
    n = len(cols)
    m = [[0] * n for _ in range(n)]
    off = 0
    for s, k in zip(sites, sizes):
        for i in range(k):
            for j in range(k):
                m[off + i][off + j] = s.bonds[i][j]
        off += k
    return Site(columns=cols, bonds=m)


def benzene(ring_bonds):
    """Six carbons in a ring, a hydrogen on each. `ring_bonds` lists the six ring bonds in order."""
    syms = ["C"] * 6 + ["H"] * 6
    b = {}
    for k in range(6):
        b[(k, (k + 1) % 6) if k < 5 else (0, 5)] = ring_bonds[k]
        b[(k, 6 + k)] = 1
    return exact(syms, b)
