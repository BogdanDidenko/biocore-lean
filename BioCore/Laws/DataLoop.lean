module

public import BioCore.Laws.NetConversion
public import BioCore.Laws.StateFunctions
/-!
# Inconsistent equilibrium data describe a perpetual loop (laws C, S and E in one statement)

Declared standard reaction energies `g` (in units of `RT`, `g j = -ln K j`) for the reactions of a
stoichiometric matrix `S`. Law E says they come from values of the species (`FromSpeciesValues`). Law S
says a reaction runs only down its Gibbs energy, which at log-activities `a` is `g j + (Sᵀ *ᵥ a) j`. Law C
enters through the loop: rates `v` with `S *ᵥ v = 0` change no amount.

- `not_spontaneous_loop_of_fromSpeciesValues` : if the declared energies come from species values, no
  composition makes a loop run.
- `not_fromSpeciesValuesWithin_of_spontaneous_loop` : if at some composition a loop would run for every
  value of the energies within their bounds, then no species values give energies within the bounds. Data
  refused in this way describe a machine that runs for ever with no net conversion.

Known physics (Wegscheider's conditions and the loop law are two faces of one fact). The proof goes
through law S: the potentials `f + a` would make the loop admissible, and an admissible network changes
the amounts (`net_ne_zero`).
-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix BioCore.Laws.StateFunctions

variable {m n : ℕ}

/-- **Consistent data admit no perpetual loop.** -/
theorem not_spontaneous_loop_of_fromSpeciesValues {S : Matrix (Fin m) (Fin n) ℝ} {g : Fin n → ℝ}
    (hg : FromSpeciesValues S g) (a : Fin m → ℝ) {v : Fin n → ℝ} (hloop : S *ᵥ v = 0) (hv : v ≠ 0) :
    ¬ ∀ j, v j ≠ 0 → v j * (g j + (Sᵀ *ᵥ a) j) < 0 := by
  obtain ⟨f, rfl⟩ := hg
  intro hrun
  have hadm : Admissible S (f + a) v := by
    rw [admissible_iff]
    intro j hj
    have := hrun j hj
    rwa [mulVec_add, Pi.add_apply]
  exact net_ne_zero hadm hv hloop

/-- **Data that describe a perpetual loop come from no species values.** -/
theorem not_fromSpeciesValuesWithin_of_spontaneous_loop {S : Matrix (Fin m) (Fin n) ℝ}
    {lo hi : Fin n → ℝ} (a : Fin m → ℝ) {v : Fin n → ℝ} (hloop : S *ᵥ v = 0) (hv : v ≠ 0)
    (hrun : ∀ g : Fin n → ℝ, (∀ j, lo j ≤ g j ∧ g j ≤ hi j) →
      ∀ j, v j ≠ 0 → v j * (g j + (Sᵀ *ᵥ a) j) < 0) :
    ¬ FromSpeciesValuesWithin S lo hi := by
  rintro ⟨f, hf⟩
  exact not_spontaneous_loop_of_fromSpeciesValues ⟨f, rfl⟩ a hloop hv (hrun _ hf)

end BioCore.Laws.Direction
