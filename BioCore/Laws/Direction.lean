module

public import BioCore.Imported.LoopCertificates
public import BioCore.Theory.Farkas
public import Mathlib.Analysis.SpecialFunctions.Log.Basic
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
(facebookresearch/atlas-lean, commit 5bb0413): `not_containsLoop_iff_certificates` in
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
- `excludedWithin_iff_certificate` : with the potentials known within bounds, no potentials in the box make
  the pattern admissible ⇔ a certificate exists (Motzkin's transposition theorem);
  `not_admissible_of_boundsCertificate` is its sound direction.
- `excludedWithinActivities_iff_certificate` : the same with standard potentials and activities known within
  ranges (`potentialOfActivity`, `exists_activity_iff_exists_potential`).

-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix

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

/-! ## Chemical potentials known within bounds -/

/-- **Certificate side, with bounds: soundness.** A combination `w` of the active reactions in their active
directions and non-negative `a`, `b` with `S *ᵥ w + a - b = 0` refute the pattern for every potential vector
in the box when `a ⬝ᵥ hi - b ⬝ᵥ lo` is negative, or non-positive with `w ≠ 0`. -/
theorem not_admissible_of_boundsCertificate {S : Matrix (Fin m) (Fin n) ℝ} {v w : Fin n → ℝ}
    {lo hi a b μ : Fin m → ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hw : ∀ j, 0 ≤ w j * v j ∧ (v j = 0 → w j = 0)) (hS : S *ᵥ w + a - b = 0)
    (hc : (w ≠ 0 ∧ a ⬝ᵥ hi - b ⬝ᵥ lo ≤ 0) ∨ a ⬝ᵥ hi - b ⬝ᵥ lo < 0)
    (hμ : ∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) : ¬ Admissible S μ v := by
  intro hA
  rw [admissible_iff] at hA
  have h0 : μ ⬝ᵥ (S *ᵥ w) + μ ⬝ᵥ a - μ ⬝ᵥ b = 0 := by
    rw [← dotProduct_add, ← dotProduct_sub, hS, dotProduct_zero]
  have h1 : μ ⬝ᵥ (S *ᵥ w) = ∑ j, w j * (Sᵀ *ᵥ μ) j := by
    rw [dotProduct_mulVec, ← mulVec_transpose, dotProduct_comm]
    rfl
  have hterm : ∀ j, w j * (Sᵀ *ᵥ μ) j ≤ 0 := fun j => by
    by_cases hv : v j = 0
    · rw [(hw j).2 hv, zero_mul]
    · have h2 := hA j hv
      have h3 := (hw j).1
      have h4 : (w j * (Sᵀ *ᵥ μ) j) * (v j * v j) ≤ 0 := by
        have := mul_nonpos_of_nonneg_of_nonpos h3 h2.le
        nlinarith
      have h5 : 0 < v j * v j := mul_self_pos.2 hv
      by_contra hpos
      push Not at hpos
      nlinarith [mul_pos hpos h5]
  have hstrict : ∀ j, w j ≠ 0 → w j * (Sᵀ *ᵥ μ) j < 0 := fun j hwj => by
    have hv : v j ≠ 0 := fun h => hwj ((hw j).2 h)
    have h2 := hA j hv
    have h3 : 0 < w j * v j := lt_of_le_of_ne (hw j).1 (Ne.symm (mul_ne_zero hwj hv))
    have h4 : (w j * (Sᵀ *ᵥ μ) j) * (v j * v j) < 0 := by
      have := mul_neg_of_pos_of_neg h3 h2
      nlinarith
    have h5 : 0 < v j * v j := mul_self_pos.2 hv
    by_contra hpos
    push Not at hpos
    nlinarith [mul_nonneg hpos h5.le]
  have hsum : ∑ j, w j * (Sᵀ *ᵥ μ) j ≤ 0 := Finset.sum_nonpos fun j _ => hterm j
  have hA1 : μ ⬝ᵥ a ≤ a ⬝ᵥ hi := by
    rw [dotProduct_comm]
    exact Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hμ i).2 (ha i)
  have hB1 : b ⬝ᵥ lo ≤ μ ⬝ᵥ b := by
    rw [dotProduct_comm μ b]
    exact Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hμ i).1 (hb i)
  rcases hc with ⟨hw0, hc⟩ | hc
  · obtain ⟨j, hj⟩ := Function.ne_iff.1 hw0
    have : ∑ j, w j * (Sᵀ *ᵥ μ) j < 0 :=
      Finset.sum_neg' (fun j _ => hterm j) ⟨j, Finset.mem_univ j, hstrict j hj⟩
    linarith
  · linarith

