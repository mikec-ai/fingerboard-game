import CoverBound
import CoverFactorial

/-!
Finite estimates for the method of types in nats. Mutual information
uses the empirical proportions, with 0 log 0 = 0. The error bound is
explicit and uniform even when the table varies with the block count.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype Real
open scoped Classical
noncomputable section
variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

def entropy (x : I → A) : ℝ :=
  -∑ a, ((freq x a : ℝ) / card I) * log ((freq x a : ℝ) / card I)

def information (x : I → A) (y : I → B) : ℝ :=
  entropy x + entropy y - entropy (joint x y)

theorem freq_total (x : I → A) : ∑ a, freq x a = card I := by
  have h := card_congr (Equiv.sigmaFiberEquiv x)
  rw [card_sigma] at h
  exact h

theorem entropy_counts (x : I → A) (hp : 0 < card I) :
    card I * entropy x = massLog (card I) - ∑ a, massLog (freq x a) := by
  have hpos : (0:ℝ) < card I := Nat.cast_pos.mpr hp
  have cell (a : A) :
      (card I : ℝ) * ((freq x a : ℝ) / card I * log ((freq x a : ℝ) / card I)) =
      massLog (freq x a) - freq x a * log (card I) := by
    by_cases h : freq x a = 0
    · simp [h,massLog]
    rw [← mul_assoc,mul_div_cancel₀ _ hpos.ne',log_div (by exact_mod_cast h) hpos.ne']
    unfold massLog
    ring
  unfold entropy
  rw [mul_neg,Finset.mul_sum]
  simp only [cell,Finset.sum_sub_distrib,← Finset.sum_mul,← Nat.cast_sum,freq_total]
  unfold massLog
  ring

private theorem mult_error (x : I → A) :
    |log (multiplicity x : ℝ) - ((∑ a, massLog (freq x a)) - card I)| ≤
    card A * (1 + log (card I + 1 : ℝ)) := by
  have h : ∀ a ∈ Finset.univ, ((freq x a).factorial : ℝ) ≠ 0 :=
    fun _ _ => (Nat.cast_pos.mpr (Nat.factorial_pos _)).ne'
  have hle (a : A) : freq x a ≤ card I := card_subtype_le _
  have hh := (Finset.abs_sum_le_sum_abs (fun a =>
      log ((freq x a).factorial : ℝ) - (massLog (freq x a) - freq x a))
      Finset.univ).trans (Finset.sum_le_sum (fun a _ => factorial_bound (hle a)))
  rw [Finset.sum_sub_distrib,Finset.sum_sub_distrib,← Nat.cast_sum,freq_total,
      Finset.sum_const,Finset.card_univ,nsmul_eq_mul] at hh
  unfold multiplicity
  rw [Nat.cast_prod,Real.log_prod _ _ h]
  exact hh

theorem words_error (x : I → A) (hp : 0 < card I) :
    |log (card (Words x) : ℝ) - card I * entropy x| ≤
      (1 + card A : ℝ) * (1 + log (card I + 1 : ℝ)) := by
  have hc : (card (Words x) : ℝ) * multiplicity x = (card I).factorial := by
    exact_mod_cast words_count x
  have hw : 0 < (card (Words x) : ℝ) := Nat.cast_pos.mpr (words_pos x)
  have hm : 0 < (multiplicity x : ℝ) :=
    Nat.cast_pos.mpr (Finset.prod_pos fun _ _ => Nat.factorial_pos _)
  have logeq := congrArg Real.log hc
  rw [log_mul hw.ne' hm.ne'] at logeq
  have e₁ := abs_le.mp (factorial_bound (le_refl (card I)))
  have e₂ := abs_le.mp (mult_error x)
  rw [entropy_counts x hp]
  apply abs_le.mpr
  constructor <;> linarith

private theorem log_chance (x : I → A) (y : I → B) :
    -log (chance x y) = log (card (Words x)) + log (card (Words y))
      - log (card (Words (joint x y))) := by
  let u : Words x := ⟨x,fun _ => rfl⟩
  have h : card (Words x) * hits x y = card (Words (joint x y)) := by
    apply Nat.eq_of_mul_eq_mul_right
      (show 0 < multiplicity (joint x y) from Finset.prod_pos fun _ _ => Nat.factorial_pos _)
    rw [← matches_regular x y u,Nat.mul_assoc,matches_count,words_count,words_count]
  have h' : (card (Words x) : ℝ) * hits x y = card (Words (joint x y)) := by
    exact_mod_cast h
  have hx : 0 < (card (Words x) : ℝ) := Nat.cast_pos.mpr (words_pos x)
  have hy : 0 < (card (Words y) : ℝ) := Nat.cast_pos.mpr (words_pos y)
  have hh : 0 < (hits x y : ℝ) := Nat.cast_pos.mpr (hits_pos x y)
  unfold chance
  rw [log_div hh.ne' hy.ne',← h',log_mul hx.ne' hh.ne']
  ring

/-- Page 6. The factor hidden in O(log M) depends only on alphabet sizes. -/
theorem chance_error (x : I → A) (y : I → B) (hp : 0 < card I) :
    |-log (chance x y) - card I * information x y| ≤
      (3 + card A + card B + card A * card B : ℝ) * (1 + log (card I + 1 : ℝ)) := by
  have hx := abs_le.mp (words_error x hp)
  have hy := abs_le.mp (words_error y hp)
  have hj := abs_le.mp (words_error (joint x y) hp)
  rw [card_prod, Nat.cast_mul] at hj
  rw [log_chance,information]
  apply abs_le.mpr
  constructor <;> linarith

end
end Crease.Entropy.Breadth.Cover
