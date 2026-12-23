module

public import BioCoreMaterial.Tables.Equilibrium
public import BioCore.Laws.StateFunctions

/-!
# Law S at equilibrium on measured data: the aconitate hydratase cycle

Data: `BioCoreMaterial/Tables/Equilibrium.lean`, the measured apparent equilibrium constants of the three aconitate
hydratase reactions at 298.15 K and pH 7.4 (rows of the table, columns here):

- 0: citrate ⇌ cis-aconitate + H₂O (`K' = 0.032`),
- 1: isocitrate ⇌ citrate (`K' = 14.7`),
- 2: isocitrate ⇌ cis-aconitate + H₂O (`K' = 0.47`).

Species (rows): H₂O, citrate, isocitrate, cis-aconitate. Reaction 2 is reaction 0 plus reaction 1, a cycle.
The test was pre-registered before the values were compared: the declared premise is that the true
`ln K'` of each reaction lies within the bounds of the table.

1. **Not excluded** with the primary bounds (reported value, allowance `ln 1.25` on each side): species
   values exist; the kernel checks them.
2. **Not excluded** with the rounding bounds: every value that prints to the same digits as the reported
   one (half a unit in the last printed digit: `0.0315..0.0325`, `14.65..14.75`, `0.465..0.475`). Species
   values exist; the kernel checks them. So the printed values are consistent with law S.
3. **Refused** only when the printed values are read as exact (bounds `1e-4` wide): the cycle `0 + 1 = 2`
   is the certificate, and it misses by `0.0008` in `ln K'` (`0.0007` with the outward-rounded bounds).
   That is far inside the rounding of the printed digits (half-widths `0.016`, `0.003` and `0.011` in
   `ln K'`), so this refusal shows what reading a printed value as exact does. It is not evidence that the
   values disagree, and it says nothing about the measurements.
4. False variant, refused: the primary bounds with reaction 1 shifted by `+2`.
-/

@[expose] public section

namespace BioCoreTest.Aconitase

open Matrix BioCore.Laws.StateFunctions BioCore.Tables.Equilibrium

/-- The stoichiometric matrix read from the table (species × reactions). -/
def stoichZ : Matrix (Fin 4) (Fin 3) ℤ :=
  Matrix.of fun i j => ((rows.map (·.coeffs))[j]!)[i]!

theorem stoichZ_eq : stoichZ = !![1, 0, 1; -1, 1, 0; 0, -1, -1; 1, 0, 1] := by
  ext i j
  fin_cases i <;> fin_cases j <;> rfl

/-- The same matrix over the real numbers. -/
noncomputable def stoich : Matrix (Fin 4) (Fin 3) ℝ := stoichZ.map (Int.cast : ℤ → ℝ)

theorem stoich_eq : stoich = !![1, 0, 1; -1, 1, 0; 0, -1, -1; 1, 0, 1] := by
  rw [stoich, stoichZ_eq]
  ext i j
  fin_cases i <;> fin_cases j <;> simp

/-- A bound of the table, in `ln K'` units. -/
noncomputable def bound (f : Row → Int) : Fin 3 → ℝ := fun j => ((rows.map f)[j]! : ℝ) / 10000

theorem lnKLo_eq : rows.map (·.lnKLo) = [-36652, 24647, -9782] := rfl
theorem lnKHi_eq : rows.map (·.lnKHi) = [-32188, 29110, -5318] := rfl
theorem lnKLo0_eq : rows.map (·.lnKLo0) = [-34421, 26878, -7551] := rfl
theorem lnKHi0_eq : rows.map (·.lnKHi0) = [-34420, 26879, -7550] := rfl

/-- Species values (in `ln` units, `f i = -μ'°ᵢ / (R T)` up to a common shift) within the primary bounds. -/
noncomputable def witness : Fin 4 → ℝ := ![0, 24647 / 10000, 0, -7541 / 10000]

/-- **Not excluded.** With the primary bounds, the measured constants are consistent with law S. -/
theorem primary_admissible : FromSpeciesValuesWithin stoich (bound (·.lnKLo)) (bound (·.lnKHi)) := by
  refine ⟨witness, fun j => ?_⟩
  rw [stoich_eq]
  simp only [bound, lnKLo_eq, lnKHi_eq]
  fin_cases j <;> norm_num [witness, mulVec, dotProduct, Fin.sum_univ_succ]

