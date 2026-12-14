import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
The scale argument is independent of pairs, intervals and folding. A local
failure passes to an actual subproblem whose normalized energy grows.
After 2^24 such failures that energy would grow by a factor greater than
16. The proof uses only integer widths and rational energies.
-/
namespace Midpoint

private def gain : ℚ := 1000001 / 1000000

private lemma gain_ge_one : 1 ≤ gain := by
  norm_num [gain]

/-- Bernoulli's inequality in the form needed for one block. -/
private lemma gain_linear (k : ℕ) :
    (1000000 : ℚ) + k ≤ 1000000 * gain ^ k := by
  induction k with
  | zero => norm_num
  | succ k ih =>
    rw [Nat.cast_succ, pow_succ, ← mul_assoc]
    apply le_trans _ (mul_le_mul_of_nonneg_right ih (le_trans zero_le_one gain_ge_one))
    unfold gain
    linarith [Nat.cast_nonneg (α := ℚ) k]

private lemma gain_block {k : ℕ} (h : 15000000 ≤ k) :
    (2 : ℚ) ^ 4 ≤ gain ^ k := by
  have hk : (15000000 : ℚ) ≤ k := by exact_mod_cast h
  linarith [gain_linear k]

private lemma gain_total (a k : ℕ) (hk : 15000000 ≤ k) :
    2 * ((2 : ℚ) ^ a) ^ 4 < gain ^ (k * (a + 1)) := by
  rw [pow_mul]
  apply lt_of_lt_of_le _
    (pow_le_pow_left₀ (by norm_num) (gain_block hk) (a + 1))
  rw [← pow_mul, ← pow_mul, ← pow_succ', Nat.mul_comm a]
  exact (pow_lt_pow_iff_right₀ (by norm_num : (1 : ℚ) < 2)).2 (by omega)

/-- A floor loses at most a factor of two at a nonempty scale. -/
private lemma floor_cost (w d : ℕ) (hd : 0 < d) (h : 1 ≤ w / d) :
    w ≤ w / d * (d * 2) := by
  have h₁ := (Nat.div_lt_iff_lt_mul hd).mp (Nat.lt_succ_self (w / d))
  have h₂ : w / d + 1 ≤ w / d * 2 := by omega
  exact h₁.le.trans ((Nat.mul_le_mul_right d h₂).trans_eq
    (by rw [Nat.mul_assoc, Nat.mul_comm 2 d]))

/-- Retain both the absolute and relative width guarantees. -/
private lemma widths (a W i : ℕ)
    (hw : 2 ^ (16 + 2^29 * (a+1)) ≤ W) (hi : i ≤ 2^24 * (a+1)) :
    let n := W / 2 ^ (24 * i)
    2^24 ≤ n ∧ n ≤ W ∧ 2*W ≤ n * 2^(2^29 * (a+1)) := by
  have he : 24 * i + 24 ≤ 2^29 * (a+1) := by omega
  have hd := Nat.two_pow_pos (24 * i)
  have hn : 2 ^ 24 ≤ W / 2 ^ (24 * i) := by
    apply (Nat.le_div_iff_mul_le hd).2
    rw [← pow_add]
    exact (Nat.pow_le_pow_right Nat.zero_lt_two (by omega)).trans hw
  refine ⟨hn, Nat.div_le_self _ _, ?_⟩
  let d := 2 ^ (24 * i)
  calc
    2 * W = W * 2 := Nat.mul_comm _ _
    _ ≤ W / d * (d * 2) * 2 :=
      Nat.mul_le_mul_right 2 (floor_cost W d hd (le_trans (Nat.two_pow_pos 24) hn))
    _ = W / d * 2 ^ (24 * i + 2) := by rw [Nat.mul_assoc, Nat.mul_assoc d, pow_add]; rfl
    _ ≤ W / d * 2 ^ (2^29 * (a+1)) :=
      Nat.mul_le_mul_left _ (Nat.pow_le_pow_right Nat.zero_lt_two (by omega))

/-- Starting at width W, a step either stops or increases the energy on
a subproblem at width n / 2^24. A run of failures would exceed energy one. -/
theorem iterate {T : Type} (P : T → ℕ → Prop) (f : T → ℕ → ℚ)
    (good : ℕ → Prop) (a W : ℕ) (s : T)
    (hw : 2 ^ (16 + 2^29 * (a+1)) ≤ W)
    (hs : P s W)
    (hi : 1 ≤ 2 * ((2:ℚ)^a)^4 * f s W)
    (hb : ∀ t n, P t n → f t n ≤ 1)
    (step : ∀ t n, P t n → 2^24 ≤ n → 1 ≤ 2 * ((2:ℚ)^a)^4 * f t n →
      good n ∨ ∃ t', P t' (n / 2^24) ∧
        (1000001:ℚ) * f t n ≤ 1000000 * f t' (n / 2^24)) :
    ∃ n : ℕ, 2^24 ≤ n ∧ n ≤ W ∧ 2*W ≤ n * 2^(2^29 * (a+1)) ∧ good n := by
  by_contra failure
  let n := fun i : ℕ => W / 2 ^ (24 * i)
  let c := 2 * ((2:ℚ)^a)^4
  have hc : 0 ≤ c := by unfold c; positivity
  have sequence : ∀ i, i ≤ 2^24 * (a+1) →
      ∃ t, P t (n i) ∧ gain ^ i ≤ c * f t (n i) := by
    intro i
    induction i with
    | zero =>
      intro _
      have hn : n 0 = W := by simp [n]
      rw [hn, pow_zero]
      exact ⟨s, hs, hi⟩
    | succ i ih =>
      intro h
      have hi' := (Nat.le_succ _).trans h
      have ⟨t, ht, he⟩ := ih hi'
      have ⟨hl, hu, hr⟩ := widths a W i hw hi'
      have fe : 1 ≤ c * f t (n i) := (one_le_pow₀ gain_ge_one).trans he
      rcases step t (n i) ht hl fe with stop | ⟨t', ht', he'⟩
      · exact (failure ⟨n i, hl, hu, hr, stop⟩).elim
      have shrink : n (i+1) = n i / 2^24 := by
        unfold n
        rw [Nat.div_div_eq_div_mul, ← pow_add, Nat.mul_succ]
      rw [shrink]
      refine ⟨t', ht', ?_⟩
      have hh : gain * f t (n i) ≤ f t' (n i / 2^24) := by
        unfold gain
        linarith only [he']
      calc
        gain ^ (i+1) = gain * gain ^ i := pow_succ' _ _
        _ ≤ gain * (c * f t (n i)) :=
          mul_le_mul_of_nonneg_left he (le_trans zero_le_one gain_ge_one)
        _ = c * (gain * f t (n i)) := mul_left_comm _ _ _
        _ ≤ c * f t' (n i / 2^24) := mul_le_mul_of_nonneg_left hh hc
  obtain ⟨t, ht, he⟩ := sequence _ (le_refl _)
  have hh := mul_le_mul_of_nonneg_left (hb t _ ht) hc
  rw [mul_one] at hh
  exact (gain_total a (2^24) (by decide)).not_ge (he.trans hh)

end Midpoint
