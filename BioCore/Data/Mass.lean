module

public import BioCore.Data.Core
public import BioCore.Tables.Isotopes
/-!
# BioCore.Data.Mass

Weighted sums of a composition, and masses in whole nano-u (1 nu = 1e-9 u), computable by the kernel.
Definitions in nano-u are in the namespace `Nano`.

* `weightedSum w f`, `weightedNet w r` : `w q` for each unit of quantity `q` in a composition or a formal sum.
* `Nano.exactMass f` : the mass of the composition `f` under the library table `Nano.isoMass`.
* `nominalMass f` : its nucleon number.
* `Nano.Interval` : a printed or measured mass, as an interval in nano-u.
* `Nano.allowance E f` : `E q` for each atom of kind `q` and each unit of charge, in HALF nano-u.
* `Nano.Misses w E f I` : the interval misses the table mass by more than the allowance. Decidable.
* `Nano.Agrees` : its negation.

What a miss means is proved in `BioCore.Bridge`: for every REAL mass table within `E q / 2` nano-u of the
library table, the mass of `f` lies outside the interval (`exactMass_notMem_Icc_of_misses`). Nothing in this
file is a statement about true masses; it is arithmetic on the table.

Which allowance to use is a stated assumption about the source tables (`Nano.stdAllowance` is the default),
recorded in each use.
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

/-- Nucleon number of a composition (mass numbers of the listed isotopes; most abundant isotope for a plain
element key). -/
def nominalMass (f : Formula) : Int := weightedSum isoMassNumber f

namespace Nano

/-- Mass of a composition in nano-u under the library table. -/
def exactMass (f : Formula) : Int := weightedSum isoMass f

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

/-- Default allowance (an assumption about the source tables, stated in each use): 1 nu per atom of
hydrogen, carbon, nitrogen, oxygen, their listed heavy isotopes and per unit charge; 1000 nu per atom of
any other element. The second figure covers the differences between mass evaluations seen when the
UniProt modification masses are recomputed (largest observed: 800 nu per atom, for selenium). -/
def stdAllowance : Qty → Int
  | 0 => 2 | 1 => 2 | 6 => 2 | 7 => 2 | 8 => 2
  | 101002 => 2 | 106013 => 2 | 107015 => 2 | 108017 => 2 | 108018 => 2
  | _ => 2000

/-- Allowance for values computed by software whose mass table is not known: 500 nu (0.5 micro-u) per atom
and per unit charge. It covers element masses rounded to six decimals of a unified atomic mass unit. An
assumption about the source of a printed theoretical value, stated in each use. -/
def softAllowance : Qty → Int := fun _ => 1000

/-- Allowance that covers, for hydrogen, both the monoisotopic mass and the standard atomic weight (they
differ by 114968 nu in the `periodictable` 2.1.0 tables; 150000 nu allowed), and 1000 nu for every other
quantity. Sodium has one stable isotope, so its two values coincide. Used only for differences made of
hydrogen and sodium, where the result then holds under either mass convention. -/
def hWideAllowance : Qty → Int
  | 1 => 300000
  | _ => 2000

/-- **A mass alone excludes nothing.** Every integer mass in nano-u is the table mass of a signed
composition of hydrogen and oxygen (coefficients from the extended Euclidean algorithm on the two table
masses). Without a constraint on composition, a mass is compatible with anything. -/
theorem exists_formula_exactMass_eq (t : Int) : ∃ δ : Formula, exactMass δ = t :=
  ⟨[(1, -3543036587 * t), (8, 223243515 * t)], by
    show (1007825032 : Int) * (-3543036587 * t) + (15994914619 * (223243515 * t) + 0) = t
    omega⟩

/-- Hence any gap between an observed mass and a theoretical mass is closed by some composition change. -/
theorem exists_formula_add_exactMass_eq (base observed : Int) :
    ∃ δ : Formula, base + exactMass δ = observed := by
  obtain ⟨δ, h⟩ := exists_formula_exactMass_eq (observed - base)
  exact ⟨δ, by omega⟩

end Nano

end BioCore
