module

public import BioCore.Laws.DataLoop
public import BioCore.Theory.Completeness

/-!
# Witnesses and certificates found by `tools/find_witness.py` (generated)

Do not edit by hand; change the inputs or the tool and generate again:

    python3 tools/find_witness.py tools/examples/direction_respiration.json tools/examples/values_cycle.json tools/examples/net_change.json -o BioCoreTest/WitnessExamples.lean --namespace BioCoreTest.WitnessExamples

The tool searches and is not trusted. Each verdict below is a theorem that the kernel checks from the
numbers written here. See `docs/witnesses.md`.
-/

@[expose] public section

namespace BioCoreTest.WitnessExamples

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction BioCore.Chemistry.Stoichiometry

/-! ## Respiration

Generated from `tools/examples/direction_respiration.json`. The network of `BioCoreTest/LoopLaw.lean`, written down from textbook chemistry; charges and protons are left out. The bounds are an illustration in arbitrary units, not measured values.

Species (rows): 0 succinate, 1 fumarate, 2 ubiquinone, 3 ubiquinol, 4 O2, 5 H2O.
Reactions (columns):
- 0: succinate dehydrogenase, succinate + Q = fumarate + QH2
- 1: fumarate reductase, fumarate + QH2 = succinate + Q
- 2: quinol oxidase, 2 QH2 + O2 = 2 Q + 2 H2O
-/

namespace Respiration

/-- The stoichiometric matrix (rows: species, columns: reactions). -/
noncomputable def stoich : Matrix (Fin 6) (Fin 3) ℝ :=
  !![-1, 1, 0;
     1, -1, 0;
     -1, 1, 2;
     1, -1, -2;
     0, 0, -1;
     0, 0, 2]

/-! ### Respiring: admitted

Dehydrogenase and oxidase forward, reductase inactive. -/

namespace Respiring

/-- The directions asked about: 1 forward, -1 backward, 0 inactive. -/
noncomputable def pattern : Fin 3 → ℝ := ![1, 0, 1]

/-- Chemical potentials for which every active reaction runs down its Gibbs energy. -/
noncomputable def potentials : Fin 6 → ℝ := ![1000, -1000, 499, -1000, 1000, -1000]

/-- **Admitted.** Law S allows the pattern for these potentials. -/
theorem admitted : Admissible stoich potentials pattern := by
  rw [admissible_iff]
  intro j hj
  fin_cases j
  · norm_num [stoich, potentials, pattern, mulVec, dotProduct, Fin.sum_univ_succ]
  · exact absurd (by simp [pattern]) hj
  · norm_num [stoich, potentials, pattern, mulVec, dotProduct, Fin.sum_univ_succ]

end Respiring

/-! ### BothForward: refused by a loop

False variant of `Respiring`: dehydrogenase and reductase both forward form a loop. -/

namespace BothForward

/-- The directions asked about: 1 forward, -1 backward, 0 inactive. -/
noncomputable def pattern : Fin 3 → ℝ := ![1, 1, 0]

/-- A combination of the reactions that changes no amount. -/
noncomputable def loop : Fin 3 → ℝ := ![1, 1, 0]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

theorem loop_signs : ∀ j, Real.sign (loop j) = Real.sign (pattern j) ∨ Real.sign (loop j) = 0 := by
  intro j
  fin_cases j <;> simp [loop, pattern]

/-- **Refused.** The active reactions contain a loop, so no chemical potentials allow the pattern. -/
theorem refused (μ : Fin 6 → ℝ) : ¬ Admissible stoich μ pattern :=
  not_admissible_of_loop loop_ne_zero loop_closed loop_signs μ

end BothForward

/-! ### RespiringWithin: admitted within the bounds

The respiring pattern with the potentials known within bounds. -/

namespace RespiringWithin

/-- The directions asked about: 1 forward, -1 backward, 0 inactive. -/
noncomputable def pattern : Fin 3 → ℝ := ![1, 0, 1]

/-- Lower bounds of the chemical potentials. -/
noncomputable def boxLo : Fin 6 → ℝ := ![-100, -100, 0, 9, 30, 0]

/-- Upper bounds of the chemical potentials. -/
noncomputable def boxHi : Fin 6 → ℝ := ![100, 100, 1, 10, 31, 1]

/-- Chemical potentials for which every active reaction runs down its Gibbs energy. -/
noncomputable def potentials : Fin 6 → ℝ := ![100, -100, 0, 10, 31, 0]

/-- **Admitted.** Law S allows the pattern for these potentials. -/
theorem admitted : Admissible stoich potentials pattern := by
  rw [admissible_iff]
  intro j hj
  fin_cases j
  · norm_num [stoich, potentials, pattern, mulVec, dotProduct, Fin.sum_univ_succ]
  · exact absurd (by simp [pattern]) hj
  · norm_num [stoich, potentials, pattern, mulVec, dotProduct, Fin.sum_univ_succ]

