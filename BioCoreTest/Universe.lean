module

public import BioCore.Theory.Oxidation
public import BioCore.Theory.Pool
public import BioCoreMaterial.Labels
public import BioCoreTest.Species
/-!
# Tests: the universe of compositions, the boundary and pools

Formulas: glucose, dioxygen and water as in `BioCoreTest/Species.lean` (ChEBI release 257, CC BY 4.0);
carbon dioxide CO₂ (CHEBI:16526) and carbon monoxide CO (CHEBI:17245) are written here as formulas. Keys of
the conserved quantities: 1 hydrogen, 6 carbon, 8 oxygen, 108018 oxygen-18. The amounts are illustrations,
not measurements.

Each statement that has a premise about a list of species comes with two examples: one pair of mixtures in
which all its premises hold together, and one in which that premise fails and the conclusion fails with it.
-/

@[expose] public section

namespace BioCoreTest.Universe

open BioCore BioCore.Chemistry.Stoichiometry BioCore.Chemistry.Universe BioCoreTest.Species

/-- The composition of glucose, read from its formula. -/
def G : Qty → ℤ := amount glucose.formula
/-- Dioxygen. -/
def O₂ : Qty → ℤ := amount dioxygen.formula
/-- Carbon dioxide. -/
def CO₂ : Qty → ℤ := amount [(6, 1), (8, 2)]
/-- Water. -/
def H₂O : Qty → ℤ := amount water.formula
/-- Carbon monoxide. -/
def CO : Qty → ℤ := amount [(6, 1), (8, 1)]

/-! ## 1. Complete oxidation of glucose, with the list as a premise -/

/-- For any two mixtures, over all compositions: if carbon, hydrogen and oxygen are conserved and the
species other than glucose, O₂, CO₂ and water take up none of the three in net, then six CO₂ and six water
are formed and six O₂ are used per glucose used. -/
theorem glucose_oxidation {a b : Mixture Qty}
    (hC : total a 6 = total b 6) (hH : total a 1 = total b 1) (hO : total a 8 = total b 8)
    (cC : uptakeOutside {G, O₂, CO₂, H₂O} a b 6 = 0) (cH : uptakeOutside {G, O₂, CO₂, H₂O} a b 1 = 0)
    (cO : uptakeOutside {G, O₂, CO₂, H₂O} a b 8 = 0) :
    (b - a) CO₂ = -6 * (b - a) G ∧ (b - a) H₂O = -6 * (b - a) G ∧ (b - a) O₂ = 6 * (b - a) G := by
  have hX : G ≠ O₂ ∧ G ≠ CO₂ ∧ G ≠ H₂O := by
    refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩ <;>
    · have := congrFun h 1
      revert this
      decide
  obtain ⟨t, h1, h2, h3, h4⟩ := oxidation_of_closed (C := 6) (H := 1) (O := 8) (X := G)
    (O₂ := O₂) (CO₂ := CO₂) (H₂O := H₂O) (by decide) (by decide) (by decide) hX hC hH hO cC cH cO
  have g6 : (G 6 : ℝ) = 6 := by norm_num [G, amount, glucose]
  have g1 : (G 1 : ℝ) = 12 := by norm_num [G, amount, glucose]
  have g8 : (G 8 : ℝ) = 6 := by norm_num [G, amount, glucose]
  rw [g6, g1, g8] at h2
  rw [g6] at h3
  rw [g1] at h4
  refine ⟨by linarith, by linarith, by linarith⟩

/-- The premises hold together: one glucose and six O₂ before, six CO₂ and six water after. -/
example :
    let a : Mixture Qty := Finsupp.single G 1 + Finsupp.single O₂ 6
    let b : Mixture Qty := Finsupp.single CO₂ 6 + Finsupp.single H₂O 6
    total a 6 = total b 6 ∧ total a 1 = total b 1 ∧ total a 8 = total b 8 ∧
      uptakeOutside {G, O₂, CO₂, H₂O} a b = 0 := by
  intro a b
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [a, b, map_add, Pi.add_apply, total_single]
    norm_num [G, O₂, CO₂, H₂O, amount, glucose, dioxygen, water]
  · simp only [a, b, map_add, Pi.add_apply, total_single]
    norm_num [G, O₂, CO₂, H₂O, amount, glucose, dioxygen, water]
  · simp only [a, b, map_add, Pi.add_apply, total_single]
    norm_num [G, O₂, CO₂, H₂O, amount, glucose, dioxygen, water]
  · simp only [uptakeOutside, a, b, outside_sub, outside_add]
    rw [outside_single_of_mem (c := CO₂) (by simp), outside_single_of_mem (c := H₂O) (by simp),
      outside_single_of_mem (c := G) (by simp), outside_single_of_mem (c := O₂) (by simp)]
    simp

