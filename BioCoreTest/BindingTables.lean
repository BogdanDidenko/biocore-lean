module

public import BioCore.Laws.BindingConstant

/-!
# Printed binding tables that no temperature reconciles (laws S and E on published numbers)

Five rows of published isothermal-titration-calorimetry tables, found by the audit of December 2026 and
read twice (by program and by an independent reader). Each row prints a dissociation constant `K_d` and a
Gibbs energy `ΔG` in kcal/mol. Law S at equilibrium and law E give `ΔG = R T ln K_d` (`K_d` in mol/L,
standard state 1 mol/L). The statements say: for no gas constant up to (or from) the stated bound, no
temperature in the stated range and no `K_d` on the stated side of a generous bound does the printed `ΔG`
equal `R T ln K_d`.

The premises are ours: the 1 mol/L standard state, one binding site per constant, liquid water
(`T ≤ 373.15 K`, or `T ≥ 273.15 K`), and a bound on `K_d` several times wider than the printed error.
A refusal says that the printed `ΔG` and the printed `K_d` cannot both be right under these premises. It
does not say which one is wrong, and it says nothing about the measurements.

Units: energies in kcal/mol, `R` in kcal/(mol K), `K_d` in mol/L.
-/

@[expose] public section

namespace BioCoreTest.BindingTables

open Real BioCore.Laws.BindingConstant

/-- doi:10.1093/nar/gkaf476, Table 1, first row: `K_d = 0.48 ± 0.04 μM`, `ΔG = −19.8`, 20 °C.
Refused for every `K_d ≥ 0.1 μM` and every `T ≤ 373.15 K` (the bound is `−12.61`). -/
theorem brca2_kif2c :
    ¬ ∃ R T K : ℝ, 0 ≤ R ∧ R ≤ 19873 / 10000000 ∧ 0 ≤ T ∧ T ≤ 37315 / 100 ∧ 1 / 10000000 ≤ K ∧
      (-1975 / 100 : ℝ) = R * T * log K :=
  no_temperature_of_too_negative (n := 17) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- doi:10.3390/bios15010016, thermodynamic table, set 1: `K_d = 12.2 nM`, `ΔG = −67`, 25 °C (the table
prints `ΔH = −38.9` and `−TΔS = 28.1`, whose sum is `−10.8`).
Refused for every `K_d ≥ 1 nM` and every `T ≤ 373.15 K` (the bound is `−15.58`). -/
theorem cystine_gold_set1 :
    ¬ ∃ R T K : ℝ, 0 ≤ R ∧ R ≤ 19873 / 10000000 ∧ 0 ≤ T ∧ T ≤ 37315 / 100 ∧ 1 / 1000000000 ≤ K ∧
      (-665 / 10 : ℝ) = R * T * log K :=
  no_temperature_of_too_negative (n := 21) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- doi:10.1038/nature16481, ITC table, first row: `K_d = 22.1 ± 4.5 μM`, `ΔG = −16.5`, 25 °C (the table
prints `ΔH = −17.4` and `TΔS = −0.926`, so its `ΔG` is `ΔH − TΔS` of the printed cells).
Refused for every `K_d ≥ 10 μM` and every `T ≤ 373.15 K` (the bound is `−8.90`). -/
theorem e6ap_row1 :
    ¬ ∃ R T K : ℝ, 0 ≤ R ∧ R ≤ 19873 / 10000000 ∧ 0 ≤ T ∧ T ≤ 37315 / 100 ∧ 1 / 100000 ≤ K ∧
      (-1645 / 100 : ℝ) = R * T * log K :=
  no_temperature_of_too_negative (n := 12) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- doi:10.1126/sciadv.aau6044, Table 1, second row: `K_d = 20.8 ± 2.4 nM`, `ΔG = −8.4 ± 0.1`, 25 °C.
Refused for every `K_d ≤ 50 nM` and every `T ≥ 273.15 K` (the bound is `−8.68`; the printed value with
its error and rounding is at least `−8.55`). -/
theorem gm_pp1_row2 :
    ¬ ∃ R T K : ℝ, 19872 / 10000000 ≤ R ∧ 27315 / 100 ≤ T ∧ 0 < K ∧ K ≤ 5 / 100000000 ∧
      (-855 / 100 : ℝ) = R * T * log K :=
  no_temperature_of_too_small (n := 16) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- doi:10.1093/nar/gkw1215, ITC table, row H2A–H2B:NRP1: `K_d = 0.1 μM`, `ΔG = −7.1`, 25 °C.
The table states an error of 20 % in `K_d` and of 0.1 in `ΔG`. Refused for every `K_d ≤ 0.15 μM` and every
`T ≥ 273.15 K` (the bound is `−8.14`; the printed value with its error and rounding is at least `−7.25`). -/
theorem h2a_h2b_nrp1 :
    ¬ ∃ R T K : ℝ, 19872 / 10000000 ≤ R ∧ 27315 / 100 ≤ T ∧ 0 < K ∧ K ≤ 15 / 100000000 ∧
      (-725 / 100 : ℝ) = R * T * log K :=
  no_temperature_of_too_small (n := 15) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-! ## Not refused, and a false variant -/

/-- A consistent row is not refused by the same statement: `K_d = 26.5 nM` with `ΔG = −10.3` (first row
of the same table as `gm_pp1_row2`) has a witness, `T = 298.15 K` up to the rounding of `ΔG`; here the
bound of the "too small" test is simply not exceeded. -/
example : ¬ (-(19872 / 10000000 * (27315 / 100) * (16 : ℕ)) < (-1035 / 100 : ℝ)) := by norm_num

/-- False: "the printed `ΔG = −8.4` is refused even when `K_d` may be as large as `1 μM`". The certificate
needs `K_d * 2.7182818286 ^ 16 ≤ 1`, which fails at `1 μM`. -/
example : ¬ ((1 / 1000000 : ℝ) * 2.7182818286 ^ 16 ≤ 1) := by norm_num

end BioCoreTest.BindingTables
