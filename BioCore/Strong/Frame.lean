/-!
# BioCore.Strong.Frame

**Reading-frame arithmetic.** A coding sequence that decodes completely has length `3 (k + 1)`
(`decode_length` in `Code`). If a deletion, insertion or exon skip changes its length by `d`
nucleotides and the result still decodes completely, then `3` divides `d`.
Kind 1b with Axiom G (the code reads triplets). Boundary: one reading frame, no ribosomal frameshifting
or editing.
-/
namespace BioCore.Strong

/-- Deletion of `d` nucleotides from a complete CDS leaves a complete CDS only if `3 ∣ d`. -/
theorem in_frame_deletion (k k' d : Nat) (h : 3 * (k + 1) = 3 * (k' + 1) + d) : d % 3 = 0 := by omega

/-- Insertion of `d` nucleotides into a complete CDS leaves a complete CDS only if `3 ∣ d`. -/
theorem in_frame_insertion (k k' d : Nat) (h : 3 * (k + 1) + d = 3 * (k' + 1)) : d % 3 = 0 := by omega

/-- Refusal form: "a deletion of `d` nucleotides with `d` not a multiple of three, which leaves the
protein intact apart from the deleted residues" is impossible. -/
theorem frameshift_claimed_in_frame_impossible (k k' d : Nat) (hd : d % 3 ≠ 0) :
    3 * (k + 1) ≠ 3 * (k' + 1) + d := by omega

/-- The number of residues lost by an in-frame deletion of `d` nucleotides is `d / 3`. -/
theorem residues_lost (k k' d : Nat) (h : 3 * (k + 1) = 3 * (k' + 1) + d) : k = k' + d / 3 := by omega

end BioCore.Strong
