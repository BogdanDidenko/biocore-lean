/-!
# BioCore.Strong.Dimension

Impossibility from dimensions.

**Axiom D (dimensional homogeneity).** Two quantities can be equal, or be added, only if they have
the same dimension. The reason is proved below (`differ_then_some_unit_change_separates`): if the
dimensions differ, there is a change of units under which the two numbers change by different
factors, so an equality that held in one system of units fails in another.

* `Dim`: exponents of length, mass, time and amount of substance.
* `QExpr`, `QExpr.dim`: products, quotients and sums of named quantities; a sum has a dimension only
  if both terms have the same one.
* `Admissible`: an equation whose two sides have one and the same dimension. Decidable.
* `add_needs_same`: a sum that has a dimension forces both terms to have it.

Kind: 1c (the equation or the reported constant is the formal object).
Data assumptions: the dimension assigned to each named quantity.
-/
namespace BioCore.Strong

/-- Exponents of the base dimensions. -/
structure Dim where
  length : Int
  mass : Int
  time : Int
  amount : Int
  deriving DecidableEq, Repr

def Dim.one : Dim := ⟨0, 0, 0, 0⟩
def Dim.mul (a b : Dim) : Dim := ⟨a.length + b.length, a.mass + b.mass, a.time + b.time, a.amount + b.amount⟩
def Dim.div (a b : Dim) : Dim := ⟨a.length - b.length, a.mass - b.mass, a.time - b.time, a.amount - b.amount⟩

/-- Change of the logarithm of the numerical value of a quantity of dimension `d` when each base unit
is made smaller by the factor whose logarithm is given in `l`. -/
def Dim.shift (d l : Dim) : Int := d.length * l.length + d.mass * l.mass + d.time * l.time + d.amount * l.amount

/-- **Different dimensions are separated by some change of units.** -/
theorem differ_then_some_unit_change_separates (a b : Dim) (h : a ≠ b) : ∃ l : Dim, a.shift l ≠ b.shift l := by
  obtain ⟨a1, a2, a3, a4⟩ := a
  obtain ⟨b1, b2, b3, b4⟩ := b
  by_cases h1 : a1 = b1
  · by_cases h2 : a2 = b2
    · by_cases h3 : a3 = b3
      · by_cases h4 : a4 = b4
        · exact absurd (by rw [h1, h2, h3, h4]) h
        · exact ⟨⟨0, 0, 0, 1⟩, by simp [Dim.shift]; exact h4⟩
      · exact ⟨⟨0, 0, 1, 0⟩, by simp [Dim.shift]; exact h3⟩
    · exact ⟨⟨0, 1, 0, 0⟩, by simp [Dim.shift]; exact h2⟩
  · exact ⟨⟨1, 0, 0, 0⟩, by simp [Dim.shift]; exact h1⟩

/-- Equal dimensions change alike under every change of units. -/
theorem same_dim_same_shift (a b : Dim) (h : a = b) (l : Dim) : a.shift l = b.shift l := by rw [h]

/-- Expressions over named quantities. -/
inductive QExpr where
  | atom (name : String) (d : Dim)
  | mul (a b : QExpr)
  | div (a b : QExpr)
  | add (a b : QExpr)

/-- The dimension of an expression, if it has one. -/
def QExpr.dim : QExpr → Option Dim
  | .atom _ d => some d
  | .mul a b => match a.dim, b.dim with
    | some x, some y => some (x.mul y)
    | _, _ => none
  | .div a b => match a.dim, b.dim with
    | some x, some y => some (x.div y)
    | _, _ => none
  | .add a b => match a.dim, b.dim with
    | some x, some y => if x = y then some x else none
    | _, _ => none

/-- **Axiom D.** An equation is admissible when both sides have one and the same dimension. -/
def Admissible (lhs rhs : QExpr) : Prop := lhs.dim.isSome = true ∧ lhs.dim = rhs.dim

instance (lhs rhs : QExpr) : Decidable (Admissible lhs rhs) := by unfold Admissible; infer_instance

/-- A sum that has a dimension forces both of its terms to have that dimension. -/
theorem add_needs_same (a b : QExpr) (d : Dim) (h : (QExpr.add a b).dim = some d) :
    a.dim = some d ∧ b.dim = some d := by
  simp only [QExpr.dim] at h
  cases ha : a.dim with
  | none => simp [ha] at h
  | some x =>
    cases hb : b.dim with
    | none => simp [ha, hb] at h
    | some y =>
      simp only [ha, hb] at h
      by_cases e : x = y
      · simp only [e, ite_true, Option.some.injEq] at h
        subst h; subst e; exact ⟨rfl, rfl⟩
      · simp [e] at h

/-- Common dimensions. -/
def Dim.conc : Dim := ⟨-3, 0, 0, 1⟩          -- amount per volume (mol per litre)
def Dim.perTime : Dim := ⟨0, 0, -1, 0⟩       -- per second
def Dim.rate : Dim := ⟨-3, 0, -1, 1⟩         -- concentration per time
def Dim.massConc : Dim := ⟨-3, 1, 0, 0⟩      -- mass per volume

end BioCore.Strong
