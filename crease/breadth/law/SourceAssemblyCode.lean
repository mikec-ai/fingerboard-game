import JoinCompiler
import Architecture
import Rate20

/-!
A common source code for weight-constrained devices.

The original code lengths already have a sharp mean. The dictionary
converse gives an eventual almost sure lower bound on their normalized
cost. The EXTRA cost of rounding up to meet the weight requirement is
uniformly bounded after normalization. This permits direct averaging,
without needing a pointwise upper theorem for information density.
-/
namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
open scoped Topology
open Crease.Law.Join (wt)
noncomputable section

def density (μ : Measure Ω) : ℝ := ∫ x, (if x 0 then (1:ℝ) else 0) ∂μ

theorem wt_sum {n : ℕ} (w : Word n) :
    wt (List.ofFn w) = ∑ i : Fin n, if w i then 1 else 0 := by
  induction n with
  | zero => simp [wt]
  | succ n ih =>
    rw [List.ofFn_succ,Fin.sum_univ_succ,← ih (fun i => w i.succ)]
    simp [wt,List.count_cons,Nat.add_comm]

theorem wt_le {n : ℕ} (w : Word n) : wt (List.ofFn w) ≤ n := by
  simpa using (List.count_le_length (a:=true) (l:=List.ofFn w))

theorem density_limit (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n => (wt (List.ofFn (pref n x)) : ℝ) / n)
      atTop (𝓝 (density μ)) := by
  let f (x : Ω) := if x 0 then (1:ℝ) else 0
  obtain ⟨hm,hi,_⟩ := block_observable μ (fun w : Word 1 => if w 0 then (1:ℝ) else 0)
  have a := time_average (f:=f) hμ hm hi
  filter_upwards [a] with x h
  have eq : (fun n => (wt (List.ofFn (pref n x)) : ℝ) / n) =
      (fun n => (∑ i ∈ Finset.range n, f (shift^[i] x)) / (n:ℝ)) := by
    funext n
    rw [wt_sum, Nat.cast_sum, ← Fin.sum_univ_eq_sum_range]
    simp [f,pref,orbit_index]
  rw [eq]
  exact h

