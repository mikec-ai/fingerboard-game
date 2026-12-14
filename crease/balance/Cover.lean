import Carrier
import Example
import Mathlib.MeasureTheory.Measure.Hausdorff

/-! Critical Hausdorff covers from all occupied cells at a common depth. -/
namespace Crease.Balance
open Filter Topology MeasureTheory
open scoped ENNReal

theorem piece_diam (a : Level) (i : Fin a.N) :
    EMetric.diam (piece a i) = ENNReal.ofReal (1 / (a.P : ℝ)) := by
  rw [piece, Real.ediam_Icc, add_sub_cancel_left]

variable (m : Mask) (a : ℕ → Level) (start : a 0 = root)
  (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f)
include start step

theorem fixed_cover_cost (n : ℕ) :
    ∑ i, EMetric.diam (piece (a n) i) ^ (Real.log m.K / Real.log m.M) = 1 := by
  have hp : 0 < ((a n).P:ℝ) := Nat.cast_pos.mpr (a n).positive
  have hn : 0 < ((a n).N:ℝ) := Nat.cast_pos.mpr (a n).nonempty
  simp only [piece_diam, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul]
  rw [ENNReal.ofReal_rpow_of_pos (by positivity), Real.div_rpow zero_le_one hp.le,
    Real.one_rpow, fixed_power m a start step, ← ENNReal.ofReal_natCast,
    ← ENNReal.ofReal_mul hn.le, mul_div_cancel₀ _ hn.ne', ENNReal.ofReal_one]

omit start in
theorem grid_width :
    Tendsto (fun n => ENNReal.ofReal (1 / ((a n).P : ℝ))) atTop (𝓝 0) := by
  have h := ENNReal.tendsto_inv_nat_nhds_zero.comp
    (grid_tendsto (masks := fun _ => m) step)
  refine h.congr' (Eventually.of_forall fun n => ?_)
  dsimp only [Function.comp_apply]
  rw [ENNReal.ofReal_div_of_pos (Nat.cast_pos.mpr (a n).positive),
    ENNReal.ofReal_natCast, ENNReal.ofReal_one, one_div]

theorem fixed_cover :
    Measure.hausdorffMeasure (Real.log m.K / Real.log m.M) (limitSet a) ≤ 1 := by
  have cover := Measure.hausdorffMeasure_le_liminf_sum (ι := fun n => Fin (a n).N)
    (Real.log m.K / Real.log m.M) (limitSet a) _ (grid_width m a step)
    (fun n => piece (a n))
    (Eventually.of_forall fun n i => (piece_diam (a n) i).le)
    (Eventually.of_forall fun n => Set.iInter_subset (fun k => ⋃ i, piece (a k) i) n)
  simpa only [fixed_cover_cost m a start step, liminf_const] using cover

omit step in
theorem four_cover (h : ∀ n, ∃ f, a (n+1) = refineLevel (a n) fourMask f) :
    Measure.hausdorffMeasure (1/2) (limitSet a) ≤ 1 := by
  rw [← four_ratio]
  exact fixed_cover fourMask a start h

omit step in
theorem six_cover (h : ∀ n, ∃ f, a (n+1) = refineLevel (a n) sixMask f) :
    Measure.hausdorffMeasure (Real.log 2 / Real.log 6) (limitSet a) ≤ 1 := by
  simpa [sixMask] using fixed_cover sixMask a start h

#print axioms four_cover
#print axioms six_cover
end Crease.Balance
