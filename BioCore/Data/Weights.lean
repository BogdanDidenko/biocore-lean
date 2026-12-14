module

public import BioCore.Core
/-!
# BioCore.Data.Weights

Weighted sums of a composition, computable by the kernel. With a mass table as weights the sum is a mass;
with mass numbers it is the nucleon number. The statement that every such sum is conserved in every chain
of chemical steps is proved once, over any commutative ring, in
`BioCore.Chemistry.Stoichiometry.Conservation` (`vecMul_dotProduct_eq_of_reflTransGen`) and, for mass
tables over the real numbers, in `BioCore.Chemistry.Mass.Conservation`.
-/

@[expose] public section

namespace BioCore

/-- Weighted sum of a composition: `w q` for each unit of quantity `q`. -/
def weightedSum (w : Qty → Int) : Formula → Int
  | [] => 0
  | (k, n) :: t => w k * n + weightedSum w t

/-- Weighted sum of a formal sum of species. -/
def weightedNet (w : Qty → Int) : FSum → Int
  | [] => 0
  | (c, s) :: t => c * weightedSum w s.formula + weightedNet w t

theorem weightedSum_append (w : Qty → Int) (f g : Formula) :
    weightedSum w (f ++ g) = weightedSum w f + weightedSum w g := by
  induction f with
  | nil => simp [weightedSum]
  | cons h t ih => obtain ⟨k, n⟩ := h; simp only [List.cons_append, weightedSum, ih]; omega

theorem weightedNet_append (w : Qty → Int) (a b : FSum) :
    weightedNet w (a ++ b) = weightedNet w a + weightedNet w b := by
  induction a with
  | nil => simp [weightedNet]
  | cons h t ih => obtain ⟨c, s⟩ := h; simp only [List.cons_append, weightedNet, ih]; omega

end BioCore
