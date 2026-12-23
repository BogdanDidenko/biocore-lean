module

public import BioCoreMaterial.Tables.Masses
/-!
# BioCoreMaterial.Tables.Isotopes

GENERATED DATA (tools/gen_isotopes.py). Masses of selected heavy stable isotopes in nano-u, rounded to
the nearest integer (rounding error at most 0.5 nu per atom). An isotope of element `Z` with mass number `A`
has the quantity key `100000 + 1000 * Z + A`; the plain element key `Z` stands for the most abundant isotope
(see `Masses`).

Source: python package `periodictable` 2.1.0 (AME 2020 atomic mass evaluation, Wang et al. 2021, Chinese
Physics C 45, 030003).

These are data. The kernel checks what follows from them, not that they are the true masses.
-/

@[expose] public section

namespace BioCore

/-- Key of the isotope of element `z` with mass number `a`. -/
def isoKey (z a : Nat) : Qty := 100000 + 1000 * z + a

/-- The heavy isotopes in the table: (key, element, mass number). -/
def heavyIsotopes : List (Qty × Qty × Int) := [(101002, 1, 2), (106013, 6, 13), (107015, 7, 15), (108017, 8, 17), (108018, 8, 18), (116033, 16, 33), (116034, 16, 34)]

/-- Mass in nano-u: the heavy isotopes of the table, otherwise `Nano.monoMass`. -/
def Nano.isoMass : Qty → Int
  | 101002 => 2014101778  -- H-2
  | 106013 => 13003354835  -- C-13
  | 107015 => 15000108898  -- N-15
  | 108017 => 16999131756  -- O-17
  | 108018 => 17999159612  -- O-18
  | 116033 => 32971458909  -- S-33
  | 116034 => 33967867010  -- S-34
  | q => Nano.monoMass q

/-- Mass number: the heavy isotopes of the table, otherwise `massNumber`. -/
def isoMassNumber : Qty → Int
  | 101002 => 2  -- H-2
  | 106013 => 13  -- C-13
  | 107015 => 15  -- N-15
  | 108017 => 17  -- O-17
  | 108018 => 18  -- O-18
  | 116033 => 33  -- S-33
  | 116034 => 34  -- S-34
  | q => massNumber q

/-- The element an isotope key belongs to; an element key is its own element. -/
def elementOf : Qty → Qty
  | 101002 => 1  -- H-2
  | 106013 => 6  -- C-13
  | 107015 => 7  -- N-15
  | 108017 => 8  -- O-17
  | 108018 => 8  -- O-18
  | 116033 => 16  -- S-33
  | 116034 => 16  -- S-34
  | q => q

end BioCore
