import SourceAggregate
import FairRates

/-!
Separate minimizations can underestimate the actual join price by any
prescribed factor. First take the long-word limit for fixed e. Only
afterwards take e to zero. The diagonal statement permits any countable
sequence of e's on the same conull set, with no assertion of a uniform
threshold in word length.
-/
namespace Crease.Entropy.Breadth
open Crease.Law Filter MeasureTheory Real
open scoped Topology
noncomputable section

def fairJoinPrice (e : ℝ) (x : Ω) := assemblyPrice (d:=1) (1/e) (1/2-e) (fun _ => x)

variable (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
  (uniform : ∀ k, prefixLaw μ k = Pool.fair k)

include hμ uniform in
theorem fair_join_limit {e : ℝ} (he : 0 < e) (hu : e ≤ 1/2) :
    ∀ᵐ x ∂μ, Tendsto (fairJoinPrice e x) atTop (𝓝 (Fair.joint e)) := by
  let ρ : Fin 1 → Measure Ω := fun _ => μ
  have table : (fun t => streams ρ (t+1)) = Fair.coin := by
    funext t i
    exact uniform _
  have law := assembly_lossy_limit ρ (fun _ => hμ) le_rfl (one_div_pos.mpr he)
    (sub_nonneg.mpr hu)
  rw [table,(Fair.rates he hu).1] at law
  have send : MeasurePreserving (fun x : Ω => (fun _ : Fin 1 => x)) μ (Measure.pi ρ) := by
    constructor
    · exact measurable_pi_lambda _ fun _ => measurable_id
    · refine Measure.pi_eq (fun s hs => ?_) |>.symm
      rw [Measure.map_apply (show Measurable (fun x : Ω => fun _ : Fin 1 => x) from measurable_pi_lambda _ fun _ => measurable_id)
        (MeasurableSet.univ_pi hs),Fin.prod_univ_one]
      exact congrArg μ (by ext; simp [Set.mem_pi,Fin.forall_fin_one])
  exact send.quasiMeasurePreserving.ae law

private theorem apart_positive {e : ℝ} (he : 0 < e) (hu : e ≤ 1/2) : 0 < Fair.separate e := by
  rw [(Fair.rates he hu).2.2]
  have := Fair.K_pos
  exact lt_of_lt_of_le (by positivity) (Fair.apart_ge he hu)

include hμ uniform in
theorem fair_join_penalty (A : ℝ) :
    ∀ᶠ e : ℝ in 𝓝[>] 0, ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop,
      A < fairJoinPrice e x n / Fair.separate e := by
  filter_upwards [Fair.block_penalty.eventually_gt_atTop A, self_mem_nhdsWithin,
    mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (by norm_num : (0:ℝ) < 1/2))] with e gt he hu
  have hi : e ≤ 1/2 := le_of_lt hu
  rw [(Fair.rates he hi).1] at gt
  filter_upwards [fair_join_limit μ hμ uniform he hi] with x law
  exact (law.div_const (Fair.separate e)).eventually_const_lt gt

include hμ uniform in
theorem fair_join_penalty_path (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂μ, ∀ A : ℝ, ∀ᶠ i : ℕ in atTop, ∀ᶠ n : ℕ in atTop,
      A * Fair.separate (ε i) < fairJoinPrice (ε i) x n := by
  have all := ae_all_iff.mpr fun i : ℕ => ae_all_iff.mpr fun hi : 0 < ε i =>
    ae_all_iff.mpr fun hu : ε i ≤ 1/2 => fair_join_limit μ hμ uniform hi hu
  filter_upwards [all] with x lim A
  filter_upwards [(Fair.block_penalty.comp small).eventually_gt_atTop A,
    small.eventually self_mem_nhdsWithin, small.eventually
      (mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (by norm_num : (0:ℝ) < 1/2)))] with i gt he hu
  have hi : ε i ≤ 1/2 := le_of_lt hu
  have price := (lt_div_iff₀ (apart_positive he hi)).mp gt
  rw [(Fair.rates he hi).1] at price
  exact (lim i he hi).eventually_const_lt price

#print axioms fair_join_limit
#print axioms fair_join_penalty
#print axioms fair_join_penalty_path
end
end Crease.Entropy.Breadth
