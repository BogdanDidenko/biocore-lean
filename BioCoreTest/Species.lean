module

public import BioCore.Bridge
public import BioCore.Theory.ExactMass
public import Mathlib.LinearAlgebra.Matrix.Notation
/-!

# Tests: kernel-checked data carried to impossibility over the real numbers

Formulas and charges: ChEBI release 257 (CC BY 4.0). Every statement is about ANY chain of chemical steps
with real extents; none says that a step happens in a cell. The amounts are illustrations chosen to
exercise the theorems, not measurements. The last section proves the negation of false variants of the
same claims.
-/

@[expose] public section

namespace BioCoreTest.Species

open Matrix Relation BioCore BioCore.Bridge BioCore.Chemistry.Stoichiometry BioCore.Chemistry.Mass

def glucose : Species := ⟨"CHEBI:17925 alpha-D-glucose", [(6, 6), (1, 12), (8, 6)]⟩
def pyruvate : Species := ⟨"CHEBI:15361 pyruvate", [(6, 3), (1, 3), (8, 3), (0, -1)]⟩
def dioxygen : Species := ⟨"CHEBI:15379 dioxygen", [(8, 2)]⟩
def water : Species := ⟨"CHEBI:15377 water", [(1, 2), (8, 1)]⟩
def hydron : Species := ⟨"CHEBI:15378 hydron", [(1, 1), (0, 1)]⟩
def phosphate : Species := ⟨"CHEBI:43474 hydrogenphosphate", [(1, 1), (8, 4), (15, 1), (0, -2)]⟩

/-- Carbon-13, counted separately from carbon (`100000 + 1000 * 6 + 13`). -/
def c13 : Qty := 106013

def glucoseU13C : Species := ⟨"alpha-D-glucose, all six carbons carbon-13", [(c13, 6), (1, 12), (8, 6)]⟩
def pyruvate13C3 : Species := ⟨"pyruvate, all three carbons carbon-13", [(c13, 3), (1, 3), (8, 3), (0, -1)]⟩

/-- The declared species, in the order of the amount vectors below. -/
def sp : List Species :=
  [glucose, pyruvate, dioxygen, water, hydron, phosphate, glucoseU13C, pyruvate13C3]

/-! ## 1. A balanced reaction, over the integers and over the real numbers -/

/-- An oxidation of glucose to two pyruvate. That it is balanced is all that is claimed. -/
def toTwoPyruvate : FSum := [(-1, glucose), (-1, dioxygen), (2, pyruvate), (2, hydron), (2, water)]

theorem toTwoPyruvate_isBalanced : FSum.IsBalanced toTwoPyruvate := by decide

/-- The same reaction is balanced as a real matrix equation. -/
example : IsBalanced ((compositionMatrix toTwoPyruvate).map (Int.cast : ℤ → ℝ))
    (fun i => (coeff toTwoPyruvate i : ℝ)) :=
  isBalanced_real toTwoPyruvate_isBalanced

/-- **Its net mass is zero under every real mass table.** -/
theorem toTwoPyruvate_netMass (m : Qty → ℝ) : netMass m toTwoPyruvate = 0 :=
  netMass_eq_zero_of_isBalanced m toTwoPyruvate_isBalanced

/-! ## 2. Yield: carbon -/

/-- Everything inside the boundary: one glucose, water, oxygen and phosphate. Glucose is the only carbon. -/
def start : Fin sp.length → ℤ := ![1, 0, 10, 10, 0, 2, 0, 0]

/-- **Three pyruvate from one glucose are impossible in every admissible world, whatever else is formed.**
The carbon budget is 6; the claimed product holds 9. -/
theorem three_pyruvate_impossible {r : (Fin sp.length → ℝ) → (Fin sp.length → ℝ) → Prop}
    (hr : IsAdmissible (speciesMatrixReal sp) r) :
    ¬ ∃ b, ReflTransGen r (fun i => (start i : ℝ)) b ∧
      Observed (fun i => ((![0, 3, 0, 0, 0, 0, 0, 0] : Fin sp.length → ℤ) i : ℝ)) b :=
  not_observed_of_net_lt hr (q := 6) (by decide) (by decide)

/-- Two are within the carbon budget. -/
example : net (ofAmounts sp ![0, 2, 0, 0, 0, 0, 0, 0]) 6 ≤ net (ofAmounts sp start) 6 := by decide

/-! ## 3. Charge -/

/-- The oxidation written without its two protons, as it is often written. -/
def endNoProtons : Fin sp.length → ℤ := ![0, 2, 9, 12, 0, 2, 0, 0]
/-- The same with the two protons. -/
def endWithProtons : Fin sp.length → ℤ := ![0, 2, 9, 12, 2, 2, 0, 0]

/-- **The end state without the protons has another charge: no chain of chemical steps reaches it.** -/
theorem end_without_protons_impossible :
    ¬ ReflTransGen (ChemStep (speciesMatrixReal sp)) (fun i => (start i : ℝ))
      (fun i => (endNoProtons i : ℝ)) :=
  not_reflTransGen_of_net_ne (q := 0) (by decide)

