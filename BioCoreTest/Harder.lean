module

public import BioCoreTest.Species
public import BioCoreTest.Stoichiometry
public import BioCore.Theory.Completeness
public import BioCore.Theory.Enrichment
public import BioCore.Theory.Farkas
public import BioCore.Theory.SharedUnknown
public import BioCore.Theory.SharedUnknownComplete
public import BioCore.Theory.IntegerExtents
public import BioCore.Theory.OpenBalance
public import BioCore.Theory.PolymerMass
public import BioCoreMaterial.PeptideMass
/-!

# Tests: theorems whose proofs need intermediate lemmas

Uses, on real species and on labelled illustrations, of the theorems that were added to check that the
core carries longer proofs: mass along a chain for every mass table, the embedding of the integer
reachability relation, completeness of conservation certificates, enrichment, several observations with
shared unknowns, sequence isomers, and a forced stoichiometry. Formulas: ChEBI release 257. Amounts and
masses that are not public data are illustrations.
-/

@[expose] public section

namespace BioCoreTest.Harder

open Matrix Relation BioCore BioCore.Bridge BioCore.Chemistry.Stoichiometry BioCore.Chemistry.Mass
  BioCore.Chemistry.Polymer BioCoreTest.Species

/-! ## 1. The stoichiometry of glucose combustion is forced by conservation -/

def carbonDioxide : Species := ⟨"CHEBI:16526 carbon dioxide", [(6, 1), (8, 2)]⟩

/-- The usual equation is balanced. -/
example : FSum.IsBalanced [(-1, glucose), (-6, dioxygen), (6, carbonDioxide), (6, water)] := by decide

/-- **Every balanced real vector over glucose, dioxygen, carbon dioxide and water is a multiple of
glucose + 6 O2 → 6 CO2 + 6 H2O.** No other proportion conserves carbon, hydrogen and oxygen. -/
theorem combustion_forced (ν : Fin 4 → ℝ)
    (h : IsBalanced (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water]) ν) :
    ν 1 = 6 * ν 0 ∧ ν 2 = -6 * ν 0 ∧ ν 3 = -6 * ν 0 := by
  have hC := congrFun h 6
  have hH := congrFun h 1
  have hO := congrFun h 8
  rw [mulVec_speciesMatrixReal_apply] at hC hH hO
  simp [Fin.sum_univ_four, glucose, dioxygen, carbonDioxide, water, amount] at hC hH hO
  refine ⟨by linarith, by linarith, by linarith⟩

/-- **In every chain between states of these four species, the carbon dioxide formed is six times the
glucose consumed**, for real amounts and whatever the steps are. -/
theorem carbonDioxide_six_per_glucose {a b : Fin 4 → ℝ}
    (h : ReflTransGen (ChemStep (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water])) a b) :
    b 2 - a 2 = 6 * (a 0 - b 0) := by
  have hb := combustion_forced (b - a) (reflTransGen_chemStep_iff_isBalanced.1 h)
  have := hb.2.1
  simp only [Pi.sub_apply] at this
  linarith

/-- Refused: five carbon dioxide per glucose, with dioxygen and water free. -/
example : ¬ ∃ x y : ℝ, IsBalanced (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water])
    ![-1, x, 5, y] := by
  rintro ⟨x, y, h⟩
  have := (combustion_forced _ h).2.1
  norm_num at this

/-! ## 2. Mass along a chain, for every mass table -/

/-- Whatever a chain of chemical steps does to the declared start, the total mass is the mass of the
start, under every real mass table. -/
example (m : Qty → ℝ) {b : Fin sp.length → ℝ}
    (h : ReflTransGen (ChemStep (speciesMatrixReal sp)) (fun i => (start i : ℝ)) b) :
    stateMass m sp b = stateMass m sp (fun i => (start i : ℝ)) :=
  (stateMass_eq_of_reflTransGen m h).symm

