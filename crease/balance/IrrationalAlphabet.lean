import QuadraticAlphabet
import ReceiverPad

/-! Arbitrary irrational slopes. If two consecutive scales both fail a
separation test, their witnesses must give the same rational approximation.
An infinite run of failures would force the slope to be rational. -/
namespace Crease.Balance
noncomputable section

private theorem irrational_no_zero {t : ℝ} (ht : t ∉ Set.range ((↑) : ℚ → ℝ))
    (a b : ℤ) (hb : b ≠ 0) : (a:ℝ) + t*b ≠ 0 := by
  intro e
  apply ht
  refine ⟨-(a:ℚ)/b,?_⟩
  rw [Rat.cast_div, Rat.cast_neg, Rat.cast_intCast, Rat.cast_intCast]
  exact (div_eq_iff (by exact_mod_cast hb : (b:ℝ) ≠ 0)).mpr (by linarith)

private theorem adjacent_slope (t : ℝ) (q : ℕ) (a b c e : ℤ)
    (hb : b ≠ 0) (hs : |b| < q) (h : (2*q:ℝ) * |(a:ℝ)+t*b| < 1)
    (he : e ≠ 0) (hs' : |e| < (↑(q+1:ℕ):ℤ))
    (h' : (2*↑(q+1:ℕ):ℝ) * |(c:ℝ)+t*e| < 1) :
    |(a:ℝ)+t*b| / |(b:ℝ)| = |(c:ℝ)+t*e| / |(e:ℝ)| := by
  have det : a*e-c*b = 0 := by
    by_contra ne
    have low : 1 ≤ |(a:ℝ)*e-c*b| := by exact_mod_cast Int.one_le_abs ne
    rw [show (a:ℝ)*e-c*b = (a+t*(b:ℝ))*e - (c+t*(e:ℝ))*b by ring] at low
    have up := low.trans (abs_sub _ _)
    rw [abs_mul, abs_mul] at up
    have eb : |(e:ℝ)| ≤ q := by exact_mod_cast (show |e| ≤ (q:ℤ) by omega)
    have bb : |(b:ℝ)| ≤ ↑(q+1:ℕ) := by exact_mod_cast (show |b| ≤ (↑(q+1:ℕ):ℤ) by omega)
    linarith only [h, h', up, mul_le_mul_of_nonneg_left eb (abs_nonneg ((a:ℝ)+t*b)),
      mul_le_mul_of_nonneg_left bb (abs_nonneg ((c:ℝ)+t*e))]
  have dr : (a:ℝ)*e-c*b = 0 := by exact_mod_cast det
  rw [div_eq_div_iff (by simp [hb]) (by simp [he]), ← abs_mul, ← abs_mul]
  congr 1
  linarith only [dr]

/-- Arbitrarily large scales suffice. The first integer is unrestricted. -/
theorem irrational_record (t : ℝ) (ht : t ∉ Set.range ((↑) : ℚ → ℝ)) (Q : ℕ) :
    ∃ q : ℕ, Q ≤ q ∧ ∀ a b : ℤ, b ≠ 0 → |b| < q →
      1 ≤ (2*q:ℝ) * |(a:ℝ) + t*b| := by
  by_contra! bad
  choose a b hb hs hf using fun n : ℕ => bad (Q+n) (Nat.le_add_right _ _)
  let r (n : ℕ) := |(a n:ℝ) + t*b n| / |(b n:ℝ)|
  have same (n : ℕ) : r 0 = r n := by
    induction n with
    | zero => rfl
    | succ n ih =>
      exact ih.trans (adjacent_slope t (Q+n) _ _ _ _ (hb n) (hs n) (hf n)
        (hb (n+1)) (hs (n+1)) (hf (n+1)))
  have pos : 0 < r 0 := div_pos (abs_pos.mpr (irrational_no_zero ht _ _ (hb 0)))
    (abs_pos.mpr (by exact_mod_cast hb 0))
  obtain ⟨n,hn⟩ := exists_nat_gt (1/r 0)
  have low := (div_lt_iff₀ pos).mp hn
  rw [same n] at low
  have ec : r n ≤ |(a n:ℝ) + t*b n| :=
    div_le_self (abs_nonneg _) (by exact_mod_cast Int.one_le_abs (hb n))
  have size : (n:ℝ) ≤ 2*↑(Q+n:ℕ) := by exact_mod_cast (show n ≤ 2*(Q+n) by omega)
  exact lt_asymm (low.trans_le (mul_le_mul size ec (by rw [← same n]; exact pos.le)
    (by positivity))) (hf n)

theorem irrational_integer_injective (t : ℝ) (ht : t ∉ Set.range ((↑) : ℚ → ℝ)) :
    Function.Injective (fun x : Fin 2 → ℤ => ∑ i, ![1,t] i * (x i : ℝ)) := by
  intro x y eq
  simp [Fin.sum_univ_two] at eq
  have h₁ : x 1 = y 1 := by
    by_contra ne
    apply irrational_no_zero ht (x 0 - y 0) (x 1 - y 1) (sub_ne_zero.mpr ne)
    rw [Int.cast_sub, Int.cast_sub]
    linarith
  rw [h₁] at eq
  funext i
  fin_cases i
  · exact_mod_cast (add_right_cancel eq)
  · exact h₁

/-- No upper bound on the jumps between good scales is required. -/
theorem irrational_alphabet (t : ℝ) (ht : t ∉ Set.range ((↑) : ℚ → ℝ))
    (d : ℝ) (_hd : 0 < d) (hd' : d < 1/2) (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated ![1,t] b) ∧
      ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^((1:ℝ)/2) := by
  obtain ⟨Q,hQ,growth⟩ := sqrt_growth d hd' R hR
  obtain ⟨q,hq,sep⟩ := irrational_record t ht Q
  have size : 2 ≤ q := hQ.trans hq
  have qpos : 0 < q := by omega
  refine ⟨4*q^2,q,by positivity,qpos,?_,growth q hq,?_⟩
  · apply slope_alphabet t q size
    intro a b _ hb ne
    rw [abs_mul, abs_of_nonneg (by positivity : (0:ℝ) ≤ 4*q)]
    by_cases h : b = 0
    · have ha : 1 ≤ |(a:ℝ)| := by exact_mod_cast Int.one_le_abs (ne.resolve_right (not_not.mpr h))
      rw [h, Int.cast_zero, mul_zero, add_zero]
      exact ha.trans (le_mul_of_one_le_left (abs_nonneg _)
        (by exact_mod_cast (show 1 ≤ 4*q by omega)))
    · exact (sep a b h hb).trans (mul_le_mul_of_nonneg_right
        (by linarith [Nat.cast_nonneg (α:=ℝ) q]) (abs_nonneg _))
  · rw [← Real.sqrt_eq_rpow]
    apply Real.le_sqrt_of_sq_le
    exact_mod_cast (Nat.le_mul_of_pos_left (q^2) (by decide : 0 < 4)).trans
      (Nat.le_mul_of_pos_left _ hR)

#print axioms irrational_record
#print axioms irrational_integer_injective
#print axioms irrational_alphabet
end
end Crease.Balance
