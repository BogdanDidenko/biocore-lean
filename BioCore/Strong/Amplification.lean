import BioCore.Strong.Principle
/-!
# BioCore.Strong.Amplification

Impossibility for template-directed copying in cycles.

**Axiom P (one copy per template per cycle).** In one cycle of a polymerase chain reaction each
strand present can serve as a template at most once, so the number of copies at most doubles. It
enters as the definition of the admissible step. Loss of copies is allowed; gain from outside is not.

* `after_cycles_le`: after `c` cycles there are at most `2 ^ c` times the starting copies.
* `fold_impossible`: an amplification above `2 ^ c`-fold in `c` cycles cannot be.

Kind: 1b (the mechanism is the assumption). Not covered: contamination, carry-over, primer-dimer
products counted as product, and any method that is not one-copy-per-template-per-cycle.
-/
namespace BioCore.Strong

/-- **Axiom P.** One cycle: the number of copies at most doubles. -/
def pcrWorld : World Nat := ⟨fun n m => m ≤ 2 * n⟩

/-- A chain of exactly `c` admissible steps. -/
inductive Steps {σ : Type} (W : World σ) : Nat → σ → σ → Prop where
  | zero (a : σ) : Steps W 0 a a
  | succ {c : Nat} {a b d : σ} : W.step a b → Steps W c b d → Steps W (c + 1) a d

/-- **After `c` cycles there are at most `2 ^ c` times the starting copies.** -/
theorem after_cycles_le {c n m : Nat} (h : Steps pcrWorld c n m) : m ≤ 2 ^ c * n := by
  induction h with
  | zero a => simp
  | @succ c a b d hs _ ih =>
    have h1 : b ≤ 2 * a := hs
    have h2 : 2 ^ c * b ≤ 2 ^ c * (2 * a) := Nat.mul_le_mul_left _ h1
    have h3 : 2 ^ c * (2 * a) = 2 ^ (c + 1) * a := by rw [Nat.pow_succ, Nat.mul_assoc]
    exact Nat.le_trans ih (h3 ▸ h2)

/-- **Refusal form.** More than `2 ^ c`-fold in `c` cycles is impossible. -/
theorem fold_impossible {c n m : Nat} (hbig : 2 ^ c * n < m) : ¬ Steps pcrWorld c n m :=
  fun h => by have := after_cycles_le h; omega

end BioCore.Strong
