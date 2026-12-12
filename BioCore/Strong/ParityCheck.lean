import BioCore.Strong.Parity
import BioCore.Sequence
/-!
# BioCore.Strong.ParityCheck

Parity on real material. Sequence and disulfide annotation of human serum albumin: UniProtKB P02768,
sequence version 2, release 2026_04 (CC BY 4.0), precursor numbering (609 residues; the mature chain
is 25-609). Compositions: ChEBI release 257. The disulfide annotation is data copied from the
source; the kernel checks only what follows from it.
-/
set_option maxRecDepth 100000
namespace BioCore.Strong.Check
open BioCore BioCore.Strong

/-- Human serum albumin precursor, UniProtKB P02768 (609 residues). -/
def albumin : List AA := [
  .M, .K, .W, .V, .T, .F, .I, .S, .L, .L, .F, .L, .F, .S, .S, .A, .Y, .S, .R, .G, .V, .F, .R, .R, .D, .A, .H, .K, .S, .E,
  .V, .A, .H, .R, .F, .K, .D, .L, .G, .E, .E, .N, .F, .K, .A, .L, .V, .L, .I, .A, .F, .A, .Q, .Y, .L, .Q, .Q, .C, .P, .F,
  .E, .D, .H, .V, .K, .L, .V, .N, .E, .V, .T, .E, .F, .A, .K, .T, .C, .V, .A, .D, .E, .S, .A, .E, .N, .C, .D, .K, .S, .L,
  .H, .T, .L, .F, .G, .D, .K, .L, .C, .T, .V, .A, .T, .L, .R, .E, .T, .Y, .G, .E, .M, .A, .D, .C, .C, .A, .K, .Q, .E, .P,
  .E, .R, .N, .E, .C, .F, .L, .Q, .H, .K, .D, .D, .N, .P, .N, .L, .P, .R, .L, .V, .R, .P, .E, .V, .D, .V, .M, .C, .T, .A,
  .F, .H, .D, .N, .E, .E, .T, .F, .L, .K, .K, .Y, .L, .Y, .E, .I, .A, .R, .R, .H, .P, .Y, .F, .Y, .A, .P, .E, .L, .L, .F,
  .F, .A, .K, .R, .Y, .K, .A, .A, .F, .T, .E, .C, .C, .Q, .A, .A, .D, .K, .A, .A, .C, .L, .L, .P, .K, .L, .D, .E, .L, .R,
  .D, .E, .G, .K, .A, .S, .S, .A, .K, .Q, .R, .L, .K, .C, .A, .S, .L, .Q, .K, .F, .G, .E, .R, .A, .F, .K, .A, .W, .A, .V,
  .A, .R, .L, .S, .Q, .R, .F, .P, .K, .A, .E, .F, .A, .E, .V, .S, .K, .L, .V, .T, .D, .L, .T, .K, .V, .H, .T, .E, .C, .C,
  .H, .G, .D, .L, .L, .E, .C, .A, .D, .D, .R, .A, .D, .L, .A, .K, .Y, .I, .C, .E, .N, .Q, .D, .S, .I, .S, .S, .K, .L, .K,
  .E, .C, .C, .E, .K, .P, .L, .L, .E, .K, .S, .H, .C, .I, .A, .E, .V, .E, .N, .D, .E, .M, .P, .A, .D, .L, .P, .S, .L, .A,
  .A, .D, .F, .V, .E, .S, .K, .D, .V, .C, .K, .N, .Y, .A, .E, .A, .K, .D, .V, .F, .L, .G, .M, .F, .L, .Y, .E, .Y, .A, .R,
  .R, .H, .P, .D, .Y, .S, .V, .V, .L, .L, .L, .R, .L, .A, .K, .T, .Y, .E, .T, .T, .L, .E, .K, .C, .C, .A, .A, .A, .D, .P,
  .H, .E, .C, .Y, .A, .K, .V, .F, .D, .E, .F, .K, .P, .L, .V, .E, .E, .P, .Q, .N, .L, .I, .K, .Q, .N, .C, .E, .L, .F, .E,
  .Q, .L, .G, .E, .Y, .K, .F, .Q, .N, .A, .L, .L, .V, .R, .Y, .T, .K, .K, .V, .P, .Q, .V, .S, .T, .P, .T, .L, .V, .E, .V,
  .S, .R, .N, .L, .G, .K, .V, .G, .S, .K, .C, .C, .K, .H, .P, .E, .A, .K, .R, .M, .P, .C, .A, .E, .D, .Y, .L, .S, .V, .V,
  .L, .N, .Q, .L, .C, .V, .L, .H, .E, .K, .T, .P, .V, .S, .D, .R, .V, .T, .K, .C, .C, .T, .E, .S, .L, .V, .N, .R, .R, .P,
  .C, .F, .S, .A, .L, .E, .V, .D, .E, .T, .Y, .V, .P, .K, .E, .F, .N, .A, .E, .T, .F, .T, .F, .H, .A, .D, .I, .C, .T, .L,
  .S, .E, .K, .E, .R, .Q, .I, .K, .K, .Q, .T, .A, .L, .V, .E, .L, .V, .K, .H, .K, .P, .K, .A, .T, .K, .E, .Q, .L, .K, .A,
  .V, .M, .D, .D, .F, .A, .A, .F, .V, .E, .K, .C, .C, .K, .A, .D, .D, .K, .E, .T, .C, .F, .A, .E, .E, .G, .K, .K, .L, .V,
  .A, .A, .S, .Q, .A, .A, .L, .G, .L]

