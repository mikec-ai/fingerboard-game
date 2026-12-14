import Mathlib.Analysis.Subadditive
import Mathlib.Analysis.SpecialFunctions.Log.Base
import FrequencyRate
import Lower20
import Sliding20

/-!
A source theorem for actual carried-tip fold programs on the integer strip.
Both bounds use the same minimum on the same prefix, with no oracle or
asymptotic coding premise. All limits are taken along the full sequence.
-/
open Filter MeasureTheory Real
open scoped Topology BigOperators
namespace Crease.Entropy

theorem block_entropy_limit (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) :
    Tendsto (fun k : ℕ => blockH μ k / (k:ℝ)) atTop (𝓝 (rate μ)) := by
  have sub : Subadditive (blockH μ) := blockH_add_le hμ
  apply tendsto_order.2
  constructor
  · intro a ha
    filter_upwards [eventually_ge_atTop 1] with n hn
    cases n with
    | zero => omega
    | succ m =>
      simpa only [Nat.cast_succ] using ha.trans_le (rate_le_blockH μ m)
  · intro b hb
    unfold rate at hb
    obtain ⟨j,hj⟩ := exists_lt_of_ciInf_lt hb
    apply sub.eventually_div_lt_of_div_lt (Nat.succ_ne_zero j)
    simpa only [Nat.cast_succ] using hj

private theorem inflate_limit (a : ℝ) :
    Tendsto (fun e : ℕ => (1+5/(e:ℝ))*(1+1/(e:ℝ))*a) atTop (𝓝 a) := by
  have lim := ((tendsto_const_nhds (x:=(1:ℝ))).add
    (tendsto_const_div_atTop_nhds_zero_nat 5)).mul
      ((tendsto_const_nhds (x:=(1:ℝ))).add (tendsto_const_div_atTop_nhds_zero_nat 1))
  simpa using lim.mul_const a

theorem almost_upper (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {b : ℝ} (above : rate μ < b) :
    ∀ᵐ x ∂μ, ∀ᶠ n in atTop, normalized n x < b := by
  let δ := (b - rate μ)/2
  have pos : 0 < δ := by unfold δ; linarith
  obtain ⟨K,hK⟩ := eventually_atTop.1
    ((tendsto_const_div_atTop_nhds_zero_nat (6*log 2)).eventually_lt_const pos)
  obtain ⟨k,hk,kpos,close⟩ := ((eventually_ge_atTop K).and
    ((eventually_gt_atTop 0).and ((block_entropy_limit μ hμ).eventually_lt_const
      (lt_add_of_pos_right _ pos)))).exists
  obtain ⟨ℓ,_,kraft,code⟩ := good_lengths μ k
  let avg := ∑ w, prob μ k w * (ℓ w : ℝ)
  let coeff := (avg + 4)*log 2 / (k:ℝ)
  have coeff_lt : coeff < b := by
    have bound : coeff ≤ blockH μ k / k + 6 * log 2 / k := by
      rw [← add_div]
      apply div_le_div_of_nonneg_right _ (by positivity)
      change (avg + 4)*log 2 ≤ _
      change avg * log 2 ≤ _ at code
      linarith
    have slack : 6*log 2/(k:ℝ) < δ := hK k hk
    unfold δ at close slack
    linarith
  obtain ⟨e,he,lt⟩ := ((eventually_ge_atTop (2:ℕ)).and
    ((inflate_limit coeff).eventually_lt_const coeff_lt)).exists
  filter_upwards [length_average hμ ℓ] with x lim
  have pay := sliding_real kpos he ℓ kraft
  have tend := (((lim.add_const 4).mul_const (log 2)).div_const (k:ℝ)).const_mul
    ((1+5/(e:ℝ))*(1+1/(e:ℝ)))
  filter_upwards [pay,tend.eventually_lt_const lt] with n hn hb
  exact (hn x).trans_lt hb

/-- The rate in nats per crease. Taking a countable family of error
tolerances allows the two one-sided bounds to hold on a common conull set. -/
theorem entropy_rate (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ => normalized n x) atTop (𝓝 (rate μ)) := by
  let d := fun i : ℕ => (1:ℝ)/((i:ℝ)+1)
  have dp (i : ℕ) : 0 < d i := by unfold d; positivity
  have dz : Tendsto d atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  have lo := ae_all_iff.mpr fun i : ℕ =>
    almost_lower μ hμ (sub_lt_self (rate μ) (dp i))
  have hi := ae_all_iff.mpr fun i : ℕ =>
    almost_upper μ hμ (lt_add_of_pos_right (rate μ) (dp i))
  filter_upwards [lo,hi] with x lower upper
  refine tendsto_order.2 ⟨?_,?_⟩
  · intro a ha
    obtain ⟨i,small⟩ := (dz.eventually_lt_const (sub_pos.mpr ha)).exists
    exact (lower i).mono fun _ h => lt_trans (by linarith) h
  · intro b hb
    obtain ⟨i,small⟩ := (dz.eventually_lt_const (sub_pos.mpr hb)).exists
    exact (upper i).mono fun _ h => lt_trans h (by linarith)

/-- The same result in bits, with the base-two logarithm explicit. -/
theorem entropy_rate_bits (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ =>
      (turns n (pref n x) : ℝ) * Real.logb 2 n / (n:ℝ))
      atTop (𝓝 (rate μ / Real.log 2)) := by
  filter_upwards [entropy_rate μ hμ] with x h
  refine (h.div_const (Real.log 2)).congr' (Eventually.of_forall ?_)
  intro n
  simp only [normalized,Real.logb,div_eq_mul_inv]
  ring

#print axioms entropy_rate
#print axioms entropy_rate_bits
end Crease.Entropy