/-- The closure premise is needed. One glucose and 11/2 O₂ before; five CO₂, one CO and six water after.
Carbon, hydrogen and oxygen are conserved, only five CO₂ are formed per glucose, and the species outside
the list (here CO) have taken up one carbon atom. -/
example :
    let a : Mixture Qty := Finsupp.single G 1 + Finsupp.single O₂ (11 / 2)
    let b : Mixture Qty := Finsupp.single CO₂ 5 + Finsupp.single CO 1 + Finsupp.single H₂O 6
    total a 6 = total b 6 ∧ total a 1 = total b 1 ∧ total a 8 = total b 8 ∧
      uptakeOutside {G, O₂, CO₂, H₂O} a b 6 = 1 := by
  intro a b
  have hCO : CO ∉ ({G, O₂, CO₂, H₂O} : Set (Qty → ℤ)) := by
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff, not_or]
    refine ⟨fun h => ?_, fun h => ?_, fun h => ?_, fun h => ?_⟩
    · have := congrFun h 1; revert this; decide
    · have := congrFun h 6; revert this; decide
    · have := congrFun h 8; revert this; decide
    · have := congrFun h 1; revert this; decide
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [a, b, map_add, Pi.add_apply, total_single]
    norm_num [G, O₂, CO₂, H₂O, CO, amount, glucose, dioxygen, water]
  · simp only [a, b, map_add, Pi.add_apply, total_single]
    norm_num [G, O₂, CO₂, H₂O, CO, amount, glucose, dioxygen, water]
  · simp only [a, b, map_add, Pi.add_apply, total_single]
    norm_num [G, O₂, CO₂, H₂O, CO, amount, glucose, dioxygen, water]
  · simp only [uptakeOutside, a, b, outside_sub, outside_add]
    rw [outside_single_of_mem (c := CO₂) (by simp), outside_single_of_mem (c := H₂O) (by simp),
      outside_single_of_mem (c := G) (by simp), outside_single_of_mem (c := O₂) (by simp),
      outside_single_of_notMem hCO]
    simp only [add_zero, zero_add, sub_zero, total_single]
    norm_num [CO, amount]

/-! ## 2. Why a statement of existence needs physical compositions -/

/-- In the bare universe every composition `c` has an opposite `-c`. From an empty vessel, one unit of any
`c` is found next to a non-negative remainder with all totals conserved: the remainder is one unit of `-c`.
So "it can be formed" is empty unless the compositions allowed are named. -/
example {κ : Type*} (c : κ → ℤ) : ∃ b rest : Mixture κ,
    total (0 : Mixture κ) = total b ∧ (∀ x, 0 ≤ rest x) ∧ b = Finsupp.single c 1 + rest := by
  classical
  refine ⟨Finsupp.single c 1 + Finsupp.single (-c) 1, Finsupp.single (-c) 1, ?_, ?_, rfl⟩
  · funext k
    simp [total_single]
  · intro x
    rw [Finsupp.single_apply]
    split_ifs <;> norm_num

/-! ## 3. Pools: a molecule in all its labelled forms -/

/-- The label ceiling with no list. Let oxygen-18 be conserved between `a` and `b`, let `b` have
non-negative amounts of compositions that hold no negative number of oxygen-18 atoms. Then all labelled
forms of CO₂ together hold in `b` at most the oxygen-18 of `a`. -/
example {a b : Mixture Qty} (hL : total a 108018 = total b 108018) (hb : ∀ c, 0 ≤ b c)
    (hphys : ∀ c ∈ b.support, 0 ≤ c 108018) :
    total (inside (pool 8 108018 CO₂) b) 108018 ≤ total a 108018 :=
  total_inside_le _ hL hb hphys

