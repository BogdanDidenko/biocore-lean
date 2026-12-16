module

public import BioCore.Imported.Thermochemistry
public import BioCore.Theory.Completeness
public import BioCore.Theory.Farkas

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

/-! ## Declared values known within bounds -/

/-- The slack system of `lo ≤ Sᵀ *ᵥ f ≤ hi` with non-negative variables: `f = f⁺ - f⁻`, and one slack
variable per bound. Rows: `inl j` is `(Sᵀ f) j - s j = lo j`, `inr j` is `(Sᵀ f) j + t j = hi j`. -/
def slackMatrix (S : Matrix (Fin m) (Fin n) ℝ) :
    Matrix (Fin n ⊕ Fin n) ((Fin m ⊕ Fin m) ⊕ (Fin n ⊕ Fin n)) ℝ :=
  Matrix.of fun r k =>
    match r, k with
    | Sum.inl j, Sum.inl (Sum.inl a) => S a j
    | Sum.inl j, Sum.inl (Sum.inr a) => -S a j
    | Sum.inl j, Sum.inr (Sum.inl j') => if j' = j then -1 else 0
    | Sum.inl _, Sum.inr (Sum.inr _) => 0
    | Sum.inr j, Sum.inl (Sum.inl a) => S a j
    | Sum.inr j, Sum.inl (Sum.inr a) => -S a j
    | Sum.inr _, Sum.inr (Sum.inl _) => 0
    | Sum.inr j, Sum.inr (Sum.inr j') => if j' = j then 1 else 0

/-- The values declared for the reactions are known within bounds, `lo j ≤ g j ≤ hi j`, and some species
values give values within all the bounds. -/
def FromSpeciesValuesWithin (S : Matrix (Fin m) (Fin n) ℝ) (lo hi : Fin n → ℝ) : Prop :=
  ∃ f : Fin m → ℝ, ∀ j, lo j ≤ (Sᵀ *ᵥ f) j ∧ (Sᵀ *ᵥ f) j ≤ hi j

/-- **Witness side, with bounds.** Some species values give reaction values within `[lo j, hi j]` for
every reaction exactly when every cycle, split into a part `p` run forward and a part `q` run backward
(`p, q ≥ 0`, `S *ᵥ p = S *ᵥ q`), has `p ⬝ᵥ lo ≤ q ⬝ᵥ hi`. Known result: Farkas' lemma. -/
theorem fromSpeciesValuesWithin_iff (S : Matrix (Fin m) (Fin n) ℝ) (lo hi : Fin n → ℝ) :
    FromSpeciesValuesWithin S lo hi ↔
      ∀ p q : Fin n → ℝ, 0 ≤ p → 0 ≤ q → S *ᵥ p = S *ᵥ q → p ⬝ᵥ lo ≤ q ⬝ᵥ hi := by
  constructor
  · rintro ⟨f, hf⟩ p q hp hq hpq
    have hp' : p ⬝ᵥ (Sᵀ *ᵥ f) = q ⬝ᵥ (Sᵀ *ᵥ f) := by
      rw [dotProduct_mulVec, dotProduct_mulVec, vecMul_transpose, vecMul_transpose, hpq]
    have h₁ : p ⬝ᵥ lo ≤ p ⬝ᵥ (Sᵀ *ᵥ f) :=
      Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hf j).1 (hp j)
    have h₂ : q ⬝ᵥ (Sᵀ *ᵥ f) ≤ q ⬝ᵥ hi :=
      Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (hf j).2 (hq j)
    linarith
  · intro H
    obtain ⟨x, hx, hNx⟩ : ∃ x, 0 ≤ x ∧ slackMatrix S *ᵥ x = Sum.elim lo hi := by
      rw [BioCore.Chemistry.Stoichiometry.exists_nonneg_mulVec_eq_iff]
      intro y hy
      have col : ∀ k, (y ᵥ* slackMatrix S) k =
          ∑ j, y (Sum.inl j) * slackMatrix S (Sum.inl j) k +
            ∑ j, y (Sum.inr j) * slackMatrix S (Sum.inr j) k := fun k => by
        simp [vecMul, dotProduct, Fintype.sum_sum_type]
      have hu : ∀ j, 0 ≤ y (Sum.inl j) := fun j => by
        have h := hy (Sum.inr (Sum.inl j))
        rw [col] at h
        simpa [slackMatrix] using h
      have hv : ∀ j, y (Sum.inr j) ≤ 0 := fun j => by
        have h := hy (Sum.inr (Sum.inr j))
        rw [col] at h
        simpa [slackMatrix] using h
      have hS : S *ᵥ (fun j => y (Sum.inl j)) = S *ᵥ (fun j => -y (Sum.inr j)) := by
        funext a
        have h₁ := hy (Sum.inl (Sum.inl a))
        have h₂ := hy (Sum.inl (Sum.inr a))
        rw [col] at h₁ h₂
        simp only [slackMatrix, of_apply, Pi.zero_apply] at h₁ h₂
        simp only [mulVec, dotProduct]
        have e₂ : ∑ j, y (Sum.inl j) * -S a j + ∑ j, y (Sum.inr j) * -S a j =
            -(∑ j, y (Sum.inl j) * S a j + ∑ j, y (Sum.inr j) * S a j) := by
          simp only [mul_neg, Finset.sum_neg_distrib]; ring
        rw [e₂] at h₂
        have : ∑ j, y (Sum.inl j) * S a j + ∑ j, y (Sum.inr j) * S a j = 0 := by linarith
        have e : ∑ j, S a j * -y (Sum.inr j) = ∑ j, y (Sum.inr j) * -S a j := by
          refine Finset.sum_congr rfl fun j _ => by ring
        rw [e]
        simp only [mul_neg, Finset.sum_neg_distrib]
        rw [show ∑ j, S a j * y (Sum.inl j) = ∑ j, y (Sum.inl j) * S a j from
          Finset.sum_congr rfl fun j _ => mul_comm _ _]
        linarith
      have hH := H (fun j => y (Sum.inl j)) (fun j => -y (Sum.inr j)) (fun j => hu j)
        (fun j => by simpa using hv j) hS
      simp only [dotProduct, Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr]
      simp only [dotProduct, neg_mul, Finset.sum_neg_distrib] at hH
      have e : ∑ j, y (Sum.inr j) * hi j = ∑ j, hi j * y (Sum.inr j) :=
        Finset.sum_congr rfl fun j _ => mul_comm _ _
      have e' : ∑ j, y (Sum.inl j) * lo j = ∑ j, lo j * y (Sum.inl j) :=
        Finset.sum_congr rfl fun j _ => mul_comm _ _
      linarith
    refine ⟨fun a => x (Sum.inl (Sum.inl a)) - x (Sum.inl (Sum.inr a)), fun j => ?_⟩
    have row : ∀ r, (slackMatrix S *ᵥ x) r =
        ∑ a, slackMatrix S r (Sum.inl (Sum.inl a)) * x (Sum.inl (Sum.inl a)) +
          ∑ a, slackMatrix S r (Sum.inl (Sum.inr a)) * x (Sum.inl (Sum.inr a)) +
          (∑ j', slackMatrix S r (Sum.inr (Sum.inl j')) * x (Sum.inr (Sum.inl j')) +
            ∑ j', slackMatrix S r (Sum.inr (Sum.inr j')) * x (Sum.inr (Sum.inr j'))) := fun r => by
      simp [mulVec, dotProduct, Fintype.sum_sum_type]
    have hf : (Sᵀ *ᵥ fun a => x (Sum.inl (Sum.inl a)) - x (Sum.inl (Sum.inr a))) j =
        ∑ a, S a j * x (Sum.inl (Sum.inl a)) + ∑ a, -S a j * x (Sum.inl (Sum.inr a)) := by
      simp only [mulVec, dotProduct, transpose_apply, mul_sub, Finset.sum_sub_distrib, neg_mul]
      rw [Finset.sum_neg_distrib]
      ring
    have hlo := congrFun hNx (Sum.inl j)
    have hhi := congrFun hNx (Sum.inr j)
    rw [row] at hlo hhi
    simp [slackMatrix] at hlo hhi
    have hs := hx (Sum.inr (Sum.inl j))
    have ht := hx (Sum.inr (Sum.inr j))
    simp only [Pi.zero_apply] at hs ht
    rw [hf]
    simp only [neg_mul, Finset.sum_neg_distrib] at hlo hhi ⊢
    constructor <;> linarith

/-- **Certificate side, with bounds.** No species values give reaction values within the bounds exactly
when some cycle, run forward on `p` and backward on `q`, has `q ⬝ᵥ hi < p ⬝ᵥ lo`. -/
theorem excludedWithin_iff_cycle (S : Matrix (Fin m) (Fin n) ℝ) (lo hi : Fin n → ℝ) :
    ¬ FromSpeciesValuesWithin S lo hi ↔
      ∃ p q : Fin n → ℝ, 0 ≤ p ∧ 0 ≤ q ∧ S *ᵥ p = S *ᵥ q ∧ q ⬝ᵥ hi < p ⬝ᵥ lo := by
  rw [fromSpeciesValuesWithin_iff]
  push Not
  rfl

end BioCore.Laws.StateFunctions
