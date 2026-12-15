import SourceLaneCount
import SourceAssemblyCode

/-!
The sum of individual entropy and weight maxima is an unavoidable cost
for exact concatenations of independent ergodic streams. This statement
includes the single source case and permits arbitrary costs or targets
on sizes where the chosen model has no legal execution.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Finset Real
open Law.Join (Prints wt)
open scoped Topology
noncomputable section

variable {d : ℕ}

namespace Lane

private theorem density_sum (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (G : Finset (Fin d)) :
    ∀ᵐ x ∂Measure.pi μ, Tendsto
      (fun n => (omitted G (fun i => pref n (x i)):ℝ) / n)
      atTop (𝓝 (∑ i ∈ univ \ G, density (μ i))) := by
  have all := ae_all_iff.mpr fun i => (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually
    (density_limit (μ i) (hμ i))
  filter_upwards [all] with x h
  have total := tendsto_finset_sum (univ \ G)
    (f:=fun i n => (wt (List.ofFn (pref n (x i))) : ℝ) / n)
    (a:=fun i => density (μ i)) (fun i _ => h i)
  simpa only [omitted,Nat.cast_sum,sum_div] using total

theorem overhead (hd : 1 ≤ d) {u A δ : ℝ} (pu : 0 < u) (pA : 0 < A)
    (pos : 0 < δ) (a : ℝ) :
    ∀ᶠ n : ℕ in atTop, ∀ g : ℕ, g*(u*lengthFee d n) ≤ a*n →
      g+2 ≤ n ∧ (g:ℝ)*A ≤ δ*n ∧ (4*d+3)*lengthFee d n ≤ δ*n := by
  have large := Tendsto.const_mul_atTop pu
    (tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R:=ℝ)))
  filter_upwards [large.eventually_ge_atTop 1,large.eventually_ge_atTop (a*A/δ),
    log_linear_cap (c:=2*(4*d+3)) pos,
    code_slack (le_max_left (0:ℝ) a) (lt_add_one (max 0 a)) pu pA,
    eventually_ge_atTop d] with n one hi small roomy hn g paid
  have pn : 0 < n := by omega
  have dx : (n:ℝ) ≤ (d:ℝ)*n := le_mul_of_one_le_left
    (by positivity) (by exact_mod_cast hd)
  have lo : log n ≤ lengthFee d n := log_le_log (by positivity) dx
  have big := mul_le_mul_of_nonneg_left lo pu.le
  have cheap : (g:ℝ)*(u*log n) ≤ a*n :=
    (mul_le_mul_of_nonneg_left big (by positivity)).trans paid
  change 1 ≤ u*log n at one
  change a*A/δ ≤ u*log n at hi
  obtain ⟨fit,_⟩ := roomy g (cheap.trans (mul_le_mul_of_nonneg_right
    (le_max_right (0:ℝ) a) (by positivity)))
  refine ⟨fit,?_,?_⟩
  · apply le_of_mul_le_mul_right _ (lt_of_lt_of_le zero_lt_one one)
    linarith [mul_le_mul_of_nonneg_right ((div_le_iff₀ pos).mp hi) (by positivity : 0 ≤ (n:ℝ)),
      mul_le_mul_of_nonneg_right cheap pA.le]
  · have upper : lengthFee d n ≤ 2 * log n := by
      unfold lengthFee
      rw [log_mul (by positivity) (by positivity)]
      linarith [log_le_log (by positivity : 0 < (d:ℝ)) (Nat.cast_le.mpr hn)]
    linarith [mul_le_mul_of_nonneg_left upper (by positivity : 0 ≤ (4*(d:ℝ)+3))]

