import Mass
import Example

/-! A bound for arbitrary small sets, including sets of diameter zero.
At the first grid finer than the diameter, use the preceding grid to
obtain a strict open-ball cover, even for exact powers of the base. -/
namespace Crease.Balance
open MeasureTheory Set Filter Topology
open scoped ENNReal

private theorem find_scale (a : ℕ → Level) (start : a 0 = root)
    (diverges : Tendsto (fun n => (a n).P) atTop atTop)
    {D : ℝ} (pos : 0 < D) (small : D < 1) :
    ∃ n, 1 / ((a (n+1)).P:ℝ) ≤ D ∧ D < 1 / ((a n).P:ℝ) := by
  have lim : Tendsto (fun n => 1 / ((a n).P:ℝ)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_natCast_atTop_atTop.comp diverges)
  have ex : ∃ n, 1 / ((a n).P:ℝ) ≤ D :=
    ((tendsto_order.mp lim).2 D pos).exists.imp fun _ h => h.le
  have finer := Nat.find_spec ex
  cases e : Nat.find ex with
  | zero =>
    rw [e, start] at finer
    exact (not_le_of_gt small (by simpa [root] using finer)).elim
  | succ n =>
    refine ⟨n, e ▸ finer, lt_of_not_ge (Nat.find_min ex ?_)⟩
    rw [e]
    exact Nat.lt_succ_self _

private theorem scale_cost {P N K d D : ℝ} (hp : 0 < P) (hn : 0 < N) (hk : 0 < K)
    (hd : 0 ≤ d) (count : P ^ d ≤ N * K) (small : 1 / P ≤ D) :
    3 / N ≤ 3 * K * D ^ d := by
  have pow := Real.rpow_le_rpow (by positivity) small hd
  rw [Real.div_rpow zero_le_one hp.le, Real.one_rpow] at pow
  have bound := (div_le_div_of_nonneg_left zero_le_one
    (Real.rpow_pos_of_pos hp d) count).trans pow
  refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_left bound (by positivity : 0 ≤ 3 * K))
  field_simp
  ring

/-- A common budget for a changing sequence of masks suffices. -/
theorem tower_density {masks : ℕ → Mask} (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    (hN : Tendsto (fun n => (a n).N) atTop atTop) {d K : ℝ}
    (hdim : 0 ≤ d) (hk : 0 < K) (count : ∀ n, ((a (n+1)).P:ℝ)^d ≤ (a n).N * K)
    (s : Set ℝ) (hd : EMetric.diam s ≤ (1/2:ℝ≥0∞)) :
    pathLaw a s ≤ 3 * ENNReal.ofReal K * EMetric.diam s ^ d := by
  rcases s.eq_empty_or_nonempty with h | ⟨x,hx⟩
  · rw [h, measure_empty]
    exact zero_le _
  by_cases hz : EMetric.diam s = 0
  · rw [(EMetric.diam_eq_zero_iff.mp hz).eq_singleton_of_mem hx,
      path_singleton_null step hN x]
    exact zero_le _
  have half : (1/2:ℝ≥0∞) < 1 := by
    rw [← ENNReal.ofReal_ofNat 2, ← ENNReal.ofReal_one,
      ← ENNReal.ofReal_div_of_pos (by norm_num), ENNReal.ofReal_lt_ofReal_iff (by norm_num)]
    norm_num
  have fin := ((hd.trans_lt half).trans ENNReal.one_lt_top).ne
  have small : (EMetric.diam s).toReal < 1 :=
    ENNReal.toReal_lt_of_lt_ofReal (by rw [ENNReal.ofReal_one]; exact hd.trans_lt half)
  obtain ⟨n,lo,hi⟩ := find_scale a start (grid_tendsto step)
    (ENNReal.toReal_pos hz fin) small
  have cover : s ⊆ Metric.ball x (1 / ((a n).P:ℝ)) := by
    intro y hy
    apply Metric.mem_ball.mpr
    have le := EMetric.edist_le_diam_of_mem hy hx
    rw [edist_dist, ENNReal.ofReal_le_iff_le_toReal fin] at le
    exact le.trans_lt hi
  refine ((measure_mono cover).trans
    (ball_mass step n x le_rfl)).trans ?_
  have cost := scale_cost (Nat.cast_pos.mpr (a (n+1)).positive)
    (Nat.cast_pos.mpr (a n).nonempty) hk hdim (count n) lo
  refine (ENNReal.ofReal_le_ofReal cost).trans (le_of_eq ?_)
  rw [ENNReal.ofReal_mul (by positivity), ENNReal.ofReal_mul (by positivity),
    ENNReal.ofReal_ofNat, ← ENNReal.ofReal_rpow_of_nonneg ENNReal.toReal_nonneg hdim,
    ENNReal.ofReal_toReal fin]

theorem fixed_density (m : Mask) (hk : 1 < m.K) (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) (s : Set ℝ)
    (hd : EMetric.diam s ≤ (1/2:ℝ≥0∞)) :
    pathLaw a s ≤ 3 * (m.K:ℝ≥0∞) * EMetric.diam s ^ (Real.log m.K / Real.log m.M) := by
  have counts := fixed_counts m a start step
  have hN : Tendsto (fun n => (a n).N) atTop atTop :=
    (Nat.tendsto_pow_atTop_atTop_of_one_lt hk).congr
      (fun n => (counts n).2.symm)
  have hlog : 0 ≤ Real.log m.K / Real.log m.M :=
    (div_pos (Real.log_pos (Nat.one_lt_cast.mpr hk))
      (Real.log_pos (Nat.one_lt_cast.mpr m.base))).le
  rw [← ENNReal.ofReal_natCast]
  refine tower_density (masks := fun _ => m) a start step hN hlog
    (Nat.cast_pos.mpr m.nonempty) (fun n => ?_) s hd
  rw [fixed_power m a start step, (counts (n+1)).2, pow_succ, ← (counts n).2, Nat.cast_mul]

theorem four_density (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) fourMask f)
    (s : Set ℝ) (hd : EMetric.diam s ≤ (1/2:ℝ≥0∞)) :
    pathLaw a s ≤ 6 * EMetric.diam s ^ (1/2:ℝ) := by
  have h := fixed_density fourMask (by decide) a start step s hd
  rw [four_ratio, show fourMask.K = 2 from rfl] at h
  norm_num at h
  exact h

#print axioms fixed_density
#print axioms four_density
end Crease.Balance
