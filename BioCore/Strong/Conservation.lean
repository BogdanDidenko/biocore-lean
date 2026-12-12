import BioCore.Strong.Principle
import BioCore.Strong.Sums
/-!
# BioCore.Strong.Conservation

**Axiom C (conservation in chemical change).** A chemical step creates and destroys no atom of any
element and no charge. It enters as the definition of the admissible step of `chemWorld`: the state
changes by ANY balanced formal sum. No list of reactions is involved, so the steps may be reactions
nobody has described.

Lemmas (each for every chain of admissible steps, of any length):

* `chem_impossible`: a state with another amount of any element, or another charge, is unreachable.
* `no_library_reaches`: the same, said about every library of balanced reactions and the kernel's
  own `Reach`; `chain_of_reach`, `chain_of_reachS`, `chain_of_reachSC` connect the kernel relations.
* `weight_conserved`, `weight_impossible`: every weighted sum of the conserved quantities is
  conserved (mass number, exact mass in a fixed table, "available electrons", an isotope count).
* `wsum_congr`: a weight depends only on the composition, not on how the formula is written.
* `yield_bound`: a product cannot hold more of an element than the starting state held.

Kind: 1b. Data assumptions: the formula and charge of every species; the starting state lists
everything inside the boundary. Not covered: nuclear change; anything crossing the boundary that is
not written in the state.
-/
namespace BioCore.Strong
open BioCore

/-- **Axiom C.** The admissible chemical step: the state changes by a balanced formal sum. -/
def chemWorld : World FSum := ⟨fun a b => ∃ r, Balanced r ∧ b = a ++ r⟩

theorem chem_conserved (q : Qty) : Conserved chemWorld (fun s => net s q) := by
  intro a b h
  obtain ⟨r, hr, e⟩ := h
  subst e
  show net a q = net (a ++ r) q
  rw [net_append, hr q]; omega

/-- **No chain of chemical steps, known or unknown, changes the amount of an element or the charge.** -/
theorem chem_impossible {a b : FSum} {q : Qty} (h : net a q ≠ net b q) : ¬ Chain chemWorld a b :=
  impossible_of_conserved (chem_conserved q) h

theorem chain_of_reach {L : List FSum} (hL : ∀ r ∈ L, Balanced r) {a b : FSum} (h : Reach L a b) :
    Chain chemWorld a b := by
  induction h with
  | refl a => exact Chain.refl a
  | step r hr _ _ ih => exact Chain.cons ⟨r, hL r hr, rfl⟩ ih

theorem chain_of_reachS {L : List FSum} (hL : ∀ r ∈ L, Balanced r) {a b : FSum} (h : ReachS L a b) :
    Chain chemWorld a b :=
  chain_of_reach hL (reach_of_reachS h)

/-- The same impossibility for every library of balanced reactions, whatever it contains. -/
theorem no_library_reaches {a b : FSum} {q : Qty} (h : net a q ≠ net b q) :
    ∀ L : List FSum, (∀ r ∈ L, Balanced r) → ¬ Reach L a b :=
  fun _ hL hr => chem_impossible h (chain_of_reach hL hr)

/-! ## Weighted sums of conserved quantities -/

/-- Weight of a formula: each quantity counted with the weight `w`. -/
def wsum (w : Qty → Int) : Formula → Int
  | [] => 0
  | (k, n) :: t => w k * n + wsum w t

/-- Weight of a formal sum. -/
def wnet (w : Qty → Int) : FSum → Int
  | [] => 0
  | (c, s) :: t => c * wsum w s.formula + wnet w t

theorem wnet_append (w : Qty → Int) (a b : FSum) : wnet w (a ++ b) = wnet w a + wnet w b := by
  induction a with
  | nil => simp [wnet]
  | cons h t ih => obtain ⟨c, s⟩ := h; simp only [List.cons_append, wnet, ih]; omega

/-- A number larger than every member of a list. -/
def bnd : List Nat → Nat
  | [] => 0
  | k :: t => max (k + 1) (bnd t)

theorem lt_bnd {l : List Nat} {k : Nat} (h : k ∈ l) : k < bnd l := by
  induction l with
  | nil => cases h
  | cons x t ih =>
    simp only [bnd]
    cases h with
    | head => omega
    | tail _ m => have := ih m; omega

theorem wsum_eq (w : Qty → Int) (f : Formula) (n : Nat) (h : ∀ p ∈ f, p.1 < n) :
    wsum w f = isum n (fun q => w q * amount f q) := by
  induction f with
  | nil =>
    have e : isum n (fun q => w q * amount [] q) = isum n (fun _ => 0) :=
      isum_congr (fun q _ => by simp [amount])
    rw [e, isum_zero]; rfl
  | cons hd t ih =>
    obtain ⟨k, x⟩ := hd
    have hk : k < n := h (k, x) (by simp)
    have ht : ∀ p ∈ t, p.1 < n := fun p hp => h p (by simp [hp])
    have e : isum n (fun q => w q * amount ((k, x) :: t) q)
        = isum n (fun q => w q * (if k = q then x else 0) + w q * amount t q) :=
      isum_congr (fun q _ => by simp only [amount, Int.mul_add])
    rw [e, isum_add, isum_single, ← ih ht]
    simp [wsum, hk]

