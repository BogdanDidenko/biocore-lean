/-!
# BioCore.Strong.Duplex

**Complementarity of a duplex.** In a fully paired double strand, every A of one strand faces a T of the
other, so the number of A on one strand equals the number of T on the other, and in the duplex
A = T and G = C (Chargaff's first rule). Kind 1a given the pairing rule as the definition of a duplex.
Boundary: fully paired, Watson-Crick pairs only; no mismatches, overhangs or modified bases.
-/
namespace BioCore.Strong

inductive Nt | A | C | G | T
  deriving DecidableEq, Repr

def Nt.comp : Nt → Nt
  | .A => .T | .T => .A | .C => .G | .G => .C

theorem Nt.comp_comp (x : Nt) : x.comp.comp = x := by cases x <;> rfl

def ncount (x : Nt) : List Nt → Nat
  | [] => 0
  | y :: t => (if y = x then 1 else 0) + ncount x t

/-- The partner strand of a fully paired duplex. -/
def partner (s : List Nt) : List Nt := s.map Nt.comp

theorem ncount_partner (x : Nt) (s : List Nt) : ncount x (partner s) = ncount x.comp s := by
  induction s with
  | nil => rfl
  | cons y t ih =>
    simp only [partner, List.map_cons, ncount] at *
    rw [ih]
    have : (y.comp = x) ↔ (y = x.comp) := by
      constructor
      · intro h; rw [← h, Nt.comp_comp]
      · intro h; rw [h, Nt.comp_comp]
    by_cases h : y = x.comp
    · simp [h, Nt.comp_comp]
    · have h2 : ¬ y.comp = x := fun e => h (this.1 e)
      simp [h, h2]

/-- **Chargaff's first rule for a fully paired duplex**: total A = total T, total G = total C. -/
theorem chargaff_duplex (s : List Nt) :
    ncount .A s + ncount .A (partner s) = ncount .T s + ncount .T (partner s) ∧
    ncount .G s + ncount .G (partner s) = ncount .C s + ncount .C (partner s) := by
  simp only [ncount_partner, Nt.comp]
  omega

/-- Refusal form: a fully paired duplex with unequal A and T totals is impossible. -/
theorem unequal_AT_duplex_impossible (s : List Nt) :
    ncount .A s + ncount .A (partner s) ≠ ncount .T s + ncount .T (partner s) + 1 := by
  have := (chargaff_duplex s).1; omega

end BioCore.Strong
