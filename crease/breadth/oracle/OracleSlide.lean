import AlignBase
import PoolBookWeave
import CoverFees
import SourceGate

/-!
Count bad sliding windows **within** individual lanes. No ergodicity
assumption on the product shift or on any power of a shift is made.
-/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth Filter Finset MeasureTheory
open scoped Classical Topology
noncomputable section

variable {d K m W : ℕ} {D b η : ℝ}

def miss (E : Finset (Pool.Word K)) (x : Ω) (t : ℕ) : ℝ :=
  if pref K (shift^[t] x) ∈ E then 1 else 0

private theorem small_miss (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) (E : Finset (Pool.Word K))
    (he : ∑ w ∈ E, prob μ K w < η) :
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∑ t ∈ range n, miss E x t ≤ n*η := by
  obtain ⟨hm,hi,heq⟩ := block_observable μ (fun w : Word K => if w ∈ E then (1:ℝ) else 0)
  have eq : (univ.filter (fun w : Word K => w ∈ E)) = E := by ext; simp
  simp only [mul_ite,mul_one,mul_zero,← sum_filter,eq] at heq
  filter_upwards [time_average hμ hm hi] with x hx
  rw [heq] at hx
  filter_upwards [hx.eventually (gt_mem_nhds he),eventually_gt_atTop (0:ℕ)] with n hn pos
  rw [mul_comm]
  exact ((div_lt_iff₀ (by positivity : (0:ℝ) < n)).mp hn).le

theorem miss_count (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (E : Fin d → Finset (Pool.Word K))
    (he : ∀ i, ∑ w ∈ E i, prob (μ i) K w < η) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n : ℕ in atTop,
      ∑ t ∈ range n, ∑ i, miss (E i) (x i) t ≤ n*d*η := by
  have all := ae_all_iff.mpr fun i => (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually
    (small_miss (μ i) (hμ i) (E i) (he i))
  filter_upwards [all] with x hx
  filter_upwards [eventually_all.mpr hx] with n hn
  rw [sum_comm]
  apply (sum_le_sum (fun i _ => hn i)).trans
  simp [mul_left_comm,mul_assoc]

theorem slide_fee (E : Fin d → Finset (Pool.Word K))
    (F : Pool.Word (K*d) → Pool.Word (K*d)) (ℓ : Pool.Word (K*d) → ℕ)
    (fee : ∀ w, ℓ w ≤ W+1)
    (hit : ∀ v : Fin d → Pool.Word K, (∀ i, v i ∉ E i) → ℓ (F (weave v)) ≤ m+1)
    (slack : (m:ℝ)+1 + W*d*η ≤ (K*d:ℕ)*b)
    (X : Fin d → Ω) (n : ℕ)
    (rare : ∑ t ∈ range n, ∑ i, miss (E i) (X i) t ≤ n*d*η) :
    ((∑ t ∈ range n, ℓ (F (sample K X t)) : ℕ):ℝ) ≤ ((K*d:ℕ):ℝ)*n*b := by
  have pt (t : ℕ) : (ℓ (F (sample K X t)):ℝ) ≤
      (m:ℝ)+1 + W*(∑ i, miss (E i) (X i) t) := by
    let v (i : Fin d) := pref K (shift^[t] (X i))
    have nn (i : Fin d) : 0 ≤ miss (E i) (X i) t := by unfold miss; split <;> simp
    by_cases h : ∀ i, v i ∉ E i
    · have eq : sample K X t = weave v := by
        funext j
        exact (orbit_index _ _ _).symm
      rw [eq]
      apply le_trans (b := (m:ℝ)+1)
      · exact_mod_cast hit v h
      exact le_add_of_nonneg_right (mul_nonneg (by positivity) (sum_nonneg fun i _ => nn i))
    push_neg at h
    obtain ⟨i,hi⟩ := h
    have one : 1 ≤ ∑ j, miss (E j) (X j) t := by
      apply le_trans _ (single_le_sum (f:=fun j => miss (E j) (X j) t) (fun j _ => nn j) (mem_univ i))
      exact le_of_eq (if_pos hi).symm
    have ub : (ℓ (F (sample K X t)):ℝ) ≤ W+1 := by exact_mod_cast fee _
    linarith [mul_le_mul_of_nonneg_left one (Nat.cast_nonneg (α:=ℝ) W),Nat.cast_nonneg (α:=ℝ) m]
  rw [Nat.cast_sum]
  apply (sum_le_sum (s:=range n) (fun t _ => pt t)).trans
  rw [sum_add_distrib,sum_const,nsmul_eq_mul,card_range,← mul_sum]
  linarith [mul_le_mul_of_nonneg_left rare (Nat.cast_nonneg (α:=ℝ) W),
    mul_le_mul_of_nonneg_left slack (Nat.cast_nonneg (α:=ℝ) n)]

end
end Crease.Law.Oracle
