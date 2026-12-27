
import gzip, re, json, math, numpy as np, xml.etree.ElementTree as ET
from fractions import Fraction
from scipy.optimize import linprog
from scipy.sparse import csr_matrix, lil_matrix
NS = {"s": "http://www.sbml.org/sbml/level3/version1/core"}
def _loc(t): return t.rsplit("}", 1)[-1]
def _attr(el, name):
    for k, v in el.attrib.items():
        if _loc(k) == name: return v
    return None
def read_sbml(path):
    """Reader for SBML level 3 with the fbc package (and level 2 with kinetic-law bounds).
    Returns species (id, compartment, formula, charge, boundaryCondition) and reactions (id, stoichiometry, lb, ub)."""
    op = gzip.open if str(path).endswith(".gz") else open
    with op(path, "rb") as f: root = ET.parse(f).getroot()
    model = next(e for e in root if _loc(e.tag) == "model")
    params = {}; species = {}; reactions = []
    for lst in model:
        t = _loc(lst.tag)
        if t == "listOfParameters":
            for p in lst:
                if p.get("value") is not None: params[p.get("id")] = float(p.get("value"))
        elif t == "listOfSpecies":
            for sp in lst:
                ch = _attr(sp, "charge"); fo = _attr(sp, "chemicalFormula")
                if fo is None or ch is None:
                    txt = " ".join(x.text or "" for x in sp.iter() if _loc(x.tag) == "p")
                    m = re.search(r"FORMULA:\s*([^\s<]+)", txt); fo = fo or (m.group(1) if m else None)
                    m = re.search(r"CHARGE:\s*(-?\d+)", txt); ch = ch if ch is not None else (m.group(1) if m else None)
                species[sp.get("id")] = dict(comp=sp.get("compartment"), formula=fo, charge=(int(float(ch)) if ch not in (None, "") else None), boundary=(sp.get("boundaryCondition") == "true"), name=sp.get("name"))
    for lst in model:
        if _loc(lst.tag) != "listOfReactions": continue
        for r in lst:
            st = {}
            for side, sgn in (("listOfReactants", -1), ("listOfProducts", 1)):
                for sub in r:
                    if _loc(sub.tag) == side:
                        for sr in sub:
                            sid = sr.get("species"); st[sid] = st.get(sid, 0.0) + sgn*float(sr.get("stoichiometry", "1"))
            lbp, ubp = _attr(r, "lowerFluxBound"), _attr(r, "upperFluxBound"); rev = r.get("reversible", "true") == "true"
            if lbp is not None and ubp is not None: lb, ub = params[lbp], params[ubp]; src = "fbc"
            else:
                lb = ub = None; src = "kineticLaw"
                for p in r.iter():
                    if _loc(p.tag) in ("parameter", "localParameter"):
                        if p.get("id") in ("LOWER_BOUND", "LB"): lb = float(p.get("value"))
                        if p.get("id") in ("UPPER_BOUND", "UB"): ub = float(p.get("value"))
                if lb is None or ub is None: lb, ub = ((-1000.0 if rev else 0.0), 1000.0); src = "reversible flag"
            st = {k: v for k, v in st.items() if v != 0 and not species.get(k, {}).get("boundary", False)}
            reactions.append(dict(id=r.get("id"), name=r.get("name"), st=st, lb=lb, ub=ub, rev=rev, src=src))
    return dict(id=model.get("id"), species=species, reactions=reactions)
def read_json(path):
    d = json.load(open(path)); species = {"M_" + m["id"]: dict(comp=m.get("compartment"), formula=m.get("formula"), charge=m.get("charge"), boundary=False, name=m.get("name")) for m in d["metabolites"]}
    reactions = [dict(id="R_" + r["id"], name=r.get("name"), st={"M_" + k: float(v) for k, v in r["metabolites"].items() if v != 0}, lb=float(r["lower_bound"]), ub=float(r["upper_bound"]), rev=r["lower_bound"] < 0, src="json") for r in d["reactions"]]
    return dict(id=d.get("id"), species=species, reactions=reactions)
def is_boundary(r):
    """Exchange, demand and sink reactions: all participants on one side (or none)."""
    v = list(r["st"].values()); return len(v) == 0 or all(x < 0 for x in v) or all(x > 0 for x in v)
ELRE = re.compile(r"([A-Z][a-z]?)(\d+(?:\.\d+)?)?")
def formula(f):
    if not f or not re.fullmatch(r"(?:[A-Z][a-z]?(?:\d+(?:\.\d+)?)?)+", f): return None
    out = {}
    for el, n in ELRE.findall(f): out[el] = out.get(el, 0.0) + (float(n) if n else 1.0)
    return out
def imbalance(r, species):
    """Element and charge imbalance of a reaction from the model's own formulas; None if a formula or charge is missing."""
    tot = {}; q = 0.0
    for sid, c in r["st"].items():
        sp = species.get(sid); fo = formula(sp["formula"]) if sp else None
        if fo is None or sp["charge"] is None: return None
        for el, n in fo.items(): tot[el] = tot.get(el, 0.0) + c*n
        q += c*sp["charge"]
    out = {el: round(v, 6) for el, v in tot.items() if abs(v) > 1e-6}
    if abs(q) > 1e-6: out["charge"] = round(q, 6)
    return out
DISS = {"ATP": {"atp": -1, "h2o": -1, "adp": 1, "pi": 1, "h": 1}}
def find_ids(species, comp_suffix):
    return {b: "M_" + b + comp_suffix for b in ("atp", "h2o", "adp", "pi", "h") if "M_" + b + comp_suffix in species}
