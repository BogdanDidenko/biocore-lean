import BioCore.Strong.Frame
/-!
# BioCore.Strong.FrameCheck

Reading-frame arithmetic on an ILLUSTRATION (a 33-nt coding sequence; not from a publication).
-/
namespace BioCore.Strong.Check
open BioCore.Strong

/-- A 3-nt deletion from a 33-nt CDS can leave a complete 30-nt CDS. -/
example : 3 * (10 + 1) = 3 * (9 + 1) + 3 := by decide

/-- A 4-nt deletion cannot leave a complete CDS of any length. -/
example (k' : Nat) : 3 * (10 + 1) ≠ 3 * (k' + 1) + 4 := frameshift_claimed_in_frame_impossible 10 k' 4 (by decide)

end BioCore.Strong.Check
