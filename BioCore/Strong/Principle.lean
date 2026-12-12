import BioCore.Firing
/-!
# BioCore.Strong.Principle

The three forms of absolute impossibility, with no chemistry and no data in them.

A `World` is a set of states and a relation "one admissible step". Nothing is assumed about which
steps exist or how many kinds there are: the steps may be known or unknown. A `Chain` is any finite
sequence of admissible steps. The three theorems say when a state cannot be at the end of ANY chain:

* `impossible_of_conserved`: some quantity is the same before and after every admissible step, and
  the two states differ in it.
* `impossible_of_nondecreasing`: some quantity never goes down in an admissible step, and the
  target has less of it.
* `impossible_of_stable`: some property, once true, stays true under every admissible step; the
  start has it and the target does not.

Everything else in `BioCore.Strong` is an instance: a law of nature enters as the definition of
"admissible step", and the theorem is one of these three.
-/
namespace BioCore.Strong

/-- States and admissible single steps. -/
structure World (σ : Type) where
  step : σ → σ → Prop

/-- Any finite chain of admissible steps. -/
inductive Chain {σ : Type} (W : World σ) : σ → σ → Prop where
  | refl (a : σ) : Chain W a a
  | cons {a b c : σ} : W.step a b → Chain W b c → Chain W a c

theorem Chain.trans {σ : Type} {W : World σ} {a b c : σ} (h1 : Chain W a b) (h2 : Chain W b c) :
    Chain W a c := by
  induction h1 with
  | refl a => exact h2
  | cons hs _ ih => exact Chain.cons hs (ih h2)

/-- `I` is conserved: every admissible step leaves it unchanged. -/
def Conserved {σ α : Type} (W : World σ) (I : σ → α) : Prop := ∀ a b, W.step a b → I a = I b

theorem chain_conserves {σ α : Type} {W : World σ} {I : σ → α} (h : Conserved W I) {a b : σ}
    (c : Chain W a b) : I a = I b := by
  induction c with
  | refl a => rfl
  | cons hs _ ih => exact (h _ _ hs).trans ih

/-- **Form 1.** A state that differs in a conserved quantity is at the end of no chain. -/
theorem impossible_of_conserved {σ α : Type} {W : World σ} {I : σ → α} (h : Conserved W I) {a b : σ}
    (hne : I a ≠ I b) : ¬ Chain W a b :=
  fun c => hne (chain_conserves h c)

/-- `I` never decreases in an admissible step. -/
def NonDecreasing {σ : Type} (W : World σ) (I : σ → Int) : Prop := ∀ a b, W.step a b → I a ≤ I b

theorem chain_nondecreasing {σ : Type} {W : World σ} {I : σ → Int} (h : NonDecreasing W I) {a b : σ}
    (c : Chain W a b) : I a ≤ I b := by
  induction c with
  | refl a => exact Int.le_refl _
  | cons hs _ ih => exact Int.le_trans (h _ _ hs) ih

/-- **Form 2.** A state with less of a non-decreasing quantity is at the end of no chain. -/
theorem impossible_of_nondecreasing {σ : Type} {W : World σ} {I : σ → Int} (h : NonDecreasing W I)
    {a b : σ} (hlt : I b < I a) : ¬ Chain W a b :=
  fun c => by have := chain_nondecreasing h c; omega

/-- `P` is stable: once true, it stays true under every admissible step. -/
def Stable {σ : Type} (W : World σ) (P : σ → Prop) : Prop := ∀ a b, W.step a b → P a → P b

theorem chain_stable {σ : Type} {W : World σ} {P : σ → Prop} (h : Stable W P) {a b : σ}
    (c : Chain W a b) : P a → P b := by
  induction c with
  | refl a => exact id
  | cons hs _ ih => exact fun pa => ih (h _ _ hs pa)

/-- **Form 3.** A state without a stable property that the start has is at the end of no chain. -/
theorem impossible_of_stable {σ : Type} {W : World σ} {P : σ → Prop} (h : Stable W P) {a b : σ}
    (ha : P a) (hb : ¬ P b) : ¬ Chain W a b :=
  fun c => hb (chain_stable h c ha)

/-- A world with fewer steps reaches no more: impossibility in a larger world carries over. -/
theorem Chain.mono {σ : Type} {W V : World σ} (h : ∀ a b, W.step a b → V.step a b) {a b : σ}
    (c : Chain W a b) : Chain V a b := by
  induction c with
  | refl a => exact Chain.refl a
  | cons hs _ ih => exact Chain.cons (h _ _ hs) ih

end BioCore.Strong
