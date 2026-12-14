# Strong form: impossibility theorems over the real numbers (`BioCore/Chemistry`)

A strong-form verdict says that something CANNOT be, for every chain of processes, known or unknown,
from one explicit axiom. It is not statistical, and it is not relative to a knowledge base.
The law enters as the definition of an admissible step, never as a Lean `axiom`.

Since version 0.4 (2026-12-14) the theorems are stated on Mathlib, over commutative rings, ordered rings and
the real numbers, with the names of Mathlib and of `facebookresearch/atlas-lean` where the notion exists
there. The integer statements of version 0.3 are instances; [rename_table.md](rename_table.md) maps every
old name.

## Scope

The library holds only statements that rest on:

| Basis | Where |
|---|---|
| conservation of every chemical element | `Stoichiometry.Conservation` (Axiom C: a row of the composition matrix per element) |
| conservation of electric charge | the charge row of the composition matrix (quantity 0 of the data layer) |
| conservation of isotopes (an isotope is a row of its own) | `Stoichiometry.Budget`; data: `Data.Isotopes`, `Data.Labels` |
| conservation of nucleon number and of every other weighted sum of conserved totals | `dotProduct_mulVec_eq_of_reflTransGen`; `Mass.Conservation` |
| molecular mass from a declared composition and a mass table | `Mass.Exact`, `Mass.Conservation`, `Mass.Bounds`, `Polymer.Mass` |
| composition of these constraints | `Stoichiometry.Impossibility`, `Stoichiometry.Certificate` |

Not in the library, because chemistry allows other outcomes or more is needed than chemistry:

- anything at the level of genes: transcription and base pairing as maps between sequences, the genetic
  code, decoding of a coding sequence, reading frames;
- metabolic pathways and any statement that depends on a list of reactions being complete;
- gene expression; regulation, kinetics and protein function; the relation between RNA and protein levels;
- statements about which positions of a molecule a label can reach (they need a declared atom map, a
  mechanism), and exclusions relative to a finite list of known modifications;
- valence, bond graphs and the nitrogen rule; isotope patterns as distributions; the proton condition.
  These exist in `atlas-lean` and are not taken over.

## The axiom (definition of an admissible step)

Species are indexed by a finite type `ι`, balance coordinates by a type `κ`, and `A : Matrix κ ι R` is the
composition matrix. A state is a vector of amounts `ι → R`.

| Axiom | Definition | Statement |
|---|---|---|
| C | `ChemStep A a b := ∃ ν, IsBalanced A ν ∧ b = a + ν` | a chemical step changes the state by a vector with zero total of every balance coordinate; no list of reactions is involved, and amounts and extents are real numbers |

A chain is `Relation.ReflTransGen (ChemStep A) a b`. A world is any relation `r` on states; it is admissible
when every step of it is a chemical step (`IsAdmissible A r`).

## Modules

| Module | Content |
|---|---|
| `Stoichiometry.Balance` | `IsBalanced A ν := A *ᵥ ν = 0`; `amountAfterExtents`; balanced reactions advanced by arbitrary extents conserve every coordinate (`mulVec_amountAfterExtents_of_isBalanced`); a reaction balanced over `ℤ` is balanced over every commutative ring (`IsBalanced.intCast`) |
| `Stoichiometry.Impossibility` | three impossibility forms for any relation: a conserved, a monotone, a stable quantity (`not_reflTransGen_of_conserved`, `not_reflTransGen_of_monotone`, `not_reflTransGen_of_stable`) |
| `Stoichiometry.Conservation` | Axiom C; conservation along every chain; the limit theorems below; admissible worlds; weighted sums |
| `Stoichiometry.Budget` | products observed next to an unknown non-negative remainder hold at most the starting total of each non-negative coordinate, in every admissible world (`budget_bound`, `not_observed_of_budget_lt`); the converse (`exists_observed_iff`) |
| `Stoichiometry.Certificate` | certificates for systems of linear constraints (`not_exists_flux_of_certificate`, `not_exists_le_of_certificate`); budget rows derived from Axiom C combined with measurement rows (`not_observed_of_composite_certificate`); two amounts that share an unknown factor (`not_exists_shared_factor`) |
| `Mass.Exact` | `exactMass m f` for a real mass table; error bound under a table within an allowance (`abs_exactMass_sub_le`); refusal for every such table (`exactMass_notMem_Icc`); two masses that share an unknown composition (`exactMass_mem_Icc_sub`, `pair_impossible`); isotope exchange (`exactMass_append_exchange`) |
| `Mass.Conservation` | mass is a function of the amounts (`exactMass_congr`); a balanced reaction has zero net mass under every real mass table (`netMass_eq_zero_of_isBalanced`) |
| `Mass.Bounds` | the mass range of every unknown composition change within declared bounds (`exactMass_mem_Icc_of_bounds`, `add_exactMass_notMem_Icc_of_bounds`) |
| `Polymer.Mass` | for every sequence of units and every mass table: mass of a chain from its residues and from its monomers; zero net mass of the synthesis |
| `Bridge.Balance` | `isBalanced_iff : FSum.IsBalanced r ↔ IsBalanced (compositionMatrix r) (coeff r)`; `isBalanced_real` |
| `Bridge.Species` | a declared species list as a real composition matrix; a kernel-checked difference of one total excludes every chain over `ℝ` (`not_reflTransGen_of_net_ne`); a kernel-checked budget excess excludes the observation (`not_observed_of_net_lt`) |
| `Bridge.Mass` | a kernel-checked miss in whole nano-u is a refusal for every real mass table within the allowance (`exactMass_notMem_Icc_of_misses`, `pair_impossible_of_misses`; as predicates on the data: `Refuted`, `PairRefuted`) |

