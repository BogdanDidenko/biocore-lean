module

public import BioCore.Data.Core
/-!
# BioCore.Data.Mass

Weighted sums of a composition, and masses in whole nano-u (1 nu = 1e-9 u), computable by the kernel.
Definitions in nano-u are in the namespace `Nano`.

* `weightedSum w f`, `weightedNet w r` : `w q` for each unit of quantity `q` in a composition or a formal sum.
* `Nano.Interval` : a printed or measured mass, as an interval in nano-u.
* `Nano.allowance E f` : `E q` for each atom of kind `q` and each unit of charge, in HALF nano-u.
* `Nano.Misses w E f I` : the interval misses the table mass by more than the allowance. Decidable.
* `Nano.Agrees` : its negation.

What a miss means is proved in `BioCore.Bridge`: for every REAL mass table within `E q / 2` nano-u of the
table `w`, the mass of `f` lies outside the interval (`exactMass_notMem_Icc_of_misses`). Nothing in this
file is a statement about true masses; it is arithmetic on the table.

No mass table is in this file. The tables and the allowances used with them are in
`BioCoreMaterial/Mass.lean`, outside the core.
-/

@[expose] public section

namespace BioCore

/-- Weighted sum of a composition: `w q` for each unit of quantity `q`. -/
def weightedSum (w : Qty → Int) : Formula → Int
  | [] => 0
  | (k, n) :: t => w k * n + weightedSum w t

/-- Weighted sum of a formal sum of species. -/
def weightedNet (w : Qty → Int) : FSum → Int
  | [] => 0
  | (c, s) :: t => c * weightedSum w s.formula + weightedNet w t

theorem weightedSum_append (w : Qty → Int) (f g : Formula) :
    weightedSum w (f ++ g) = weightedSum w f + weightedSum w g := by
  induction f with
  | nil => simp [weightedSum]
  | cons h t ih => obtain ⟨k, n⟩ := h; simp only [List.cons_append, weightedSum, ih]; omega

theorem weightedNet_append (w : Qty → Int) (a b : FSum) :
    weightedNet w (a ++ b) = weightedNet w a + weightedNet w b := by
  induction a with
  | nil => simp [weightedNet]
  | cons h t ih => obtain ⟨c, s⟩ := h; simp only [List.cons_append, weightedNet, ih]; omega

end BioCore

namespace BioCore

namespace Nano

/-- A printed or measured mass: an interval in nano-u. -/
structure Interval where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- Allowance of a formula: `E q` per atom of kind `q` (per unit charge for `q = 0`), in half nano-u. -/
def allowance (E : Qty → Int) : Formula → Int
  | [] => 0
  | (k, n) :: t => E k * (n.natAbs : Int) + allowance E t

/-- The interval misses the table mass of `f` by more than the allowance. -/
def Misses (w E : Qty → Int) (f : Formula) (I : Interval) : Prop :=
  2 * I.hi + allowance E f < 2 * weightedSum w f ∨ 2 * weightedSum w f + allowance E f < 2 * I.lo

instance (w E : Qty → Int) (f : Formula) (I : Interval) : Decidable (Misses w E f I) := by
  unfold Misses; infer_instance

/-- The interval agrees with the table mass within the allowance. -/
def Agrees (w E : Qty → Int) (f : Formula) (I : Interval) : Prop := ¬ Misses w E f I

instance (w E : Qty → Int) (f : Formula) (I : Interval) : Decidable (Agrees w E f I) := by
  unfold Agrees; infer_instance

end Nano

end BioCore
