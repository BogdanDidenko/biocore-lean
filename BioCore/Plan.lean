/-
Copyright (c) 2026 Bogdan Didenko. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import BioCore.Bridge
public import BioCore.Theory.Budget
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
- `ClosedSystemComesToRest` : a closed system that stays away from zero amounts approaches the states
  where no reaction runs (laws C and S and a Gibbs energy that is a function of state).
- `YieldCeilingByElectronBalance` : with no oxidant among the species, the products observed hold at
  most the available electrons of the start, for every pathway (law C).
- `KineticModelConsistentIffCycles` : a kinetic model that declares a Haldane ratio for each reaction
  obeys law S for some standard potentials exactly when every cycle sums the logarithms of the ratios to
  zero (laws S and E).
- `OxidisedMassInCarbonDioxideRange` : in a complete oxidation, the oxygen atoms of the compound that
  leave in CO₂ can number anything between two bounds and nothing else; conservation fixes where the
  carbon and the hydrogen go and leaves the oxygen open (law C).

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

/-! ## 3. A ceiling on a yield from the balance of available electrons -/

/-- **A ceiling on a yield from the balance of available electrons** (C). Let `w` weigh the conserved
quantities so that no species of the list, present at the start or not, has a negative weighted total
`(w ᵥ* A) i`: for the degree of reduction, 4 per carbon, 1 per hydrogen, -2 per oxygen, -3 per nitrogen
and -1 per unit of charge, this says that no oxidant such as O₂ is among the species, and CO₂, H₂O, NH₃
and H⁺ count zero. Then in every admissible world the products observed next to an unknown remainder
hold at most the weighted total of the start. In particular, when every species of the start other than
a substrate `s` has weight zero or amount zero (a second reduced substrate is excluded), the amount `y`
of a product `q` of positive weight is at most the amount of `s` times the ratio of the two weights: at
most 2 ethanol or 24/14 succinic acid per glucose. This is an upper bound on an amount; that it is
attained is not claimed, and the yield as a ratio needs a positive amount of `s`. The bound uses
conservation only and holds whatever the steps of the world are. Known result: the degree-of-reduction
balance of fermentation (Erickson, Minkevich and Eroshin 1978; Roels 1980). -/
def YieldCeilingByElectronBalance : Prop :=
  ∀ {k m : ℕ} (A : Matrix (Fin k) (Fin m) ℝ) (r : (Fin m → ℝ) → (Fin m → ℝ) → Prop) (w : Fin k → ℝ),
    IsAdmissible A r → (∀ i, 0 ≤ (w ᵥ* A) i) →
    ∀ a b : Fin m → ℝ, ReflTransGen r a b →
      (∀ p, Observed p b → (w ᵥ* A) ⬝ᵥ p ≤ (w ᵥ* A) ⬝ᵥ a) ∧
      ∀ (s q : Fin m) (y : ℝ), 0 < (w ᵥ* A) q → (∀ i, i ≠ s → (w ᵥ* A) i = 0 ∨ a i = 0) →
        Observed (Pi.single q y) b → y ≤ a s * (w ᵥ* A) s / (w ᵥ* A) q

/-! ## 4. A kinetic model is consistent with law S exactly when its cycles close -/

