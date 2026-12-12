import BioCore.Core
/-!
# BioCore.Strong.Sums

Finite sums over `0 … n-1`, written so that the kernel can evaluate them, with the few lemmas the
other files need. Pure arithmetic; nothing here is an assumption.
-/
namespace BioCore.Strong

/-- `isum n g = g 0 + … + g (n-1)` over the integers. -/
def isum : Nat → (Nat → Int) → Int
  | 0, _ => 0
  | n + 1, g => isum n g + g n

theorem isum_congr {n : Nat} {g h : Nat → Int} (e : ∀ q, q < n → g q = h q) : isum n g = isum n h := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [isum]
    rw [ih (fun q hq => e q (by omega)), e n (by omega)]

theorem isum_add (n : Nat) (g h : Nat → Int) : isum n (fun q => g q + h q) = isum n g + isum n h := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [isum, ih]; omega

theorem isum_mul_left (n : Nat) (c : Int) (g : Nat → Int) : isum n (fun q => c * g q) = c * isum n g := by
  induction n with
  | zero => simp [isum]
  | succ n ih => simp only [isum, ih, Int.mul_add]

theorem isum_zero (n : Nat) : isum n (fun _ => 0) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [isum, ih]

/-- A sum with a single non-zero term. -/
theorem isum_single (n k : Nat) (c : Nat → Int) (x : Int) :
    isum n (fun q => c q * (if k = q then x else 0)) = if k < n then c k * x else 0 := by
  induction n with
  | zero => simp [isum]
  | succ n ih =>
    simp only [isum, ih]
    by_cases h1 : k < n
    · have h2 : k ≠ n := by omega
      have h3 : k < n + 1 := by omega
      simp [h1, h2, h3]
    · by_cases h2 : k = n
      · subst h2; simp
      · have h3 : ¬ k < n + 1 := by omega
        simp [h1, h2, h3]

/-- Peeling the first term instead of the last. -/
theorem isum_succ' (n : Nat) (g : Nat → Int) : isum (n + 1) g = g 0 + isum n (fun i => g (i + 1)) := by
  induction n with
  | zero => simp [isum]
  | succ n ih =>
    have e : isum (n + 1 + 1) g = isum (n + 1) g + g (n + 1) := rfl
    rw [e, ih]; simp only [isum]; omega

/-- Sum of a list of integers. -/
def lsum : List Int → Int
  | [] => 0
  | x :: t => x + lsum t

theorem lsum_append (a b : List Int) : lsum (a ++ b) = lsum a + lsum b := by
  induction a with
  | nil => simp [lsum]
  | cons x t ih => simp only [List.cons_append, lsum, ih]; omega

/-- Summing a function of the items of a list by position is summing over the list. -/
theorem isum_getD {α : Type} (l : List α) (d : α) (f : α → Int) :
    isum l.length (fun i => f (l.getD i d)) = lsum (l.map f) := by
  induction l with
  | nil => rfl
  | cons x t ih =>
    rw [List.length_cons, isum_succ']
    simp only [List.map_cons, lsum]
    have e : (fun i => f ((x :: t).getD (i + 1) d)) = fun i => f (t.getD i d) := by
      funext i; simp [List.getD]
    rw [e, ih]; simp [List.getD]

end BioCore.Strong
