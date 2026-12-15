import Receiver
import IrrationalAlphabet
import RationalAlphabet
import ReceiverCapacity

/-! The same cap and carrier work for all nondegenerate real slopes.
The arithmetic mechanism depends on rationality. -/
namespace Crease.Balance
open Filter
noncomputable section

variable {t : ℝ}

theorem slope_codes (ht : t ≠ 0) (hp : t ≠ 1) (hm : t ≠ -1)
    (d : ℝ) (hd : 0 < d) (hd' : d < 1/2) (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated ![1,t] b) ∧
      ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^((1:ℝ)/2) := by
  by_cases hr : t ∈ Set.range ((↑) : ℚ → ℝ)
  · obtain ⟨r,rfl⟩ := hr
    exact rat_alphabet r (by exact_mod_cast ht) (by exact_mod_cast hp)
      (by exact_mod_cast hm) d hd hd' R hR
  · exact irrational_alphabet t hr d hd hd' R hR

theorem slope_receiver (ht : t ≠ 0) (hp : t ≠ 1) (hm : t ≠ -1) :
    HasReceiver ![(1:ℝ),t] (1/2) :=
  receiver_of_codes (by norm_num) (by norm_num) (slope_codes ht hp hm)

theorem slope_exponent (ht : t ≠ 0) (hp : t ≠ 1) (hm : t ≠ -1) :
    codeExponent ![(1:ℝ),t] = 1/2 := by
  apply le_antisymm
  · simpa using (exponent_upper (w := ![(1:ℝ),t]) (by decide))
  · exact exponent_lower (codes_frequent (slope_codes ht hp hm))

#print axioms slope_receiver
#print axioms slope_exponent
end
end Crease.Balance
