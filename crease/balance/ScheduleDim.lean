import MeasureSize
import Density
import Cover
import Mathlib.Topology.MetricSpace.HausdorffDimension

/-! The one-step growth condition for Fourier decay also gives the lower
Hausdorff bound. An independent cap on each mask gives the reverse bound. -/
namespace Crease.Balance
open MeasureTheory Set Filter Topology
open scoped ENNReal NNReal

/-- Absorb the finite initial segment where the lag estimate may fail. -/
private theorem initial_cost (a : ℕ → Level) {d : ℝ}
    (growth : ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) :
    ∃ K : ℝ, 0 < K ∧ ∀ n, ((a (n+1)).P:ℝ)^d ≤ (a n).N * K := by
  obtain ⟨n₀, hg⟩ := eventually_atTop.mp growth
  let cost (n : ℕ) := ((a (n+1)).P:ℝ)^d
  let K := 1 + ∑ n ∈ Finset.range n₀, cost n
  have nn (n : ℕ) : 0 ≤ cost n := Real.rpow_nonneg (Nat.cast_nonneg _) _
  have hk : 1 ≤ K := le_add_of_nonneg_right (Finset.sum_nonneg fun n _ => nn n)
  refine ⟨K, zero_lt_one.trans_le hk, fun n => ?_⟩
  rcases le_or_gt n₀ n with h|h
  · exact (hg n h).trans (le_mul_of_one_le_right (Nat.cast_nonneg _) hk)
  have small : cost n ≤ K :=
    (Finset.single_le_sum (f := cost) (fun i _ => nn i) (Finset.mem_range.mpr h)).trans
      (le_add_of_nonneg_left zero_le_one)
  have hn : 1 ≤ ((a n).N:ℝ) := by exact_mod_cast (a n).nonempty
  exact small.trans (le_mul_of_one_le_left (zero_le_one.trans hk) hn)

/-- Every positive power paid for by the preceding level gives a Hausdorff
dimension lower bound, with no growth condition on consecutive bases. -/
theorem dimension_of_lag {masks : ℕ → Mask} (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    {d : ℝ} (hd : 0 < d)
    (growth : ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) :
    ENNReal.ofReal d ≤ dimH (limitSet a) := by
  have hN : Tendsto (fun n => (a n).N) atTop atTop := by
    apply (tendsto_natCast_atTop_iff (R := ℝ)).mp
    exact tendsto_atTop_mono' _ growth ((tendsto_rpow_atTop hd).comp
      (tendsto_natCast_atTop_atTop.comp ((grid_tendsto step).comp (tendsto_add_atTop_nat 1))))
  obtain ⟨K,hk,count⟩ := initial_cost a growth
  have hf : 3 * ENNReal.ofReal K ≠ ⊤ := by finiteness
  have hc : 0 < 3 * ENNReal.ofReal K :=
    pos_iff_ne_zero.mpr (mul_ne_zero (by norm_num) (ENNReal.ofReal_pos.mpr hk).ne')
  have lower := content_lower (closed_limitSet a).measurableSet (carries_path step)
    hc hf (tower_density a start step hN hd.le hk count)
  let e : ℝ≥0 := ⟨d,hd.le⟩
  exact (ENNReal.coe_nnreal_eq e).symm.le.trans
    (le_dimH_of_hausdorffMeasure_ne_zero (d := e) ((ENNReal.inv_pos.mpr hf).trans_le lower).ne')

/-- At most unit Hausdorff measure at the critical power. The cover at
depth n consists of N_n cells of length 1/P_n. -/
theorem scheduled_cover {D : ℝ} {masks : ℕ → Mask}
    (cap : ∀ n, ((masks n).K:ℝ) ≤ ((masks n).M:ℝ)^D)
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) :
    Measure.hausdorffMeasure D (limitSet a) ≤ 1 := by
  have count (n : ℕ) : ((a n).N:ℝ) ≤ ((a n).P:ℝ)^D := by
    induction n with
    | zero => simp [start,root]
    | succ n ih =>
      obtain ⟨f,hf⟩ := step n
      rw [hf]
      simp only [refineLevel, Nat.cast_mul, Real.mul_rpow (Nat.cast_nonneg _) (Nat.cast_nonneg _)]
      exact mul_le_mul ih (cap n) (Nat.cast_nonneg _) (Real.rpow_nonneg (Nat.cast_nonneg _) _)
  have width : Tendsto (fun n => ENNReal.ofReal (1 / ((a n).P:ℝ))) atTop (𝓝 0) := by
    have lim : Tendsto (fun n => 1 / ((a n).P:ℝ)) atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop (tendsto_natCast_atTop_atTop.comp (grid_tendsto step))
    simpa only [ENNReal.ofReal_zero] using ENNReal.tendsto_ofReal lim
  have cover := Measure.hausdorffMeasure_le_liminf_sum (ι := fun n => Fin (a n).N)
    D (limitSet a) _ width (fun n => piece (a n))
    (Eventually.of_forall fun n i => (piece_diam (a n) i).le)
    (Eventually.of_forall fun n => Set.iInter_subset (fun k => ⋃ i, piece (a k) i) n)
  refine cover.trans ((liminf_le_liminf (Eventually.of_forall fun n => ?_)).trans
    (liminf_const (1:ℝ≥0∞)).le)
  have hp : 0 < ((a n).P:ℝ) := Nat.cast_pos.mpr (a n).positive
  simp only [piece_diam, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  rw [ENNReal.ofReal_rpow_of_pos (by positivity), Real.div_rpow zero_le_one hp.le,
    Real.one_rpow, ← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (Nat.cast_nonneg _),
    ← ENNReal.ofReal_one, ← mul_div_assoc, mul_one]
  exact ENNReal.ofReal_le_ofReal ((div_le_one (Real.rpow_pos_of_pos hp D)).mpr (count n))

/-- The critical dimension is attained on a single tower. The lower
bound does not assert positive Hausdorff measure at the critical power. -/
theorem scheduled_dimension {D : ℝ} (hD : 0 < D) {masks : ℕ → Mask}
    (cap : ∀ n, ((masks n).K:ℝ) ≤ ((masks n).M:ℝ)^D)
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
    (growth : ∀ d : ℝ, 0 < d → d < D →
      ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) :
    dimH (limitSet a) = ENNReal.ofReal D := by
  let e : ℝ≥0 := ⟨D,hD.le⟩
  have upper := (dimH_le_of_hausdorffMeasure_ne_top (d := e) (s := limitSet a)
    ((scheduled_cover cap a start step).trans_lt ENNReal.one_lt_top).ne).trans_eq
      (ENNReal.coe_nnreal_eq e)
  refine le_antisymm upper (le_of_not_gt fun h => ?_)
  obtain ⟨d,lo,hi⟩ := exists_between (ENNReal.toReal_lt_of_lt_ofReal h)
  have hd := ENNReal.toReal_nonneg.trans_lt lo
  have lower := dimension_of_lag a start step hd (growth d hd hi)
  have over := ENNReal.toReal_le_toReal ENNReal.ofReal_ne_top
    (h.trans ENNReal.ofReal_lt_top).ne |>.mpr lower
  rw [ENNReal.toReal_ofReal hd.le] at over
  exact not_le_of_gt lo over

#print axioms scheduled_dimension
end Crease.Balance
