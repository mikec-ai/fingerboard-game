import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Nat.Prime.Basic

/-! The readout x + √2 y distinguishes every integer pair. Dilation
by 4q makes its separation at least one on a square of side q. -/
namespace Crease.Balance
noncomputable section

noncomputable def sqrtWeights : Fin 2 → ℝ := ![1, Real.sqrt 2]

private theorem descent (a b : ℕ) (h : a^2 = 2*b^2) : a = 0 ∧ b = 0 := by
  induction a using Nat.strong_induction_on generalizing b with
  | h a ih =>
    by_cases hb : b = 0
    · subst b
      simpa using h
    have bl : b < a := by nlinarith [Nat.pos_of_ne_zero hb]
    have dvd : 2 ∣ a^2 := h.symm ▸ dvd_mul_right 2 (b^2)
    obtain ⟨c,hc⟩ := Nat.prime_two.dvd_of_dvd_pow dvd
    rw [hc] at h
    exact (hb (ih b bl c (by nlinarith)).1).elim

/-- The product with the conjugate is a nonzero integer. -/
theorem sqrt_norm_gap (a b : ℤ) (h : a ≠ 0 ∨ b ≠ 0) :
    1 ≤ |(a:ℝ) + Real.sqrt 2 * b| * |(a:ℝ) - Real.sqrt 2 * b| := by
  have hn : a^2 - 2*b^2 ≠ 0 := by
    intro hz
    have eq := congrArg Int.natAbs (sub_eq_zero.mp hz)
    rw [Int.natAbs_pow, Int.natAbs_mul, Int.natAbs_pow] at eq
    have ⟨h₁,h₂⟩ := descent a.natAbs b.natAbs eq
    exact h.elim (· (Int.natAbs_eq_zero.mp h₁)) (· (Int.natAbs_eq_zero.mp h₂))
  rw [← abs_mul, ← sq_sub_sq, mul_pow, Real.sq_sqrt (by norm_num)]
  exact_mod_cast Int.one_le_abs hn

theorem sqrt_integer_injective :
    Function.Injective (fun x : Fin 2 → ℤ => ∑ i, sqrtWeights i * (x i : ℝ)) := by
  intro x y eq
  simp [Fin.sum_univ_two, sqrtWeights] at eq
  have aux : x 0 - y 0 = 0 ∧ x 1 - y 1 = 0 := by
    by_contra bad
    have gap := sqrt_norm_gap (x 0 - y 0) (x 1 - y 1) (not_and_or.mp bad)
    rw [Int.cast_sub, Int.cast_sub, show (x 0:ℝ) - y 0 + Real.sqrt 2 * (x 1 - y 1 : ℝ)
      = 0 by linarith, abs_zero, zero_mul] at gap
    exact absurd gap (by norm_num)
  funext i
  fin_cases i
  · exact sub_eq_zero.mp aux.1
  · exact sub_eq_zero.mp aux.2

