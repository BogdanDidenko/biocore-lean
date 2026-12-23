module

public import PhyslibExt.Chemistry.Thermodynamics.Thermochemistry

/-!
# Imported: thermochemistry

Source: atlas-lean, commit 5bb0413, `library/PhyslibExt/Chemistry/Thermodynamics/Thermochemistry.lean`,
namespace `Chemistry.Thermodynamics`.

Re-exported under `BioCore.Laws.StateFunctions`: `reactionEnthalpy` (the reaction enthalpy
`∑ i, ν i * H i` of a reaction `ν` from enthalpies of formation `H`), `reactionEnthalpy_apply`,
`hess_law`, `reactionEnthalpy_shift_of_isBalanced`, `kirchhoff_law`.

Classification: physics definitions and their consequences (law E). They may be used only through
`BioCore.Laws.StateFunctions`; `BioCoreTest/Boundary.lean` enforces this.
-/

@[expose] public section

namespace BioCore.Laws.StateFunctions

export _root_.Chemistry.Thermodynamics (reactionEnthalpy reactionEnthalpy_apply hess_law
  reactionEnthalpy_shift_of_isBalanced kirchhoff_law)

end BioCore.Laws.StateFunctions
