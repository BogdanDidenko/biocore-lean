# Priorities: which theorems to prove next

Status: analysis of 2026-12-24. **Update, same day: candidates 1 to 7 and 9 of section 4 are proved** (`Laws/NetConversion.lean`, `Laws/ClosedSystem.lean`, `Laws/IdealEquilibrium.lean`, `Theory/Oxidation.lean`, `Theory/Reconciliation.lean`; tests in `BioCoreTest/Combined.lean`). Still planned: candidate 8 (`ClosedSystemComesToRest`) and the two older statements. The text below is the analysis as written before the proofs.

## 1. Criteria (fixed before the candidates were collected)

Each candidate is scored on five tests. The first four are yes / partly / no; the fifth is an estimate.

1. **Verdict.** The theorem gives a person with data they can realistically have (measured amounts,
   exchange rates, masses, heats, equilibrium constants, concentration ranges) a refusal with a
   certificate or an acceptance with a witness. A theorem that only restates a definition scores no.
2. **Unknowns.** The verdict holds for every chain of chemical steps or every reaction network over the
   species, known or unknown. A theorem that needs a complete list of reactions, a rate law or a mechanism
   scores no.
3. **Form.** The statement fits the standard form of formal statements in science (section 3): every
   assumption a hypothesis, short auditable definitions, the conclusion in Mathlib vocabulary, no reliance
   on junk values. Tested by writing it as a `def … : Prop` that compiles against the core.
4. **Not yet formalized.** The result is not already in Mathlib, in atlas-lean at the pinned commit, or in
   another public Lean development found by the searches. If it is, the entry says "import, do not prove".
5. **Effort.** Estimated days of continuous work to a kernel-checked proof on the current core.

A candidate is ranked by the number of yes answers on tests 1 to 4, ties broken by lower effort. Scientific
novelty is not a criterion: every candidate is known physics or known mathematics, and the entry says so.
The flagship (section 6) is chosen separately, by public interest and difficulty, among candidates with
yes on tests 2 and 3.

## 2. Where the candidates came from

Four sources: (a) pairs and the triple of the admitted laws C, S and E, because no core theorem used two
laws at once; (b) textbook chemical thermodynamics; (c) practice in bioprocess engineering: reconciliation
of measured rates against balances, and black-box thermodynamics of growth; (d) mass spectrometry, where
the two older planned statements come from.

What the searches were: 9 web searches on 2026-12-24 and a text search of Mathlib and atlas-lean at the
pinned commits. This is fewer than three searches per candidate, and "not found" below means not found by
these searches. The papers named were read as abstracts or as an automatic account of their pages; none
was read in full, and each is marked.

## 3. How statements are written

See [statements.md](statements.md).

## 4. The candidates, ranked

Tests: V verdict, U unknowns, F form, N not yet formalized; y yes, p partly, n no. Effort in days.
"Stated" means a compiled `def … : Prop` in `BioCore/Plan.lean`.

| # | Candidate | Laws | Plain sentence | V | U | F | N | Effort | Stated |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `YieldCeiling` | S | A network that turns over one unit of a driving conversion together with `y` units of an uphill one has `y` below the ratio of the two Gibbs energies; for every network | y | y | y | y | 0.5 | yes |
| 2 | `OxidationStoichiometryForced` | C | Every C, H, O compound has exactly one stoichiometry of complete oxidation, whatever the pathway | y | y | y | y | 0.5 | yes |
| 3 | `NetConversionRealizableIff` | C + S | With potentials known within bounds, a net conversion is performed by some network exactly when it is balanced and one explicit inequality holds | y | y | y | y | 1 | yes |
| 4 | `IntervalReconciliation` | C (+ E as a heat row) | Measured rates within intervals are consistent with the balances exactly when no certificate exists | y | y | y | p | 1 | yes |
| 5 | `ClosedSystemGibbsAntitone`, `ClosedSystemNoReturn` | S + state function | A closed system never returns to a state it has left | p | y | y | y | 1 | yes |
| 6 | `GaugeInvariance` | C + S | Verdicts of law S do not depend on the potentials assigned to the elements | n | y | y | y | 0.25 | yes |
| 7 | `NetConversionDissipates` | S | Every running network has a net conversion of negative Gibbs energy | p | y | y | y | 0.25 | yes |
| 8 | `ClosedSystemComesToRest` | C + S + state function | A closed system that stays away from zero amounts comes to rest | p | y | y | p | 2 to 4 | yes |
| 9 | `IdealEquilibriumUnique` | S + ideal-dilute model | An ideal dilute mixture has at most one equilibrium for given totals | y | p | y | p | 1 | yes |
| 10 | `PeptideCompositionLattice` (material) | C | All coincidences of composition between peptides | y | p | p | y | 2 to 3 | yes (to be restated) |
| 11 | `ReachIffExtentsUpToPool` | C | Whole-molecule reachability against whole extents | p | n | p | y | 3 or more | yes (form open) |