/-- Two numbers per molecule. A mixture with non-negative amounts on the labelled forms of CO₂ holds
between 0 and twice its amount of oxygen-18 atoms, and one carbon atom per unit. -/
example {p : Mixture Qty} (hp : ∀ c, 0 ≤ p c) (hs : ∀ c ∈ p.support, c ∈ pool 8 108018 CO₂) :
    0 ≤ total p 108018 ∧ total p 108018 ≤ 2 * amountOf p ∧ total p 6 = amountOf p := by
  obtain ⟨h1, -, h3, h4⟩ := pool_box (e := 8) (l := 108018) (by decide) (base := CO₂) (by decide) hp hs
  have h6 := h1 6 (by decide) (by decide)
  have c8 : (CO₂ 8 : ℝ) = 2 := by norm_num [CO₂, amount]
  have c6 : (CO₂ 6 : ℝ) = 1 := by norm_num [CO₂, amount]
  rw [c8] at h4
  rw [c6] at h6
  exact ⟨h3, by linarith, by linarith⟩

/-- The labelled formulas of the material layer are members of the pool: `substitute f k n` replaces `n`
atoms of the element of the isotope `k` in the formula `f`. -/
example (f : Formula) (k : Qty) (n : Int) (hk : elementOf k ≠ k) (hf : amount f k = 0) (h0 : 0 ≤ n)
    (h1 : n ≤ amount f (elementOf k)) :
    amount (substitute f k n) ∈ pool (elementOf k) k (amount f) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [amount_substitute]
    simp [hk.symm]
    omega
  · rw [amount_substitute]
    simp [hk, hf]
    omega
  · rw [amount_substitute, amount_substitute]
    simp [hk, hk.symm, hf]
  · intro q hqe hql
    rw [amount_substitute]
    simp [Ne.symm hqe, Ne.symm hql]

/-! ## 4. A matrix statement carried to the universe: the oxygen of photosynthesis

Rows: carbon, hydrogen, unlabelled oxygen, labelled oxygen. Five compositions: CO₂; water whose oxygen is
labelled; CH₂O; O₂ with both oxygens labelled; unlabelled water. The five are the observation put in as a
premise (the label is found in water and in the O₂ formed, and nowhere else among the species that change
in net). Conservation does not decide where the oxygen of O₂ comes from; given that observation it fixes
the proportions. -/

/-- The five compositions, as columns. -/
def photo : Fin 5 → Fin 4 → ℤ := ![![1, 0, 2, 0], ![0, 2, 0, 1], ![1, 2, 1, 0], ![0, 0, 0, 2], ![0, 2, 1, 0]]

/-- For any two mixtures in which the four quantities are conserved and the species other than the five
take up nothing in net: per CO₂ used, two labelled waters are used, and one CH₂O, one doubly labelled O₂ and
one unlabelled water are formed. One labelled water per O₂ is not enough. -/
theorem photosynthesis_two_waters {a b : Mixture (Fin 4)} (hC : total a = total b)
    (hS : uptakeOutside (Set.range photo) a b = 0) :
    ∃ t : ℝ, (fun i => (b - a) (photo i)) = t • ![-1, -2, 1, 1, 1] := by
  refine of_matrix (col := photo) (by decide) (P := fun e => ∃ t : ℝ, e = t • ![-1, -2, 1, 1, 1])
    (fun e he => ?_) hC hS
  have h0 := congrFun he 0
  have h1 := congrFun he 1
  have h2 := congrFun he 2
  have h3 := congrFun he 3
  simp [Matrix.mulVec, dotProduct, Fin.sum_univ_succ, photo] at h0 h1 h2 h3
  refine ⟨e 2, ?_⟩
  funext i
  fin_cases i <;> simp <;> linarith

