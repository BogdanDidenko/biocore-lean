module

public import Domains.Biology.Dynamics.LooplessFluxNotContainsLoopIffCertificates
public import Domains.Biology.Dynamics.ThermodynamicallyFeasibleFlux
public import Mathlib.LinearAlgebra.Dimension.Free
public import Mathlib.LinearAlgebra.FiniteDimensional.Basic

/-!
# Law S: reactions run down the Gibbs energy

The second law, in the form used for chemical reactions at fixed temperature and pressure: a reaction
with a nonzero net rate runs in the direction in which its Gibbs energy of reaction is negative,
`v j * ΔrG j < 0`, where `ΔrG j = ∑ i, S i j * μ i` is computed from the chemical potentials `μ` of the
species and the stoichiometric matrix `S`. The law enters as the definition of an admissible pattern of
rates, never as an axiom.

What is declared: the stoichiometric matrix `S` of the reactions whose Gibbs energy is fixed by the
potentials of the listed species (the internal reactions), and a pattern of rates `v` (in practice, only
its signs). What is unknown: the chemical potentials, any real numbers. Nothing is assumed about
concentrations, standard Gibbs energies or temperature; they would only restrict `μ` further.

Strong form. `excluded_iff_containsLoop`: the pattern is admissible for **no** assignment of chemical
potentials exactly when it contains a loop, a nonzero steady combination of the active reactions taken in
their active directions; `admissible_iff_not_containsLoop`: it is admissible for some assignment exactly
when it contains no loop. The loop is the certificate, the potential vector the witness.

Known result: loop law (Beard, Liang & Qian, Biophys. J. 83 (2002) 79–86; Noor, Lewis & Milo,
BMC Syst. Biol. 6 (2012) 140). The characterisation is imported from atlas-lean
(facebookresearch/atlas-lean, commit 2e04be2): `not_containsLoop_iff_certificates` in
`Domains/Biology/Dynamics/LooplessFluxNotContainsLoopIffCertificates.lean` (a sign certificate for every
loop-free pattern) and the definition `IsThermodynamicallyFeasibleFor` in
`Domains/Biology/Dynamics/ThermodynamicallyFeasibleFlux.lean` (Kümmel et al. 2006). Both live in the atlas
namespace `WantedExt.Biology.…` although they are proved. BioCore adds the bridge between the two
statements, the dependence on signs only, and the strong-form reading.

## i. Key results

- `Admissible` : the rates `v` obey law S for the potentials `μ` (all listed reactions internal).
- `admissible_iff_sign` : admissibility depends only on the signs of the rates.
- `admissible_iff_not_containsLoop` : some potentials make the pattern admissible ⇔ no loop.
- `excluded_iff_containsLoop` : no potentials make the pattern admissible ⇔ a loop exists.

-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix
open WantedExt.Biology.LooplessFluxWanted (ContainsLoop not_containsLoop_iff_certificates)
open WantedExt.Biology.ThermodynamicallyFeasibleFluxWanted (IsThermodynamicallyFeasibleFor)

variable {m n : ℕ}

/-- **Law S.** The rates `v` of the listed reactions are admissible for the chemical potentials `μ`
when every reaction with a nonzero rate runs down its Gibbs energy of reaction `(Sᵀ *ᵥ μ) j`. This is the
atlas definition `IsThermodynamicallyFeasibleFor` with every listed reaction internal. -/
abbrev Admissible (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ) : Prop :=
  IsThermodynamicallyFeasibleFor S Set.univ μ v

theorem admissible_iff (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ) :
    Admissible S μ v ↔ ∀ j, v j ≠ 0 → v j * (Sᵀ *ᵥ μ) j < 0 := by
  simp [Admissible, IsThermodynamicallyFeasibleFor]

private theorem sign_eq_neg_sign_of_mul_neg {a b : ℝ} (h : b * a < 0) :
    Real.sign a = -Real.sign b := by
  rcases lt_trichotomy b 0 with hb | hb | hb
  · have ha : 0 < a := by nlinarith
    rw [Real.sign_of_pos ha, Real.sign_of_neg hb, neg_neg]
  · rw [hb, zero_mul] at h
    exact absurd h (lt_irrefl 0)
  · have ha : a < 0 := by nlinarith
    rw [Real.sign_of_neg ha, Real.sign_of_pos hb]

private theorem mul_neg_of_sign_eq_neg_sign {a b : ℝ} (hb : b ≠ 0) (h : Real.sign a = -Real.sign b) :
    b * a < 0 := by
  rcases lt_or_gt_of_ne hb with hb | hb
  · rw [Real.sign_of_neg hb, neg_neg] at h
    rcases lt_trichotomy a 0 with ha | ha | ha
    · rw [Real.sign_of_neg ha] at h; norm_num at h
    · rw [ha, Real.sign_zero] at h; norm_num at h
    · nlinarith
  · rw [Real.sign_of_pos hb] at h
    rcases lt_trichotomy a 0 with ha | ha | ha
    · nlinarith
    · rw [ha, Real.sign_zero] at h; norm_num at h
    · rw [Real.sign_of_pos ha] at h; norm_num at h

