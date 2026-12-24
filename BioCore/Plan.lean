/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Bridge
public import BioCore.Laws.Direction
public import Mathlib.Algebra.Group.Subgroup.Lattice
public import Mathlib.Analysis.Calculus.FDeriv.Basic
public import Mathlib.Analysis.Calculus.Deriv.Basic
public import Mathlib.Topology.MetricSpace.HausdorffDistance
public import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# Planned theorems

Statements that the library does not prove yet. Each is a definition of a proposition, so the build
checks that it is well formed against the current library and nothing more: **a definition here asserts
nothing**. No theorem of the library depends on this file.

When a statement is proved, the theorem goes to its layer and the definition is removed from this file.
When a statement turns out to be false, the corrected statement replaces it and the counterexample
becomes a test.

## i. The statements

- `ReachIffExtentsUpToPool` : the whole-molecule reachability relation of the data layer against
  non-negative whole extents.
- Section 2, candidates of the priority analysis (`docs/priorities.md`): `GaugeInvariance`,
  `NetConversionDissipates`, `NetConversionRealizableIff`, `YieldCeiling`, `IntervalReconciliation`,
  `OxidationStoichiometryForced`, `IdealEquilibriumUnique`, and the closed-system statements
  `ClosedSystemGibbsAntitone`, `ClosedSystemNoReturn`, `ClosedSystemComesToRest`.

The README says for each what is known and where the difficulty is expected.

-/

@[expose] public section

namespace BioCore.Plan

open Matrix Relation BioCore BioCore.Bridge BioCore.Chemistry.Stoichiometry BioCore.Chemistry.Mass

/-! ## 1. Whole-molecule reachability against whole extents -/

/-- A change `d` of the amounts is reached by firing reactions of `L` from the start `a` enlarged by
some pool of molecules exactly when `d` is a combination of the reactions of `L` with non-negative
whole extents. A candidate for the converse of `reflTransGen_of_reach`; its right form is part of the
work. Speaks about the listed reactions. -/
def ReachIffExtentsUpToPool : Prop :=
  ∀ (L : List FSum) (sp : List Species) (a : FSum) (d : Fin sp.length → ℤ),
    (∀ r ∈ L, ∀ x ∈ r, x.2 ∈ sp) →
    ((∃ c b : FSum, (∀ x ∈ c, 0 ≤ x.1) ∧ Reach L (a ++ c) b ∧
        ∀ i, amounts sp b i = amounts sp (a ++ c) i + d i) ↔
      ∃ n : FSum → ℕ, ∀ i, d i = ∑ r ∈ L.toFinset, (n r : ℤ) * amounts sp r i)

/-! ## 2. Candidates of the priority analysis

Notation shared by this section: `m` species, `n` reactions, `S : Matrix (Fin m) (Fin n) ℝ` the
stoichiometric matrix, `A` a matrix of conserved quantities (law C for the network is `A * S = 0`),
`μ` chemical potentials, `v` reaction rates. Law S is `BioCore.Laws.Direction.Admissible`. -/

open BioCore.Laws.Direction Filter Topology

/-- **Law S does not see the potentials of the elements** (C + S). Shifting every chemical potential by a
combination of the conserved quantities of the species changes no verdict of law S. -/
def GaugeInvariance : Prop :=
  ∀ {k m n : ℕ} (A : Matrix (Fin k) (Fin m) ℝ) (S : Matrix (Fin m) (Fin n) ℝ), A * S = 0 →
    ∀ (μ : Fin m → ℝ) (lam : Fin k → ℝ) (v : Fin n → ℝ),
      Admissible S (μ + Aᵀ *ᵥ lam) v ↔ Admissible S μ v

/-- **Every running network dissipates** (S). If the rates are admissible and not all zero, the net change
`S *ᵥ v` of the amounts has a negative Gibbs energy. The network and its intermediates do not matter. -/
def NetConversionDissipates : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ),
    Admissible S μ v → v ≠ 0 → (S *ᵥ v) ⬝ᵥ μ < 0

/-- **Which net conversions can any network perform** (C + S). With the potentials known within a box, a
nonzero net change `e` is produced by some network of reactions that conserve `A`, with admissible rates,
exactly when `e` conserves `A` and its Gibbs energy can be negative in the box (`lo ≤ hi`). The right
side is one inequality: the smallest value of `e ⬝ᵥ μ` over the box. The network that attains it is the
single step `e` itself, so the content is the bound: no network, however elaborate, does more than the
one-step conversion could. -/
def NetConversionRealizableIff : Prop :=
  ∀ {k m : ℕ} (A : Matrix (Fin k) (Fin m) ℝ) (lo hi : Fin m → ℝ), (∀ i, lo i ≤ hi i) →
    ∀ e : Fin m → ℝ, e ≠ 0 →
      ((∃ (n : ℕ) (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ),
          A * S = 0 ∧ (∀ i, lo i ≤ μ i ∧ μ i ≤ hi i) ∧ Admissible S μ v ∧ S *ᵥ v = e) ↔
        A *ᵥ e = 0 ∧ ∑ i, (max (e i) 0 * lo i - max (-e i) 0 * hi i) < 0)

