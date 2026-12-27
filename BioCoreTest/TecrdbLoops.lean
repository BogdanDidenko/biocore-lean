module

public import BioCore.Laws.DataLoop

/-!
# Cycles of published equilibrium constants: the error that each cycle requires (generated)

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
conditions give the same smallest gap, the first by temperature and then by pH is used.

The range of a reaction runs from the smallest to the largest `-ln K'` of its matched records. Around a
cycle the constants must multiply to one. Where the ranges of a cycle of `n` reactions miss this by a factor
`g`, the cycle closes only if some constant lies outside its range by a factor of at least `g^(1/n)`. No
tolerance is chosen: each namespace brackets this number of its own cycle between two checked statements.

- `refused`: no values of the species give constants within the ranges widened by the lower factor of the
  heading (bounds `lo`, `hi`, rounded outward to `1e-4`, so the statement covers slightly more than the
  factor). It follows from `loop_closed` (conservation: the loop changes no amount) and `loop_runs`
  (direction: at the composition `mix` every reaction of the loop runs down its Gibbs energy, for all
  constants within the bounds).
- `consistent`: values of the species exist that give constants within the ranges widened by the upper
  factor of the heading (bounds `loW`, `hiW`, rounded inward to `1e-4`, so the statement needs slightly less
  than the factor).

In each namespace `stoich` holds the reactions (rows: species in the order listed) and `loop` the cycle.
-/

@[expose] public section

namespace BioCoreTest.TecrdbLoops

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction

/-! ## Cycle 54: 298.15 K, pH 7.9; the ranges miss closure by a factor 898; refused at a factor 5.47 per constant, consistent at 5.48.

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

noncomputable def lo : Fin 4 → ℝ := ![-38489 / 2000, -35027 / 2500, -64323 / 10000, 11341 / 2000]

noncomputable def hi : Fin 4 → ℝ := ![-73877 / 5000, -106121 / 10000, -30337 / 10000, 90691 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-200, 200, -200, -200, 124523 / 625, 200, -1852253 / 10000, -200, -200, 193567 / 1000]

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

/-- No values of the species give constants within a factor 5.47 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-192463 / 10000, -1121 / 80, -64341 / 10000, 56687 / 10000]

noncomputable def hiW : Fin 4 → ℝ := ![-147737 / 10000, -13263 / 1250, -30319 / 10000, 22677 / 2500]

/-- Values of the species exist that give constants within a factor 5.48 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 394673 / 9059, -50, -50, 177321 / 4000, 50, -50, -416583 / 10000, -50, 50], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle54

/-! ## Cycle 26: 297.15 K, pH 7; the ranges miss closure by a factor 509.1; refused at a factor 4.74 per constant, consistent at 4.76.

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

noncomputable def lo : Fin 4 → ℝ := ![18081 / 2000, 7861 / 2500, -10453 / 10000, -1049 / 200]

noncomputable def hi : Fin 4 → ℝ := ![121527 / 10000, 31283 / 5000, 28291 / 10000, -267 / 5000]

noncomputable def mix : Fin 7 → ℝ :=
  ![-200, -200, -272855 / 1374, -1539017 / 8000, -200, -341566 / 1763, -200]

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

/-- No values of the species give constants within a factor 4.74 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![22591 / 2500, 31403 / 10000, -5247 / 5000, -52491 / 10000]

noncomputable def hiW : Fin 4 → ℝ := ![7598 / 625, 62607 / 10000, 7083 / 2500, -123 / 2500]

/-- Values of the species exist that give constants within a factor 4.76 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-372982 / 8517, -377351 / 8000, -50, -50, -50, -50, -362378 / 7255], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle26

/-! ## Cycle 29: 303 K, pH 7.4; the ranges miss closure by a factor 65.33; refused at a factor 4.02 per constant, consistent at 4.03.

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

noncomputable def lo : Fin 3 → ℝ := ![-157177 / 10000, 27481 / 5000, -184257 / 10000]

noncomputable def hi : Fin 3 → ℝ := ![-2587 / 200, 9493 / 1000, -156431 / 10000]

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

/-- No values of the species give constants within a factor 4.02 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![-157201 / 10000, 27469 / 5000, -184281 / 10000]

noncomputable def hiW : Fin 3 → ℝ := ![-64663 / 5000, 47477 / 5000, -156407 / 10000]

/-- Values of the species exist that give constants within a factor 4.03 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![50, -50, -16093 / 5858, -50, -50, -238972 / 7569], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle29

/-! ## Cycle 48: 298.15 K, pH 7.92; the ranges miss closure by a factor 92.86; refused at a factor 3.10 per constant, consistent at 3.11.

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