private theorem sqrt_dilate (a b : ℤ) {q : ℕ} (ha : |a| ≤ q) (hb : |b| ≤ q)
    (h : a ≠ 0 ∨ b ≠ 0) :
    1 ≤ |(4*q:ℝ) * ((a:ℝ) + Real.sqrt 2 * b)| := by
  have ha' : |(a:ℝ)| ≤ q := by exact_mod_cast ha
  have hb' : |(b:ℝ)| ≤ q := by exact_mod_cast hb
  have conj : |(a:ℝ) - Real.sqrt 2 * b| ≤ 4*q := by
    refine (abs_sub _ _).trans ?_
    rw [abs_mul, abs_of_nonneg (Real.sqrt_nonneg _)]
    have bound : Real.sqrt 2 ≤ 2 := Real.sqrt_le_iff.mpr (by norm_num)
    linarith [mul_le_mul bound hb' (abs_nonneg _) (by norm_num)]
  rw [abs_mul, abs_of_nonneg (show (0:ℝ) ≤ 4*q by positivity), mul_comm]
  exact (sqrt_norm_gap a b h).trans (mul_le_mul_of_nonneg_left conj (abs_nonneg _))

/-- Convert a difference estimate into a separated shared alphabet. -/
theorem slope_alphabet (t : ℝ) (q : ℕ) (hq : 2 ≤ q)
    (gap : ∀ a b : ℤ, |a| < q → |b| < q → (a ≠ 0 ∨ b ≠ 0) →
      1 ≤ |(4*q:ℝ) * ((a:ℝ) + t*b)|) :
    ∃ b : Fin q ↪ Fin (4*q^2), ∀ x y : Fin 2 → Fin q, x ≠ y →
      1 ≤ |∑ i, ![1,t] i * (((b (x i)).val:ℝ) - ((b (y i)).val:ℝ))| := by
  have hpos : 0 < 4*q := by omega
  let b : Fin q ↪ Fin (4*q^2) :=
    ⟨fun i => ⟨4*q*i.val, by
      rw [sq, ← mul_assoc]
      exact Nat.mul_lt_mul_of_pos_left i.isLt hpos⟩,
      fun _ _ h => Fin.ext (Nat.mul_left_cancel hpos (congrArg Fin.val h))⟩
  refine ⟨b, ?_⟩
  intro x y ne
  let a (i : Fin 2) : ℤ := (x i).val - (y i).val
  have bound (i : Fin 2) : |a i| < q := by
    unfold a
    exact abs_lt.mpr (by have := (x i).isLt; have := (y i).isLt; omega)
  have hn : a 0 ≠ 0 ∨ a 1 ≠ 0 := by
    by_contra! eq
    apply ne
    funext i
    have heq : a i = 0 := by fin_cases i; exact eq.1; exact eq.2
    exact Fin.ext (by exact_mod_cast sub_eq_zero.mp heq)
  refine (gap (a 0) (a 1) (bound 0) (bound 1) hn).trans_eq ?_
  simp [Fin.sum_univ_two, a, b]
  congr 1
  ring

theorem sqrt_alphabet (q : ℕ) (hq : 2 ≤ q) :
    ∃ b : Fin q ↪ Fin (4*q^2), ∀ x y : Fin 2 → Fin q, x ≠ y →
      1 ≤ |∑ i, sqrtWeights i * (((b (x i)).val:ℝ) - ((b (y i)).val:ℝ))| := by
  exact slope_alphabet (Real.sqrt 2) q hq fun a b ha hb =>
    sqrt_dilate a b ha.le hb.le

/-- Any fixed padding factor is absorbed below the exponent 1/2. -/
theorem sqrt_growth (d : ℝ) (hd' : d < 1/2) (R : ℕ) (hR : 0 < R) :
    ∃ Q : ℕ, 2 ≤ Q ∧ ∀ q ≥ Q, ((R*(4*q^2):ℕ):ℝ)^d < q := by
  have hp : 0 < 1 - 2*d := by linarith
  obtain ⟨Q,hQ⟩ := exists_nat_gt (max 1 (((R*4:ℝ)^d)^((1-2*d)⁻¹)))
  refine ⟨Q, Nat.one_lt_cast.mp (max_lt_iff.mp hQ).1, ?_⟩
  intro q hq
  obtain ⟨hq₁,hq₂⟩ := max_lt_iff.mp (hQ.trans_le (Nat.cast_le.mpr hq))
  have hqpos : 0 < (q:ℝ) := zero_lt_one.trans hq₁
  have bound := (Real.rpow_inv_lt_iff_of_pos (by positivity) hqpos.le hp).mp hq₂
  rw [Nat.cast_mul, Nat.cast_mul, Nat.cast_ofNat, Nat.cast_pow, ← mul_assoc,
    Real.mul_rpow (by positivity) (by positivity), ← Real.rpow_natCast_mul hqpos.le]
  refine (mul_lt_mul_of_pos_right bound (by positivity)).trans_eq ?_
  rw [← Real.rpow_add hqpos]
  norm_num

theorem sqrt_many (d : ℝ) (_hd : 0 < d) (hd' : d < 1/2) (R : ℕ) (hR : 0 < R) :
    ∃ q : ℕ, 2 ≤ q ∧ ((R*(4*q^2):ℕ):ℝ)^d < q := by
  obtain ⟨Q, hQ, many⟩ := sqrt_growth d hd' R hR
  exact ⟨Q, hQ, many Q le_rfl⟩

#print axioms sqrt_growth
#print axioms sqrt_norm_gap
#print axioms sqrt_integer_injective
#print axioms sqrt_alphabet
#print axioms sqrt_many
end
end Crease.Balance