/-- **Admitted within the bounds.** -/
theorem admitted_within : ∃ μ : Fin 6 → ℝ, (∀ i, boxLo i ≤ μ i ∧ μ i ≤ boxHi i) ∧ Admissible stoich μ pattern :=
  ⟨potentials, fun i => by fin_cases i <;> norm_num [boxLo, boxHi, potentials], admitted⟩

end RespiringWithin

/-! ### ReverseOxidaseWithin: refused within the bounds

False variant of `RespiringWithin`: the oxidase run backward within the same bounds. -/

namespace ReverseOxidaseWithin

/-- The directions asked about: 1 forward, -1 backward, 0 inactive. -/
noncomputable def pattern : Fin 3 → ℝ := ![1, 0, -1]

/-- Lower bounds of the chemical potentials. -/
noncomputable def boxLo : Fin 6 → ℝ := ![-100, -100, 0, 9, 30, 0]

/-- Upper bounds of the chemical potentials. -/
noncomputable def boxHi : Fin 6 → ℝ := ![100, 100, 1, 10, 31, 1]

/-- A combination of the active reactions in their active directions. -/
noncomputable def combination : Fin 3 → ℝ := ![0, 0, -1]

/-- Weights of the upper bounds. -/
noncomputable def upper : Fin 6 → ℝ := ![0, 0, 2, 0, 0, 2]

/-- Weights of the lower bounds. -/
noncomputable def lower : Fin 6 → ℝ := ![0, 0, 0, 2, 1, 0]

