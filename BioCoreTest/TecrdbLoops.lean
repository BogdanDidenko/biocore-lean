module

public import BioCore.Laws.DataLoop

/-!
# Cycles of published equilibrium constants that describe a perpetual loop (generated)

Generated from the table `tecrdb.csv` of the Zenodo record 10.5281/zenodo.25105599 (training data of
equilibrator-estimator 0.1.0b3; SHA-256 of `training-data.zip`
`03865ebdfc39a457ccfcee6954e710819c7c49e70fd97fe5fb483373453b0d8c`); do not edit by hand.

Rule. Records with an apparent equilibrium constant, a pH and a temperature are used. A reaction and its
reverse count as one reaction; each is written in one fixed direction, and the constant of a record written
the other way round is inverted. A cycle is a set of three or four different reactions that sum to zero
with coefficients +1 or -1 and has no smaller cycle inside it. A condition is the temperature and pH of a
record of the cycle; the records of each reaction within 2.5 K and 0.15 pH units of it (limits included)
are its matched records. Among the conditions at which every reaction has a matched record, the one at
which the constants come closest to closing is used: the choice most favourable to the data. Where several
conditions give the same smallest gap, the first by temperature and then by pH is used. The factor in each
heading is rounded down to two decimals.

Declared premise, ours and not the database's: the true `-ln K'` of each reaction lies between the smallest
and the largest value of its matched records, widened by a stated factor on each side (rounded outward to
`1e-4`). In each namespace `stoich` holds the reactions (rows: species in the order listed), `loop` the
cycle, `lo` and `hi` the bounds for the factor 1.5, and `mix` a composition. `loop_closed` is the
conservation law (the loop changes no amount); `loop_runs` is the direction law (at the composition `mix`
every reaction of the loop runs down its Gibbs energy, for all constants within the bounds); `refused`
concludes that no values of the species give constants within the bounds. Where the cycle is also refused
for the factor 3, `lo3`, `hi3`, `mix3`, `loop_runs3` and `refused3` state the same for that factor.
-/

@[expose] public section

namespace BioCoreTest.TecrdbLoops

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction

/-! ## Cycle 54: 298.15 K, pH 7.9; the constants miss closure by a factor 898; refused up to a factor 5.47 per constant.

Species (rows): kegg:C00001, kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00014, kegg:C00025, kegg:C00026, kegg:C00263, kegg:C00441.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00003 + kegg:C00025  (glutamate dehydrogenase)
    tecrdb:1525, 38EUL/ADL, K' = 3.6e-08 (record written in the reverse direction), T = 298.15 K, pH = 8.01
    tecrdb:1526, 38EUL/ADL, K' = 7e-08 (record written in the reverse direction), T = 298.15 K, pH = 8.05
    tecrdb:1532, 38EUL/ADL, K' = 2.4e-08 (record written in the reverse direction), T = 298.15 K, pH = 7.82
- 1: kegg:C00005 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00006 + kegg:C00025  (glutamate dehydrogenase (NAD(P)+))
    tecrdb:2425, 59FRI, K' = 4.5e-06 (record written in the reverse direction), T = 298.15 K, pH = 8
- 2: kegg:C00004 + kegg:C00441 = kegg:C00003 + kegg:C00263  (homoserine dehydrogenase)
    tecrdb:4126, 55BLA/WRI3, K' = 0.0088 (record written in the reverse direction), T = 298.15 K, pH = 7.9
- 3: kegg:C00006 + kegg:C00263 = kegg:C00005 + kegg:C00441  (homoserine dehydrogenase)
    tecrdb:4127, 55BLA/WRI3, K' = 0.00063, T = 298.15 K, pH = 7.9
-/

namespace Cycle54

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 1, 0, 1, 0; -1, 0, -1, 0; 0, -1, 0, 1; 0, 1, 0, -1; -1, -1, 0, 0; 1, 1, 0, 0; -1, -1, 0, 0; 0, 0, 1, -1; 0, 0, -1, 1]

def loop : Fin 4 → ℝ := ![1, -1, -1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-179507 / 10000, -127169 / 10000, -10277 / 2000, 69643 / 10000]

noncomputable def hi : Fin 4 → ℝ := ![-160693 / 10000, -119059 / 10000, -1731 / 400, 77753 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-200, 200, -200, -200, 1992367 / 10000, 200, -740901 / 4000, -200, -200, 1753523 / 9059]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def lo3 : Fin 4 → ℝ := ![-186439 / 10000, -134101 / 10000, -58317 / 10000, 62711 / 10000]

noncomputable def hi3 : Fin 4 → ℝ := ![-153761 / 10000, -7008 / 625, -36343 / 10000, 16937 / 2000]

noncomputable def mix3 : Fin 10 → ℝ :=
  ![-200, 200, -200, -200, 1992367 / 10000, 200, -740901 / 4000, -200, -200, 1753523 / 9059]

theorem loop_runs3 (g : Fin 4 → ℝ) (hg : ∀ j, lo3 j ≤ g j ∧ g j ≤ hi3 j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix3) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix3, lo3, hi3, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 3 of the matched records. -/
theorem refused3 : ¬ FromSpeciesValuesWithin stoich lo3 hi3 :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix3 loop_closed loop_ne_zero loop_runs3

end Cycle54

/-! ## Cycle 26: 297.15 K, pH 7; the constants miss closure by a factor 509.1; refused up to a factor 4.75 per constant.

Species (rows): kegg:C00001, kegg:C00002, kegg:C00008, kegg:C00009, kegg:C00020, kegg:C00103, kegg:C00498.
Reactions (columns) and matched records:
- 0: kegg:C00008 + kegg:C00009 = kegg:C00001 + kegg:C00002  (Ca2+-transporting ATPase)
    tecrdb:2626, 85FAG/DEW, K' = 40000 (record written in the reverse direction), T = 295.15 K, pH = 7
- 1: kegg:C00020 + kegg:C00103 = kegg:C00001 + kegg:C00498  (ADPglucose phosphodiesterase)
    tecrdb:2417, 00ROD/BAR, K' = 110 (record written in the reverse direction), T = 298.15 K, pH = 7
- 2: 2 kegg:C00008 = kegg:C00002 + kegg:C00020  (adenylate kinase)
    opentecr:2-598-1-1-36, 91TEW/GOL2, K' = 0.365, T = 298.15 K, pH = 6.88
    tecrdb:2026, 83KHO/KAR, K' = 0.6, T = 297.15 K, pH = 7
    tecrdb:2415, 61ATK/BUR, K' = 0.48, T = 298.15 K, pH = 7
    tecrdb:2416, 61ATK/BUR, K' = 0.28, T = 298.15 K, pH = 7
- 3: kegg:C00009 + kegg:C00498 = kegg:C00008 + kegg:C00103  (ADP-glucose phosphorylase)
    tecrdb:2310, 06MCC/ARA, K' = 0.2 (record written in the reverse direction), T = 298.15 K, pH = 7
    tecrdb:2311, 06MCC/ARA, K' = 0.025 (record written in the reverse direction), T = 298.15 K, pH = 7
-/

namespace Cycle26

def stoich : Matrix (Fin 7) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 1, 0, 1, 0; -1, 0, -2, 1; -1, 0, 0, -1; 0, -1, 1, 0; 0, -1, 0, 1; 0, 1, 0, -1]

def loop : Fin 4 → ℝ := ![-1, 1, 1, 1]

noncomputable def lo : Fin 4 → ℝ := ![101911 / 10000, 859 / 200, 1053 / 10000, -2559 / 625]

noncomputable def hi : Fin 4 → ℝ := ![110021 / 10000, 2553 / 500, 3357 / 2000, -12039 / 10000]

noncomputable def mix : Fin 7 → ℝ :=
  ![-200, -200, -824324 / 4151, -575977 / 2994, -200, -1549931 / 8000, -200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def lo3 : Fin 4 → ℝ := ![4749 / 500, 18009 / 5000, -2939 / 5000, -383 / 80]

noncomputable def hi3 : Fin 4 → ℝ := ![116953 / 10000, 57991 / 10000, 5929 / 2500, -1277 / 2500]

noncomputable def mix3 : Fin 7 → ℝ :=
  ![-200, -200, -824324 / 4151, -575977 / 2994, -200, -1549931 / 8000, -200]

theorem loop_runs3 (g : Fin 4 → ℝ) (hg : ∀ j, lo3 j ≤ g j ∧ g j ≤ hi3 j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix3) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix3, lo3, hi3, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 3 of the matched records. -/
theorem refused3 : ¬ FromSpeciesValuesWithin stoich lo3 hi3 :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix3 loop_closed loop_ne_zero loop_runs3

end Cycle26

/-! ## Cycle 29: 303 K, pH 7.4; the constants miss closure by a factor 65.33; refused up to a factor 4.02 per constant.

Species (rows): kegg:C00001, kegg:C00002, kegg:C00009, kegg:C00013, kegg:C00059, kegg:C00224.
Reactions (columns) and matched records:
- 0: 2 kegg:C00009 + kegg:C00224 = kegg:C00001 + kegg:C00002 + kegg:C00059  (sulfate adenylyltransferase and inorganic pyrophosphatase)
    tecrdb:2580, 58WIL/BAN, K' = 6e-07 (record written in the reverse direction), T = 303.15 K, pH = 7.5
    tecrdb:3811, 58WIL/BAN, K' = 6e-07 (record written in the reverse direction), T = 303.15 K, pH = 7.5
- 1: 2 kegg:C00009 = kegg:C00001 + kegg:C00013  (inorganic pyrophosphatase)
    tecrdb:3095, 74FLO/FLE, K' = 3120 (record written in the reverse direction), T = 303 K, pH = 7.4
    tecrdb:3523, 86DAL/REN, K' = 980 (record written in the reverse direction), T = 303.15 K, pH = 7.3
    tecrdb:3540, 86DAL/REN, K' = 3300 (record written in the reverse direction), T = 303.15 K, pH = 7.3
    tecrdb:3549, 86DAL/REN, K' = 1500 (record written in the reverse direction), T = 303.15 K, pH = 7.3
- 2: kegg:C00013 + kegg:C00224 = kegg:C00002 + kegg:C00059  (sulfate adenylyltransferase)
    opentecr:2-601-1-4-1, 58WIL/BAN, K' = 4e-08 (record written in the reverse direction), T = 303.15 K, pH = 7.5
-/

namespace Cycle29

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![1, 1, 0; 1, 0, 1; -2, -2, 0; 0, 1, -1; 1, 0, 1; -1, 0, -1]

def loop : Fin 3 → ℝ := ![1, -1, -1]

noncomputable def lo : Fin 3 → ℝ := ![-147319 / 10000, 3241 / 500, -174399 / 10000]

noncomputable def hi : Fin 3 → ℝ := ![-17401 / 1250, 5317 / 625, -166289 / 10000]

noncomputable def mix : Fin 6 → ℝ :=
  ![-200, -200, -1155507 / 5858, -200, -1374322 / 7569, -200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 3 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def lo3 : Fin 3 → ℝ := ![-617 / 40, 57889 / 10000, -18133 / 1000]

noncomputable def hi3 : Fin 3 → ℝ := ![-132277 / 10000, 92003 / 10000, -159357 / 10000]

noncomputable def mix3 : Fin 6 → ℝ :=
  ![-200, -200, -1155507 / 5858, -200, -1374322 / 7569, -200]

theorem loop_runs3 (g : Fin 3 → ℝ) (hg : ∀ j, lo3 j ≤ g j ∧ g j ≤ hi3 j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix3) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix3, lo3, hi3, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 3 of the matched records. -/
theorem refused3 : ¬ FromSpeciesValuesWithin stoich lo3 hi3 :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix3 loop_closed loop_ne_zero loop_runs3

end Cycle29

/-! ## Cycle 48: 298.15 K, pH 7.92; the constants miss closure by a factor 92.86; refused up to a factor 3.10 per constant.

Species (rows): kegg:C00001, kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00014, kegg:C00025, kegg:C00026, kegg:C00048, kegg:C00160.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00003 + kegg:C00025  (glutamate dehydrogenase)
    tecrdb:1525, 38EUL/ADL, K' = 3.6e-08 (record written in the reverse direction), T = 298.15 K, pH = 8.01
    tecrdb:1526, 38EUL/ADL, K' = 7e-08 (record written in the reverse direction), T = 298.15 K, pH = 8.05
    tecrdb:1532, 38EUL/ADL, K' = 2.4e-08 (record written in the reverse direction), T = 298.15 K, pH = 7.82
- 1: kegg:C00005 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00006 + kegg:C00025  (glutamate dehydrogenase (NAD(P)+))
    tecrdb:2425, 59FRI, K' = 4.5e-06 (record written in the reverse direction), T = 298.15 K, pH = 8
- 2: kegg:C00004 + kegg:C00048 = kegg:C00003 + kegg:C00160  (glyoxylate reductase)
    opentecr:1-535-2-1-1, 66CAR/HUL, K' = 7.6e-10 (record written in the reverse direction), T = 298.15 K, pH = 8
    opentecr:1-535-2-1-2, 66CAR/HUL, K' = 6.4e-10 (record written in the reverse direction), T = 298.15 K, pH = 8.05
    opentecr:1-535-2-1-3, 66CAR/HUL, K' = 5.2e-10 (record written in the reverse direction), T = 298.15 K, pH = 8.07
    tecrdb:1835, 55ZEL, K' = 1.03e-07 (record written in the reverse direction), T = 298.15 K, pH = 7.82
    tecrdb:1836, 55ZEL, K' = 2.92e-07 (record written in the reverse direction), T = 298.15 K, pH = 8
    tecrdb:1839, 55ZEL, K' = 9.29e-08 (record written in the reverse direction), T = 298.15 K, pH = 7.83
    tecrdb:1840, 55ZEL, K' = 1.2e-07 (record written in the reverse direction), T = 298.15 K, pH = 7.85
    tecrdb:3663, 68KOH/JAK2, K' = 2.4e-07 (record written in the reverse direction), T = 298.15 K, pH = 8
- 3: kegg:C00006 + kegg:C00160 = kegg:C00005 + kegg:C00048  (glyoxylate reductase (NADP+))
    opentecr:1-553-2-2-1, 66CAR/HUL, K' = 1.4e-10, T = 298.15 K, pH = 7.77
    opentecr:1-553-2-2-2, 66CAR/HUL, K' = 1.4e-10, T = 298.15 K, pH = 7.83
    opentecr:1-553-2-2-3, 66CAR/HUL, K' = 3.6e-10, T = 298.15 K, pH = 7.88
    opentecr:1-553-2-2-4, 66CAR/HUL, K' = 3.5e-10, T = 298.15 K, pH = 7.9
    opentecr:1-553-2-2-5, 66CAR/HUL, K' = 9e-11, T = 298.15 K, pH = 7.92
-/

namespace Cycle48

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 1, 0, 1, 0; -1, 0, -1, 0; 0, -1, 0, 1; 0, 1, 0, -1; -1, -1, 0, 0; 1, 1, 0, 0; -1, -1, 0, 0; 0, 0, -1, 1; 0, 0, 1, -1]

def loop : Fin 4 → ℝ := ![1, -1, -1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-179507 / 10000, -127169 / 10000, -217827 / 10000, 106697 / 5000]

noncomputable def hi : Fin 4 → ℝ := ![-160693 / 10000, -119059 / 10000, -14641 / 1000, 235367 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-200, -200, 142347 / 802, 1435103 / 8000, -200, -1727968 / 8961, 200, -200, -200, 200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def lo3 : Fin 4 → ℝ := ![-186439 / 10000, -134101 / 10000, -224759 / 10000, 206463 / 10000]

noncomputable def hi3 : Fin 4 → ℝ := ![-153761 / 10000, -7008 / 625, -69739 / 5000, 242299 / 10000]

noncomputable def mix3 : Fin 10 → ℝ :=
  ![-200, -200, 17749 / 100, 896939 / 5000, -200, -24104 / 125, 200, -200, -200, 200]

theorem loop_runs3 (g : Fin 4 → ℝ) (hg : ∀ j, lo3 j ≤ g j ∧ g j ≤ hi3 j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix3) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix3, lo3, hi3, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 3 of the matched records. -/
theorem refused3 : ¬ FromSpeciesValuesWithin stoich lo3 hi3 :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix3 loop_closed loop_ne_zero loop_runs3

end Cycle48

/-! ## Cycle 40: 298.15 K, pH 7.9; the constants miss closure by a factor 27.92; refused up to a factor 3.03 per constant.

Species (rows): kegg:C00001, kegg:C00003, kegg:C00004, kegg:C00014, kegg:C00022, kegg:C00025, kegg:C00026, kegg:C00041.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00014 + kegg:C00022 = kegg:C00001 + kegg:C00003 + kegg:C00041  (alanine dehydrogenase)
    tecrdb:2399, 81GRI/CLE, K' = 4.3e-06 (record written in the reverse direction), T = 298.15 K, pH = 7.9
    tecrdb:489, 60PIE/WIA, K' = 6.01e-06 (record written in the reverse direction), T = 298.15 K, pH = 7.97
    tecrdb:490, 60PIE/WIA, K' = 7.68e-06 (record written in the reverse direction), T = 298.15 K, pH = 7.98
- 1: kegg:C00004 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00003 + kegg:C00025  (glutamate dehydrogenase)
    tecrdb:1525, 38EUL/ADL, K' = 3.6e-08 (record written in the reverse direction), T = 298.15 K, pH = 8.01
    tecrdb:1526, 38EUL/ADL, K' = 7e-08 (record written in the reverse direction), T = 298.15 K, pH = 8.05
    tecrdb:1532, 38EUL/ADL, K' = 2.4e-08 (record written in the reverse direction), T = 298.15 K, pH = 7.82
- 2: kegg:C00026 + kegg:C00041 = kegg:C00022 + kegg:C00025  (alanine transaminase)
    tecrdb:505, 65BUL/HAN, K' = 2.2, T = 298.15 K, pH = 8
-/

namespace Cycle40

def stoich : Matrix (Fin 8) (Fin 3) ℝ :=
  !![1, 1, 0; 1, 1, 0; -1, -1, 0; -1, -1, 0; -1, 0, 1; 0, 1, 1; 0, -1, -1; 1, 0, -1]

def loop : Fin 3 → ℝ := ![-1, 1, -1]

noncomputable def lo : Fin 3 → ℝ := ![-15953 / 1250, -179507 / 10000, -597 / 500]

noncomputable def hi : Fin 3 → ℝ := ![-56857 / 5000, -160693 / 10000, -3829 / 10000]

noncomputable def mix : Fin 8 → ℝ :=
  ![-200, -200, 36927 / 200, -200, -200, 200, -200, 1981017 / 10000]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 3 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def lo3 : Fin 3 → ℝ := ![-33639 / 2500, -186439 / 10000, -18871 / 10000]

noncomputable def hi3 : Fin 3 → ℝ := ![-53391 / 5000, -153761 / 10000, 1551 / 5000]

noncomputable def mix3 : Fin 8 → ℝ :=
  ![-200, -200, 1274351 / 6902, -200, -200, 200, -200, 1076485 / 5434]

theorem loop_runs3 (g : Fin 3 → ℝ) (hg : ∀ j, lo3 j ≤ g j ∧ g j ≤ hi3 j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix3) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix3, lo3, hi3, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 3 of the matched records. -/
theorem refused3 : ¬ FromSpeciesValuesWithin stoich lo3 hi3 :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix3 loop_closed loop_ne_zero loop_runs3

end Cycle40

/-! ## Cycle 77: 308.15 K, pH 7.8; the constants miss closure by a factor 13.77; refused up to a factor 2.39 per constant.

Species (rows): kegg:C00001, kegg:C00009, kegg:C00013, kegg:C00065, kegg:C01005.
Reactions (columns) and matched records:
- 0: 2 kegg:C00009 = kegg:C00001 + kegg:C00013  (alkaline phosphatase)
    opentecr:3-1087-2-1-121, 84DEM, K' = 310 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-157, 84DEM, K' = 310 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-22, 84DEM, K' = 370 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-42, 84DEM, K' = 1500 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-44, 84DEM, K' = 370 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-45, 84DEM, K' = 180 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-57, 84DEM, K' = 3000 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-83, 84DEM, K' = 370 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:2553, 82DEM, K' = 235 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:2556, 82DEM, K' = 572 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3398, 84DEM, K' = 1500 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3399, 84DEM, K' = 650 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3400, 84DEM, K' = 370 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3401, 84DEM, K' = 180 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3402, 84DEM, K' = 74 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3405, 84DEM, K' = 370 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3406, 84DEM, K' = 500 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3407, 84DEM, K' = 3000 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3408, 84DEM, K' = 61 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3410, 84DEM, K' = 430 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3411, 84DEM, K' = 310 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3412, 84DEM, K' = 450 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3413, 84DEM, K' = 400 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3415, 84DEM, K' = 180 (record written in the reverse direction), T = 308.15 K, pH = 7.82
    tecrdb:3423, 84DEM, K' = 440 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3424, 84DEM, K' = 180 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3425, 84DEM, K' = 110 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3426, 84DEM, K' = 74 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3431, 84DEM, K' = 230 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3437, 84DEM, K' = 160 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3441, 84DEM, K' = 270 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3442, 84DEM, K' = 970 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3443, 84DEM, K' = 71 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3444, 84DEM, K' = 72 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3445, 84DEM, K' = 170 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3446, 84DEM, K' = 110 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3447, 84DEM, K' = 97 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3448, 84DEM, K' = 82 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3449, 84DEM, K' = 372 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3452, 84DEM, K' = 82 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3454, 84DEM, K' = 170 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3458, 84DEM, K' = 1000 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3461, 84DEM, K' = 130 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3462, 84DEM, K' = 350 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3463, 84DEM, K' = 72 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3466, 84DEM, K' = 110 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3468, 84DEM, K' = 660 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3470, 84DEM, K' = 540 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3471, 84DEM, K' = 900 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3474, 84DEM, K' = 400 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3475, 84DEM, K' = 530 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3949, 89ROM/DEM, K' = 1400 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3950, 89ROM/DEM, K' = 330 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3951, 89ROM/DEM, K' = 83 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3952, 89ROM/DEM, K' = 112 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3960, 89ROM/DEM, K' = 590 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3963, 89ROM/DEM, K' = 1600 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3968, 89ROM/DEM, K' = 313 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3970, 89ROM/DEM, K' = 357 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3978, 89ROM/DEM, K' = 184 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3979, 89ROM/DEM, K' = 100 (record written in the reverse direction), T = 308.15 K, pH = 7.8
- 1: kegg:C00009 + kegg:C00065 = kegg:C00001 + kegg:C01005  (alkaline phosphatase)
    tecrdb:3681, 89ROM/DEM, K' = 45 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3682, 89ROM/DEM, K' = 47 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3683, 89ROM/DEM, K' = 45 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3691, 89ROM/DEM, K' = 490 (record written in the reverse direction), T = 308.2 K, pH = 7.8
    tecrdb:3698, 89ROM/DEM, K' = 49 (record written in the reverse direction), T = 308.15 K, pH = 7.8
    tecrdb:3699, 89ROM/DEM, K' = 550 (record written in the reverse direction), T = 308.2 K, pH = 7.8
    tecrdb:3709, 89ROM/DEM, K' = 45 (record written in the reverse direction), T = 308.15 K, pH = 7.8
- 2: kegg:C00013 + kegg:C00065 = kegg:C00009 + kegg:C01005  (pyrophosphate-serine phosphotransferase)
    tecrdb:68, 72CAG/FRI, K' = 918, T = 310.15 K, pH = 7.7
    tecrdb:70, 72CAG/FRI, K' = 991, T = 310.15 K, pH = 7.7
-/

namespace Cycle77

def stoich : Matrix (Fin 5) (Fin 3) ℝ :=
  !![1, 1, 0; -2, -1, 1; 1, 0, -1; 0, -1, -1; 0, 1, 1]

def loop : Fin 3 → ℝ := ![1, -1, 1]

noncomputable def lo : Fin 3 → ℝ := ![18527 / 5000, 34011 / 10000, -36521 / 5000]

noncomputable def hi : Fin 3 → ℝ := ![84119 / 10000, 33577 / 5000, -64167 / 10000]

noncomputable def mix : Fin 5 → ℝ :=
  ![-200, -733349 / 3750, -200, -200, -992461 / 5000]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 3 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle77

/-! ## Cycle 154: 298.15 K, pH 7.9; the constants miss closure by a factor 14.52; refused up to a factor 1.95 per constant.

Species (rows): kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00207, kegg:C00263, kegg:C00441, kegg:C01845.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00207 = kegg:C00003 + kegg:C01845  (alcohol dehydrogenase)
    tecrdb:1966, 80COO/BLA, K' = 0.53 (record written in the reverse direction), T = 298.15 K, pH = 8
- 1: kegg:C00004 + kegg:C00441 = kegg:C00003 + kegg:C00263  (homoserine dehydrogenase)
    tecrdb:4126, 55BLA/WRI3, K' = 0.0088 (record written in the reverse direction), T = 298.15 K, pH = 7.9
- 2: kegg:C00006 + kegg:C01845 = kegg:C00005 + kegg:C00207  (alcohol dehydrogenase)
    tecrdb:1674, 03KIN, K' = 0.551, T = 298.15 K, pH = 8.02
- 3: kegg:C00006 + kegg:C00263 = kegg:C00005 + kegg:C00441  (homoserine dehydrogenase)
    tecrdb:4127, 55BLA/WRI3, K' = 0.00063, T = 298.15 K, pH = 7.9
-/

namespace Cycle154

def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![1, 1, 0, 0; -1, -1, 0, 0; 0, 0, 1, 1; 0, 0, -1, -1; -1, 0, 1, 0; 0, 1, 0, -1; 0, -1, 0, 1; 1, 0, -1, 0]

def loop : Fin 4 → ℝ := ![1, -1, 1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-2601 / 2500, -10277 / 2000, 381 / 2000, 69643 / 10000]

noncomputable def hi : Fin 4 → ℝ := ![-1147 / 5000, -1731 / 400, 2003 / 2000, 77753 / 10000]

noncomputable def mix : Fin 8 → ℝ :=
  ![321697 / 1619, -200, -200, 200, 1947405 / 9799, -200, 1546393 / 8000, -200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle154

/-! ## Cycle 122: 298.15 K, pH 6.99; the constants miss closure by a factor 5.916; refused up to a factor 1.80 per constant.

Species (rows): kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00232, kegg:C00989.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00006 = kegg:C00003 + kegg:C00005  (NAD(P)+ transhydrogenase (B-specific))
    tecrdb:770, 77VEE/KRU, K' = 0.41, T = 298.15 K, pH = 6.99
- 1: kegg:C00004 + kegg:C00232 = kegg:C00003 + kegg:C00989  (4-hydroxybutyrate dehydrogenase)
    tecrdb:173, 60NIR/JAK, K' = 3.9 (record written in the reverse direction), T = 298.15 K, pH = 7.14
- 2: kegg:C00006 + kegg:C00989 = kegg:C00005 + kegg:C00232  (succinate-semialdehyde reductase)
    tecrdb:4346, 85HEA/CHU, K' = 3.7 (record written in the reverse direction), T = 298.15 K, pH = 7
-/

namespace Cycle122

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![1, 1, 0; -1, -1, 0; 1, 0, 1; -1, 0, -1; 0, -1, 1; 0, 1, -1]

def loop : Fin 3 → ℝ := ![1, -1, -1]

noncomputable def lo : Fin 3 → ℝ := ![4861 / 10000, 1911 / 2000, 2257 / 2500]

noncomputable def hi : Fin 3 → ℝ := ![12971 / 10000, 3533 / 2000, 8569 / 5000]

noncomputable def mix : Fin 6 → ℝ :=
  ![-200, 200, 238219 / 1200, -200, -200, 1537470 / 7717]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 3 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle122

/-! ## Cycle 153: 298.15 K, pH 7.14; the constants miss closure by a factor 7.438; refused up to a factor 1.65 per constant.

Species (rows): kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00207, kegg:C00232, kegg:C00989, kegg:C01845.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00207 = kegg:C00003 + kegg:C01845  (alcohol dehydrogenase)
    opentecr:1-527-1-1-22, 53BUR/WIL, K' = 0.136 (record written in the reverse direction), T = 298.15 K, pH = 7.28
    tecrdb:1483, 52BUR, K' = 0.073 (record written in the reverse direction), T = 298.15 K, pH = 7
    tecrdb:4357, 53BUR/WIL, K' = 0.136 (record written in the reverse direction), T = 298.15 K, pH = 7.28
    tecrdb:4358, 53BUR/WIL, K' = 0.134 (record written in the reverse direction), T = 298.15 K, pH = 7.28
    tecrdb:4371, 53BUR/WIL, K' = 0.0758 (record written in the reverse direction), T = 298.15 K, pH = 7.03
    tecrdb:4372, 53BUR/WIL, K' = 0.109 (record written in the reverse direction), T = 298.15 K, pH = 7.18
- 1: kegg:C00004 + kegg:C00232 = kegg:C00003 + kegg:C00989  (4-hydroxybutyrate dehydrogenase)
    tecrdb:173, 60NIR/JAK, K' = 3.9 (record written in the reverse direction), T = 298.15 K, pH = 7.14
- 2: kegg:C00006 + kegg:C01845 = kegg:C00005 + kegg:C00207  (alcohol dehydrogenase)
    tecrdb:1666, 03KIN, K' = 0.0701, T = 298.15 K, pH = 7.11
    tecrdb:1673, 03KIN, K' = 0.0967, T = 298.15 K, pH = 7.25
- 3: kegg:C00006 + kegg:C00989 = kegg:C00005 + kegg:C00232  (succinate-semialdehyde reductase)
    tecrdb:4346, 85HEA/CHU, K' = 3.7 (record written in the reverse direction), T = 298.15 K, pH = 7
-/

namespace Cycle153

def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![1, 1, 0, 0; -1, -1, 0, 0; 0, 0, 1, 1; 0, 0, -1, -1; -1, 0, 1, 0; 0, -1, 0, 1; 0, 1, 0, -1; 1, 0, -1, 0]

def loop : Fin 4 → ℝ := ![1, -1, 1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-7557 / 2500, 1911 / 2000, 9653 / 5000, 2257 / 2500]

noncomputable def hi : Fin 4 → ℝ := ![-1987 / 1250, 3533 / 2000, 30633 / 10000, 8569 / 5000]

noncomputable def mix : Fin 8 → ℝ :=
  ![-200, 45458 / 229, 1632005 / 8291, -200, -200, -200, 247059 / 1250, 200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle153

/-! ## Cycle 49: 311.15 K, pH 6.9; the constants miss closure by a factor 7.107; refused up to a factor 1.63 per constant.

Species (rows): kegg:C00001, kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00014, kegg:C00025, kegg:C00026, kegg:C00051, kegg:C00127.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00003 + kegg:C00025  (glutamate dehydrogenase)
    tecrdb:1808, 67ENG/DAL, K' = 4.3e-06 (record written in the reverse direction), T = 309.8 K, pH = 7
    tecrdb:1810, 67ENG/DAL, K' = 5.3e-06 (record written in the reverse direction), T = 311.1 K, pH = 7
- 1: kegg:C00005 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00006 + kegg:C00025  (glutamate dehydrogenase (NADP+))
    tecrdb:1328, 67ENG/DAL, K' = 3.2e-06 (record written in the reverse direction), T = 309.8 K, pH = 7
    tecrdb:1329, 67ENG/DAL, K' = 3.6e-06 (record written in the reverse direction), T = 311.1 K, pH = 7
- 2: kegg:C00004 + kegg:C00127 = kegg:C00003 + 2 kegg:C00051  (glutathione reductase (NAD(P)H))
    tecrdb:58, 64ROS/RAP, K' = 0.001 (record written in the reverse direction), T = 313.15 K, pH = 7
- 3: kegg:C00006 + 2 kegg:C00051 = kegg:C00005 + kegg:C00127  (glutathione reductase (NAD(P)H))
    tecrdb:3481, 68VEE, K' = 0.0156, T = 311.15 K, pH = 6.9
    tecrdb:74, 63SCO/DUN, K' = 0.00595, T = 313.15 K, pH = 6.8
-/

namespace Cycle49

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 1, 0, 1, 0; -1, 0, -1, 0; 0, -1, 0, 1; 0, 1, 0, -1; -1, -1, 0, 0; 1, 1, 0, 0; -1, -1, 0, 0; 0, 0, 2, -2; 0, 0, -1, 1]

def loop : Fin 4 → ℝ := ![-1, 1, 1, 1]

noncomputable def lo : Fin 4 → ℝ := ![-15953 / 1250, -130579 / 10000, -73133 / 10000, 751 / 200]

noncomputable def hi : Fin 4 → ℝ := ![-117423 / 10000, -121291 / 10000, -32511 / 5000, 55299 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-1724869 / 9177, -200, 497993 / 2500, 200, -200, -200, 200, -200, 979651 / 9529, -200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle49

/-! ## Cycle 127: 298.15 K, pH 7.37; the constants miss closure by a factor 3.79; refused up to a factor 1.55 per constant.

Species (rows): kegg:C00003, kegg:C00004, kegg:C00025, kegg:C00026, kegg:C00036, kegg:C00049, kegg:C00149.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00026 + kegg:C00049 = kegg:C00003 + kegg:C00025 + kegg:C00149  (malate dehydrogenase and aspartate aminotransferase)
    tecrdb:294, 80PET/AMI, K' = 4.1e-05 (record written in the reverse direction), T = 298.15 K, pH = 7.4
- 1: kegg:C00004 + kegg:C00036 = kegg:C00003 + kegg:C00149  (malate dehydrogenase)
    tecrdb:1398, 66BER/MOE, K' = 2.43e-05 (record written in the reverse direction), T = 298.15 K, pH = 7.37
    tecrdb:2282, 37EUL/ADL, K' = 2.3e-05 (record written in the reverse direction), T = 298.15 K, pH = 7.46
- 2: kegg:C00026 + kegg:C00049 = kegg:C00025 + kegg:C00036  (aspartate transaminase)
    tecrdb:2036, 53KRE2, K' = 0.148, T = 298.15 K, pH = 7.4
-/

namespace Cycle127

def stoich : Matrix (Fin 7) (Fin 3) ℝ :=
  !![1, 1, 0; -1, -1, 0; 1, 0, 1; -1, 0, -1; 0, -1, 1; -1, 0, -1; 1, 1, 0]

def loop : Fin 3 → ℝ := ![1, -1, -1]

noncomputable def lo : Fin 3 → ℝ := ![-4203 / 400, -22171 / 2000, 301 / 200]

noncomputable def hi : Fin 3 → ℝ := ![-24241 / 2500, -20439 / 2000, 23161 / 10000]

noncomputable def mix : Fin 7 → ℝ :=
  ![-200, 1416569 / 7500, -200, -1720691 / 8667, -200, -200, 200]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_runs (g : Fin 3 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- No values of the species give constants within a factor 1.5 of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle127

end BioCoreTest.TecrdbLoops