/-- The premises hold together: one CO₂ and two labelled waters before; one CH₂O, one doubly labelled O₂ and
one unlabelled water after. -/
example :
    let a : Mixture (Fin 4) := Finsupp.single (photo 0) 1 + Finsupp.single (photo 1) 2
    let b : Mixture (Fin 4) := Finsupp.single (photo 2) 1 + Finsupp.single (photo 3) 1 +
      Finsupp.single (photo 4) 1
    total a = total b ∧ uptakeOutside (Set.range photo) a b = 0 := by
  intro a b
  constructor
  · funext k
    simp only [a, b, map_add, Pi.add_apply, total_single]
    fin_cases k <;> norm_num [photo]
  · simp only [uptakeOutside, a, b, outside_sub, outside_add]
    rw [outside_single_of_mem (c := photo 2) (Set.mem_range_self 2),
      outside_single_of_mem (c := photo 3) (Set.mem_range_self 3),
      outside_single_of_mem (c := photo 4) (Set.mem_range_self 4),
      outside_single_of_mem (c := photo 0) (Set.mem_range_self 0),
      outside_single_of_mem (c := photo 1) (Set.mem_range_self 1)]
    simp

/-- The premise about the list is needed. One CO₂ and one labelled water before; one CH₂O and one O₂ with a
single labelled oxygen after. The four quantities are conserved, one labelled water is used per O₂, and
the species outside the five (here the singly labelled O₂) have taken up one labelled oxygen atom. -/
example :
    let a : Mixture (Fin 4) := Finsupp.single (photo 0) 1 + Finsupp.single (photo 1) 1
    let b : Mixture (Fin 4) := Finsupp.single (photo 2) 1 + Finsupp.single ![0, 0, 1, 1] 1
    total a = total b ∧ uptakeOutside (Set.range photo) a b 3 = 1 := by
  intro a b
  have hout : (![0, 0, 1, 1] : Fin 4 → ℤ) ∉ Set.range photo := by
    rintro ⟨i, hi⟩
    revert hi
    fin_cases i <;> decide
  constructor
  · funext k
    simp only [a, b, map_add, Pi.add_apply, total_single]
    fin_cases k <;> norm_num [photo]
  · simp only [uptakeOutside, a, b, outside_sub, outside_add]
    rw [outside_single_of_mem (c := photo 2) (Set.mem_range_self 2),
      outside_single_of_mem (c := photo 0) (Set.mem_range_self 0),
      outside_single_of_mem (c := photo 1) (Set.mem_range_self 1), outside_single_of_notMem hout]
    simp [total_single]

/-! ## 5. A followed label found in carbon dioxide

Rows: 0 carbon, 1 hydrogen, 2 unlabelled oxygen, 3 labelled oxygen. CO₂ is `![1, 0, 2, 0]` and water
`![0, 2, 1, 0]`, each in all its labelled forms. The start enters only through its totals. -/

/-- The fat C₅₅H₁₀₄O₆ with all six oxygens labelled: a start with 6 labelled oxygen atoms and 55 carbon
atoms. In every end mixture with the same label and carbon, at most 6 labelled atoms are in CO₂. No list
of species is used. -/
theorem fat_label_in_carbonDioxide_le {a b : Mixture (Fin 4)} (hL : total a 3 = total b 3)
    (hC : total a 0 = total b 0) (hb : ∀ c, 0 ≤ b c) (hpL : ∀ c ∈ b.support, 0 ≤ c 3)
    (hpC : ∀ c ∈ b.support, 0 ≤ c 0) (haL : total a 3 = 6) (haC : total a 0 = 55) :
    total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 ≤ 6 := by
  have h := label_in_carbonDioxide_le (C := 0) (O := 2) (L := 3) (by decide) (by decide) (by decide)
    (CO₂ := ![1, 0, 2, 0]) (by decide) hL hC hb hpL hpC
  rw [haL, haC] at h
  exact h.trans (min_le_left _ _)

/-- False variant refused: 7 labelled atoms in CO₂. -/
example {a b : Mixture (Fin 4)} (hL : total a 3 = total b 3) (hC : total a 0 = total b 0)
    (hb : ∀ c, 0 ≤ b c) (hpL : ∀ c ∈ b.support, 0 ≤ c 3) (hpC : ∀ c ∈ b.support, 0 ≤ c 0)
    (haL : total a 3 = 6) (haC : total a 0 = 55) :
    total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 ≠ 7 := by
  have := fat_label_in_carbonDioxide_le hL hC hb hpL hpC haL haC
  intro h
  linarith

