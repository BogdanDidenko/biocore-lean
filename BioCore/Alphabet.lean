module

/-!
# BioCore.Alphabet

Names of the building blocks of the three linear polymers. They are labels: each label gets its ChEBI
species in `BioCore.Synthesis`. Nothing here says how one polymer is read from another.
-/

@[expose] public section

namespace BioCore

/-- The four deoxynucleotide units. -/
inductive DNt where | A | C | G | T
  deriving DecidableEq, Repr
/-- The four ribonucleotide units. -/
inductive RNt where | A | C | G | U
  deriving DecidableEq, Repr
/-- The 20 standard amino acids and selenocysteine (`U`). -/
inductive AA where
  | A | R | N | D | C | Q | E | G | H | I | L | K | M | F | P | S | T | W | Y | V | U
  deriving DecidableEq, Repr

end BioCore
