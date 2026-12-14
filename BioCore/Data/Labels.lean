module

public import BioCore.Data.Measure
/-!
# BioCore.Data.Labels

Isotope-labelled compositions, computable by the kernel. A heavy isotope is a quantity of its own
(`BioCore.Data.Isotopes`), conserved in every chemical step like an element; nuclear change is outside the
admitted steps.

* `substitute f k n` : `n` atoms of the element of isotope `k` replaced by atoms of `k`.
* `le_amount_of_substitute` : a molecule with `n` atoms of an element replaced by a heavy isotope has at
  least `n` atoms of that element. Refusal form: `not_nonneg_amount_substitute`.
* `Nano.exactMass_substitute`, `Nano.exactMass_substituteAll` : the mass shift of a labelled species is the
  sum of the isotope mass differences. Over the real numbers and every mass table:
  `BioCore.Chemistry.Mass.exactMass_append_exchange`.

Budgets of labelled atoms in every admissible world are theorems of the theory layer
(`BioCore.Chemistry.Stoichiometry.Budget`), reached from here through `BioCore.Bridge.Species`.

Not stated here, because it is not absolute: product enrichment at most input enrichment (isotope
fractionation); any statement about which positions a label can reach (it would need a declared atom map,
that is, a mechanism); statements that an organism lacks a pathway.
-/

@[expose] public section

namespace BioCore

/-- Replace `n` atoms of the element of isotope `k` by atoms of `k`. -/
def substitute (f : Formula) (k : Qty) (n : Int) : Formula := f ++ [(elementOf k, -n), (k, n)]

theorem amount_substitute (f : Formula) (k : Qty) (n : Int) (q : Qty) :
    amount (substitute f k n) q
      = amount f q + (if elementOf k = q then -n else 0) + (if k = q then n else 0) := by
  simp only [substitute, amount_append, amount]; omega

/-- The light atoms that remain cannot be fewer than none: `n` substitutions need `n` atoms. -/
theorem le_amount_of_substitute {f : Formula} {k : Qty} {n : Int} (hk : elementOf k ≠ k)
    (hval : 0 ≤ amount (substitute f k n) (elementOf k)) : n ≤ amount f (elementOf k) := by
  rw [amount_substitute] at hval
  have hk' : ¬ k = elementOf k := fun e => hk e.symm
  simp only [hk', ite_false, ite_true] at hval
  omega

/-- Refusal form: more labelled atoms than the molecule has atoms of that element. -/
theorem not_nonneg_amount_substitute {f : Formula} {k : Qty} {n : Int} (hk : elementOf k ≠ k)
    (h : amount f (elementOf k) < n) : ¬ (0 ≤ amount (substitute f k n) (elementOf k)) :=
  fun hval => by have := le_amount_of_substitute hk hval; omega

/-- Several substitutions, applied in order. -/
def substituteAll (f : Formula) : List (Qty × Int) → Formula
  | [] => f
  | (k, n) :: t => substituteAll (substitute f k n) t

namespace Nano

/-- Mass shift of one substitution, in nano-u under the library table. -/
theorem exactMass_substitute (f : Formula) (k : Qty) (n : Int) :
    exactMass (substitute f k n) = exactMass f + n * (isoMass k - isoMass (elementOf k)) := by
  simp only [exactMass, substitute, weightedSum_append, weightedSum]; grind

/-- Sum of the isotope mass differences, in nano-u. -/
def labelShift : List (Qty × Int) → Int
  | [] => 0
  | (k, n) :: t => n * (isoMass k - isoMass (elementOf k)) + labelShift t

theorem exactMass_substituteAll (f : Formula) (subs : List (Qty × Int)) :
    exactMass (substituteAll f subs) = exactMass f + labelShift subs := by
  induction subs generalizing f with
  | nil => simp [substituteAll, labelShift]
  | cons h t ih =>
    obtain ⟨k, n⟩ := h; simp only [substituteAll, labelShift, ih, exactMass_substitute]; omega

end Nano

end BioCore