/-- **Ceiling on a coupled yield** (S). If a network turns over one unit of a driving conversion `d`
together with `y` units of a driven conversion `u` that goes uphill, then `y` is below the ratio of the
two Gibbs energies. Holds for every network, so for every pathway, known or not. -/
def YieldCeiling : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (μ : Fin m → ℝ) (v : Fin n → ℝ) (d u : Fin m → ℝ) (y : ℝ),
    Admissible S μ v → v ≠ 0 → S *ᵥ v = d + y • u → 0 < u ⬝ᵥ μ → y < -(d ⬝ᵥ μ) / (u ⬝ᵥ μ)

/-- **Measured intervals against linear balances** (C, and E through a heat row). Rates within
`[lo, hi]` whose balances `M *ᵥ e` lie within `[rlo, rhi]` exist exactly when no nonnegative combination
of the bounds is contradictory. With `M` the composition matrix and `rlo = rhi = 0` this is the
reconciliation of exchange rates against element balances; a row of formation enthalpies with the
measured heat as its interval adds the heat balance. Every bound is finite: an unmeasured rate needs a
wide interval. -/
def IntervalReconciliation : Prop :=
  ∀ {p m : ℕ} (M : Matrix (Fin p) (Fin m) ℝ) (rlo rhi : Fin p → ℝ) (lo hi : Fin m → ℝ),
    ((¬ ∃ e : Fin m → ℝ, (∀ i, lo i ≤ e i ∧ e i ≤ hi i) ∧
          ∀ r, rlo r ≤ (M *ᵥ e) r ∧ (M *ᵥ e) r ≤ rhi r) ↔
      ∃ (s t : Fin p → ℝ) (a b : Fin m → ℝ), 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ a ∧ 0 ≤ b ∧
        Mᵀ *ᵥ (s - t) + a - b = 0 ∧ s ⬝ᵥ rhi - t ⬝ᵥ rlo + a ⬝ᵥ hi - b ⬝ᵥ lo < 0)

/-- **Complete oxidation has one stoichiometry** (C). For a compound of carbon, hydrogen and oxygen only,
with `x`, `y` and `z` atoms of each (any real numbers here), every change of the amounts of the compound, O₂, CO₂ and
H₂O that conserves the three elements is a multiple of
`compound + (x + y/4 - z/2) O₂ → x CO₂ + (y/2) H₂O`. Rows of the matrix: C, H, O. When
`x + y/4 - z/2` is negative, O₂ is formed and not consumed. -/
def OxidationStoichiometryForced : Prop :=
  ∀ (x y z : ℝ) (e : Fin 4 → ℝ),
    (!![x, 0, 1, 0; y, 0, 0, 2; z, 2, 2, 1] *ᵥ e = 0 ↔
      ∃ a : ℝ, e = a • ![-1, -(x + y / 4 - z / 2), x, y / 2])

/-- **An ideal dilute mixture has at most one equilibrium per composition class** (S; the model
"activity equals amount" as a hypothesis, not mole fractions). Two positive compositions that differ by a combination of the reactions, both at
equilibrium for the potentials `μ₀ i + RT * log (x i)`, are equal. No rate law is assumed. -/
def IdealEquilibriumUnique : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (μ₀ : Fin m → ℝ) (RT : ℝ), 0 < RT →
    ∀ x y : Fin m → ℝ, (∀ i, 0 < x i) → (∀ i, 0 < y i) → (∃ w : Fin n → ℝ, y - x = S *ᵥ w) →
      Sᵀ *ᵥ potentialOfActivity μ₀ RT x = 0 → Sᵀ *ᵥ potentialOfActivity μ₀ RT y = 0 → x = y

/-- The linear form `d ↦ μ ⬝ᵥ d`: the derivative of a Gibbs energy whose partial derivatives are the
chemical potentials `μ`. -/
noncomputable def potentialForm {m : ℕ} (μ : Fin m → ℝ) : (Fin m → ℝ) →L[ℝ] ℝ :=
  ∑ i, μ i • ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin m => ℝ) i

