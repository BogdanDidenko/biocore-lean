module

public import MathlibExt.Analysis.Convex.LinearProgrammingDuality

/-!
# Imported: linear-programming duality

Source: atlas-lean, commit 5bb0413, `library/MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean`.

Used: `Matrix.exists_nonneg_mulVec_eq_iff` (Farkas' lemma, equality form, over `ℝ` with `Fin` indices),
through the bridge in `BioCore/Theory/Farkas.lean`; law S with bounds (`BioCore/Laws/Direction.lean`) is
proved from that bridge.

Classification: mathematics.
-/

@[expose] public section
