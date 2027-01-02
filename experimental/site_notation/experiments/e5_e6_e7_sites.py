"""E5 real sites interrupted by R; E6 a group looks as a whole; E7 weak contacts."""
import json, math, os, sys, time
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components, shortest_path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import Mol, look, ranges  # noqa: E402

R = ranges()["ranges"]
LIG = {"3PTB": "BEN", "3NU3": "478", "3RY2": "BTN", "2VB1": None}


def upper_edges(m, margin, ss=True):
    """Upper bounds of local distances: bonds, one angle, and consecutive alpha carbons."""
    E = {}; S = set(m.ss)
    for a, b, k in m.local_pairs():
        if not ss and m.atoms[a][4] == "SG" and m.atoms[b][4] == "SG": continue
        if not ss and "SG" in (m.atoms[a][4], m.atoms[b][4]) and m.atoms[a][:4] != m.atoms[b][:4]: continue
        E[a, b] = look(R, m, a, b, k)[1] + margin
    for (k1, r1), (k2, r2) in zip(m.residues, m.residues[1:]):
        if "C" in r1 and "N" in r2 and r2["N"] in m.adj[r1["C"]] and "CA" in r1 and "CA" in r2: E[r1["CA"], r2["CA"]] = 3.95 + margin
    return E


def upper(m, E, src):
    k = list(E); g = coo_matrix(([E[q] for q in k], ([q[0] for q in k], [q[1] for q in k])), shape=(m.n, m.n)).tocsr()
    return shortest_path(g, directed=False, indices=src), g


def site(m, lig, code):
    """Atoms of the protein within 5 angstrom of the ligand (lysozyme: of the acid groups of Glu 35 and Asp 52)."""
    if lig: ref = Mol(code, ligands=(lig,), protein=False).X; ref = ref[:len(ref)]
    else: ref = np.array([m.X[i] for i, a in enumerate(m.atoms) if (a[1], a[4]) in ((35, "OE1"), (35, "OE2"), (52, "OD1"), (52, "OD2"))])
    if code == "3RY2":                     # one pocket: the ligand of the first chain
        L = Mol(code, ligands=(lig,), protein=False); ch = L.atoms[0][0]; ref = np.array([x for x, a in zip(L.X, L.atoms) if a[0] == ch])
    if code == "3NU3": ref = ref[:len(ref)]
    return [i for i in range(m.n) if np.linalg.norm(ref - m.X[i], axis=1).min() < 5], ref


def e5(margin=.2):
    out = {}
    for code, lig in LIG.items():
        m = Mol(code); S, ref = site(m, lig, code); n = m.n; X = m.X[S]; T = np.linalg.norm(X[:, None] - X[None], axis=2)
        res = [m.atoms[i][:4] for i in S]; seq = {k: q for q, (k, _) in enumerate(m.residues)}; pos = sorted({seq[r] for r in res}); pieces = 1 + sum(b - a > 1 for a, b in zip(pos, pos[1:]))
        far = np.array([[a != b for b in res] for a in res]); iu = np.triu(far, 1); t = T[iu]; row = dict(atoms=n, site_atoms=len(S), site_residues=len(pos), pieces_along_chain=pieces, chains_in_site=len({r[0] for r in res}), pairs=int(iu.sum()), true_median=round(float(np.median(t)), 2), stages={})

        def note(name, U, L=None):
            u = U[iu]; fin = np.isfinite(u); q = u[fin] / t[fin]; d = dict(upper_over_true_median=round(float(np.median(q)), 2) if fin.any() else None, upper_over_true_90=round(float(np.quantile(q, .9)), 2) if fin.any() else None, no_upper_bound=int((~fin).sum()), wrong=int((u < t - 1e-6).sum()))
            if L is not None: l = L[iu]; d.update(wrong_lower=int((l > t + 1e-6).sum()), width_median=round(float(np.median((u - l)[fin])), 2))
            row["stages"][name] = d
        b = max(v[1] for k, v in R.items() if k.startswith("e1:")) + margin
        g0 = upper(m, upper_edges(m, margin), [0])[1]; nc, lab = connected_components(g0, directed=False); size = np.bincount(lab); same = lab[S][:, None] == lab[S][None]
        note("K0 count of atoms only", np.where(same, b * (size[lab[S]][:, None] - 1), np.inf))
        note("K1 order along the chain", upper(m, upper_edges(m, margin, ss=False), S)[0][:, S])
        U2 = upper(m, upper_edges(m, margin), S)[0][:, S]; note("K2 and disulfides", U2)
        rng = np.random.default_rng(4); ca = [i for i in S if m.atoms[i][4] == "CA"] or S; anc = [S.index(i) for i in (rng.choice(ca, min(3, len(ca)), replace=False))]
        A = T[anc]; U3, L3 = U2.copy(), np.full_like(T, 2.0)
        for a in A: U3 = np.minimum(U3, (a + 1)[:, None] + (a + 1)[None]); L3 = np.maximum(L3, np.abs(a[:, None] - a[None]) - 2)
        L3 = np.minimum(L3, np.maximum(L3, 0)); np.fill_diagonal(U3, 0); note("K3 and distances from 3 atoms within 1", U3, np.where(T < 2.0, 0, L3))
        U4 = np.full_like(T, np.inf); L4 = np.zeros_like(T); k = len(S); W = .5
        for q in range(k):
            a = T[q].copy(); u = (a + W)[:, None] + (a + W)[None]; l = np.abs(a[:, None] - a[None]) - 2 * W; u[q, :] = u[:, q] = np.inf; l[q, :] = l[:, q] = 0; U4 = np.minimum(U4, u); L4 = np.maximum(L4, l)
        note("K4 all but the pair within 0.5, triangles only", U4, L4); out[code] = row
    return out


