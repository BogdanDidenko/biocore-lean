module

public import BioCore.Laws.Direction

/-!
# Law S on a small respiratory network

Illustration: the network is written down for this test from textbook chemistry, not copied from a
database. Species (rows): 0 succinate, 1 fumarate, 2 ubiquinone (Q), 3 ubiquinol (QH₂), 4 O₂, 5 H₂O.
Reactions (columns): 0 succinate dehydrogenase, succinate + Q → fumarate + QH₂; 1 fumarate reductase,
fumarate + QH₂ → succinate + Q; 2 quinol oxidase, 2 QH₂ + O₂ → 2 Q + 2 H₂O. Charges and protons are left
out; law S uses only the stoichiometric matrix of the listed species.

Unknown: the chemical potentials, any real numbers.

1. Refused for every assignment of potentials: both dehydrogenase and reductase forward (they form a loop),
   whatever the oxidase does.
2. Not excluded: dehydrogenase and oxidase forward, reductase inactive; the kernel checks a witness.
3. Not excluded either: dehydrogenase forward and the oxidase backward (water reducing quinone with O₂ as
   product). Law S without bounds on the potentials refuses only loops.
4. With the potentials known within bounds, the oxidase run backward is refused for every potential
   vector in the box, whatever the other two reactions do; the kernel checks the certificate. The respiring
   pattern is not excluded within the same bounds; the kernel checks a witness in the box. The bounds are
   an illustration in arbitrary units, not measured values: quinone and water in `[0, 1]`, quinol in
   `[9, 10]`, O₂ in `[30, 31]`, succinate and fumarate in `[-100, 100]`.
-/

@[expose] public section

namespace BioCoreTest.LoopLaw

open Matrix BioCore.Laws.Direction

/-- The stoichiometric matrix (rows: species, columns: reactions; see above). -/
def respS : Matrix (Fin 6) (Fin 3) ℤ :=
  !![-1, 1, 0;
      1, -1, 0;
     -1, 1, 2;
      1, -1, -2;
      0, 0, -1;
      0, 0, 2]

/-- The same matrix over the real numbers. -/
noncomputable def respSR : Matrix (Fin 6) (Fin 3) ℝ := respS.map (Int.cast : ℤ → ℝ)

private theorem cast_mulVec {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℤ) (x : Fin n → ℤ) :
    M.map (Int.cast : ℤ → ℝ) *ᵥ (fun j => (x j : ℝ)) = fun i => ((M *ᵥ x) i : ℝ) := by
  funext i
  exact ((Int.castRingHom ℝ).map_mulVec M x i).symm

private theorem cast_transpose_mulVec {m n : ℕ} (M : Matrix (Fin m) (Fin n) ℤ) (y : Fin m → ℤ) :
    (M.map (Int.cast : ℤ → ℝ))ᵀ *ᵥ (fun i => (y i : ℝ)) = fun j => ((Mᵀ *ᵥ y) j : ℝ) := by
  funext j
  rw [← transpose_map]
  exact ((Int.castRingHom ℝ).map_mulVec Mᵀ y j).symm

/-- The loop: dehydrogenase plus reductase. -/
def loopZ : Fin 3 → ℤ := ![1, 1, 0]

theorem respS_mulVec_loop : respS *ᵥ loopZ = 0 := by decide

/-- **Refused for every assignment of chemical potentials.** Any rates in which succinate dehydrogenase
and fumarate reductase both run forward violate law S. -/
theorem sdh_frd_forward_refused (v : Fin 3 → ℝ) (h₀ : 0 < v 0) (h₁ : 0 < v 1) (μ : Fin 6 → ℝ) :
    ¬ Admissible respSR μ v := by
  refine not_admissible_of_loop (x := fun j => (loopZ j : ℝ)) ?_ ?_ ?_ μ
  · intro h
    have h' := congrFun h 0
    simp [loopZ] at h'
  · rw [respSR, cast_mulVec, respS_mulVec_loop]
    funext i
    simp
  · intro j
    fin_cases j
    · left; simp [loopZ, Real.sign_of_pos h₀]
    · left; simp [loopZ, Real.sign_of_pos h₁]
    · right; simp [loopZ]

/-- Sign pattern: dehydrogenase and oxidase forward, reductase inactive. -/
def respiring : Fin 3 → ℤ := ![1, 0, 1]

/-- Potentials (arbitrary units) under which `respiring` obeys law S. -/
def muRespiring : Fin 6 → ℤ := ![1, 0, 0, 0, 1, 0]