Notes on the ranked candidates.

- **1, 3, 7** are one family: the second law for a network seen as a black box. 7 is the lemma, 3 the exact
  characterisation, 1 the corollary people quote. Known physics: black-box thermodynamics of microbial
  growth ([von Stockar 2010](https://doi.org/10.1515/jnetdy.2010.024) (not read in full);
  [Saadat et al. 2020](https://doi.org/10.3390/e22030277) (not read in full)). What the formal statement adds
  is the quantifier over every network. To use 1 on real material (ATP per glucose) the material needs
  Gibbs energies of formation, which the repository does not have.
- **2** is a three-row linear system; it is here because it is the general form of statements people care
  about: the respiratory quotient of a substrate, CO₂ per unit of fuel, and where the mass of fat goes
  ([Meerman and Brown 2014](https://doi.org/10.1136/bmj.g7257) (not read in full; Crossref lists a
  correction, 10.1136/bmj.g7782, not opened)).
- **4** is the interval counterpart of the statistical reconciliation used in fermentation practice
  ([van der Heijden et al. 1994a](https://doi.org/10.1002/bit.260430103) (not read in full);
  [1994b](https://doi.org/10.1002/bit.260430104) (not read in full)). It is a form of the Farkas lemma; the
  lemma is in Mathlib, atlas-lean and the core, this box form was not found. The heat balance enters as one
  more row only when the formation enthalpies are known numbers; with enthalpies and rates both unknown the
  system is bilinear and has no linear certificate (dropped, below).
- **5 and 8** are the flagship (section 6).
- **9** is known ([Othmer 1976](https://doi.org/10.1016/0009-2509(76)87020-0) (not read in full) states that
  the equilibrium of an ideal closed system is unique and that nonideal systems can have several). The
  same uniqueness, under mass action with detailed balance, is a conjunct of the formal theorem of
  [arXiv 2610.30808](https://arxiv.org/abs/2610.30808) (read as an automatic account of the page).

Considered and not stated.

| Candidate | Why not |
|---|---|
| Consistency of an equilibrium constant at two temperatures with a reaction enthalpy (S + E) | needs temperature in the library and the assumption of a constant enthalpy over the range; F no |
| Heat balance with unknown enthalpies and unknown rates | bilinear; no linear certificate; F no |
| Theorems of mass-action kinetics (deficiency zero, detailed balance) | need a rate law; U no; out of scope, and being formalized elsewhere |
| Largest yield over a fixed list of reactions | depends on the list being complete; U no; out of scope |
| Unique composition from an exact mass | a computation per case, not a theorem; F no |
| Degree-of-reduction balance follows from the element and charge balances | already proved: a combination of conserved rows is conserved (`vecMul_dotProduct_eq_of_reflTransGen`, `not_reflTransGen_of_weight_ne`) |
| A pathway is feasible within concentration ranges exactly when no certificate exists | already proved: `excludedWithinActivities_iff_certificate` |
| The heat of a net conversion does not depend on the pathway | already proved in substance: `enthalpyAdmissible_iff_fromSpeciesValues`; as a verdict it is a row of candidate 4 |

## 5. Proof routes for the top five

1. `YieldCeiling`: from candidate 7 by one division. Candidate 7: `(S *ᵥ v) ⬝ᵥ μ = v ⬝ᵥ (Sᵀ *ᵥ μ)`, a sum of
   non-positive terms with one negative. Missing lemmas: none.
2. `OxidationStoichiometryForced`: solve three equations; `ext` on `Fin 4`, `linarith`. Test: the
   triglyceride C₅₅H₁₀₄O₆ and glucose. Missing lemmas: none.
3. `NetConversionRealizableIff`: forward by candidate 7 and the bound `∑ (e⁺ lo − e⁻ hi) ≤ e ⬝ᵥ μ` on the
   box; backward by the network with the single reaction `e` and the vertex of the box that minimises
   `e ⬝ᵥ μ`. Missing lemmas: the box minimum (elementary).
4. `IntervalReconciliation`: the encoding used for `excludedWithin_iff_certificate` in
   `Laws/Direction.lean` (a block matrix over sum types, then `not_exists_flux_iff_exists_certificate`).
   Missing lemmas: none; about 150 lines by analogy.
5. `ClosedSystemGibbsAntitone` and `ClosedSystemNoReturn`: chain rule
   (`HasFDerivAt.comp_hasDerivAt`), a non-positive derivative gives `AntitoneOn`
   (`antitoneOn_of_deriv_nonpos` or the mean value theorem), then: equal ends force a constant Gibbs
   energy, a zero derivative, zero in every term, zero rates. Missing lemmas: none in Mathlib terms.

## 6. The flagship: a closed system cannot stay alive

Chosen for public interest and difficulty among candidates with yes on tests U and F. It is the only
candidate whose proof uses all three kinds of assumption at once.

### The statement in plain words

Take any set of chemical reactions, known or not, in a sealed vessel at fixed temperature and pressure.
Assume only: (C) the reactions conserve mass; (S) each reaction that runs, runs down its Gibbs energy;
(E-type) the Gibbs energy is a function of the amounts present, with the chemical potentials as its
partial derivatives. No rate law, no mechanism, no list of reactions. Then:

1. the Gibbs energy never increases (`ClosedSystemGibbsAntitone`);
2. the system never returns to a state it has left: if the amounts are the same at two times, nothing
   reacted in between (`ClosedSystemNoReturn`). So no cycle can be sustained;
3. if the amounts stay away from zero and the rates depend continuously on the amounts, the system
   approaches the set of states where nothing reacts (`ClosedSystemComesToRest`). Such a state is a
   chemical equilibrium when no reaction is frozen; convergence to a single state is not claimed.

A living cell runs cycles that return to the same state: the cell cycle, metabolic cycles, turnover at
steady state with nonzero fluxes. By 2 no sealed chemical system can do that, whatever its chemistry.
Persistent life needs exchange with its surroundings.

### The formal statements

In `BioCore/Plan.lean`, section 2: `potentialForm`, the structure `ClosedSystem` (three fields: balance,
potential, direction, and continuity of the Gibbs energy at the start) and the three propositions. Time
runs from `0`; the potentials are needed only at later times, so a species may be absent at the start. Definitions the reader must trust: `Admissible` (law S,
one line after unfolding), `potentialForm` (one line), `ClosedSystem` (four lines). Everything else is
Mathlib.

### What is assumed, said plainly

- Fixed temperature and pressure; one well-mixed phase is not assumed, but `G` must be a differentiable
  function of the amounts along the trajectory.
- Statement 3 assumes **persistence** (amounts stay at least `ε` above zero). Proving persistence instead of
  assuming it is the hard part of the mass-action theory (most of the 9,300 lines of arXiv 2610.30808) and
  is not attempted.
- Statement 3 assumes the rates are a continuous function of the amounts. Statements 1 and 2 assume nothing
  about the rates beyond their signs.
- Law C is used in statement 3 only: conserved positive weights (the molar masses) bound the amounts, which
  with persistence gives a compact region.
- Nothing is said about how long the approach takes. A sealed system can oscillate many times before it
  stops, as the Belousov–Zhabotinsky reaction does in a beaker.

### Prior art

- The physics is textbook: in a closed system at fixed temperature and pressure the Gibbs energy
  decreases, and sustained oscillation about equilibrium is impossible. Damped oscillation far from
  equilibrium is possible ([Li, Qian and Yi 2008](https://doi.org/10.1063/1.2995855) (not read in full)).
  Belousov's report of an oscillating reaction was rejected at first on thermodynamic grounds
  ([Winfree 1984](https://doi.org/10.1021/ed061p661) (not read in full)); the resolution is exactly the
  difference between "cannot oscillate" (false) and "cannot return" (the theorem).
- Formalized: global convergence for mass-action systems with detailed balance, in Lean 4
  ([arXiv 2610.30808](https://arxiv.org/abs/2610.30808), read as an automatic account of the page). That
  theorem assumes a rate law and proves persistence; ours assumes no rate law and, for statement 3,
  assumes persistence. Neither contains the other.
- Not found by the searches: a kernel-checked statement of 1 to 3 without a rate law.

### Proof outline

| Step | Content | Tools | Days |
|---|---|---|---|
| L1 | `potentialForm μ d = μ ⬝ᵥ d` | `simp` | 0.1 |
| L2 | derivative of `t ↦ G (c t)` is `v t ⬝ᵥ (Sᵀ *ᵥ μ (c t))` | `HasFDerivAt.comp_hasDerivAt`, L1 | 0.2 |
| L3 | that derivative is `≤ 0`, and `= 0` only if `v t = 0` | `admissible_iff` | 0.2 |
| T1 | `ClosedSystemGibbsAntitone` | mean value theorem on `Set.Ici 0` | 0.3 |
| T2 | `ClosedSystemNoReturn` | T1, L3, constant function has zero derivative, `c` constant from zero derivative | 0.5 |
| L4 | the region `{x | ε ≤ x i, w ⬝ᵥ x = w ⬝ᵥ c 0}` is compact and holds the trajectory | law C, `isCompact_of_isClosed_isBounded` | 0.5 |
| L5 | `G ∘ c` converges; the dissipation `D (c t)` is uniformly continuous | compactness, Lipschitz bound on `c` | 0.7 |
| L6 | `D (c t) → 0` | Barbalat's lemma, atlas-lean `MathlibExt/Analysis/Control/Barbalat.lean` (`tendsto_zero_of_hasDerivAt_of_uniformContinuousOn`; a new allowlisted import), or directly by the mean value inequality | 0.5 |
| T3 | `ClosedSystemComesToRest` | L6, compactness, law S at the limit point | 0.7 |
| | Tests: a two-species reversible reaction with an explicit solution satisfies every hypothesis (non-vacuity); a false variant ("the Gibbs energy is constant") is refused | | 0.5 |

About four days of continuous work with reviews and a full build; the weak form (T1, T2) alone about one
day. If L6 fails as planned, T3 can be weakened to "every limit point of the trajectory is a state where
nothing reacts", which needs no distance.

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

### Two runner-ups

- **A ceiling on ATP per glucose for every possible metabolism** (`YieldCeiling` plus energies). Half a day
  for the core theorem. The public number needs Gibbs energies of formation and concentration ranges in the
  material, with their sources; conditional on those data. Risk: the ceiling that pure thermodynamics gives
  is far above the 30 or so ATP that cells make, which may read as weak.
- **Where the fat goes** (`OxidationStoichiometryForced` applied to a triglyceride). Half a day. Every atom
  of carbon in the fat leaves as CO₂ by any pathway; the share of the fat's mass that leaves as CO₂ rather
  than water (the 84 % of Meerman and Brown) needs a convention for the oxygen atoms and is not a
  consequence of conservation alone. Good as a first public example because it is short and checkable by
  hand.

## 7. Independent reading of the statements

A second agent that had not seen this work read the ten formal statements against their plain sentences
and looked for counterexamples, degenerate cases and junk values. It built nothing; its verdicts are by
reasoning. Result: no false and no vacuous statement found. Changes made after its report:

- docstrings corrected where they claimed more than the formula (`NetConversionRealizableIff`,
  `OxidationStoichiometryForced`, `ClosedSystemNoReturn`, the former "approaches equilibrium"), and
  `IdealEquilibriumUnique` now names its model as ideal dilute (activity equals amount);
- `ClosedSystemApproachesEquilibrium` renamed `ClosedSystemComesToRest`: it reaches states with zero
  rates, which are equilibria only when no reaction is frozen;
- time: derivatives from the right at `0` (`HasDerivWithinAt … (Set.Ici 0)`), and the potentials and law S
  required only for `0 < t`, so that a start with an absent species is covered;
- `IntervalReconciliation`: two ordering hypotheses removed as unnecessary.

Offered and not taken yet, to decide when each is proved: `v ≠ 0` inside the existential of candidate 3 in
place of `e ≠ 0`; the division-free form of `YieldCeiling`; `v t = 0` on the closed interval and the
weaker premise `G (c t₁) ≤ G (c t₂)` in `ClosedSystemNoReturn`; the rest set restricted to the conserved
class of the start in `ClosedSystemComesToRest`; a variant of candidate 4 for one-sided intervals.
