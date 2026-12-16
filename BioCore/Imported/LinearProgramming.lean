module

public import MathlibExt.Analysis.Convex.LinearProgrammingDuality

/-!
# Imported: linear-programming duality

Source: atlas-lean, commit 2e04be2, `MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean`.

Used: `Matrix.exists_nonneg_mulVec_eq_iff` (Farkas' lemma, equality form, over `ℝ` with `Fin` indices),
through the bridge in `BioCore/Theory/Farkas.lean`. Planned: `Matrix.exists_nonneg_mulVec_le_iff`.

Classification: mathematics.
-/

@[expose] public section