def e5_coordinates(pairs=12, W=.5, seconds=6):
    """K4 with coordinates: the pair and four other atoms of the site, all distances within W but one; bounds by proof."""
    from net import Net, norm2, sub
    out = {}
    for code, lig in LIG.items():
        m = Mol(code); S, _ = site(m, lig, code); rng = np.random.default_rng(9); rows = []
        while len(rows) < pairs:
            v = rng.choice(S, 6, replace=False); X = m.X[v]; D = np.linalg.norm(X[:, None] - X[None], axis=2)
            if D[np.triu_indices(6, 1)].min() < 2.4: continue
            net = Net(); o = [2, 3, 4, 5, 0, 1]; P = dict(zip(o, net.points(6, float(D.max()) + 2)))
            for i in range(6):
                for j in range(i + 1, 6):
                    if (i, j) != (0, 1): net.dist(P[i], P[j], max(0, D[i, j] - W), D[i, j] + W)
            e = norm2(sub(P[0], P[1])); t = D[0, 1]; tri = [max(0, max(abs(D[0, k] - D[1, k]) - 2 * W for k in range(2, 6))), min(D[0, k] + D[1, k] + 2 * W for k in range(2, 6))]; lo, hi = tri
            for side in (0, 1):                # move the wall in while emptiness is proved
                for f in (.25, .5, .75, .9):
                    v2 = tri[0] + f * (t - tri[0]) if side == 0 else tri[1] - f * (tri[1] - t)
                    if net.empty([(e, 0, v2 * v2)] if side == 0 else [(e, v2 * v2, 1e6)], seconds)[0]:
                        if side == 0: lo = v2
                        else: hi = v2
                    else: break
            # what is really possible, from inside
            ins = [t, t]
            for s in range(12):
                x = net.example(tries=1, rng=rng)
                if x is not None: d = math.sqrt(net_value(e, x)); ins = [min(ins[0], d), max(ins[1], d)]
            rows.append(dict(true=round(t, 2), triangles=[round(q, 2) for q in tri], proved=[round(lo, 2), round(hi, 2)], seen_possible=[round(q, 2) for q in ins], wrong=bool(lo > ins[0] + 1e-6 or hi < ins[1] - 1e-6)))
        w = lambda k: float(np.median([r[k][1] - r[k][0] for r in rows])); out[code] = dict(median_width=dict(triangles=round(w("triangles"), 2), proved=round(w("proved"), 2), seen_possible=round(w("seen_possible"), 2)), wrong=sum(r["wrong"] for r in rows), rows=rows)
    return out


