module

public import BioCore.Laws.NetConversion
public import Mathlib.Analysis.Calculus.FDeriv.Comp
public import Mathlib.Analysis.Calculus.Deriv.Comp
public import Mathlib.Analysis.Calculus.Deriv.MeanValue
public import Mathlib.Analysis.Calculus.MeanValue
/-!
# A closed system never returns (law S and a Gibbs energy that is a function of state)

A sealed vessel at fixed temperature and pressure, with any reactions and no rate law. Assumed
(`ClosedSystem`): the amounts change only by the reactions; the Gibbs energy `G` is a function of the
amounts whose partial derivatives are the chemical potentials; every reaction that runs, runs down its
Gibbs energy (law S).

## Key results

- `ClosedSystem.gibbs_antitoneOn` : the Gibbs energy never increases.
- `ClosedSystem.no_return` : if the amounts at a later time equal the amounts at an earlier time, no
  reaction ran in between and the amounts did not change between the two times. So a closed system has
  no periodic behaviour.

Known physics. A closed system can oscillate for a while; what is excluded is exact return. Nothing is
said about how fast it settles.
-/

@[expose] public section

namespace BioCore.Laws.Direction

open Matrix Set

variable {m n : ℕ}

/-- The linear form `d ↦ μ ⬝ᵥ d`: the derivative of a Gibbs energy whose partial derivatives are the
chemical potentials `μ`. -/
noncomputable def potentialForm (μ : Fin m → ℝ) : (Fin m → ℝ) →L[ℝ] ℝ :=
  ∑ i, μ i • ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin m => ℝ) i

theorem potentialForm_apply (μ d : Fin m → ℝ) : potentialForm μ d = d ⬝ᵥ μ := by
  simp [potentialForm, dotProduct, mul_comm]

/-- A closed system at fixed temperature and pressure from time `0` on, with no rate law assumed:
the amounts `c t` change only by the reactions (`S`, rates `v t`); the Gibbs energy `G` is a function of
the amounts whose partial derivatives along the trajectory are the potentials `μ`; and at every later
time the rates obey law S for the current potentials. Derivatives in time are taken from the right at
`0`. -/
structure ClosedSystem (S : Matrix (Fin m) (Fin n) ℝ) (G : (Fin m → ℝ) → ℝ)
    (μ : (Fin m → ℝ) → Fin m → ℝ) (c : ℝ → Fin m → ℝ) (v : ℝ → Fin n → ℝ) : Prop where
  /-- The amounts change only by the reactions. -/
  balance : ∀ t, 0 ≤ t → HasDerivWithinAt c (S *ᵥ v t) (Ici 0) t
  /-- The chemical potentials are the partial derivatives of the Gibbs energy. -/
  potential : ∀ t, 0 < t → HasFDerivAt G (potentialForm (μ (c t))) (c t)
  /-- Law S at every time. -/
  direction : ∀ t, 0 < t → Admissible S (μ (c t)) (v t)
  /-- The Gibbs energy is continuous at the start. The potentials need not exist there: a species may be
  absent at time `0`. -/
  start : ContinuousWithinAt (fun t => G (c t)) (Ici 0) 0

namespace ClosedSystem

variable {S : Matrix (Fin m) (Fin n) ℝ} {G : (Fin m → ℝ) → ℝ} {μ : (Fin m → ℝ) → Fin m → ℝ}
  {c : ℝ → Fin m → ℝ} {v : ℝ → Fin n → ℝ}

/-- At a later time the amounts have a derivative: the net conversion. -/
theorem hasDerivAt_amounts (h : ClosedSystem S G μ c v) {t : ℝ} (ht : 0 < t) :
    HasDerivAt c (S *ᵥ v t) t :=
  (h.balance t ht.le).hasDerivAt (Ici_mem_nhds ht)

/-- The rate of change of the Gibbs energy is the Gibbs energy of the net conversion. -/
theorem hasDerivAt_gibbs (h : ClosedSystem S G μ c v) {t : ℝ} (ht : 0 < t) :
    HasDerivAt (fun t => G (c t)) ((S *ᵥ v t) ⬝ᵥ μ (c t)) t := by
  have := (h.potential t ht).comp_hasDerivAt t (h.hasDerivAt_amounts ht)
  rwa [potentialForm_apply] at this

/-- The Gibbs energy of the net conversion is never positive. -/
theorem dotProduct_net_nonpos (h : ClosedSystem S G μ c v) {t : ℝ} (ht : 0 < t) :
    (S *ᵥ v t) ⬝ᵥ μ (c t) ≤ 0 := by
  by_cases hv : v t = 0
  · simp [hv]
  · exact (dotProduct_net_neg (h.direction t ht) hv).le

