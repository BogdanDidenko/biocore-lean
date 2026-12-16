module

public import BioCore.Imported.Thermochemistry
public import BioCore.Theory.Completeness

/-!
# Law E, and the Wegscheider conditions of law S: values that are functions of state

Enthalpy is a function of state (first law). So the enthalpy of a reaction is the difference of the
enthalpies of formation of its products and its reactants, `reactionEnthalpy Hf ν = ∑ i, ν i * Hf i`
(atlas-lean). **Law E** enters as the definition of admissible declared data: reaction enthalpies `ΔH j`,
declared for the reactions `j` (columns of the stoichiometric matrix `S`), are admissible when some
enthalpies of formation give them all. The same holds for standard Gibbs energies of reaction, which come
from standard chemical potentials (law S at equilibrium); for equilibrium constants it is the form
`ln K j = ∑ i, S i j * f i`.

What is declared: the stoichiometric matrix of the listed reactions and the values for them. What is
unknown: the values for the species, any real numbers.

Strong form, `excluded_iff_cycle`: declared values come from no species values exactly when some steady
combination `w` of the reactions (`S *ᵥ w = 0`, a cycle) sums them to a nonzero total, `w ⬝ᵥ g ≠ 0`. The
cycle is the certificate; species values are the witness. Hess's law is the forward direction.

Known results: Hess's law (Hess 1840); the Wegscheider conditions (Wegscheider 1901). The linear algebra is
`exists_mulVec_eq_iff_forall_conserved` of `BioCore/Theory/Completeness.lean`, applied to the transpose;
the definition of a reaction enthalpy is imported from atlas-lean (`reactionEnthalpy`, commit 2e04be2).

## i. Key results

- `FromSpeciesValues` : declared reaction values are differences of species values.
- `fromSpeciesValues_iff_cycles`, `excluded_iff_cycle` : the exact characterisation.
- `EnthalpyAdmissible` (law E), `enthalpyAdmissible_iff_fromSpeciesValues`, `enthalpy_excluded_iff_cycle`.
- `equilibriumConstants_consistent_iff` : the Wegscheider conditions for positive equilibrium constants.

-/

@[expose] public section

namespace BioCore.Laws.StateFunctions

open Matrix BioCore.Chemistry.Stoichiometry

variable {m n : ℕ}

/-- The values `g j` declared for the reactions (columns of `S`) are differences of values `f i` of the
species: `g = Sᵀ *ᵥ f`. -/
def FromSpeciesValues (S : Matrix (Fin m) (Fin n) ℝ) (g : Fin n → ℝ) : Prop :=
  ∃ f : Fin m → ℝ, Sᵀ *ᵥ f = g

/-- **Witness side.** Declared reaction values come from species values exactly when every cycle of the
reactions sums them to zero. -/
theorem fromSpeciesValues_iff_cycles (S : Matrix (Fin m) (Fin n) ℝ) (g : Fin n → ℝ) :
    FromSpeciesValues S g ↔ ∀ w : Fin n → ℝ, S *ᵥ w = 0 → w ⬝ᵥ g = 0 := by
  unfold FromSpeciesValues
  rw [exists_mulVec_eq_iff_forall_conserved]
  simp only [vecMul_transpose]

/-- **Certificate side.** Declared reaction values come from no species values exactly when some cycle
of the reactions sums them to a nonzero total. -/
theorem excluded_iff_cycle (S : Matrix (Fin m) (Fin n) ℝ) (g : Fin n → ℝ) :
    ¬ FromSpeciesValues S g ↔ ∃ w : Fin n → ℝ, S *ᵥ w = 0 ∧ w ⬝ᵥ g ≠ 0 := by
  rw [fromSpeciesValues_iff_cycles]
  push Not
  rfl

/-- **Law E.** Reaction enthalpies `ΔH j` declared for the reactions (columns of `S`) are admissible when
some enthalpies of formation `Hf` give every one of them, `ΔH j = reactionEnthalpy Hf (S · j)`. -/
def EnthalpyAdmissible (S : Matrix (Fin m) (Fin n) ℝ) (ΔH : Fin n → ℝ) : Prop :=
  ∃ Hf : Fin m → ℝ, ∀ j, ΔH j = reactionEnthalpy Hf (fun i => S i j)

theorem enthalpyAdmissible_iff_fromSpeciesValues (S : Matrix (Fin m) (Fin n) ℝ) (ΔH : Fin n → ℝ) :
    EnthalpyAdmissible S ΔH ↔ FromSpeciesValues S ΔH := by
  unfold EnthalpyAdmissible FromSpeciesValues
  refine exists_congr fun Hf => ?_
  have key : ∀ j, reactionEnthalpy Hf (fun i => S i j) = (Sᵀ *ᵥ Hf) j := fun j => by
    rw [reactionEnthalpy_apply]
    simp [mulVec, dotProduct, transpose_apply]
  constructor
  · intro h
    funext j
    rw [h j, key]
  · intro h j
    rw [key, h]

/-- **Law E, strong form.** Declared reaction enthalpies are admissible for no enthalpies of formation
exactly when some cycle of the reactions has a nonzero total enthalpy. -/
theorem enthalpy_excluded_iff_cycle (S : Matrix (Fin m) (Fin n) ℝ) (ΔH : Fin n → ℝ) :
    ¬ EnthalpyAdmissible S ΔH ↔ ∃ w : Fin n → ℝ, S *ᵥ w = 0 ∧ w ⬝ᵥ ΔH ≠ 0 := by
  rw [enthalpyAdmissible_iff_fromSpeciesValues, excluded_iff_cycle]

/-- **Wegscheider conditions.** Positive equilibrium constants `K j` declared for the reactions satisfy
`ln K j = ∑ i, S i j * f i` for some species values `f` (with `f i = -μ°ᵢ / (R T)`) exactly when every
cycle `w` of the reactions has `∑ j, w j * ln K j = 0`. -/
theorem equilibriumConstants_consistent_iff (S : Matrix (Fin m) (Fin n) ℝ) (K : Fin n → ℝ) :
    FromSpeciesValues S (fun j => Real.log (K j)) ↔
      ∀ w : Fin n → ℝ, S *ᵥ w = 0 → ∑ j, w j * Real.log (K j) = 0 := by
  rw [fromSpeciesValues_iff_cycles]
  rfl

end BioCore.Laws.StateFunctions
