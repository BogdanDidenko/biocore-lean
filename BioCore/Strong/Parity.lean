import BioCore.Strong.Conservation
import BioCore.Strong.Masses
/-!
# BioCore.Strong.Parity

Impossibility from parity. The mathematics is proved here; nothing is assumed.

* `handshake`: in any graph, the degrees add up to twice the bonds (counted with their order).
* `odd_valence_no_structure`: a composition in which the atoms of odd-valence elements are odd in
  number has NO structure in which every atom has a degree of the parity of its element, whatever the
  bonds. (Neutral closed-shell molecules: hydrogen, nitrogen, phosphorus and the halogens are odd;
  carbon, oxygen, sulfur and silicon are even. Radicals and ions are outside the assumption.)
* `nitrogen_rule`: for such a molecule made of H, C, N, O, F, P, S, Cl, Br, I, the mass number of the
  all-light-isotope molecule is odd exactly when the number of nitrogen atoms is odd.
* `odd_not_all_paired`: an odd number of items cannot all be paired (cysteines in disulfides inside
  one chain, complementary strands, any one-to-one pairing).

Kind: 1a for the mathematics; 1b once the valence parities and the composition are supplied as data.
-/
namespace BioCore.Strong
open BioCore

/-- A bond between atoms number `a` and `b` (counted from 0) with a bond order. -/
structure Bond where
  a : Nat
  b : Nat
  order : Int

/-- Degree of atom `i`: the orders of the bonds that end at it. -/
def degree : List Bond → Nat → Int
  | [], _ => 0
  | x :: t, i => (if x.a = i then x.order else 0) + (if x.b = i then x.order else 0) + degree t i

/-- Sum of the bond orders. -/
def orders : List Bond → Int
  | [] => 0
  | x :: t => x.order + orders t

theorem isum_ind (n k : Nat) (x : Int) : isum n (fun q => if k = q then x else 0) = if k < n then x else 0 := by
  have h := isum_single n k (fun _ => 1) x
  have e : isum n (fun q => (1 : Int) * (if k = q then x else 0)) = isum n (fun q => if k = q then x else 0) :=
    isum_congr (fun q _ => by simp)
  rw [e] at h; rw [h]; simp

/-- **Handshake lemma.** The degrees add up to twice the sum of the bond orders. -/
theorem handshake (bs : List Bond) (n : Nat) (h : ∀ x ∈ bs, x.a < n ∧ x.b < n) :
    isum n (degree bs) = 2 * orders bs := by
  induction bs with
  | nil =>
    have e : isum n (degree []) = isum n (fun _ => 0) := isum_congr (fun q _ => rfl)
    rw [e, isum_zero]; rfl
  | cons x t ih =>
    have hx := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    have e : isum n (degree (x :: t))
        = isum n (fun i => ((if x.a = i then x.order else 0) + (if x.b = i then x.order else 0)) + degree t i) :=
      isum_congr (fun q _ => rfl)
    rw [e, isum_add, isum_add, isum_ind, isum_ind, ht]
    simp [hx.1, hx.2, orders]; omega

theorem isum_mod2 {n : Nat} {g h : Nat → Int} (e : ∀ i, i < n → g i % 2 = h i % 2) :
    isum n g % 2 = isum n h % 2 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have h1 := ih (fun i hi => e i (by omega))
    have h2 := e n (by omega)
    simp only [isum]; omega

/-- A molecular graph: the element of each atom, and the bonds. -/
structure MolGraph where
  atoms : List Qty
  bonds : List Bond

/-- Its composition: one of each atom. -/
def MolGraph.formula (g : MolGraph) : Formula := g.atoms.map (fun e => (e, 1))

/-- Every bond joins two atoms of the graph, and every atom has a degree of the parity that the
table `par` gives for its element. -/
def MolGraph.ParityOK (par : Qty → Int) (g : MolGraph) : Prop :=
  (∀ x ∈ g.bonds, x.a < g.atoms.length ∧ x.b < g.atoms.length) ∧
  ∀ i, i < g.atoms.length → degree g.bonds i % 2 = par (g.atoms.getD i 0) % 2

/-- The graph has the composition `f` (and no charge unless `f` has none either). -/
def MolGraph.Realises (g : MolGraph) (f : Formula) : Prop := ∀ q, amount g.formula q = amount f q

theorem wsum_atoms (w : Qty → Int) (l : List Qty) : wsum w (l.map (fun e => (e, 1))) = lsum (l.map w) := by
  induction l with
  | nil => rfl
  | cons e t ih => simp only [List.map_cons, wsum, lsum, ih]; omega

/-- In a graph with the right parities, the parity weights of the atoms add up to an even number. -/
theorem parity_sum_even (par : Qty → Int) (g : MolGraph) (h : g.ParityOK par) :
    wsum par g.formula % 2 = 0 := by
  have h1 := handshake g.bonds g.atoms.length h.1
  have h2 : isum g.atoms.length (degree g.bonds) % 2
      = isum g.atoms.length (fun i => par (g.atoms.getD i 0)) % 2 := isum_mod2 h.2
  rw [isum_getD g.atoms 0 par, ← wsum_atoms] at h2
  unfold MolGraph.formula
  omega

