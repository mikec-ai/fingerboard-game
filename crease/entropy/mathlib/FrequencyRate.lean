import FrequencyCode
import ConverseKraft

/-!
Subadditivity permits arbitrarily long blocks near the entropy rate.
This lets the fixed overhead per codeword vanish. The product law
below is only a comparison law. The source need not have independent
coordinates or disjoint blocks.
-/
open MeasureTheory

namespace Crease.Entropy
namespace Marginal

open Tile
variable {μ : Measure Ω} [IsProbabilityMeasure μ] {k n : ℕ}

theorem snd (h : k ≤ n) (x : Ω) :
    (splitEquiv h (pref n x)).2 = pref (n-k) (shift^[k] x) :=
  funext fun i => (orbit_index x k i.val).symm

theorem support (hT : MeasurePreserving shift μ μ) (h : k ≤ n) (w : Word n)
    (positive : 0 < prob μ n w) :
    0 < prob μ k (splitEquiv h w).1 ∧ 0 < prob μ (n-k) (splitEquiv h w).2 := by
  constructor
  · refine lt_of_lt_of_le positive ?_
    unfold prob
    refine measureReal_mono ?_ (measure_ne_top _ _)
    intro x hx
    change pref n x = w at hx
    subst w
    exact rfl
  · refine lt_of_lt_of_le positive ?_
    unfold prob
    rw [← (hT.iterate k).measureReal_preimage
      (measurable_cylinder (n-k) (splitEquiv h w).2).nullMeasurableSet]
    refine measureReal_mono ?_ (measure_ne_top _ _)
    intro x hx
    change pref n x = w at hx
    subst w
    exact (snd h x).symm

theorem sum_product (μ : Measure Ω) [IsProbabilityMeasure μ] (h : k ≤ n) :
    ∑ w, prob μ k (splitEquiv h w).1 * prob μ (n-k) (splitEquiv h w).2 = 1 := by
  rw [Fintype.sum_equiv (splitEquiv h) _
    (fun p => prob μ k p.1 * prob μ (n-k) p.2) (fun _ => rfl), Fintype.sum_prod_type]
  simp only [← Finset.mul_sum, prob_sum_one, mul_one]

/-- Expected single-block information of an observable taken after an
arbitrary number of shifts. -/
theorem expected (hT : MeasurePreserving shift μ μ) {n : ℕ}
    (j : ℕ) (g : Word n → Word k)
    (e : ∀ x, g (pref n x) = pref k (shift^[j] x)) :
    ∑ w, -prob μ n w * Real.log (prob μ k (g w)) = blockH μ k := by
  let I := fun v : Word k => -Real.log (prob μ k v)
  have a := (block_observable μ (fun w => I (g w))).2.2
  have b := block_observable μ I
  have h := hT.iterate j
  have c : (∫ x, I (pref k (shift^[j] x)) ∂μ) = ∫ x, I (pref k x) ∂μ := by
    rw [← integral_map h.measurable.aemeasurable b.1.aestronglyMeasurable, h.map_eq]
  simp_rw [e] at a
  rw [c, b.2.2] at a
  simpa only [I, blockH, neg_mul, mul_neg] using a.symm

theorem subadd (hT : MeasurePreserving shift μ μ) (h : k ≤ n) :
    blockH μ n ≤ blockH μ k + blockH μ (n-k) := by
  let q := fun w => prob μ k (splitEquiv h w).1 * prob μ (n-k) (splitEquiv h w).2
  have g := Tile.gibbs_prob (prob μ n) q (fun _ => measureReal_nonneg)
    (prob_sum_one μ n) (fun _ => mul_nonneg measureReal_nonneg measureReal_nonneg)
    (fun w hw => mul_pos (support hT h w hw).1 (support hT h w hw).2)
    (sum_product μ h).le
  refine le_trans g (le_of_eq ?_)
  rw [← expected hT 0 (fun w => (splitEquiv h w).1) (fun _ => rfl),
      ← expected hT k (fun w => (splitEquiv h w).2) (snd h),
      ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl ?_
  intro w _
  rcases (show 0 ≤ prob μ n w from measureReal_nonneg).eq_or_lt with hw|hw
  · simp [← hw]
  obtain ⟨hp,hr⟩ := support hT h w hw
  exact (congrArg (fun x => -prob μ n w * x)
    (Real.log_mul hp.ne' hr.ne')).trans (mul_add _ _ _)

end Marginal

variable {μ : Measure Ω} [IsProbabilityMeasure μ]

theorem blockH_add_le (hT : Ergodic shift μ) (k l : ℕ) :
    blockH μ (k+l) ≤ blockH μ k + blockH μ l :=
  by simpa only [Nat.add_sub_cancel_left] using
    Marginal.subadd hT.toMeasurePreserving (Nat.le_add_right k l)

#print axioms Crease.Entropy.blockH_add_le

end Crease.Entropy
