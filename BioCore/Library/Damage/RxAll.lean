module

public import BioCore.Library.Damage.Rx01
public import BioCore.Library.Damage.Rx02
public import BioCore.Library.Damage.Rx03
/-!
# BioCore.Library.Damage.RxAll

GENERATED. All Rhea records of the damage and repair classes that the kernel proves balanced.
-/

@[expose] public section

namespace BioCore.Damage.Rx
open BioCore BioCore.Damage

def rxAll : List FSum := list_Rx01 ++ (list_Rx02 ++ (list_Rx03))
theorem rxAll_isBalanced : ∀ r ∈ rxAll, FSum.IsBalanced r := bal_append list_Rx01_isBalanced (bal_append list_Rx02_isBalanced (list_Rx03_isBalanced))
theorem rxAll_length : rxAll.length = 894 := by decide +kernel

end BioCore.Damage.Rx