/-- Two units of the labelled fat at the start are 12 labelled atoms at the start, and the bound is 12.
What was a silent premise of the nine-species statement (one unit) is here the total of the start. -/
example {a b : Mixture (Fin 4)} (hL : total a 3 = total b 3) (hC : total a 0 = total b 0)
    (hb : ∀ c, 0 ≤ b c) (hpL : ∀ c ∈ b.support, 0 ≤ c 3) (hpC : ∀ c ∈ b.support, 0 ≤ c 0)
    (haL : total a 3 = 12) (haC : total a 0 = 110) :
    total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 ≤ 12 := by
  have h := label_in_carbonDioxide_le (C := 0) (O := 2) (L := 3) (by decide) (by decide) (by decide)
    (CO₂ := ![1, 0, 2, 0]) (by decide) hL hC hb hpL hpC
  rw [haL, haC] at h
  exact h.trans (min_le_left _ _)

/-- Both ends for the fat are attained: 0 and 6. -/
example : ∃ b : Mixture (Fin 4), (∀ c, 0 ≤ b c) ∧ (∀ c ∈ b.support, ∀ k, 0 ≤ c k) ∧
    total (Finsupp.single ![((55 : ℕ) : ℤ), (104 : ℕ), 0, (6 : ℕ)] 1 +
      Finsupp.single ![0, 0, 2, 0] (max (((55 : ℕ) : ℝ) + (104 : ℕ) / 4 - (6 : ℕ) / 2) 0)) = total b ∧
    total (outside (pool 2 3 ![1, 0, 2, 0] ∪ pool 2 3 ![0, 2, 1, 0]) b) 3 = 0 ∧
    total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 = 0 :=
  label_in_carbonDioxide_attained 55 104 6 (by norm_num) (by norm_num)

example : ∃ b : Mixture (Fin 4), (∀ c, 0 ≤ b c) ∧ (∀ c ∈ b.support, ∀ k, 0 ≤ c k) ∧
    total (Finsupp.single ![((55 : ℕ) : ℤ), (104 : ℕ), 0, (6 : ℕ)] 1 +
      Finsupp.single ![0, 0, 2, 0] (max (((55 : ℕ) : ℝ) + (104 : ℕ) / 4 - (6 : ℕ) / 2) 0)) = total b ∧
    total (outside (pool 2 3 ![1, 0, 2, 0] ∪ pool 2 3 ![0, 2, 1, 0]) b) 3 = 0 ∧
    total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 = 6 :=
  label_in_carbonDioxide_attained 55 104 6 (by norm_num) (by norm_num)

/-- Oxalic acid C₂H₂O₄, all four oxygens labelled: a start with 4 labelled oxygen atoms and 2 hydrogen
atoms. If at the end the label is held only by CO₂ and water, at least 3 labelled atoms are in CO₂. -/
theorem oxalic_label_in_carbonDioxide_ge {a b : Mixture (Fin 4)} (hL : total a 3 = total b 3)
    (hH : total a 1 = total b 1) (hb : ∀ c, 0 ≤ b c) (hpH : ∀ c ∈ b.support, 0 ≤ c 1)
    (hend : total (outside (pool 2 3 ![1, 0, 2, 0] ∪ pool 2 3 ![0, 2, 1, 0]) b) 3 = 0)
    (haL : total a 3 = 4) (haH : total a 1 = 2) :
    3 ≤ total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 := by
  have h := label_in_carbonDioxide_ge (C := 0) (H := 1) (O := 2) (L := 3) (by decide) (by decide)
    (by decide) (by decide) (by decide) (CO₂ := ![1, 0, 2, 0]) (H₂O := ![0, 2, 1, 0]) (by decide)
    (by decide) hL hH hb hpH hend
  rw [haL, haH] at h
  linarith