/-- **A kinetic model is consistent with law S exactly when its cycles close** (S + E; the model
"activity equals amount" as a hypothesis). A model declares for each listed reaction `j` a positive
number `H j`, its Haldane ratio, and a rate `v c j` at the amounts `c`. At all positive amounts the rate
is positive exactly while the logarithm of the reaction quotient, `(Sᵀ *ᵥ log c) j`, is below `log (H j)`,
and negative exactly while it is above; no formula for the rate is assumed, and only its sign is used.
Then standard potentials `μ₀` for which the rates are admissible at all positive amounts exist exactly
when every cycle `w` of the reactions has `∑ j, w j * log (H j) = 0`. A cycle is any `w` with
`S *ᵥ w = 0`, with coefficients of either sign; one with a nonzero sum is the certificate. The statement
judges a declared model: it does not say that any rate law holds, and it speaks about the listed
reactions. Every species is a row of `S`: a model that holds a species fixed from outside is not covered
as it stands. A reaction declared irreversible has no ratio and does not satisfy the sign condition. A
reaction whose column is zero must have `H j = 1`. The hypothesis `0 < H j` keeps the logarithm
meaningful; the proof does not need it. Known result: the Haldane relations and the Wegscheider
conditions for kinetic models (Ederer and Gilles 2007; Liebermeister and Klipp 2006). -/
def KineticModelConsistentIffCycles : Prop :=
  ∀ {m n : ℕ} (S : Matrix (Fin m) (Fin n) ℝ) (H : Fin n → ℝ) (v : (Fin m → ℝ) → Fin n → ℝ) (RT : ℝ),
    0 < RT → (∀ j, 0 < H j) →
    (∀ c : Fin m → ℝ, (∀ i, 0 < c i) → ∀ j,
      (0 < v c j ↔ (Sᵀ *ᵥ fun i => Real.log (c i)) j < Real.log (H j)) ∧
      (v c j < 0 ↔ Real.log (H j) < (Sᵀ *ᵥ fun i => Real.log (c i)) j)) →
    ((∃ μ₀ : Fin m → ℝ, ∀ c : Fin m → ℝ, (∀ i, 0 < c i) →
        Admissible S (potentialOfActivity μ₀ RT c) (v c)) ↔
      ∀ w : Fin n → ℝ, S *ᵥ w = 0 → ∑ j, w j * Real.log (H j) = 0)

/-! ## 5. Where the oxygen of an oxidised compound can go -/

/-- **Where the oxygen of an oxidised compound can go** (C). A compound of `x` carbon, `y` hydrogen and
`z` oxygen atoms is oxidised completely, and its own oxygen is followed as a separate conserved quantity
(a label). Columns: the compound, O₂, CO₂ with no, one and two labelled oxygens, H₂O, labelled H₂O. Rows:
C, H, unlabelled O, labelled O. One unit of the compound is consumed and the five products are formed,
not consumed; O₂ may go either way. Then the number `L` of labelled oxygen atoms that leave in CO₂ can
be any number from `max 0 (z - y / 2)` to `min z (2 * x)`, and no other. All carbon of the compound
leaves in CO₂ and all its hydrogen in water whatever the pathway, so the mass of the compound's atoms
that leaves in CO₂ is `x * m_C + L * m_O`: conservation gives a range for it, both ends attained, and
does not give the value. For the fat C₅₅H₁₀₄O₆ and masses 12, 1 and 16 the range is 660 to 756 of 860.
The statement uses conservation only and holds whatever the steps are. It follows the atoms of the
compound, not exchange of oxygen between CO₂ and water after they are formed, which changes where a label
is found and is outside the columns. The amounts are real numbers. No hypothesis on `x`, `y`, `z` is
needed: when the range is empty no such change exists. Source of the question: Meerman and Brown 2014,
who give 84 % of the mass of this fat as leaving in CO₂ from a measured share of the oxygen. -/
def OxidisedMassInCarbonDioxideRange : Prop :=
  ∀ x y z L : ℝ,
    (∃ e : Fin 7 → ℝ,
        !![x, 0, 1, 1, 1, 0, 0; y, 0, 0, 0, 0, 2, 2; 0, 2, 2, 1, 0, 1, 0; z, 0, 0, 1, 2, 0, 1] *ᵥ e = 0 ∧
          e 0 = -1 ∧ (∀ i, 2 ≤ i → 0 ≤ e i) ∧ e 3 + 2 * e 4 = L) ↔
      max 0 (z - y / 2) ≤ L ∧ L ≤ min z (2 * x)

end BioCore.Plan
