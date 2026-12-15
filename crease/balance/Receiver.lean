import WordProjection
import Schedule
import ScheduleDim
import ReceiverRate
import QuadraticAlphabet

/-! A single compact, uniquely decodable carrier. The loss in minimum
distance between integer readings can be arbitrarily bad as word radix
increases. Choose radix first, pay for that loss, then increase length. -/
namespace Crease.Balance
open MeasureTheory Set
noncomputable section
variable {h : ℕ} {w : Fin h → ℝ} {D : ℝ}

/-- A single set and measure, with all strictly subcritical powers.
No analytic converse is included in this definition. -/
def HasReceiver (w : Fin h → ℝ) (D : ℝ) : Prop :=
  ∃ E : Set ℝ, ∃ μ : Measure ℝ, IsCompact E ∧ E ⊆ Icc (0:ℝ) 1 ∧
    Carries E μ ∧ UniqueReading w E ∧ dimH E = ENNReal.ofReal D ∧
    ∀ t : ℝ, 0 ≤ t → 2*t < D → PowerDecay μ t

/-- It suffices to beat each smaller exponent after a fixed overhead,
while capping each mask at D. -/
theorem receiver_of_codes (hD : 0 < D) (upper : D ≤ 1)
    (codes : ∀ d : ℝ, 0 < d → d < D → ∀ R : ℕ, 0 < R →
      ∃ N K : ℕ, 0 < N ∧ 0 < K ∧
        (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
        ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^D) :
    HasReceiver w D := by
  obtain ⟨R,hR,pad⟩ := pad_receiver w
  let good := fun m : Mask => PairedSafe w m ∧ (m.K:ℝ) ≤ (m.M:ℝ)^D
  have avail : ∀ d : ℝ, 0 < d → d < D → ∃ m : Mask, good m ∧ (m.M:ℝ)^d < m.K := by
    intro d hd hd'
    obtain ⟨N,K,hN,hK,⟨b,sep⟩,gain,cap⟩ := codes d hd hd' R hR
    obtain ⟨m,hm,hk,safe⟩ := pad hN hK b sep
    exact ⟨m,⟨safe,by rw [hm,hk]; exact cap⟩,by rw [hm,hk]; exact gain⟩
  obtain ⟨masks,valid,growth⟩ := schedule_masks good hD avail
  obtain ⟨a,start,step,compact,unit,law,unique,decay⟩ :=
    paired_tower_levels upper (fun n => (valid n).1) growth
  have size := scheduled_dimension hD (fun n => (valid n).2) a start step (growth a start step)
  exact ⟨limitSet a,pathLaw a,compact,unit,law,unique,size,decay⟩

theorem independent_codes (hh : 2 ≤ h) (ind : IntegerIndependent w)
    (d : ℝ) (hd : 0 < d) (hd' : d < 1 / (h:ℝ)) (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧
      (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
      ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^(1 / (h:ℝ)) := by
  obtain ⟨k,hk,chooseLength⟩ := receiver_rate hh hd hd'
  obtain ⟨L,hL,alphabet⟩ := projected_alphabet ind hh hk
  obtain ⟨n,hn,rate⟩ := chooseLength L R hL hR
  exact ⟨_,_,by positivity,by positivity,alphabet n hn,rate⟩

/-- All rationally independent coefficients, with no Diophantine bounds.
One compact subset of the unit interval attains dimension 1/h. -/
theorem independent_receiver (hh : 2 ≤ h) (ind : IntegerIndependent w) :
    HasReceiver w (1 / (h:ℝ)) := by
  have pos : 0 < (h:ℝ) := by positivity
  exact receiver_of_codes (by positivity)
    ((div_le_one pos).mpr (Nat.one_le_cast.mpr (by omega))) (independent_codes hh ind)

/-- The pilot readout, with an independent, explicit quadratic-width alphabet. -/
theorem quadratic_receiver : HasReceiver sqrtWeights (1 / 2) := by
  refine receiver_of_codes (by norm_num) (by norm_num) ?_
  intro d hd hd' R hR
  obtain ⟨q,hq,rate⟩ := sqrt_many d hd hd' R hR
  refine ⟨4*q^2,q,by positivity,by omega,sqrt_alphabet q hq,rate,?_⟩
  rw [one_div, Real.le_rpow_inv_iff_of_pos (by positivity) (by positivity) (by norm_num)]
  norm_cast
  exact (show q^2 ≤ 4*q^2 by omega).trans (Nat.le_mul_of_pos_left _ hR)

#print axioms receiver_of_codes
#print axioms independent_receiver
#print axioms quadratic_receiver
end
end Crease.Balance
