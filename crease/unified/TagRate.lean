import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! A bounded per-stage cost to the digit count or base does not change
the limiting dimension when the raw widths tend to infinity. -/
namespace Crease.Transfer
open Filter Topology Finset

private theorem log_width_diverges {N : ℕ → ℕ} (large : Tendsto N atTop atTop) :
    Tendsto (fun n => Real.log (N n)) atTop atTop :=
  Real.tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop.comp large)

theorem accumulated_diverges {y : ℕ → ℝ} (hy : Tendsto y atTop atTop) :
    Tendsto (fun n => ∑ i ∈ range n, y i) atTop atTop := by
  obtain ⟨k, h⟩ := eventually_atTop.mp (hy.eventually (eventually_ge_atTop 1))
  let c := (∑ i ∈ range k, y i) - (k:ℝ)
  apply tendsto_atTop_mono' atTop _ (tendsto_atTop_add_const_right atTop c
    (tendsto_natCast_atTop_atTop (R := ℝ)))
  filter_upwards [eventually_ge_atTop k] with n hn
  change (n:ℝ) + c ≤ ∑ i ∈ range n, y i
  induction n, hn using Nat.le_induction with
  | base => simp [c]
  | succ n hn ih =>
    rw [Nat.cast_add, Nat.cast_one, sum_range_succ]
    linarith only [ih, h n hn]