noncomputable def lo : Fin 4 → ℝ := ![-186767 / 10000, -134429 / 10000, -112543 / 5000, 41227 / 2000]

noncomputable def hi : Fin 4 → ℝ := ![-153433 / 10000, -559 / 50, -139151 / 10000, 242627 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-200, -200, 402370 / 2267, 1152208 / 6423, -200, -1727968 / 8961, 200, -200, -200, 200]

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

/-- No values of the species give constants within a factor 3.10 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-93399 / 5000, -6723 / 500, -112559 / 5000, 206103 / 10000]

noncomputable def hiW : Fin 4 → ℝ := ![-76701 / 5000, -111769 / 10000, -139119 / 10000, 121329 / 5000]

/-- Values of the species exist that give constants within a factor 3.11 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 22047 / 802, -50, -50, 235103 / 8000, 50, -383818 / 8961, -50, 50, -50], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle48

/-! ## Cycle 40: 298.15 K, pH 7.9; the ranges miss closure by a factor 27.92; refused at a factor 3.03 per constant, consistent at 3.04.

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

noncomputable def lo : Fin 3 → ℝ := ![-26931 / 2000, -93269 / 5000, -18971 / 10000]

noncomputable def hi : Fin 3 → ℝ := ![-106683 / 10000, -76831 / 5000, 1601 / 5000]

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

/-- No values of the species give constants within a factor 3.03 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![-134687 / 10000, -18657 / 1000, -19003 / 10000]

noncomputable def hiW : Fin 3 → ℝ := ![-106651 / 10000, -15363 / 1000, 1617 / 5000]

/-- Values of the species exist that give constants within a factor 3.04 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, -50, 50, -365333 / 10000, -50, 481017 / 10000, -50, 50], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle40

/-! ## Cycle 77: 308.15 K, pH 7.8; the ranges miss closure by a factor 13.77; refused at a factor 2.39 per constant, consistent at 2.40.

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

noncomputable def lo : Fin 3 → ℝ := ![6479 / 2000, 29353 / 10000, -77701 / 10000]

noncomputable def hi : Fin 3 → ℝ := ![88777 / 10000, 71813 / 10000, -59509 / 10000]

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

/-- No values of the species give constants within a factor 2.39 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![6471 / 2000, 1832 / 625, -77741 / 10000]

noncomputable def hiW : Fin 3 → ℝ := ![44409 / 5000, 71853 / 10000, -14867 / 2500]

/-- Values of the species exist that give constants within a factor 2.40 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, -50, -77099 / 1875, -50, -427232 / 9077], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle77

/-! ## Cycle 154: 298.15 K, pH 7.9; the ranges miss closure by a factor 14.52; refused at a factor 1.95 per constant, consistent at 1.96.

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

noncomputable def lo : Fin 4 → ℝ := ![-3257 / 2500, -54009 / 10000, -719 / 10000, 67019 / 10000]

noncomputable def hi : Fin 4 → ℝ := ![33 / 1000, -40651 / 10000, 12639 / 10000, 80377 / 10000]

noncomputable def mix : Fin 8 → ℝ :=
  ![-200, 586324 / 3013, 1546393 / 8000, -200, -200, 200, -200, 949278 / 4879]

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

/-- No values of the species give constants within a factor 1.95 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-6539 / 5000, -54059 / 10000, -769 / 10000, 66969 / 10000]

noncomputable def hiW : Fin 4 → ℝ := ![19 / 500, -40601 / 10000, 12689 / 10000, 80427 / 10000]

/-- Values of the species exist that give constants within a factor 1.96 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 78847 / 1619, 50, -50, -50, 346393 / 8000, -50, 477555 / 9799], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle154

/-! ## Cycle 122: 298.15 K, pH 6.99; the ranges miss closure by a factor 5.916; refused at a factor 1.80 per constant, consistent at 1.81.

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

noncomputable def lo : Fin 3 → ℝ := ![1519 / 5000, 7731 / 10000, 1441 / 2000]

noncomputable def hi : Fin 3 → ℝ := ![7397 / 5000, 1218 / 625, 9481 / 5000]

noncomputable def mix : Fin 6 → ℝ :=
  ![-200, 200, 1488869 / 7500, -200, -200, 886780 / 4451]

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

/-- No values of the species give constants within a factor 1.80 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![2983 / 10000, 7677 / 10000, 7151 / 10000]

noncomputable def hiW : Fin 3 → ℝ := ![14849 / 10000, 19543 / 10000, 2377 / 1250]

/-- Values of the species exist that give constants within a factor 1.81 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 242579 / 5000, 50, -50, -50, 246421 / 5000], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle122

