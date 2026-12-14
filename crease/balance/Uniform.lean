import Address
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-! The finite index selected by the address parameter has uniform law. -/
namespace Crease.Balance
open MeasureTheory Set
noncomputable section

theorem slot_measurable {N : ℕ} (h : 0 < N) : Measurable (slot N h) := by
  apply Monotone.measurable
  intro x y hxy
  exact min_le_min (Nat.floor_mono (mul_le_mul_of_nonneg_left hxy (Nat.cast_nonneg N))) le_rfl

/-- The half-open convention assigns every rational cut i/N to its right index. -/
theorem slot_fiber {N : ℕ} (h : 0 < N) (i : Fin N) :
    Ico (0:ℝ) 1 ∩ (slot N h ⁻¹' {i}) =
      Ico ((i.val:ℝ) / N) (((i.val:ℝ) + 1) / N) := by
  have hp : 0 < (N:ℝ) := by exact_mod_cast h
  ext y
  simp only [mem_inter_iff, mem_preimage, mem_singleton_iff, mem_Ico,
    div_le_iff₀ hp, lt_div_iff₀ hp, mul_comm y (N:ℝ)]
  have eq (hy : y ∈ Ico (0:ℝ) 1) :
      slot N h y = i ↔ (i.val:ℝ) ≤ N * y ∧ (N:ℝ) * y < i.val + 1 := by
    rw [Fin.ext_iff, slot_val h hy, Nat.floor_eq_iff (mul_nonneg hp.le hy.1)]
  refine ⟨fun ⟨hy, hi⟩ => (eq hy).mp hi, fun hi => ?_⟩
  have hy : y ∈ Ico (0:ℝ) 1 := by
    have he : (i.val:ℝ) + 1 ≤ N := by exact_mod_cast i.isLt
    exact ⟨nonneg_of_mul_nonneg_right ((Nat.cast_nonneg i.val).trans hi.1) hp,
      lt_of_mul_lt_mul_left (by rw [mul_one]; exact hi.2.trans_le he) hp.le⟩
  exact ⟨hy, (eq hy).mpr hi⟩

/-- Every index has the same Lebesgue mass, regardless of its geometric label. -/
theorem slot_volume {N : ℕ} (h : 0 < N) (i : Fin N) :
    volume.real (Ico (0:ℝ) 1 ∩ (slot N h ⁻¹' {i})) = 1 / N := by
  rw [slot_fiber, Real.volume_real_Ico, ← sub_div, add_sub_cancel_left, max_eq_left (by positivity)]

/-- A complex observable of the index integrates to its arithmetic mean. -/
theorem slot_integral {N : ℕ} (h : 0 < N) (g : Fin N → ℂ) :
    (∫ y in Ico (0:ℝ) 1, g (slot N h y)) = (∑ i, g i) / N := by
  let piece (i : Fin N) := (Ico (0:ℝ) 1 ∩ (slot N h ⁻¹' {i})).indicator (fun _ => g i)
  have split : (Ico (0:ℝ) 1).indicator (fun y => g (slot N h y)) =
      fun y => ∑ i, piece i y := by
    funext y
    rw [Finset.sum_eq_single (slot N h y)]
    · simp [piece, indicator]
    · intro i _ hi
      simp [piece, indicator, Ne.symm hi]
    · simp
  have int (i : Fin N) : Integrable (piece i) := by
    unfold piece
    rw [slot_fiber]
    apply IntegrableOn.integrable_indicator _ measurableSet_Ico
    rw [integrableOn_const, Real.volume_Ico]
    exact Or.inr ENNReal.ofReal_lt_top
  rw [← integral_indicator measurableSet_Ico, split,
    integral_finset_sum _ (fun i _ => int i), Finset.sum_div]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  unfold piece
  have hs : MeasurableSet (Ico (0:ℝ) 1 ∩ (slot N h ⁻¹' {i})) := by
    rw [slot_fiber]
    exact measurableSet_Ico
  rw [integral_indicator_const _ hs, slot_volume, Complex.real_smul, Complex.ofReal_div,
    Complex.ofReal_one, Complex.ofReal_natCast]
  ring

#print axioms slot_measurable
#print axioms slot_integral
end
end Crease.Balance