def energy_cycle(model, comp="_c", cap=1000.0):
    """All boundary reactions closed. Maximise the flux through ATP + H2O -> ADP + Pi + H+ (added) at steady state
    under the model's own bounds; then find a sparse cycle (least total flux) that carries one unit of it."""
    sp = model["species"]; ids = find_ids(sp, comp)
    if len(ids) < 5: return dict(status="no ATP hydrolysis species in " + comp)
    internal = [r for r in model["reactions"] if not is_boundary(r)]
    mets = sorted({m for r in internal for m in r["st"]} | set(ids.values())); mi = {m: i for i, m in enumerate(mets)}; n = len(internal)
    S = lil_matrix((len(mets), n + 1))
    for j, r in enumerate(internal):
        for m, c in r["st"].items(): S[mi[m], j] = c
    for b, c in DISS["ATP"].items(): S[mi[ids[b]], n] = c
    S = csr_matrix(S); lb = np.array([min(max(r["lb"], -cap), 0.0) for r in internal] + [0.0]); ub = np.array([max(min(r["ub"], cap), 0.0) for r in internal] + [cap])
    c = np.zeros(n + 1); c[n] = -1.0
    res = linprog(c, A_eq=S, b_eq=np.zeros(len(mets)), bounds=list(zip(lb, ub)), method="highs")
    if res.status != 0: return dict(status="LP failed: " + str(res.message)[:80])
    vmax = float(res.x[n])
    out = dict(status="ok", max_dissipation=vmax, n_internal=n, n_boundary=len(model["reactions"]) - n, n_mets=len(mets))
    if vmax <= 1e-6: return out
    # sparse cycle: split v = p - q, minimise sum(p + q) with the dissipation flux fixed at 1
    lbp = np.where(ub > 0, 0.0, 0.0); ubp = np.maximum(ub, 0.0); ubq = np.maximum(-lb, 0.0)
    A = csr_matrix(np.hstack([S.toarray(), -S.toarray()[:, :n]])) if S.shape[0]*S.shape[1] < 4e7 else None
    if A is None: return dict(out, status="ok, too large for the sparse-cycle step")
    bounds = [(0.0, (u if j < n else 1.0)) for j, u in enumerate(ubp)] + [(0.0, u) for u in ubq[:n]]; bounds[n] = (1.0, 1.0)
    cost = np.ones(2*n + 1); cost[n] = 0.0
    r2 = linprog(cost, A_eq=A, b_eq=np.zeros(len(mets)), bounds=bounds, method="highs")
    if r2.status != 0: return dict(out, status="ok, sparse-cycle LP failed")
    v = r2.x[:n] - r2.x[n + 1:]; sup = [j for j in range(n) if abs(v[j]) > 1e-9]
    out["cycle"] = [(internal[j]["id"], float(v[j])) for j in sup]
    # exact rational cycle on the support: solve S_sup x = -s_diss over the rationals
    rows = sorted({mi[m] for j in sup for m in internal[j]["st"]} | {mi[ids[b]] for b in ids})
    M = [[Fraction(internal[j]["st"].get(mets[i], 0)).limit_denominator(10**6) for j in sup] + [-Fraction(DISS["ATP"].get(next((b for b in ids if ids[b] == mets[i]), ""), 0))] for i in rows]
    x = solve_exact(M, len(sup))
    if x is None: return dict(out, exact="no exact solution on the support")
    ok_sign = all((x[k] >= 0 or internal[j]["lb"] < 0) and (x[k] <= 0 or internal[j]["ub"] > 0) for k, j in enumerate(sup))
    ok_bal = all(sum(Fraction(internal[j]["st"].get(mets[i], 0)).limit_denominator(10**6)*x[k] for k, j in enumerate(sup)) + Fraction(DISS["ATP"].get(next((b for b in ids if ids[b] == mets[i]), ""), 0)) == 0 for i in rows)
    out["exact"] = "verified" if (ok_sign and ok_bal) else "exact solution violates " + ("signs" if not ok_sign else "balance")
    out["cycle_exact"] = [(internal[j]["id"], str(x[k])) for k, j in enumerate(sup) if x[k] != 0]
    imb = {internal[j]["id"]: imbalance(internal[j], sp) for k, j in enumerate(sup) if x[k] != 0}
    out["cycle_unbalanced"] = {k: v for k, v in imb.items() if v}; out["cycle_no_formula"] = [k for k, v in imb.items() if v is None]
    out["cycle_all_irreversible"] = all(internal[j]["lb"] >= 0 or internal[j]["ub"] <= 0 for k, j in enumerate(sup) if x[k] != 0)
    out["cycle_reactions"] = {internal[j]["id"]: dict(st=internal[j]["st"], lb=internal[j]["lb"], ub=internal[j]["ub"], name=internal[j]["name"]) for k, j in enumerate(sup) if x[k] != 0}
    return out
def solve_exact(M, ncol):
    """Gauss-Jordan over the rationals for M = [A | b]; returns one solution with free variables set to 0, or None."""
    M = [row[:] for row in M]; piv = []; r = 0
    for c in range(ncol):
        p = next((i for i in range(r, len(M)) if M[i][c] != 0), None)
        if p is None: continue
        M[r], M[p] = M[p], M[r]; pv = M[r][c]; M[r] = [a/pv for a in M[r]]
        for i in range(len(M)):
            if i != r and M[i][c] != 0:
                f = M[i][c]; M[i] = [a - f*b for a, b in zip(M[i], M[r])]
        piv.append(c); r += 1
        if r == len(M): break
    if any(all(a == 0 for a in row[:ncol]) and row[ncol] != 0 for row in M): return None
    x = [Fraction(0)]*ncol
    for i, c in enumerate(piv): x[c] = M[i][ncol]
    return x