/-! ## Cycle 153: 298.15 K, pH 7.14; the ranges miss closure by a factor 7.438; refused at a factor 1.65 per constant, consistent at 1.66.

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

noncomputable def lo : Fin 4 → ℝ := ![-31181 / 10000, 4301 / 5000, 18353 / 10000, 323 / 400]

noncomputable def hi : Fin 4 → ℝ := ![-14943 / 10000, 9309 / 5000, 31587 / 10000, 4523 / 2500]

noncomputable def mix : Fin 8 → ℝ :=
  ![-200, 1718868 / 8659, 1607793 / 8168, -200, -200, -200, 1147737 / 5807, 200]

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

/-- No values of the species give constants within a factor 1.65 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-31241 / 10000, 4271 / 5000, 9147 / 5000, 501 / 625]

noncomputable def hiW : Fin 4 → ℝ := ![-14883 / 10000, 18677 / 10000, 15823 / 5000, 18151 / 10000]

/-- Values of the species exist that give constants within a factor 1.66 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 52249 / 1081, 50, -50, -50, -50, 179949 / 3658, 260527 / 5562], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle153

/-! ## Cycle 49: 311.15 K, pH 6.9; the ranges miss closure by a factor 7.107; refused at a factor 1.63 per constant, consistent at 1.64.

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

noncomputable def lo : Fin 4 → ℝ := ![-25691 / 2000, -13141 / 1000, -18491 / 2500, 36719 / 10000]

noncomputable def hi : Fin 4 → ℝ := ![-7287 / 625, -120459 / 10000, -64191 / 10000, 5613 / 1000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-1528268 / 8131, -200, 1355935 / 6807, 200, -200, -200, 200, -200, 874479 / 8506, -200]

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

/-- No values of the species give constants within a factor 1.63 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-25703 / 2000, -13147 / 1000, -9253 / 1250, 18329 / 5000]

noncomputable def hiW : Fin 4 → ℝ := ![-29133 / 2500, -120399 / 10000, -64131 / 10000, 5619 / 1000]

/-- Values of the species exist that give constants within a factor 1.64 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 334885 / 6807, -50, -50, 50, 50, -50, -308618 / 8131, -50, 44917 / 8000], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle49

/-! ## Cycle 127: 298.15 K, pH 7.37; the ranges miss closure by a factor 3.79; refused at a factor 1.55 per constant, consistent at 1.56.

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

noncomputable def lo : Fin 3 → ℝ := ![-52701 / 5000, -111183 / 10000, 7361 / 5000]

noncomputable def hi : Fin 3 → ℝ := ![-24159 / 2500, -101867 / 10000, 1468 / 625]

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

/-- No values of the species give constants within a factor 1.55 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![-52733 / 5000, -111247 / 10000, 14659 / 10000]

noncomputable def hiW : Fin 3 → ℝ := ![-96573 / 10000, -25451 / 2500, 1472 / 625]

/-- Values of the species exist that give constants within a factor 1.56 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 50, -60667 / 1250, -50, -50, -50, 194379 / 5000], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle127

/-! ## Cycle 158: 310.15 K, pH 7.4; the ranges miss closure by a factor 2.632; refused at a factor 1.38 per constant, consistent at 1.39.

Species (rows): kegg:C00013, kegg:C00119, kegg:C00130, kegg:C00144, kegg:C00242, kegg:C00262.
Reactions (columns) and matched records:
- 0: kegg:C00119 + kegg:C00262 = kegg:C00013 + kegg:C00130  (hypoxanthine phosphoribosyltransferase)
    tecrdb:1246, 92KIM/KIN, K' = 100000, T = 311.15 K, pH = 7.4
- 1: kegg:C00119 + kegg:C00242 = kegg:C00013 + kegg:C00144  (hypoxanthine phosphoribosyltransferase)
    tecrdb:1245, 92KIM/KIN, K' = 100000, T = 311.15 K, pH = 7.4
- 2: kegg:C00144 + kegg:C00262 = kegg:C00130 + kegg:C00242  (hypoxanthine phosphoribosyltransferase)
    tecrdb:2640, 82SAL/GIA, K' = 0.38, T = 310.15 K, pH = 7.4
-/

namespace Cycle158

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![1, 1, 0; -1, -1, 0; 1, 0, 1; 0, 1, -1; 0, -1, 1; -1, 0, -1]

def loop : Fin 3 → ℝ := ![1, -1, -1]

noncomputable def lo : Fin 3 → ℝ := ![-118351 / 10000, -118351 / 10000, 1291 / 2000]

noncomputable def hi : Fin 3 → ℝ := ![-27977 / 2500, -27977 / 2500, 12897 / 10000]

