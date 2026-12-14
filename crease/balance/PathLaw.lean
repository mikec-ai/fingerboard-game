import Carrier
import Nesting
import Uniform

/-! Couple all depths by the same Lebesgue address. The sampling interval
excludes 1, but the image includes any closed endpoint attained in the limit. -/
namespace Crease.Balance
open MeasureTheory Set Filter
noncomputable section

def address (a : ℕ → Level) (y : ℝ) : ℝ := ⨆ n, left (a n) y

theorem left_measurable (a : Level) : Measurable (left a) :=
  (measurable_of_countable (fun i : Fin a.N => ((a.labels i).val:ℝ) / a.P)).comp
    (slot_measurable a.nonempty)

theorem address_measurable (a : ℕ → Level) : Measurable (address a) :=
  Measurable.iSup (fun n => left_measurable (a n))

def sourceLaw : Measure ℝ := volume.restrict (Ico (0:ℝ) 1)

instance source_probability : IsProbabilityMeasure sourceLaw where
  measure_univ := by simp [sourceLaw, Real.volume_Ico]

def pathLaw (a : ℕ → Level) : Measure ℝ := Measure.map (address a) sourceLaw

instance path_probability (a : ℕ → Level) : IsProbabilityMeasure (pathLaw a) :=
  isProbabilityMeasure_map (address_measurable a).aemeasurable (μ := sourceLaw)

variable {a : ℕ → Level} {masks : ℕ → Mask}
  (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f)
include step

/-- All the selected closed cells contain the supremum, with an explicit
distance bound. The assertion is pointwise, even at interior address cuts. -/
theorem address_inside (n : ℕ) (y : ℝ) (hy : y ∈ Ico (0:ℝ) 1) :
    address a y ∈ piece (a n) (slot (a n).N (a n).nonempty y) := by
  let l (k : ℕ) := left (a k) y
  let u (k : ℕ) := l k + 1 / ((a k).P:ℝ)
  have ordered (k : ℕ) : l k ≤ l (k+1) ∧ u (k+1) ≤ u k := by
    obtain ⟨f,h⟩ := step k
    unfold u l
    rw [h]
    exact nested _ _ f hy
  have ml : Monotone l := monotone_nat_of_le_succ (fun k => (ordered k).1)
  have mu : Antitone u := antitone_nat_of_succ_le (fun k => (ordered k).2)
  have localOrder (k : ℕ) : l k ≤ u k := le_add_of_nonneg_right (by positivity)
  have bound (k : ℕ) : l k ≤ u n := by
    rcases le_total k n with h|h
    · exact (ml h).trans (localOrder n)
    · exact (localOrder k).trans (mu h)
  have hb : BddAbove (range l) := ⟨u n, forall_mem_range.mpr bound⟩
  exact ⟨le_ciSup hb n, ciSup_le bound⟩

theorem path_concentrated : pathLaw a (limitSet a)ᶜ = 0 := by
  have mc := (closed_limitSet a).measurableSet.compl
  rw [pathLaw, Measure.map_apply (address_measurable a) mc, sourceLaw,
    Measure.restrict_apply ((address_measurable a) mc)]
  have empty : address a ⁻¹' (limitSet a)ᶜ ∩ Ico (0:ℝ) 1 = ∅ := by
    ext y
    constructor
    · intro h
      exact False.elim (h.1 (mem_iInter.mpr fun n =>
        mem_iUnion.mpr ⟨_, address_inside step n y h.2⟩))
    · exact fun h => False.elim h
  rw [empty, measure_empty]

#print axioms path_concentrated
end
end Crease.Balance
