import BioCore.Strong.All
/-!
# BioCore.Strong.MustFail.False

This file must NOT compile. Each `example` states as true a false variant that the library refuses;
`decide` reports each one as false. Five claims, five errors expected.
-/
set_option maxRecDepth 100000
namespace BioCore.Strong.Check
open BioCore BioCore.Strong

/- 1. glucose oxidation to pyruvate written without its protons is balanced -/
example : Balanced [(-1, glucose), (-1, dioxygen), (2, pyruvate), (2, water)] := by decide
/- 2. the end state without protons has the atoms and charge of the start -/
example : SameAmounts start endStateNoProtons := by decide
/- 3. an end state with one more hydron has the same mass number -/
example : wnet massNumber ((1, hydron) :: endStateWithProtons) = 872 := by decide
/- 4. the calculated mass of protonated caffeine is 195.0882 -/
example : RoundsTo4 (wsum monoMass caffeineH.formula) 1950882 13 := by decide
/- 5. glucose to glucose 6-phosphate alone gains no phosphorus -/
example : ydot 8 phosphorus glcToG6pAlone ≤ 0 := by decide

end BioCore.Strong.Check
