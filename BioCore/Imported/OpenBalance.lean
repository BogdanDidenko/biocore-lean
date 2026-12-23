module

public import Domains.Chemistry.ProcessBalances.OpenElementalBalance

/-!
# Imported: open elemental balance

Source: atlas-lean (facebookresearch/atlas-lean), commit 5bb0413,
`library/Domains/Chemistry/ProcessBalances/OpenElementalBalance.lean`, namespace
`Domains.Chemistry.ProcessBalances.OpenElementalBalance`.

Re-exported under `BioCore.Chemistry.Stoichiometry`: `open_elemental_balance` (in a reactor whose amounts
change by stream flows and by balanced reactions, every balance coordinate changes only through the
streams; a closed reactor keeps it; at a steady state the amount entering equals the amount leaving).

Classification: a consequence of the bookkeeping of law C for an open system (linear algebra and
calculus). It states no physical law beyond law C.
-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

export _root_.Domains.Chemistry.ProcessBalances.OpenElementalBalance (open_elemental_balance)

end BioCore.Chemistry.Stoichiometry