noncomputable def mix : Fin 6 → ℝ :=
  ![200, -200, -200, -200, 376329 / 2000, 118006 / 625]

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

/-- No values of the species give constants within a factor 1.38 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![-59211 / 5000, -59211 / 5000, 6383 / 10000]

noncomputable def hiW : Fin 3 → ℝ := ![-111837 / 10000, -111837 / 10000, 1621 / 1250]

/-- Values of the species exist that give constants within a factor 1.39 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![143117 / 3750, -50, -50, -50, 50, 311035 / 6302], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle158

/-! ## Cycle 100: 311.15 K, pH 7.5; the ranges miss closure by a factor 2.667; refused at a factor 1.27 per constant, consistent at 1.28.

Species (rows): kegg:C00001, kegg:C00067, kegg:C00101, kegg:C00133, kegg:C00143, kegg:C00740, kegg:C02115, kegg:C03059.
Reactions (columns) and matched records:
- 0: kegg:C00101 + kegg:C02115 = kegg:C00001 + kegg:C00133 + kegg:C00143  (D-alanine 2-hydroxymethyltransferase)
    tecrdb:4295, 62WIL/SNE, K' = 3, T = 311.15 K, pH = 7.5
- 1: kegg:C00101 + kegg:C03059 = kegg:C00001 + kegg:C00143 + kegg:C00740  (D-alanine 2-hydroxymethyltransferase)
    tecrdb:3314, 62WIL/SNE, K' = 8, T = 311.15 K, pH = 7.5
- 2: kegg:C02115 = kegg:C00067 + kegg:C00133  (D-alanine 2-hydroxymethyltransferase)
    tecrdb:2519, 62WIL/SNE, K' = 0.00027, T = 311.15 K, pH = 7.5
- 3: kegg:C03059 = kegg:C00067 + kegg:C00740  (D-alanine 2-hydroxymethyltransferase)
    tecrdb:2275, 62WIL/SNE, K' = 0.00027, T = 311.15 K, pH = 7.5
-/

namespace Cycle100

def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 0, 0, 1, 1; -1, -1, 0, 0; 1, 0, 1, 0; 1, 1, 0, 0; 0, 1, 0, 1; -1, 0, -1, 0; 0, -1, 0, -1]

def loop : Fin 4 → ℝ := ![-1, 1, 1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-13377 / 10000, -4637 / 2000, 3989 / 500, 3989 / 500]

noncomputable def hi : Fin 4 → ℝ := ![-1719 / 2000, -4601 / 2500, 42281 / 5000, 42281 / 5000]

noncomputable def mix : Fin 8 → ℝ :=
  ![-915403 / 4813, 200, -200, -200, 200, -200, 53795 / 6357, 2551 / 320]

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

/-- No values of the species give constants within a factor 1.27 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-6727 / 5000, -23263 / 10000, 79703 / 10000, 79703 / 10000]

noncomputable def hiW : Fin 4 → ℝ := ![-4259 / 5000, -9163 / 5000, 84639 / 10000, 84639 / 10000]

/-- Values of the species exist that give constants within a factor 1.28 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, -50, 50, 84623 / 10000, 401939 / 10000, 79719 / 10000, -50, -50], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle100

/-! ## Cycle 51: 300.15 K, pH 6.79; the ranges miss closure by a factor 1.964; refused at a factor 1.18 per constant, consistent at 1.19.

Species (rows): kegg:C00001, kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00014, kegg:C00025, kegg:C00026, kegg:C00143, kegg:C00445.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00003 + kegg:C00025  (glutamate dehydrogenase)
    tecrdb:1777, 67ENG/DAL, K' = 4.22e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.83
    tecrdb:1778, 67ENG/DAL, K' = 5.81e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.82
    tecrdb:1779, 67ENG/DAL, K' = 6.37e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1780, 67ENG/DAL, K' = 5.62e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1782, 67ENG/DAL, K' = 7.04e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1783, 67ENG/DAL, K' = 7.13e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1784, 67ENG/DAL, K' = 6.31e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.89
    tecrdb:1786, 67ENG/DAL, K' = 8.8e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1788, 67ENG/DAL, K' = 7.51e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1795, 67ENG/DAL, K' = 1.24e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1797, 67ENG/DAL, K' = 1.52e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1799, 67ENG/DAL, K' = 1.49e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1800, 67ENG/DAL, K' = 1.51e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.9
    tecrdb:1801, 67ENG/DAL, K' = 1.12e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.79
    tecrdb:1809, 67ENG/DAL, K' = 4.14e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1811, 67ENG/DAL, K' = 5.73e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.94
    tecrdb:1812, 67ENG/DAL, K' = 6.79e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.94
