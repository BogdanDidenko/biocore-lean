import BioCore.Strong.Dimension
/-!
# BioCore.Strong.DimensionCheck

Axiom D on enzyme kinetics. The Michaelis-Menten rate law is the textbook equation. The two refused
units of the specificity constant are the two that occur in records fetched from the SABIO-RK
database on 2026-11-22 (16 of 884 records with a specificity constant: 10 in M s^-1, 6 in
mol^-1 s^-1), as counted in `ts_check_units_sabio.csv` of the time-scale analysis. Which of the
stored value, the unit, or the parameter label is wrong in those records was not determined.
-/
namespace BioCore.Strong.Check
open BioCore.Strong

def v : QExpr := .atom "reaction rate v" Dim.rate
def vmax : QExpr := .atom "limiting rate Vmax" Dim.rate
def s : QExpr := .atom "substrate concentration [S]" Dim.conc
def km : QExpr := .atom "Michaelis constant KM" Dim.conc
def kcat : QExpr := .atom "catalytic constant kcat" Dim.perTime

/-- The Michaelis-Menten equation, v = Vmax [S] / (KM + [S]), is admissible. -/
theorem michaelis_menten_admissible : Admissible v (.div (.mul vmax s) (.add km s)) := by decide

/-- **Refused: the same equation with KM given as a mass concentration** while [S] is molar. -/
theorem michaelis_menten_mass_km_refused :
    ¬ Admissible v (.div (.mul vmax s) (.add (.atom "KM in mg per ml" Dim.massConc) s)) := by decide

/-- The specificity constant kcat / KM has the dimension of a second-order rate constant:
volume per amount per time (M^-1 s^-1). -/
theorem specificity_constant_dim : (QExpr.div kcat km).dim = some ⟨3, 0, -1, -1⟩ := by decide

/-- **Refused: kcat / KM reported in M s^-1** (amount per volume per time). -/
theorem specificity_in_M_per_s_refused :
    ¬ Admissible (.div kcat km) (.atom "reported value in M s^-1" ⟨-3, 0, -1, 1⟩) := by decide

/-- **Refused: kcat / KM reported in mol^-1 s^-1** (the volume is missing). -/
theorem specificity_in_per_mol_per_s_refused :
    ¬ Admissible (.div kcat km) (.atom "reported value in mol^-1 s^-1" ⟨0, 0, -1, -1⟩) := by decide

/-- Accepted: kcat / KM reported in M^-1 s^-1. -/
theorem specificity_in_per_M_per_s_ok :
    Admissible (.div kcat km) (.atom "reported value in M^-1 s^-1" ⟨3, 0, -1, -1⟩) := by decide

end BioCore.Strong.Check
