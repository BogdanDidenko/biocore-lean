# Rename table: version 0.3 to 0.4 (2026-12-14)

Version 0.4 uses the naming conventions of Mathlib. Where a notion exists in `facebookresearch/atlas-lean`
(commit `b00c08307e0efcef79c2b5160f97ea0a8ddd2b4b`), its name is used; those rows are marked A. The proofs
were written for this repository; no file of `atlas-lean` is included and it is not a dependency.
"data" = the integer layer decided by the kernel; "theory" = `BioCore.Chemistry`, on Mathlib.

## Kernel and libraries (data)

| 0.3 | 0.4 | |
|---|---|---|
| `Balanced r` | `FSum.IsBalanced r` | A (`IsBalanced`) |
| `balancedB` | `FSum.isBalancedB` | |
| `balanced_of_check`, `check_of_balanced` | `FSum.isBalancedB_eq_true_iff` | |
| `balanced_append`, `balanced_scale` | `FSum.IsBalanced.append`, `FSum.IsBalanced.scale` | |
| `pathNet_balanced`, `elongation_balanced` | `pathNet_isBalanced`, `elongation_isBalanced` | |
| `PolyChem.step_balanced` | `PolyChem.step_isBalanced` | |
| `rna_synthesis_balanced`, `dna_synthesis_balanced`, `peptide_balanced` | `rnaSynthesisRxn_isBalanced`, `dnaSynthesisRxn_isBalanced`, `peptideRxn_isBalanced` | |
| `reach_conserves`, `reachS_conserves`, `reachSC_conserves` | `net_eq_of_reach`, `net_eq_of_reachS`, `net_eq_of_reachSC` | |
| `sameCounts_of_check`, `check_of_sameCounts` | `sameCountsB_eq_true_iff` | |
| `rhea_N_balanced` and every other `…_balanced` of the reaction, site and damage libraries | `…_isBalanced` | |

Unchanged: `Qty`, `Formula`, `amount`, `Species`, `FSum`, `net`, `scale`, `Feasible`, `Reach`, `ReachS`,
`ReachSC`, `StateEq`, `SameAmounts`, `SameCounts`, `PolyChem`, `chainFormula`, `elongation`,
`not_reach_of_net_ne`, `rhea_N`, `rhea_N_unbalanced`, `balancedLibrary`, file names.

## Strong form (`BioCore/Strong` of 0.3)