/-- Refused under the table that counts hydrogen atoms: the end state without the two protons. -/
example : ¬ ReflTransGen (ChemStep (speciesMatrixReal sp)) (fun i => (start i : ℝ))
    (fun i => (endNoProtons i : ℝ)) := by
  refine not_reflTransGen_of_stateMass_ne (fun q => if q = 1 then 1 else 0) ?_
  unfold stateMass
  change (∑ i : Fin 8, _) ≠ (∑ i : Fin 8, _)
  simp [Fin.sum_univ_succ, sp, start, endNoProtons, glucose, pyruvate, dioxygen, water,
    hydron, phosphate, glucoseU13C, pyruvate13C3, c13, exactMass]
  norm_num

/-! ## 3. The integer reachability relation inside the real theory -/

def lib : List FSum := [toTwoPyruvate]
def st0 : FSum := [(1, glucose), (10, water), (10, dioxygen), (2, phosphate)]

/-- One firing of the oxidation, with whole molecules. -/
theorem reach_st0 : Reach lib st0 (st0 ++ toTwoPyruvate) :=
  Reach.step toTwoPyruvate (by simp [lib]) (by unfold Feasible; decide) (Reach.refl _)

/-- The same step is a chain of chemical steps between the amount vectors, over the real numbers. -/
example : ReflTransGen (ChemStep (speciesMatrixReal sp))
    (fun i => (amounts sp st0 i : ℝ)) (fun i => (amounts sp (st0 ++ toTwoPyruvate) i : ℝ)) :=
  reflTransGen_of_reach
    (by intro r hr; simp only [lib, List.mem_singleton] at hr; subst hr; exact toTwoPyruvate_isBalanced)
    reach_st0 (by decide) (by decide) (by decide)

/-- The amount vectors are what one expects. -/
example : List.ofFn (amounts sp st0) = [1, 0, 10, 10, 0, 2, 0, 0] ∧
    List.ofFn (amounts sp (st0 ++ toTwoPyruvate)) = [0, 2, 9, 12, 2, 2, 0, 0] := by decide

/-- Refused: the reached state holds three pyruvate. -/
example : amounts sp (st0 ++ toTwoPyruvate) (⟨1, by decide⟩ : Fin sp.length) ≠ 3 := by decide

/-! ## 4. Every impossible net change has a conserved quantity as its certificate -/

/-- For every finite set of balanced reactions over the species of `sp2`, some linear quantity conserved by
all of them is changed by "glucose becomes glucose 6-phosphate and nothing else". Phosphorus is one such
quantity; the theorem says one always exists. -/
example {ρ : Type} [Fintype ρ] (N : Matrix (Fin sp2.length) ρ ℝ)
    (hN : ∀ j, IsBalanced (speciesMatrixReal sp2) (fun i => N i j)) :
    ∃ y : Fin sp2.length → ℝ, y ᵥ* N = 0 ∧ y ⬝ᵥ (fun i => (glcToG6pAlone i : ℝ)) ≠ 0 :=
  (not_exists_mulVec_eq_iff_exists_certificate N _).1 (phosphorylation_needs_a_phosphorus_source N hN)

/-- With no reaction at all, the certificate for a non-zero demanded change is the change itself. -/
example : ∃ y : Fin 2 → ℝ, y ᵥ* (0 : Matrix (Fin 2) (Fin 1) ℝ) = 0 ∧ y ⬝ᵥ ![1, 0] ≠ 0 :=
  ⟨![1, 0], by simp, by simp⟩

/-- Refused: a conserved quantity that is changed by a net effect of the reactions. -/
example {N : Matrix (Fin 3) (Fin 2) ℝ} {v : Fin 2 → ℝ} {y : Fin 3 → ℝ} (hy : y ᵥ* N = 0) :
    ¬ y ⬝ᵥ (N *ᵥ v) ≠ 0 :=
  fun h => h (dotProduct_eq_zero_of_mulVec_eq rfl hy)

