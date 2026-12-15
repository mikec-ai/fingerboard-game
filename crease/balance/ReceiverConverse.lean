import ReceiverAverage
import ReceiverPeak
import ReceiverTail

/-! A finite-window argument for the sharp obstruction. Unique decoding
forces a large correlation at every modulation, while summability permits
one modulation at which every window has small correlation. -/
namespace Crease.Balance
open MeasureTheory
noncomputable section
variable {h : ℕ} {w : Fin h → ℝ} {μ : Measure ℝ} {E : Set ℝ}

theorem no_compact_reading (hh : 2 ≤ h) (nz : ∀ i, w i ≠ 0)
    (compact : IsCompact E) (law : IsProbabilityMeasure μ ∧ μ Eᶜ = 0)
    (powers : ∀ b : ℝ, b ≠ 0 → Summable fun k : ℤ => ‖transform μ (b*(k:ℝ))‖^(2*h)) :
    ¬ UniqueReading w E := by
  intro unique
  let l : Fin h := ⟨0, by omega⟩
  obtain ⟨a,ha,test⟩ := receiver_peak compact unique l
  let b := fun k => a * w k
  obtain ⟨T,tail⟩ := receiver_power_tail hh powers b (fun k => mul_ne_zero ha (nz k)) l
  obtain ⟨N,pos,pointwise⟩ := test T
  exact not_le_of_gt (tail N pos) (receiver_average law b l T pointwise)

theorem decay_forces_powers {t : ℝ} (hh : 2 ≤ h) (decay : PowerDecay μ t)
    (ht : 1 / (h:ℝ) < 2*t) :
    ∀ b : ℝ, b ≠ 0 → Summable fun k : ℤ => ‖transform μ (b*(k:ℝ))‖^(2*h) := by
  have hpos : 0 < (h:ℝ) := by positivity
  have tpos : 0 ≤ t := by linarith [div_pos zero_lt_one hpos]
  have hp : 1 < t * ((2*h:ℕ):ℝ) := by
    push_cast
    linarith only [(div_lt_iff₀ hpos).mp ht]
  exact fun _ ha => sampled_power_summable decay tpos hp ha

theorem compact_receiver_cap (hh : 2 ≤ h) (nz : ∀ i, w i ≠ 0)
    (compact : IsCompact E) (law : IsProbabilityMeasure μ ∧ μ Eᶜ = 0)
    (unique : UniqueReading w E) {t : ℝ} (decay : PowerDecay μ t) :
    2*t ≤ 1 / (h:ℝ) :=
  le_of_not_gt fun ht =>
    no_compact_reading hh nz compact law (decay_forces_powers hh decay ht) unique

#print axioms no_compact_reading
#print axioms compact_receiver_cap
end
end Crease.Balance