| 0.3 | 0.4 | |
|---|---|---|
| `World`, `Chain W a b` | a relation `r`, `Relation.ReflTransGen r a b` | Mathlib |
| `Chain.trans`, `Chain.mono` | `Relation.ReflTransGen.trans`, `Relation.ReflTransGen.mono` | Mathlib |
| `Conserved`, `chain_conserves`, `impossible_of_conserved` | `eq_of_reflTransGen`, `not_reflTransGen_of_conserved` | |
| `NonDecreasing`, `chain_nondecreasing`, `impossible_of_nondecreasing` | `le_of_reflTransGen`, `not_reflTransGen_of_monotone` | |
| `Stable`, `chain_stable`, `impossible_of_stable` | `of_reflTransGen_of_stable`, `not_reflTransGen_of_stable` | |
| `chemWorld` (Axiom C) | `ChemStep A` | |
| `net r q` in a theorem about every reaction | `(A *ᵥ ν) k` | A |
| `chem_conserved`, `chem_impossible` | `mulVec_eq_of_chemStep`, `mulVec_eq_of_reflTransGen`, `not_reflTransGen_of_mulVec_ne`, `not_reflTransGen_of_coordinate_ne` | A (pattern `mulVec_…_of_isBalanced`) |
| (new) | `amountAfterExtents`, `mulVec_add_smul_of_isBalanced`, `mulVec_amountAfterExtents_of_isBalanced`, `IsBalanced.intCast` | A |
| `chain_chem_iff` | `reflTransGen_chemStep_iff_isBalanced` | |
| `not_excluded_iff`, `reach_sound`, `reach_complete` | `reflTransGen_chemStep_iff` | |
| `StateEq`, `SameAmounts` in the limit theorems | `A *ᵥ a = A *ᵥ b` | |
| `AdmissibleWorld`, `chem_admissible`, `robust`, `robust_extension`, `Extends` | `IsAdmissible`, `IsAdmissible.reflTransGen`, `IsAdmissible.not_reflTransGen` | |
| `libWorld`, `lib_admissible`, `lib_extends` | `ReactionStep`, `isAdmissible_reactionStep` | |
| `any_claim_with_added_input` | `exists_input_reflTransGen` | |
| `wsum`, `wnet` | data: `weightedSum`, `weightedNet`; theory: `exactMass`, `netMass`, `w ⬝ᵥ (A *ᵥ a)` | A (`exactMass`) |
| `wsum_append`, `wnet_append` | `weightedSum_append`, `weightedNet_append`; `exactMass_append` | |
| `wsum_eq`, `wnet_eq`, `wsum_congr` | `exactMass_eq_sum`, `netMass_eq_sum`, `exactMass_congr` | |
| `wnet_balanced` | `netMass_eq_zero_of_isBalanced` | |
| `weight_conserved`, `weight_impossible` | `dotProduct_mulVec_eq_of_reflTransGen`, `vecMul_dotProduct_eq_of_reflTransGen`, `not_reflTransGen_of_weight_ne` | |
| `isum`, `lsum`, `bnd`, `lt_bnd` and their lemmas | `∑` over a `Finset` | Mathlib |
| `Observed atoms l b`, `RemainderOK` | `Observed p b := ∃ ρ, 0 ≤ ρ ∧ b = p + ρ` | |
| `budget_bound`, `yield_bound`, `net_nonneg`, `part_le_net`, `NonNeg` | `coordinate_le_of_observed`, `budget_bound`, `not_observed_of_budget_lt` | |
| `budget_iff`, `budget_complete_atoms`, `labelled_products_not_excluded`, `atomSp`, `freeAtoms` | `exists_observed_iff` | |
| `label_budget`, `label_over_budget_impossible` | `budget_bound`, `not_observed_of_budget_lt`; from data: `Bridge.not_observed_of_net_lt` | |
| `combo`, `ydot`, `yflux`, `column`, `vec` | `Matrix.mulVec`, `⬝ᵥ`, `Matrix.vecMul`, `![…]` | Mathlib |
| `certificate_no_flux` | `not_exists_flux_of_certificate`; for a conserved total: `not_exists_mulVec_eq_of_isBalanced` | |
| `le_certificate` | `not_exists_le_of_certificate` | |
| `composite_impossible`, `obsCol`, `combo_budget`, `SatRows` | `not_observed_of_composite_certificate` | |
| `ratio_impossible` | `mul_ne_mul_of_bounds`, `not_exists_shared_factor` | |
| `Interval`, `Interval.Contains`, `TrueIn S t f I` | data: `Nano.Interval`; theory: `exactMass t f ∈ Set.Icc lo hi` | Mathlib |
| `Within S E w t` | `∀ q, |t q - w q| ≤ E q` | |
| `iabs` | `Int.natAbs`, `|·|` | Mathlib |
| `allowance` | data: `Nano.allowance`; theory: `allowance` | |
| `wsum_error`, `term_error` | `abs_exactMass_sub_le` | |
| `Misses`, `Agrees` | `Nano.Misses`, `Nano.Agrees` | |
| `misses_sound`, `Refuted`, `refuted_of_misses` | `exactMass_notMem_Icc`; from data: `Bridge.exactMass_notMem_Icc_of_misses`, `Bridge.Refuted`, `Bridge.refuted_of_misses` (now about every real mass table) | |
| `pair_diff`, `pair_impossible`, `PairRefuted`, `pairRefuted_of_misses` | `exactMass_mem_Icc_sub`, `pair_impossible`; from data: `Bridge.pair_impossible_of_misses`, `Bridge.PairRefuted`, `Bridge.pairRefuted_of_misses` | |
| `stdAllowance`, `softAllowance`, `hWideAllowance` | `Nano.stdAllowance`, `Nano.softAllowance`, `Nano.hWideAllowance` | |
| `monoMass`, `isoMass` | `Nano.monoMass`, `Nano.isoMass` | |
| `massNumber`, `isoMassNumber` | unchanged; `nominalMass f` for a composition | A (`massNumber`, `nominalMass`) |
| `mass f` | `Nano.exactMass f` | A (`exactMass`) |
| `isoKey`, `elementOf`, `heavyIsotopes`, `substitute`, `substituteAll`, `amount_substitute` | unchanged | |
| `label_le_atoms`, `too_many_labels_impossible` | `le_amount_of_substitute`, `not_nonneg_amount_substitute` | |
| `mass_shift`, `mass_shift_all`, `shiftSum` | `Nano.exactMass_substitute`, `Nano.exactMass_substituteAll`, `Nano.labelShift`; theory: `exactMass_append_exchange` | |
| `peptideFormula`, `neutral`, `protonated` | unchanged | |
| `neutral_charge`, `protonated_charge` | `amount_neutral_zero`, `amount_protonated_zero` | |
| `mass_protonated`, `full_label_shift` | `Nano.exactMass_protonated`, `Nano.exactMass_substitute_all` | |
| `InBox`, `vecFormula`, `boxLo`, `boxHi`, `box_bounds`, `box_contains`, `box_mass`, `box_excludes` | `exactMass_eq_sum_of_amount_eq_zero`, `exactMass_mem_Icc_of_bounds`, `add_exactMass_notMem_Icc_of_bounds` | |
| `any_mass_reachable`, `any_gap_closed` | `Nano.exists_formula_exactMass_eq`, `Nano.exists_formula_add_exactMass_eq` | |
| `ptmTable` (`Strong/PTMData.lean`) | `ptmTable` (`Data/PTM.lean`) | |
| check files `Strong/*Check.lean`, `Strong/MustFail/False.lean`, `Strong/Audit.lean`, `Audit.lean` | `BioCoreTest/…Tests.lean`, `MustFail/False.lean`, `BioCoreTest/Audit.lean` | |
| `tools/strong_gen_masses.py`, `tools/strong_gen_isotopes.py` | `tools/gen_masses.py`, `tools/gen_isotopes.py` | |

New in 0.4 without a counterpart in 0.3: `not_exists_mulVec_eq_of_isBalanced`, `netMass`,
`BioCore.Chemistry.Polymer` (`exactMass_chainFormula`, `exactMass_residue`,
`exactMass_chainFormula_eq_monomers`, `netMass_elongation`), the bridge (`compositionMatrix`, `coeff`,
`isBalanced_iff`, `isBalanced_real`, `speciesMatrix`, `ofAmounts`, `not_reflTransGen_of_net_ne`,
`not_observed_of_net_lt`, `exactMass_intCast`, `allowance_intCast`).

Removed without a counterpart: `impossible_of_abstraction`, `labelAtomsFrom`, `labelAtomsFrom_mono`,
`chain_of_reach`, `chain_of_reachS`, `no_library_reaches` (the kernel theorem `not_reach_of_net_ne` states
it), `jump` and its lemmas, `within_self`, `RoundsTo4`.

Where the notion differs from `atlas-lean`: there `exactMass` and `nominalMass` sum over the atoms of a
molecule given as a finite set; here they sum over a composition written as pairs (quantity, amount), with
the charge as a quantity whose table entry is minus the electron mass. `isotopeShift` of `atlas-lean` is
another notion and its name is not used here.