/-! ## 4b. Reactions that run in one direction only -/

/-- Rows: glucose, lactate, hydron. One column: glucose → 2 lactate + 2 H⁺ (balanced: see below). -/
def fermentation : Matrix (Fin 3) (Fin 1) ℝ := !![-1; 2; 2]

def lactate : Species := ⟨"CHEBI:24996 lactate", [(6, 3), (1, 5), (8, 3), (0, -1)]⟩

example : FSum.IsBalanced [(-1, glucose), (2, lactate), (2, hydron)] := by decide

/-- The statement over the real numbers. -/
example {ι ρ : Type*} [Fintype ι] [Fintype ρ] (N : Matrix ι ρ ℝ) (b : ι → ℝ) :
    (∃ v : ρ → ℝ, 0 ≤ v ∧ N *ᵥ v = b) ↔ ∀ y : ι → ℝ, y ᵥ* N ≤ 0 → y ⬝ᵥ b ≤ 0 :=
  BioCore.Chemistry.Stoichiometry.exists_nonneg_mulVec_eq_iff N b

/-- Three glucose give six lactate, so no weighting that gains on no reaction gains on this change. -/
example : ∀ y : Fin 3 → ℝ, y ᵥ* fermentation ≤ 0 → y ⬝ᵥ ![-3, 6, 6] ≤ 0 :=
  (BioCore.Chemistry.Stoichiometry.exists_nonneg_mulVec_eq_iff fermentation ![-3, 6, 6]).1
    ⟨![3], fun i => by fin_cases i; simp, by
      funext i
      fin_cases i <;> simp [fermentation, mulVec, dotProduct] <;> norm_num⟩

/-- Refused: with a non-negative extent, lactate does not go back to glucose. -/
theorem lactate_to_glucose_refused :
    ¬ ∃ v : Fin 1 → ℝ, 0 ≤ v ∧ fermentation *ᵥ v = ![3, -6, -6] := by
  rintro ⟨v, hv, h⟩
  have h₀ := congrFun h 0
  have hv₀ : (0 : ℝ) ≤ v 0 := hv 0
  simp [fermentation, mulVec, dotProduct] at h₀
  linarith

/-- So a certificate exists: a weighting that gains on no reaction and gains on the demanded change.
The theorem gives its existence; here one is "minus the amount of glucose". -/
example : ∃ y : Fin 3 → ℝ, y ᵥ* fermentation ≤ 0 ∧ 0 < y ⬝ᵥ ![3, -6, -6] :=
  (not_exists_flux_iff_exists_certificate fermentation ![3, -6, -6]).1 lactate_to_glucose_refused

/-- **Whole non-negative extents are another question.** One conserved total, two reactions that change
it by 2 and by 3, demanded change 1 (an illustration): non-negative real extents exist, whole extents
exist, non-negative whole extents do not. Neither a certificate for non-negative extents nor a
certificate for whole extents refuses this demand. -/
theorem whole_nonneg_gap :
    (∃ v : Fin 2 → ℝ, 0 ≤ v ∧ (!![2, 3] : Matrix (Fin 1) (Fin 2) ℝ) *ᵥ v = ![1]) ∧
    (∃ v : Fin 2 → ℤ, (!![2, 3] : Matrix (Fin 1) (Fin 2) ℤ) *ᵥ v = ![1]) ∧
    ¬ ∃ v : Fin 2 → ℤ, 0 ≤ v ∧ (!![2, 3] : Matrix (Fin 1) (Fin 2) ℤ) *ᵥ v = ![1] := by
  refine ⟨⟨![1 / 2, 0], fun i => ?_, ?_⟩, ⟨![-1, 1], ?_⟩, ?_⟩
  · fin_cases i <;> simp
  · funext i
    fin_cases i
    simp [mulVec, dotProduct, Fin.sum_univ_two]
  · funext i
    fin_cases i
    simp [mulVec, dotProduct, Fin.sum_univ_two]
  · rintro ⟨v, hv, h⟩
    have h₀ := congrFun h 0
    have hv₀ : (0 : ℤ) ≤ v 0 := hv 0
    have hv₁ : (0 : ℤ) ≤ v 1 := hv 1
    simp [mulVec, dotProduct, Fin.sum_univ_two] at h₀
    omega

