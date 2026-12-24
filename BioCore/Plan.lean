/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Bridge
public import BioCore.Laws.ClosedSystem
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
- `IdealEquilibriumExists` : an ideal dilute mixture has an equilibrium in every composition class
  (laws C and S).
- `ClosedSystemComesToRest` : a closed system that stays away from zero amounts approaches the states
  where no reaction runs (laws C and S and a Gibbs energy that is a function of state).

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

/-! ## 2. A closed system comes to rest

The other candidates of the priority analysis (`docs/priorities.md`) are proved: see
`Laws/NetConversion.lean`, `Laws/ClosedSystem.lean`, `Laws/IdealEquilibrium.lean`,
`Theory/Oxidation.lean`, `Theory/Reconciliation.lean`. -/

open BioCore.Laws.Direction Filter Topology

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

/-! ## 3. An ideal dilute mixture has an equilibrium in every composition class

`ideal_equilibrium_unique` (`Laws/IdealEquilibrium.lean`) says at most one. With law C the class is
bounded, and one exists. -/

/-- **An equilibrium exists in every composition class** (C + S; the model "activity equals amount" as a
hypothesis). If some positive weights (for example the molar masses) are conserved by every reaction,
then from every positive composition some combination of the reactions leads to a positive composition
at which every reaction has zero Gibbs energy. Known result (Shapiro and Shapley 1965 for the
mole-fraction form; Horn and Jackson 1972): the Gibbs energy is strictly convex on the class, its minimum
is not on the boundary, and at the minimum its gradient is orthogonal to the reactions. -/
def IdealEquilibriumExists : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (μ₀ : Fin m → ℝ) (RT : ℝ), 0 < RT →
    (∃ w : Fin m → ℝ, (∀ i, 0 < w i) ∧ w ᵥ* S = 0) →
    ∀ x : Fin m → ℝ, (∀ i, 0 < x i) →
      ∃ y : Fin m → ℝ, (∀ i, 0 < y i) ∧ (∃ u : Fin n → ℝ, y - x = S *ᵥ u) ∧
        Sᵀ *ᵥ potentialOfActivity μ₀ RT y = 0

end BioCore.Plan
