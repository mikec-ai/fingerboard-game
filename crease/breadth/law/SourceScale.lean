import SourceCost

/-!
Choose a dictionary width strictly below log₂ n. The width can approach
that threshold as closely as the desired accuracy requires. Even with
the polynomial cost of preparing words, the library costs o(n/log n).
-/

namespace Crease.Entropy.Breadth
open Filter Real
noncomputable section

theorem log_power_cap (C r : ℝ) (k : ℕ) (hr : r < 1) {d : ℝ} (dc : 0 < d) :
    ∀ᶠ n : ℕ in atTop, C * (log n)^k * exp (r*log n) < d*n := by
  have large := Tendsto.const_mul_atTop (sub_pos.mpr hr)
    (tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R:=ℝ)))
  have h := (tendsto_const_nhds (x:=C/(1-r)^k)).mul
     ((tendsto_pow_mul_exp_neg_atTop_nhds_zero k).comp large)
  rw [mul_zero] at h
  filter_upwards [h.eventually_lt_const dc,eventually_ge_atTop 1] with n small hn
  have ne : (1-r)^k ≠ 0 := by have := sub_pos.mpr hr; positivity
  change C/(1-r)^k * (((1-r)*log n)^k*exp (-((1-r)*log n))) < d at small
  rw [mul_pow,← mul_assoc,← mul_assoc,div_mul_cancel₀ _ ne,
    show -((1-r)*log n) = r*log n + -log n by ring,exp_add,exp_neg,
    exp_log (by positivity : 0 < (n:ℝ)),← mul_assoc,← div_eq_mul_inv] at small
  exact (div_lt_iff₀ (by positivity : 0 < (n:ℝ))).mp small

private theorem library_small (k : ℕ) (q : ℝ) (hq : 0 < q) (cost : q*log 2 < 1)
    {d : ℝ} (dc : 0 < d) :
    ∀ᶠ n : ℕ in atTop, ∀ L : ℕ, (L:ℝ) ≤ q*log n →
      (((2*k+(L+1)*2^L*(L*k) : ℕ):ℝ)*log n < d*n) := by
  let C := (2+(q+1)*q)*k
  filter_upwards [log_power_cap C _ 3 cost dc,
    (tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R:=ℝ))).eventually_ge_atTop 1]
    with n small hn L bound
  change 1 ≤ log n at hn
  let y := exp (q*log 2*log n)
  have logpos : 0 < log n := by linarith
  have pow : (2:ℝ)^L ≤ y := by
    rw [← exp_log (by norm_num : (0:ℝ) < 2),← exp_nat_mul]
    apply exp_le_exp.mpr
    linarith [mul_le_mul_of_nonneg_right bound (log_pos (by norm_num : (1:ℝ) < 2)).le]
  have yp : 1 ≤ y := le_trans (one_le_pow₀ (by norm_num : (1:ℝ)≤2)) pow
  have p : (0:ℝ)<y := by linarith
  have one : 1 ≤ log n * log n * y := one_le_mul_of_one_le_of_one_le
    (one_le_mul_of_one_le_of_one_le hn hn) yp
  have base := mul_le_mul_of_nonneg_left one (by positivity : (0:ℝ)≤2*k)
  have words := mul_le_mul
    (mul_le_mul (by linarith : (L:ℝ)+1 ≤ (q+1)*log n) pow (by positivity) (by positivity))
    (mul_le_mul_of_nonneg_right bound (Nat.cast_nonneg (α:=ℝ) k)) (by positivity) (by positivity)
  push_cast
  apply lt_of_le_of_lt _ small
  change _ ≤ C*log n ^3*y
  unfold C
  linarith [mul_le_mul_of_nonneg_right (add_le_add base words) logpos.le]