/-- **The Gibbs energy of a closed system never increases.** -/
theorem gibbs_antitoneOn (h : ClosedSystem S G μ c v) : AntitoneOn (fun t => G (c t)) (Ici 0) := by
  refine antitoneOn_of_deriv_nonpos (convex_Ici 0) ?_ ?_ ?_
  · intro t ht
    rcases eq_or_lt_of_le (mem_Ici.mp ht) with h0 | h0
    · rw [← h0]; exact h.start
    · exact (h.hasDerivAt_gibbs h0).continuousAt.continuousWithinAt
  · intro t ht
    rw [interior_Ici] at ht
    exact (h.hasDerivAt_gibbs ht).differentiableAt.differentiableWithinAt
  · intro t ht
    rw [interior_Ici] at ht
    rw [(h.hasDerivAt_gibbs ht).deriv]
    exact h.dotProduct_net_nonpos ht

/-- **A closed system never returns.** If the amounts at a later time equal the amounts at an earlier
time, then no reaction ran in between and the amounts did not change between the two times. -/
theorem no_return (h : ClosedSystem S G μ c v) {t₁ t₂ : ℝ} (h0 : 0 ≤ t₁)
    (heq : c t₁ = c t₂) :
    (∀ t ∈ Ioo t₁ t₂, v t = 0) ∧ ∀ t ∈ Icc t₁ t₂, c t = c t₁ := by
  have hanti := h.gibbs_antitoneOn
  -- the Gibbs energy is constant between the two times
  have hconst : ∀ t ∈ Icc t₁ t₂, G (c t) = G (c t₁) := by
    intro t ht
    have ht0 : (0 : ℝ) ≤ t := h0.trans ht.1
    have h1 : G (c t) ≤ G (c t₁) := hanti (mem_Ici.mpr h0) (mem_Ici.mpr ht0) ht.1
    have h2 : G (c t₂) ≤ G (c t) := hanti (mem_Ici.mpr ht0) (mem_Ici.mpr (ht0.trans ht.2)) ht.2
    rw [← heq] at h2
    exact le_antisymm h1 h2
  -- so no reaction runs strictly in between
  have hv : ∀ t ∈ Ioo t₁ t₂, v t = 0 := by
    intro t ht
    have htpos : 0 < t := lt_of_le_of_lt h0 ht.1
    have hev : (fun s => G (c s)) =ᶠ[nhds t] fun _ => G (c t₁) := by
      filter_upwards [Ioo_mem_nhds ht.1 ht.2] with s hs using hconst s ⟨hs.1.le, hs.2.le⟩
    have hd0 : HasDerivAt (fun s => G (c s)) 0 t :=
      (hasDerivAt_const t (G (c t₁))).congr_of_eventuallyEq hev
    have hz : (S *ᵥ v t) ⬝ᵥ μ (c t) = 0 := (h.hasDerivAt_gibbs htpos).unique hd0
    by_contra hne
    exact absurd hz (dotProduct_net_neg (h.direction t htpos) hne).ne
  refine ⟨hv, ?_⟩
  -- and the amounts do not change
  have hcont : ContinuousOn c (Icc t₁ t₂) := fun t ht =>
    ((h.balance t (h0.trans ht.1)).continuousWithinAt).mono
      (fun s hs => mem_Ici.mpr (h0.trans hs.1))
  have hinner : ∀ t ∈ Ioo t₁ t₂, c t = c t₂ := by
    intro t ht
    have := constant_of_has_deriv_right_zero (f := c) (a := t) (b := t₂)
      (hcont.mono (Icc_subset_Icc_left ht.1.le))
      (fun x hx => by
        have hx' : x ∈ Ioo t₁ t₂ := ⟨lt_of_lt_of_le ht.1 hx.1, hx.2⟩
        have hd := h.hasDerivAt_amounts (lt_of_le_of_lt h0 hx'.1)
        rw [hv x hx', mulVec_zero] at hd
        exact hd.hasDerivWithinAt)
      t₂ (right_mem_Icc.mpr ht.2.le)
    exact this.symm
  intro t ht
  rcases eq_or_lt_of_le ht.1 with h1 | h1
  · rw [← h1]
  · rcases eq_or_lt_of_le ht.2 with h2 | h2
    · rw [h2, heq]
    · rw [hinner t ⟨h1, h2⟩, heq]

end ClosedSystem

end BioCore.Laws.Direction
