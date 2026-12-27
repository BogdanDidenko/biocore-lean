# Independent recomputation of the examples

27 December 2026. Own code, written for this check (python3, numpy 2.5.3, scipy 1.18.1, pandas 3.0.5 with xlrd 2.0.2, exact fractions). libSBML is not installed here, so the SBML files were read with the standard XML parser. No existing analysis script was read or imported, `gemcheck.py` included. No network. Lean was not run: "the refusal holds" below means that its arithmetic was repeated in exact fractions, not that the proof was rebuilt. Scratch code: `/tmp/recompute/`.

One source beyond the listed ones was used: the TECRDB table on disk (`.cache/audit/gt/unz/tecrdb.csv`, 4,013 rows), to compare the records in the Lean file with the database.

## 1. Model files

| Check | RECON1 | iLB1027_lipid | iLB1025 | iJN746 |
|---|---|---|---|---|
| SHA-256 equals CSV and Lean header | CONFIRMED | CONFIRMED | CONFIRMED | CONFIRMED |
| Reactions in file / boundary reactions | 3,741 / 430 | 4,456 / 44 | 2,156 / 44 | 1,054 / 107 |
| (2) Cycle reactions exist; stoichiometry and bounds as claimed; rate signs allowed | CONFIRMED (5) | CONFIRMED (13) | CONFIRMED (13) | CONFIRMED (4) |
| (3) Exact net change is k ADP + k phosphate + k H⁺ → k ATP + k H₂O in the cytosol, nothing else | CONFIRMED, k = 6 | CONFIRMED, k = 1 | CONFIRMED, k = 1 | CONFIRMED, k = 1 |
| (4) Every reaction conserves all elements and charge | CONFIRMED | CONFIRMED | CONFIRMED | CONFIRMED (charges from iJO1366) |
| (5) ATP synthesis, all boundaries closed, **bounds as in the file** | CONFIRMED, optimum 2,999,997 | **DIFFERS: infeasible** | **DIFFERS: infeasible** | **DIFFERS: infeasible** |
| (5) The same, forced minimum fluxes relaxed to zero | not needed (none forced) | CONFIRMED, 250 | CONFIRMED, 250 | CONFIRMED, 999,999 |
| (6) Lean `stoich`, `comp`, `rates`, `net`, entry by entry | CONFIRMED | CONFIRMED | CONFIRMED | CONFIRMED |

Two solvers (HiGHS dual simplex and interior point) agree on every optimum and every infeasibility. The optima are set by the flux bounds of the files and have no biological meaning beyond being above zero.

**Why three programmes are infeasible.** Each of these files forces a nonzero flux through a reaction that needs an input:
- both diatom files: `CEF_h` (2 fdxrd_h + 2 h_h + pq_u → 2 fdxox_h + pqh2_u) has bounds [0.3, 0.3];
- iJN746: `BIOMASS_KT_TEMP` has bounds [1.0, 1.4].

With every boundary closed, the zero flux is not permitted either. The cycles themselves are unaffected: their reactions, bounds and rates are confirmed, and ATP is made once the forced flux is set to zero.

### The diatom models' own maintenance reaction `ATPM_c` (bounds 0 to 1)

Results are the same for both files.

| Setting | Bounds as deposited | `CEF_h` relaxed to include 0 |
|---|---|---|
| Nothing closed | 1.0 | not run |
| Only CO₂ closed | 1.0 | not run |
| Only photons closed | **infeasible** | not run |
| (a) CO₂ and photons closed | **infeasible** | 1.0 (250 without the upper bound of `ATPM_c`) |
| All uptake closed | not run | 1.0 |
| (b) Every boundary closed | **infeasible** | 1.0 (250 without the upper bound of `ATPM_c`) |

DIFFERS from `results_model_cycles.md`, which reports 1.0 "on the deposited files" in three settings and mentions no change of bounds. The value 1.0 is reproduced only after `CEF_h` is relaxed.

### iJN746 against the authors' tables

Both `.xls` files were readable.
- S8: formulas and charges of all twelve species equal those of iJO1366. CONFIRMED.
- S9: ACALD, ACKr, PTAr and ALDD2xr are written with `<==>` and the same stoichiometry. CONFIRMED. S9 also lists a separate irreversible ALDD2x.
- "The BiGG file gives no formulas for the species of the cycle." **DIFFERS.** `iJN746.json` gives a formula for all 907 metabolites and a charge for none. Its formulas for the twelve species are identical to those of iJO1366. Only the charges had to be taken from elsewhere.

### Controls in the manuscript that could be repeated