/-! ## 5. Enrichment -/

open BioCoreTest.Stoichiometry in
/-- **The label cannot leave the labelled species.** From one fully labelled glucose and ten unlabelled
ones (label fraction 1/11), in every admissible world, every final state with non-negative amounts holds
a positive amount of a species that is richer than 1/11: labelled glucose or labelled lactate. -/
theorem labelled_species_remains {r : (Fin 6 → ℝ) → (Fin 6 → ℝ) → Prop} (hr : IsAdmissible A r)
    {b : Fin 6 → ℝ} (h : ReflTransGen r BioCoreTest.Stoichiometry.start b) (hb : 0 ≤ b) :
    0 < b 3 ∨ 0 < b 5 := by
  have hc := mulVec_eq_of_reflTransGen (hr.reflTransGen h)
  have h4 : (A *ᵥ BioCoreTest.Stoichiometry.start) 4 = 6 := by
    norm_num [A, BioCoreTest.Stoichiometry.start, mulVec, dotProduct, Fin.sum_univ_succ]
  have h0 : (A *ᵥ BioCoreTest.Stoichiometry.start) 0 = 60 := by
    norm_num [A, BioCoreTest.Stoichiometry.start, mulVec, dotProduct, Fin.sum_univ_succ]
  obtain ⟨i, hi, he, hf⟩ := exists_enrichment_ge_of_reflTransGen hr h 4 0
    (by intro i; fin_cases i <;> simp [A]) (by intro i; fin_cases i <;> simp [A]) hb
    (by rw [← congrFun hc 4, ← congrFun hc 0, h4, h0]; norm_num) (1 / 11)
    (by rw [h4, h0]; norm_num)
  fin_cases i
  · simp [A] at hf; linarith
  · simp [A] at hf; linarith
  · simp [A] at he
  · exact Or.inl hi
  · simp [A] at hf; linarith
  · exact Or.inr hi

open BioCoreTest.Stoichiometry in
/-- Refused: a final state with non-negative amounts that holds neither labelled glucose nor labelled
lactate. -/
example {r : (Fin 6 → ℝ) → (Fin 6 → ℝ) → Prop} (hr : IsAdmissible A r) {b : Fin 6 → ℝ}
    (h : ReflTransGen r BioCoreTest.Stoichiometry.start b) (hb : 0 ≤ b) : ¬ (b 3 = 0 ∧ b 5 = 0) := by
  rintro ⟨h₃, h₅⟩
  rcases labelled_species_remains hr h hb with h' | h' <;> linarith

/-! ## 6. A series with an unknown composition and an unknown repeating unit (illustration) -/

/-- **Three peaks that are not one series.** Masses 1000.000, 1044.026 and 1088.060 (three decimals) are
claimed to be an unknown species with 0, 1 and 2 copies of an unknown unit. The spacings 44.026 and 44.034
differ by more than the printed precision allows, so the three values cannot all be right, for EVERY
composition, EVERY unit and every mass table. No mass table is used: the declared changes are empty. -/
theorem ladder_refused (t : Qty → ℝ) (base unit : Formula) :
    ¬ ∀ i : Fin 3, exactMass t (base ++ copies (![0, 1, 2] i) unit ++ (![[], [], []] : Fin 3 → Formula) i)
      ∈ Set.Icc ((![999999500000, 1044025500000, 1088059500000] : Fin 3 → ℝ) i)
                ((![1000001000000, 1044027000000, 1088061000000] : Fin 3 → ℝ) i) := by
  refine not_forall_mem_Icc_of_copies (w := t) (E := fun _ => 0) (fun q => by simp) ![1, -2, 1]
    (by decide) (by decide) (Or.inr ?_) base unit
  simp [comboLo, Fin.sum_univ_three, allowance]
  norm_num