def sdp_width(D, W, i, j, slack=1e-4):
    """Bounds of one distance when all others of D are known within W: semidefinite relaxation (the matrix of dot products
    must have no negative eigenvalue; that space has three dimensions is forgotten). `slack`: added outwards for solver error."""
    import cvxpy as cp
    n = len(D); G = cp.Variable((n - 1, n - 1), PSD=True); c = []       # places seen from atom 0
    q = lambda a, b: G[b - 1, b - 1] if a == 0 else G[a - 1, a - 1] + G[b - 1, b - 1] - 2 * G[a - 1, b - 1]
    for a in range(n):
        for b in range(a + 1, n):
            if (a, b) != (i, j): c += [q(a, b) >= max(0, D[a, b] - W) ** 2, q(a, b) <= (D[a, b] + W) ** 2]
    r = []
    for s in (cp.Minimize, cp.Maximize):
        p = cp.Problem(s(q(i, j)), c)
        try: p.solve(solver=cp.CLARABEL); ok = p.status == "optimal"
        except cp.error.SolverError: ok = False
        r.append(math.sqrt(max(0, p.value)) if ok else None)
    return [r[0] - slack if r[0] is not None else 0, r[1] + slack if r[1] is not None else math.inf]


def e5_sdp(pairs=12, W=.5):
    """The same pairs as in e5_coordinates, then the same pair among 12 and 24 atoms of the site."""
    out = {}
    for code, lig in LIG.items():
        m = Mol(code); S, _ = site(m, lig, code); rng = np.random.default_rng(9); r2 = np.random.default_rng(10); rows = []
        while len(rows) < pairs:
            v = list(rng.choice(S, 6, replace=False)); X = m.X[v]; D = np.linalg.norm(X[:, None] - X[None], axis=2)
            if D[np.triu_indices(6, 1)].min() < 2.4: continue
            rest = [q for q in S if q not in v]; r2.shuffle(rest); row = dict(true=round(float(D[0, 1]), 2))
            for k in (6, 12, 24):
                u = v + rest[:k - 6]; Y = m.X[u]; DD = np.linalg.norm(Y[:, None] - Y[None], axis=2); b = sdp_width(DD, W, 0, 1); row[k] = [round(q, 2) for q in b]; row[f"wrong{k}"] = bool(b[0] > D[0, 1] + 1e-3 or b[1] < D[0, 1] - 1e-3)
            rows.append(row)
        out[code] = dict(median_width={k: round(float(np.median([r[k][1] - r[k][0] for r in rows])), 2) for k in (6, 12, 24)}, wrong=sum(r[f"wrong{k}"] for r in rows for k in (6, 12, 24)), rows=rows)
    return out


def net_value(e, x):
    return e.c if e.op == 0 else x[int(e.c)] if e.op == 1 else net_value(e.a, x) ** 2 if e.op == 5 else (net_value(e.a, x) + net_value(e.b, x) if e.op == 2 else net_value(e.a, x) - net_value(e.b, x) if e.op == 3 else net_value(e.a, x) * net_value(e.b, x))


