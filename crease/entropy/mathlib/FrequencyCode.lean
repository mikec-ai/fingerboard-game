import Frequency
import Source20
import Mathlib.Data.Fintype.BigOperators

/-!
Fixed lengths on a block alphabet, chosen from the source distribution
before seeing any sample. Reserve half of Kraft's budget so that even
probability-zero words have finite positive lengths. The overhead is at
most two bits per block, uniformly in the alphabet size.
-/
open Filter MeasureTheory
open scoped Topology

namespace Crease.Entropy

/-- An observable of a finite prefix integrates to its finite-alphabet mean. -/
theorem block_observable (μ : Measure Ω) [IsProbabilityMeasure μ]
    {k : ℕ} (g : Word k → ℝ) :
    Measurable (fun x => g (pref k x)) ∧
    Integrable (fun x => g (pref k x)) μ ∧
    (∫ x, g (pref k x) ∂μ) = ∑ w, prob μ k w * g w := by
  classical
  let G := fun w : Word k => {x | pref k x = w}.indicator (fun _ => g w)
  have hi : ∀ w, Integrable (G w) μ := fun w =>
    (integrable_const _).indicator (measurable_cylinder k w)
  have heq : (fun x => g (pref k x)) = (fun x => ∑ w, G w x) := by
    funext x
    rw [Finset.sum_eq_single (pref k x)]
    · exact (Set.indicator_of_mem (show x ∈ {y | pref k y = pref k x} from rfl) (fun _ => g (pref k x))).symm
    · intro w _ hne
      exact Set.indicator_of_not_mem (show x ∉ {y | pref k y = w} from Ne.symm hne) (fun _ => g w)
    · simp
  rw [heq]
  refine ⟨Finset.measurable_sum _ (fun w _ => measurable_const.indicator
    (measurable_cylinder k w)), integrable_finset_sum _ (fun w _ => hi w), ?_⟩
  rw [integral_finset_sum _ (fun w _ => hi w)]
  exact Finset.sum_congr rfl fun w _ =>
    (integral_indicator_const (g w) (measurable_cylinder k w)).trans (smul_eq_mul _ _)

theorem prob_sum_one (μ : Measure Ω) [IsProbabilityMeasure μ] (k : ℕ) :
    ∑ w, prob μ k w = 1 := by
  simpa [integral_const] using
    (block_observable μ (fun _ : Word k => (1:ℝ))).2.2.symm

/-- The starting index is shifted by one at each step even when the
observable itself is k digits long. -/
theorem length_average {μ : Measure Ω} [IsProbabilityMeasure μ]
    (hT : Ergodic shift μ) {k : ℕ} (ℓ : Word k → ℕ) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ =>
      (∑ i ∈ Finset.range n, (ℓ (pref k (shift^[i] x)) : ℝ)) / (n : ℝ))
      atTop (𝓝 (∑ w, prob μ k w * (ℓ w : ℝ))) := by
  obtain ⟨hm, hi, he⟩ := block_observable μ (fun w => (ℓ w : ℝ))
  rw [← he]
  exact time_average hT hm hi

private theorem one_length (k : ℕ) {p : ℝ} (hp : 0 ≤ p) (hp' : p ≤ 1) :
    ∃ m : ℕ, 0 < m ∧
      (2:ℝ)⁻¹ ^ m ≤ p/2 + (2:ℝ)⁻¹ ^ k / 2 ∧
      p * m * Real.log 2 ≤ -p * Real.log p + p * (2 * Real.log 2) := by
  rcases hp.eq_or_lt with h|h
  · subst p
    refine ⟨k+1, Nat.succ_pos _, ?_, by simp⟩
    simp [pow_succ, div_eq_mul_inv]
  have h2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  let x := -Real.log p / Real.log 2
  have hx : 0 ≤ x := div_nonneg (neg_nonneg.mpr (Real.log_nonpos hp hp')) h2.le
  have lo : -Real.log p ≤ (⌈x⌉₊:ℝ) * Real.log 2 :=
    (div_le_iff₀ h2).mp (Nat.le_ceil x)
  refine ⟨⌈x⌉₊+1, Nat.succ_pos _, ?_, ?_⟩
  · refine le_trans ?_ (le_add_of_nonneg_right (by positivity))
    rw [← Real.log_le_log_iff (by positivity) (by positivity),
      Real.log_pow, Real.log_inv, Real.log_div h.ne' (by norm_num), Nat.cast_succ]
    linarith
  · have hi := mul_le_mul_of_nonneg_right (Nat.ceil_lt_add_one hx).le h2.le
    rw [add_mul, one_mul, show x * Real.log 2 = -Real.log p by
      exact div_mul_cancel₀ _ h2.ne'] at hi
    have hm : ((⌈x⌉₊+1:ℕ):ℝ) * Real.log 2 ≤ -Real.log p + 2 * Real.log 2 := by
      rw [Nat.cast_succ]
      linarith
    have bound := mul_le_mul_of_nonneg_left hm hp
    rw [mul_add, mul_neg] at bound
    rw [mul_assoc, neg_mul]
    exact bound

/-- A fixed integer price for every label, including null labels. -/
theorem good_lengths (μ : Measure Ω) [IsProbabilityMeasure μ] (k : ℕ) :
    ∃ ℓ : Word k → ℕ, (∀ w, 0 < ℓ w) ∧ (∑ w, (2:ℝ)⁻¹ ^ ℓ w) ≤ 1 ∧
      (∑ w, prob μ k w * (ℓ w : ℝ)) * Real.log 2 ≤ blockH μ k + 2 * Real.log 2 := by
  have choices := fun w : Word k => one_length k
    (show 0 ≤ prob μ k w from measureReal_nonneg) measureReal_le_one
  let ℓ := fun w => (choices w).choose
  have h := fun w => (choices w).choose_spec
  refine ⟨ℓ, fun w => (h w).1, ?_, ?_⟩
  · have unitCost : ∑ _ : Word k, (2:ℝ)⁻¹ ^ k = 1 := by
      rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      have hc : Fintype.card (Word k) = 2^k := by
        simp [Word, Fintype.card_fun]
      rw [hc, Nat.cast_pow, Nat.cast_ofNat, inv_pow]
      exact mul_inv_cancel₀ (by positivity)
    calc
      _ ≤ ∑ w, (prob μ k w / 2 + (2:ℝ)⁻¹ ^ k / 2) :=
        Finset.sum_le_sum (fun w _ => (h w).2.1)
      _ = 1 := by
        simp only [div_eq_mul_inv, Finset.sum_add_distrib, ← Finset.sum_mul,
          prob_sum_one, unitCost]
        norm_num
  · rw [Finset.sum_mul]
    calc
      _ ≤ ∑ w, (-prob μ k w * Real.log (prob μ k w) +
          prob μ k w * (2 * Real.log 2)) := Finset.sum_le_sum (fun w _ => (h w).2.2)
      _ = _ := by rw [Finset.sum_add_distrib, ← Finset.sum_mul, prob_sum_one, one_mul, blockH]

#print axioms Crease.Entropy.good_lengths
#print axioms Crease.Entropy.length_average

end Crease.Entropy
