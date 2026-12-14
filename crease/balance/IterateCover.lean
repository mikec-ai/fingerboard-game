import Region
import Mathlib.MeasureTheory.Measure.Hausdorff

/-! A uniform contraction and a non-increasing sum of s-powers give
a Hausdorff bound. Empty pieces are allowed. -/
namespace Crease.Balance
open Set Filter Topology MeasureTheory
open scoped ENNReal

def coverStep (s : ℝ) : Prop :=
  ∀ S : Set ℝ, IsCompact S → spaced S →
    ∃ T : Fin 4 → Set ℝ, S ⊆ ⋃ i, T i ∧
      (∀ i, T i ⊆ S ∧ IsCompact (T i) ∧ Metric.diam (T i) ≤ Metric.diam S / 2) ∧
      ∑ i, (Metric.diam (T i)) ^ s ≤ (Metric.diam S) ^ s

theorem spaced.mono {S U : Set ℝ} (safe : spaced S) (sub : U ⊆ S) : spaced U :=
  fun x hx y hy z hz => safe x (sub hx) y (sub hy) z (sub hz)

private theorem descend {s : ℝ} (rule : coverStep s) (n : ℕ)
    (S : Set ℝ) (hS : IsCompact S) (safe : spaced S) :
    ∃ T : Fin (4^n) → Set ℝ, S ⊆ ⋃ i, T i ∧
      (∀ i, IsCompact (T i) ∧ Metric.diam (T i) ≤ Metric.diam S * (1/2:ℝ)^n) ∧
      ∑ i, (Metric.diam (T i)) ^ s ≤ (Metric.diam S) ^ s := by
  induction n generalizing S with
  | zero =>
    simp only [pow_zero,mul_one]
    exact ⟨fun _ => S,fun _ h => mem_iUnion.mpr ⟨0,h⟩,fun _ => ⟨hS,le_rfl⟩,by simp⟩
  | succ n ih =>
    obtain ⟨F,cov,valid,cost⟩ := rule S hS safe
    choose G covers valid' costs using (fun i => ih (F i) (valid i).2.1 (safe.mono (valid i).1))
    rw [pow_succ' (4:ℕ)]
    let e : Fin (4 * 4^n) ≃ Fin 4 × Fin (4^n) := finProdFinEquiv.symm
    refine ⟨fun i => G (e i).1 (e i).2, ?_, ?_, ?_⟩
    · intro x hx
      obtain ⟨i,hi⟩ := mem_iUnion.mp (cov hx)
      obtain ⟨j,hj⟩ := mem_iUnion.mp (covers i hi)
      exact mem_iUnion.mpr ⟨e.symm (i,j),by simpa only [e.apply_symm_apply] using hj⟩
    · intro i
      obtain ⟨hc,hd⟩ := valid' (e i).1 (e i).2
      refine ⟨hc,hd.trans ?_⟩
      rw [pow_succ', ← mul_assoc, ← div_eq_mul_one_div]
      exact mul_le_mul_of_nonneg_right (valid _).2.2 (by positivity)
    · let f := fun ij : Fin 4 × Fin (4^n) => (Metric.diam (G ij.1 ij.2)) ^ s
      refine (e.sum_comp f).le.trans ?_
      rw [Fintype.sum_prod_type]
      exact (Finset.sum_le_sum (fun i _ => costs i)).trans cost

theorem measure_of_step {s : ℝ} (hs : 0 < s) (rule : coverStep s)
    (S : Set ℝ) (hS : IsCompact S) (safe : spaced S) :
    Measure.hausdorffMeasure s S ≤ ENNReal.ofReal ((Metric.diam S)^s) := by
  choose T cov ok cost using (fun n => descend rule n S hS safe)
  have tend : Tendsto (fun n : ℕ => ENNReal.ofReal (Metric.diam S * (1/2:ℝ)^n))
      atTop (𝓝 0) := by
    have h := tendsto_pow_atTop_nhds_zero_of_lt_one
      (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num : (1:ℝ)/2 < 1)
    simpa using ENNReal.tendsto_ofReal (h.const_mul (Metric.diam S))
  have ed (n : ℕ) (i : Fin (4^n)) :
      EMetric.diam (T n i) = ENNReal.ofReal (Metric.diam (T n i)) :=
    (ENNReal.ofReal_toReal (ok n i).1.isBounded.ediam_ne_top).symm
  refine (Measure.hausdorffMeasure_le_liminf_sum (ι := fun n => Fin (4^n)) s S _ tend T
    (Eventually.of_forall (fun n i => (ed n i).le.trans (ENNReal.ofReal_le_ofReal (ok n i).2)))
    (Eventually.of_forall cov)).trans ?_
  refine le_trans (liminf_le_liminf (v := fun _ => ENNReal.ofReal ((Metric.diam S)^s))
    (Eventually.of_forall fun n => ?_)) (liminf_const _).le
  simp only [ed, ENNReal.ofReal_rpow_of_nonneg Metric.diam_nonneg hs.le]
  refine le_trans ?_ (ENNReal.ofReal_le_ofReal (cost n))
  rw [ENNReal.ofReal_sum_of_nonneg (fun i _ => Real.rpow_nonneg Metric.diam_nonneg _)]

end Crease.Balance
