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
   product). Law S without bounds on the potentials refuses only loops; refusing this pattern needs
   declared standard Gibbs energies and concentration ranges (`BioCore.Plan.DirectionWithBoundsComplete`).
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

/-! ## False variants, refused -/

/-- False: "the respiring pattern contains a loop". -/
example : ¬ WantedExt.Biology.LooplessFluxWanted.ContainsLoop respSR (fun j => (respiring j : ℝ)) :=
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

end BioCoreTest.LoopLaw
