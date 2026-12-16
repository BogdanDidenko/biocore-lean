module

public import BioCore.Laws.StateFunctions

/-!
# Law E and the Wegscheider conditions on a small cycle

Illustration: three reactions among three species `A`, `B`, `C` (rows): `A → B`, `B → C`, `A → C`
(columns). The third reaction is the sum of the first two, so `w = (1, 1, -1)` is a cycle. The values are
illustrations, not measurements. Real data are added with their source in a separate test.

1. Admissible: `ΔH = (-10, -5, -15)`; enthalpies of formation `(0, -10, -15)` are a witness.
2. Refused for every assignment of enthalpies of formation: `ΔH = (-10, -5, -14)`; the cycle `(1, 1, -1)`
   sums it to `-1`.
-/

@[expose] public section

namespace BioCoreTest.StateFunctions

open Matrix BioCore.Laws.StateFunctions

/-- Rows: `A`, `B`, `C`. Columns: `A → B`, `B → C`, `A → C`. -/
def cycleS : Matrix (Fin 3) (Fin 3) ℝ :=
  !![-1, 0, -1;
      1, -1, 0;
      0, 1, 1]

theorem cycle_admissible : EnthalpyAdmissible cycleS ![-10, -5, -15] := by
  rw [enthalpyAdmissible_iff_fromSpeciesValues]
  refine ⟨![0, -10, -15], ?_⟩
  funext j
  fin_cases j <;> norm_num [cycleS, mulVec, dotProduct, Fin.sum_univ_succ]

theorem broken_cycle_refused : ¬ EnthalpyAdmissible cycleS ![-10, -5, -14] := by
  rw [enthalpy_excluded_iff_cycle]
  refine ⟨![1, 1, -1], ?_, ?_⟩
  · funext i
    fin_cases i <;> simp [cycleS, mulVec, dotProduct, Fin.sum_univ_succ]
  · simp [dotProduct, Fin.sum_univ_succ]
    norm_num

/-! ## False variants, refused -/

/-- False: "the broken values are admissible". -/
example : ¬ EnthalpyAdmissible cycleS ![-10, -5, -14] := broken_cycle_refused

/-- False: "the consistent values contain a cycle with a nonzero total". -/
example : ¬ ∃ w : Fin 3 → ℝ, cycleS *ᵥ w = 0 ∧ w ⬝ᵥ ![-10, -5, -15] ≠ 0 :=
  fun h => (enthalpy_excluded_iff_cycle _ _).2 h cycle_admissible

end BioCoreTest.StateFunctions
