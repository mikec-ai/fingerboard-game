import SourceCyclicFrequency

/-!
The lossy converse for any machine supplying the empirical price bound.
First send the lane length to infinity at fixed width. This uses the
actual Hamming loss and compactness of the joint tables. Only then take
the width to infinity, removing the input entropy correction.
-/
namespace Crease.Entropy.Breadth
open Crease.Law
open Filter MeasureTheory Real Finset Topology
noncomputable section
variable {n k d : ℕ}

private def billed (pool : Bool) (i b : Fin d → ℝ) :=
  if pool then max (∑ j, i j) (∑ j, b j) else ∑ j, max (i j) (b j)

private lemma expand_bill (pool : Bool) (hd : 1 ≤ d) (i b : Fin d → ℝ) :
    d * Pool.objective pool i b = billed pool i b := by
  have p : (d:ℝ) ≠ 0 := by positivity
  cases pool <;> simp only [Pool.objective,billed,Bool.false_eq_true,↓reduceIte,
    Pool.poolCost,Pool.localCost,Pool.avg,mul_max_of_nonneg _ _ (Nat.cast_nonneg d),
    mul_div_cancel₀ _ p]

private lemma adjust_bill (pool : Bool) (μ : Fin d → Measure Ω) (hd : 1 ≤ d)
    (c : ℝ) (t : Tables (Fin d) k n) :
    d * log 2 * Pool.adjusted pool (informationRate μ) c (fun i => (t i).joint) =
      billed pool (fun i => rate (μ i) - residual (t i).joint)
        (fun i => tableLoad c (t i)) := by
  rw [mul_assoc,Pool.adjusted,Pool.scale _ _ _ _ Pool.log_two_pos.le,expand_bill pool hd]
  congr 1
  · funext i
    simp only [informationRate,residual,Pool.bits,Pool.hRate,mul_add,mul_sub,
      mul_div_cancel₀ _ Pool.log_two_pos.ne']
    ring
  · funext i
    exact mul_comm _ _

private lemma measured_loss (hk : 0 < k) (e : k ≤ n) (hd : 1 ≤ d)
    {D : ℝ} {x : Fin d → Ω} {y : Fin d → Word n}
    (ok : (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n) :
    Pool.loss (fun i => (observed hk e x y i).joint) ≤ D := by
  have hp : (0:ℝ) < n := Nat.cast_pos.mpr (hk.trans_le e)
  have hq : (0:ℝ) < d := by positivity
  rw [Pool.loss, Pool.avg,div_le_iff₀ hq]
  simp_rw [fun i => (observed_charges hk e x y i 1).1]
  rw [← sum_div,div_le_iff₀ hp]
  exact ok

private lemma correction_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) :
    Tendsto (fun k => Pool.avg fun i =>
      |Pool.hRate (streams μ k) i - informationRate μ i|) atTop (𝓝 0) := by
  have h (i : Fin d) : Tendsto (fun k =>
      |Pool.hRate (streams μ k) i - informationRate μ i|) atTop (𝓝 0) := by
    simpa using ((information_limit μ hμ i).sub_const (informationRate μ i)).abs
  have r := Pool.average_limit (f := fun k i => |Pool.hRate (streams μ k) i - informationRate μ i|)
    (a := fun _ => 0) h
  simpa [Pool.avg] using r

private theorem lossy_converse (pool : Bool)
    (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) {c H D : ℝ}
    (hD : 0 ≤ D) (Y : (n : ℕ) → (Fin d → Word n) → Prop)
    (hc : ∀ {k : ℕ} (hk : 0 < k), ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ →
      ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n, Y n y →
      billed pool (fun i => rate (μ i) - residual (observed hk e x y i).joint)
        (fun i => tableLoad c (observed hk e x y i)) ≤ H + δ) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ y : Fin d → Word n, Y n y →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n →
      d * log 2 * Pool.best (fun t => Pool.price pool (streams μ (t+1)) c D) ≤ H := by
  have events := ae_all_iff.mpr fun k : ℕ =>
    (hc (Nat.succ_pos k)).and (profile_close μ hμ (Nat.succ_pos k))
  filter_upwards [events] with x all
  let hit (n : ℕ) := ∃ y, Y n y ∧ (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n
  by_cases freq : ∃ᶠ n in atTop, hit n
  · have pos : 0 < (d:ℝ) * log 2 := mul_pos (by positivity) Pool.log_two_pos
    let a := H / ((d:ℝ) * log 2)
    have bound (k : ℕ) (hk : 0 < k) :
        Pool.price pool (streams μ k) c D ≤ a +
          Pool.avg (fun i => |Pool.hRate (streams μ k) i - informationRate μ i|) := by
      apply Pool.compact_price
      intro δ pd
      obtain ⟨j,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hk)
      have entry := all j
      obtain ⟨cost,close⟩ := entry
      obtain ⟨n,⟨y,hy,err⟩,e,cap,near⟩ := (freq.and_eventually
        ((eventually_ge_atTop (j+1)).and ((cost _ (mul_pos pos pd)).and (close δ pd)))).exists
      let t := observed hk e x y
      refine ⟨fun i => (t i).law, fun i => (t i).joint, near e y, measured_loss hk e hd err, ?_⟩
      apply le_of_mul_le_mul_left _ pos
      rw [adjust_bill pool μ hd c t,mul_add,show (d:ℝ) * log 2 * a = H from mul_div_cancel₀ _ pos.ne']
      exact cap e y hy
    have r := le_of_tendsto_of_tendsto
      (Pool.full_limit _ (streams_stationary μ hμ) pool c hD)
      ((correction_limit μ hμ).const_add a)
      ((eventually_gt_atTop 0).mono bound)
    rw [add_zero] at r
    exact Eventually.of_forall fun _ _ _ _ => (le_div_iff₀' pos).mp r
  filter_upwards [not_frequently.mp freq] with n miss y hy err
  exact (miss ⟨y,hy,err⟩).elim

theorem lossy_lower (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) {c H D : ℝ}
    (hD : 0 ≤ D) (Y : (n : ℕ) → (Fin d → Word n) → Prop)
    (hc : ∀ {k : ℕ} (hk : 0 < k), ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ →
      ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n, Y n y →
      ∑ i, max (rate (μ i) - residual (observed hk e x y i).joint)
        (tableLoad c (observed hk e x y i)) ≤ H + δ) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ y : Fin d → Word n, Y n y →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n →
      d * log 2 * Pool.rateA (fun t => streams μ (t+1)) c D ≤ H :=
  lossy_converse false μ hμ hd hD Y hc

theorem lossy_pooled_lower (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) {c H D : ℝ}
    (hD : 0 ≤ D) (Y : (n : ℕ) → (Fin d → Word n) → Prop)
    (hc : ∀ {k : ℕ} (hk : 0 < k), ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ →
      ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n, Y n y →
      max (∑ i, (rate (μ i) - residual (observed hk e x y i).joint))
        (∑ i, tableLoad c (observed hk e x y i)) ≤ H + δ) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ y : Fin d → Word n, Y n y →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n →
      d * log 2 * Pool.rateC (fun t => streams μ (t+1)) c D ≤ H :=
  lossy_converse true μ hμ hd hD Y hc

#print axioms lossy_lower
#print axioms lossy_pooled_lower

end
end Crease.Entropy.Breadth