/-- **Refused within the bounds.** No chemical potentials within the bounds allow the pattern. -/
theorem refused_within : ¬ ∃ μ : Fin 6 → ℝ, (∀ i, boxLo i ≤ μ i ∧ μ i ≤ boxHi i) ∧ Admissible stoich μ pattern := by
  rintro ⟨μ, hμ, hA⟩
  refine not_admissible_of_boundsCertificate (w := combination) (a := upper) (b := lower) ?_ ?_ ?_ ?_ (Or.inr ?_) hμ hA
  · intro i; fin_cases i <;> norm_num [upper]
  · intro i; fin_cases i <;> norm_num [lower]
  · intro j; fin_cases j <;> norm_num [combination, pattern]
  · funext i
    fin_cases i <;> norm_num [stoich, combination, upper, lower, Pi.add_apply, Pi.sub_apply, vecHead, vecTail, mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num [upper, lower, boxLo, boxHi, mulVec, dotProduct, Fin.sum_univ_succ]

end ReverseOxidaseWithin

end Respiration

/-! ## TecrdbCycle54

Generated from `tools/examples/values_cycle.json`. Cycle 54 of the generated `BioCoreTest/TecrdbLoops.lean` (TECRDB records 1525, 1526, 1532, 2425, 4126, 4127 at 298.15 K, pH 7.9); the bounds are those of that file, on `-ln K'`.

Species (rows): 0 kegg:C00001, 1 kegg:C00003, 2 kegg:C00004, 3 kegg:C00005, 4 kegg:C00006, 5 kegg:C00014, 6 kegg:C00025, 7 kegg:C00026, 8 kegg:C00263, 9 kegg:C00441.
Reactions (columns):
- 0: glutamate dehydrogenase, C00004 + C00014 + C00026 = C00001 + C00003 + C00025
- 1: glutamate dehydrogenase (NAD(P)+), C00005 + C00014 + C00026 = C00001 + C00006 + C00025
- 2: homoserine dehydrogenase, C00004 + C00441 = C00003 + C00263
- 3: homoserine dehydrogenase, C00006 + C00263 = C00005 + C00441
-/

namespace TecrdbCycle54

/-- The stoichiometric matrix (rows: species, columns: reactions). -/
noncomputable def stoich : Matrix (Fin 10) (Fin 4) ℝ :=
  !![1, 1, 0, 0;
     1, 0, 1, 0;
     -1, 0, -1, 0;
     0, -1, 0, 1;
     0, 1, 0, -1;
     -1, -1, 0, 0;
     1, 1, 0, 0;
     -1, -1, 0, 0;
     0, 0, 1, -1;
     0, 0, -1, 1]

/-! ### Factor547: refused by a loop

The ranges of the matched records widened by a factor 5.47 per constant (rounded outward). -/

namespace Factor547

/-- Lower bounds of the reaction values. -/
noncomputable def lo : Fin 4 → ℝ := ![-38489 / 2000, -35027 / 2500, -64323 / 10000, 11341 / 2000]

/-- Upper bounds of the reaction values. -/
noncomputable def hi : Fin 4 → ℝ := ![-73877 / 5000, -106121 / 10000, -30337 / 10000, 90691 / 10000]

/-- A combination of the reactions that changes no amount. -/
noncomputable def loop : Fin 4 → ℝ := ![1, -1, -1, -1]

theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 0
  norm_num [loop] at this

/-- A composition (added to the species values) at which every reaction of the loop runs. -/
noncomputable def mix : Fin 10 → ℝ := ![-10000, 10000, -10000, -10000, 379971 / 38, 10000, -708951 / 71, -10000, -10000, 969376 / 97]

theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j hj
  have h := hg j
  fin_cases j
  · norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢
    linarith [h.1, h.2]
  · norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢
    linarith [h.1, h.2]
  · norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢
    linarith [h.1, h.2]
  · norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢
    linarith [h.1, h.2]

/-- **Refused.** No values of the species give reaction values within the bounds: the loop would run for ever. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

end Factor547

/-! ### Factor548: consistent

False variant of `Factor547`: the same ranges widened by a factor 5.48 (rounded inward). -/

namespace Factor548

/-- Lower bounds of the reaction values. -/
noncomputable def lo : Fin 4 → ℝ := ![-192463 / 10000, -1121 / 80, -64341 / 10000, 56687 / 10000]

/-- Upper bounds of the reaction values. -/
noncomputable def hi : Fin 4 → ℝ := ![-147737 / 10000, -13263 / 1250, -30319 / 10000, 22677 / 2500]

/-- Values of the species whose differences along the reactions lie within the bounds. -/
noncomputable def speciesValues : Fin 10 → ℝ := ![-1000, 96376 / 97, -1000, -1000, 99433 / 100, 1000, -1000, -78341 / 79, -1000, 1000]

/-- **Consistent.** Some values of the species give reaction values within all the bounds. -/
theorem consistent : FromSpeciesValuesWithin stoich lo hi := by
  refine ⟨speciesValues, fun j => ?_⟩
  fin_cases j <;> norm_num [stoich, speciesValues, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ]

end Factor548

end TecrdbCycle54

/-! ## HexoseStart

Generated from `tools/examples/net_change.json`. Two steps written down from textbook chemistry for this example; protons and water are left out, so the verdicts concern the listed species only.

Species (rows): 0 glucose, 1 ATP, 2 glucose 6-phosphate, 3 ADP, 4 fructose 6-phosphate.
Reactions (columns):
- 0: hexokinase, glucose + ATP = glucose 6-phosphate + ADP
- 1: glucose-6-phosphate isomerase, glucose 6-phosphate = fructose 6-phosphate
-/

namespace HexoseStart

/-- The stoichiometric matrix (rows: species, columns: reactions). -/
noncomputable def stoich : Matrix (Fin 5) (Fin 2) ℝ :=
  !![-1, 0;
     -1, 0;
     1, -1;
     1, 0;
     0, 1]

/-! ### WithATP: produced

Glucose and ATP to fructose 6-phosphate and ADP. -/

namespace WithATP

/-- The change of amounts asked about. -/
noncomputable def change : Fin 5 → ℝ := ![-1, -1, 0, 1, 1]

/-- Extents of the listed reactions. -/
noncomputable def extents : Fin 2 → ℝ := ![1, 1]

/-- **Produced.** The listed reactions with these extents give the change. -/
theorem produced : ∃ v : Fin 2 → ℝ, stoich *ᵥ v = change := by
  refine ⟨extents, ?_⟩
  funext i
  fin_cases i <;> norm_num [stoich, extents, change, mulVec, dotProduct, Fin.sum_univ_succ]

end WithATP

/-! ### WithoutATP: forbidden by a conserved weight

False variant of `WithATP`: glucose to fructose 6-phosphate with ATP untouched. -/

namespace WithoutATP

/-- The change of amounts asked about. -/
noncomputable def change : Fin 5 → ℝ := ![-1, 0, 0, 0, 1]

/-- A weight of the species that every listed reaction conserves. -/
noncomputable def weight : Fin 5 → ℝ := ![-1, 1, 0, 0, 0]

/-- **Forbidden.** No extents of the listed reactions give the change: it changes a conserved total. -/
theorem forbidden : ¬ ∃ v : Fin 2 → ℝ, stoich *ᵥ v = change :=
  (not_exists_mulVec_eq_iff_exists_certificate stoich change).2
    ⟨weight, by
      funext j
      fin_cases j <;> norm_num [stoich, weight, vecMul, dotProduct, Fin.sum_univ_succ],
     by norm_num [weight, change, mulVec, dotProduct, Fin.sum_univ_succ]⟩

end WithoutATP

end HexoseStart

end BioCoreTest.WitnessExamples