/-- A closed system at fixed temperature and pressure from time `0` on, with no rate law assumed:
the amounts `c t` change only by the reactions (`S`, rates `v t`); the Gibbs energy `G` is a function of
the amounts whose partial derivatives along the trajectory are the potentials `μ`; and at every later
time the rates obey law S for the current potentials. Derivatives in time are taken from the right at
`0`. -/
structure ClosedSystem {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (G : (Fin m → ℝ) → ℝ)
    (μ : (Fin m → ℝ) → Fin m → ℝ) (c : ℝ → Fin m → ℝ) (v : ℝ → Fin n → ℝ) : Prop where
  /-- The amounts change only by the reactions. -/
  balance : ∀ t, 0 ≤ t → HasDerivWithinAt c (S *ᵥ v t) (Set.Ici 0) t
  /-- The chemical potentials are the partial derivatives of the Gibbs energy. -/
  potential : ∀ t, 0 < t → HasFDerivAt G (potentialForm (μ (c t))) (c t)
  /-- Law S at every time. -/
  direction : ∀ t, 0 < t → Admissible S (μ (c t)) (v t)
  /-- The Gibbs energy is continuous at the start. The potentials need not exist there: a species may be
  absent at time `0`. -/
  start : ContinuousWithinAt (fun t => G (c t)) (Set.Ici 0) 0

/-- **The Gibbs energy of a closed system never increases** (S + state function). -/
def ClosedSystemGibbsAntitone : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (G : (Fin m → ℝ) → ℝ) (μ : (Fin m → ℝ) → Fin m → ℝ)
    (c : ℝ → Fin m → ℝ) (v : ℝ → Fin n → ℝ), ClosedSystem S G μ c v →
    AntitoneOn (fun t => G (c t)) (Set.Ici 0)

/-- **A closed system never returns** (S + state function). If the amounts at a later time equal the
amounts at an earlier time, then no reaction ran in between and the amounts did not change between the
two times. So a closed system has no periodic behaviour. Whether and how fast an oscillation dies out is
not said here. -/
def ClosedSystemNoReturn : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (G : (Fin m → ℝ) → ℝ) (μ : (Fin m → ℝ) → Fin m → ℝ)
    (c : ℝ → Fin m → ℝ) (v : ℝ → Fin n → ℝ), ClosedSystem S G μ c v →
    ∀ t₁ t₂ : ℝ, 0 ≤ t₁ → t₁ < t₂ → c t₁ = c t₂ →
      (∀ t ∈ Set.Ioo t₁ t₂, v t = 0) ∧ ∀ t ∈ Set.Icc t₁ t₂, c t = c t₁

/-- **A closed system comes to rest** (C + S + state function). Let the rates be a continuous
function `r` of the amounts, let the amounts stay non-negative and at least `ε > 0` away from the faces
where the potentials are undefined (persistence, a hypothesis), and let some positive weights `w` (for
example the molar masses) be conserved by every reaction (law C). Then the distance from the amounts to
the set of states of that region where every rate is zero tends to zero, and that set is not empty. A
state of rest is a chemical equilibrium when no reaction is frozen (a zero rate only at zero Gibbs
energy of reaction); this is not assumed. A solution for all `t ≥ 0` is a hypothesis, and convergence to
one state is not claimed. The hypotheses hold on the whole region, not only along the trajectory,
because limit points need not lie on it. -/
def ClosedSystemComesToRest : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (G : (Fin m → ℝ) → ℝ) (μ : (Fin m → ℝ) → Fin m → ℝ)
    (r : (Fin m → ℝ) → Fin n → ℝ) (c : ℝ → Fin m → ℝ) (w : Fin m → ℝ) (ε : ℝ),
    0 < ε → (∀ i, 0 < w i) → w ᵥ* S = 0 →
    (∀ x, (∀ i, ε ≤ x i) → HasFDerivAt G (potentialForm (μ x)) x) →
    ContinuousOn μ {x | ∀ i, ε ≤ x i} → ContinuousOn r {x | ∀ i, ε ≤ x i} →
    (∀ x, (∀ i, ε ≤ x i) → Admissible S (μ x) (r x)) →
    (∀ t, 0 ≤ t → HasDerivWithinAt c (S *ᵥ r (c t)) (Set.Ici 0) t) → (∀ t, 0 ≤ t → ∀ i, ε ≤ c t i) →
    (∃ x, (∀ i, ε ≤ x i) ∧ r x = 0) ∧
      Tendsto (fun t => Metric.infDist (c t) {x | (∀ i, ε ≤ x i) ∧ r x = 0}) atTop (𝓝 0)

end BioCore.Plan
