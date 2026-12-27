module

public import BioCore.Laws.DataLoop

/-!
# Laws C, S and E together on a database: a cycle of four published equilibrium constants

Data: the NIST collection of apparent equilibrium constants of enzyme-catalysed reactions (TECRDB), in
the re-curated release (Zenodo 25105599). Four records at 298.15 K, pH 7.9 to 8.02:

- 0: 2-propanol + NAD ⇌ acetone + NADH, `K' = 0.53` (80COO/BLA, pH 8.0),
- 1: L-homoserine + NAD ⇌ L-aspartate 4-semialdehyde + NADH, `K' = 0.0088` (55BLA/WRI3, pH 7.9),
- 2: 2-propanol + NADP ⇌ acetone + NADPH, `K' = 0.551` (03KIN, pH 8.02),
- 3: L-homoserine + NADP ⇌ L-aspartate 4-semialdehyde + NADPH, `K' = 0.00063` (55BLA/WRI3, pH 7.9).

Species (rows): 2-propanol, acetone, homoserine, aspartate semialdehyde, NAD, NADH, NADP, NADPH.
Reactions `1 + 2` and `0 + 3` have the same net change, so law E requires `K'₁ K'₂ = K'₀ K'₃`. The printed
values give `K'₁ K'₂ / (K'₀ K'₃) = 14.5`.

No tolerance is chosen. Four constants that miss closure by a factor `14.5` can be reconciled only if at
least one of them is off by a factor of at least `14.5^(1/4) = 1.952`. The file brackets this number: the
constants are refused when each may be off by a factor `1.95` (bounds `-ln K' ∓ ln 1.95`, rounded outward to
`1e-4`), and they are consistent when each may be off by a factor `1.96` (bounds rounded inward). The
records print no uncertainty, and ionic strength is known for one of the four.

- **Law C.** `loop` changes no amount (`loop_closed`), and every reaction conserves C, N, O and P
  (`elements_conserved`; hydrogen is held by the buffer at fixed pH and is not counted).
- **Law S.** At the composition `mix` every reaction of the loop runs down its Gibbs energy, for every
  value of the constants within the bounds (`loop_runs`).
- **Law E.** Hence no species values give the four constants within the bounds (`refused`).

Within a factor `1.95` the four records together describe a machine that turns over for ever and converts
nothing. At least one of them is off by more than that. Which one, the kernel cannot say.
-/

@[expose] public section

namespace BioCoreTest.TecrdbCycles

open Matrix BioCore.Laws.StateFunctions BioCore.Laws.Direction

/-- Species × reactions. -/
def stoich : Matrix (Fin 8) (Fin 4) ℝ :=
  !![-1, 0, -1, 0; 1, 0, 1, 0; 0, -1, 0, -1; 0, 1, 0, 1; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, -1, -1; 0, 0, 1, 1]

/-- The same matrix over the integers, for the element count. -/
def stoichZ : Matrix (Fin 8) (Fin 4) ℤ :=
  !![-1, 0, -1, 0; 1, 0, 1, 0; 0, -1, 0, -1; 0, 1, 0, 1; -1, -1, 0, 0; 1, 1, 0, 0; 0, 0, -1, -1; 0, 0, 1, 1]

/-- Atoms of C, N, O, P (rows) in each species (columns): C₃H₈O, C₃H₆O, C₄H₉NO₃, C₄H₇NO₃,
C₂₁N₇O₁₄P₂ (NAD and NADH), C₂₁N₇O₁₇P₃ (NADP and NADPH). -/
def elements : Matrix (Fin 4) (Fin 8) ℤ :=
  !![3, 3, 4, 4, 21, 21, 21, 21; 0, 0, 1, 1, 7, 7, 7, 7; 1, 1, 3, 3, 14, 14, 17, 17; 0, 0, 0, 0, 2, 2, 3, 3]

/-- **Law C, elements.** Every reaction conserves C, N, O and P. -/
theorem elements_conserved : elements * stoichZ = 0 := by decide

/-- The loop: reactions 1 and 2 forward, reactions 0 and 3 backward. -/
def loop : Fin 4 → ℝ := ![-1, 1, 1, -1]