/-- The system of equations in non-negative unknowns behind law S with bounds. Rows: one per reaction, then
the upper and the lower bound of each species. Columns: `μ⁺`, `μ⁻`; a slack per reaction and the scale `t`;
a slack per upper and per lower bound. -/
private def boundsMatrix (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ) (lo hi : Fin m → ℝ) :
    Matrix (Fin n ⊕ (Fin m ⊕ Fin m)) ((Fin m ⊕ Fin m) ⊕ ((Fin n ⊕ Unit) ⊕ (Fin m ⊕ Fin m))) ℝ :=
  Matrix.of fun r k =>
    match r, k with
    | .inl j, .inl (.inl i) => -(v j * S i j)
    | .inl j, .inl (.inr i) => v j * S i j
    | .inl j, .inr (.inl (.inl j')) => if j' = j then -1 else 0
    | .inl _, .inr (.inl (.inr _)) => 0
    | .inl _, .inr (.inr _) => 0
    | .inr (.inl i), .inl (.inl i') => if i' = i then 1 else 0
    | .inr (.inl i), .inl (.inr i') => if i' = i then -1 else 0
    | .inr (.inl _), .inr (.inl (.inl _)) => 0
    | .inr (.inl i), .inr (.inl (.inr _)) => -hi i
    | .inr (.inl i), .inr (.inr (.inl i')) => if i' = i then 1 else 0
    | .inr (.inl _), .inr (.inr (.inr _)) => 0
    | .inr (.inr i), .inl (.inl i') => if i' = i then 1 else 0
    | .inr (.inr i), .inl (.inr i') => if i' = i then -1 else 0
    | .inr (.inr _), .inr (.inl (.inl _)) => 0
    | .inr (.inr i), .inr (.inl (.inr _)) => -lo i
    | .inr (.inr _), .inr (.inr (.inl _)) => 0
    | .inr (.inr i), .inr (.inr (.inr i')) => if i' = i then -1 else 0

private noncomputable def boundsRhs (v : Fin n → ℝ) : Fin n ⊕ (Fin m ⊕ Fin m) → ℝ :=
  Sum.elim (fun j => if v j = 0 then 0 else 1) (fun _ => 0)

private theorem exists_admissible_of_solution {S : Matrix (Fin m) (Fin n) ℝ} {v : Fin n → ℝ}
    {lo hi : Fin m → ℝ} (hlh : ∀ i, lo i ≤ hi i)
    {x : (Fin m ⊕ Fin m) ⊕ ((Fin n ⊕ Unit) ⊕ (Fin m ⊕ Fin m)) → ℝ} (hx : 0 ≤ x)
    (hMx : boundsMatrix S v lo hi *ᵥ x = boundsRhs v) :
    ∃ μ : Fin m → ℝ, (∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) ∧ Admissible S μ v := by
  set D : Fin m → ℝ := fun i => x (.inl (.inl i)) - x (.inl (.inr i)) with hD
  set t : ℝ := x (.inr (.inl (.inr ()))) with ht
  have hvD : ∀ j, v j * (Sᵀ *ᵥ D) j =
      ∑ i, v j * S i j * x (.inl (.inl i)) - ∑ i, v j * S i j * x (.inl (.inr i)) := fun j => by
    simp only [mulVec, dotProduct, transpose_apply, hD]
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hrow : ∀ j, v j ≠ 0 → v j * (Sᵀ *ᵥ D) j = -(1 + x (.inr (.inl (.inl j)))) := fun j hv => by
    have h := congrFun hMx (.inl j)
    simp [mulVec, dotProduct, Fintype.sum_sum_type, boundsMatrix, boundsRhs, hv] at h
    rw [hvD]
    linarith
  have hU : ∀ i, D i + x (.inr (.inr (.inl i))) = hi i * t := fun i => by
    have h := congrFun hMx (.inr (.inl i))
    simp [mulVec, dotProduct, Fintype.sum_sum_type, boundsMatrix, boundsRhs] at h
    simp only [hD, ht]
    linarith
  have hL : ∀ i, D i - x (.inr (.inr (.inr i))) = lo i * t := fun i => by
    have h := congrFun hMx (.inr (.inr i))
    simp [mulVec, dotProduct, Fintype.sum_sum_type, boundsMatrix, boundsRhs] at h
    simp only [hD, ht]
    linarith
  have ht0 : 0 ≤ t := hx _
  rcases ht0.lt_or_eq with htpos | hteq
  · refine ⟨fun i => D i / t, fun i => ⟨?_, ?_⟩, ?_⟩
    · rw [le_div_iff₀ htpos]
      have := hx (.inr (.inr (.inr i)))
      simp only [Pi.zero_apply] at this
      linarith [hL i]
    · rw [div_le_iff₀ htpos]
      have := hx (.inr (.inr (.inl i)))
      simp only [Pi.zero_apply] at this
      linarith [hU i]
    · rw [admissible_iff]
      intro j hv
      have e : (Sᵀ *ᵥ fun i => D i / t) j = (Sᵀ *ᵥ D) j / t := by
        simp only [mulVec, dotProduct, Finset.sum_div]
        exact Finset.sum_congr rfl fun i _ => by ring
      rw [e, ← mul_div_assoc]
      have := hx (.inr (.inl (.inl j)))
      simp only [Pi.zero_apply] at this
      exact div_neg_of_neg_of_pos (by rw [hrow j hv]; linarith) htpos
  · have hD0 : D = 0 := by
      funext i
      have h1 := hx (.inr (.inr (.inl i)))
      have h2 := hx (.inr (.inr (.inr i)))
      simp only [Pi.zero_apply] at h1 h2 ⊢
      have := hU i
      have := hL i
      rw [← hteq] at *
      linarith
    refine ⟨lo, fun i => ⟨le_rfl, hlh i⟩, ?_⟩
    rw [admissible_iff]
    intro j hv
    exfalso
    have h := hrow j hv
    rw [hD0, mulVec_zero] at h
    have := hx (.inr (.inl (.inl j)))
    simp only [Pi.zero_apply, mul_zero] at this h
    linarith

/-- **Law S with bounds on the chemical potentials: the exact characterisation.** A pattern of rates `v` is
admissible for no potentials in the box `lo ≤ μ ≤ hi` exactly when there are a combination `w` of the active
reactions taken in their active directions and non-negative `a`, `b` with `S *ᵥ w + a - b = 0` and either
`w ≠ 0` and `a ⬝ᵥ hi - b ⬝ᵥ lo ≤ 0`, or `a ⬝ᵥ hi - b ⬝ᵥ lo < 0`. The triple is the certificate; a potential
vector in the box is the witness. Without bounds this is the loop law (`excluded_iff_containsLoop`).

Known result: Motzkin's transposition theorem (Motzkin 1936; Schrijver, *Theory of Linear and Integer
Programming*, Cor. 7.1k). Proved here from Farkas' lemma (`BioCore/Theory/Farkas.lean`, imported from
atlas-lean): the strict inequalities are scaled to `≥ 1` with a scale variable `t` on the bounds, and
`t = 0` is impossible while a reaction is active. -/
theorem excludedWithin_iff_certificate (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ)
    (lo hi : Fin m → ℝ) (hlh : ∀ i, lo i ≤ hi i) :
    (¬ ∃ μ : Fin m → ℝ, (∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) ∧ Admissible S μ v) ↔
      ∃ (w : Fin n → ℝ) (a b : Fin m → ℝ), 0 ≤ a ∧ 0 ≤ b ∧
        (∀ j, 0 ≤ w j * v j ∧ (v j = 0 → w j = 0)) ∧ S *ᵥ w + a - b = 0 ∧
        ((w ≠ 0 ∧ a ⬝ᵥ hi - b ⬝ᵥ lo ≤ 0) ∨ a ⬝ᵥ hi - b ⬝ᵥ lo < 0) := by
  constructor
  · intro hno
    have hsol : ¬ ∃ x, 0 ≤ x ∧ boundsMatrix S v lo hi *ᵥ x = boundsRhs v :=
      fun ⟨x, hx, hMx⟩ => hno (exists_admissible_of_solution hlh hx hMx)
    rw [BioCore.Chemistry.Stoichiometry.not_exists_flux_iff_exists_certificate] at hsol
    obtain ⟨y, hy, hpos⟩ := hsol
    have col : ∀ k, (y ᵥ* boundsMatrix S v lo hi) k =
        ∑ j, y (.inl j) * boundsMatrix S v lo hi (.inl j) k +
          (∑ i, y (.inr (.inl i)) * boundsMatrix S v lo hi (.inr (.inl i)) k +
            ∑ i, y (.inr (.inr i)) * boundsMatrix S v lo hi (.inr (.inr i)) k) := fun k => by
      simp [vecMul, dotProduct, Fintype.sum_sum_type]
    have hr : ∀ j, 0 ≤ y (.inl j) := fun j => by
      have h := hy (.inr (.inl (.inl j)))
      rw [col] at h
      simpa [boundsMatrix] using h
    have hp : ∀ i, y (.inr (.inl i)) ≤ 0 := fun i => by
      have h := hy (.inr (.inr (.inl i)))
      rw [col] at h
      simpa [boundsMatrix] using h
    have hq : ∀ i, 0 ≤ y (.inr (.inr i)) := fun i => by
      have h := hy (.inr (.inr (.inr i)))
      rw [col] at h
      simpa [boundsMatrix] using h
    have hpq : ∀ i, y (.inr (.inl i)) + y (.inr (.inr i)) = ∑ j, y (.inl j) * (v j * S i j) := fun i => by
      have h₁ := hy (.inl (.inl i))
      have h₂ := hy (.inl (.inr i))
      rw [col] at h₁ h₂
      simp [boundsMatrix] at h₁ h₂
      linarith
    have htc : ∑ i, y (.inr (.inl i)) * hi i + ∑ i, y (.inr (.inr i)) * lo i ≥ 0 := by
      have h := hy (.inr (.inl (.inr ())))
      rw [col] at h
      simp [boundsMatrix] at h
      linarith
    refine ⟨fun j => y (.inl j) * v j, fun i => -y (.inr (.inl i)), fun i => y (.inr (.inr i)),
      fun i => by simpa using hp i, hq, fun j => ⟨?_, fun h => by simp [h]⟩, ?_, Or.inl ⟨?_, ?_⟩⟩
    · rw [mul_assoc]
      exact mul_nonneg (hr j) (mul_self_nonneg _)
    · funext i
      have e : (S *ᵥ fun j => y (.inl j) * v j) i = ∑ j, y (.inl j) * (v j * S i j) := by
        simp only [mulVec, dotProduct]
        exact Finset.sum_congr rfl fun j _ => by ring
      simp only [Pi.add_apply, Pi.sub_apply, Pi.zero_apply, e]
      linarith [hpq i]
    · intro hw0
      have hz : ∀ j, y (.inl j) * (if v j = 0 then (0 : ℝ) else 1) = 0 := fun j => by
        by_cases hv : v j = 0
        · simp [hv]
        · have := congrFun hw0 j
          simp only [Pi.zero_apply, mul_eq_zero, hv, or_false] at this
          simp [this]
      have : y ⬝ᵥ boundsRhs v = 0 := by
        simp only [dotProduct, Fintype.sum_sum_type, boundsRhs, Sum.elim_inl, Sum.elim_inr, mul_zero,
          Finset.sum_const_zero, add_zero]
        exact Finset.sum_eq_zero fun j _ => hz j
      linarith
    · simp only [dotProduct, neg_mul, Finset.sum_neg_distrib]
      linarith
  · rintro ⟨w, a, b, ha, hb, hw, hS, hc⟩ ⟨μ, hμ, hA⟩
    exact not_admissible_of_boundsCertificate ha hb hw hS hc hμ hA

/-! ## Activities within ranges -/

/-- The chemical potential of a species at activity `a`: `μ₀ + RT * log a`, with `RT` the gas constant
times the temperature. This is the definition of the activity relative to the standard state of potential
`μ₀`, and no further law. It is the formula of atlas-lean's `electrochemicalPotential` for a neutral
species; that module is not imported because it brings membrane cable theory with it. -/
noncomputable def potentialOfActivity (μ₀ : Fin m → ℝ) (RT : ℝ) (a : Fin m → ℝ) : Fin m → ℝ :=
  fun i => μ₀ i + RT * Real.log (a i)

/-- Activities within `[alo, ahi]` give exactly the potentials within the corresponding box. -/
theorem exists_activity_iff_exists_potential (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ)
    (μ₀ : Fin m → ℝ) {RT : ℝ} (hRT : 0 < RT) {alo ahi : Fin m → ℝ} (halo : ∀ i, 0 < alo i)
    (hle : ∀ i, alo i ≤ ahi i) :
    (∃ a : Fin m → ℝ, (∀ i, alo i ≤ a i ∧ a i ≤ ahi i) ∧ Admissible S (potentialOfActivity μ₀ RT a) v) ↔
      ∃ μ : Fin m → ℝ, (∀ i, potentialOfActivity μ₀ RT alo i ≤ μ i ∧
        μ i ≤ potentialOfActivity μ₀ RT ahi i) ∧ Admissible S μ v := by
  constructor
  · rintro ⟨a, ha, hA⟩
    refine ⟨potentialOfActivity μ₀ RT a, fun i => ⟨?_, ?_⟩, hA⟩
    · have := Real.log_le_log (halo i) (ha i).1
      simp only [potentialOfActivity]
      nlinarith
    · have := Real.log_le_log ((halo i).trans_le (ha i).1) (ha i).2
      simp only [potentialOfActivity]
      nlinarith
  · rintro ⟨μ, hμ, hA⟩
    have hpot : potentialOfActivity μ₀ RT (fun i => Real.exp ((μ i - μ₀ i) / RT)) = μ := by
      funext i
      simp only [potentialOfActivity, Real.log_exp]
      field_simp
      ring
    refine ⟨fun i => Real.exp ((μ i - μ₀ i) / RT), fun i => ⟨?_, ?_⟩, by rw [hpot]; exact hA⟩
    · have h1 := (hμ i).1
      simp only [potentialOfActivity] at h1
      rw [← Real.exp_log (halo i)]
      apply Real.exp_le_exp.2
      rw [le_div_iff₀ hRT]
      linarith
    · have h1 := (hμ i).2
      simp only [potentialOfActivity] at h1
      have hhi : 0 < ahi i := (halo i).trans_le (hle i)
      rw [← Real.exp_log hhi]
      apply Real.exp_le_exp.2
      rw [div_le_iff₀ hRT]
      linarith

/-- **Law S with activities known within ranges.** With standard potentials `μ₀`, `RT > 0` and every
activity within `[alo i, ahi i]`, a pattern of rates is admissible for no activities in the ranges exactly
when a certificate exists for the box of potentials that the ranges give
(`excludedWithin_iff_certificate`). The standard potentials, the temperature and the ranges are declared
data. -/
theorem excludedWithinActivities_iff_certificate (S : Matrix (Fin m) (Fin n) ℝ) (v : Fin n → ℝ)
    (μ₀ : Fin m → ℝ) {RT : ℝ} (hRT : 0 < RT) {alo ahi : Fin m → ℝ} (halo : ∀ i, 0 < alo i)
    (hle : ∀ i, alo i ≤ ahi i) :
    (¬ ∃ a : Fin m → ℝ, (∀ i, alo i ≤ a i ∧ a i ≤ ahi i) ∧
        Admissible S (potentialOfActivity μ₀ RT a) v) ↔
      ∃ (w : Fin n → ℝ) (a b : Fin m → ℝ), 0 ≤ a ∧ 0 ≤ b ∧
        (∀ j, 0 ≤ w j * v j ∧ (v j = 0 → w j = 0)) ∧ S *ᵥ w + a - b = 0 ∧
        ((w ≠ 0 ∧ a ⬝ᵥ potentialOfActivity μ₀ RT ahi - b ⬝ᵥ potentialOfActivity μ₀ RT alo ≤ 0) ∨
          a ⬝ᵥ potentialOfActivity μ₀ RT ahi - b ⬝ᵥ potentialOfActivity μ₀ RT alo < 0) := by
  rw [exists_activity_iff_exists_potential S v μ₀ hRT halo hle]
  refine excludedWithin_iff_certificate S v _ _ fun i => ?_
  have := Real.log_le_log (halo i) (hle i)
  simp only [potentialOfActivity]
  nlinarith

end BioCore.Laws.Direction