/-- With the third peak at 1088.052 the combined interval contains zero: not refuted. -/
example : comboLo ![1, -2, 1] ![999999500000, 1044025500000, 1088051500000]
      ![1000001000000, 1044027000000, 1088053000000] ≤ 0 ∧
    0 ≤ comboHi ![1, -2, 1] ![999999500000, 1044025500000, 1088051500000]
      ![1000001000000, 1044027000000, 1088053000000] := by
  constructor <;> simp [comboLo, comboHi, Fin.sum_univ_three] <;> norm_num

/-! ## 7. Sequence isomers -/

/-- Gly-Ala-Ser and Ser-Gly-Ala have the same m/z at every charge, under every mass table. -/
example (m : Qty → ℝ) (z : ℤ) :
    exactMass m (protonated (peptideFormula [.G, .A, .S]) z)
      = exactMass m (protonated (peptideFormula [.S, .G, .A]) z) :=
  exactMass_protonated_peptideFormula_perm m (by decide) z

/-- Refused: Gly-Ala and Gly-Ser have the same composition (they differ by one oxygen atom). -/
example : amount (peptideFormula [.G, .A]) 8 ≠ amount (peptideFormula [.G, .S]) 8 := by decide

/-! ## 8. Forced stoichiometry from two minors -/

/-- Combustion again, from the general theorem: one balanced vector, the minor on glucose, and the minor
of carbon, hydrogen and oxygen on dioxygen, carbon dioxide and water (determinant 4). The kernel computes
both determinants. -/
theorem combustion_span (ν : Fin 4 → ℝ) :
    IsBalanced (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water]) ν ↔
      ∃ c : Fin 1 → ℝ, ν = fun i => ∑ j, c j * ((![![-1, -6, 6, 6]] : Fin 1 → Fin 4 → ℤ) j i : ℝ) :=
  isBalanced_iff_exists_combination [glucose, dioxygen, carbonDioxide, water] 1 3 ![![-1, -6, 6, 6]]
    ![0] ![6, 1, 8] ![1, 2, 3] rfl
    (fun j => by
      fin_cases j
      funext q
      rw [mulVec_speciesMatrix]
      exact (by decide : FSum.IsBalanced
        (ofAmounts [glucose, dioxygen, carbonDioxide, water] ![-1, -6, 6, 6])) q)
    (by decide) (by decide) ν

/-- Refused: glucose + 5 O₂ → 6 CO₂ + 6 H₂O is no multiple of the combustion equation. -/
example : ¬ IsBalanced (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water]) ![-1, -5, 6, 6] := by
  intro h
  obtain ⟨c, hc⟩ := (combustion_span _).1 h
  have h0 := congrFun hc 0
  have h1 := congrFun hc 1
  simp at h0 h1
  linarith

/-! ## 9. Whole-number extents: a certificate modulo a number (an illustration) -/

/-- Two reactions with effects `(1, 1)` and `(1, -1)` reach `(1, 0)` with extents `1/2` and `1/2`, so no
conserved quantity refuses it, and with no whole extents: the weighting `(1/2, 1/2)` is whole on both
reactions and gives `1/2` on the change. -/
example : ¬ ∃ v : Fin 2 → ℤ, (!![1, 1; 1, -1] : Matrix (Fin 2) (Fin 2) ℤ) *ᵥ v = ![1, 0] := by
  rw [exists_int_mulVec_eq_iff]
  intro h
  obtain ⟨z, hz⟩ := h ![1 / 2, 1 / 2] (fun j => by
    fin_cases j
    · exact ⟨1, by simp [vecMul, dotProduct, Fin.sum_univ_two]; norm_num⟩
    · exact ⟨0, by simp [vecMul, dotProduct, Fin.sum_univ_two]⟩)
  simp [dotProduct, Fin.sum_univ_two] at hz
  have h2 : (2 * z : ℚ) = 1 := by linarith
  have h3 : (2 * z : ℤ) = 1 := by exact_mod_cast h2
  omega

