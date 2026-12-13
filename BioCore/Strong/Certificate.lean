import BioCore.Strong.Conservation
/-!
# BioCore.Strong.Certificate

Impossibility with a certificate. A stated network of reactions cannot have any set of non-negative
fluxes with a given net effect, if there is a weighting `y` of the species such that no reaction
gains weight while the demanded net effect does. The certificate `y` is a short list of numbers;
checking it is arithmetic. This is the easy direction of Farkas' lemma, proved here.

* `combo`: the net effect of fluxes `v` through reactions with stoichiometric columns `c`.
* `certificate_no_flux`: with `y · c ≤ 0` for every reaction and `y · b > 0`, no non-negative fluxes
  give the net effect `b`. A reversible reaction is listed in both directions, which forces `y · c = 0`.
* `wnet_balanced` (in `Conservation`): for a balanced reaction, the weighting by any conserved quantity
  gives exactly zero. So an element, the charge, an isotope count or the mass number is a certificate for
  EVERY network of balanced reactions: that case is Axiom C again, and it is the only use made of the
  certificate in this library.

A certificate that is not a conserved quantity speaks only about the reactions that are listed, and so
depends on the list being complete. Such statements are outside the scope of the library.
Fluxes are whole numbers here; a rational flux vector scales to a whole one, so rational fluxes are
covered. Real-valued fluxes follow by the same algebra and are not formalised.
-/
namespace BioCore.Strong
open BioCore

/-- Net effect, per species index, of fluxes through reactions given as (flux, column). -/
def combo : List (Int × (Nat → Int)) → Nat → Int
  | [], _ => 0
  | (v, c) :: t, i => v * c i + combo t i

/-- Weight of a vector over `m` species under the weighting `y`. -/
def ydot (m : Nat) (y a : Nat → Int) : Int := isum m (fun i => y i * a i)

/-- Sum over the reactions of flux times the weight gained. -/
def yflux (m : Nat) (y : Nat → Int) : List (Int × (Nat → Int)) → Int
  | [] => 0
  | (v, c) :: t => v * ydot m y c + yflux m y t

theorem ydot_combo (m : Nat) (y : Nat → Int) (l : List (Int × (Nat → Int))) :
    ydot m y (combo l) = yflux m y l := by
  induction l with
  | nil =>
    have e : isum m (fun i => y i * combo [] i) = isum m (fun _ => 0) :=
      isum_congr (fun i _ => by simp [combo])
    simp only [ydot, yflux]; rw [e, isum_zero]
  | cons hd t ih =>
    obtain ⟨v, c⟩ := hd
    have e : isum m (fun i => y i * combo ((v, c) :: t) i)
        = isum m (fun i => v * (y i * c i) + y i * combo t i) :=
      isum_congr (fun i _ => by simp only [combo, Int.mul_add]; rw [Int.mul_left_comm])
    simp only [ydot, yflux] at ih ⊢
    rw [e, isum_add, isum_mul_left, ih]

theorem yflux_nonpos (m : Nat) (y : Nat → Int) (l : List (Int × (Nat → Int)))
    (hv : ∀ x ∈ l, 0 ≤ x.1) (hy : ∀ x ∈ l, ydot m y x.2 ≤ 0) : yflux m y l ≤ 0 := by
  induction l with
  | nil => simp [yflux]
  | cons hd t ih =>
    obtain ⟨v, c⟩ := hd
    have h1 : 0 ≤ v := hv (v, c) (by simp)
    have h2 : ydot m y c ≤ 0 := hy (v, c) (by simp)
    have h3 := Int.mul_nonpos_of_nonneg_of_nonpos h1 h2
    have h4 := ih (fun x hx => hv x (by simp [hx])) (fun x hx => hy x (by simp [hx]))
    simp only [yflux]; omega

/-- **Certificate of infeasibility.** If no reaction gains `y`-weight and the demanded net effect `b`
does, then no non-negative fluxes through these reactions have the net effect `b`. -/
theorem certificate_no_flux (m : Nat) (cols : List (Nat → Int)) (b y : Nat → Int)
    (hy : ∀ c ∈ cols, ydot m y c ≤ 0) (hb : 0 < ydot m y b) :
    ∀ vs : List Int, (∀ v ∈ vs, 0 ≤ v) → ¬ (∀ i, i < m → combo (vs.zip cols) i = b i) := by
  intro vs hv hsol
  have h1 : ydot m y (combo (vs.zip cols)) = ydot m y b :=
    isum_congr (fun i hi => by rw [hsol i hi])
  have h2 := yflux_nonpos m y (vs.zip cols)
    (fun x hx => hv x.1 (List.of_mem_zip hx).1) (fun x hx => hy x.2 (List.of_mem_zip hx).2)
  rw [ydot_combo] at h1
  omega

/-- A reaction as a column over a list of species: the net coefficient of each. -/
def column (species : List Species) (r : FSum) : Nat → Int :=
  fun i => count r (species.getD i ⟨"", []⟩).name

/-- A list of numbers as a vector. -/
def vec (l : List Int) : Nat → Int := fun i => l.getD i 0

end BioCore.Strong
