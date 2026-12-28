# Priorities: which theorems to prove next

Status on 2026-12-24. The analysis of that day ranked nineteen candidates; nine were proved the same day
and are in the library. This file keeps the criteria, the outcome, and what is planned next. The analysis
as first written, with every candidate and its proof route, is in the git history (commit `cc6ba05`).

## 1. Criteria (fixed before the candidates were collected)

Each candidate is scored on five tests. The first four are yes / partly / no; the fifth is an estimate.

1. **Verdict.** The theorem gives a person with data they can realistically have (measured amounts,
   exchange rates, masses, heats, equilibrium constants, concentration ranges) a refusal with a
   certificate or an acceptance with a witness. A theorem that only restates a definition scores no.
2. **Unknowns.** The verdict holds for every chain of chemical steps or every reaction network over the
   species, known or unknown. A theorem that needs a complete list of reactions, a rate law or a mechanism
   scores no.
3. **Form.** The statement fits the standard form of formal statements in science ([statements.md](statements.md)): every
   assumption a hypothesis, short auditable definitions, the conclusion in Mathlib vocabulary, no reliance
   on junk values. Tested by writing it as a `def … : Prop` that compiles against the core.
4. **Not yet formalized.** The result is not already in Mathlib, in atlas-lean at the pinned commit, or in
   another public Lean development found by the searches. If it is, the entry says "import, do not prove".
5. **Effort.** Estimated days of continuous work to a kernel-checked proof on the current core.

A candidate is ranked by the number of yes answers on tests 1 to 4, ties broken by lower effort. Scientific
novelty is not a criterion: every candidate is known physics or known mathematics, and the entry says so.
The flagship (section 5) is chosen separately, by public interest and difficulty, among candidates with
yes on tests 2 and 3.

## 2. Outcome of the ranking

Tests: V verdict, U unknowns, F form, N not found formalized; y yes, p partly, n no.

| Candidate | Laws | V | U | F | N | Status |
|---|---|---|---|---|---|---|
| ceiling on a coupled yield | S | y | y | y | y | proved: `yield_lt` |
| one stoichiometry of complete oxidation | C | y | y | y | y | proved: `oxidation_balanced_iff` |
| which net conversions any network can perform | C + S | y | y | y | y | proved: `exists_network_iff` |
| measured intervals against linear balances | C (+ E as a heat row) | y | y | y | p | proved: `not_exists_within_iff_certificate` |
| a closed system never returns | S + state function | p | y | y | y | proved: `ClosedSystem.gibbs_antitoneOn`, `ClosedSystem.no_return` |
| law S does not see the potentials of the elements | C + S | n | y | y | y | proved: `admissible_add_conserved_iff` |
| every running network dissipates | S | p | y | y | y | proved: `dotProduct_net_neg` |
| at most one ideal equilibrium per class | S + ideal dilute model | y | p | y | p | proved: `ideal_equilibrium_unique` |
| an ideal equilibrium in every class | S + ideal dilute model | y | p | y | p | proved: `ideal_equilibrium_exists`, `ideal_equilibrium_existsUnique` |
| a closed system comes to rest | C + S + state function | p | y | y | p | planned: `ClosedSystemComesToRest` |
| coincidences of composition between peptides (material) | C | y | p | p | y | planned: `PeptideCompositionLattice`, to be restated |
| whole-molecule reachability against whole extents | C | p | n | p | y | planned: `ReachIffExtentsUpToPool`, form open |
| a ceiling on a yield from the balance of available electrons | C | y | y | y | p | planned: `YieldCeilingByElectronBalance` |
| a kinetic model against law S: Haldane ratios and cycles | S + E + ideal dilute model | y | p | y | p | planned: `KineticModelConsistentIffCycles` |
| where the oxygen of an oxidised compound can go | C | y | y | y | y | planned: `OxidisedMassInCarbonDioxideRange` |

Considered and not stated: consistency of an equilibrium constant at two temperatures with a reaction
enthalpy (needs temperature in the library and a constant enthalpy over the range); a heat balance with
unknown enthalpies and unknown rates (bilinear, no linear certificate); theorems of mass-action kinetics
(need a rate law); the largest yield over a fixed list of reactions (needs the list to be complete); a
unique composition from an exact mass (a computation per case).

A rate function enters only as declared data of a model under judgement. `KineticModelConsistentIffCycles`
asks whether a declared kinetic model can obey law S; it assumes no rate law, uses only the sign of each
declared rate, and makes no statement about how amounts change in time. Theorems about the dynamics under
a rate law stay outside the library.

