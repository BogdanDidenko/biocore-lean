"""Shared helpers for the tests.

Everything here builds sites through the public names of `site_notation` only.
The two small tables below belong to the tests: they are written here by hand so that
the tests do not take the answer from the code under test.
"""
import itertools
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from site_notation import Column, Constraint, Param, Site, Type, aff  # noqa: E402
from site_notation import NATURALS, NONNEGATIVE, interval, points, steps  # noqa: E402,F401,F811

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
# outer electrons a neutral atom brings
OUTER = {"H": 1, "D": 1, "B": 3, "C": 4, "C13": 4, "N": 5, "N15": 5, "O": 6, "O18": 6, "F": 7, "Cl": 7}


def atom(symbol):
    p, n = NUCLIDE[symbol]
    return Column(types=[Type(p, n)], count=1)


def exact(symbols, bonds, lone=None, formal_symbols=()):
    """A site of single known atoms.

    `bonds` maps (i, j) to the electron pairs shared by atoms i and j.
    `lone` maps i to the pairs atom i holds alone. An atom not in `lone` is taken to be neutral:
    it holds half of what its outer electrons leave after its bonds. Ions and atoms that share a
    smeared pair must be given in `lone`."""
    n = len(symbols)
    m = [[0] * n for _ in range(n)]
    for (i, j), v in bonds.items():
        m[i][j] = v
        m[j][i] = v
    lone = dict(lone or {})
    for i in range(n):
        if i in lone:
            m[i][i] = lone[i]
        else:
            shared = sum(m[i][j] for j in range(n) if j != i)
            m[i][i] = (OUTER[symbols[i]] - shared) / 2
            if m[i][i] == int(m[i][i]):
                m[i][i] = int(m[i][i])
    return Site(columns=[atom(s) for s in symbols], bonds=m, symbols=set(formal_symbols))


def bonds_unknown(symbols, charge=0, most=3):
    """The same atoms with every pair unknown: a whole parameter per pair of atoms (0 to `most`) and
    a whole parameter per atom for the pairs it holds alone (0 to 4). With `charge` not None the
    total charge is fixed: the atoms bring their outer electrons, less `charge`."""
    n = len(symbols)
    m = [[0] * n for _ in range(n)]
    params, twice = {}, {}
    for i in range(n):
        name = f"l{i}"
        params[name] = steps(0, 4)
        m[i][i] = aff(0, **{name: 1})
        twice[name] = 2
    for i, j in itertools.combinations(range(n), 2):
        name = f"b{i}_{j}"
        params[name] = steps(0, most)
        m[i][j] = aff(0, **{name: 1})
        m[j][i] = aff(0, **{name: 1})
        twice[name] = 2
    cons = []
    if charge is not None:
        cons.append(Constraint(twice, "==", sum(OUTER[s] for s in symbols) - charge, f"total charge {charge}"))
    return Site(columns=[atom(s) for s in symbols], bonds=m, parameters=params, constraints=cons)


def water(o="O", h1="H", h2="H"):
    return exact([o, h1, h2], {(0, 1): 1, (0, 2): 1})


def hydroxide():
    return exact(["O", "H"], {(0, 1): 1}, lone={0: 3})


def hydronium():
    return exact(["O", "H", "H", "H"], {(0, 1): 1, (0, 2): 1, (0, 3): 1}, lone={0: 1})


def ammonium():
    return exact(["N", "H", "H", "H", "H"], {(0, k): 1 for k in range(1, 5)}, lone={0: 0})


def formate():
    return exact(["C", "H", "O", "O"], {(0, 1): 1, (0, 2): 1.5, (0, 3): 1.5}, lone={2: 2.5, 3: 2.5})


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
    """Several exact sites side by side as one record with nothing shared between them."""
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