- 1: kegg:C00005 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00006 + kegg:C00025  (glutamate dehydrogenase (NADP+))
    opentecr:1-567-1-2-12, 67ENG/DAL, K' = 9.03e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.91
    opentecr:1-567-1-2-13, 67ENG/DAL, K' = 8.08e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.79
    opentecr:1-567-1-2-5, 67ENG/DAL, K' = 3.67e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1321, 67ENG/DAL, K' = 5.04e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1330, 67ENG/DAL, K' = 2.09e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1331, 67ENG/DAL, K' = 2.91e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.94
    tecrdb:1336, 67ENG/DAL, K' = 5.92e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1338, 67ENG/DAL, K' = 2.59e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.9
- 2: kegg:C00004 + kegg:C00445 = kegg:C00003 + kegg:C00143  (methylenetetrahydrofolate dehydrogenase (NAD+))
    tecrdb:3902, 84RAG/LJU, K' = 2 (record written in the reverse direction), T = 298.15 K, pH = 6.7
- 3: kegg:C00006 + kegg:C00143 = kegg:C00005 + kegg:C00445  (methylenetetrahydrofolate dehydrogenase (NADP+))
    tecrdb:939, 67UYE/RAB, K' = 0.14, T = 298.15 K, pH = 6.9
-/

namespace Cycle51

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 1, 0, 1, 0; -1, 0, -1, 0; 0, -1, 0, 1; 0, 1, 0, -1; -1, -1, 0, 0; 1, 1, 0, 0; -1, -1, 0, 0; 0, 0, 1, -1; 0, 0, -1, 1]

def loop : Fin 4 → ℝ := ![1, -1, -1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-14863 / 1000, -31093 / 2000, 1319 / 2500, 3601 / 2000]

noncomputable def hi : Fin 4 → ℝ := ![-16539 / 1250, -1719 / 125, 8587 / 10000, 21317 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-200, 1976783 / 10000, -200, -200, 200, 200, -1844503 / 10000, -200, -200, 1982027 / 10000]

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

/-- No values of the species give constants within a factor 1.18 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-148713 / 10000, -38887 / 2500, 649 / 1250, 8961 / 5000]

noncomputable def hiW : Fin 4 → ℝ := ![-132229 / 10000, -34359 / 2500, 8671 / 10000, 107 / 50]

/-- Values of the species exist that give constants within a factor 1.19 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 50, -50, -50, 376802 / 7903, 50, -50, -99983 / 2719, -50, 397636 / 8037], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle51

/-! ## Cycle 11: 311.15 K, pH 7; the ranges miss closure by a factor 1.26; refused at a factor 1.07 per constant, consistent at 1.09.

Species (rows): chebi:CHEBI:45996, kegg:C00009, kegg:C00178, kegg:C00262, kegg:C00294, kegg:C00620.
Reactions (columns) and matched records:
- 0: kegg:C00178 + kegg:C00620 = chebi:CHEBI:45996 + kegg:C00009  (pyrimidine-nucleoside phosphorylase)
    opentecr:2-566-2-2-1, 91HOR/UEH, K' = 0.062 (record written in the reverse direction), T = 313.15 K, pH = 7
- 1: kegg:C00178 + kegg:C00294 = chebi:CHEBI:45996 + kegg:C00262  (purine-nucleoside phosphorylase and pyrimidine-nucleoside phosphorylase)
    opentecr:2-566-1-2-1, 91HOR/UEH, K' = 0.21, T = 313.15 K, pH = 7
- 2: kegg:C00262 + kegg:C00620 = kegg:C00009 + kegg:C00294  (purine-nucleoside phosphorylase)
    tecrdb:139, 92KIM/KIN, K' = 0.0164 (record written in the reverse direction), T = 311.15 K, pH = 7
    tecrdb:2584, 75JEN/NYG, K' = 0.0175 (record written in the reverse direction), T = 310.15 K, pH = 7.1
    tecrdb:3145, 63DEV/GOU, K' = 0.025 (record written in the reverse direction), T = 310.15 K, pH = 7
    tecrdb:713, 82SAL/JOR, K' = 0.038 (record written in the reverse direction), T = 310.15 K, pH = 7.1
-/

namespace Cycle11

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![1, 1, 0; 1, 0, 1; -1, -1, 0; 0, 1, -1; 0, -1, 1; -1, 0, -1]

def loop : Fin 3 → ℝ := ![1, -1, -1]

noncomputable def lo : Fin 3 → ℝ := ![-28483 / 10000, 14929 / 10000, -20891 / 5000]

noncomputable def hi : Fin 3 → ℝ := ![-27129 / 10000, 4071 / 2500, -1281 / 400]

