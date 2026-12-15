import CoverNearby
import SourceRelaySpacer
import SourceAssemblyFees

/-! A near-type list on k·t disjoint blocks lifts to the staggered
tile. Its uncovered mass tends to zero as soon as the sampled blocks
are eventually near the prescribed marginal almost surely. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Finset Filter Topology MeasureTheory
open scoped Classical
noncomputable section
variable {k t m : ℕ} {c D : ℝ}

def bad (μ : Measure Ω) (P : Pool.Source k) (δ : ℝ) (t : ℕ) : ℝ :=
  ∑ w : Word ((t*k+1)*k), if Near P δ (spaced w) then 0 else prob μ _ w

theorem bad_zero (μ : Measure Ω) [IsProbabilityMeasure μ] (P : Pool.Source k) (δ : ℝ)
    (near : ∀ᵐ x ∂μ, ∀ᶠ t : ℕ in atTop, Near P δ (spaced (pref ((t*k+1)*k) x))) :
    Tendsto (bad μ P δ) atTop (𝓝 0) := by
  let f := fun (t : ℕ) (w : Word ((t*k+1)*k)) => if Near P δ (spaced w) then (0:ℝ) else 1
  let F := fun (t : ℕ) (x : Ω) => f t (pref ((t*k+1)*k) x)
  have meas : ∀ t, AEStronglyMeasurable (F t) μ :=
    fun t => (block_observable μ (f t)).2.1.aestronglyMeasurable
  have bd : ∀ t, ∀ᵐ x ∂μ, ‖F t x‖ ≤ 1 :=
    fun _ => Eventually.of_forall (fun _ => by unfold F f; split <;> simp)
  have lim : ∀ᵐ x ∂μ, Tendsto (fun t => F t x) atTop (𝓝 (0:ℝ)) := by
    filter_upwards [near] with x hx
    apply EventuallyEq.tendsto
    filter_upwards [hx] with t ht
    simp [F,f,ht]
  have dct : Tendsto (fun t => ∫ x, F t x ∂μ) atTop (𝓝 (∫ _ : Ω, (0:ℝ) ∂μ)) := by
    simp only [integral, dif_pos (inferInstance : CompleteSpace ℝ), L1.integral]
    exact tendsto_setToFun_of_dominated_convergence (dominatedFinMeasAdditive_weightedSMul μ)
      (fun _ => 1) meas (integrable_const _) bd lim
  rw [integral_zero] at dct
  apply dct.congr
  intro t
  rw [show (∫ x, F t x ∂μ) = _ from (block_observable μ (f t)).2.2,bad]
  apply sum_congr rfl
  intro w _
  simp [f]

theorem lift (μ : Measure Ω) (P : Pool.Source k) (δ : ℝ) (hd : 0 ≤ D)
    (C : Finset (Pool.Word (k*t*k))) (size : C.card ≤ 2^m)
    (wt : ∀ v ∈ C, Pool.weight v ≤ c*m)
    (hit : ∀ x : Fin (k*t) → Pool.Word k, Near P δ x →
      ∃ v ∈ C, Pool.hamming (flatten x) v ≤ D*(k*t*k : ℕ)) :
    ∃ B : Finset (Pool.Word ((t*k+1)*k)), B.card ≤ 2^(m+k) ∧
      (∀ b ∈ B, Pool.weight b ≤ c*m+k) ∧ miss μ D B ≤ bad μ P δ t := by
  obtain ⟨B,bsize,weight,cover⟩ := spacer_book hd C size wt
  refine ⟨B,bsize,weight,?_⟩
  unfold miss bad
  apply sum_le_sum
  intro w _
  by_cases h : Near P δ (spaced w)
  · rw [if_pos h,if_pos (cover w (hit _ h))]
  rw [if_neg h]
  split
  · exact measureReal_nonneg
  exact le_rfl

#print axioms bad_zero
#print axioms lift

end
end Crease.Entropy.Breadth.Cover
