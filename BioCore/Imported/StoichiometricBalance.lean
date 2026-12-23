module

public import PhyslibExt.Chemistry.Stoichiometry.Balance

/-!
# Imported: stoichiometric balance

Source: atlas-lean (facebookresearch/atlas-lean), commit 5bb0413,
`library/PhyslibExt/Chemistry/Stoichiometry/Balance.lean`, namespace `Chemistry.Stoichiometry`.

Re-exported under `BioCore.Chemistry.Stoichiometry`: `IsBalanced` (`A *ᵥ ν = 0`), `amountAfterExtents`,
`mulVec_add_smul_of_isBalanced`, `mulVec_amountAfterExtents_of_isBalanced`.

Classification: definitions of the bookkeeping of law C (a composition matrix times a reaction vector) and
algebraic consequences. They state no physical law by themselves; law C is `ChemStep` in
`BioCore/Theory/Conservation.lean`.
-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

export _root_.Chemistry.Stoichiometry (IsBalanced amountAfterExtents mulVec_add_smul_of_isBalanced
  mulVec_amountAfterExtents_of_isBalanced)

end BioCore.Chemistry.Stoichiometry