/-- The premise about the end is needed. One labelled oxalic acid and 5/2 O₂ before; two unlabelled CO₂,
one unlabelled water and two doubly labelled O₂ after. All totals are the same, the amounts are
non-negative, no labelled atom is in CO₂, and the label held outside CO₂ and water is 4. -/
example :
    let a : Mixture (Fin 4) := Finsupp.single ![2, 2, 0, 4] 1 + Finsupp.single ![0, 0, 2, 0] (5 / 2)
    let b : Mixture (Fin 4) := Finsupp.single ![1, 0, 2, 0] 2 + Finsupp.single ![0, 2, 1, 0] 1 +
      Finsupp.single ![0, 0, 0, 2] 2
    total a = total b ∧ (∀ c, 0 ≤ b c) ∧
      total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 = 0 ∧
      total (outside (pool 2 3 ![1, 0, 2, 0] ∪ pool 2 3 ![0, 2, 1, 0]) b) 3 = 4 := by
  intro a b
  have m1 : (![1, 0, 2, 0] : Fin 4 → ℤ) ∈ pool 2 3 ![1, 0, 2, 0] :=
    ⟨by decide, by decide, by decide, fun k _ _ => rfl⟩
  have w1 : (![0, 2, 1, 0] : Fin 4 → ℤ) ∈ pool 2 3 ![0, 2, 1, 0] :=
    ⟨by decide, by decide, by decide, fun k _ _ => rfl⟩
  have nw : (![0, 2, 1, 0] : Fin 4 → ℤ) ∉ pool 2 3 ![1, 0, 2, 0] := fun h => by
    have := h.2.2.2 0 (by decide) (by decide); revert this; decide
  have no1 : (![0, 0, 0, 2] : Fin 4 → ℤ) ∉ pool 2 3 ![1, 0, 2, 0] := fun h => by
    have := h.2.2.2 0 (by decide) (by decide); revert this; decide
  have no2 : (![0, 0, 0, 2] : Fin 4 → ℤ) ∉ pool 2 3 ![1, 0, 2, 0] ∪ pool 2 3 ![0, 2, 1, 0] := by
    rintro (h | h)
    · exact no1 h
    · have := h.2.2.2 1 (by decide) (by decide); revert this; decide
  refine ⟨?_, ?_, ?_, ?_⟩
  · funext k
    simp only [a, b, map_add, Pi.add_apply, total_single]
    fin_cases k <;> norm_num
  · intro c
    simp only [b, Finsupp.add_apply, Finsupp.single_apply]
    split_ifs <;> norm_num
  · simp only [b, inside_add]
    rw [inside_single_of_mem m1, inside_single_of_notMem nw, inside_single_of_notMem no1]
    simp [total_single]
  · simp only [b, outside_add]
    rw [outside_single_of_mem (c := ![1, 0, 2, 0]) (Or.inl m1),
      outside_single_of_mem (c := ![0, 2, 1, 0]) (Or.inr w1), outside_single_of_notMem no2]
    simp only [zero_add, total_single]
    norm_num

/-- Carbonic acid H₂CO₃, all three oxygens labelled: a start with 3 labelled oxygen atoms, 1 carbon atom
and 2 hydrogen atoms. If at the end the label is held only by CO₂ and water, exactly 2 labelled atoms are
in CO₂. -/
example {a b : Mixture (Fin 4)} (hL : total a 3 = total b 3) (hC : total a 0 = total b 0)
    (hH : total a 1 = total b 1) (hb : ∀ c, 0 ≤ b c) (hp : ∀ c ∈ b.support, ∀ k, 0 ≤ c k)
    (hend : total (outside (pool 2 3 ![1, 0, 2, 0] ∪ pool 2 3 ![0, 2, 1, 0]) b) 3 = 0)
    (haL : total a 3 = 3) (haC : total a 0 = 1) (haH : total a 1 = 2) :
    total (inside (pool 2 3 ![1, 0, 2, 0]) b) 3 = 2 := by
  have h1 := label_in_carbonDioxide_le (C := 0) (O := 2) (L := 3) (by decide) (by decide) (by decide)
    (CO₂ := ![1, 0, 2, 0]) (by decide) hL hC hb (fun c hc => hp c hc 3) (fun c hc => hp c hc 0)
  have h2 := label_in_carbonDioxide_ge (C := 0) (H := 1) (O := 2) (L := 3) (by decide) (by decide)
    (by decide) (by decide) (by decide) (CO₂ := ![1, 0, 2, 0]) (H₂O := ![0, 2, 1, 0]) (by decide)
    (by decide) hL hH hb (fun c hc => hp c hc 1) hend
  rw [haL, haC] at h1
  rw [haL, haH] at h2
  have := h1.trans (min_le_right _ _)
  linarith

end BioCoreTest.Universe