/-- Admissibility depends only on the signs of the rates. -/
theorem admissible_iff_sign (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ) :
    Admissible S μ v ↔ Admissible S μ (fun j => Real.sign (v j)) := by
  rw [admissible_iff, admissible_iff]
  refine forall_congr' fun j => ?_
  set g := (Sᵀ *ᵥ μ) j
  rcases lt_trichotomy (v j) 0 with h | h | h
  · have e₁ : v j * g < 0 ↔ 0 < g := by
      rw [mul_neg_iff]
      constructor
      · rintro (⟨a, _⟩ | ⟨_, b⟩)
        · linarith
        · exact b
      · exact fun hg => Or.inr ⟨h, hg⟩
    have e₂ : (-1 : ℝ) * g < 0 ↔ 0 < g := by constructor <;> intro <;> linarith
    simp only [Real.sign_of_neg h, e₁, e₂, ne_eq, h.ne, not_false_eq_true, forall_const]
    norm_num
  · simp [h]
  · have e₁ : v j * g < 0 ↔ g < 0 := by
      rw [mul_neg_iff]
      constructor
      · rintro (⟨_, b⟩ | ⟨a, _⟩)
        · exact b
        · linarith
      · exact fun hg => Or.inl ⟨h, hg⟩
    have e₂ : (1 : ℝ) * g < 0 ↔ g < 0 := by rw [one_mul]
    simp only [Real.sign_of_pos h, e₁, e₂, ne_eq, h.ne', not_false_eq_true, forall_const]
    norm_num

/-- Rows spanning the kernel of `S`: a basis of the kernel, read as vectors. -/
private noncomputable def kernelRows (S : Matrix (Fin m) (Fin n) ℝ) :
    Matrix (Fin (Module.finrank ℝ (LinearMap.ker S.mulVecLin))) (Fin n) ℝ :=
  fun i => ((Module.finBasis ℝ (LinearMap.ker S.mulVecLin)) i : Fin n → ℝ)

private theorem span_kernelRows (S : Matrix (Fin m) (Fin n) ℝ) :
    Submodule.span ℝ (Set.range (kernelRows S)) = LinearMap.ker S.mulVecLin := by
  have h : Set.range (kernelRows S) =
      (LinearMap.ker S.mulVecLin).subtype '' Set.range (Module.finBasis ℝ (LinearMap.ker S.mulVecLin)) := by
    rw [← Set.range_comp]
    rfl
  rw [h, Submodule.span_image, (Module.finBasis ℝ _).span_eq, Submodule.map_top,
    Submodule.range_subtype]

/-- **Witness side.** Some assignment of chemical potentials makes the pattern `v` admissible exactly when
`v` contains no loop. -/
theorem admissible_iff_not_containsLoop (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ) :
    (∃ μ : Fin m → ℝ, Admissible S μ v) ↔ ¬ ContainsLoop S v := by
  rw [(not_containsLoop_iff_certificates S v (kernelRows S) (span_kernelRows S)).1]
  refine exists_congr fun μ => ?_
  rw [admissible_iff]
  exact forall_congr' fun j => ⟨fun h hj => sign_eq_neg_sign_of_mul_neg (h hj),
    fun h hj => mul_neg_of_sign_eq_neg_sign hj (h hj)⟩

/-- **Strong form, certificate side.** No assignment of chemical potentials makes the pattern `v`
admissible exactly when `v` contains a loop: a nonzero `x` with `S *ᵥ x = 0` whose every nonzero entry has
the sign of the rate of its reaction. -/
theorem excluded_iff_containsLoop (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ) :
    (∀ μ : Fin m → ℝ, ¬ Admissible S μ v) ↔ ContainsLoop S v := by
  rw [← not_exists, admissible_iff_not_containsLoop, not_not]

/-- A loop refutes the pattern for every assignment of chemical potentials. -/
theorem not_admissible_of_loop {S : Matrix (Fin m) (Fin n) ℝ} {v x : Fin n → ℝ} (hx : x ≠ 0)
    (hSx : S *ᵥ x = 0) (hs : ∀ i, Real.sign (x i) = Real.sign (v i) ∨ Real.sign (x i) = 0)
    (μ : Fin m → ℝ) : ¬ Admissible S μ v :=
  (excluded_iff_containsLoop S v).2 ⟨x, hx, hSx, hs⟩ μ

end BioCore.Laws.Direction