/-- The same change is reached with real extents `1/2`, `1/2`: only the whole-number statement refuses. -/
example : ∃ v : Fin 2 → ℝ, (!![1, 1; 1, -1] : Matrix (Fin 2) (Fin 2) ℝ) *ᵥ v = ![1, 0] :=
  ⟨![1 / 2, 1 / 2], by funext i; fin_cases i <;> norm_num [mulVec, dotProduct, Fin.sum_univ_two]⟩

/-! ## 10. A shared unknown mass under a table allowance (an illustration) -/

/-- Readings `0`, `9/10` and `2` of an unknown with 0, 1 and 2 atoms of hydrogen cannot hold together for
any shared mass and any mass table, whatever the allowance: the weights `-1, 2, -1` cancel the unknown and
the hydrogen. -/
example (w E : Qty → ℝ) :
    ¬ ∃ (t : Qty → ℝ) (x : ℝ), (∀ q, |t q - w q| ≤ E q) ∧
        ∀ i, x + exactMass t ((![[], [(1, 1)], [(1, 2)]] : Fin 3 → Formula) i)
          ∈ Set.Icc ((![0, 9 / 10, 2] : Fin 3 → ℝ) i) ((![0, 9 / 10, 2] : Fin 3 → ℝ) i) := by
  refine not_exists_of_combination_allowance (K := {1}) (c := ![-1, 2, -1]) ?_ ?_ ?_
  · intro i p hp
    fin_cases i <;> simp_all
  · norm_num [Fin.sum_univ_three]
  · simp [Fin.sum_univ_three, amount]
    linarith

/-! ## 11. An open reactor at steady state -/

/-- **Refused stream flows.** A feed of 1 glucose and 6 O₂ with an outflow of 5 CO₂ and 6 H₂O is at no
steady state, whatever balanced reactions over these four species run and at whatever rates: six carbon
atoms enter and five leave. The numbers are an illustration, not measured flows. -/
example {ρ : Type} [Fintype ρ] (N : Matrix (Fin 4) ρ ℝ)
    (hN : ∀ r, IsBalanced (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water]) (fun s => N s r))
    (w : ρ → ℝ) : (![1, 6, 0, 0] : Fin 4 → ℝ) - ![0, 0, 5, 6] + N *ᵥ w ≠ 0 := by
  intro h
  have hN' := fun r => (isBalanced_iff_on_keySet _ _).1 (hN r)
  have hAll := mulVec_inflow_eq_mulVec_outflow _ N hN' h
  have hC : (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water] *ᵥ ![1, 6, 0, 0]) 6 =
      (speciesMatrixReal [glucose, dioxygen, carbonDioxide, water] *ᵥ ![0, 0, 5, 6]) 6 :=
    congrFun hAll ⟨6, by decide⟩
  rw [mulVec_speciesMatrixReal_apply, mulVec_speciesMatrixReal_apply] at hC
  simp [Fin.sum_univ_four, glucose, dioxygen, carbonDioxide, water, amount] at hC

/-- With 6 CO₂ leaving, carbon, hydrogen and oxygen all balance: the combustion reaction at rate 1 is a
steady state. -/
example : (![1, 6, 0, 0] : Fin 4 → ℝ) - ![0, 0, 6, 6] +
    (Matrix.of fun (i : Fin 4) (_ : Fin 1) => (![-1, -6, 6, 6] : Fin 4 → ℝ) i) *ᵥ ![1] = 0 := by
  funext i
  fin_cases i <;> norm_num [mulVec, dotProduct]

end BioCoreTest.Harder