- Recon3D: `BILGLCURte` has bounds [0, 1000] and the optimum is 0. CONFIRMED.
- iMM1415: optimum 0. CONFIRMED.
- iECDH10B_1368, iECIAI1_1343, iSF_1195: infeasible as written (`ATPM` ≥ 3.15); optimum 0 after relaxing it. No cycle: CONFIRMED.
- iAT_PLT_636: `ATPM` has bounds [−1000, 1000], optimum 1000. CONFIRMED. That this is its only source of ATP was not tested.
- COULD NOT CHECK (files not supplied): the 5,587 CarveMe models, the BioModels entries, the 2019 BiGG repository, the libSBML comparison.
- Not checked: statements about what Fritzemeier, Swainston and Levering *et al.* wrote.

## 2. Cycles of equilibrium constants

Assumptions: each reaction has the range from its smallest to its largest listed record; the gap is the smallest factor by which the loop product misses one over these ranges; n is the sum of the absolute loop coefficients (3 or 4 here, all ±1); the largest refused factor is gap^(1/n). The manuscript rounds this down to a grid of 0.05.

| Cycle | Gap, this check | Lean | Manuscript | n | gap^(1/n) | On the grid | Lean and manuscript | Verdict |
|---|---|---|---|---|---|---|---|---|
| 119 | 1746.0 | 1746 | 1,746 | 4 | 6.464 | 6.45 | 6.45 | CONFIRMED from the listed records; see 2.2 |
| 12 | 208.0 | 208 | 208 | 3 | 5.925 | 5.90 | 5.9 | CONFIRMED |
| 113 | 263.89 | 263.9 | 264 | 4 | 4.031 | 4.00 | 4.0 | CONFIRMED |
| 16 | 27.922 | 27.92 | 27.9 | 3 | 3.034 | 3.00 | 3.0 | CONFIRMED |
| 26 | 13.770 | 13.77 | 13.8 | 3 | 2.397 | 2.35 | 2.35 | CONFIRMED |
| 114 | 22.967 | 22.97 | 23.0 | 4 | 2.189 | 2.15 | 2.15 | CONFIRMED |
| 199 | 14.522 | 14.52 | 14.5 | 4 | 1.952 | 1.95 | 1.95 | CONFIRMED |
| 198 | 13.345 | 13.34 | 13.3 | 4 | 1.911 | 1.90 | 1.9 | CONFIRMED |
| 64 | 6.575 | 6.575 | 6.57 | 3 | 1.873 | 1.85 | 1.85 | CONFIRMED |
| 54 | 5.916 | 5.916 | 5.92 | 3 | 1.809 | 1.80 | 1.8 | Number CONFIRMED; reaction text DIFFERS, see 2.1 |
| 66 | 3.790 | 3.79 | 3.79 | 3 | 1.559 | 1.55 | 1.55 | CONFIRMED |

For all eleven cycles, also CONFIRMED:
- the loop closes, and `lo` and `hi` are −ln K′ widened by ln 1.5 and rounded outwards by at most 1e-4;
- at `mix` every reaction of the loop runs downhill at both ends of its interval;
- every listed record has the K′, T, pH and source code of the database, and every matrix column has the direction of the database;
- temperatures, pH values and source lists of tables 5 and 6 equal those of the Lean file.

`TecrdbCycles.lean` (cycle 199): gap 14.52, element balance, bounds, `mix` and the witness at a factor 4 all CONFIRMED.

Counts from the CSV: 39 cycles with matched records, 26 distinct after removing doubled ones, and 13 / 11 / 6 / 4 refused at 1.25 / 1.5 / 2 / 3. CONFIRMED.

Counts of the database: 4,013 records CONFIRMED. "3,959, for 501 reactions, give K′ and a pH" DIFFERS: this check finds 3,975 rows with both, for 500 reactions when a reaction and its reverse count once. The rule behind 3,959 is not stated. The total of 202 small cycles was not recomputed.

### 2.1 Cycle 54: the first reaction is printed backwards

The Lean comment and table 6 print NAD + NADPH = NADH + NADP with K′ = 0.41. The database record (tecrdb:770) is NADH + NADP = NAD + NADPH, K′ = 0.41. The Lean matrix follows the database, so the theorem and the gap of 5.92 are right. A reader who uses the printed equation gets 3.9 × 3.7 / 0.41 = 35.2.

### 2.2 Cycle 119: a record on the edge of the window is left out

tecrdb:1526 (38EUL/ADL, K′ = 7e-8, 298.15 K, pH 8.05) is exactly 0.15 from pH 7.9, so "within ±0.15" includes it. In floating point 8.05 − 7.9 is slightly above 0.15, which may be why it is missing. With it the gap is 898 instead of 1,746 and the largest factor is 5.47 (grid 5.45) instead of 6.45. The cycle stays refused at 1.5 and at 3. For the other ten cycles, the listed records are exactly those inside the window.

### 2.3 "The condition at which the printed constants come closest to closing"

The windows were re-centred on the conditions (T, pH) of the records on each cycle, with the same tolerances. Five cycles have a condition with a smaller gap than the one used:

