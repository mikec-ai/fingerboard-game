import TagRate
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! Align a row of the translation table with a requested frequency.
Rows count from zero. The row at n translates by 1/Q(n+1), while its
random entries concern the n earlier coordinates and their P(n) prefixes. -/
namespace Crease.Transfer
open Filter Topology Finset

/-- Bracket α log R by two consecutive log widths. The one-level delay
in the path count is harmless when adjacent log widths have ratio one. -/
theorem select_row {x : ℕ → ℝ} (mono : Monotone x) (grow : Tendsto x atTop atTop)
    (slow : Tendsto (fun n => x (n+1) / x n) atTop (𝓝 1))
    {α : ℝ} (ha : 0 < α) :
    ∃ j : ℝ → ℕ, Tendsto j atTop atTop ∧
      (∀ᶠ R in atTop, x (j R + 1) ≤ α * Real.log R ∧ α * Real.log R < x (j R + 2)) ∧
      Tendsto (fun R => x (j R) / Real.log R) atTop (𝓝 α) := by
  have exists_after (R : ℝ) : ∃ n, α * Real.log R < x (n+2) :=
    ((grow.comp (tendsto_add_atTop_nat 2)).eventually (eventually_gt_atTop _)).exists
  let j (R : ℝ) := Nat.find (exists_after R)
  have upper (R) : α * Real.log R < x (j R + 2) := Nat.find_spec (exists_after R)
  have far := Real.tendsto_log_atTop.const_mul_atTop ha
  have steps : Tendsto j atTop atTop := by
    refine tendsto_atTop.mpr fun k => ?_
    filter_upwards [far.eventually (eventually_ge_atTop (x (k+2)))] with R h
    by_contra! lt
    exact (not_lt_of_ge (mono (Nat.add_le_add_right lt.le 2))) (h.trans_lt (upper R))
  have bracket : ∀ᶠ R in atTop,
      x (j R + 1) ≤ α * Real.log R ∧ α * Real.log R < x (j R + 2) := by
    filter_upwards [steps.eventually (eventually_gt_atTop 0)] with R h
    refine ⟨?_, upper R⟩
    have first := Nat.find_min (exists_after R) (m := j R - 1)
      (show j R - 1 < j R by omega)
    rw [show j R - 1 + 2 = j R + 1 by omega] at first
    exact le_of_not_gt first
  have positive := grow.eventually (eventually_gt_atTop 0)
  have two : Tendsto (fun n => x (n+2) / x n) atTop (𝓝 1) := by
    have jump := (slow.comp (tendsto_add_atTop_nat 1)).mul slow
    rw [one_mul] at jump
    apply jump.congr'
    filter_upwards [(tendsto_add_atTop_nat 1).eventually positive] with n hn
    exact div_mul_div_cancel₀ hn.ne'
  have low := ((two.comp steps).inv₀ one_ne_zero).mul_const α
  rw [inv_one,one_mul] at low
  refine ⟨j, steps, bracket, tendsto_of_tendsto_of_tendsto_of_le_of_le' low
    tendsto_const_nhds ?_ ?_⟩
  · filter_upwards [steps.eventually positive, Real.tendsto_log_atTop.eventually
      (eventually_gt_atTop 0)] with R pos logR
    have hp : 0 < x (j R + 2) := pos.trans_le (mono (by omega))
    simp only [Function.comp_apply, inv_div]
    calc
      _ ≤ x (j R) / x (j R + 2) * (x (j R + 2) / Real.log R) :=
        mul_le_mul_of_nonneg_left ((le_div_iff₀ logR).mpr (upper R).le) (div_nonneg pos.le hp.le)
      _ = _ := div_mul_div_cancel₀ hp.ne'
  · filter_upwards [bracket, Real.tendsto_log_atTop.eventually (eventually_gt_atTop 0)]
      with R h logR
    exact (div_le_iff₀ logR).mpr ((mono (Nat.le_succ _)).trans h.1)


private theorem rescale {x y : ℕ → ℝ} {j : ℝ → ℕ} {D α : ℝ}
    (grow : Tendsto x atTop atTop) (steps : Tendsto j atTop atTop)
    (grid : Tendsto (fun R => x (j R) / Real.log R) atTop (𝓝 α))
    (rate : Tendsto (fun n => y n / x n) atTop (𝓝 D)) :
    Tendsto (fun R => y (j R) / Real.log R) atTop (𝓝 (D * α)) := by
  apply ((rate.comp steps).mul grid).congr'
  filter_upwards [(grow.comp steps).eventually (eventually_gt_atTop 0)] with R pos
  exact div_mul_div_cancel₀ pos.ne'