/-- Positions (from 1) of the cysteines of a sequence. -/
def cysPositions : List AA → Nat → List Nat
  | [], _ => []
  | a :: t, i => if a = AA.C then i :: cysPositions t (i + 1) else cysPositions t (i + 1)

theorem albumin_length : albumin.length = 609 := by decide
theorem albumin_cysteines : (cysPositions albumin 1).length = 35 := by decide

/-- The 17 disulfide bonds annotated in UniProtKB P02768 (precursor numbering). -/
def albuminDisulfides : List (Nat × Nat) := [(77, 86), (99, 115), (114, 125), (148, 193), (192, 201), (224, 270), (269, 277), (289, 303), (302, 313), (340, 385), (384, 393), (416, 462), (461, 472), (485, 501), (500, 511), (538, 583), (582, 591)]

/-- Every annotated bond joins two cysteines of the sequence: the annotation agrees with the sequence. -/
theorem albumin_disulfides_are_cysteines :
    ∀ p ∈ albuminDisulfides, albumin.getD (p.1 - 1) AA.A = AA.C ∧ albumin.getD (p.2 - 1) AA.A = AA.C := by decide

/-- The annotated bonds cover 34 of the 35 cysteines; cysteine 58 (Cys-34 of the mature chain) is the
one left over. -/
theorem albumin_paired_and_free :
    (pairedItems albuminDisulfides ++ [58]).Perm (cysPositions albumin 1) := by decide

/-- **Refused, for any pairing whatever: "all cysteines of albumin are in disulfide bonds within the
chain".** Thirty-five is odd. -/
theorem albumin_all_cysteines_paired_impossible :
    ¬ ∃ ps : List (Nat × Nat), (pairedItems ps).Perm (cysPositions albumin 1) :=
  odd_not_all_paired _ (by decide)

/-! ## Valence parity -/

/-- Water as a graph: O bonded to two H. Carbon dioxide: C doubly bonded to two O. -/
def waterGraph : MolGraph := ⟨[8, 1, 1], [⟨0, 1, 1⟩, ⟨0, 2, 1⟩]⟩
def co2Graph : MolGraph := ⟨[6, 8, 8], [⟨0, 1, 2⟩, ⟨0, 2, 2⟩]⟩

/-- The parity condition can be met: these two graphs meet it and have the ChEBI compositions. -/
theorem water_ok : waterGraph.ParityOK valenceParity ∧ waterGraph.Realises [(1, 2), (8, 1)] := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro q; simp only [MolGraph.formula, waterGraph, List.map, amount]
  by_cases h1 : 8 = q <;> by_cases h2 : 1 = q <;> simp [h1, h2] <;> omega
theorem co2_parity_ok : co2Graph.ParityOK valenceParity := ⟨by decide, by decide⟩

/-- Glucose C6H12O6 (ChEBI:17925) is not excluded: its parity sum is even. -/
theorem glucose_parity_even : wsum valenceParity [(6, 6), (1, 12), (8, 6)] % 2 = 0 := by decide

/-- **Refused: C6H13O6 as a neutral closed-shell molecule.** No arrangement of bonds exists. -/
theorem c6h13o6_no_structure :
    ¬ ∃ g : MolGraph, g.ParityOK valenceParity ∧ g.Realises [(6, 6), (1, 13), (8, 6)] :=
  odd_valence_no_structure valenceParity _ (by decide)

/-- **Refused: C8H11N4O2 as a neutral closed-shell molecule** (it is the composition of protonated
caffeine, an ion). Mass number 195 is odd while the number of nitrogens is even. -/
theorem c8h11n4o2_no_structure :
    ¬ ∃ g : MolGraph, g.ParityOK valenceParity ∧ g.Realises [(6, 8), (1, 11), (7, 4), (8, 2)] := by
  intro hs
  have h := nitrogen_rule [(6, 8), (1, 11), (7, 4), (8, 2)] (by decide) hs
  have h1 : wsum massNumber [(6, 8), (1, 11), (7, 4), (8, 2)] % 2 = 1 := by decide
  have h2 : amount [(6, 8), (1, 11), (7, 4), (8, 2)] 7 % 2 = 0 := by decide
  omega

end BioCore.Strong.Check