private theorem picked (h b : Fin d → ℝ) :
    ∃ G : Finset (Fin d), ∑ i, max (h i) (b i) = (∑ i ∈ G, h i) + ∑ i ∈ univ \ G, b i := by
  let G := univ.filter (fun i => b i ≤ h i)
  have yes : ∑ i ∈ G, max (h i) (b i) = ∑ i ∈ G, h i :=
    sum_congr rfl fun i hi => max_eq_left (mem_filter.mp hi).2
  have no : ∑ i ∈ univ \ G, max (h i) (b i) = ∑ i ∈ univ \ G, b i := by
    apply sum_congr rfl
    intro i hi
    apply max_eq_right
    exact le_of_not_ge fun ge => (mem_sdiff.mp hi).2 (mem_filter.mpr ⟨mem_univ _,ge⟩)
  exact ⟨G,by rw [← sum_sdiff (subset_univ G),yes,no,add_comm]⟩

end Lane

/-- Every successful plan pays for entropy where it dominates and weight
elsewhere. Assumes only the indicated native projected count. Here n is
the length per lane. The comparison uses nats per lane length. -/
theorem lane_information (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d)
    (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop)
    {u A q : ℝ} (pu : 0 < u) (pA : 0 < A) (_hq : 0 < q) (hc : Lane.Count R u A q) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < ∑ i, max (rate (μ i)) (q*density (μ i)) →
      ∀ᶠ n in atTop, ∀ g : ℕ, R n g (fun i => pref n (x i)) →
        a*n < g*(u*log ((d:ℝ)*n)) := by
  obtain ⟨G,e⟩ := Lane.picked (fun i => rate (μ i)) (fun i => q*density (μ i))
  rw [← mul_sum] at e
  filter_upwards [Lane.density_sum μ hμ G,Lane.price μ hμ R hc G] with x dens prices a below
  let H := ∑ i ∈ G, rate (μ i)
  let p := ∑ i ∈ univ \ G, density (μ i)
  rw [e] at below
  change a < H + q*p at below
  let δ := (H+q*p-a)/5
  have pos : 0 < δ := by unfold δ; linarith
  have wt := (dens.const_mul q).eventually_const_lt (sub_lt_self (q*p) pos)
  filter_upwards [wt,prices δ pos,Lane.overhead hd pu pA pos a,eventually_gt_atTop 0]
    with n hw step maxfee hn g out
  apply lt_of_not_ge
  intro cheap
  change (g:ℝ)*(u*Lane.lengthFee d n) ≤ a*n at cheap
  obtain ⟨fit,left,right⟩ := maxfee g cheap
  specialize step _ fit out
  rw [← mul_div_assoc] at hw
  have paid := (lt_div_iff₀ (by positivity : 0 < (n:ℝ))).mp hw
  change H*n + _ ≤ _ at step
  have sep : a + 4*δ < H + q*p := by unfold δ; linarith
  linarith [mul_lt_mul_of_pos_right sep (by positivity : 0 < (n:ℝ))]

/-- Exact-output assembly, arbitrary independent stationary ergodic inputs.
For the cap floor(c log₂(dn)), take q = log 2 / c. The size condition is
the only assumption on the sequence of reusable budgets. -/
theorem assembly_lanes_information (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d)
    (B : ℕ → ℕ) {q : ℝ} (hq : 0 < q)
    (hB : ∀ᶠ n in atTop, 1 ≤ B n ∧ (B n:ℝ)*q ≤ log ((d:ℝ)*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < ∑ i, max (rate (μ i)) (q*density (μ i)) →
      ∀ᶠ n in atTop, ∀ g : ℕ, Prints (B n) g (assembled (fun i => pref n (x i))) →
        a*n < g*log ((d:ℝ)*n) := by
  let R (n g : ℕ) (v : Fin d → Word n) := Prints (B n) g (assembled v)
  have hc : Lane.Count R 1 3 q := by
    intro G
    filter_upwards [hB,eventually_ge_atTop 2] with n ok hn g K D valid
    exact Lane.count_exp (K:=K) (g:=g) hq ok.2 ok.1 hd hn G D valid
  simpa only [R,one_mul] using lane_information μ hμ hd R zero_lt_one (by norm_num) hq hc

#print axioms lane_information
#print axioms assembly_lanes_information
end
end Crease.Entropy.Breadth
