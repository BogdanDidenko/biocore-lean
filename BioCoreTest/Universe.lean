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

end BioCoreTest.Universe