theorem respiring_checks : ∀ j, respiring j ≠ 0 → respiring j * (respSᵀ *ᵥ muRespiring) j < 0 := by
  decide

/-- Sign pattern: dehydrogenase forward, reductase inactive, oxidase backward. -/
def reverseOxidase : Fin 3 → ℤ := ![1, 0, -1]

/-- Potentials (arbitrary units) under which `reverseOxidase` obeys law S. -/
def muReverse : Fin 6 → ℤ := ![1, 0, 0, 0, -1, 0]

theorem reverseOxidase_checks :
    ∀ j, reverseOxidase j ≠ 0 → reverseOxidase j * (respSᵀ *ᵥ muReverse) j < 0 := by
  decide

private theorem admissible_of_int {s : Fin 3 → ℤ} {μ : Fin 6 → ℤ}
    (h : ∀ j, s j ≠ 0 → s j * (respSᵀ *ᵥ μ) j < 0) :
    Admissible respSR (fun i => (μ i : ℝ)) (fun j => (s j : ℝ)) := by
  rw [admissible_iff, respSR, cast_transpose_mulVec]
  intro j hj
  have hj' : s j ≠ 0 := by exact_mod_cast hj
  show (s j : ℝ) * ((respSᵀ *ᵥ μ) j : ℝ) < 0
  exact_mod_cast h j hj'

/-- **Not excluded.** Every flux with the signs of `respiring` obeys law S for `muRespiring`. -/
theorem respiring_admissible (v : Fin 3 → ℝ) (hv : ∀ j, Real.sign (v j) = respiring j) :
    Admissible respSR (fun i => (muRespiring i : ℝ)) v := by
  rw [admissible_iff_sign, show (fun j => Real.sign (v j)) = fun j => (respiring j : ℝ) from funext hv]
  exact admissible_of_int respiring_checks

/-- **Not excluded by law S alone.** Every flux with the signs of `reverseOxidase` obeys law S for
`muReverse`. -/
theorem reverseOxidase_admissible (v : Fin 3 → ℝ) (hv : ∀ j, Real.sign (v j) = reverseOxidase j) :
    Admissible respSR (fun i => (muReverse i : ℝ)) v := by
  rw [admissible_iff_sign,
    show (fun j => Real.sign (v j)) = fun j => (reverseOxidase j : ℝ) from funext hv]
  exact admissible_of_int reverseOxidase_checks

/-! ## Potentials known within bounds (illustrative bounds, arbitrary units) -/

/-- Lower bounds of the potentials: succinate, fumarate, Q, QH₂, O₂, H₂O. An illustration. -/
def boxLo : Fin 6 → ℝ := ![-100, -100, 0, 9, 30, 0]

/-- Upper bounds of the potentials. An illustration. -/
def boxHi : Fin 6 → ℝ := ![100, 100, 1, 10, 31, 1]

/-- **Refused within the bounds.** Any rates in which the quinol oxidase runs backward violate law S for
every potential vector in the box. Certificate: the oxidase backward (`w`), with the upper bounds of Q and
H₂O (`a`) and the lower bounds of QH₂ and O₂ (`b`). -/
theorem reverseOxidase_refused_within (v : Fin 3 → ℝ) (h₂ : v 2 < 0) :
    ¬ ∃ μ : Fin 6 → ℝ, (∀ i, boxLo i ≤ μ i ∧ μ i ≤ boxHi i) ∧ Admissible respSR μ v := by
  rintro ⟨μ, hμ, hA⟩
  refine not_admissible_of_boundsCertificate (w := ![0, 0, -1]) (a := ![0, 0, 2, 0, 0, 2])
    (b := ![0, 0, 0, 2, 1, 0]) ?_ ?_ ?_ ?_ (Or.inl ⟨?_, ?_⟩) hμ hA
  · intro i; fin_cases i <;> simp
  · intro i; fin_cases i <;> simp
  · intro j
    fin_cases j
    · simp
    · simp
    · exact ⟨by simpa using h₂.le, fun h => absurd h h₂.ne⟩
  · have hw : (![0, 0, -1] : Fin 3 → ℝ) = fun j => ((![0, 0, -1] : Fin 3 → ℤ) j : ℝ) := by
      funext j; fin_cases j <;> simp
    have hz : respS *ᵥ ![0, 0, -1] = ![0, 0, -2, 2, 1, -2] := by decide
    rw [respSR, hw, cast_mulVec, hz]
    funext i
    fin_cases i <;> norm_num [Matrix.vecHead, Matrix.vecTail]
  · intro h
    have h' := congrFun h 2
    simp at h'
  · norm_num [dotProduct, Fin.sum_univ_succ, boxLo, boxHi]

