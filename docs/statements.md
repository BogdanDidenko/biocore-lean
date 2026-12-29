# How a theorem is stated here

One page, from reading how formal statements in science are written: the convergence theorem for
detailed-balanced mass-action systems ([arXiv 2610.30808](https://arxiv.org/abs/2610.30808), section 4),
the adsorption and gas-law formalization of [Bobbin et al. 2024](https://doi.org/10.1039/D3DD00077J), and
the atlas-lean files `MathlibExt/Dynamics/LaSalle.lean`, `Domains/Biology/Biophysics/EquilibriumNoRatchet.lean`,
`Domains/Chemistry/Thermodynamics/MolarReactionGibbsEnergy.lean` and
`Domains/Chemistry/ProcessBalances/OpenElementalBalance.lean` at the pinned commit. Only statements were read,
not proofs; the two papers were read as an automatic account of their pages, not in full.

## The form

1. **Every assumption is a hypothesis with a name.** A law, a model (ideal solution, a rate function), a
   regularity condition (differentiable, continuous), a sign (`0 < RT`): each is a binder of the theorem.
   Nothing is assumed in prose only. A reader finds everything the theorem needs in its first lines.
2. **Few, short, auditable definitions.** What the reader must trust is the definitions the statement
   uses; keep them to a few lines each and say in the docstring what each means physically. A definition
   that packages several hypotheses is a `structure … : Prop` with one documented field per hypothesis.
3. **The conclusion uses Mathlib's vocabulary.** `HasDerivAt`, `HasFDerivAt`, `AntitoneOn`, `Tendsto`,
   `Metric.infDist`, `IsCompact`, matrix operations. No private notion of limit, derivative or solution.
4. **Solutions are quantified, not assumed.** "For every function `c` that satisfies the equation" needs
   neither existence nor uniqueness of solutions. Do not build a flow unless the theorem is about a flow.
5. **Universality over the unknown is a quantifier.** "For every network" is `∀ n (S : Matrix …)`; "known
   or unknown reactions" means the statement has no list of reactions as data, only a property of them.
6. **An exact characterisation is an `↔` whose refuting side is a certificate**: finite data that a
   computation can check. This is the form of every completeness theorem of the library.
7. **The docstring states the result in one plain sentence, names the laws used, and gives a source** when
   the result is known.

## Traps

- **Junk values.** In Mathlib `Real.log x = 0` for `x = 0`, `x / 0 = 0`, `Metric.infDist x ∅ = 0`,
  `deriv f x = 0` where `f` is not differentiable. A statement must not become true through one of them:
  state positivity where a logarithm is used, prove nonemptiness next to a distance to a set, use
  `HasDerivAt` rather than `deriv`.
- **A list that looks complete.** A matrix with named columns fixes the species that may appear. "Complete
  oxidation" with columns for the compound, O₂, CO₂ and H₂O says nothing about a product that has no
  column, and a label followed through the reaction needs a column for every labelled form (labelled O₂
  as well as labelled CO₂ and water). A missing column is an assumption: put the column in, or name what
  is left out. Do not describe a result within a list as holding "by conservation alone". The remedy in
  the core: state the result in the universe of compositions (`BioCore/Theory/Universe.lean`), where the
  list is a premise about the boundary, and a labelled molecule as a `pool` (`BioCore/Theory/Pool.lean`);
  `BioCoreTest/ClosedLists.lean` refuses a core theorem on a written-out matrix or vector that its
  registry does not list (with a twin, as pending, or as having none with the reason).
- **Vacuous hypotheses.** Hypotheses that cannot hold together make any conclusion true. For each
  statement, exhibit one instance that satisfies the hypotheses (a test).
- **A premise that does nothing.** For each premise that names a list of species, a pool or what the end
  state holds outside them, exhibit one case
  in which it fails and the conclusion fails with it (a test). A premise without such a case is either
  not needed or not understood.
- **Existence in the bare universe.** Every composition has an opposite there, so "it can be formed" is
  empty. A statement of existence names the compositions allowed (non-negative entries, a pool).
- **The box of a pool is for amounts present.** `0 ≤ lam ≤ n * m`, with `m` the number of atoms of the
  followed element in the molecule, holds for a non-negative mixture on a pool, not for a net change of it. State label results on start and end mixtures.
- **Time domain.** A physical trajectory starts at a time; hypotheses for all real `t` exclude it. State
  them for `0 ≤ t`.
- **Boundary of the composition space.** Chemical potentials of an ideal solution are undefined at zero
  amount. Either keep the trajectory away from the boundary by a hypothesis (persistence) or prove
  persistence; do not rely on `log 0 = 0`.
- **A statement that is too strong reads well and is false.** "A closed system cannot oscillate" is false
  (damped oscillations exist); "cannot return to a state it has left" is the theorem.

## Before a statement is proved

It is written as `def Name : Prop` in `BioCore/Plan.lean` and must compile. It is read against its plain
sentence by someone who did not write it. Only then is days of proof work spent on it.