noncomputable def mix : Fin 6 → ℝ :=
  ![1985163 / 10000, -200, -200, -200, 200, 979063 / 5000]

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

/-- No values of the species give constants within a factor 1.07 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 3 → ℝ := ![-28667 / 10000, 2949 / 2000, -20983 / 5000]

noncomputable def hiW : Fin 3 → ℝ := ![-5389 / 2000, 4117 / 2500, -398 / 125]

/-- Values of the species exist that give constants within a factor 1.09 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![472963 / 10000, -50, -50, -50, 229063 / 5000, 50], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle11

/-! ## Cycle 138: 298.15 K, pH 7.85; the ranges miss closure by a factor 1.163; refused at a factor 1.03 per constant, consistent at 1.04.

Species (rows): kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00048, kegg:C00160, kegg:C00207, kegg:C01845.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00048 = kegg:C00003 + kegg:C00160  (glyoxylate reductase)
    opentecr:1-535-2-1-1, 66CAR/HUL, K' = 7.6e-10 (record written in the reverse direction), T = 298.15 K, pH = 8
    tecrdb:1835, 55ZEL, K' = 1.03e-07 (record written in the reverse direction), T = 298.15 K, pH = 7.82
    tecrdb:1836, 55ZEL, K' = 2.92e-07 (record written in the reverse direction), T = 298.15 K, pH = 8
    tecrdb:1839, 55ZEL, K' = 9.29e-08 (record written in the reverse direction), T = 298.15 K, pH = 7.83
    tecrdb:1840, 55ZEL, K' = 1.2e-07 (record written in the reverse direction), T = 298.15 K, pH = 7.85
    tecrdb:3663, 68KOH/JAK2, K' = 2.4e-07 (record written in the reverse direction), T = 298.15 K, pH = 8
- 1: kegg:C00004 + kegg:C00207 = kegg:C00003 + kegg:C01845  (alcohol dehydrogenase)
    tecrdb:1966, 80COO/BLA, K' = 0.53 (record written in the reverse direction), T = 298.15 K, pH = 8
- 2: kegg:C00006 + kegg:C00160 = kegg:C00005 + kegg:C00048  (glyoxylate reductase (NADP+))
    opentecr:1-553-2-2-1, 66CAR/HUL, K' = 1.4e-10, T = 298.15 K, pH = 7.77
    opentecr:1-553-2-2-2, 66CAR/HUL, K' = 1.4e-10, T = 298.15 K, pH = 7.83
    opentecr:1-553-2-2-3, 66CAR/HUL, K' = 3.6e-10, T = 298.15 K, pH = 7.88
    opentecr:1-553-2-2-4, 66CAR/HUL, K' = 3.5e-10, T = 298.15 K, pH = 7.9
    opentecr:1-553-2-2-5, 66CAR/HUL, K' = 9e-11, T = 298.15 K, pH = 7.92
- 3: kegg:C00006 + kegg:C01845 = kegg:C00005 + kegg:C00207  (alcohol dehydrogenase)
    tecrdb:1660, 03KIN, K' = 0.292, T = 298.15 K, pH = 7.72
-/

namespace Cycle138

def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![1, 1, 0, 0; -1, -1, 0, 0; 0, 0, 1, 1; 0, 0, -1, -1; -1, 0, 1, 0; 1, 0, -1, 0; 0, -1, 0, 1; 0, 1, 0, -1]

def loop : Fin 4 → ℝ := ![-1, 1, -1, 1]

noncomputable def lo : Fin 4 → ℝ := ![-210273 / 10000, -1329 / 2000, 217153 / 10000, 6007 / 5000]

noncomputable def hi : Fin 4 → ℝ := ![-150169 / 10000, -6053 / 10000, 28951 / 1250, 6303 / 5000]

noncomputable def mix : Fin 8 → ℝ :=
  ![-200, 1629472 / 9105, 1426343 / 8000, -200, -200, 200, -200, 1597560 / 8897]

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

/-- No values of the species give constants within a factor 1.03 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-210369 / 10000, -337 / 500, 217057 / 10000, 5959 / 5000]

noncomputable def hiW : Fin 4 → ℝ := ![-150073 / 10000, -5957 / 10000, 28963 / 1250, 6351 / 5000]

/-- Values of the species exist that give constants within a factor 1.04 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 448740 / 9097, 50, -50, -50, 226343 / 8000, -50, 485363 / 9960], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle138

/-! ## Cycle 53: 300.15 K, pH 7.06; the ranges miss closure by a factor 1.085; refused at a factor 1.02 per constant, consistent at 1.03.