/-- Potentials in the box under which `respiring` obeys law S. -/
def muBox : Fin 6 → ℤ := ![20, 0, 0, 10, 30, 0]

theorem respiring_box_checks : ∀ j, respiring j ≠ 0 → respiring j * (respSᵀ *ᵥ muBox) j < 0 := by
  decide

theorem muBox_mem (i : Fin 6) : boxLo i ≤ (muBox i : ℝ) ∧ (muBox i : ℝ) ≤ boxHi i := by
  fin_cases i <;> norm_num [boxLo, boxHi, muBox]

/-- **Not excluded within the bounds.** Every flux with the signs of `respiring` obeys law S for a
potential vector in the box. -/
theorem respiring_admissible_within (v : Fin 3 → ℝ) (hv : ∀ j, Real.sign (v j) = respiring j) :
    ∃ μ : Fin 6 → ℝ, (∀ i, boxLo i ≤ μ i ∧ μ i ≤ boxHi i) ∧ Admissible respSR μ v := by
  refine ⟨fun i => (muBox i : ℝ), muBox_mem, ?_⟩
  rw [admissible_iff_sign, show (fun j => Real.sign (v j)) = fun j => (respiring j : ℝ) from funext hv]
  exact admissible_of_int respiring_box_checks

/-! ## False variants, refused -/

/-- False: "the respiring pattern contains a loop". -/
example : ¬ ContainsLoop respSR (fun j => (respiring j : ℝ)) :=
  (admissible_iff_not_containsLoop respSR _).1 ⟨_, admissible_of_int respiring_checks⟩

/-- False: "the witness potentials also admit dehydrogenase and reductase both forward". -/
example : ¬ Admissible respSR (fun i => (muRespiring i : ℝ)) ![1, 1, 0] :=
  sdh_frd_forward_refused _ (by simp) (by simp) _

/-- False: "`muRespiring` also admits the reversed oxidase" (it gives the oxidase a negative Gibbs
energy). -/
example : ¬ Admissible respSR (fun i => (muRespiring i : ℝ)) (fun j => (reverseOxidase j : ℝ)) := by
  intro h
  have h₂ := (admissible_iff _ _ _).1 h 2 (by simp [reverseOxidase])
  rw [respSR, cast_transpose_mulVec] at h₂
  have : (respSᵀ *ᵥ muRespiring) 2 = -1 := by decide
  simp [this, reverseOxidase] at h₂
  norm_num at h₂

/-- False: "some certificate refuses the respiring pattern within the bounds". -/
example : ¬ ∃ (w : Fin 3 → ℝ) (a b : Fin 6 → ℝ), 0 ≤ a ∧ 0 ≤ b ∧
    (∀ j, 0 ≤ w j * (respiring j : ℝ) ∧ ((respiring j : ℝ) = 0 → w j = 0)) ∧ respSR *ᵥ w + a - b = 0 ∧
    ((w ≠ 0 ∧ a ⬝ᵥ boxHi - b ⬝ᵥ boxLo ≤ 0) ∨ a ⬝ᵥ boxHi - b ⬝ᵥ boxLo < 0) := fun h =>
  (excludedWithin_iff_certificate respSR _ boxLo boxHi
    (fun i => by fin_cases i <;> norm_num [boxLo, boxHi])).2 h
    ⟨_, muBox_mem, admissible_of_int respiring_box_checks⟩

/-! ## Activities within ranges (an illustration) -/

/-- With every standard potential zero and every activity fixed at `1`, all potentials are zero, so no
reaction of the network can run: every pattern with a non-zero rate is refused. An illustration of
`potentialOfActivity`; no measured standard potentials are used. -/
example (v : Fin 3 → ℝ) (j : Fin 3) (hj : v j ≠ 0) :
    ¬ ∃ a : Fin 6 → ℝ, (∀ i, (1 : ℝ) ≤ a i ∧ a i ≤ 1) ∧
        Admissible respSR (potentialOfActivity 0 1 a) v := by
  rintro ⟨a, ha, hA⟩
  have ha1 : a = fun _ => 1 := funext fun i => le_antisymm (ha i).2 (ha i).1
  have h0 : potentialOfActivity (0 : Fin 6 → ℝ) 1 a = 0 := by
    funext i
    simp [potentialOfActivity, ha1]
  rw [h0, admissible_iff] at hA
  have := hA j hj
  simp at this

end BioCoreTest.LoopLaw