/-- Select the same row for the alphabet count, the number of past indices,
and both adjacent frequency thresholds. P n counts prefixes of length n. -/
theorem frequency_schedule {M P : ℕ → ℕ} {D α : ℝ} (ha : 0 < α)
    (hm : ∀ n, 0 < M n) (large : Tendsto M atTop atTop)
    (rate : Tendsto (fun n => Real.log (P n) / Real.log (∏ i ∈ range n, M i : ℕ))
      atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (M n) / Real.log (∏ i ∈ range n, M i : ℕ))
      atTop (𝓝 0)) :
    ∃ j : ℝ → ℕ, Tendsto j atTop atTop ∧
      (∀ᶠ R in atTop, Real.log (∏ i ∈ range (j R + 1), M i : ℕ) ≤ α * Real.log R ∧
         α * Real.log R < Real.log (∏ i ∈ range (j R + 2), M i : ℕ)) ∧
      Tendsto (fun R => Real.log (∏ i ∈ range (j R), M i : ℕ) / Real.log R) atTop (𝓝 α) ∧
      Tendsto (fun R => Real.log (P (j R)) / Real.log R) atTop (𝓝 (D * α)) ∧
      Tendsto (fun R => (j R : ℝ) / Real.log R) atTop (𝓝 0) := by
  let x (n : ℕ) := Real.log (∏ i ∈ range n, M i : ℕ)
  have next_width (n) : x (n+1) = x n + Real.log (M n) := by
    simp only [x, log_product M hm, sum_range_succ]
  have mono : Monotone x := by
    apply monotone_nat_of_le_succ
    intro n
    rw [next_width]
    exact le_add_of_nonneg_right (Real.log_nonneg (Nat.one_le_cast.mpr (hm n)))
  have grow : Tendsto x atTop atTop := by
    have width : Tendsto (fun n => Real.log (M n)) atTop atTop :=
      Real.tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop.comp large)
    simpa only [x, log_product M hm] using accumulated_diverges width
  have slow : Tendsto (fun n => x (n+1) / x n) atTop (𝓝 1) := by
    have temp := lag.const_add 1
    rw [add_zero] at temp
    apply temp.congr'
    filter_upwards [grow.eventually (eventually_gt_atTop 0)] with n hp
    rw [next_width, add_div, div_self hp.ne']
  obtain ⟨j,steps,bracket,grid⟩ := select_row mono grow slow ha
  have count := rescale (y := Nat.cast) grow steps grid (stage_cost hm large)
  rw [zero_mul] at count
  exact ⟨j,steps,bracket,grid,rescale (y := fun n => Real.log (P n)) grow steps grid rate,count⟩

/-- Bound the normalized contribution of matched indices at every strictly
subcritical power. Substitute b = m! for the permutation estimate. -/
theorem matched_power {P : ℕ → ℕ} {j : ℝ → ℕ} {d β b : ℝ} {m : ℕ}
    (hb : 0 < b) (hp : ∀ n, 0 < P n)
    (rate : Tendsto (fun R => Real.log (P (j R)) / Real.log R) atTop (𝓝 d))
    (overhead : Tendsto (fun R => (j R : ℝ) / Real.log R) atTop (𝓝 0))
    (target : β < (m:ℝ) * d) :
    ∀ᶠ R in atTop, b ^ j R / (P (j R) : ℝ)^m ≤ R ^ (-β) := by
  have pay := (overhead.mul_const (Real.log b)).sub (rate.const_mul (m:ℝ))
  rw [zero_mul, zero_sub] at pay
  filter_upwards [pay.eventually (gt_mem_nhds (neg_lt_neg target)),
    eventually_gt_atTop 0, Real.tendsto_log_atTop.eventually (eventually_gt_atTop 0)]
    with R small pos logR
  have hP := pow_pos (Nat.cast_pos.mpr (hp (j R)) : 0 < (P (j R):ℝ)) m
  rw [← Real.log_le_log_iff (div_pos (pow_pos hb _) hP) (Real.rpow_pos_of_pos pos _),
    Real.log_div (pow_pos hb _).ne' hP.ne', Real.log_pow, Real.log_pow, Real.log_rpow pos]
  rw [div_mul_eq_mul_div, ← mul_div_assoc, ← sub_div] at small
  exact ((div_lt_iff₀ logR).mp small).le

#print axioms frequency_schedule
#print axioms matched_power
end Crease.Transfer
