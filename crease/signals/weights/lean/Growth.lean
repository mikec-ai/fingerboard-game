import Alphabet
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecificLimits.Normed

/-! The two choices of scale. First choose a pair of consecutive finite
alphabets. Only after their constants are fixed do we choose a word length. -/

namespace Weights
open Filter Real

theorem shifted_power_small (d : ℕ) {r : ℝ} (hr : 0 < r) (h1 : r < 1)
    {c : ℝ} (hc : 0 < c) :
    ∃ n : ℕ, ((n:ℝ)+1)^d * r^n < c := by
  have h := (tendsto_pow_const_mul_const_pow_of_lt_one d hr.le h1).comp
    (tendsto_add_atTop_nat 1)
  obtain ⟨n, hn⟩ := (h.eventually_lt_const (mul_pos hc hr)).exists
  refine ⟨n, lt_of_mul_lt_mul_right ?_ hr.le⟩
  simpa only [Function.comp_apply, Nat.cast_add, Nat.cast_one, pow_succ, mul_assoc] using hn

theorem alphabet_log_bound (T : Finset ℝ) (k0 k : ℕ) :
    Real.log (alphabet T k0 k).card ≤ ((k:ℝ)+1)^(T.card+1) * Real.log (3*(k0+2) : ℕ) := by
  have h1 : 1 ≤ (k0+2)^k := one_le_pow₀ (by omega : 1 ≤ k0+2)
  have h2 : 2*(k0+2)^k+1 ≤ (3*(k0+2))^(k+1) := by
    rw [mul_pow]
    refine le_trans (b := 3*(k0+2)^k) (by omega) ?_
    apply Nat.mul_le_mul
    · simpa using Nat.pow_le_pow_right (by decide : 0 < 3) (show 1 ≤ k+1 by omega)
    · exact Nat.pow_le_pow_right (by omega) (Nat.le_succ _)
  have h3 := (alphabet_card T k0 k).trans (Nat.pow_le_pow_left h2 _)
  have hp : (0:ℝ) < (alphabet T k0 k).card := by
    exact_mod_cast (show 0 < (alphabet T k0 k).card from lt_of_lt_of_le (by decide)
      (alphabet_large T k0 k))
  refine (Real.log_le_log hp (Nat.cast_le.mpr h3)).trans ?_
  rw [Nat.cast_pow, Real.log_pow, Nat.cast_pow, Nat.cast_pow, Real.log_pow,
    Nat.cast_add, Nat.cast_one, pow_succ]
  exact le_of_eq (mul_assoc _ _ _).symm

theorem alphabet_growth (T : Finset ℝ) (k0 : ℕ) (s : ℝ) (hs : 0 < s) (hs1 : s < 1) :
    ∃ k : ℕ, s * Real.log (alphabet T k0 (k+1)).card < Real.log (alphabet T k0 k).card := by
  let f (k : ℕ) := Real.log (alphabet T k0 k).card
  let C := Real.log (3*(k0+2) : ℕ)
  have h0 : 0 < f 0 := Real.log_pos (by exact_mod_cast alphabet_large T k0 0)
  have hC : 0 < C := Real.log_pos (by exact_mod_cast (show 1 < 3*(k0+2) by omega))
  obtain ⟨k, hk⟩ := shifted_power_small (T.card+1) hs hs1 (div_pos h0 hC)
  by_contra h
  push_neg at h
  have hiter (j : ℕ) : f 0 ≤ s^j * f j := by
    induction j with
    | zero => simp
    | succ j ih =>
      rw [pow_succ, mul_assoc]
      exact ih.trans (mul_le_mul_of_nonneg_left (h j) (pow_pos hs j).le)
  have hf := (hiter k).trans (mul_le_mul_of_nonneg_left (alphabet_log_bound T k0 k)
    (pow_pos hs k).le)
  have hlt := (lt_div_iff₀ hC).mp hk
  rw [mul_comm _ (s^k), mul_assoc] at hlt
  exact (not_lt.mpr hf) hlt

theorem word_growth (a b : ℕ) (ha : 2 ≤ a) (hb : 2 ≤ b) (s : ℝ)
    (hs : 0 < s) (hgap : s * Real.log b < Real.log a) (C : ℝ) (hC : 0 < C) :
    ∃ n : ℕ, s * Real.log (C * (n+1:ℝ) * (b:ℝ)^n) <
      Real.log ((a:ℝ)^n / (n+1:ℝ)^a) := by
  have ha' : (0:ℝ) < a := by exact_mod_cast (show 0 < a by omega)
  have hb' : (0:ℝ) < b := by exact_mod_cast (show 0 < b by omega)
  let D := Real.log a - s * Real.log b
  let E := (a:ℝ) + s
  have hd : 0 < D := sub_pos.mpr hgap
  have he : 0 < E := add_pos ha' hs
  obtain ⟨n, hn⟩ := shifted_power_small 1 (Real.exp_pos (-D / E))
    (Real.exp_lt_one_iff.mpr (div_neg_of_neg_of_pos (neg_neg_of_pos hd) he))
    (Real.exp_pos (-(s * Real.log C) / E))
  refine ⟨n, ?_⟩
  have hn' : 0 < (n:ℝ)+1 := add_pos_of_nonneg_of_pos (Nat.cast_nonneg _) one_pos
  rw [pow_one] at hn
  have hp := pow_pos (Real.exp_pos (-D / E)) n
  have hlog := Real.log_lt_log (mul_pos hn' hp) hn
  rw [Real.log_mul hn'.ne' hp.ne', Real.log_pow, Real.log_exp, Real.log_exp] at hlog
  have hfin := mul_lt_mul_of_pos_right hlog he
  rw [add_mul, mul_assoc (n:ℝ), div_mul_cancel₀ _ he.ne', div_mul_cancel₀ _ he.ne'] at hfin
  rw [Real.log_mul (mul_pos hC hn').ne' (pow_pos hb' n).ne',
    Real.log_mul hC.ne' hn'.ne', Real.log_div (pow_pos ha' n).ne' (pow_pos hn' a).ne',
    Real.log_pow, Real.log_pow, Real.log_pow]
  unfold D E at hfin
  linarith only [hfin]

end Weights

#print axioms Weights.shifted_power_small
#print axioms Weights.alphabet_log_bound
#print axioms Weights.alphabet_growth
#print axioms Weights.word_growth