/-- With the protons, every element and the charge agree with the start, so conservation does not
exclude it (`reflTransGen_chemStep_iff`). -/
example : ∀ q ∈ [0, 1, 6, 8, 15, c13],
    net (ofAmounts sp start) q = net (ofAmounts sp endWithProtons) q := by decide

/-! ## 4. A label: carbon-13 as a quantity of its own -/

/-- One labelled glucose and one unlabelled; natural carbon-13 is left out (a data assumption). -/
def startLabelled : Fin sp.length → ℤ := ![1, 0, 10, 10, 0, 0, 1, 0]

/-- **Three fully labelled pyruvate (nine labels) from one labelled glucose (six labels) are impossible in
every admissible world**, although the state holds enough carbon for four pyruvate. -/
theorem nine_labels_from_six_impossible {r : (Fin sp.length → ℝ) → (Fin sp.length → ℝ) → Prop}
    (hr : IsAdmissible (speciesMatrixReal sp) r) :
    ¬ ∃ b, ReflTransGen r (fun i => (startLabelled i : ℝ)) b ∧
      Observed (fun i => ((![0, 0, 0, 0, 0, 0, 0, 3] : Fin sp.length → ℤ) i : ℝ)) b :=
  not_observed_of_net_lt hr (q := c13) (by decide) (by decide)

/-- The carbon total (carbon plus carbon-13) does not exclude it: the verdict comes from the label. -/
example : net (ofAmounts sp ![0, 0, 0, 0, 0, 0, 0, 3]) c13
    ≤ net (ofAmounts sp startLabelled) 6 + net (ofAmounts sp startLabelled) c13 := by decide

/-! ## 5. A conserved total as a certificate: phosphorus -/

def atp : Species := ⟨"CHEBI:30616 ATP(4-)", [(6, 10), (1, 12), (7, 5), (8, 13), (15, 3), (0, -4)]⟩
def adp : Species := ⟨"CHEBI:456216 ADP(3-)", [(6, 10), (1, 12), (7, 5), (8, 10), (15, 2), (0, -3)]⟩
def g6p : Species := ⟨"CHEBI:61548 D-glucopyranose 6-phosphate(2-)", [(6, 6), (1, 11), (8, 9), (15, 1), (0, -2)]⟩
def glc : Species := ⟨"CHEBI:4167 D-glucopyranose", [(6, 6), (1, 12), (8, 6)]⟩

def sp2 : List Species := [atp, adp, glc, g6p, water, phosphate, hydron]

/-- Hexokinase (RHEA:17825) is balanced. -/
example : FSum.IsBalanced [(-1, glc), (-1, atp), (1, adp), (1, hydron), (1, g6p)] := by decide

/-- Demanded net effect: one glucose becomes one glucose 6-phosphate and nothing else changes. -/
def glcToG6pAlone : Fin sp2.length → ℤ := ![0, 0, -1, 1, 0, 0, 0]

/-- **Refused for every set of balanced reactions and every choice of extents: glucose becomes glucose
6-phosphate with no other net change.** The product holds a phosphorus atom that the demanded net effect
takes from nowhere. The statement does not depend on any list of reactions being complete. -/
theorem phosphorylation_needs_a_phosphorus_source {ρ : Type} [Fintype ρ]
    (N : Matrix (Fin sp2.length) ρ ℝ) (hN : ∀ j, IsBalanced (speciesMatrixReal sp2) (fun i => N i j)) :
    ¬ ∃ v : ρ → ℝ, N *ᵥ v = fun i => (glcToG6pAlone i : ℝ) := by
  refine not_exists_mulVec_eq_of_isBalanced hN (k := 15) ?_
  rw [mulVec_speciesMatrixReal]
  exact_mod_cast (by decide : net (ofAmounts sp2 glcToG6pAlone) 15 ≠ 0)

/-! ## False variants, refused

Each claim below is false; the kernel proves its negation. -/

/-- Refused: the oxidation written without its protons is balanced. -/
example : ¬ FSum.IsBalanced [(-1, glucose), (-1, dioxygen), (2, pyruvate), (2, water)] := by decide
/-- Refused: the end state without protons has the charge of the start. -/
example : net (ofAmounts sp start) 0 ≠ net (ofAmounts sp endNoProtons) 0 := by decide
/-- Refused: three pyruvate are within the carbon budget of one glucose. -/
example : ¬ (net (ofAmounts sp ![0, 3, 0, 0, 0, 0, 0, 0]) 6 ≤ net (ofAmounts sp start) 6) := by decide
/-- Refused: three fully labelled pyruvate are within the label budget of one labelled glucose. -/
example : ¬ (net (ofAmounts sp ![0, 0, 0, 0, 0, 0, 0, 3]) c13 ≤ net (ofAmounts sp startLabelled) c13) := by
  decide
/-- Refused: glucose to glucose 6-phosphate alone gains no phosphorus. -/
example : net (ofAmounts sp2 glcToG6pAlone) 15 ≠ 0 := by decide

end BioCoreTest.Species