Prior art found for the proved candidates, none read in full: black-box thermodynamics of growth
([von Stockar 2010](https://doi.org/10.1515/jnetdy.2010.024);
[Saadat et al. 2020](https://doi.org/10.3390/e22030277)); reconciliation of measured rates
([van der Heijden et al. 1994a](https://doi.org/10.1002/bit.260430103),
[1994b](https://doi.org/10.1002/bit.260430104)); oxidation of fat
([Meerman and Brown 2014](https://doi.org/10.1136/bmj.g7257); Crossref lists a correction,
10.1136/bmj.g7782, not opened); uniqueness of an ideal equilibrium
([Othmer 1976](https://doi.org/10.1016/0009-2509(76)87020-0)); damped oscillation in a closed system
([Li, Qian and Yi 2008](https://doi.org/10.1063/1.2995855)); the history of Belousov's reaction
([Winfree 1984](https://doi.org/10.1021/ed061p661)). The searches were nine web searches and a text search
of Mathlib and atlas-lean at the pinned commits; "not found" means not found by these.

Prior art found for the two statements planned on 2026-12-28, none read in full: the degree-of-reduction
balance of fermentation ([Erickson, Minkevich and Eroshin 1978](https://doi.org/10.1002/bit.260201008);
[Erickson, Selga and Viesturs 1978](https://doi.org/10.1002/bit.260201009);
[Roels 1980](https://doi.org/10.1002/bit.260221202)); Haldane relations and Wegscheider conditions for
kinetic models ([Ederer and Gilles 2007](https://doi.org/10.1529/biophysj.106.094094);
[Liebermeister and Klipp 2006](https://doi.org/10.1186/1742-4682-3-41)). In atlas-lean at the pinned
commit: a Haldane relation for the elementary mechanism E + S ⇌ C ⇌ E + P at its equilibrium
(`Domains/Biology/Dynamics/ReversibleMichaelisMenten.lean`) and the theoretical yield of one reaction
from its extent (`PhyslibExt/Chemistry/Stoichiometry/Extent.lean`); no statement on cycles of a kinetic
model or on the degree of reduction was found by a text search there and in Mathlib, or by one web search.

## 3. Planned next, in order

1. **`ClosedSystemComesToRest`** (about 3 days). The only statement whose proof needs laws C and S and the
   state function at once. Route: conserved positive weights and the lower bound `ε` give a compact
   region that holds the trajectory; the Gibbs energy decreases and is bounded below, so it converges; the
   dissipation is continuous on the region and the trajectory is Lipschitz, so the dissipation tends to
   zero (Barbalat's lemma, atlas-lean `MathlibExt/Analysis/Control/Barbalat.lean`,
   `tendsto_zero_of_hasDerivAt_of_uniformContinuousOn`, a new allowlisted import; or directly by the mean
   value inequality, as in Lemma 3.23 of arXiv:2612.13307, read through a research summary); a limit point
   with zero dissipation has zero rates by law S. Persistence (no amount approaches zero) is a
   hypothesis: proving it is the hard part of the mass-action theory and is not attempted. If the
   distance form fails, the fallback is "every limit point is a state where nothing reacts".
2. **`PeptideCompositionLattice`** (2 to 3 days, material). To be restated for neutral residues and
   protonated ions first; then a whole-number matrix with a whole-number inverse that carries the
   composition matrix of the 21 residues to a triangular form, checked by kernel computation.
3. **`ReachIffExtentsUpToPool`** (form open). It speaks about a listed set of reactions and may need
   further premises; lowest priority.
4. **`YieldCeilingByElectronBalance`** (under a day). Route: the weighted total `(w ᵥ* A) ⬝ᵥ a` is
   conserved along every chain (`vecMul_dotProduct_eq_of_reflTransGen`); a non-negative remainder adds a
   non-negative amount of it (as in `coordinate_le_of_observed`); the yield form divides by the weight of
   the product. To go with it in the material: the degree of reduction of the ChEBI species, and
   glucose to ethanol, lactic acid and succinic acid as tests. The instance "at most 2 ethanol per
   glucose" and the false variant with O₂ among the species were checked in Lean before the statement was
   added.
5. **`KineticModelConsistentIffCycles`** (2 to 3 days). Route: for a reaction with a nonzero column the
   logarithm of the reaction quotient takes every real value at positive amounts, so law S and the sign
   condition force `(Sᵀ *ᵥ μ₀) j = -RT * log (H j)`; a zero column forces `log (H j) = 0`; then `equilibriumConstants_consistent_iff` gives the cycles. With each `H j` known
   within a range the same route ends in `fromSpeciesValuesWithin_iff`. A reaction declared irreversible
   has no ratio and is outside the statement. A triangle of isomerisations with ratios `2, 1/2, 1`
   (consistent) and `2, 2, 2` (refused, with its cycle) was checked in Lean before the statement was added.
6. **`OxidisedMassInCarbonDioxideRange`** (half a day). Route: the rows for carbon, hydrogen and the
   labelled oxygen give `e 2 + e 3 + e 4 = x`, `e 5 + e 6 = y / 2` and `e 3 + 2 * e 4 + e 6 = z`, so with
   non-negative products `L = z - e 6` lies between `z - y / 2` and `z`, and between `0` and `2 * x`; for
   the converse take `e 4 = L / 2`, `e 3 = 0`, `e 6 = z - L` and solve the rest. It goes with
   `oxidation_balanced_iff` and `netMass_eq_zero_of_isBalanced`, which already say that the stoichiometry
   is one and that no mass is lost. The statement was proved in a scratch file before it was added. Its
   use: a survey found that most of 150 doctors, dietitians and trainers thought that fat lost in weight
   loss is converted to energy or heat (Meerman and Brown 2014, https://doi.org/10.1136/bmj.g7257;
   abstract and reports of it read, not the full text). Conservation refuses that for every pathway, and
   this statement says how much of the answer conservation gives: all carbon in CO₂, and the share of
   the mass within a range, the measured 84 % being inside it and not derivable from balance.

Both statements were read by a second reader who saw only the Lean text and the definitions it uses, not
the docstrings. The reader found both true as stated and not vacuous, by pen-and-paper argument, and
asked for the limits now named in the docstrings: for the first, an upper bound that is not claimed to be
attained, no species of negative weight anywhere in the list, and no second substrate of positive weight;
for the second, every species internal, a cycle as any vector of the kernel, and no irreversible reaction.

Small extensions worth doing with the above: the heat exchanged by a closed system over an interval equals
the difference of an enthalpy that is a function of state (law E in the closed-system setting); a variant
of `not_exists_within_iff_certificate` for one-sided and missing intervals; `v t = 0` on the closed
interval and the weaker premise `G (c t₁) ≤ G (c t₂)` in `no_return`.

Needs data that the repository does not have: a ceiling on ATP per glucose for every metabolism
(`yield_lt` with Gibbs energies of formation and concentration ranges, with sources, in the material).

## 4. Targets in atlas-lean that are close

atlas-lean keeps statements awaiting proofs in `library/WantedExt/` (`theorem_wanted`; "established
results awaiting Lean proofs, and open problems"). Read at the pinned commit `5bb0413`: 96 files under
`WantedExt/Chemistry`, 882 under `WantedExt/Biology`. Those in BioCore's direction are established results,
not open problems. The ones that need no rate law:

| Target (path under `library/WantedExt/`) | Relation to BioCore |
|---|---|
| `Chemistry/ThermodynamicsCoagulation/ShapiroShapleyChemicalEquilibriumUniquenessWanted.lean` | the mole-fraction form with existence, compactness, strict convexity, element potentials and the mass-action condition; `ideal_equilibrium_unique` and `ideal_equilibrium_exists` are the amount form of its core |
| `Chemistry/ReactionQuotientWanted.lean` | reaction quotient against the equilibrium constant, with charges and an electric potential; near `potentialOfActivity` |
| `Chemistry/ThermodynamicsCoagulation/LeChatelierBraunThermodynamicStabilityWanted.lean` | thermodynamic stability; the target was not read in detail; not started here |
| `Chemistry/ThermodynamicsCoagulation/CaratheodoryAdiabaticInaccessibilityTheoremWanted.lean`, `LiebYngvasonAxiomaticEntropyTheoremWanted.lean` | axiomatic second law; a project of its own |

Most other chemistry and reaction-network targets there assume mass-action kinetics (Clarke, Hárs–Tóth,
Wei–Prater, the persistence, permanence and boundedness statements for weakly reversible networks) and are
outside BioCore's scope. The feasible-flux definition and the loop law that BioCore imports were such
targets and are proved upstream.

Not verified from here (GitHub access to that repository is not enabled in the working session; from a
research summary of 2026-12-24): pull requests that may already prove `reactionQuotient_spec` (#27923) and
supply the molar reaction Gibbs energy (#44506); a target `tangent_plane_stability` added after the pin
(#23472); claimed machine-checked proofs in 2026 of the global attractor, persistence and boundedness
conjectures for mass-action systems (OpenAI; arXiv:2610.30808; arXiv:2612.13307), none found refereed.
Check their state before starting work meant for upstream.

## 5. The flagship in public words

`ClosedSystem.no_return` is proved; `ClosedSystemComesToRest` is planned. Take any set of chemical
reactions, known or not, in a sealed vessel at fixed temperature and pressure, and assume only that each
reaction that runs, runs down its Gibbs energy, and that the Gibbs energy is a function of the amounts
present. Then the system never returns to a state it has left. A living cell runs cycles that return to
the same state; no sealed chemical system can sustain one. The physics is textbook; what is new is the
kernel-checked statement without a rate law.

### What a public sentence may say

- May say: "A computer-checked proof that no sealed chemical system, whatever reactions it contains, can
  return to a state it has left; a sustained cycle needs a flow of matter or energy." "The proof assumes
  three textbook laws and no knowledge of the reactions."
- May say with the caveats: "comes to rest", only with "provided no substance runs out" (persistence);
  "equilibrium" only with "if no reaction is frozen".
- Must not say: "proof that life is impossible in a closed system" without "sustained" or "indefinitely";
  "closed systems cannot oscillate" or "every oscillation dies out" (they can oscillate transiently, and
  the theorem excludes exact return only); "new law of nature" or "discovery" (the physics
  is known; the contribution is the machine-checked statement without a rate law); anything about how long
  a sealed system can live.
