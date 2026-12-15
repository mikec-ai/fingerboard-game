import SourceStationary
import PoolSharp
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Constructions.ProjectiveFamilyContent
import Mathlib.MeasureTheory.OuterMeasure.OfAddContent

/-!
An actual one-sided fair binary source. The projective-family argument
specializes Mathlib.Probability.ProductMeasure (Etienne Marion, 2025,
Apache 2.0) to a finite discrete alphabet. Countable additivity here
follows directly from compactness, since every cylinder is closed.
-/
namespace Crease.Entropy.Breadth
open Crease.Law MeasureTheory Filter Finset
open scoped Topology ENNReal
noncomputable section

namespace FairTape

def bit : Measure Bool :=
  (2:ℝ≥0∞)⁻¹ • Measure.dirac false + (2:ℝ≥0∞)⁻¹ • Measure.dirac true

instance : IsProbabilityMeasure bit := by
  constructor
  simp [bit,ENNReal.inv_two_add_inv_two]

theorem single (b : Bool) : bit {b} = 2⁻¹ := by
  cases b <;> simp [bit]

private def laws (s : Finset ℕ) : Measure (s → Bool) := Measure.pi fun _ => bit

private instance (s : Finset ℕ) : IsProbabilityMeasure (laws s) := by
  unfold laws
  infer_instance

private theorem consistent : IsProjectiveMeasureFamily (α:=fun _ : ℕ => Bool) laws := by
  intro I J h
  unfold laws
  refine Measure.pi_eq fun s ms => ?_
  have meas : MeasurableSet (Set.univ.pi s) := MeasurableSet.univ_pi ms
  simp_rw [Measure.map_apply (measurable_restrict₂ (X:=fun _ => Bool) h) meas, restrict₂_preimage (π:=fun _ => Bool) h,
    Measure.pi_pi,prod_eq_prod_extend]
  refine (prod_subset_one_on_sdiff h (fun x hx => ?_) (fun x hx => ?_)).symm
  · rw [Function.extend_val_apply (mem_sdiff.1 hx).1,dif_neg (mem_sdiff.1 hx).2,measure_univ]
  · rw [Function.extend_val_apply hx,Function.extend_val_apply (h hx),dif_pos hx]

private def mass := projectiveFamilyContent consistent

private theorem closed {s : Set Ω} (hs : s ∈ measurableCylinders (fun _ : ℕ => Bool)) :
    IsClosed s := by
  obtain ⟨I,S,_,rfl⟩ := (mem_measurableCylinders _).mp hs
  exact (Set.toFinite S).isClosed.preimage
    (show Continuous (I.restrict (π:=fun _ => Bool)) from
      continuous_pi fun i => continuous_apply i.val)

private theorem sigma : mass.IsSigmaSubadditive := by
  refine isSigmaSubadditive_of_addContent_iUnion_eq_tsum
    isSetRing_measurableCylinders (fun f hf hU disj => ?_)
  refine addContent_iUnion_eq_sum_of_tendsto_zero isSetRing_measurableCylinders
    mass (fun _ _ => projectiveFamilyContent_ne_top consistent) ?_ hf hU disj
  intro s hs mono empty
  have last : ∃ n, s n = ∅ := by
    by_contra! h
    have meet := IsCompact.nonempty_iInter_of_sequence_nonempty_isCompact_isClosed
      s (fun i => mono (Nat.le_succ i)) h
      (closed (hs 0)).isCompact (fun i => closed (hs i))
    rw [empty] at meet
    exact Set.not_nonempty_empty meet
  obtain ⟨n,hn⟩ := last
  apply EventuallyEq.tendsto
  filter_upwards [eventually_ge_atTop n] with j hj
  have eq := Set.eq_empty_of_subset_empty (hn ▸ mono hj : s j ⊆ ∅)
  simp [eq]

def stream : Measure Ω :=
  mass.measure isSetSemiring_measurableCylinders generateFrom_measurableCylinders.ge sigma

theorem cylinder_mass (I : Finset ℕ) (s : Set (I → Bool)) (hs : MeasurableSet s) :
    stream (cylinder I s) = Measure.pi (fun _ : I => bit) s := by
  unfold stream
  rw [AddContent.measure_eq _ _ generateFrom_measurableCylinders.symm _
    (cylinder_mem_measurableCylinders _ _ hs)]
  exact projectiveFamilyContent_cylinder consistent hs

instance : IsProbabilityMeasure stream := by
  constructor
  rw [← cylinder_univ (∅ : Finset ℕ),cylinder_mass _ _ .univ, measure_univ]

theorem uniform (k : ℕ) : prefixLaw stream k = Pool.fair k := by
  have eq : prob stream k = (Pool.fair k).p := by
    funext w
    let g : ↥(range k) → Bool := fun i => w ⟨i.val,mem_range.mp i.property⟩
    have cond : {x | pref k x = w} = cylinder (α:=fun _ : ℕ => Bool) (range k) {g} := by
      ext x
      rw [Set.mem_setOf_eq,mem_cylinder,Set.mem_singleton_iff]
      constructor
      · intro h; subst w; rfl
      · intro h
        funext i
        exact congrFun h (⟨i.val,mem_range.mpr i.isLt⟩ : ↥(range k))
    unfold prob
    rw [measureReal_def,cond,cylinder_mass _ _ (measurableSet_singleton _),
      ← Set.univ_pi_singleton g,Measure.pi_pi]
    simp [single,Pool.fair]
  have ext (P Q : Pool.Source k) (h : P.p = Q.p) : P = Q := by
    cases P; cases Q; congr
  exact ext _ _ eq

end FairTape
end
end Crease.Entropy.Breadth
