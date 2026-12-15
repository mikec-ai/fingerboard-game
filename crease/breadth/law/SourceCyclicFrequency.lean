import SourceStationary
import SourceCyclicTables

/-! At most k cyclic windows cross the boundary. This gives the true
source input marginal almost surely, uniformly over proposed outputs. -/
namespace Crease.Entropy.Breadth
open Crease.Law
open Filter MeasureTheory Real Finset Topology
noncomputable section
variable {n k d : ℕ}

private theorem agreement (e : k ≤ n) (x : Ω) (j : Fin n) (h : j.val + k ≤ n) :
    Pool.cyclicWindow e (pref n x) j = pref k (shift^[j.val] x) := by
  funext i
  change x (j + Fin.castLE e i).val = shift^[j.val] x i.val
  rw [orbit_index, Fin.val_add, Fin.coe_castLE,Nat.mod_eq_of_lt (by omega)]

private theorem wrap_bound (e : k ≤ n) (x : Ω) (a : Word k) :
    |Pool.Count.count (Pool.cyclicWindow e (pref n x)) a -
      ∑ j ∈ range n, ({z | pref k z = a} : Set Ω).indicator
        (fun _ => (1:ℝ)) (shift^[j] x)| ≤ k := by
  let f := fun j => Pool.cyclicWindow e (pref n x) j
  let g := fun j : ℕ => ({z | pref k z = a} : Set Ω).indicator
    (fun _ => (1:ℝ)) (shift^[j] x)
  let s := univ.filter fun j : Fin n => n < j.val+k
  have small : s.card ≤ k := by
    rw [← card_range k]
    apply card_le_card_of_injOn (fun j => n-1-j.val)
    · intro j hj
      have h := (mem_filter.mp hj).2
      exact mem_range.mpr (by omega)
    intro i _ j _ h
    apply Fin.ext
    change n-1-i.val = n-1-j.val at h
    omega
  have cnt : Pool.Count.count f a = ∑ j, if f j = a then (1:ℝ) else 0 := by
    rw [← sum_filter,sum_const,nsmul_eq_mul,mul_one]
    rfl
  change |Pool.Count.count f a - ∑ j ∈ range n, g j| ≤ _
  rw [cnt,sum_range,← sum_sub_distrib]
  have sub : ∑ j ∈ s, ((if f j = a then (1:ℝ) else 0) - g j.val) =
      ∑ j, ((if f j = a then (1:ℝ) else 0) - g j.val) := by
    apply sum_subset (subset_univ _)
    intro j _ hj
    have h : j.val+k ≤ n := le_of_not_gt fun h => hj (mem_filter.mpr ⟨mem_univ _,h⟩)
    simp [f,agreement e x j h,g,Set.indicator]
  rw [← sub]
  apply (abs_sum_le_sum_abs _ _).trans
  have bound (j : Fin n) (_ : j ∈ s) : |(if f j = a then (1:ℝ) else 0) - g j.val| ≤ 1 := by
    unfold g Set.indicator
    split <;> split <;> norm_num
  apply (sum_le_sum bound).trans
  simpa using (Nat.cast_le.mpr small : (s.card:ℝ) ≤ k)

lemma cyclic_row (hk : 0 < k) (e : k ≤ n) (x y : Word n) (a : Word k) :
    (CyclicTable.observe hk e x y).law.p a = Pool.Count.count (Pool.cyclicWindow e x) a / n := by
  have hs := CyclicTable.observed hk e x y
  have hp : (0:ℝ) < n := Nat.cast_pos.mpr (hk.trans_le e)
  rw [eq_div_iff hp.ne',mul_comm,← (CyclicTable.observe hk e x y).joint.rows a,
    mul_sum,← Pool.Count.count_sum _ (Pool.cyclicWindow e y)]
  exact sum_congr rfl fun b _ => (hs a b).symm

theorem cyclic_frequency (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (hk : 0 < k) (a : Word k) :
    ∀ᵐ x ∂μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Word n,
      |(CyclicTable.observe hk e (pref n x) y).law.p a - prob μ k a| < δ := by
  filter_upwards [frequency hμ (measurable_cylinder k a)] with x limit δ pos
  have hδ : 0 < δ/2 := by positivity
  filter_upwards [(tendsto_const_div_atTop_nhds_zero_nat (k:ℝ)).eventually_lt_const hδ,
    Metric.tendsto_nhds.mp limit _ hδ] with n small close e y
  let v := ∑ j ∈ range n, ({z | pref k z = a} : Set Ω).indicator
    (fun _ => (1:ℝ)) (shift^[j] x)
  rw [cyclic_row]
  rw [← Real.dist_eq]
  apply (dist_triangle _ (v / n) _).trans_lt
  have left : dist (Pool.Count.count (Pool.cyclicWindow e (pref n x)) a / n) (v / n) < δ/2 := by
    rw [Real.dist_eq,← sub_div,abs_div,abs_of_nonneg (Nat.cast_nonneg n : (0:ℝ) ≤ n)]
    exact lt_of_le_of_lt (div_le_div_of_nonneg_right (wrap_bound e x a) (Nat.cast_nonneg _)) small
  exact (add_lt_add left close).trans_eq (add_halves δ)

theorem profile_close (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hk : 0 < k) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n,
      ∀ i a, |(observed hk e x y i).law.p a - (streams μ k i).p a| < δ := by
  have all := ae_all_iff.mpr fun i => (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually
    (ae_all_iff.mpr (cyclic_frequency _ (hμ i) hk))
  filter_upwards [all] with x lim δ pos
  filter_upwards [eventually_all.mpr fun i => eventually_all.mpr fun a =>
    lim i a δ pos] with n step e y i a
  exact step i a e (y i)

#print axioms profile_close
end
end Crease.Entropy.Breadth
