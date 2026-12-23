# What BioCore takes from atlas-lean

atlas-lean (`facebookresearch/atlas-lean`) is a Lake dependency pinned to commit
`5bb0413ff5c4659cb8c3180ebdc4be76e82d3c6a` (Lean 4.36.0, Mathlib `fc4f59e`). Only the modules in
`BioCore/Imported/` import it. `BioCoreTest/Boundary.lean` enforces the allowlist and the classification
below, and `BioCoreTest/Axioms.lean` checks the axioms of every theorem of the imported modules.

| BioCore name | atlas-lean constant | atlas-lean module | BioCore module | classification | changes |
|---|---|---|---|---|---|
| `BioCore.Chemistry.Stoichiometry.IsBalanced` | `Chemistry.Stoichiometry.IsBalanced` | `PhyslibExt/Chemistry/Stoichiometry/Balance.lean` | `Imported/StoichiometricBalance.lean` | bookkeeping of law C | none (re-export) |
| `…amountAfterExtents`, `…mulVec_add_smul_of_isBalanced`, `…mulVec_amountAfterExtents_of_isBalanced` | same names | same | same | algebra | none (re-export) |
| `Chemistry.Stoichiometry.IsBalanced.intCastRing` | generalises `IsBalanced.intCast` (ℚ) | same | `Theory/Balance.lean` | algebra | BioCore's own: any commutative ring |
| `BioCore.Chemistry.Stoichiometry.exists_nonneg_mulVec_eq_iff` | `Matrix.exists_nonneg_mulVec_eq_iff` | `MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean` (imports `LinearProgrammingWeakDuality.lean`) | `Imported/LinearProgramming.lean`, `Theory/Farkas.lean` | mathematics (Farkas) | reindexed from `Fin` to any finite type; weighting negated |
| `BioCore.Laws.Direction.ContainsLoop`, `not_containsLoop_iff_certificates` | `WantedExt.Biology.LooplessFluxWanted.…` | `Domains/Biology/Dynamics/LooplessFluxNotContainsLoopIffCertificates.lean` | `Imported/LoopCertificates.lean` | mathematics (Gordan-type alternative) | none (re-export) |
| `BioCore.Laws.Direction.Admissible` | `WantedExt.Biology.ThermodynamicallyFeasibleFluxWanted.IsThermodynamicallyFeasibleFor` | `Domains/Biology/Dynamics/ThermodynamicallyFeasibleFlux.lean` | `Imported/LoopCertificates.lean`, `Laws/Direction.lean` | **physics: law S** | every listed reaction internal (`Set.univ`) |
| `BioCore.Laws.StateFunctions.reactionEnthalpy`, `hess_law`, `reactionEnthalpy_shift_of_isBalanced`, `kirchhoff_law` | `Chemistry.Thermodynamics.…` | `PhyslibExt/Chemistry/Thermodynamics/Thermochemistry.lean` | `Imported/Thermochemistry.lean`, `Laws/StateFunctions.lean` | **physics: law E** | none (re-export) |
| `BioCore.Chemistry.Stoichiometry.open_elemental_balance` | `Domains.Chemistry.ProcessBalances.OpenElementalBalance.open_elemental_balance` | `Domains/Chemistry/ProcessBalances/OpenElementalBalance.lean` | `Imported/OpenBalance.lean`, `Theory/OpenBalance.lean` | consequence of law C for an open system (algebra, calculus) | none (re-export); `mulVec_inflow_eq_mulVec_outflow` is its steady-state part without a time variable |

A physics constant may be used directly only in its wrapper modules (the `Imported` module and the law);
every other BioCore constant reaches it only through the law's definition.

**Bumping the pin.** Run `python3 tools/upstream_modules.py <old commit> <new commit>` in a checkout of
atlas-lean that has both commits. It lists added, removed and renamed modules under `PhyslibExt/Chemistry`,
`PhyslibExt/Thermodynamics`, `Domains/Chemistry`, `Domains/Biology/Dynamics`, `MathlibExt/LinearAlgebra`
and `MathlibExt/Analysis/Convex`, and whether each allowlisted module still exists. Then update the pin
in `lakefile.toml` and `lake-manifest.json`, this table and the allowlist, and run a full build.

**Pin history.** `2e04be2` (2026-12-14) → `5bb0413` (2026-12-17 upstream date; bumped 2026-12-23). Between
the two, atlas-lean moved its libraries under `library/` (module names unchanged) and rewrote the history of
`main`, so the old commit is no ancestor of the new one. Of the six allowlisted modules, four are
byte-identical; `LooplessFluxNotContainsLoopIffCertificates` has a shorter proof, and `Thermochemistry` lost
`reactionEnthalpy_zero`, which BioCore does not use. Paths in the table are relative to `library/`.

**Reviewed at `5bb0413` and not imported.**

| atlas-lean module | why not |
|---|---|
| `Domains/Chemistry/Thermodynamics/MolarReactionGibbsEnergy.lean` (with `RelativeActivityPotential.lean`) | the relation `μ = μ₀ + RT log a` is what BioCore needs, and importing it loads `Domains/Biology/Biophysics/MembraneCable.lean` and `MathlibExt/Analysis/ODE/SteadyCableTransfer.lean`; BioCore states the neutral case itself (`potentialOfActivity` in `Laws/Direction.lean`) |
| `Domains/Biology/Dynamics/LooplessFlux.lean` | `signPattern_alternative` restates the loop law that BioCore already has as `excluded_iff_containsLoop`, from the same imported theorem |
| `Domains/Biology/SystemsBiology/FluxomerBalances.lean` | a model of isotope labelling over declared atom transitions; a declared mechanism, out of scope |
| `Domains/Biology/Dynamics/MassActionEquilibriumBounds.lean` | mass-action kinetics; rate laws are out of scope |
| `Domains/Biology/Dynamics/MassConservationFreeEnergyDissipation.lean` | the Keller-Segel chemotaxis equations; unrelated to chemical conservation |
