module

public import BioCore.Laws.DataLoop

/-!
# Cycles of published equilibrium constants that describe a perpetual loop (generated)

Generated from the re-curated TECRDB release (Zenodo 25105599) by the audit of December 2026; do not edit
by hand. Each namespace holds one cycle of reactions whose records were measured at matched temperature
(within 2.5 K) and pH (within 0.15). Columns of `stoich` are the reactions as the database writes them,
rows are the species in the order listed. Declared premise, ours and not the database's: the true `-ln K'`
of each reaction lies between the smallest and the largest value of its matched records, widened by a
factor `1.5` on each side (rounded outward to `1e-4`). The records print no uncertainty, and ionic
strength and pMg are mostly not recorded, so a refusal says that the records cannot all be within that
factor of the truth at one condition; it does not say which record is at fault.

In each namespace: `loop_closed` is law C (the loop changes no amount), `loop_runs` is law S (at the
composition `mix` every reaction of the loop runs down its Gibbs energy, for all constants within the
bounds), and `refused` concludes by law E that no species values give the constants within the bounds.
-/

@[expose] public section

namespace BioCoreTest.TecrdbLoops

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction

/-! ## Cycle 119: 298.15 K, pH 7.9; the printed values miss closure by a factor 1746; refused up to a tolerance factor 6.45 per constant.

Species (rows): C00001, C00003, C00004, C00005, C00006, C00014, C00025, C00026, C00263, C00441 (KEGG compound ids).
Reactions (columns) and records:
- 0: L-glutamate(aq) + NAD(aq) + H2O(l) = 2-oxoglutarate(aq) + NADH(aq) + ammonia(aq);
    tecrdb:1525, 38EUL/ADL, K' = 3.6e-08, T = 298.15 K, pH = 8.01
    tecrdb:1532, 38EUL/ADL, K' = 2.4e-08, T = 298.15 K, pH = 7.82
- 1: L-glutamate(aq) + NADP(aq) + H2O(l) = 2-oxoglutarate(aq) + NADPH(aq) + ammonia(aq);
    tecrdb:2425, 59FRI, K' = 4.5e-06, T = 298.15 K, pH = 8
- 2: L-homoserine(aq) + NAD(aq) = L-aspartate 4-semialdehyde(aq) + NADH(aq);
    tecrdb:4126, 55BLA/WRI3, K' = 0.0088, T = 298.15 K, pH = 7.9
- 3: L-homoserine(aq) + NADP(aq) = L-aspartate 4-semialdehyde(aq) + NADPH(aq);
    tecrdb:4127, 55BLA/WRI3, K' = 0.00063, T = 298.15 K, pH = 7.9
-/

namespace Cycle119

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![-1, -1, 0, 0; -1, 0, -1, 0; 1, 0, 1, 0; 0, 1, 0, 1; 0, -1, 0, -1; 1, 1, 0, 0; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, -1, -1; 0, 0, 1, 1]

def loop : Fin 4 → ℝ := ![-1, 1, 1, -1]

noncomputable def lo : Fin 4 → ℝ := ![83671 / 5000, 119059 / 10000, 1731 / 400, 69643 / 10000]

noncomputable def hi : Fin 4 → ℝ := ![179507 / 10000, 127169 / 10000, 10277 / 2000, 77753 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![1702 / 625, 10951 / 5000, -10951 / 5000, -2053 / 1250, 2053 / 1250, -1702 / 625, 1702 / 625, -1702 / 625, 5547 / 5000, -5547 / 5000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle119

/-! ## Cycle 113: 298.15 K, pH 7.88; the printed values miss closure by a factor 263.9; refused up to a tolerance factor 4.0 per constant.

Species (rows): C00001, C00003, C00004, C00005, C00006, C00014, C00025, C00026, C00048, C00160 (KEGG compound ids).
Reactions (columns) and records:
- 0: L-glutamate(aq) + NAD(aq) + H2O(l) = 2-oxoglutarate(aq) + NADH(aq) + ammonia(aq);
    tecrdb:1525, 38EUL/ADL, K' = 3.6e-08, T = 298.15 K, pH = 8.01
    tecrdb:1532, 38EUL/ADL, K' = 2.4e-08, T = 298.15 K, pH = 7.82
- 1: L-glutamate(aq) + NADP(aq) + H2O(l) = 2-oxoglutarate(aq) + NADPH(aq) + ammonia(aq);
    tecrdb:2425, 59FRI, K' = 4.5e-06, T = 298.15 K, pH = 8
- 2: glycolate(aq) + NAD(aq) = glyoxylate(aq) + NADH(aq);
    opentecr:1-535-2-1-1, 66CAR/HUL, K' = 7.6e-10, T = 298.15 K, pH = 8
    tecrdb:1835, 55ZEL, K' = 1.03e-07, T = 298.15 K, pH = 7.82
    tecrdb:1836, 55ZEL, K' = 2.92e-07, T = 298.15 K, pH = 8
    tecrdb:1839, 55ZEL, K' = 9.29e-08, T = 298.15 K, pH = 7.83
    tecrdb:1840, 55ZEL, K' = 1.2e-07, T = 298.15 K, pH = 7.85
    tecrdb:3663, 68KOH/JAK2, K' = 2.4e-07, T = 298.15 K, pH = 8
- 3: glycolate(aq) + NADP(aq) = glyoxylate(aq) + NADPH(aq);
    opentecr:1-553-2-2-1, 66CAR/HUL, K' = 1.4e-10, T = 298.15 K, pH = 7.77
    opentecr:1-553-2-2-2, 66CAR/HUL, K' = 1.4e-10, T = 298.15 K, pH = 7.83
    opentecr:1-553-2-2-3, 66CAR/HUL, K' = 3.6e-10, T = 298.15 K, pH = 7.88
    opentecr:1-553-2-2-4, 66CAR/HUL, K' = 3.5e-10, T = 298.15 K, pH = 7.9
    opentecr:1-553-2-2-5, 66CAR/HUL, K' = 9e-11, T = 298.15 K, pH = 7.92
-/

namespace Cycle113

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![-1, -1, 0, 0; -1, 0, -1, 0; 1, 0, 1, 0; 0, 1, 0, 1; 0, -1, 0, -1; 1, 1, 0, 0; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, 1, 1; 0, 0, -1, -1]

def loop : Fin 4 → ℝ := ![-1, 1, 1, -1]

noncomputable def lo : Fin 4 → ℝ := ![83671 / 5000, 119059 / 10000, 14641 / 1000, 106697 / 5000]

noncomputable def hi : Fin 4 → ℝ := ![179507 / 10000, 127169 / 10000, 13377 / 625, 235367 / 10000]

noncomputable def mix : Fin 10 → ℝ :=
  ![1629 / 1000, 923 / 200, -923 / 200, -35947 / 10000, 35947 / 10000, -1629 / 1000, 1629 / 1000, -1629 / 1000, -4113 / 625, 4113 / 625]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle113

/-! ## Cycle 12: 303.15 K, pH 7.5; the printed values miss closure by a factor 208; refused up to a tolerance factor 5.9 per constant.

Species (rows): C00001, C00002, C00009, C00013, C00059, C00224 (KEGG compound ids).
Reactions (columns) and records:
- 0: ATP(aq) + sulfate(aq) + H2O(l) = 2 orthophosphate(aq) + adenosine 5'-phosphosulfate(aq);
    tecrdb:2580, 58WIL/BAN, K' = 6e-07, T = 303.15 K, pH = 7.5
    tecrdb:3811, 58WIL/BAN, K' = 6e-07, T = 303.15 K, pH = 7.5
- 1: pyrophosphate(aq) + H2O(l) = 2 orthophosphate(aq);
    tecrdb:3095, 74FLO/FLE, K' = 3120, T = 303 K, pH = 7.4
- 2: ATP(aq) + sulfate(aq) = adenosine 5'-phosphosulfate(aq) + pyrophosphate(aq);
    opentecr:2-601-1-4-1, 58WIL/BAN, K' = 4e-08, T = 303.15 K, pH = 7.5
-/

namespace Cycle12

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![-1, -1, 0; -1, 0, -1; 2, 2, 0; 0, -1, 1; -1, 0, -1; 1, 0, 1]

def loop : Fin 3 → ℝ := ![-1, 1, 1]

noncomputable def lo : Fin 3 → ℝ := ![17401 / 1250, -84511 / 10000, 166289 / 10000]

noncomputable def hi : Fin 3 → ℝ := ![147319 / 10000, -76401 / 10000, 174399 / 10000]

noncomputable def mix : Fin 6 → ℝ :=
  ![-1359 / 5000, 23177 / 5000, 5437 / 10000, -49073 / 10000, 23177 / 5000, -23177 / 5000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle12

/-! ## Cycle 16: 298.15 K, pH 8.0; the printed values miss closure by a factor 27.92; refused up to a tolerance factor 3.0 per constant.

Species (rows): C00001, C00003, C00004, C00014, C00022, C00025, C00026, C00041 (KEGG compound ids).
Reactions (columns) and records:
- 0: L-alanine(aq) + NAD(aq) + H2O(l) = pyruvate(aq) + NADH(aq) + ammonia(aq);
    tecrdb:2399, 81GRI/CLE, K' = 4.3e-06, T = 298.15 K, pH = 7.9
    tecrdb:489, 60PIE/WIA, K' = 6.01e-06, T = 298.15 K, pH = 7.97
    tecrdb:490, 60PIE/WIA, K' = 7.68e-06, T = 298.15 K, pH = 7.98
- 1: L-glutamate(aq) + NAD(aq) + H2O(l) = 2-oxoglutarate(aq) + NADH(aq) + ammonia(aq);
    tecrdb:1525, 38EUL/ADL, K' = 3.6e-08, T = 298.15 K, pH = 8.01
    tecrdb:1526, 38EUL/ADL, K' = 7e-08, T = 298.15 K, pH = 8.05
- 2: L-alanine(aq) + 2-oxoglutarate(aq) = pyruvate(aq) + L-glutamate(aq);
    tecrdb:505, 65BUL/HAN, K' = 2.2, T = 298.15 K, pH = 8
-/

namespace Cycle16

def stoich : Matrix (Fin 8) (Fin 3) ℝ :=
  !![-1, -1, 0; -1, -1, 0; 1, 1, 0; 1, 1, 0; 1, 0, 1; 0, -1, 1; 0, 1, -1; -1, 0, -1]

def loop : Fin 3 → ℝ := ![1, -1, -1]

noncomputable def lo : Fin 3 → ℝ := ![56857 / 5000, 160693 / 10000, -597 / 500]

noncomputable def hi : Fin 3 → ℝ := ![15953 / 1250, 175453 / 10000, -3829 / 10000]

noncomputable def mix : Fin 8 → ℝ :=
  ![1802 / 625, 1802 / 625, -1802 / 625, -1802 / 625, -967 / 1000, 9581 / 5000, -9581 / 5000, 967 / 1000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle16

/-! ## Cycle 114: 313.15 K, pH 7.0; the printed values miss closure by a factor 22.97; refused up to a tolerance factor 2.15 per constant.

Species (rows): C00001, C00003, C00004, C00005, C00006, C00014, C00025, C00026, C00051, C00127 (KEGG compound ids).
Reactions (columns) and records:
- 0: L-glutamate(aq) + NAD(aq) + H2O(l) = 2-oxoglutarate(aq) + NADH(aq) + ammonia(aq);
    tecrdb:1810, 67ENG/DAL, K' = 5.3e-06, T = 311.1 K, pH = 7
- 1: L-glutamate(aq) + NADP(aq) + H2O(l) = 2-oxoglutarate(aq) + NADPH(aq) + ammonia(aq);
    tecrdb:1329, 67ENG/DAL, K' = 3.6e-06, T = 311.1 K, pH = 7
- 2: 2 reduced glutathione(aq) + NAD(aq) =  oxidized glutathione(aq) + NADH(aq);
    tecrdb:58, 64ROS/RAP, K' = 0.001, T = 313.15 K, pH = 7
- 3: 2 reduced glutathione(aq) + NADP(aq) =  oxidized glutathione(aq) + NADPH(aq);
    tecrdb:3481, 68VEE, K' = 0.0156, T = 311.15 K, pH = 6.9
-/

namespace Cycle114

def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![-1, -1, 0, 0; -1, 0, -1, 0; 1, 0, 1, 0; 0, 1, 0, 1; 0, -1, 0, -1; 1, 1, 0, 0; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, -2, -2; 0, 0, 1, 1]

def loop : Fin 4 → ℝ := ![1, -1, -1, 1]

noncomputable def lo : Fin 4 → ℝ := ![117423 / 10000, 121291 / 10000, 32511 / 5000, 751 / 200]

noncomputable def hi : Fin 4 → ℝ := ![125533 / 10000, 129401 / 10000, 73133 / 10000, 2283 / 500]

noncomputable def mix : Fin 10 → ℝ :=
  ![189 / 80, 8703 / 5000, -8703 / 5000, -2301 / 2000, 2301 / 2000, -189 / 80, 189 / 80, -189 / 80, 2643 / 2500, -2643 / 5000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle114

/-! ## Cycle 199: 298.15 K, pH 7.9; the printed values miss closure by a factor 14.52; refused up to a tolerance factor 1.95 per constant.

Species (rows): C00003, C00004, C00005, C00006, C00207, C00263, C00441, C01845 (KEGG compound ids).
Reactions (columns) and records:
- 0: 2-propanol(aq) + NAD(aq) = acetone(aq) + NADH(aq);
    tecrdb:1966, 80COO/BLA, K' = 0.53, T = 298.15 K, pH = 8
- 1: L-homoserine(aq) + NAD(aq) = L-aspartate 4-semialdehyde(aq) + NADH(aq);
    tecrdb:4126, 55BLA/WRI3, K' = 0.0088, T = 298.15 K, pH = 7.9
- 2: 2-propanol(aq) + NADP(ox)(aq) = acetone(aq) + NADP(red)(aq);
    tecrdb:1674, 03KIN, K' = 0.551, T = 298.15 K, pH = 8.02
- 3: L-homoserine(aq) + NADP(aq) = L-aspartate 4-semialdehyde(aq) + NADPH(aq);
    tecrdb:4127, 55BLA/WRI3, K' = 0.00063, T = 298.15 K, pH = 7.9
-/

namespace Cycle199

def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![-1, -1, 0, 0; 1, 1, 0, 0; 0, 0, 1, 1; 0, 0, -1, -1; 1, 0, 1, 0; 0, -1, 0, -1; 0, 1, 0, 1; -1, 0, -1, 0]

def loop : Fin 4 → ℝ := ![-1, 1, 1, -1]

noncomputable def lo : Fin 4 → ℝ := ![1147 / 5000, 1731 / 400, 381 / 2000, 69643 / 10000]

noncomputable def hi : Fin 4 → ℝ := ![2601 / 2500, 10277 / 2000, 2003 / 2000, 77753 / 10000]

noncomputable def mix : Fin 8 → ℝ :=
  ![2543 / 5000, -2543 / 5000, -11581 / 10000, 11581 / 10000, 657 / 1250, 21923 / 10000, -21923 / 10000, -657 / 1250]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle199

/-! ## Cycle 26: 310.15 K, pH 7.7; the printed values miss closure by a factor 13.77; refused up to a tolerance factor 2.35 per constant.

Species (rows): C00001, C00009, C00013, C00065, C01005 (KEGG compound ids).
Reactions (columns) and records:
- 0: L-O-phosphoserine(aq) + H2O(l) = L-serine(aq) + orthophosphate(aq);
    tecrdb:3151, 82GUY/THA, K' = 46.8, T = 311.15 K, pH = 7.73
    tecrdb:3177, 82GUY/THA, K' = 45, T = 311.15 K, pH = 7.66
    tecrdb:3681, 89ROM/DEM, K' = 45, T = 308.15 K, pH = 7.8
    tecrdb:3682, 89ROM/DEM, K' = 47, T = 308.15 K, pH = 7.8
    tecrdb:3683, 89ROM/DEM, K' = 45, T = 308.15 K, pH = 7.8
    tecrdb:3691, 89ROM/DEM, K' = 490, T = 308.2 K, pH = 7.8
    tecrdb:3697, 89ROM/DEM, K' = 530, T = 311 K, pH = 7.8
    tecrdb:3698, 89ROM/DEM, K' = 49, T = 308.15 K, pH = 7.8
    tecrdb:3699, 89ROM/DEM, K' = 550, T = 308.2 K, pH = 7.8
    tecrdb:3704, 89ROM/DEM, K' = 440, T = 311 K, pH = 7.8
    tecrdb:3709, 89ROM/DEM, K' = 45, T = 308.15 K, pH = 7.8
- 1: pyrophosphate(aq) + H2O(l) = 2 orthophosphate(aq);
    opentecr:3-1087-2-1-121, 84DEM, K' = 310, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-157, 84DEM, K' = 310, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-22, 84DEM, K' = 370, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-42, 84DEM, K' = 1500, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-44, 84DEM, K' = 370, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-45, 84DEM, K' = 180, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-57, 84DEM, K' = 3000, T = 308.15 K, pH = 7.8
    opentecr:3-1087-2-1-83, 84DEM, K' = 370, T = 308.15 K, pH = 7.8
    tecrdb:2553, 82DEM, K' = 235, T = 308.15 K, pH = 7.8
    tecrdb:2556, 82DEM, K' = 572, T = 308.15 K, pH = 7.8
    tecrdb:3398, 84DEM, K' = 1500, T = 308.15 K, pH = 7.8
    tecrdb:3399, 84DEM, K' = 650, T = 308.15 K, pH = 7.8
    tecrdb:3400, 84DEM, K' = 370, T = 308.15 K, pH = 7.8
    tecrdb:3401, 84DEM, K' = 180, T = 308.15 K, pH = 7.8
    tecrdb:3402, 84DEM, K' = 74, T = 308.15 K, pH = 7.8
    tecrdb:3405, 84DEM, K' = 370, T = 308.15 K, pH = 7.8
    tecrdb:3406, 84DEM, K' = 500, T = 308.15 K, pH = 7.8
    tecrdb:3407, 84DEM, K' = 3000, T = 308.15 K, pH = 7.8
    tecrdb:3408, 84DEM, K' = 61, T = 308.15 K, pH = 7.8
    tecrdb:3410, 84DEM, K' = 430, T = 308.15 K, pH = 7.8
    tecrdb:3411, 84DEM, K' = 310, T = 308.15 K, pH = 7.8
    tecrdb:3412, 84DEM, K' = 450, T = 308.15 K, pH = 7.8
    tecrdb:3413, 84DEM, K' = 400, T = 308.15 K, pH = 7.8
    tecrdb:3415, 84DEM, K' = 180, T = 308.15 K, pH = 7.82
    tecrdb:3423, 84DEM, K' = 440, T = 308.15 K, pH = 7.8
    tecrdb:3424, 84DEM, K' = 180, T = 308.15 K, pH = 7.8
    tecrdb:3425, 84DEM, K' = 110, T = 308.15 K, pH = 7.8
    tecrdb:3426, 84DEM, K' = 74, T = 308.15 K, pH = 7.8
    tecrdb:3431, 84DEM, K' = 230, T = 308.15 K, pH = 7.8
    tecrdb:3437, 84DEM, K' = 160, T = 308.15 K, pH = 7.8
    tecrdb:3441, 84DEM, K' = 270, T = 308.15 K, pH = 7.8
    tecrdb:3442, 84DEM, K' = 970, T = 308.15 K, pH = 7.8
    tecrdb:3443, 84DEM, K' = 71, T = 308.15 K, pH = 7.8
    tecrdb:3444, 84DEM, K' = 72, T = 308.15 K, pH = 7.8
    tecrdb:3445, 84DEM, K' = 170, T = 308.15 K, pH = 7.8
    tecrdb:3446, 84DEM, K' = 110, T = 308.15 K, pH = 7.8
    tecrdb:3447, 84DEM, K' = 97, T = 308.15 K, pH = 7.8
    tecrdb:3448, 84DEM, K' = 82, T = 308.15 K, pH = 7.8
    tecrdb:3449, 84DEM, K' = 372, T = 308.15 K, pH = 7.8
    tecrdb:3452, 84DEM, K' = 82, T = 308.15 K, pH = 7.8
    tecrdb:3454, 84DEM, K' = 170, T = 308.15 K, pH = 7.8
    tecrdb:3458, 84DEM, K' = 1000, T = 308.15 K, pH = 7.8
    tecrdb:3461, 84DEM, K' = 130, T = 308.15 K, pH = 7.8
    tecrdb:3462, 84DEM, K' = 350, T = 308.15 K, pH = 7.8
    tecrdb:3463, 84DEM, K' = 72, T = 308.15 K, pH = 7.8
    tecrdb:3466, 84DEM, K' = 110, T = 308.15 K, pH = 7.8
    tecrdb:3468, 84DEM, K' = 660, T = 308.15 K, pH = 7.8
    tecrdb:3470, 84DEM, K' = 540, T = 308.15 K, pH = 7.8
    tecrdb:3471, 84DEM, K' = 900, T = 308.15 K, pH = 7.8
    tecrdb:3474, 84DEM, K' = 400, T = 308.15 K, pH = 7.8
    tecrdb:3475, 84DEM, K' = 530, T = 308.15 K, pH = 7.8
    tecrdb:3949, 89ROM/DEM, K' = 1400, T = 308.15 K, pH = 7.8
    tecrdb:3950, 89ROM/DEM, K' = 330, T = 308.15 K, pH = 7.8
    tecrdb:3951, 89ROM/DEM, K' = 83, T = 308.15 K, pH = 7.8
    tecrdb:3952, 89ROM/DEM, K' = 112, T = 308.15 K, pH = 7.8
    tecrdb:3960, 89ROM/DEM, K' = 590, T = 308.15 K, pH = 7.8
    tecrdb:3963, 89ROM/DEM, K' = 1600, T = 308.15 K, pH = 7.8
    tecrdb:3968, 89ROM/DEM, K' = 313, T = 308.15 K, pH = 7.8
    tecrdb:3970, 89ROM/DEM, K' = 357, T = 308.15 K, pH = 7.8
    tecrdb:3978, 89ROM/DEM, K' = 184, T = 308.15 K, pH = 7.8
    tecrdb:3979, 89ROM/DEM, K' = 100, T = 308.15 K, pH = 7.8
- 2: pyrophosphate(aq) + L-serine(aq) = orthophosphate(aq) + O-phospho-L-serine(aq);
    tecrdb:68, 72CAG/FRI, K' = 918, T = 310.15 K, pH = 7.7
    tecrdb:70, 72CAG/FRI, K' = 991, T = 310.15 K, pH = 7.7
-/

namespace Cycle26

def stoich : Matrix (Fin 5) (Fin 3) ℝ :=
  !![-1, -1, 0; 1, 2, 1; 0, -1, -1; 1, 0, -1; -1, 0, 1]

def loop : Fin 3 → ℝ := ![1, -1, 1]

noncomputable def lo : Fin 3 → ℝ := ![-33577 / 5000, -84119 / 10000, -36521 / 5000]

noncomputable def hi : Fin 3 → ℝ := ![-34011 / 10000, -18527 / 5000, -64167 / 10000]

noncomputable def mix : Fin 5 → ℝ :=
  ![-2357 / 2000, 14801 / 5000, -2227 / 1250, -6031 / 10000, 6031 / 10000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle26

/-! ## Cycle 198: 298.15 K, pH 7.0; the printed values miss closure by a factor 13.34; refused up to a tolerance factor 1.9 per constant.

Species (rows): C00003, C00004, C00005, C00006, C00207, C00232, C00989, C01845 (KEGG compound ids).
Reactions (columns) and records:
- 0: 2-propanol(aq) + NAD(aq) = acetone(aq) + NADH(aq);
    tecrdb:1483, 52BUR, K' = 0.073, T = 298.15 K, pH = 7
    tecrdb:4371, 53BUR/WIL, K' = 0.0758, T = 298.15 K, pH = 7.03
- 1: 4-hydroxybutanoate(aq) + NAD(aq) = 4-oxobutanoate(aq) + NADH(aq);
    tecrdb:173, 60NIR/JAK, K' = 3.9, T = 298.15 K, pH = 7.14
- 2: 2-propanol(aq) + NADP(ox)(aq) = acetone(aq) + NADP(red)(aq);
    tecrdb:1666, 03KIN, K' = 0.0701, T = 298.15 K, pH = 7.11
- 3: 4-oxobutanoate(aq) + NADP(red)(aq) = 4-hydroxybutanoate(aq) + NADP(ox)(aq);
    tecrdb:4346, 85HEA/CHU, K' = 3.7, T = 298.15 K, pH = 7
-/

namespace Cycle198

def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![-1, -1, 0, 0; 1, 1, 0, 0; 0, 0, 1, -1; 0, 0, -1, 1; 1, 0, 1, 0; 0, 1, 0, -1; 0, -1, 0, 1; -1, 0, -1, 0]

def loop : Fin 4 → ℝ := ![-1, 1, 1, 1]

noncomputable def lo : Fin 4 → ℝ := ![21741 / 10000, -3533 / 2000, 22523 / 10000, -8569 / 5000]

noncomputable def hi : Fin 4 → ℝ := ![7557 / 2500, -1911 / 2000, 30633 / 10000, -2257 / 2500]

noncomputable def mix : Fin 8 → ℝ :=
  ![-97 / 5000, 97 / 5000, -267 / 400, 267 / 400, -9853 / 10000, 843 / 2500, -843 / 2500, 9853 / 10000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle198

/-! ## Cycle 64: 297.15 K, pH 7.8; the printed values miss closure by a factor 6.575; refused up to a tolerance factor 1.85 per constant.

Species (rows): C00003, C00004, C00022, C00036, C00149, C00186 (KEGG compound ids).
Reactions (columns) and records:
- 0: (S)-lactate(aq) + NAD(aq) = pyruvate(aq) + NADH(aq);
    tecrdb:3520, 37EUL/ADL3, K' = 3.1e-05, T = 298.15 K, pH = 7.9
- 1: (S)-malate(aq) + NAD(aq) = oxaloacetate(aq) + NADH(aq);
    tecrdb:1391, 66BER/MOE, K' = 6.19e-05, T = 298.15 K, pH = 7.76
    tecrdb:1395, 66BER/MOE, K' = 7.67e-05, T = 298.15 K, pH = 7.87
    tecrdb:1397, 66BER/MOE, K' = 4.74e-05, T = 298.15 K, pH = 7.68
    tecrdb:2284, 37EUL/ADL, K' = 0.00011, T = 298.15 K, pH = 7.85
    tecrdb:2288, 37EUL/ADL, K' = 5e-05, T = 298.15 K, pH = 7.71
    tecrdb:2762, 52STE/OCH, K' = 6.94e-05, T = 295.15 K, pH = 7.75
- 2: (S)-lactate(aq) + oxaloacetate(aq) = (S)-malate(aq) + pyruvate(aq);
    tecrdb:2011, 69DOL, K' = 4.3, T = 297.15 K, pH = 7.8
-/

namespace Cycle64

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![-1, -1, 0; 1, 1, 0; 1, 0, 1; 0, 1, -1; 0, -1, 1; -1, 0, -1]

def loop : Fin 3 → ℝ := ![-1, 1, 1]

noncomputable def lo : Fin 3 → ℝ := ![1247 / 125, 17419 / 2000, -18641 / 10000]

noncomputable def hi : Fin 3 → ℝ := ![10787 / 1000, 12953 / 1250, -10531 / 10000]

noncomputable def mix : Fin 6 → ℝ :=
  ![33897 / 10000, -33897 / 10000, -1859 / 1250, -9513 / 5000, 9513 / 5000, 1859 / 1250]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle64

/-! ## Cycle 54: 298.15 K, pH 7.0; the printed values miss closure by a factor 5.916; refused up to a tolerance factor 1.8 per constant.

Species (rows): C00003, C00004, C00005, C00006, C00232, C00989 (KEGG compound ids).
Reactions (columns) and records:
- 0: NAD(aq) + NADPH(aq) = NADH(aq) + NADP(aq);
    tecrdb:770, 77VEE/KRU, K' = 0.41, T = 298.15 K, pH = 6.99
- 1: 4-hydroxybutanoate(aq) + NAD(aq) = 4-oxobutanoate(aq) + NADH(aq);
    tecrdb:173, 60NIR/JAK, K' = 3.9, T = 298.15 K, pH = 7.14
- 2: 4-oxobutanoate(aq) + NADP(red)(aq) = 4-hydroxybutanoate(aq) + NADP(ox)(aq);
    tecrdb:4346, 85HEA/CHU, K' = 3.7, T = 298.15 K, pH = 7
-/

namespace Cycle54

def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![1, -1, 0; -1, 1, 0; 1, 0, -1; -1, 0, 1; 0, 1, -1; 0, -1, 1]

def loop : Fin 3 → ℝ := ![1, 1, 1]

noncomputable def lo : Fin 3 → ℝ := ![4861 / 10000, -3533 / 2000, -8569 / 5000]

noncomputable def hi : Fin 3 → ℝ := ![12971 / 10000, -1911 / 2000, -2257 / 2500]

noncomputable def mix : Fin 6 → ℝ :=
  ![-1877 / 5000, 1877 / 5000, -1833 / 5000, 1833 / 5000, 11 / 1250, -11 / 1250]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle54

/-! ## Cycle 66: 298.15 K, pH 7.4; the printed values miss closure by a factor 3.79; refused up to a tolerance factor 1.55 per constant.

Species (rows): C00003, C00004, C00025, C00026, C00036, C00049, C00149 (KEGG compound ids).
Reactions (columns) and records:
- 0: L-glutamate(aq) + (S)-malate(aq) + NAD(aq) = L-aspartate(aq) + 2-oxoglutarate(aq) + NADH(aq);
    tecrdb:294, 80PET/AMI, K' = 4.1e-05, T = 298.15 K, pH = 7.4
- 1: (S)-malate(aq) + NAD(aq) = oxaloacetate(aq) + NADH(aq);
    tecrdb:1396, 66BER/MOE, K' = 3.49e-05, T = 298.15 K, pH = 7.54
    tecrdb:1398, 66BER/MOE, K' = 2.43e-05, T = 298.15 K, pH = 7.37
    tecrdb:1476, 53BUR/WIL, K' = 2.75e-05, T = 298.15 K, pH = 7.55
    tecrdb:2282, 37EUL/ADL, K' = 2.3e-05, T = 298.15 K, pH = 7.46
    tecrdb:2283, 37EUL/ADL, K' = 3.5e-05, T = 298.15 K, pH = 7.54
- 2: L-aspartate(aq) + 2-oxoglutarate(aq) = oxaloacetate(aq) + L-glutamate(aq);
    tecrdb:2036, 53KRE2, K' = 0.148, T = 298.15 K, pH = 7.4
-/

namespace Cycle66

def stoich : Matrix (Fin 7) (Fin 3) ℝ :=
  !![-1, -1, 0; 1, 1, 0; -1, 0, 1; 1, 0, -1; 0, 1, 1; 1, 0, -1; -1, -1, 0]

def loop : Fin 3 → ℝ := ![-1, 1, -1]

noncomputable def lo : Fin 3 → ℝ := ![24241 / 2500, 49273 / 5000, 301 / 200]

noncomputable def hi : Fin 3 → ℝ := ![4203 / 400, 22171 / 2000, 23161 / 10000]

noncomputable def mix : Fin 7 → ℝ :=
  ![28687 / 10000, -28687 / 10000, 1753 / 5000, -1753 / 5000, -25181 / 10000, -1753 / 5000, 28687 / 10000]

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

/-- Refused by laws C, S and E together. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Cycle66

end BioCoreTest.TecrdbLoops
