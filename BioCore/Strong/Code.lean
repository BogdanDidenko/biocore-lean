import BioCore.CentralDogma
/-!
# BioCore.Strong.Code

Impossibility from the genetic code as a finite table.

**Axiom G (the code is a function).** A coding sequence is read in codons, each codon has one
meaning, under a stated translation table. This is the kernel's `decodeCDS`; the table is data
(NCBI `gc.prt`).

* `decode_length`: a sequence that decodes to a protein of `n` residues has exactly `3 * (n + 1)`
  nucleotides. A longer protein from that sequence, or that protein from a shorter sequence, is
  impossible.
* `snv_impossible`: if no pair of codons for amino acids `x` and `y` differs in exactly one position,
  then no single-nucleotide substitution, in any gene, turns `x` into `y`.
* `codon_snv_impossible`: the same for one stated reference codon.

Kind: 1b (given the table and, for the last, the reference sequence). Not covered: insertions,
deletions, substitutions of two or more nucleotides, recoding, RNA editing.
-/
namespace BioCore.Strong
open BioCore

theorem readCodons_length : ∀ (r : List RNt) (l : List Codon), readCodons r = some l → r.length = 3 * l.length
  | [], l, h => by simp [readCodons] at h; subst h; rfl
  | [_], _, h => by simp [readCodons] at h
  | [_, _], _, h => by simp [readCodons] at h
  | a :: b :: c :: t, l, h => by
    simp only [readCodons, Option.map_eq_some_iff] at h
    obtain ⟨l', h1, h2⟩ := h
    have := readCodons_length t l' h1
    subst h2
    simp only [List.length_cons]; omega

theorem translateBody_length (g : GeneticCode) : ∀ (cs : List Codon) (i : Nat) (p : List AA),
    translateBody g cs i = .ok p → cs.length = p.length + 1
  | [], _, _, h => by simp [translateBody] at h
  | c :: t, i, p, h => by
    unfold translateBody at h
    cases hc : g.aa c with
    | none =>
      cases t with
      | nil => simp [hc] at h; subst h; rfl
      | cons _ _ => simp [hc] at h
    | some a =>
      cases t with
      | nil => simp [hc] at h
      | cons d u =>
        simp only [hc] at h
        cases hr : translateBody g (d :: u) (i + 1) with
        | ok q =>
          simp only [hr, Decoded.ok.injEq] at h
          have := translateBody_length g (d :: u) (i + 1) q hr
          subst h
          simp only [List.length_cons] at this ⊢; omega
        | rejected w => simp [hr] at h

/-- **A coding sequence that decodes to `n` residues has exactly `3 * (n + 1)` nucleotides.** -/
theorem decode_length (g : GeneticCode) (r : List RNt) (p : List AA) (h : decodeCDS g r = .ok p) :
    r.length = 3 * (p.length + 1) := by
  unfold decodeCDS at h
  cases hr : readCodons r with
  | none => simp [hr] at h
  | some l =>
    cases l with
    | nil => simp [hr] at h
    | cons c t =>
      simp only [hr] at h
      have hlen := readCodons_length r (c :: t) hr
      by_cases hs : g.start c = true
      · simp only [hs, ite_true] at h
        cases hb : translateBody g t 1 with
        | ok q =>
          simp only [hb, Decoded.ok.injEq] at h
          have := translateBody_length g t 1 q hb
          subst h
          simp only [List.length_cons] at hlen ⊢; omega
        | rejected w => simp [hb] at h
      · simp [hs] at h

/-- Refusal form: a protein of another length than a third of the sequence, minus the stop. -/
theorem decode_wrong_length_impossible (g : GeneticCode) (r : List RNt) (p : List AA)
    (h : r.length ≠ 3 * (p.length + 1)) : decodeCDS g r ≠ .ok p :=
  fun e => h (decode_length g r p e)

/-! ## Single-nucleotide substitutions -/

theorem mem_allCodons (c : Codon) : c ∈ allCodons := by
  obtain ⟨x, y, z⟩ := c
  cases x <;> cases y <;> cases z <;> decide

/-- The two codons differ in exactly one position. -/
def differ1 (c d : Codon) : Bool :=
  (if c.1 = d.1 then 0 else 1) + (if c.2.1 = d.2.1 then 0 else 1) + (if c.2.2 = d.2.2 then 0 else 1) == 1

/-- Finite check: some codon for `x` and some codon for `y` differ in exactly one position. -/
def snvB (g : GeneticCode) (x y : AA) : Bool :=
  allCodons.any fun c => allCodons.any fun d =>
    decide (g.aa c = some x) && decide (g.aa d = some y) && differ1 c d

/-- **If the check fails, no single-nucleotide substitution turns `x` into `y`, in any gene.** -/
theorem snv_impossible (g : GeneticCode) (x y : AA) (h : snvB g x y = false) :
    ∀ c d : Codon, g.aa c = some x → g.aa d = some y → differ1 c d = false := by
  intro c d hc hd
  cases hdiff : differ1 c d with
  | false => rfl
  | true =>
    have : snvB g x y = true := by
      unfold snvB
      rw [List.any_eq_true]
      refine ⟨c, mem_allCodons c, ?_⟩
      rw [List.any_eq_true]
      exact ⟨d, mem_allCodons d, by simp [hc, hd, hdiff]⟩
    rw [h] at this; cases this

/-- Finite check for one reference codon: some codon for `y` is one substitution away from `c`. -/
def codonSnvB (g : GeneticCode) (c : Codon) (y : AA) : Bool :=
  allCodons.any fun d => decide (g.aa d = some y) && differ1 c d

/-- **If the check fails, no single-nucleotide substitution of this codon gives `y`.** -/
theorem codon_snv_impossible (g : GeneticCode) (c : Codon) (y : AA) (h : codonSnvB g c y = false) :
    ∀ d : Codon, g.aa d = some y → differ1 c d = false := by
  intro d hd
  cases hdiff : differ1 c d with
  | false => rfl
  | true =>
    have : codonSnvB g c y = true := by
      unfold codonSnvB
      rw [List.any_eq_true]
      exact ⟨d, mem_allCodons d, by simp [hd, hdiff]⟩
    rw [h] at this; cases this

/-- The 20 standard amino acids. -/
def standardAA : List AA :=
  [.A, .R, .N, .D, .C, .Q, .E, .G, .H, .I, .L, .K, .M, .F, .P, .S, .T, .W, .Y, .V]

/-- Unordered pairs of different items of a list. -/
def unorderedPairs {α : Type} : List α → List (α × α)
  | [] => []
  | x :: t => t.map (fun y => (x, y)) ++ unorderedPairs t

end BioCore.Strong
