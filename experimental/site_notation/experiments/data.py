"""Real structures: download, atoms, covalent bonds, and the ranges taken from the calibration set."""
import json
import os
import urllib.request

import gemmi
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
CACHE = os.environ.get("PDB_CACHE", "/tmp/pdb")
CALIBRATION = "1EJG 3NIR 1US0 1GCI 1IXH 1IUA 1MC2 1R6J 1UCS 2DSX 1N55 1NWZ 1YK4 2PVE 1X6Z 1W0N 1VB0".split()
SITES = "3PTB 2VB1 3NU3 3RY2".split()
ROCHA = "1LFC 1D1H 1BA4 1C56 1MMC".split()
AA = set("ALA ARG ASN ASP CYS GLN GLU GLY HIS ILE LEU LYS MET PHE PRO SER THR TRP TYR VAL".split())


def fetch(code):
    os.makedirs(CACHE, exist_ok=True); p = f"{CACHE}/{code}.cif"
    if not os.path.exists(p):
        r = urllib.request.Request(f"https://files.rcsb.org/download/{code}.cif", headers={"User-Agent": "python"})
        open(p + ".part", "wb").write(urllib.request.urlopen(r, timeout=60).read()); os.rename(p + ".part", p)
    return p


class Mol:
    """Heavy atoms of model 1: for every atom conformer A where there are several (never a mixture).
    `bonds`: covalent bonds inside residues by element radii, peptide bonds, disulfides."""

    def __init__(self, code, ligands=(), protein=True):
        st = gemmi.read_structure(fetch(code)); st.setup_entities(); self.code, self.atoms, X = code, [], []
        for ch in st[0]:
            for res in ch:
                if not ((protein and res.name in AA) or res.name in ligands): continue
                best = {}
                for a in res:
                    if a.element.is_hydrogen: continue
                    q = lambda x: (x.altloc in ("\0", "A"), x.occ)       # one and the same conformer, A, all along
                    if a.name not in best or q(a) > q(best[a.name]): best[a.name] = a
                for a in best.values():
                    self.atoms.append((ch.name, res.seqid.num, res.seqid.icode, res.name, a.name, a.element.name, round(a.b_iso, 2), a.occ))
                    X.append([a.pos.x, a.pos.y, a.pos.z])
        self.X = np.array(X); self.n = len(X); self.index = {a[:3] + (a[4],): i for i, a in enumerate(self.atoms)}
        self.residues = []
        for i, a in enumerate(self.atoms):
            k = a[:4]
            if not self.residues or self.residues[-1][0] != k: self.residues.append((k, {}))
            self.residues[-1][1][a[4]] = i
        rad = {"C": .77, "N": .70, "O": .66, "S": 1.04, "P": 1.10, "SE": 1.2}; B = set()
        for k, r in self.residues:
            v = list(r.values())
            for x in range(len(v)):
                for y in range(x):
                    d = np.linalg.norm(self.X[v[x]] - self.X[v[y]])
                    if d < rad.get(self.atoms[v[x]][5].upper(), .8) + rad.get(self.atoms[v[y]][5].upper(), .8) + .30: B.add((v[y], v[x]))
        for (k1, r1), (k2, r2) in zip(self.residues, self.residues[1:]):
            if k1[0] == k2[0] and "C" in r1 and "N" in r2 and np.linalg.norm(self.X[r1["C"]] - self.X[r2["N"]]) < 1.9: B.add((r1["C"], r2["N"]))
        sg = [r["SG"] for k, r in self.residues if k[3] == "CYS" and "SG" in r]; self.ss = []
        for x in range(len(sg)):
            for y in range(x):
                if np.linalg.norm(self.X[sg[x]] - self.X[sg[y]]) < 2.6: self.ss.append((sg[y], sg[x]))
        B |= {tuple(sorted(p)) for p in self.ss}
        self.bonds = sorted(B); self.adj = [set() for _ in range(self.n)]
        for a, b in self.bonds: self.adj[a].add(b); self.adj[b].add(a)

    def d(self, i, j): return float(np.linalg.norm(self.X[i] - self.X[j]))

    def name(self, i):
        a = self.atoms[i]; return f"{a[3]}{a[1]}{a[2].strip()}:{a[4]}" + (f"({a[0]})" if a[0] else "")

    def local_pairs(self):
        """Bonds and pairs across one angle, each with a key that says what kind of pair it is."""
        for a, b in self.bonds: yield a, b, self.key(a, b, 1)
        for m in range(self.n):
            v = sorted(self.adj[m])
            for x in range(len(v)):
                for y in range(x):
                    if v[y] not in self.adj[v[x]]: yield v[y], v[x], self.key(v[y], v[x], 2, m)

    def key(self, a, b, sep, mid=None):
        A, B = self.atoms[a], self.atoms[b]; same = A[1:3] == B[1:3] and A[0] == B[0]
        if same: p = sorted((A[4], B[4])); return f"{sep}:{A[3]}:{p[0]}-{p[1]}"
        M = self.atoms[mid][4] if mid is not None else ""; p = sorted((A[4], B[4])); pro = "P" if "PRO" in (A[3], B[3]) else ""
        return f"{sep}:link{pro}:{p[0]}-{M}-{p[1]}"

    def elements_key(self, a, b, sep): return f"{sep}:" + "-".join(sorted((self.atoms[a][5], self.atoms[b][5])))


def ranges():
    """Least and greatest value of each kind of local distance in the calibration set (atoms at full occupancy)."""
    p = os.path.join(HERE, "data", "ranges.json")
    if os.path.exists(p): return json.load(open(p))
    R, used, failed = {}, [], {}
    for c in CALIBRATION:
        try: m = Mol(c)
        except Exception as e: failed[c] = str(e)[:200]; continue
        used.append([c, m.n])
        for a, b, k in m.local_pairs():
            if min(m.atoms[a][7], m.atoms[b][7]) < 1: continue
            d = m.d(a, b); sep = k[0]
            for q in (k, "e" + m.elements_key(a, b, sep)):
                r = R.setdefault(q, [d, d, 0]); r[0], r[1], r[2] = min(r[0], d), max(r[1], d), r[2] + 1
    out = dict(used=used, failed=failed, ranges={k: [round(v[0], 4), round(v[1], 4), v[2]] for k, v in sorted(R.items())})
    json.dump(out, open(p, "w"), indent=0); return out


def look(R, m, a, b, k, least=20):
    """Range for a pair: of its own kind when seen at least `least` times, else of its elements."""
    r = R.get(k)
    if r and r[2] >= least: return r[0], r[1]
    r = R.get("e" + m.elements_key(a, b, k[0])); return (r[0], r[1]) if r else None
