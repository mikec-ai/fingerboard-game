import Receiver
import ReceiverLimit

/-! Ordinary code growth, exact Hausdorff dimension and one
probability law attaining every subcritical Fourier decay power. -/
namespace Crease.Balance
open Filter Set MeasureTheory
noncomputable section
variable {h : ℕ} {w : Fin h → ℝ} {D : ℝ}

/-- An alphabet that pays for arbitrarily large dilations must itself
use arbitrarily many labels, hence arbitrarily large widths. -/
theorem codes_frequent (codes : ∀ d : ℝ, 0 < d → d < D → ∀ R : ℕ, 0 < R →
      ∃ N K : ℕ, 0 < N ∧ 0 < K ∧
        (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
        ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^D) :
    FrequentCodes w D := by
  intro d hd hd' T
  have large : Tendsto (fun n : ℕ => (n:ℝ)^d) atTop atTop :=
    (tendsto_rpow_atTop hd).comp tendsto_natCast_atTop_atTop
  obtain ⟨R,hR,lower⟩ := ((eventually_gt_atTop 0).and
    (large.eventually (eventually_ge_atTop (T:ℝ)))).exists
  obtain ⟨N,K,hN,hK,⟨b,hb⟩,gain,_⟩ := codes d hd hd' R hR
  have rich (m : ℕ) (le : m ≤ R*N) : (m:ℝ)^d < K :=
    (Real.rpow_le_rpow (Nat.cast_nonneg _) (Nat.cast_le.mpr le) hd.le).trans_lt gain
  have tk : T ≤ K := Nat.cast_le.mp (lower.trans (rich R (Nat.le_mul_of_pos_right R hN)).le)
  have kn : K ≤ N := by simpa using Fintype.card_le_of_injective b b.injective
  exact ⟨N,K,tk.trans kn,hN,hK,⟨b,hb⟩,rich N (Nat.le_mul_of_pos_left N hR)⟩

theorem exponent_lower (freq : FrequentCodes w D) : D ≤ codeExponent w := by
  by_contra! gap
  obtain ⟨d,hd,hd'⟩ := exists_between gap
  have pos := (code_exponent_range w).1.trans_lt hd
  obtain ⟨N,high,⟨K,_,⟨b,hb⟩,win⟩,large⟩ :=
    (((code_limit w).eventually (gt_mem_nhds hd)).and
      ((eventual_codes freq d pos hd').and (eventually_gt_atTop 1))).exists
  have size : (N:ℝ)^d < codeCount w N := win.trans_le (Nat.cast_le.mpr (codeCount_max b hb))
  have pn : 1 < (N:ℝ) := Nat.one_lt_cast.mpr large
  have lower := Real.log_lt_log (Real.rpow_pos_of_pos (zero_lt_one.trans pn) d) size
  rw [Real.log_rpow (zero_lt_one.trans pn)] at lower
  exact (not_lt_of_ge high.le) ((lt_div_iff₀ (Real.log_pos pn)).mpr lower)

/-- Count the padded mask, which is strictly below the critical power.
The padding can be paid before choosing the alphabet. -/
theorem exponent_upper (hh : 2 ≤ h) : codeExponent w ≤ 1 / (h:ℝ) := by
  by_contra! over
  obtain ⟨R,hR,pad⟩ := pad_receiver w
  obtain ⟨N,K,pos,hK,⟨b,sep⟩,gain⟩ :=
    frequent_pad (frequent_exponent w) _ (by positivity) over R hR
  obtain ⟨m,base,card,safe⟩ := pad pos hK b sep
  have lim := paired_cap safe (by omega)
  rw [base,card] at lim
  exact not_le_of_gt gain lim

theorem independent_exponent (hh : 2 ≤ h) (ind : IntegerIndependent w) :
    codeExponent w = 1 / (h:ℝ) :=
  le_antisymm (exponent_upper hh) (exponent_lower (codes_frequent (independent_codes hh ind)))

theorem zero_receiver (w : Fin h → ℝ) : HasReceiver w 0 := by
  refine ⟨{0}, Measure.dirac 0, isCompact_singleton, singleton_subset_iff.mpr
    ⟨le_rfl,zero_le_one⟩, ⟨inferInstance, ?_, ?_⟩, ?_, by simp, ?_⟩
  · simp
  · intro x hx r hr
    rw [Set.mem_singleton_iff] at hx
    subst x
    simp [Measure.dirac_apply_of_mem, Metric.mem_ball_self hr]
  · intro x y hx hy _
    exact funext fun i => (Set.mem_singleton_iff.mp (hx i)).trans
      (Set.mem_singleton_iff.mp (hy i)).symm
  · intro t ht gap
    linarith

/-- The limit of the optimal unit-separated integer code exponents is
attained by a compact receiver, including at zero. -/
theorem code_transfer (w : Fin h → ℝ) : HasReceiver w (codeExponent w) := by
  rcases (code_exponent_range w).1.eq_or_lt with zero|pos
  · exact zero ▸ zero_receiver w
  exact receiver_of_codes pos (code_exponent_range w).2 (frequent_capped (frequent_exponent w))

#print axioms independent_exponent
#print axioms code_transfer
end
end Crease.Balance
