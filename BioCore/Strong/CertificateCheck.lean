import BioCore.Strong.Certificate
/-!
# BioCore.Strong.CertificateCheck

A certificate on a small real network: hexokinase (RHEA:17825), adenylate kinase (RHEA:12973, both
directions) and ATP hydrolysis (RHEA:13065), with ChEBI release 257 species. The statement is about
this network as written, for every choice of fluxes. It does not say that a cell lacks other
reactions.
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

/-- The certificate: phosphoanhydride bonds per molecule (ATP 2, ADP 1, all others 0). -/
def anhydride : Nat → Int := vec [2, 1, 0, 0, 0, 0, 0, 0]

/-- No reaction of the network gains phosphoanhydride bonds. -/
theorem no_reaction_gains : ∀ c ∈ network, ydot 8 anhydride c ≤ 0 := by decide

/-- Net synthesis of ATP: ADP + phosphate + H+ become ATP + water, everything else unchanged. -/
def atpSynthesis : Nat → Int := vec [1, -1, 0, 0, 0, 1, -1, -1]

/-- **Refused, for every choice of fluxes: this network makes ATP from ADP and phosphate.** -/
theorem network_cannot_make_atp (vs : List Int) (hv : ∀ v ∈ vs, 0 ≤ v) :
    ¬ (∀ i, i < 8 → combo (vs.zip network) i = atpSynthesis i) :=
  certificate_no_flux 8 network atpSynthesis anhydride no_reaction_gains (by decide) vs hv

/-- The network can do the opposite: one turn of ATP hydrolysis has the net effect of hydrolysis. -/
theorem network_can_hydrolyse :
    ∀ i, i < 8 → combo ([0, 0, 0, 1].zip network) i = vec [-1, 1, 0, 0, 0, -1, 1, 1] i := by decide

/-- A conserved quantity is a certificate for every network: phosphorus atoms per molecule give
exactly zero on each reaction here, as Axiom C says they must for any balanced reaction. -/
theorem phosphorus_certificate : ∀ c ∈ network, ydot 8 (vec [3, 2, 1, 0, 1, 0, 1, 0]) c = 0 := by decide

end BioCore.Strong.Check
