module

public import Mathlib.Logic.Relation
public import Mathlib.Order.Basic
/-!

# Three forms of impossibility along any chain of admissible steps

## i. Overview

A relation `r : σ → σ → Prop` says which single steps are admissible. Nothing is assumed about which steps
exist or how many kinds there are. A chain of admissible steps is `Relation.ReflTransGen r`. The theorems
say when a state cannot be at the end of ANY chain. Every impossibility statement of the library is an
instance: a law of nature enters as the definition of the admissible step.

## ii. Key results

- `eq_of_reflTransGen`, `not_reflTransGen_of_conserved` : a quantity that no step changes separates
  unreachable states.
- `le_of_reflTransGen`, `not_reflTransGen_of_monotone` : a quantity that no step lowers.
- `of_reflTransGen_of_stable`, `not_reflTransGen_of_stable` : a property that no step destroys.

-/

@[expose] public section

namespace BioCore.Chemistry.Stoichiometry

open Relation

variable {σ : Type*} {r : σ → σ → Prop}

/-- A quantity conserved by every step is conserved along every chain. -/
theorem eq_of_reflTransGen {α : Type*} {f : σ → α} (h : ∀ a b, r a b → f a = f b) {a b : σ}
    (hab : ReflTransGen r a b) : f a = f b := by
  induction hab with
  | refl => rfl
  | tail _ hbc ih => exact ih.trans (h _ _ hbc)

/-- **Impossible by a conserved quantity.** -/
theorem not_reflTransGen_of_conserved {α : Type*} {f : σ → α} (h : ∀ a b, r a b → f a = f b)
    {a b : σ} (hne : f a ≠ f b) : ¬ ReflTransGen r a b :=
  fun hab => hne (eq_of_reflTransGen h hab)

/-- A quantity that no step lowers does not go down along any chain. -/
theorem le_of_reflTransGen {α : Type*} [Preorder α] {f : σ → α} (h : ∀ a b, r a b → f a ≤ f b)
    {a b : σ} (hab : ReflTransGen r a b) : f a ≤ f b := by
  induction hab with
  | refl => exact le_refl _
  | tail _ hbc ih => exact ih.trans (h _ _ hbc)

/-- **Impossible by a non-decreasing quantity.** -/
theorem not_reflTransGen_of_monotone {α : Type*} [Preorder α] {f : σ → α}
    (h : ∀ a b, r a b → f a ≤ f b) {a b : σ} (hlt : ¬ f a ≤ f b) : ¬ ReflTransGen r a b :=
  fun hab => hlt (le_of_reflTransGen h hab)

/-- A property that no step destroys holds at the end of every chain that starts with it. -/
theorem of_reflTransGen_of_stable {P : σ → Prop} (h : ∀ a b, r a b → P a → P b) {a b : σ}
    (hab : ReflTransGen r a b) (ha : P a) : P b := by
  induction hab with
  | refl => exact ha
  | tail _ hbc ih => exact h _ _ hbc ih

/-- **Impossible by a stable property.** -/
theorem not_reflTransGen_of_stable {P : σ → Prop} (h : ∀ a b, r a b → P a → P b) {a b : σ}
    (ha : P a) (hb : ¬ P b) : ¬ ReflTransGen r a b :=
  fun hab => hb (of_reflTransGen_of_stable h hab ha)

end BioCore.Chemistry.Stoichiometry
