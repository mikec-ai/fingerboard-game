import SourceAssemblyConcat
import SourceLanePrice

/-!
Lane-wise reuse prices. The joined object is a single string without
separators. Its gate count is minimized over all join executions, so a
competitor may share gates across lanes or produce intermediate parts
crossing any number of lane boundaries.
-/
namespace Crease.Entropy.Breadth
open Law.Join (Prints)
open MeasureTheory Filter Real Finset
open scoped Topology
noncomputable section
variable {d : ℕ} {c : ℝ}

theorem assembly_global_cap (hd : 1 ≤ d) (hc : 0 < c) :
    ∀ᶠ n : ℕ in atTop, 1 ≤ assemblyCap c (d*n) ∧
      (assemblyCap c (d*n):ℝ)*(log 2/c) ≤ log ((d:ℝ)*n) := by
  have pos := log_pos (by norm_num : (1:ℝ)<2)
  have large : Tendsto (fun n : ℕ => d*n) atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_mul_of_pos_left n hd) tendsto_id
  filter_upwards [large.eventually (cap_slack (half_pos hc) (half_lt_self hc))] with n h
  refine ⟨h.1,(mul_le_mul_of_nonneg_right h.2.2 (by positivity)).trans ?_⟩
  rw [Real.logb,Nat.cast_mul]
  apply le_of_eq
  field_simp

private theorem lanes_nats (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) :
    ∀ᵐ x ∂Measure.pi μ, Tendsto (fun n : ℕ =>
      (assemblyMin (assemblyCap c (d*n)) (assembled (fun i => pref n (x i))):ℝ) *
        log ((d:ℝ)*n) / n) atTop
      (𝓝 (∑ i, max (rate (μ i)) ((log 2/c)*density (μ i)))) := by
  have pos := log_pos (by norm_num : (1:ℝ)<2)
  have low := assembly_lanes_information μ hμ hd (fun n => assemblyCap c (d*n))
    (div_pos pos hc) (assembly_global_cap hd hc)
  filter_upwards [low,assembly_lanes_upper μ hμ hd hc] with x lower upper
  refine tendsto_order.2 ⟨?_,?_⟩
  · intro a ha
    filter_upwards [lower a ha,eventually_ge_atTop 1] with n small hn
    rw [lt_div_iff₀ (by positivity : (0:ℝ)<n)]
    apply small
    apply assemblyMin_prints
    exact List.ne_nil_of_length_pos (by rw [Lane.length]; exact Nat.mul_pos hd hn)
  · intro b hb
    filter_upwards [upper b hb,eventually_ge_atTop 1] with n large hn
    obtain ⟨g,ok,cheap⟩ := large
    have le : assemblyMin (assemblyCap c (d*n)) (assembled (fun i => pref n (x i))) ≤ g :=
      Nat.sInf_le ok
    rw [div_lt_iff₀ (by positivity : (0:ℝ)<n)]
    exact lt_of_le_of_lt (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr le)
      (log_nonneg (one_le_mul_of_one_le_of_one_le (by exact_mod_cast hd) (by exact_mod_cast hn)))) cheap

/-- Full exact-output assembly limit for finitely many independent lanes
of equal length, each one stationary ergodic. Entropy rates are in nats,
so division by log 2 converts them to bits. -/
theorem assembly_lanes_limit (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) :
    ∀ᵐ x ∂Measure.pi μ, Tendsto (fun n : ℕ =>
      (assemblyMin (assemblyCap c (d*n)) (assembled (fun i => pref n (x i))):ℝ) *
        logb 2 (↑(d*n)) / (↑(d*n):ℝ)) atTop
      (𝓝 ((∑ i, max (rate (μ i)/log 2) (density (μ i)/c)) / d)) := by
  have pos := log_pos (by norm_num : (1:ℝ)<2)
  have rescale : (∑ i, max (rate (μ i)/log 2) (density (μ i)/c)) =
      (∑ i, max (rate (μ i)) ((log 2/c)*density (μ i))) / log 2 := by
    rw [eq_div_iff pos.ne',sum_mul]
    refine sum_congr rfl fun i _ => ?_
    rw [max_mul_of_nonneg _ _ pos.le,div_mul_cancel₀ _ pos.ne']
    ring_nf
  rw [rescale]
  filter_upwards [lanes_nats μ hμ hd hc] with x h
  apply ((h.div_const (log 2)).div_const (d:ℝ)).congr
  intro n
  simp only [Real.logb,Nat.cast_mul,div_eq_mul_inv,mul_inv_rev]
  ring

#print axioms assembly_lanes_limit
end
end Crease.Entropy.Breadth