/-- **No structure for an odd parity sum.** If the parity weights of a composition add up to an odd
number, no graph with that composition gives every atom a degree of the right parity. -/
theorem odd_valence_no_structure (par : Qty → Int) (f : Formula) (hodd : wsum par f % 2 = 1) :
    ¬ ∃ g : MolGraph, g.ParityOK par ∧ g.Realises f := by
  intro ⟨g, hg, hr⟩
  have h1 := parity_sum_even par g hg
  have h2 : wsum par g.formula = wsum par f := wsum_congr par hr
  omega

/-- Parity of the usual valence: 1 for hydrogen, boron, nitrogen, fluorine, aluminium, phosphorus,
chlorine, bromine and iodine; 0 for carbon, oxygen, silicon, sulfur and selenium. A data table. -/
def valenceParity : Qty → Int
  | 1 => 1 | 5 => 1 | 7 => 1 | 9 => 1 | 13 => 1 | 15 => 1 | 17 => 1 | 35 => 1 | 53 => 1
  | _ => 0

theorem wsum_add (w v : Qty → Int) (f : Formula) : wsum (fun q => w q + v q) f = wsum w f + wsum v f := by
  induction f with
  | nil => rfl
  | cons hd t ih => obtain ⟨k, n⟩ := hd; simp only [wsum, ih, Int.add_mul]; omega

theorem wsum_indicator (e : Qty) (f : Formula) : wsum (fun q => if q = e then 1 else 0) f = amount f e := by
  induction f with
  | nil => rfl
  | cons hd t ih =>
    obtain ⟨k, n⟩ := hd
    simp only [wsum, amount, ih]
    by_cases h : k = e <;> simp [h]

theorem wsum_even (w : Qty → Int) (f : Formula) (h : ∀ p ∈ f, w p.1 % 2 = 0) : wsum w f % 2 = 0 := by
  induction f with
  | nil => rfl
  | cons hd t ih =>
    obtain ⟨k, n⟩ := hd
    have h1 : w k % 2 = 0 := h (k, n) (by simp)
    have h2 := ih (fun p hp => h p (by simp [hp]))
    have h3 : (w k * n) % 2 = 0 := by rw [Int.mul_emod, h1]; simp
    simp only [wsum]; omega

/-- The elements for which the nitrogen rule is stated. -/
def organicElements : List Qty := [1, 6, 7, 8, 9, 15, 16, 17, 35, 53]

/-- **Nitrogen rule.** A composition of H, C, N, O, F, P, S, Cl, Br, I that has a structure with the
usual valence parities has an odd mass number (lightest abundant isotopes) exactly when its number of
nitrogen atoms is odd. -/
theorem nitrogen_rule (f : Formula) (hel : ∀ p ∈ f, p.1 ∈ organicElements)
    (hs : ∃ g : MolGraph, g.ParityOK valenceParity ∧ g.Realises f) :
    wsum massNumber f % 2 = amount f 7 % 2 := by
  obtain ⟨g, hg, hr⟩ := hs
  have h1 := parity_sum_even valenceParity g hg
  rw [wsum_congr valenceParity hr] at h1
  have key : ∀ k ∈ organicElements, (massNumber k + valenceParity k + (if k = 7 then 1 else 0)) % 2 = 0 := by decide
  have h2 := wsum_even (fun q => massNumber q + valenceParity q + (if q = 7 then 1 else 0)) f
    (fun p hp => key p.1 (hel p hp))
  have h3 := wsum_add (fun q => massNumber q + valenceParity q) (fun q => if q = 7 then 1 else 0) f
  have h4 := wsum_add massNumber valenceParity f
  have h5 := wsum_indicator 7 f
  omega

/-! ## Pairing -/

/-- The items covered by a list of pairs. -/
def pairedItems : List (Nat × Nat) → List Nat
  | [] => []
  | (a, b) :: t => a :: b :: pairedItems t

theorem pairedItems_length (ps : List (Nat × Nat)) : (pairedItems ps).length = 2 * ps.length := by
  induction ps with
  | nil => rfl
  | cons hd t ih => obtain ⟨a, b⟩ := hd; simp only [pairedItems, List.length_cons, ih]; omega

/-- **An odd number of items cannot all be paired**, each item in exactly one pair. -/
theorem odd_not_all_paired (items : List Nat) (hodd : items.length % 2 = 1) :
    ¬ ∃ ps : List (Nat × Nat), (pairedItems ps).Perm items := by
  intro ⟨ps, hp⟩
  have h1 := hp.length_eq
  have h2 := pairedItems_length ps
  omega

end BioCore.Strong