def e6():
    """Region allowed for an atom of biotin when the places of the protein atoms are known, by how finely R is divided."""
    code = "3RY2"; m = Mol(code); L = Mol(code, ligands=("BTN",), protein=False); ch = L.atoms[0][0]; Y = np.array([x for x, a in zip(L.X, L.atoms) if a[0] == ch]); near = np.linalg.norm(m.X[:, None] - Y[None], axis=2)
    own = [i for i, a in enumerate(m.atoms)]; X = m.X; D = near
    rng = np.random.default_rng(6); c = Y.mean(0); half = 60.; N = 4_000_000; out = {}
    groups = dict(one_group=[list(range(m.n))], chains=[[i for i in own if m.atoms[i][0] == q] for q in sorted({a[0] for a in m.atoms})], ten_residues=[], residues=[], atoms=[[i] for i in own])
    idx = [list(r.values()) for _, r in m.residues]; groups["residues"] = idx; groups["ten_residues"] = [sum(idx[i:i + 10], []) for i in range(0, len(idx), 10)]
    P = c + rng.uniform(-half, half, (N, 3)); one = D[0]; r1 = [float(D.min()), float(D.max())]; d = np.linalg.norm(P - X[0], axis=1); out["one atom of R looks, one interval"] = float(((d >= r1[0]) & (d <= r1[1])).mean() * (2 * half) ** 3)
    from scipy.spatial import cKDTree
    for g, parts in groups.items():
        ok = P; h = half
        # every atom of a part shares the interval of the part: least and greatest true distance to the ligand
        iv = [(X[p], float(D[p].min()), float(D[p].max())) for p in parts if p]
        Z, scale = P, (2 * half) ** 3
        for shrink in range(4):
            Q = Z; total = len(Z)
            for A, lo, hi in sorted(iv, key=lambda q: q[2]):
                if not len(Q): break
                A = A if len(A) < 400 else A
                for s in range(0, len(A), 50):
                    dd = np.linalg.norm(Q[:, None] - A[None, s:s + 50], axis=2) if len(Q) * 50 < 6e7 else np.concatenate([np.linalg.norm(q[:, None] - A[None, s:s + 50], axis=2) for q in np.array_split(Q, 1 + len(Q) // 400000)])
                    Q = Q[((dd >= lo - 1e-9) & (dd <= hi + 1e-9)).all(1)]
                    if not len(Q): break
            vol = len(Q) / total * scale
            if len(Q) > 3000: break
            half2 = (np.abs(Q - c).max() * 1.3 if len(Q) > 5 else h / 4); half2 = max(half2, np.abs(Y - c).max() + .5); h = half2; Z = c + rng.uniform(-h, h, (1_500_000, 3)); scale = (2 * h) ** 3
        inside = all(((np.linalg.norm(A[:, None] - Y[None], axis=2) >= lo - 1e-9) & (np.linalg.norm(A[:, None] - Y[None], axis=2) <= hi + 1e-9)).all() for A, lo, hi in iv)
        out[g] = dict(parts=len(iv), volume=round(vol, 1), sample_points=len(Q), true_places_inside=bool(inside))
    G = c + rng.uniform(-12, 12, (400000, 3)); out["volume of the ligand itself (atoms of radius 1.7)"] = round(float((np.linalg.norm(G[:, None] - Y[None], axis=2).min(1) < 1.7).mean() * 24 ** 3), 1)
    n = m.n; w = np.linalg.norm(X[:, None] - X[None], axis=2).max(); out["size from the count"] = dict(atoms=n, true_width=round(float(w), 1), least=round(((n ** (1 / 3)) - 1) * .35 / math.sqrt(3 / 8), 1), greatest=round(2.25 * (n - 1), 0))
    return out


def e7(margins=(.2, .05)):
    out = {}
    for code in ("2VB1", "3PTB"):
        m = Mol(code); pol = [i for i, a in enumerate(m.atoms) if a[5] in "NO"]; seq = {k: q for q, (k, _) in enumerate(m.residues)}; r = np.array([seq[m.atoms[i][:4]] for i in pol]); X = m.X[pol]; T = np.linalg.norm(X[:, None] - X[None], axis=2); sep = np.abs(r[:, None] - r[None]) >= 2; iu = np.triu(sep, 1)
        con, far = iu & (T <= 3.5), iu & (T > 6); ca = [q["CA"] for _, q in m.residues]; C = m.X[ca]; DC = np.linalg.norm(C[:, None] - C[None], axis=2); out[code] = dict(contacts=int(con.sum()), far_pairs=int(far.sum()))
        for mg in margins:
            E = upper_edges(m, mg); U = upper(m, E, ca)[0][:, pol]           # reach of each polar atom from every alpha carbon
            for name, step, err in (("chain and disulfides only", 0, 0), ("every 4th alpha carbon within 1", 4, 1.), ("every alpha carbon within 1", 1, 1.), ("every alpha carbon within 0.3", 1, .3)):
                L = np.zeros_like(T)
                if step:
                    k = np.arange(0, len(ca), step); LB = np.maximum(0, DC[np.ix_(k, k)] - err); V = U[k]; near = np.argsort(V, axis=0)[:6]
                    for a in range(near.shape[0]):
                        for b in range(near.shape[0]):
                            i, j = near[a], near[b]; L = np.maximum(L, LB[i][:, j] - V[i, np.arange(len(pol))][:, None] - V[j, np.arange(len(pol))][None])
                out[code][f"{name}; margin {mg}"] = dict(contacts_wrongly_excluded=int((con & (L > 3.5)).sum()), far_excluded_percent=round(100 * float((far & (L > 3.5)).sum() / far.sum()), 1), lower_bound_wrong=int((iu & (L > T + 1e-6)).sum()))
    return out


if __name__ == "__main__":
    t = time.time(); r = {}; only = sys.argv[1:]
    for n, f in (("e5", e5), ("e7", e7), ("e6", e6), ("e5_coordinates", e5_coordinates), ("e5_sdp", e5_sdp)):
        if only and n not in only: continue
        r[n] = f(); print(n, round(time.time() - t, 1), file=sys.stderr)
    print(json.dumps(r, indent=1, default=float))
