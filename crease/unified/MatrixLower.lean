import MatrixLowerHolder

/-! Exact Hausdorff dimension for the one-bit construction, before any
table is randomized. Integer letters prevent accidental overlap. -/
namespace Crease.Transfer
open Finset Filter Topology
open scoped ENNReal NNReal
noncomputable section

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {w : ℕ → ℕ} {c : ℕ} {D : ℝ}

theorem bit_power_lag (h : BitBounds c (fun j => w j) S U)
    (hk : ∀ j, 2 ≤ K j) (large : Tendsto w atTop atTop)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (c * w n : ℕ) /
      Real.log (∏ i ∈ range n, c * w i : ℕ)) atTop (𝓝 0)) {d : ℝ} (hd : d < D) :
    ∀ᶠ n in atTop, radixLevel (fun i => (c:ℝ) * w i) (n+1) ^ d ≤ population K n := by
  have hw (j) : 0 < w j := by exact_mod_cast h.width j
  have hc : 0 < c := lt_of_lt_of_le (by decide : 0 < 2) (by exact_mod_cast h.pad)
  have gain := (one_bit_product_rate hk hw large hc rate).sub (lag.const_mul d)
  rw [mul_zero,sub_zero] at gain
  let M := fun i => (c:ℝ) * w i
  filter_upwards [gain.eventually (lt_mem_nhds hd),
    h.growth.eventually (eventually_gt_atTop 1)] with n win big
  have big' : 1 < radixLevel M n := big
  have pos := Real.log_pos big'
  have eq : ((∏ i ∈ range n, c * w i : ℕ):ℝ) = radixLevel M n := by
    simp only [Nat.cast_prod, Nat.cast_mul, radixLevel, M]
  rw [eq, Nat.cast_mul, ← mul_div_assoc, ← sub_div, lt_div_iff₀ pos] at win
  have hp : 0 < M n := h.base n
  have qpos : 0 < radixLevel M n := radix_pos h.base n
  have next : radixLevel M (n+1) = radixLevel M n * M n := prod_range_succ M n
  refine ((Real.log_lt_log_iff (Real.rpow_pos_of_pos (radix_pos h.base (n+1)) d)
    (population_pos hk n)).mp ?_).le
  rw [Real.log_rpow (radix_pos h.base (n+1)), next, Real.log_mul qpos.ne' hp.ne', mul_add]
  exact lt_sub_iff_add_lt.mp win

/-- Compact image dimension equals the unpadded alphabet rate. The upper
bound uses all cylinder covers, and the lower bound uses a Hölder inverse
from a subset of the image onto [0,1). -/
theorem bit_exact_dimension (code : TagCode S b) (h : BitBounds c (fun j => w j) S U)
    (hk : ∀ j, 2 ≤ K j) (large : Tendsto w atTop atTop)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 D))
    (integral : ∀ n i, ∃ z : ℤ, (z:ℝ) = S n i)
    (lag : Tendsto (fun n => Real.log (c * w n : ℕ) /
      Real.log (∏ i ∈ range n, c * w i : ℕ)) atTop (𝓝 0)) :
    dimH (Set.range (bitPoint c (fun j => w j) b U)) = ENNReal.ofReal D := by
  refine le_antisymm (bit_dimension code h hk large rate) ?_
  by_contra! below
  obtain ⟨d, _, lo, hi⟩ := ENNReal.lt_iff_exists_real_btwn.mp below
  have pos := ENNReal.ofReal_pos.mp (lt_of_le_of_lt bot_le lo)
  have less := (ENNReal.ofReal_lt_ofReal_iff
    (ENNReal.ofReal_pos.mp (lt_of_le_of_lt bot_le hi))).mp hi
  exact not_le_of_gt lo (bit_lower code h hk integral pos (bit_power_lag h hk large rate lag less))

#print axioms bit_exact_dimension
end
end Crease.Transfer
