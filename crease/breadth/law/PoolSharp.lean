import PoolRates
import Mathlib.Analysis.SpecificLimits.Basic

/-! One fair lane and d−1 lanes filled with ones force every positive
block width to have the same price ratio. This gives sharpness along
powers of two without taking any limit in the machines' input sizes. -/
noncomputable section
namespace Crease.Law.Pool
open Finset Filter Topology

def fair (k : ℕ) : Source k where
  p _ := ((2:ℝ)^k)⁻¹
  nn _ := by positivity
  total := by
    rw [sum_const, card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_bool,
      nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat, mul_inv_cancel₀ (by positivity)]

def ones (k : ℕ) : Source k where
  p x := if x = fun _ => true then 1 else 0
  nn _ := by split <;> simp
  total := by simp

lemma fair_entropy (k : ℕ) : entropy (fair k) = k := by
  unfold entropy fair
  simp only [sum_const, card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_bool,
    nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat, Real.log_inv, Real.log_pow]
  have hp := log_two_pos.ne'
  have hpow : (2:ℝ)^k ≠ 0 := by positivity
  field_simp

def invert (k : ℕ) : Equiv.Perm (Word k) where
  toFun w i := !(w i)
  invFun w i := !(w i)
  left_inv w := funext fun i => Bool.not_not (w i)
  right_inv w := funext fun i => Bool.not_not (w i)

lemma fair_load (k : ℕ) : load (fair k) = (k:ℝ) / 2 := by
  have swap (w : Word k) : weight w + weight (invert k w) = k := by
    unfold weight
    change (∑ i, if w i then (1:ℝ) else 0) + (∑ i, if !(w i) then (1:ℝ) else 0) = _
    rw [← sum_add_distrib]
    have value (i : Fin k) :
        (if w i then (1:ℝ) else 0) + (if !(w i) then (1:ℝ) else 0) = 1 := by
      cases h : w i <;> simp
    simp_rw [value]
    simp
  have e : load (fair k) + load (fair k) = k := by
    unfold load
    nth_rw 2 [← Equiv.sum_comp (invert k) (fun w => (fair k).p w * weight w)]
    rw [← sum_add_distrib]
    change (∑ w, (((2:ℝ)^k)⁻¹ * weight w + ((2:ℝ)^k)⁻¹ * weight (invert k w))) = _
    simp_rw [← mul_add, swap]
    rw [sum_const, card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_bool,
      nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat, ← mul_assoc, mul_inv_cancel₀ (by positivity),
      one_mul]
  linarith

lemma ones_entropy (k : ℕ) : entropy (ones k) = 0 := by
  unfold entropy
  rw [Fintype.sum_eq_single (fun _ => true)]
  · simp [ones]
  · intro x h
    simp [ones,h]

lemma ones_load (k : ℕ) : load (ones k) = k := by
  unfold load
  rw [Fintype.sum_eq_single (fun _ => true)]
  · simp [ones,weight]
  · intro x h
    simp [ones,h]

def mix (m : ℕ) : Lanes (m+1) :=
  fun t j => if j = 0 then fair (t+1) else ones (t+1)

def cMix (m : ℕ) : ℝ := m + (1:ℝ) / 2
lemma cMix_pos (m : ℕ) : 0 < cMix m := by unfold cMix; positivity

lemma mix_cost (m t : ℕ) :
    blockA (mix m t) (cMix m) 0 = (1 + (m:ℝ) / cMix m) / (m+1) ∧
    blockC (mix m t) (cMix m) 0 = 1 / ((m:ℝ)+1) := by
  obtain ⟨ca,cc⟩ := exact_blocks (mix m t) (cMix m) (Nat.succ_pos m) (Nat.succ_pos t)
  have hc := cMix_pos m
  have ht : (0:ℝ) < t+1 := by positivity
  have hi : hRate (mix m t) 0 = 1 := by
    simp [hRate, mix, fair_entropy, div_self ht.ne']
  have hi' (j : Fin m) : hRate (mix m t) j.succ = 0 := by
    simp [hRate, mix, ones_entropy]
  have hb : wRate (mix m t) (cMix m) 0 = (1/2) / cMix m := by
    simp only [wRate, mix, ↓reduceIte, fair_load, Nat.cast_add, Nat.cast_one]
    field_simp; ring
  have hb' (j : Fin m) : wRate (mix m t) (cMix m) j.succ = 1 / cMix m := by
    simp only [wRate, mix, Fin.succ_ne_zero, ↓reduceIte, ones_load, Nat.cast_add, Nat.cast_one]
    field_simp; ring
  have first : (1/2) / cMix m ≤ 1 :=
    (div_le_iff₀ hc).mpr (by unfold cMix; simp)
  have rest : (0:ℝ) ≤ 1 / cMix m := by positivity
  have price : (1/2) / cMix m + (m:ℝ) * (1 / cMix m) = 1 := by
    field_simp
    unfold cMix
    ring
  rw [ca, cc]
  unfold localCost poolCost avg
  simp only [Fin.sum_univ_succ, hi, hi', hb, hb', max_eq_left first, max_eq_right rest,
    sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_add, Nat.cast_one,
    mul_zero, add_zero, price, max_self]
  simp only [mul_one_div, and_self]

/-- Exact optimized prices at *all* widths. -/
theorem mix_rates (m : ℕ) :
    rateA (mix m) (cMix m) 0 = (1 + (m:ℝ) / cMix m) / (m+1) ∧
    rateC (mix m) (cMix m) 0 = 1 / ((m:ℝ)+1) :=
  ⟨best_const (inferInstance : Nonempty ℕ) fun t => (mix_cost m t).1,
   best_const (inferInstance : Nonempty ℕ) fun t => (mix_cost m t).2⟩

theorem mix_ratio (m : ℕ) :
    rateA (mix m) (cMix m) 0 / rateC (mix m) (cMix m) 0 =
    2 - 1 / (2 * m + 1) := by
  rw [(mix_rates m).1, (mix_rates m).2]
  unfold cMix
  have h : (0:ℝ) < m + 1 := by positivity
  have h' : (0:ℝ) < 2 * m + 1 := by positivity
  have h'' : (0:ℝ) < m + 1/2 := by positivity
  field_simp
  ring

/-- Even if d must be a power of two, the factor two cannot be reduced. -/
theorem sharp :
    Tendsto (fun n : ℕ => let m := 2^n - 1
      rateA (mix m) (cMix m) 0 / rateC (mix m) (cMix m) 0) atTop (𝓝 2) := by
  have grow : Tendsto (fun n : ℕ => 2 * ((2^n - 1 : ℕ) : ℝ) + 1) atTop atTop := by
    have p : Tendsto (fun n : ℕ => (2:ℝ)^n) atTop atTop :=
      tendsto_pow_atTop_atTop_of_one_lt (by norm_num)
    apply tendsto_atTop_mono _ p
    intro n
    have hn : 1 ≤ (2:ℕ)^n := Nat.one_le_iff_ne_zero.mpr (by positivity)
    have hpn : (1:ℝ) ≤ 2^n := one_le_pow₀ (by norm_num)
    rw [Nat.cast_sub hn, Nat.cast_pow, Nat.cast_ofNat, Nat.cast_one]
    linarith
  simpa only [mix_ratio, sub_zero] using (grow.const_div_atTop 1).const_sub 2

-- Materialize the public equations once for independent importers.
#print equations fair
#print equations ones

end Crease.Law.Pool