| Cycle | Condition used | Gap, f | Better record condition | Gap, f |
|---|---|---|---|---|
| 64 | 297.15 K, pH 7.8 | 6.57, 1.87 | 298.15 K, pH 7.85 | **1 (closes)** |
| 114 | 313.15 K, pH 7.0 | 23.0, 2.19 | 311.15 K, pH 6.9 | 7.11, 1.63 |
| 198 | 298.15 K, pH 7.0 | 13.3, 1.91 | 298.15 K, pH 7.14 | 7.44, 1.65 |
| 113 | 298.15 K, pH 7.88 | 264, 4.03 | 298.15 K, pH 7.92 | 92.9, 3.10 |
| 12 | 303.15 K, pH 7.5 | 208, 5.93 | 303 K, pH 7.4 | 65.3, 4.03 |

Cycle 64 closes at pH 7.85 because four lactate dehydrogenase records at pH 8.0 (K′ = 3.3e-4 to 4.8e-4; 50RAC, 52NEI, 69LAN/DEK, 80COO/BLA) then enter beside the single record 37EUL/ADL3 (3.1e-5).

Under the rule as written, the eleven would become ten at f = 1.5 (cycle 64 drops out) and the six would become five at f = 2 (cycle 114 drops out). The four at f = 3 remain, cycle 113 only just. If "condition" was defined more narrowly in the original search, the manuscript has to say how. The theorems are true for the records that they name. The other 15 distinct cycles were not re-centred, but re-centring on more conditions can only lower a gap.

## 3. Binding rows

R = 0.0019872 kcal/(mol K). Energies in kcal/mol.

| Row | RT ln K_d at the printed T | Manuscript | Range, 273.15 to 373.15 K | Printed ΔG | Bound, this check | Lean and manuscript | Verdict |
|---|---|---|---|---|---|---|---|
| `brca2_kif2c` | −8.48 (20 °C) | −8.5 | −7.90 to −10.79 | −19.8 | −12.607 | −12.61 | CONFIRMED |
| `cystine_gold_set1` | −10.80 (25 °C) | −10.8 | −9.89 to −13.51 | −67 | −15.573 | −15.57 | CONFIRMED |
| `e6ap_row1` | −6.35 (25 °C) | −6.4 | −5.82 to −7.95 | −16.5 | −8.899 | −8.90 | CONFIRMED |
| `gm_pp1_row2` | −10.48 (25 °C) | −10.5 | −9.60 to −13.12 | −8.4 | −8.685 | −8.68 | CONFIRMED |
| `h2a_h2b_nrp1` | −9.55 (25 °C) | −9.5 | −8.75 to −11.95 | −7.1 | −8.142 | −8.14 | CONFIRMED |

- The whole-number bounds on ln K_d (17, 21, 12, 16, 15) are valid, and each printed ΔG, taken at the end nearest to the bound, lies on the refused side. CONFIRMED.
- Side remarks: −38.9 + 28.1 = −10.8 and −38.9 − 28.1 = −67.0; −17.4 + 0.926 = −16.47; 26.5 nM gives −10.34. CONFIRMED.
- COULD NOT CHECK: the printed cells against the source articles, which were not supplied.

## 4. Every discrepancy

1. **Undisclosed relaxation of bounds.** Three model files are infeasible with every boundary closed and bounds as deposited (section 1). Manuscript 4.1.1 ("asked whether the remaining bounds still permit a combination of internal reactions") should say that forced minimum fluxes were set to zero, and in which reactions.
2. **`ATPM_c` = 1.0 "on the deposited files"** (`results_model_cycles.md`, section "Added 27 December 2026"). Reproduced only with `CEF_h` relaxed; otherwise infeasible in settings (a) and (b). This matters for the comparison with the authors' test, since the deposited files give no flux value at all under (a). Whether that explains the authors' result is unknown.
3. **iJN746 "gives no formulas".** Wrong in manuscript 4.1.3, the Lean header, the CSV and `results_model_cycles.md`. The file has formulas and lacks charges.
4. **Cycle 54.** Transhydrogenase reaction printed backwards in the comment of `TecrdbLoops.lean` and in table 6.
5. **Cycle 119.** One record at the window edge omitted: gap 898 and f 5.45 instead of 1,746 and 6.45 (Lean comment, Lean bounds, table 5, CSV).
6. **Choice of condition** (manuscript 4.2.1). Not the most favourable one for cycles 64, 114, 198, 113 and 12. Cycle 64 closes at another record condition, which affects the count of eleven in the abstract, contributions, table 2 and section 4.2.
7. **3,959 records and 501 reactions** (manuscript 4.2.1). This check finds 3,975 and 500.
8. **Out of date, not a numerical error.** Manuscript 2.3 and note 1 to the author say that the axiom check does not cover the model cycles; `Axioms.lean` now imports `ModelEnergyCycles`.

No discrepancy was found in any Lean matrix, rate vector, net vector or bound relative to the records that the file names.