## What the limit theorems say

- **Axiom C is exactly conservation of totals** (`reflTransGen_chemStep_iff`): a state is reachable by some
  chain if and only if every balance coordinate agrees. It excludes a claimed state if and only if some
  conserved total differs, and it excludes nothing else.
- **A verdict holds in every admissible world** (`IsAdmissible.not_reflTransGen`), whatever reactions that
  world contains; the world generated by any set of balanced reactions is admissible
  (`isAdmissible_reactionStep`). Adding unknown reactions never overturns a verdict.
- **A verdict is relative to the declared boundary** (`exists_input_reflTransGen`): for every start and
  every claimed state there is an added input that makes the claim reachable.
- **Budgets are all that Axiom C says about a partial observation** (`exists_observed_iff`): if every
  coordinate has a unit species, products are observable next to some non-negative remainder exactly when
  they fit the budget of every coordinate.
- **A single mass excludes nothing when the composition is unknown** (`Nano.exists_formula_exactMass_eq`,
  data layer): every whole mass in nano-u is the table mass of some signed composition of hydrogen and
  oxygen.
- **Differences survive** (`pair_impossible`): two masses that share an unknown composition cannot both
  hold when their difference misses the mass of the declared composition difference. Bounds survive too
  (`add_exactMass_notMem_Icc_of_bounds`).

## Tests

`BioCoreTest/` holds the theorems on real material: ChEBI formulas, the two chains of human insulin
(UniProtKB P01308) against CHEBI:5931, the UniProt table of residue modifications (558 of 572 rows agree;
of the 14 exceptions, 10 are the mass of the formula with one positive charge), AME 2020 masses.
18 named theorems and 33 examples. `MustFail/False.lean` must NOT compile: it states 18 false
variants and each is refused. `BioCoreTest/Audit.lean` prints the axioms of every named theorem outside the
reaction library (1,626): only `propext`, `Quot.sound`, `Classical.choice` (24 on none); no `sorry`, no
`native_decide`, no `axiom` declarations.

## Limits

- Every verdict is only as good as the declared data: formulas, charges and the mass table are copied
  from their sources and not checked against the molecule.
- An open system needs a stated boundary: an input that is not declared lifts any conservation verdict.
- Nuclear change is outside the admitted steps. Mass defects of chemical binding are outside the mass
  model.
- Measurement statements rest on stated assumptions: how a printed value is turned into an interval, and
  the allowance per atom between the library mass table and the true masses (`Nano.stdAllowance`,
  `Nano.softAllowance`, `Nano.hWideAllowance`).
- The amounts in the tests are illustrations, not measurements. No test states that a published result
  is wrong.
- A certificate whose weighting is not a conserved total speaks only about the listed reactions.
  `not_exists_mulVec_eq_of_isBalanced` is the form that holds for every set of balanced reactions.
- Version 0.3 held three items that have no counterpart in 0.4: `labelAtomsFrom` (labelled atoms of an
  isotopologue distribution), `impossible_of_abstraction`, and the embedding of the data-layer `Reach` into
  the chain of Axiom C (`chain_of_reach`). The kernel theorem `not_reach_of_net_ne` covers the last.