/-- Bounds on `ln K'` of every value that prints to the reported digits (half a unit in the last printed
digit), in `ln` units, rounded outward to `1e-4`: `ln 0.0315`, `ln 14.65`, `ln 0.465`. -/
noncomputable def roundLo : Fin 3 → ℝ := ![-34578 / 10000, 26844 / 10000, -7658 / 10000]

/-- The upper bounds: `ln 0.0325`, `ln 14.75`, `ln 0.475`, rounded outward to `1e-4`. -/
noncomputable def roundHi : Fin 3 → ℝ := ![-34265 / 10000, 26913 / 10000, -7444 / 10000]

/-- Species values within the rounding bounds. -/
noncomputable def witnessRounded : Fin 4 → ℝ := ![0, 26878 / 10000, 0, -7550 / 10000]

/-- **Not excluded.** Within the rounding of their printed digits, the reported constants are consistent
with law S. -/
theorem rounded_admissible : FromSpeciesValuesWithin stoich roundLo roundHi := by
  refine ⟨witnessRounded, fun j => ?_⟩
  rw [stoich_eq]
  fin_cases j <;> norm_num [witnessRounded, roundLo, roundHi, mulVec, dotProduct, Fin.sum_univ_succ]

/-- The certificate: reaction 0 plus reaction 1, against reaction 2. -/
def forward : Fin 3 → ℝ := ![1, 1, 0]
def backward : Fin 3 → ℝ := ![0, 0, 1]

theorem cycle : stoich *ᵥ forward = stoich *ᵥ backward := by
  rw [stoich_eq]
  funext i
  fin_cases i <;> norm_num [forward, backward, mulVec, dotProduct, Fin.sum_univ_succ]

/-- **Refused when read as exact.** The reported values, read as exact to `1e-4`, cannot all hold under
law S. Within the rounding of the printed digits they can (`rounded_admissible`). -/
theorem reported_refused :
    ¬ FromSpeciesValuesWithin stoich (bound (·.lnKLo0)) (bound (·.lnKHi0)) := by
  rw [excludedWithin_iff_cycle]
  refine ⟨forward, backward, ?_, ?_, cycle, ?_⟩
  · intro j; fin_cases j <;> norm_num [forward]
  · intro j; fin_cases j <;> norm_num [backward]
  · norm_num [forward, backward, dotProduct, Fin.sum_univ_succ, bound, lnKLo0_eq, lnKHi0_eq]

/-! ## False variants, refused -/

/-- False: "the primary bounds with reaction 1 shifted by `+2` are consistent". -/
example : ¬ FromSpeciesValuesWithin stoich (bound (·.lnKLo) + ![0, 2, 0]) (bound (·.lnKHi) + ![0, 2, 0]) := by
  rw [excludedWithin_iff_cycle]
  refine ⟨forward, backward, ?_, ?_, cycle, ?_⟩
  · intro j; fin_cases j <;> norm_num [forward]
  · intro j; fin_cases j <;> norm_num [backward]
  · norm_num [forward, backward, dotProduct, Fin.sum_univ_succ, bound, lnKLo_eq, lnKHi_eq]

/-- False: "some cycle refutes the primary bounds". -/
example : ¬ ∃ p q : Fin 3 → ℝ, 0 ≤ p ∧ 0 ≤ q ∧ stoich *ᵥ p = stoich *ᵥ q ∧
    q ⬝ᵥ bound (·.lnKHi) < p ⬝ᵥ bound (·.lnKLo) :=
  fun h => (excludedWithin_iff_cycle _ _ _).2 h primary_admissible

/-- False: "some cycle refutes the rounding bounds". -/
example : ¬ ∃ p q : Fin 3 → ℝ, 0 ≤ p ∧ 0 ≤ q ∧ stoich *ᵥ p = stoich *ᵥ q ∧ q ⬝ᵥ roundHi < p ⬝ᵥ roundLo :=
  fun h => (excludedWithin_iff_cycle _ _ _).2 h rounded_admissible

end BioCoreTest.Aconitase