Species (rows): kegg:C00001, kegg:C00003, kegg:C00004, kegg:C00005, kegg:C00006, kegg:C00014, kegg:C00025, kegg:C00026, kegg:C00232, kegg:C00989.
Reactions (columns) and matched records:
- 0: kegg:C00004 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00003 + kegg:C00025  (glutamate dehydrogenase)
    tecrdb:1521, 38EUL/ADL, K' = 1.3e-09 (record written in the reverse direction), T = 298.15 K, pH = 7.01
    tecrdb:1781, 67ENG/DAL, K' = 8.64e-07 (record written in the reverse direction), T = 300.15 K, pH = 7.07
    tecrdb:1782, 67ENG/DAL, K' = 7.04e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1783, 67ENG/DAL, K' = 7.13e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1785, 67ENG/DAL, K' = 8.66e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.98
    tecrdb:1786, 67ENG/DAL, K' = 8.8e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1787, 67ENG/DAL, K' = 7.79e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.95
    tecrdb:1789, 67ENG/DAL, K' = 9.86e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.97
    tecrdb:1790, 67ENG/DAL, K' = 1.01e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.98
    tecrdb:1791, 67ENG/DAL, K' = 9.13e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.96
    tecrdb:1792, 67ENG/DAL, K' = 1.08e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.98
    tecrdb:1793, 67ENG/DAL, K' = 1.04e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.95
    tecrdb:1794, 67ENG/DAL, K' = 1.3e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.95
    tecrdb:1796, 67ENG/DAL, K' = 1.39e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.99
    tecrdb:1802, 67ENG/DAL, K' = 1.84e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.99
    tecrdb:1803, 67ENG/DAL, K' = 1.83e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.99
    tecrdb:1805, 67ENG/DAL, K' = 1.4e-06 (record written in the reverse direction), T = 298.1 K, pH = 7
    tecrdb:1806, 67ENG/DAL, K' = 1.8e-06 (record written in the reverse direction), T = 300.1 K, pH = 7
    tecrdb:1809, 67ENG/DAL, K' = 4.14e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1811, 67ENG/DAL, K' = 5.73e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.94
    tecrdb:1812, 67ENG/DAL, K' = 6.79e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.94
    tecrdb:1813, 67ENG/DAL, K' = 1.16e-06 (record written in the reverse direction), T = 300.15 K, pH = 7.06
    tecrdb:1814, 67ENG/DAL, K' = 1.05e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.97
    tecrdb:1815, 67ENG/DAL, K' = 2.78e-06 (record written in the reverse direction), T = 300.15 K, pH = 7.17
    tecrdb:685, 53OLS/ANF, K' = 1.5e-06 (record written in the reverse direction), T = 300.15 K, pH = 7
- 1: kegg:C00005 + kegg:C00014 + kegg:C00026 = kegg:C00001 + kegg:C00006 + kegg:C00025  (glutamate dehydrogenase (NAD(P)+))
    opentecr:1-567-1-2-11, 67ENG/DAL, K' = 6.34e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.95
    opentecr:1-567-1-2-12, 67ENG/DAL, K' = 9.03e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.91
    opentecr:1-567-1-2-14, 67ENG/DAL, K' = 1.16e-06 (record written in the reverse direction), T = 300.15 K, pH = 6.99
    opentecr:1-567-1-2-4, 67ENG/DAL, K' = 3.83e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.96
    opentecr:1-567-1-2-5, 67ENG/DAL, K' = 3.67e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    opentecr:1-567-1-2-6, 67ENG/DAL, K' = 4.96e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.97
    opentecr:1-567-1-2-7, 67ENG/DAL, K' = 5.22e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.96
    tecrdb:1321, 67ENG/DAL, K' = 5.04e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1325, 67ENG/DAL, K' = 1.1e-06 (record written in the reverse direction), T = 298.1 K, pH = 7
    tecrdb:1326, 67ENG/DAL, K' = 1.2e-06 (record written in the reverse direction), T = 300.1 K, pH = 7
    tecrdb:1330, 67ENG/DAL, K' = 2.09e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.93
    tecrdb:1331, 67ENG/DAL, K' = 2.91e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.94
    tecrdb:1336, 67ENG/DAL, K' = 5.92e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.92
    tecrdb:1339, 67ENG/DAL, K' = 5.55e-07 (record written in the reverse direction), T = 300.15 K, pH = 6.97
    tecrdb:687, 53OLS/ANF, K' = 9.9e-07 (record written in the reverse direction), T = 300.15 K, pH = 7
- 2: kegg:C00004 + kegg:C00232 = kegg:C00003 + kegg:C00989  (4-hydroxybutyrate dehydrogenase)
    tecrdb:173, 60NIR/JAK, K' = 3.9 (record written in the reverse direction), T = 298.15 K, pH = 7.14
