import Uniform
import Carrier

/-! A fine cell containing x has an entire address fiber mapped into
any prescribed open ball around x, even when x lies on a shared boundary. -/
namespace Crease.Balance
open MeasureTheory Set Filter
noncomputable section

theorem full_support {a : ℕ → Level} {g : ℝ → ℝ} (mg : Measurable g)
    (size : Tendsto (fun n => (a n).P) atTop atTop)
    (inside : ∀ n y, y ∈ Ico (0:ℝ) 1 → g y ∈ piece (a n) (slot (a n).N (a n).nonempty y))
    {x : ℝ} (hx : x ∈ limitSet a) {r : ℝ} (hr : 0 < r) :
    0 < (Measure.map g (volume.restrict (Ico (0:ℝ) 1))) (Metric.ball x r) := by
  obtain ⟨m, hm⟩ := exists_nat_gt (1 / r)
  obtain ⟨n, hn⟩ := (size.eventually (eventually_ge_atTop m)).exists
  have hp : 0 < ((a n).P:ℝ) := Nat.cast_pos.mpr (a n).positive
  have long : 1 / r < ((a n).P:ℝ) := hm.trans_le (by exact_mod_cast hn)
  have short : 1 / ((a n).P:ℝ) < r := by
    rw [div_lt_iff₀ hp, mul_comm]
    exact (div_lt_iff₀ hr).mp long
  obtain ⟨i, hi⟩ := mem_iUnion.mp (mem_iInter.mp hx n)
  let source := Ico (0:ℝ) 1 ∩ (slot (a n).N (a n).nonempty ⁻¹' {i})
  have mass : 0 < volume.real source := by
    unfold source
    rw [slot_volume]
    exact one_div_pos.mpr (Nat.cast_pos.mpr (a n).nonempty)
  rw [Measure.map_apply mg measurableSet_ball, Measure.restrict_apply (mg measurableSet_ball)]
  refine lt_of_lt_of_le (ENNReal.toReal_pos_iff.mp mass).1 (measure_mono ?_)
  rintro y ⟨hy, hf⟩
  have loc := inside n y hy
  change slot (a n).N (a n).nonempty y = i at hf
  rw [hf] at loc
  refine ⟨?_,hy⟩
  rw [mem_preimage, Metric.mem_ball, Real.dist_eq, abs_lt]
  rw [piece, mem_Icc] at hi loc
  constructor <;> linarith

#print axioms full_support
end
end Crease.Balance