private theorem ratio_lower {x y : ℕ → ℝ} {D s : ℝ} (hy : Tendsto y atTop atTop)
    (rate : Tendsto (fun n => x n / y n) atTop (𝓝 D)) (hs : s < D) :
    ∀ᶠ n in atTop, s < (∑ i ∈ range n, x i) / (∑ i ∈ range n, y i) := by
  obtain ⟨d,sd,dD⟩ := exists_between hs
  obtain ⟨k,h⟩ := eventually_atTop.mp
    ((rate.eventually (lt_mem_nhds dD)).and (hy.eventually (eventually_gt_atTop 0)))
  let c := (∑ i ∈ range k, x i) - d * (∑ i ∈ range k, y i)
  have partial_bound (n : ℕ) (hn : k ≤ n) :
      c + d * (∑ i ∈ range n, y i) ≤ ∑ i ∈ range n, x i := by
    induction n, hn using Nat.le_induction with
    | base => simp [c]
    | succ n hn ih =>
      rw [sum_range_succ, sum_range_succ, mul_add]
      linarith only [ih, (lt_div_iff₀ (h n hn).2).mp (h n hn).1]
  have growing := accumulated_diverges hy
  have near := (growing.const_div_atTop c).add_const d
  rw [zero_add] at near
  filter_upwards [eventually_ge_atTop k, growing.eventually (eventually_gt_atTop 0),
    near.eventually (lt_mem_nhds sd)] with n hk hp hnd
  apply lt_of_lt_of_le hnd
  rw [le_div_iff₀ hp, add_mul, div_mul_cancel₀ _ hp.ne']
  exact partial_bound n hk

/-- Weighted averaging with diverging weights. Handles arbitrary repetitions
and jumps without extra regularity assumptions. -/
theorem prefix_ratio {x y : ℕ → ℝ} {D : ℝ} (hy : Tendsto y atTop atTop)
    (rate : Tendsto (fun n => x n / y n) atTop (𝓝 D)) :
    Tendsto (fun n => (∑ i ∈ range n, x i) / (∑ i ∈ range n, y i)) atTop (𝓝 D) := by
  refine tendsto_order.mpr ⟨fun s hs => ratio_lower hy rate hs, ?_⟩
  intro s hs
  have neg : Tendsto (fun n => -x n / y n) atTop (𝓝 (-D)) := by
    simpa only [neg_div] using rate.neg
  simpa only [sum_neg_distrib,neg_div,neg_lt_neg_iff] using
    (ratio_lower hy neg (neg_lt_neg hs))

/-- Taking only half the raw symbols costs at most log 3 per stage,
including odd alphabet sizes. -/
theorem one_bit_loss {k : ℕ} (hk : 2 ≤ k) :
    Real.log (k:ℝ) - Real.log 3 ≤ Real.log (k / 2 : ℕ) ∧
    Real.log (k / 2 : ℕ) ≤ Real.log k := by
  have low : 0 < k / 2 := by omega
  have cover : k ≤ 3 * (k / 2) := by omega
  have p : 0 < ((k/2 : ℕ) : ℝ) := Nat.cast_pos.mpr low
  have est := Real.log_le_log (by positivity : 0 < (k:ℝ))
    (show (k:ℝ) ≤ 3 * ((k/2 : ℕ):ℝ) by exact_mod_cast cover)
  rw [Real.log_mul (by norm_num) p.ne'] at est
  exact ⟨by linarith only [est], Real.log_le_log p (Nat.cast_le.mpr (Nat.div_le_self k 2))⟩

/-- Effective log size per log padded width, after encoding one bit. -/
theorem one_bit_rate {K N : ℕ → ℕ} {C : ℕ} {D : ℝ}
    (hk : ∀ j, 2 ≤ K j) (large : Tendsto N atTop atTop) (hc : 0 < C)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (N j)) atTop (𝓝 D)) :
    Tendsto (fun j => Real.log (K j / 2 : ℕ) / Real.log (C * N j : ℕ)) atTop (𝓝 D) := by
  have width := log_width_diverges large
  have gain : Tendsto (fun j => Real.log (K j / 2 : ℕ) / Real.log (N j)) atTop (𝓝 D) := by
    have lo := rate.sub (width.const_div_atTop (Real.log 3))
    rw [sub_zero] at lo
    apply tendsto_of_tendsto_of_tendsto_of_le_of_le' lo rate
    · filter_upwards [width.eventually (eventually_ge_atTop 0)] with j hj
      rw [← sub_div]
      exact div_le_div_of_nonneg_right (one_bit_loss (hk j)).1 hj
    · filter_upwards [width.eventually (eventually_ge_atTop 0)] with j hj
      exact div_le_div_of_nonneg_right (one_bit_loss (hk j)).2 hj
  have cost := (width.const_div_atTop (Real.log C)).add_const 1
  rw [zero_add] at cost
  have result := gain.div cost one_ne_zero
  rw [div_one] at result
  apply result.congr'
  filter_upwards [large.eventually (eventually_gt_atTop 0),
    width.eventually (eventually_gt_atTop 0)] with j hp hlog
  simp only [Pi.div_apply, Nat.cast_mul, Real.log_mul (Nat.cast_pos.mpr hc).ne'
    (Nat.cast_pos.mpr hp).ne']
  have h : Real.log (N j) ≠ 0 := hlog.ne'
  rw [← div_self h, ← add_div, div_div_div_cancel_right₀ h]


theorem log_product (b : ℕ → ℕ) (hb : ∀ i, 0 < b i) (n : ℕ) :
    Real.log (∏ i ∈ range n, b i : ℕ) = ∑ i ∈ range n, Real.log (b i) := by
  rw [Nat.cast_prod, Real.log_prod]
  exact fun i _ => (Nat.cast_pos.mpr (hb i)).ne'

/-- The cumulative ratio of retained paths to grid size has the same logarithmic
limit as the original finite alphabets. No restriction on jumps between stages
is required for this part of the construction. -/
theorem one_bit_product_rate {K N : ℕ → ℕ} {C : ℕ} {D : ℝ}
    (hk : ∀ j, 2 ≤ K j) (hn : ∀ j, 0 < N j) (large : Tendsto N atTop atTop)
    (hc : 0 < C)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (N j)) atTop (𝓝 D)) :
    Tendsto (fun n => Real.log (∏ i ∈ range n, K i / 2 : ℕ) /
      Real.log (∏ i ∈ range n, C * N i : ℕ)) atTop (𝓝 D) := by
  have grow : Tendsto (fun j => C * N j) atTop atTop :=
    tendsto_atTop_mono (fun j => Nat.le_mul_of_pos_left (N j) hc) large
  have lower (j) : 0 < K j / 2 := Nat.div_pos (hk j) (by decide)
  have lim := prefix_ratio (log_width_diverges grow) (one_bit_rate hk large hc rate)
  apply lim.congr'
  filter_upwards with n
  rw [log_product (fun j => K j / 2) lower n,
      log_product (fun j => C * N j) (fun j => Nat.mul_pos hc (hn j)) n]

/-- The exponential-in-level-count factor in the moment bound is subpower
in the product of the bases. -/
theorem stage_cost {M : ℕ → ℕ} (hm : ∀ j, 0 < M j) (large : Tendsto M atTop atTop) :
    Tendsto (fun n : ℕ => (n:ℝ) / Real.log (∏ i ∈ range n, M i : ℕ)) atTop (𝓝 0) := by
  have width := log_width_diverges large
  have lim := prefix_ratio (x := fun _ => 1) width (width.const_div_atTop 1)
  apply lim.congr'
  filter_upwards with n
  simp only [sum_const, card_range, nsmul_eq_mul, mul_one, log_product M hm n]

#print axioms prefix_ratio
#print axioms one_bit_product_rate
#print axioms stage_cost
end Crease.Transfer