private theorem width (W : ℕ) {a b q : ℝ}
    (good : a < q * (b*log 2)) (pos : 0 < b) (hq : 0 < q) (cost : q*log 2 < 1) :
    ∀ᶠ n : ℕ in atTop, ∃ L : ℕ, W < L ∧ L ≤ n.log2 ∧ (L:ℝ) ≤ q*log n ∧
      ∀ t : ℕ, (t:ℝ) ≤ a*n → ((t/(L-W):ℕ):ℝ)*log n ≤ b*n*log 2 := by
  have l2 := log_pos (by norm_num : (1:ℝ) < 2)
  have big := tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R:=ℝ))
  filter_upwards [(Tendsto.const_mul_atTop (sub_pos.mpr good) big).eventually_ge_atTop
    ((W+1)*(b*log 2)),(Tendsto.const_mul_atTop hq big).eventually_ge_atTop (W+1:ℝ),
    eventually_ge_atTop 2] with n hi lo hn
  change (q*(b*log 2)-a)*log n ≥ (W+1)*(b*log 2) at hi
  change q*log n ≥ (W+1:ℝ) at lo
  let L := ⌊q*log n⌋₊
  have np : 0 < (n:ℝ) := by positivity
  have lp : 0 < log n := log_pos (by exact_mod_cast hn)
  have wl : W < L := Nat.le_floor (by push_cast; exact lo)
  have bound : (L:ℝ) ≤ q*log n := Nat.floor_le (by positivity)
  have low : q*log n < L+1 := Nat.lt_floor_add_one _
  refine ⟨L,wl,?_,bound,?_⟩
  · apply (Nat.le_log2 (by omega : n ≠ 0)).mpr
    have h : (2:ℝ)^L ≤ n := by
      apply (log_le_log_iff (by positivity) np).mp
      rw [log_pow]
      linarith [mul_le_mul_of_nonneg_right bound l2.le,
        mul_le_mul_of_nonneg_right cost.le lp.le]
    exact_mod_cast h
  · intro t ht
    have pw : 0 < ((L-W:ℕ):ℝ) := by exact_mod_cast Nat.sub_pos_of_lt wl
    apply (mul_le_mul_of_nonneg_right Nat.cast_div_le lp.le).trans
    rw [div_mul_eq_mul_div]
    apply (div_le_iff₀ pw).mpr
    rw [Nat.cast_sub wl.le]
    have f : a*log n ≤ ((L:ℝ)-W)*(b*log 2) := by
      linarith [mul_le_mul_of_nonneg_right low.le (mul_nonneg pos.le l2.le)]
    linarith [mul_le_mul_of_nonneg_right ht lp.le,mul_le_mul_of_nonneg_right f np.le]

/-- Uniform choice of a dictionary width. W is the maximum extra charge
per boundary. t can be any realized total cost in the indicated range. -/
theorem assembly_scale (k W : ℕ) (a b : ℝ) (ha : 0 ≤ a) (lt : a < b) :
    ∀ᶠ n : ℕ in atTop, ∃ L : ℕ, W < L ∧ L ≤ n.log2 ∧ ∀ t : ℕ, (t:ℝ) ≤ a*n →
      (((2*k+(L+1)*2^L*(L*k)+t/(L-W) : ℕ):ℝ)*log n < b*n*log 2) := by
  obtain ⟨v,hi,lo⟩ := exists_between lt
  have pv := lt_of_le_of_lt ha hi
  have l2 := log_pos (by norm_num : (1:ℝ) < 2)
  have interval : a/(v*log 2) < 1/log 2 := by
    rw [div_lt_div_iff₀ (by positivity) l2,one_mul]
    exact mul_lt_mul_of_pos_right hi l2
  obtain ⟨q,gap,small⟩ := exists_between interval
  have hq := lt_of_le_of_lt (div_nonneg ha (by positivity)) gap
  have good := (div_lt_iff₀ (by positivity : 0 < v*log 2)).mp gap
  have c := (lt_div_iff₀ l2).mp small
  filter_upwards [width W good pv hq c,library_small k q hq c
    (mul_pos (sub_pos.mpr lo) l2)] with n pick cheap
  obtain ⟨L,w,l,bound,fee⟩ := pick
  refine ⟨L,w,l,fun t paid => ?_⟩
  rw [Nat.cast_add,add_mul]
  linarith [cheap L bound,fee t paid]

#print axioms assembly_scale
end
end Crease.Entropy.Breadth
