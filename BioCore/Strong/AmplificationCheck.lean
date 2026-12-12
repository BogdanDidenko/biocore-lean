import BioCore.Strong.Amplification
/-!
# BioCore.Strong.AmplificationCheck

Axiom P on worked numbers (illustrations, not taken from a publication).
-/
namespace BioCore.Strong.Check
open BioCore.Strong

/-- Ten copies doubled in each of three cycles: eighty copies, by three admissible steps. -/
theorem ten_to_eighty : Steps pcrWorld 3 10 80 :=
  Steps.succ (b := 20) (show 20 ≤ 2 * 10 by decide)
    (Steps.succ (b := 40) (show 40 ≤ 2 * 20 by decide)
      (Steps.succ (b := 80) (show 80 ≤ 2 * 40 by decide) (Steps.zero 80)))

/-- **Refused: a million-fold amplification in 15 cycles.** Fifteen doublings give 32,768-fold. -/
theorem million_fold_in_15_impossible (n : Nat) (hn : 0 < n) : ¬ Steps pcrWorld 15 n (1000000 * n) :=
  fold_impossible (by have : 2 ^ 15 = 32768 := by decide
                      omega)

/-- **Refused: 81 copies from 10 in three cycles**, that is, a mean yield above doubling per cycle. -/
theorem eighty_one_from_ten_impossible : ¬ Steps pcrWorld 3 10 81 := fold_impossible (by decide)

end BioCore.Strong.Check