- 3: kegg:C00006 + kegg:C00989 = kegg:C00005 + kegg:C00232  (succinate-semialdehyde reductase)
    tecrdb:4346, 85HEA/CHU, K' = 3.7 (record written in the reverse direction), T = 298.15 K, pH = 7
-/

namespace Cycle53

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![1, 1, 0, 0; 1, 0, 1, 0; -1, 0, -1, 0; 0, -1, 0, 1; 0, 1, 0, -1; -1, -1, 0, 0; 1, 1, 0, 0; -1, -1, 0, 0; 0, 0, -1, 1; 0, 0, 1, -1]

def loop : Fin 4 → ℝ := ![1, -1, -1, -1]

noncomputable def lo : Fin 4 → ℝ := ![-25601 / 1250, -19251 / 1250, 13411 / 10000, 2577 / 2000]

noncomputable def hi : Fin 4 → ℝ := ![-31933 / 2500, -136133 / 10000, 863 / 625, 6641 / 5000]

noncomputable def mix : Fin 10 → ℝ :=
  ![-1872273 / 10000, -200, 200, 986857 / 5000, -200, -200, 200, -200, -200, 993297 / 5000]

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

/-- No values of the species give constants within a factor 1.02 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![-25613 / 1250, -19263 / 1250, 2663 / 2000, 3197 / 2500]

noncomputable def hiW : Fin 4 → ℝ := ![-31909 / 2500, -136037 / 10000, 2781 / 2000, 6689 / 5000]

/-- Values of the species exist that give constants within a factor 1.03 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-50, 50, -50, -50, 442023 / 9331, 50, -50, -819 / 22, 15571 / 320, -50], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle53

/-! ## Cycle 88: 311.15 K, pH 5.8; the ranges miss closure by a factor 1.025; refused at a factor 1.00 per constant, consistent at 1.01.

Species (rows): kegg:C00001, kegg:C00009, kegg:C00085, kegg:C00095, kegg:C00354, kegg:C01094.
Reactions (columns) and matched records:
- 0: kegg:C00009 + kegg:C00085 = kegg:C00001 + kegg:C00354  (acid phosphatase)
    tecrdb:805, 49MEY/GRE, K' = 5.3 (record written in the reverse direction), T = 311.15 K, pH = 5.8
- 1: kegg:C00009 + kegg:C00095 = kegg:C00001 + kegg:C00085  (acid phosphatase)
    tecrdb:3993, 49MEY/GRE, K' = 260 (record written in the reverse direction), T = 311.15 K, pH = 5.8
- 2: kegg:C00009 + kegg:C00095 = kegg:C00001 + kegg:C01094  (acid phosphatase)
    tecrdb:4451, 49MEY/GRE, K' = 168 (record written in the reverse direction), T = 311.15 K, pH = 5.8
- 3: kegg:C00009 + kegg:C01094 = kegg:C00001 + kegg:C00354  (acid phosphatase)
    tecrdb:850, 49MEY/GRE, K' = 8 (record written in the reverse direction), T = 311.15 K, pH = 5.8
-/

namespace Cycle88

def stoich : Matrix (Fin 6) (Fin 4) ℝ :=
  !![1, 1, 1, 1; -1, -1, -1, -1; -1, 1, 0, 0; 0, -1, -1, 0; 1, 0, 0, 1; 0, 0, 1, -1]

def loop : Fin 4 → ℝ := ![-1, -1, 1, 1]

noncomputable def lo : Fin 4 → ℝ := ![16677 / 10000, 27803 / 5000, 51239 / 10000, 10397 / 5000]

noncomputable def hi : Fin 4 → ℝ := ![8339 / 5000, 55607 / 10000, 1281 / 250, 4159 / 2000]

noncomputable def mix : Fin 6 → ℝ :=
  ![-200, -243057 / 1250, -200, -200, -1961071 / 10000, -997879 / 5000]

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

/-- No values of the species give constants within a factor 1.00 of the ranges of the matched records. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

noncomputable def loW : Fin 4 → ℝ := ![8289 / 5000, 13877 / 2500, 51141 / 10000, 4139 / 2000]

noncomputable def hiW : Fin 4 → ℝ := ![2097 / 1250, 27853 / 5000, 51339 / 10000, 20893 / 10000]

/-- Values of the species exist that give constants within a factor 1.01 of the ranges. -/
theorem consistent : FromSpeciesValuesWithin stoich loW hiW := by
  refine ⟨![-289440 / 6239, -50, -96107 / 2000, -50, -50, -484777 / 10000], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loW, hiW, mulVec, dotProduct, Fin.sum_univ_succ]

end Cycle88

end BioCoreTest.TecrdbLoops