theorem wnet_eq (w : Qty → Int) (r : FSum) (n : Nat) (h : ∀ q ∈ keys r, q < n) :
    wnet w r = isum n (fun q => w q * net r q) := by
  induction r with
  | nil =>
    have e : isum n (fun q => w q * net [] q) = isum n (fun _ => 0) :=
      isum_congr (fun q _ => by simp [net])
    rw [e, isum_zero]; rfl
  | cons hd t ih =>
    obtain ⟨c, s⟩ := hd
    have hs : ∀ p ∈ s.formula, p.1 < n := by
      intro p hp
      apply h
      simp only [keys, List.mem_append]
      exact Or.inl (List.mem_map_of_mem hp)
    have ht : ∀ q ∈ keys t, q < n := by
      intro q hq
      apply h
      simp only [keys, List.mem_append]
      exact Or.inr hq
    have e : isum n (fun q => w q * net ((c, s) :: t) q)
        = isum n (fun q => c * (w q * amount s.formula q) + w q * net t q) :=
      isum_congr (fun q _ => by
        simp only [net, Int.mul_add]
        rw [Int.mul_left_comm])
    rw [e, isum_add, isum_mul_left, ← wsum_eq w s.formula n hs, ← ih ht]
    rfl

/-- **Every weighted sum of the conserved quantities nets to zero in a balanced reaction.** -/
theorem wnet_balanced (w : Qty → Int) {r : FSum} (h : Balanced r) : wnet w r = 0 := by
  rw [wnet_eq w r (bnd (keys r)) (fun q hq => lt_bnd hq)]
  have e : isum (bnd (keys r)) (fun q => w q * net r q) = isum (bnd (keys r)) (fun _ => 0) :=
    isum_congr (fun q _ => by rw [h q]; simp)
  rw [e, isum_zero]

theorem weight_conserved (w : Qty → Int) : Conserved chemWorld (wnet w) := by
  intro a b h
  obtain ⟨r, hr, e⟩ := h
  subst e
  rw [wnet_append, wnet_balanced w hr]; omega

/-- **No chain of chemical steps changes a weighted sum of the conserved quantities.** -/
theorem weight_impossible (w : Qty → Int) {a b : FSum} (h : wnet w a ≠ wnet w b) :
    ¬ Chain chemWorld a b :=
  impossible_of_conserved (weight_conserved w) h

/-- A weight depends only on the composition: two ways of writing one composition weigh the same. -/
theorem wsum_congr (w : Qty → Int) {f g : Formula} (h : ∀ q, amount f q = amount g q) :
    wsum w f = wsum w g := by
  have hf : ∀ p ∈ f, p.1 < bnd (fkeys f ++ fkeys g) :=
    fun p hp => lt_bnd (List.mem_append.mpr (Or.inl (List.mem_map_of_mem hp)))
  have hg : ∀ p ∈ g, p.1 < bnd (fkeys f ++ fkeys g) :=
    fun p hp => lt_bnd (List.mem_append.mpr (Or.inr (List.mem_map_of_mem hp)))
  rw [wsum_eq w f _ hf, wsum_eq w g _ hg]
  exact isum_congr (fun q _ => by rw [h q])

/-! ## Yield -/

/-- A state written with non-negative molecule numbers, in which no species has a negative amount of
the quantity `e`. -/
def NonNeg (e : Qty) (b : FSum) : Prop := ∀ x ∈ b, 0 ≤ x.1 ∧ 0 ≤ amount x.2.formula e

instance (e : Qty) (b : FSum) : Decidable (NonNeg e b) := by unfold NonNeg; infer_instance

theorem net_nonneg {e : Qty} {b : FSum} (h : NonNeg e b) : 0 ≤ net b e := by
  induction b with
  | nil => simp [net]
  | cons hd t ih =>
    obtain ⟨c, s⟩ := hd
    have h1 : 0 ≤ c ∧ 0 ≤ amount s.formula e := h (c, s) (by simp)
    have h2 := ih (fun x hx => h x (by simp [hx]))
    have h3 := Int.mul_nonneg h1.1 h1.2
    simp only [net]; omega

/-- What one entry of a state holds of `e` is at most what the whole state holds. -/
theorem part_le_net {e : Qty} {b : FSum} (h : NonNeg e b) {c : Int} {P : Species} (m : (c, P) ∈ b) :
    c * amount P.formula e ≤ net b e := by
  induction b with
  | nil => cases m
  | cons hd t ih =>
    obtain ⟨c', s⟩ := hd
    have ht : NonNeg e t := fun x hx => h x (by simp [hx])
    simp only [net]
    cases m with
    | head => have := net_nonneg ht; omega
    | tail _ m' =>
      have h1 : 0 ≤ c' ∧ 0 ≤ amount s.formula e := h (c', s) (by simp)
      have h3 := Int.mul_nonneg h1.1 h1.2
      have := ih ht m'; omega

/-- **Yield bound.** After any chain of chemical steps, `c` molecules of a product hold no more of
the quantity `e` than the starting state held. -/
theorem yield_bound {a b : FSum} {e : Qty} (ch : Chain chemWorld a b) (h : NonNeg e b) {c : Int}
    {P : Species} (m : (c, P) ∈ b) : c * amount P.formula e ≤ net a e := by
  have h1 := part_le_net h m
  have h2 : net a e = net b e := chain_conserves (chem_conserved e) ch
  omega

end BioCore.Strong
