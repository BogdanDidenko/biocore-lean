/-!
# BioCore.Strong.Topology

**Membrane-crossing parity.** A chain that crosses one membrane `n` times, each crossing taking it from
one side to the other, ends on the side it started on exactly when `n` is even.

Boundary: one membrane; each transmembrane segment crosses it once; re-entrant (intramembrane) segments
do not cross and are not counted. Kind 1a; used on an annotation (kind 1c).
-/
namespace BioCore.Strong

inductive Side | inside | outside
  deriving DecidableEq, Repr

def Side.flip : Side → Side
  | .inside => .outside
  | .outside => .inside

/-- Side after `n` crossings. -/
def Side.after (s : Side) : Nat → Side
  | 0 => s
  | n + 1 => (s.after n).flip

theorem Side.flip_flip (s : Side) : s.flip.flip = s := by cases s <;> rfl
theorem Side.flip_ne (s : Side) : s.flip ≠ s := by cases s <;> decide

theorem Side.after_parity (s : Side) (n : Nat) : s.after n = if n % 2 = 0 then s else s.flip := by
  induction n with
  | zero => simp [Side.after]
  | succ n ih =>
    simp only [Side.after, ih]
    by_cases h : n % 2 = 0
    · have : (n + 1) % 2 ≠ 0 := by omega
      simp [h, this]
    · have : (n + 1) % 2 = 0 := by omega
      simp [h, this, Side.flip_flip]

/-- **The two termini are on the same side if and only if the number of crossings is even.** -/
theorem termini_same_side_iff (s : Side) (n : Nat) : s.after n = s ↔ n % 2 = 0 := by
  rw [Side.after_parity]
  by_cases h : n % 2 = 0
  · simp [h]
  · simp [h, Side.flip_ne]

/-- Refusal form: an odd number of crossings with both ends on one side is impossible. -/
theorem odd_crossings_same_side_impossible (s : Side) (n : Nat) (h : n % 2 = 1) : s.after n ≠ s := by
  intro e; have := (termini_same_side_iff s n).1 e; omega

/-- A topology annotation: the sides of the domains between crossings, in chain order. It is
consistent when each next domain is on the other side. -/
def alternates : List Side → Bool
  | a :: b :: t => decide (b = a.flip) && alternates (b :: t)
  | _ => true

end BioCore.Strong