private theorem low_bits (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (ℓ : (k : ℕ) → Word k → ℕ)
    (kraft : ∀ k, (∑ w, (2:ℝ)⁻¹ ^ ℓ k w) ≤ 1)
    {a : ℝ} (ha : a < rate μ / log 2) :
    ∀ᵐ x ∂μ, ∀ᶠ k : ℕ in atTop, a * k < ℓ k (pref k x) := by
  classical
  have pos : 0 < log 2 := log_pos (by norm_num)
  by_cases neg : a < 0
  · exact Eventually.of_forall fun x =>
      (eventually_gt_atTop (0:ℕ)).mono fun k hk =>
      (mul_neg_of_neg_of_pos neg (Nat.cast_pos.mpr hk)).trans_le (by positivity)
  let D (k : ℕ) := univ.filter (fun w : Word k => (ℓ k w : ℝ) ≤ a * k)
  have card (k : ℕ) : ((D k).card : ℝ) ≤ exp (a * log 2 * k) := by
    have small : ∀ w ∈ D k, exp (-(a * log 2 * k)) ≤ (2:ℝ)⁻¹ ^ ℓ k w := by
      intro w hw
      have h := mul_le_mul_of_nonneg_right (mem_filter.mp hw).2 pos.le
      rw [← exp_log (show (0:ℝ) < 2 by norm_num)] -- replace the base
      rw [log_exp,inv_pow,← exp_nat_mul,← exp_neg,exp_le_exp]
      linarith
    have all := (sum_le_sum small).trans ((sum_le_sum_of_subset_of_nonneg
      (subset_univ _) (fun _ _ _ => by positivity)).trans (kraft k))
    rw [sum_const,nsmul_eq_mul,exp_neg,← div_eq_mul_inv,div_le_iff₀ (exp_pos _),one_mul] at all
    exact all
  have low := dictionary_lower μ hμ D (a * log 2)
    (mul_nonneg (le_of_not_gt neg) pos.le) ((lt_div_iff₀ pos).mp ha) (Eventually.of_forall card)
  filter_upwards [low] with x hx
  filter_upwards [hx] with k hk
  exact lt_of_not_ge fun h => hk (mem_filter.mpr ⟨mem_univ _,h⟩)

private theorem bounded_zero (μ : Measure Ω) [IsProbabilityMeasure μ]
    (r : (k : ℕ) → Word k → ℝ) (M : ℝ) (bound : ∀ k w, ‖r k w‖ ≤ M)
    (ev : ∀ᵐ x ∂μ, ∀ᶠ k : ℕ in atTop, r k (pref k x) = 0) :
    Tendsto (fun k => ∑ w, prob μ k w * r k w) atTop (𝓝 0) := by
  let F : ℕ → Ω → ℝ := fun k x => r k (pref k x)
  have meas : ∀ k, AEStronglyMeasurable (F k) μ :=
    fun k => (block_observable μ (r k)).2.1.aestronglyMeasurable
  have bd : ∀ k, ∀ᵐ x ∂μ, ‖F k x‖ ≤ M := fun k => Eventually.of_forall fun _ => bound _ _
  have lim : ∀ᵐ x ∂μ, Tendsto (fun k => F k x) atTop (𝓝 (0:ℝ)) := by
    filter_upwards [ev] with x h
    exact EventuallyEq.tendsto h
  have dct : Tendsto (fun k => ∫ x, F k x ∂μ) atTop (𝓝 (∫ _ : Ω, (0:ℝ) ∂μ)) := by
    simp only [integral, dif_pos (inferInstance : CompleteSpace ℝ), L1.integral]
    exact tendsto_setToFun_of_dominated_convergence (dominatedFinMeasAdditive_weightedSMul μ)
      (fun _ => M) meas (integrable_const _) bd lim
  rw [integral_zero] at dct
  exact dct.congr (fun k => (block_observable μ (r k)).2.2)


private theorem budget_mean (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) {c b : ℝ} (hc : 0 < c)
    (hb : max (rate μ / log 2) (density μ / c) < b)
    (ℓ : (k : ℕ) → Word k → ℕ) (kraft : ∀ k, (∑ w, (2:ℝ)⁻¹ ^ ℓ k w) ≤ 1)
    (avg : ∀ k, (∑ w, prob μ k w * (ℓ k w : ℝ)) * log 2 ≤ blockH μ k + 2 * log 2) :
    ∃ k : ℕ, 0 < k ∧
      (∑ w, prob μ k w * (max (ℓ k w) ⌈(wt (List.ofFn w):ℝ)/c⌉₊ : ℕ)) < k*b := by
  have pos : 0 < log 2 := log_pos (by norm_num)
  let h := rate μ / log 2
  let R := max h (density μ / c)
  change R < b at hb
  let δ := (b-R)/4
  have δpos : 0 < δ := by unfold δ; linarith
  let s := R - h + 2*δ
  have R1 : h ≤ R := le_max_left _ _
  have R2 : density μ / c ≤ R := le_max_right _ _
  have sp : 0 ≤ s := by unfold s; linarith
  let E (k : ℕ) (w : Word k) :=
    max 0 ((wt (List.ofFn w):ℝ)/k/c - (ℓ k w:ℝ)/k - s)
  have bound : ∀ k w, ‖E k w‖ ≤ 1/c := by
    intro k w
    have wt1 : (wt (List.ofFn w):ℝ)/k ≤ 1 := by
      rcases Nat.eq_zero_or_pos k with rfl|hk
      · simp
      · exact (div_le_one (by positivity)).mpr (by exact_mod_cast wt_le w)
    have h1 := div_le_div_of_nonneg_right wt1 hc.le
    have h2 : 0 ≤ (ℓ k w:ℝ) / k := by positivity
    rw [Real.norm_of_nonneg (le_max_left _ _ : 0 ≤ E k w)]
    exact max_le (by positivity) (by linarith)
  have ev : ∀ᵐ x ∂μ, ∀ᶠ k : ℕ in atTop, E k (pref k x) = 0 := by
    filter_upwards [density_limit μ hμ,low_bits μ hμ ℓ kraft (a:=h-δ)
      (sub_lt_self _ δpos)] with x upper lower
    have rise : density μ / c < R + δ := by linarith
    filter_upwards [(upper.div_const c).eventually_lt_const rise,lower,
      eventually_gt_atTop (0:ℕ)] with k a t hk
    have t' := (lt_div_iff₀ (by positivity : 0 < (k:ℝ))).mpr t
    exact max_eq_left (by unfold s; linarith)
  have lim := bounded_zero μ E (1/c) bound ev
  have slimit := ((block_entropy_limit μ hμ).div_const (log 2)).add
    (tendsto_const_div_atTop_nhds_zero_nat 2)
  have final := ((slimit.add_const s).add lim).add (tendsto_const_div_atTop_nhds_zero_nat 1)
  have margin : rate μ / log 2 + 0 + s + 0 + 0 < b := by
    unfold s δ h
    linarith
  obtain ⟨k,close,hk⟩ := ((final.eventually_lt_const margin).and
    (eventually_gt_atTop (0:ℕ))).exists
  refine ⟨k,hk,?_⟩
  have large : (0:ℝ) < k := by positivity
  have a : (∑ w, prob μ k w * (ℓ k w : ℝ)) ≤
      (blockH μ k / k / log 2 + 2/k)*k := by
    rw [add_mul,div_right_comm,div_mul_cancel₀ _ large.ne',div_mul_cancel₀ _ large.ne']
    rw [← sub_le_iff_le_add,le_div_iff₀ pos,sub_mul]
    linarith only [avg k]
  have total : (∑ w, prob μ k w * (max (ℓ k w) ⌈(wt (List.ofFn w):ℝ)/c⌉₊ : ℕ)) ≤
      ∑ w, prob μ k w * ((ℓ k w : ℝ) + s*k + E k w*k + 1) := by
    apply Finset.sum_le_sum
    intro w _
    refine mul_le_mul_of_nonneg_left ?_ measureReal_nonneg
    rw [Nat.cast_max]
    have nn : 0 ≤ E k w := le_max_left _ _
    apply max_le
    · linarith [mul_nonneg nn large.le,mul_nonneg sp large.le]
    have h0 := (Nat.ceil_lt_add_one (by positivity : 0 ≤ (wt (List.ofFn w):ℝ)/c)).le
    have ex := mul_le_mul_of_nonneg_right
      (le_max_right 0 ((wt (List.ofFn w):ℝ)/k/c - (ℓ k w:ℝ)/k - s)) large.le
    rw [sub_mul,sub_mul,div_right_comm,div_mul_cancel₀ _ large.ne',div_mul_cancel₀ _ large.ne'] at ex
    unfold E
    rw [div_right_comm]
    linarith
  refine total.trans_lt ?_
  simp only [mul_add,mul_one,← mul_assoc,sum_add_distrib,← sum_mul,prob_sum_one,one_mul]
  have t := mul_lt_mul_of_pos_right close large
  simp only [add_mul,div_mul_cancel₀ _ large.ne'] at t a
  rw [mul_comm (k:ℝ) b]
  exact lt_of_le_of_lt (add_le_add_right (add_le_add_right (add_le_add_right a _) _) _) t

theorem priced (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {c b : ℝ} (hc : 0 < c) (hb : max (rate μ / log 2) (density μ / c) < b) :
    ∃ k W : ℕ, 0 < k ∧ ∃ ℓ : Word k → ℕ,
      (∀ w, 0 < ℓ w ∧ ℓ w ≤ W ∧ (wt (List.ofFn w):ℝ) ≤ c * ℓ w) ∧
      (∑ w, 2^(W - ℓ w) ≤ 2^W) ∧ (∑ w, prob μ k w * (ℓ w : ℝ)) < k * b := by
  classical
  choose ℓ pos kraft avg using good_lengths μ
  obtain ⟨k,hk,small⟩ := budget_mean μ hμ hc hb ℓ kraft avg
  let f (w : Word k) := max (ℓ k w) ⌈(wt (List.ofFn w):ℝ)/c⌉₊
  let W := univ.sup f
  have upper : ∀ w, f w ≤ W := fun w => Finset.le_sup (f:=f) (mem_univ w)
  refine ⟨k,W,hk,f,?_,?_,small⟩
  · intro w
    refine ⟨(pos k w).trans_le (le_max_left _ _),upper w,?_⟩
    rw [mul_comm, ← div_le_iff₀ hc]
    exact (Nat.le_ceil _).trans (Nat.cast_le.mpr (le_max_right _ _))
  · have bound : (∑ w, (2:ℝ)^(W-f w)) ≤ (2:ℝ)^W := by
      calc
        _ ≤ (2:ℝ)^W * ∑ w, (2:ℝ)⁻¹ ^ ℓ k w := by
          rw [Finset.mul_sum]
          refine Finset.sum_le_sum fun w _ => ?_
          rw [pow_sub₀ _ (by norm_num) (upper w),inv_pow]
          exact mul_le_mul_of_nonneg_left (inv_anti₀ (by positivity)
            (pow_le_pow_right₀ (by norm_num) (le_max_left _ _))) (by positivity)
        _ ≤ _ := mul_le_of_le_one_right (by positivity) (kraft k)
    exact_mod_cast bound

#print axioms priced

end
end Crease.Entropy.Breadth
