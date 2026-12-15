import MatrixLowerGap
import MomentSelection
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-! A single law simultaneously uniform on every finite prefix. The
same arithmetic coding as in the inverse Hölder estimate maps the
half-open unit interval to the product of fresh indices. -/
namespace Crease.Transfer
open Finset MeasureTheory
open scoped ENNReal
noncomputable section

variable {K : ℕ → ℕ}

noncomputable def digitsOnLine (hk : ∀ j, 2 ≤ K j) (x : ℝ) : BitPath K :=
  fun i => ⟨⌊x * population K (i+1)⌋₊ % (K i / 2),
    Nat.mod_lt _ (Nat.div_pos (hk i) (by decide))⟩

theorem digits_measurable (hk : ∀ j, 2 ≤ K j) : Measurable (digitsOnLine hk) := by
  apply measurable_pi_lambda
  intro i
  let f : ℝ → ℕ := fun x => ⌊x * population K (i+1)⌋₊
  let g : ℕ → Fin (K i / 2) :=
    fun k => ⟨k % (K i / 2), Nat.mod_lt _ (Nat.div_pos (hk i) (by decide))⟩
  have mono : Monotone f := fun _ _ le =>
    Nat.floor_mono (mul_le_mul_of_nonneg_right le (population_pos hk _).le)
  exact (measurable_of_countable g).comp mono.measurable

noncomputable def indexLaw (hk : ∀ j, 2 ≤ K j) : Measure (BitPath K) :=
  (volume.restrict SourcePoint).map (digitsOnLine hk)

instance index_probability (hk : ∀ j, 2 ≤ K j) : IsProbabilityMeasure (indexLaw hk) := by
  haveI : IsProbabilityMeasure (volume.restrict SourcePoint) :=
    ⟨by simp [SourcePoint, Real.volume_Ico]⟩
  exact isProbabilityMeasure_map (μ := volume.restrict SourcePoint)
    (digits_measurable hk).aemeasurable

theorem cylinder_measurable {n : ℕ} (v : IndexWord (fun i : Fin n => K i.val / 2)) :
    MeasurableSet {x : BitPath K | ∀ i : Fin n, x i = v i} := by
  rw [Set.setOf_forall]
  apply MeasurableSet.iInter
  intro i
  have proj : Measurable (fun x : BitPath K => x i.val) := measurable_pi_apply _
  exact proj (measurableSet_singleton (v i))

private theorem cylinder_bound (hk : ∀ j, 2 ≤ K j) {n : ℕ}
    (v : IndexWord (fun i : Fin n => K i.val / 2)) :
    (indexLaw hk).real {x : BitPath K | ∀ i : Fin n, x i = v i} ≤ (population K n)⁻¹ := by
  have meas := cylinder_measurable v
  rw [measureReal_def, indexLaw, Measure.map_apply (digits_measurable hk) meas,
    Measure.restrict_apply ((digits_measurable hk) meas)]
  refine (ENNReal.toReal_mono ENNReal.ofReal_ne_top ((Real.volume_le_diam _).trans
    (Metric.ediam_le_of_forall_dist_le (C := 1 / population K n) ?_))).trans_eq ?_
  · rintro x ⟨hx,tx⟩ y ⟨hy,ty⟩
    rw [Real.dist_eq]
    exact source_close hk ⟨x,tx⟩ ⟨y,ty⟩ n fun i hi =>
      (hx ⟨i,hi⟩).trans (hy ⟨i,hi⟩).symm

  · rw [ENNReal.toReal_ofReal (one_div_pos.mpr (population_pos hk n)).le, one_div]

/-- Prefix fibers are disjoint and cover the path space. Since each
has mass at most reciprocal cardinality, equality holds everywhere. -/
theorem index_uniform (hk : ∀ j, 2 ≤ K j) (n : ℕ)
    (v : IndexWord (fun i : Fin n => K i.val / 2)) :
    (indexLaw hk).real {x : BitPath K | ∀ i : Fin n, x i = v i} =
      (wordMass (fun i => K i / 2) n)⁻¹ := by
  let W := IndexWord (fun i : Fin n => K i.val / 2)
  let cell := fun w : W => {x : BitPath K | ∀ i : Fin n, x i = w i}
  have disj : Pairwise (Function.onFun Disjoint cell) := by
    intro v w ne
    apply Set.disjoint_left.mpr
    exact fun _ hv hw => ne (funext fun i => (hv i).symm.trans (hw i))
  have cover : (⋃ w, cell w) = Set.univ := by
    apply Set.eq_univ_of_forall
    exact fun x => Set.mem_iUnion.mpr ⟨fun i => x i, fun _ => rfl⟩
  have count : (Fintype.card W : ℝ) = population K n := by
    simp only [W, IndexWord, Fintype.card_pi, Fintype.card_fin, population]
    rw [Fin.prod_univ_eq_prod_range (fun i => K i / 2)]
  have sum : (∑ w, (indexLaw hk).real (cell w)) = ∑ _w : W, (population K n)⁻¹ := by
    rw [← measureReal_iUnion_fintype disj cylinder_measurable, cover, measureReal_univ_eq_one,
      sum_const, card_univ, nsmul_eq_mul, count, mul_inv_cancel₀ (population_pos hk n).ne']
  have mass : wordMass (fun i => K i / 2) n = population K n := by
    rw [wordMass, population, Nat.cast_prod]
    exact Fin.prod_univ_eq_prod_range (fun i => ((K i / 2:ℕ):ℝ)) n
  rw [mass]
  exact (sum_eq_sum_iff_of_le (fun w _ => cylinder_bound hk w)).mp sum v (mem_univ _)

theorem exists_index_law (hk : ∀ j, 2 ≤ K j) :
    ∃ ν : Measure (BitPath K), IsProbabilityMeasure ν ∧
      ∀ (n : ℕ) (v : IndexWord (fun i : Fin n => K i.val / 2)),
        ν.real {x : BitPath K | ∀ i : Fin n, x i = v i} =
          (wordMass (fun i => K i / 2) n)⁻¹ :=
  ⟨indexLaw hk, inferInstance, index_uniform hk⟩

#print axioms exists_index_law
end
end Crease.Transfer
