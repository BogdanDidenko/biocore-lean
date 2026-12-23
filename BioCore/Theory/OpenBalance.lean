module

public import BioCore.Imported.OpenBalance
public import BioCore.Theory.Balance
public import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Law C for an open system

## i. Overview

`ChemStep` (`Conservation.lean`) is law C for a closed system: a step changes the amounts by a balanced
vector. An open reactor also exchanges matter through streams. `open_elemental_balance`, imported from
atlas-lean, says that every balance coordinate then changes only through the streams. This file states its
steady-state part without a time variable, which is the form a reported set of stream flows can be checked
against: whatever balanced reactions run, at whatever rates, each element enters as fast as it leaves.

The statement does not depend on the list of reactions being complete: any reactions may run, provided
each is balanced.

## ii. Key results

- `mulVec_inflow_eq_mulVec_outflow` : at a steady state the balance amounts entering equal those leaving.
- `not_steady_of_mulVec_ne` : stream flows whose balance amounts differ are at no steady state, for every
  set of balanced reactions and every rates.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Matrix

variable {κ ι ρ : Type*} [Finite κ] [Fintype ι] [Fintype ρ]

/-- **Steady state of an open reactor.** If stream flows `fIn`, `fOut` and rates `w` of reactions that are
balanced for `A` leave the amounts unchanged, the balance amounts entering equal those leaving. Obtained
from `open_elemental_balance` for the amounts `t • (fIn - fOut + N *ᵥ w)` on the whole time axis. -/
theorem mulVec_inflow_eq_mulVec_outflow (A : Matrix κ ι ℝ) (N : Matrix ι ρ ℝ)
    (hN : ∀ r, IsBalanced A (fun s => N s r)) {fIn fOut : ι → ℝ} {w : ρ → ℝ}
    (h : fIn - fOut + N *ᵥ w = 0) : A *ᵥ fIn = A *ᵥ fOut :=
  (open_elemental_balance A N hN convex_univ
    (n := fun t => t • (fIn - fOut + N *ᵥ w)) (fIn := fun _ => fIn) (fOut := fun _ => fOut)
    (w := fun _ => w)
    (fun t _ => by
      simpa using (hasDerivAt_id t).smul_const (fIn - fOut + N *ᵥ w))).2.2 0 h

/-- **Refused stream flows.** If some balance amount entering differs from the amount leaving, the flows
are at no steady state, whatever balanced reactions run and at whatever rates. -/
theorem not_steady_of_mulVec_ne (A : Matrix κ ι ℝ) (N : Matrix ι ρ ℝ)
    (hN : ∀ r, IsBalanced A (fun s => N s r)) {fIn fOut : ι → ℝ} (hne : A *ᵥ fIn ≠ A *ᵥ fOut)
    (w : ρ → ℝ) : fIn - fOut + N *ᵥ w ≠ 0 :=
  fun h => hne (mulVec_inflow_eq_mulVec_outflow A N hN h)

end BioCore.Chemistry.Stoichiometry
