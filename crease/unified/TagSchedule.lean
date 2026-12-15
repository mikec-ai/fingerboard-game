import TagRate

/-! A direct choice of stages handles arbitrarily sparse good alphabets.
At step j use the last k ≤ j with log M k ≤ j, falling back to 0 if none fit.
Every fixed k fits eventually, and the resulting loss is subpower.
-/
namespace Crease.Transfer
open Filter Topology Finset

/-- The next log width is negligible compared with the sum of all prior log
widths. A diverging sequence of bases is enough. -/
theorem slow_schedule {M : ℕ → ℕ} (hm : ∀ j, 0 < M j) (large : Tendsto M atTop atTop) :
    ∃ f : ℕ → ℕ, Monotone f ∧ Tendsto f atTop atTop ∧
      Tendsto (fun n => Real.log (M (f n)) /
        Real.log (∏ i ∈ range n, M (f i) : ℕ)) atTop (𝓝 0) := by
  let p (j k : ℕ) := Real.log (M k) ≤ (j:ℝ)
  let f (j : ℕ) := Nat.findGreatest (p j) j
  have fits (k : ℕ) : ∀ᶠ j in atTop, p j k :=
    tendsto_natCast_atTop_atTop.eventually (eventually_ge_atTop (Real.log (M k)))
  have tends : Tendsto f atTop atTop := by
    apply tendsto_atTop.mpr
    intro k
    filter_upwards [eventually_ge_atTop k, fits k] with j hj ok
    exact Nat.le_findGreatest hj ok
  have index : Monotone f := by
    intro i j le
    exact Nat.findGreatest_mono (P := p i) (Q := p j)
      (fun _ h => h.trans (Nat.cast_le.mpr le)) le
  have width (n) : 0 ≤ Real.log (∏ i ∈ range n, M (f i) : ℕ) :=
    Real.log_nonneg (Nat.one_le_cast.mpr (prod_pos fun i _ => hm (f i)))
  refine ⟨f,index,tends,squeeze_zero' ?_ ?_
    (stage_cost (M := M ∘ f) (fun n => hm (f n)) (large.comp tends))⟩
  · filter_upwards with n
    exact div_nonneg (Real.log_nonneg (Nat.one_le_cast.mpr (hm _))) (width n)
  · filter_upwards [fits 0] with n hn
    have bound : p n (f n) := Nat.findGreatest_spec (Nat.zero_le n) hn
    exact div_le_div_of_nonneg_right bound (width n)

/-- A single schedule supplies all three rates used for the normalized
moment bound and covering dimension. -/
theorem one_bit_schedule {K N : ℕ → ℕ} {C : ℕ} {D : ℝ}
    (hk : ∀ j, 2 ≤ K j) (hn : ∀ j, 0 < N j) (large : Tendsto N atTop atTop)
    (hc : 0 < C)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (N j)) atTop (𝓝 D)) :
    ∃ f : ℕ → ℕ, Monotone f ∧ Tendsto f atTop atTop ∧
      Tendsto (fun n => Real.log (∏ i ∈ range n, K (f i) / 2 : ℕ) /
        Real.log (∏ i ∈ range n, C * N (f i) : ℕ)) atTop (𝓝 D) ∧
      Tendsto (fun n : ℕ => (n:ℝ) / Real.log (∏ i ∈ range n, C * N (f i) : ℕ)) atTop (𝓝 0) ∧
      Tendsto (fun n => Real.log (C * N (f n) : ℕ) /
        Real.log (∏ i ∈ range n, C * N (f i) : ℕ)) atTop (𝓝 0) := by
  have grow : Tendsto (fun j => C * N j) atTop atTop :=
    tendsto_atTop_mono (fun j => Nat.le_mul_of_pos_left (N j) hc) large
  obtain ⟨f,hf,tends,lag⟩ := slow_schedule (fun j => Nat.mul_pos hc (hn j)) grow
  exact ⟨f,hf,tends,one_bit_product_rate (K := K ∘ f)
    (fun i => hk (f i)) (fun i => hn (f i)) (large.comp tends) hc (rate.comp tends),
    stage_cost (fun i => Nat.mul_pos hc (hn (f i))) (grow.comp tends),lag⟩

#print axioms one_bit_schedule
end Crease.Transfer
