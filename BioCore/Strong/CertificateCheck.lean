import BioCore.Strong.Certificate
/-!
# BioCore.Strong.CertificateCheck

A conserved quantity used as a certificate, on real species: hexokinase (RHEA:17825), adenylate kinase
(RHEA:12973, both directions) and ATP hydrolysis (RHEA:13065), with ChEBI release 257 formulas.

The certificate is the number of phosphorus atoms per molecule. Axiom C makes it zero on every balanced
reaction, listed or not, so the refusal below does not depend on the four reactions being all there is;
they are only the example on which the arithmetic is shown.
-/
namespace BioCore.Strong.Check
open BioCore BioCore.Strong

def atp : Species := ⟨"CHEBI:30616 ATP(4-)", [(6, 10), (1, 12), (7, 5), (8, 13), (15, 3), (0, -4)]⟩
def adp : Species := ⟨"CHEBI:456216 ADP(3-)", [(6, 10), (1, 12), (7, 5), (8, 10), (15, 2), (0, -3)]⟩
def amp : Species := ⟨"CHEBI:456215 adenosine 5'-monophosphate(2-)", [(6, 10), (1, 12), (7, 5), (8, 7), (15, 1), (0, -2)]⟩
def glc : Species := ⟨"CHEBI:4167 D-glucopyranose", [(6, 6), (1, 12), (8, 6)]⟩
def g6p : Species := ⟨"CHEBI:61548 D-glucopyranose 6-phosphate(2-)", [(6, 6), (1, 11), (8, 9), (15, 1), (0, -2)]⟩
def h2o : Species := ⟨"CHEBI:15377 water", [(1, 2), (8, 1)]⟩
def pi : Species := ⟨"CHEBI:43474 hydrogenphosphate", [(1, 1), (8, 4), (15, 1), (0, -2)]⟩
def hplus : Species := ⟨"CHEBI:15378 hydron", [(1, 1), (0, 1)]⟩

/-- The species of the network, in the order of the vectors below. -/
def speciesList : List Species := [atp, adp, amp, glc, g6p, h2o, pi, hplus]

def hexokinase : FSum := [(-1, glc), (-1, atp), (1, adp), (1, hplus), (1, g6p)]
def adenylateKinase : FSum := [(-1, amp), (-1, atp), (2, adp)]
def adenylateKinaseBack : FSum := scale (-1) adenylateKinase
def atpHydrolysis : FSum := [(-1, h2o), (-1, atp), (1, adp), (1, hplus), (1, pi)]

theorem network_balanced :
    Balanced hexokinase ∧ Balanced adenylateKinase ∧ Balanced adenylateKinaseBack ∧ Balanced atpHydrolysis := by decide

/-- The network as columns. -/
def network : List (Nat → Int) :=
  [column speciesList hexokinase, column speciesList adenylateKinase,
   column speciesList adenylateKinaseBack, column speciesList atpHydrolysis]

/-- Phosphorus atoms per molecule, in the order of `speciesList`. -/
def phosphorus : Nat → Int := vec [3, 2, 1, 0, 1, 0, 1, 0]

/-- Phosphorus gives exactly zero on each reaction, as Axiom C says it must for any balanced reaction. -/
theorem phosphorus_certificate : ∀ c ∈ network, ydot 8 phosphorus c = 0 := by decide

/-- Demanded net effect: one glucose becomes one glucose 6-phosphate and nothing else changes. -/
def glcToG6pAlone : Nat → Int := vec [0, 0, 0, -1, 1, 0, 0, 0]

/-- **Refused, for every choice of fluxes: glucose becomes glucose 6-phosphate with no other net change.**
The product holds a phosphorus atom that the demanded net effect takes from nowhere. -/
theorem phosphorylation_needs_a_phosphorus_source (vs : List Int) (hv : ∀ v ∈ vs, 0 ≤ v) :
    ¬ (∀ i, i < 8 → combo (vs.zip network) i = glcToG6pAlone i) :=
  certificate_no_flux 8 network glcToG6pAlone phosphorus (by decide) (by decide) vs hv

end BioCore.Strong.Check
