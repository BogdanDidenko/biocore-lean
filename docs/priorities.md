# Priorities: which theorems to prove next

Status: analysis of 2026-12-24. Nothing here is a theorem; statements are candidates.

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