/-- **Law C, amounts.** The loop changes no amount. -/
theorem loop_closed : stoich *ᵥ loop = 0 := by
  funext i
  fin_cases i <;> norm_num [stoich, loop, mulVec, dotProduct, Fin.sum_univ_succ]

theorem loop_ne_zero : loop ≠ 0 := fun h => by
  have := congrFun h 1
  norm_num [loop] at this

/-- Lower bounds on `-ln K'`: the printed value over a factor `1.95`. -/
noncomputable def lo : Fin 4 → ℝ := ![-33 / 1000, 40651 / 10000, -719 / 10000, 67019 / 10000]

/-- Upper bounds on `-ln K'`. -/
noncomputable def hi : Fin 4 → ℝ := ![3257 / 2500, 54009 / 10000, 12639 / 10000, 80377 / 10000]

/-- A composition (log-activities) at which the loop runs. -/
noncomputable def mix : Fin 8 → ℝ :=
  ![-20, 749403 / 40000, -20, 106393 / 8000, 374021 / 20000, -20, 20, -20]

/-- **Law S.** At `mix`, for all constants within the bounds, every reaction of the loop runs down its
Gibbs energy. -/
theorem loop_runs (g : Fin 4 → ℝ) (hg : ∀ j, lo j ≤ g j ∧ g j ≤ hi j) :
    ∀ j, loop j ≠ 0 → loop j * (g j + (stoichᵀ *ᵥ mix) j) < 0 := by
  intro j _
  have h := hg j
  fin_cases j <;>
    norm_num [stoich, loop, mix, lo, hi, mulVec, dotProduct, Fin.sum_univ_succ] at h ⊢ <;> linarith [h.1, h.2]

/-- **Refused by C, S and E together.** No species values give the four printed constants within a
factor `1.95` each. -/
theorem refused : ¬ FromSpeciesValuesWithin stoich lo hi :=
  not_fromSpeciesValuesWithin_of_spontaneous_loop mix loop_closed loop_ne_zero loop_runs

/-- The same refusal from law E alone (the cycle as a Farkas certificate), as a cross-check. -/
theorem refused_by_cycle : ¬ FromSpeciesValuesWithin stoich lo hi := by
  rw [excludedWithin_iff_cycle]
  refine ⟨![1, 0, 0, 1], ![0, 1, 1, 0], ?_, ?_, ?_, ?_⟩
  · intro j; fin_cases j <;> norm_num
  · intro j; fin_cases j <;> norm_num
  · funext i
    fin_cases i <;> norm_num [stoich, mulVec, dotProduct, Fin.sum_univ_succ]
  · norm_num [lo, hi, dotProduct, Fin.sum_univ_succ]

/-! ## Not refused, and false variants -/

/-- Bounds a factor `1.96` wide on each side, rounded inward to `1e-4`. -/
noncomputable def loWide : Fin 4 → ℝ := ![-19 / 500, 40601 / 10000, -769 / 10000, 66969 / 10000]
noncomputable def hiWide : Fin 4 → ℝ := ![6539 / 5000, 54059 / 10000, 12689 / 10000, 80427 / 10000]

/-- **Not refused** when each constant may be off by a factor `1.96`: species values exist. -/
theorem wide_admissible : FromSpeciesValuesWithin stoich loWide hiWide := by
  refine ⟨![-20, 291281 / 20000, -20, 20, 583923 / 40000, -20, 106393 / 8000, -20], fun j => ?_⟩
  fin_cases j <;>
    norm_num [stoich, loWide, hiWide, mulVec, dotProduct, Fin.sum_univ_succ]

/-- False: "with the wide bounds some loop runs at some composition for all constants within them". -/
example : ¬ ∃ (a : Fin 8 → ℝ) (v : Fin 4 → ℝ), stoich *ᵥ v = 0 ∧ v ≠ 0 ∧
    ∀ g : Fin 4 → ℝ, (∀ j, loWide j ≤ g j ∧ g j ≤ hiWide j) →
      ∀ j, v j ≠ 0 → v j * (g j + (stoichᵀ *ᵥ a) j) < 0 :=
  fun ⟨a, _, hloop, hv, hrun⟩ =>
    not_fromSpeciesValuesWithin_of_spontaneous_loop a hloop hv hrun wide_admissible

end BioCoreTest.TecrdbCycles
