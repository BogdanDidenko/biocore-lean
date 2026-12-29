# Theory: the laws, the theorems, the limits

A verdict of this library says that something CANNOT be, for every chain of processes, known or unknown, from explicit laws: conservation (law C), the second law for the direction of reactions (law S), and values that are functions of state (law E). It is not statistical, and it is not relative to a knowledge base. A law enters as the definition of an admissible step or of admissible data, never as a Lean `axiom`.

The theorems are in `BioCore/Theory/` and `BioCore/Laws/`, stated on Mathlib over commutative rings, ordered rings and the real numbers, with the names of Mathlib and of `facebookresearch/atlas-lean` where the notion exists there.

## What the statements rest on

| Basis | Where |
|---|---|
| conservation of every chemical element | `Theory/Conservation.lean` (law C: a row of the composition matrix per element) |
| conservation of electric charge | the charge row of the composition matrix (quantity 0 of the data layer) |
| conservation of isotopes (an isotope is a row of its own) | `Theory/Budget.lean`; material: `BioCoreMaterial/Tables/Isotopes.lean`, `BioCoreMaterial/Labels.lean` |
| conservation of nucleon number and of every other weighted sum of conserved totals | `dotProduct_mulVec_eq_of_reflTransGen`, `netMass_eq_zero_of_isBalanced` |
| molecular mass from a declared composition and a mass table | `Theory/ExactMass.lean`, `Theory/PolymerMass.lean` |
| composition of these constraints | `Theory/Impossibility.lean`, `Theory/Certificate.lean`, `Theory/Completeness.lean`, `Theory/Farkas.lean`, `Theory/IntegerExtents.lean`, `Theory/Reconciliation.lean`, `Theory/Enrichment.lean`, `Theory/SharedUnknown.lean`, `Theory/SharedUnknownComplete.lean` |
| the direction of reactions; laws used together | `Laws/Direction.lean`, `Laws/NetConversion.lean`, `Laws/ClosedSystem.lean`, `Laws/IdealEquilibrium.lean`, `Laws/DataLoop.lean`, `Laws/BindingConstant.lean` |
| values that are functions of state | `Laws/StateFunctions.lean` |

## Law C (definition of an admissible step)

Species are indexed by a finite type `ι`, balance coordinates by a type `κ`, and `A : Matrix κ ι R` is the composition matrix. A state is a vector of amounts `ι → R`.

| Law | Definition | Statement |
|---|---|---|
| C | `ChemStep A a b := ∃ ν, IsBalanced A ν ∧ b = a + ν` | a chemical step changes the state by a vector with zero total of every balance coordinate; no list of reactions is involved, and amounts and extents are real numbers |

A chain is `Relation.ReflTransGen (ChemStep A) a b`. A world is any relation `r` on states; it is admissible when every step of it is a chemical step (`IsAdmissible A r`).

## Files

