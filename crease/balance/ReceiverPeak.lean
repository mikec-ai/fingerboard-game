import Paired

/-! A compact set with unique ordered readings admits a peak test. For each
fixed modulation, the same sufficiently long Fejér sum works at all
input pairs of the compact set simultaneously. -/
namespace Crease.Balance
open Set
open scoped ComplexConjugate
noncomputable section

private theorem phase_zero {a r : ℝ} (ha : 0 < a) (small : |r| * a < 1)
    (eq : tone a r = 1) : r = 0 := by
  have near : |-(2 * Real.pi) * r * a| < 2 * Real.pi := by
    rw [abs_mul, abs_mul, abs_neg, abs_of_pos ha, abs_of_pos (by positivity : 0 < 2 * Real.pi),
      mul_assoc]
    exact mul_lt_of_lt_one_right (by positivity) small
  have re := congrArg Complex.re eq
  rw [tone, Complex.exp_ofReal_mul_I_re, Complex.one_re] at re
  have h := (Real.cos_eq_one_iff_of_lt_of_lt (abs_lt.mp near).1 (abs_lt.mp near).2).mp re
  exact (mul_eq_zero.mp ((mul_eq_zero.mp h).resolve_right ha.ne')).resolve_left
    (neg_ne_zero.mpr (by positivity))

variable {h : ℕ} {w : Fin h → ℝ}

/-- On the compact region of bad modulation, the base character is
uniformly separated from 1. The scale a is independent of modulation. -/
private theorem peak_gap {E : Set ℝ} (compact : IsCompact E)
    (unique : UniqueReading w E) (l : Fin h) :
    ∃ a : ℝ, a ≠ 0 ∧ ∀ T : ℕ, ∃ δ : ℝ, 0 < δ ∧
      ∀ x u : Fin h → ℝ, (∀ k, x k ∈ E) → (∀ k, u k ∈ E) →
        (tone (a*w l*T) (x l-u l)).re ≤ 1/2 →
          δ ≤ ‖tone a (∑ k, w k * (x k-u k)) - 1‖ := by
  let B := {x : Fin h → ℝ | ∀ k, x k ∈ E}
  have hB : IsCompact B :=
    isCompact_pi_infinite (s := fun _ : Fin h => E) fun _ => compact
  let K := B ×ˢ B
  have hK : IsCompact K := hB.prod hB
  let r (p : (Fin h → ℝ) × (Fin h → ℝ)) := ∑ k, w k * (p.1 k-p.2 k)
  have cr : Continuous r := by dsimp [r]; fun_prop
  obtain ⟨C,hC⟩ := hK.exists_bound_of_continuousOn cr.continuousOn
  let a := (|C|+1)⁻¹
  have ha : 0 < a := by unfold a; positivity
  refine ⟨a,ha.ne',?_⟩
  intro T
  let b (p : (Fin h → ℝ) × (Fin h → ℝ)) := (tone (a*w l*T) (p.1 l-p.2 l)).re
  have cb : Continuous b := by dsimp [b,tone]; fun_prop
  let g (p : (Fin h → ℝ) × (Fin h → ℝ)) := ‖tone a (r p) - 1‖
  have cg : Continuous g :=
    (((tone_continuous a).comp cr).sub continuous_const).norm
  have bad := hK.inter_right (isClosed_le cb (continuous_const (y := (1/2:ℝ))))
  have pos : ∀ p ∈ K ∩ {p | b p ≤ 1/2}, 0 < g p := by
    rintro ⟨x,u⟩ ⟨m,hb⟩
    apply norm_pos_iff.mpr
    intro hz
    have sm : |r (x,u)| * a < 1 := by
      rw [show a = (|C|+1)⁻¹ from rfl, ← div_eq_mul_inv, div_lt_one (by positivity)]
      have h := hC (x,u) m
      rw [Real.norm_eq_abs] at h
      linarith [le_abs_self C]
    have zero := phase_zero ha sm (sub_eq_zero.mp hz)
    simp only [r, mul_sub, Finset.sum_sub_distrib, sub_eq_zero] at zero
    have xu := unique x u m.1 m.2 zero
    change (tone (a*w l*T) (x l-u l)).re ≤ 1 / 2 at hb
    rw [xu, sub_self] at hb
    norm_num [tone] at hb
  obtain ⟨δ,hδ,all⟩ := bad.exists_forall_le' cg.continuousOn pos
  exact ⟨δ,hδ,fun x u hx hu h => all (x,u) ⟨⟨hx,hu⟩,h⟩⟩

/-- Combine the unmodulated coordinates into one phase. -/
private theorem peak_base (a : ℝ) (w v : Fin h → ℝ) (i j : ℕ) :
    (∏ k, tone (a*w k*((i:ℝ)-j)) (v k)) =
      tone a (∑ k, w k * v k)^i * conj (tone a (∑ k, w k * v k)^j) := by
  unfold tone
  rw [← Complex.exp_sum, ← Complex.exp_nat_mul, ← Complex.exp_nat_mul,
    ← Complex.exp_conj, map_mul, map_natCast, map_mul, Complex.conj_ofReal, Complex.conj_I,
    ← Complex.exp_add]
  congr 1
  push_cast
  simp only [Finset.mul_sum, Finset.sum_mul, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun k _ => ?_
  ring

private theorem peak_factor (a : ℝ) (w v : Fin h → ℝ) (l : Fin h) (i j T : ℕ) :
    (∏ k, tone (a*w k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0))) (v k)) =
      tone (a*w l*T) (v l) * (∏ k, tone (a*w k*((i:ℝ)-j)) (v k)) := by
  have split (k : Fin h) :
      tone (a*w k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0))) (v k) =
        (if k=l then tone (a*w k*T) (v k) else 1) * tone (a*w k*((i:ℝ)-j)) (v k) := by
    split
    · unfold tone
      rw [← Complex.exp_add]
      congr 1
      push_cast
      ring
    · rw [add_zero, one_mul]
  simp_rw [split]
  rw [Finset.prod_mul_distrib, Finset.prod_ite_eq', if_pos (Finset.mem_univ _)]

private theorem peak_sum (a : ℝ) (w v : Fin h → ℝ) (l : Fin h) (T N : ℕ) :
    (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      ((∏ k, tone (a*w k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0))) (v k)) -
       (1/2:ℂ) * (∏ k, tone (a*w k*((i:ℝ)-j)) (v k)))).re =
    ((tone (a*w l*T) (v l)).re - 1/2) *
      ‖∑ i ∈ Finset.range N, tone a (∑ k, w k * v k)^i‖^2 := by
  let z := tone a (∑ k, w k * v k)
  let S := ∑ i ∈ Finset.range N, z^i
  have eq : (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      ((∏ k, tone (a*w k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0))) (v k)) -
       (1/2:ℂ) * (∏ k, tone (a*w k*((i:ℝ)-j)) (v k)))) =
       (tone (a*w l*T) (v l) - 1/2) * (S * conj S) := by
    unfold S
    rw [map_sum, Finset.sum_mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [peak_factor, peak_base, sub_mul]
  rw [eq, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  rw [show (1/2:ℂ) = ((1/2:ℝ):ℂ) by norm_num, Complex.mul_re]
  simp only [Complex.sub_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero]
  rfl

private theorem peak_tail {z : ℂ} (hz : ‖z‖ = 1) {δ : ℝ} (pos : 0 < δ)
    (far : δ ≤ ‖z - 1‖) (N : ℕ) :
    ‖∑ i ∈ Finset.range N, z^i‖ ^ 2 ≤ (2/δ)^2 := by
  apply pow_le_pow_left₀ (norm_nonneg _)
  rw [le_div_iff₀ pos]
  refine (mul_le_mul_of_nonneg_left far (norm_nonneg _)).trans ?_
  rw [← norm_mul, geom_sum_mul]
  exact (norm_sub_le _ _).trans (by rw [norm_pow, hz, one_pow, norm_one]; norm_num)

/-- The modulated Fejér kernel dominates half the base kernel up to N/4
on the entire compact carrier. N may depend on the modulation T. -/
theorem receiver_peak {E : Set ℝ} (compact : IsCompact E)
    (unique : UniqueReading w E) (l : Fin h) :
    ∃ a : ℝ, a ≠ 0 ∧ ∀ T : ℕ, ∃ N : ℕ, 0 < N ∧
      ∀ x u : Fin h → ℝ, (∀ k, x k ∈ E) → (∀ k, u k ∈ E) →
      (N:ℝ)*(1/4) ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
        ((∏ k, tone (a*w k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0))) (x k-u k)) -
         (1/2:ℂ) * (∏ k, tone (a*w k*((i:ℝ)-j)) (x k-u k)))).re +
      (N:ℝ)*(1/2) := by
  obtain ⟨a,ha,modulate⟩ := peak_gap compact unique l
  refine ⟨a,ha,?_⟩
  intro T
  obtain ⟨δ,pos,away⟩ := modulate T
  obtain ⟨N,hN⟩ := exists_nat_gt (6 * (2/δ)^2)
  have hn : 0 < (N:ℝ) := lt_of_le_of_lt (by positivity) hN
  refine ⟨N,Nat.cast_pos.mp hn,?_⟩
  intro x u hx hu
  rw [peak_sum a w (fun k => x k-u k)]
  let z := tone a (∑ k, w k * (x k-u k))
  have nonneg := sq_nonneg ‖∑ i ∈ Finset.range N, z^i‖
  rcases le_total (1/2) (tone (a*w l*T) (x l-u l)).re with good|bad
  · linarith only [hn, mul_nonneg (sub_nonneg.mpr good) nonneg]
  · have far : δ ≤ ‖z - 1‖ := away x u hx hu bad
    have bound := peak_tail (tone_norm _ _) pos far N
    have re := (Complex.abs_re_le_norm (tone (a*w l*T) (x l-u l))).trans_eq (tone_norm _ _)
    have lower := mul_le_mul_of_nonneg_right (abs_le.mp re).1 nonneg
    linarith only [hN, bound, lower]

#print axioms receiver_peak
end
end Crease.Balance
