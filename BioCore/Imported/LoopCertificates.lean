module

public import Domains.Biology.Dynamics.LooplessFluxNotContainsLoopIffCertificates
public import Domains.Biology.Dynamics.ThermodynamicallyFeasibleFlux

/-!
# Imported: loop law and feasible flux

Source: atlas-lean, commit 5bb0413,
`library/Domains/Biology/Dynamics/LooplessFluxNotContainsLoopIffCertificates.lean`
and `Domains/Biology/Dynamics/ThermodynamicallyFeasibleFlux.lean`. Both are proved; atlas places them in
the namespace `WantedExt.Biology.…`.

Re-exported under `BioCore.Laws.Direction`: `ContainsLoop`, `not_containsLoop_iff_certificates`
(mathematics: a sign alternative of Gordan type), and `IsThermodynamicallyFeasibleFor` (a physics
definition: the second law for reaction directions). The physics definition may be used only through
`BioCore.Laws.Direction.Admissible`; `BioCoreTest/Boundary.lean` enforces this.
-/

@[expose] public section

namespace BioCore.Laws.Direction

export WantedExt.Biology.LooplessFluxWanted (ContainsLoop not_containsLoop_iff_certificates)
export WantedExt.Biology.ThermodynamicallyFeasibleFluxWanted (IsThermodynamicallyFeasibleFor)

end BioCore.Laws.Direction