| File | Namespace | Content |
|---|---|---|
| `Theory/Balance.lean` | `BioCore.Chemistry.Stoichiometry` (re-exports `Chemistry.Stoichiometry` of atlas-lean) | `IsBalanced A ν := A *ᵥ ν = 0`, `amountAfterExtents`, and conservation by balanced reactions advanced by arbitrary extents (`mulVec_amountAfterExtents_of_isBalanced`, `mulVec_add_smul_of_isBalanced`) are imported from atlas-lean; BioCore adds that a reaction balanced over `ℤ` is balanced over every commutative ring (`Chemistry.Stoichiometry.IsBalanced.intCastRing`; atlas has the case `ℚ`) |
| `Theory/Impossibility.lean` | same | three impossibility forms for any relation: a conserved, a monotone, a stable quantity (`not_reflTransGen_of_conserved`, `not_reflTransGen_of_monotone`, `not_reflTransGen_of_stable`) |
| `Theory/Conservation.lean` | same | law C; conservation along every chain; the limit theorems below; admissible worlds; weighted sums; no combination of balanced reactions changes a total (`not_exists_mulVec_eq_of_isBalanced`) |
| `Theory/Budget.lean` | same | products observed next to an unknown non-negative remainder hold at most the starting total of each non-negative coordinate, in every admissible world (`budget_bound`, `not_observed_of_budget_lt`); non-negative observed products whose species each hold at most `m` units (`0 ≤ m`) of one coordinate per unit of another coordinate with non-negative entries hold at most `m` times the starting total of that other (`budget_bound_of_ratio`); the converse (`exists_observed_iff`) |
| `Theory/Certificate.lean` | same | certificates for systems of linear constraints (`not_exists_flux_of_certificate`, `not_exists_le_of_certificate`); budget rows derived from law C combined with measurement rows (`not_observed_of_composite_certificate`); two amounts that share an unknown factor (`not_exists_shared_factor`) |
| `Theory/Completeness.lean` | same | over a field, extents of any sign: a net change is an effect of the listed reactions exactly when every linear quantity conserved by all of them is unchanged by it (`exists_mulVec_eq_iff_forall_conserved`); so every net change that is not such an effect has a conserved quantity as its certificate (`not_exists_mulVec_eq_iff_exists_certificate`) |
| `Theory/Farkas.lean` | same | over `ℝ`, non-negative extents: the converse of `not_exists_flux_of_certificate` (`exists_nonneg_mulVec_eq_iff`, `not_exists_flux_iff_exists_certificate`); Farkas' lemma, imported from atlas-lean (`Matrix.exists_nonneg_mulVec_eq_iff`, stated for `Fin` indices) through a reindexing and a change of sign |
| `Theory/IntegerExtents.lean` | same | whole-number extents of any sign: a net change is reached exactly when every rational weighting that is whole on every listed reaction is whole on the change (`exists_int_mulVec_eq_iff`); the certificates are invariants modulo a number. Proved through characters of the quotient group, without a normal form |
| `Theory/Oxidation.lean` | same | a change of the amounts of a C, H, O compound, O₂, CO₂ and H₂O conserves the three elements exactly when it is a multiple of one reaction (`oxidation_balanced_iff`; the four species are a premise), and the forward direction for any two mixtures of the universe of compositions with the list as a premise about the boundary (`oxidation_of_closed`); a followed label found in CO₂ in all its labelled forms, for mixtures with non-negative end amounts and no negative count of the atoms concerned: at most the label and twice the carbon of the start with no list (`label_in_carbonDioxide_le`), at least the label minus half the hydrogen of the start when the net label outside CO₂ and water is zero at the end (`label_in_carbonDioxide_ge`), and for a start of one unit of a compound of `x` carbon, `y` hydrogen and `z` oxygen atoms with all its oxygen labelled and `max (x + y / 4 - z / 2) 0` unlabelled O₂, every value from `max 0 (z - y / 2)` to `min z (2 * x)` is attained (`label_in_carbonDioxide_attained`); within nine listed species (the compound with all of its oxygen labelled, and every labelled form of O₂, CO₂ and water; one unit of the compound consumed and no other species but unlabelled O₂ consumed), a balanced change with `L` of the compound's oxygen atoms in CO₂ exists exactly when `0 ≤ y` and `0 ≤ L ≤ min z (2 * x)` (`oxidation_labelled_oxygen_iff`), and exactly when `max 0 (z - y / 2) ≤ L ≤ min z (2 * x)` under the further hypothesis that the amounts of labelled O₂ do not change (`oxidation_labelled_oxygen_iff_of_unlabelled_dioxygen`); under the hypotheses of the first, and for `0 ≤ mO`, the mass of the compound's carbon and of its oxygen found in CO₂ lies between `x * mC` and `x * mC + min z (2 * x) * mO` (`oxidation_labelled_mass_mem_Icc`) |
| `Theory/Universe.lean` | `BioCore.Chemistry.Universe` | the universe of compositions: a species is its composition `κ → ℤ`, a mixture gives real amounts to finitely many compositions, `total` is the amount of each conserved quantity; a list of species is a premise about the boundary, `uptakeOutside S a b`; what the listed species lose the others take up (`total_inside_eq_neg_uptakeOutside`); a finite matrix world is the image of its columns (`total_mapDomain`) and a statement proved for its balanced vectors holds, when the columns are distinct, for any two mixtures under conservation and no net uptake outside the list (`of_matrix`); in a mixture with non-negative amounts of compositions that hold no negative amount of a quantity, any set of species holds at most its conserved total, with no list (`total_inside_le`) |
| `Theory/Pool.lean` | same | a molecule followed by a label as the set of all its labelled forms (`pool`, a special `ladder`); the totals of a non-negative mixture on it are its amount and a label content in a box (`ladder_cone`, `pool_box`), and every point of the box occurs (`exists_pool_of_box`) |
| `Theory/Reconciliation.lean` | same | rates within intervals whose linear balances lie within intervals fail to exist exactly when a nonnegative combination of the bounds is contradictory (`not_exists_within_of_certificate`, `not_exists_within_iff_certificate`; from Farkas' lemma through a slack system); a heat balance is one more row when the formation enthalpies are known numbers |
| `Theory/SharedUnknownComplete.lean` | `BioCore.Chemistry.Mass` | observations that share one unknown real mass, under a mass table within an allowance: real weights with zero sum refuse them (`not_exists_of_combination_allowance`), and every impossible set has such weights (`not_exists_iff_exists_combination_allowance`, from Farkas' lemma) |
| `Theory/OpenBalance.lean` | `BioCore.Chemistry.Stoichiometry` | law C for an open system: at a steady state the balance amounts entering equal those leaving, for every set of balanced reactions and every rates (`mulVec_inflow_eq_mulVec_outflow`, `not_steady_of_mulVec_ne`); from `open_elemental_balance` of atlas-lean |
| `Theory/Enrichment.lean` | `BioCore.Chemistry.Stoichiometry` | in every admissible world, some species present at the end is at least as enriched in a label as the starting mixture, and some species is at most as enriched (`exists_enrichment_ge_of_reflTransGen`, `exists_enrichment_le_of_reflTransGen`) |
| `Theory/SharedUnknown.lean` | `BioCore.Chemistry.Mass` | any number of measured masses that share one unknown composition: an integer combination with zero sum of weights removes the unknown (`sum_mul_exactMass_mem_Icc`, `not_forall_mem_Icc_of_combination`); a second shared unknown, the repeating unit of a series (`not_forall_mem_Icc_of_copies`); for one shared unknown, the pairs already decide (`exists_shared_iff_pairwise`) |
| `Theory/ExactMass.lean` | `BioCore.Chemistry.Mass` | `exactMass m f` for a real mass table; error bound under a table within an allowance (`abs_exactMass_sub_le`); refusal for every such table (`exactMass_notMem_Icc`); two masses that share an unknown composition (`pair_impossible`); isotope exchange (`exactMass_append_exchange`); mass is a function of the amounts (`exactMass_congr`); a balanced reaction has zero net mass under every mass table (`netMass_eq_zero_of_isBalanced`); the mass range of every unknown composition change within declared bounds (`exactMass_mem_Icc_of_bounds`) |
| `Theory/PolymerMass.lean` | `BioCore.Chemistry.Polymer` | for every sequence of units and every mass table: mass of a chain from its residues and from its monomers; zero net mass of the synthesis; chains with the same units in another order have the same mass (`exactMass_chainFormula_perm`) |
| `Bridge.lean` | `BioCore.Bridge` | `isBalanced_iff : FSum.IsBalanced r ↔ IsBalanced (compositionMatrix r) (coeff r)`, `isBalanced_real`; a kernel-checked difference of one total excludes every chain over `ℝ` (`not_reflTransGen_of_net_ne`); a kernel-checked budget excess excludes the observation (`not_observed_of_net_lt`); a kernel-checked mass miss in whole nano-u is a refusal for every real mass table within the allowance (`exactMass_notMem_Icc_of_misses`, `pair_impossible_of_misses`, `Refuted`, `PairRefuted`); the total mass of a state over a list of species is the same along every chain, for every real mass table (`stateMass_eq_of_reflTransGen`; the balance coordinates are an infinite type, the proof restricts to the quantities named in the formulas); a chain of whole-molecule firings of the data layer is a chain of chemical steps between its amount vectors (`amounts`, `reflTransGen_of_reach`) |

## Law S: the direction of reactions

| Law | Definition | Statement |
|---|---|---|
| S | `Admissible S μ v := ∀ j, v j ≠ 0 → v j * (Sᵀ *ᵥ μ) j < 0` (`Laws/Direction.lean`; the atlas-lean definition `IsThermodynamicallyFeasibleFor` with every listed reaction internal) | a reaction with a nonzero net rate runs down its Gibbs energy of reaction, computed from the chemical potentials `μ` of the species; the potentials are unknown real numbers |

| Theorem | Says |
|---|---|
| `excluded_iff_containsLoop` | a pattern of rates is admissible for no assignment of potentials exactly when it contains a loop: a nonzero `x` with `S *ᵥ x = 0` whose nonzero entries have the signs of the rates (certificate) |
| `admissible_iff_not_containsLoop` | it is admissible for some assignment exactly when it contains no loop (the assignment is the witness) |
| `admissible_iff_sign` | admissibility depends only on the signs of the rates |
| `not_admissible_of_loop` | a loop refutes the pattern for every assignment of potentials |

Known result: the loop law (Beard, Liang and Qian 2002; Noor, Lewis and Milo 2012). The characterisation `not_containsLoop_iff_certificates` is imported from atlas-lean (`Domains/Biology/Dynamics/LooplessFluxNotContainsLoopIffCertificates.lean`, commit `5bb0413`); BioCore proves the bridge to the definition of admissibility. A verdict about the rates of listed reactions holds whatever other reactions exist: the condition on a listed reaction involves only its own rate and the potentials.

With the potentials known within bounds (`Laws/Direction.lean`):

| Theorem | Says |
|---|---|
| `excludedWithin_iff_certificate` | a pattern is refused for every potential vector in a box exactly when a certificate exists (Motzkin's transposition theorem, from Farkas' lemma) |
| `excludedWithinActivities_iff_certificate` | the same with standard potentials and activities within ranges, `μ = μ₀ + RT log a` (`potentialOfActivity`) |

Data against the laws together (`Laws/DataLoop.lean`, `Laws/BindingConstant.lean`):

- `not_spontaneous_loop_of_fromSpeciesValues`: reaction energies that come from species values (law E) admit no composition at which a loop that changes no amount (law C) runs down its Gibbs energy in every step (law S).
- `not_fromSpeciesValuesWithin_of_spontaneous_loop`: the contrapositive with bounds; data that describe such a loop for every value within the bounds come from no species values. Known physics (Wegscheider's conditions).
- `gibbs_ge`, `gibbs_le`, `no_temperature_of_too_negative`, `no_temperature_of_too_small`: bounds on `R T ln K` from bounds on `K` and `T`, with `ln K` bounded by whole numbers certified through powers of rational bounds on `e`; a printed ΔG outside them is refused for every temperature in the range.

A network seen from outside (`Laws/NetConversion.lean`; laws C and S together where `A * S = 0` appears):

| Theorem | Says |
|---|---|
| `dotProduct_net_neg`, `net_ne_zero` | admissible rates that are not all zero give a net conversion `S *ᵥ v` of negative Gibbs energy, so the amounts change |
| `yield_mul_lt`, `yield_lt` | a network that turns over a conversion `d` with `y` units of an uphill conversion `u` has `y` below the ratio of the two Gibbs energies |
| `exists_network_iff` | with potentials in a box, a nonzero net change is produced by some network of reactions that conserve `A`, with admissible rates, exactly when it conserves `A` and the smallest value of its Gibbs energy over the box is negative; the one-step network attains it, so the content is the bound over all networks |
| `admissible_add_conserved_iff` | shifting the potentials by a combination of conserved quantities changes no verdict |

A closed system (`Laws/ClosedSystem.lean`). `ClosedSystem S G μ c v` assumes, from time `0` on: the amounts change only by the reactions; `G` is a function of the amounts whose partial derivatives along the trajectory are the potentials; law S holds at every later time; `G` is continuous at the start. No rate law.

| Theorem | Says |
|---|---|
| `ClosedSystem.gibbs_antitoneOn` | the Gibbs energy never increases |
| `ClosedSystem.no_return` | if the amounts at a later time equal the amounts at an earlier time, no reaction ran in between and the amounts did not change between the two times |

An ideal dilute mixture (`Laws/IdealEquilibrium.lean`; the model `μ = μ₀ + RT log x` is a hypothesis):

| Theorem | Says |
|---|---|
| `ideal_equilibrium_unique` | two positive compositions that differ by a combination of the reactions and are both at equilibrium are equal |
| `ideal_equilibrium_exists` | some combination of the reactions leads from every positive composition to a positive equilibrium; no conservation law is assumed |
| `ideal_equilibrium_existsUnique` | the two together: exactly one positive equilibrium in the composition class of every positive composition |

Known results: black-box thermodynamics of networks; the decrease of the Gibbs energy in a closed system; existence and uniqueness of the equilibrium of an ideal system in terms of amounts (Horn and Jackson 1972, Lemma 4B; Feinberg 1995, Proposition B.1; [Sontag 1999](https://arxiv.org/abs/math/9912237), Lemma 3.1; uniqueness is formalized under mass action with detailed balance in arXiv:2610.30808). A closed system can oscillate for a while; what is excluded is exact return.

## Law E and the Wegscheider conditions: values that are functions of state

| Law | Definition | Statement |
|---|---|---|
| E | `EnthalpyAdmissible S ΔH := ∃ Hf, ∀ j, ΔH j = reactionEnthalpy Hf (S · j)` (`Laws/StateFunctions.lean`; `reactionEnthalpy` from atlas-lean) | enthalpy is a function of state: declared reaction enthalpies come from enthalpies of formation |

| Theorem | Says |
|---|---|
| `fromSpeciesValues_iff_cycles`, `excluded_iff_cycle` | declared reaction values are differences of species values exactly when every cycle of the reactions (`S *ᵥ w = 0`) sums them to zero; otherwise such a cycle is the certificate |
| `enthalpy_excluded_iff_cycle` | law E, strong form: declared reaction enthalpies are admissible for no enthalpies of formation exactly when a cycle has a nonzero total enthalpy |
| `fromSpeciesValuesWithin_iff`, `excludedWithin_iff_cycle` | declared values known within bounds `[lo, hi]` come from species values exactly when no cycle, run forward on `p ≥ 0` and backward on `q ≥ 0` (`S *ᵥ p = S *ᵥ q`), has `q ⬝ᵥ hi < p ⬝ᵥ lo`; proved from Farkas' lemma through a slack system |
| `equilibriumConstants_consistent_iff` | the Wegscheider conditions: positive equilibrium constants come from species values (`ln K = Sᵀ f`) exactly when every cycle has `∑ w j * ln K j = 0` |

Known results: Hess's law (1840), the Wegscheider conditions (1901). The linear algebra is `exists_mulVec_eq_iff_forall_conserved`, applied to the transpose.

## What the limit theorems say

- **Law C is exactly conservation of totals** (`reflTransGen_chemStep_iff`): a state is reachable by some chain if and only if every balance coordinate agrees. It excludes a claimed state if and only if some conserved total differs, and it excludes nothing else.
- **A verdict holds in every admissible world** (`IsAdmissible.not_reflTransGen`), whatever reactions that world contains; the world generated by any set of balanced reactions is admissible (`isAdmissible_reactionStep`). Adding unknown reactions never overturns a verdict.
- **A verdict is relative to the declared boundary** (`exists_input_reflTransGen`): for every start and every claimed state there is an added input that makes the claim reachable.
- **Budgets are all that law C says about a partial observation** (`exists_observed_iff`): if every coordinate has a unit species, products are observable next to some non-negative remainder exactly when they fit the budget of every coordinate.
- **A single mass excludes nothing when the composition is unknown** (`Nano.exists_formula_exactMass_eq`, in the material, under the library mass table): every whole mass in nano-u is the table mass of some signed composition of hydrogen and oxygen.
- **Differences and bounds survive** (`pair_impossible`, `add_exactMass_notMem_Icc_of_bounds`): two masses that share an unknown composition cannot both hold when their difference misses the mass of the declared composition difference; an unknown change within declared bounds has a bounded mass.
- **Certificates are complete for a listed set of reactions** (`exists_mulVec_eq_iff_forall_conserved`, `exists_nonneg_mulVec_eq_iff`): when a net change is not an effect of the listed reactions, with extents of any sign or with non-negative extents, a certificate exists. This is a statement about the listed reactions, not about the world.
- **Enrichment cannot fall, or rise, in every species at once** (`exists_enrichment_ge_of_reflTransGen`, `exists_enrichment_le_of_reflTransGen`).
- **For one shared unknown composition, pairs of observations decide** (`exists_shared_iff_pairwise`): real numbers within the stated intervals that differ by the declared mass differences exist exactly when they exist for every pair. A combination of more than two observations refuses more only when a second unknown is shared (`not_forall_mem_Icc_of_copies`).
- **A mass never fixes a sequence** (`amount_chainFormula_perm`, `exactMass_chainFormula_mem_iff_of_perm`): chains with the same units in another order have the same composition and the same mass under every mass table.

## The data layer

`BioCore/Data/` is integer and decided by kernel computation; it does not import Mathlib and contains no table.

| File | Content |
|---|---|
| `Data/Core.lean` | `Qty` (0 = charge, atomic numbers, isotope keys, generic groups from 1000), `Formula`, `amount`, `Species`, `FSum`, `net`, `FSum.IsBalanced` with a decision procedure proved correct (`FSum.isBalancedB_eq_true_iff`); `Feasible`, `Reach` and conservation along it (`net_eq_of_reach`, `not_reach_of_net_ne`) |
| `Data/Polymer.lean` | `PolyChem`: adding one unit to a linear polymer; `elongation_isBalanced` for every sequence of units; the composition of a chain does not depend on the order of its units (`amount_chainFormula_perm`) |
| `Data/Mass.lean` | `weightedSum` for any table `w`; a printed mass as `Nano.Interval`; `Nano.allowance`, `Nano.Misses` (decidable) and `Nano.Agrees`, for any table and any allowance |

## The material (not core)

`BioCoreMaterial/` holds what the core is applied to. Every statement here is conditional on copied data.

| File | Content |
|---|---|
| `Tables/` | generated: ChEBI monomer formulas, AME 2020 masses and isotopes, UniProt modifications, measured equilibrium constants |
| `Mass.lean` | `Nano.exactMass`, `nominalMass` under the library table; `Nano.stdAllowance`, `softAllowance`, `hWideAllowance` |
| `Synthesis.lean` | the unit names (`DNt`, `RNt`, `AA`, labels only) and their ChEBI species; `rnaSynthesisRxn_isBalanced`, `dnaSynthesisRxn_isBalanced`, `peptideRxn_isBalanced` |
| `Labels.lean` | isotope-labelled compositions: `substitute`, `le_amount_of_substitute`, `Nano.exactMass_substitute` |
| `Peptide.lean` | `peptideFormula`, `neutral`, `protonated`, `Nano.exactMass_protonated` |
| `PeptideMass.lean` | `exactMass_protonated_peptideFormula_perm`: the core permutation theorem applied to peptides |
| `Sites/` | proteins as chains of residues with site states |
| `Rhea/` | the reaction library, see [rhea.md](rhea.md) |

## What has to be trusted

1. The Lean kernel (release 4.36.0), Mathlib at tag `v4.36.0` and atlas-lean at commit `5bb0413`, whose proofs the same kernel checks.
2. The definitions: `Qty`, `Formula`, `amount`, `Species`, `FSum`, `net`, `FSum.IsBalanced`, `PolyChem`, `weightedSum`, `Nano.allowance`, `Nano.Misses` in the data layer; `IsBalanced`, `ChemStep`, `IsAdmissible`, `Observed`, `exactMass` in the theory; `Admissible` (law S) and the atlas-lean definitions it unfolds to (`IsThermodynamicallyFeasibleFor`, `ContainsLoop`); `potentialOfActivity`, `potentialForm` and `ClosedSystem`; `EnthalpyAdmissible` and `FromSpeciesValues` (law E) and the atlas-lean `reactionEnthalpy`.

Nothing else is trusted by the core. The material in `BioCoreMaterial/` (above) adds a third item, for its own theorems only:

3. The data in `BioCoreMaterial/Tables/` and in the species files: formulas and charges copied from ChEBI, masses from the AME 2020 evaluation, modification masses from UniProt, measured constants from TECRDB. The kernel checks what follows from them, not that they describe the real molecule.

The build checks the rest: `BioCoreTest/Axioms.lean` fails unless every theorem declared in a BioCore module or in an imported atlas-lean module depends on no axiom other than `propext`, `Classical.choice` and `Quot.sound`. `BioCoreTest/Boundary.lean` fails if a core module imports or uses anything of `BioCoreMaterial` or `BioCoreTest`, and unless atlas-lean enters only through `BioCore/Imported/`, from allowlisted modules, and its physics definitions are used directly only in the law that admits them (see [reused.md](reused.md)).

## Tests

`BioCoreTest/` holds the theorems on real material: ChEBI formulas, the two chains of human insulin (UniProtKB P01308) against CHEBI:5931, the UniProt table of residue modifications (558 of 572 rows agree; of the 14 exceptions, 10 are the mass of the formula with one positive charge), AME 2020 masses; law S on an illustrative respiratory network (`LoopLaw.lean`); law E on an illustrative cycle with a broken variant refused (`StateFunctions.lean`); the Wegscheider conditions on the measured constants of the aconitate hydratase cycle (`Aconitase.lean`); oxidation of glucose and a fat, a carbon balance, a coupled yield, an isomerisation equilibrium and a running closed system (`Combined.lean`). Each file has false variants of its claims, proved false.

## Limits

- Every verdict is only as good as the declared data: formulas, charges and the mass table are copied from their sources and not checked against the molecule.
- An open system needs a stated boundary: an input that is not declared lifts any conservation verdict.
- Nuclear change is outside the admitted steps. Mass defects of chemical binding are outside the mass model.
- Measurement statements rest on stated assumptions: how a printed value is turned into an interval, and the allowance per atom between the library mass table and the true masses (`Nano.stdAllowance`, `Nano.softAllowance`, `Nano.hWideAllowance`).
- The amounts in the tests are illustrations, not measurements. No test states that a published result is wrong.
- A certificate whose weighting is not a conserved total speaks only about the listed reactions. `not_exists_mulVec_eq_of_isBalanced` is the form that holds for every set of balanced reactions.
- The closed-system theorems say nothing about how fast a system settles, and `no_return` excludes exact return only: damped oscillation is possible. That a closed system comes to rest is planned, under the hypothesis that no amount approaches zero.
- `ideal_equilibrium_unique`, `ideal_equilibrium_exists` and `ideal_equilibrium_existsUnique` are for activity equal to amount. The mole-fraction form (Shapiro and Shapley 1965) is a different model and is not stated here.
- `not_exists_within_iff_certificate` needs a finite interval for every rate; an unmeasured rate needs a wide one.
- Not taken over from `atlas-lean`: valence, bond graphs and the nitrogen rule; isotope patterns as distributions; the proton condition; kinetics and mass action.
- Law S without bounds on the potentials refuses only patterns that contain a loop. With declared bounds, `excludedWithin_iff_certificate` gives the exact characterisation (Motzkin's transposition theorem, proved from Farkas' lemma). The bounds are declared premises; the tests use illustrative bounds, and no measured standard Gibbs energies or concentration ranges are in the library yet.
