import PoolBookSlack

/-! One integer fee pays both total charges after rounding. Information
rounds once per lane. The weight sum is rounded only after pooling. -/
namespace Crease.Law.Oracle
open Pool Finset Filter
noncomputable section
variable {d k K : ℕ} {c D b : ℝ} {P : Fin d → Source k}

private lemma scaled_total (u : Fin d → ℝ) (hd : 1 ≤ d) (hk : 0 < k) (K : ℕ) :
    ∑ i, u i*K/k = (K*d:ℕ) * (avg u / k) := by
  simp only [div_eq_mul_inv,← sum_mul,Nat.cast_mul,avg]
  have pd : (0:ℝ) < d := by positivity
  have pk : (0:ℝ) < k := by positivity
  field_simp
  ring

private lemma growing (hd : 1 ≤ d) :
    Tendsto (fun K : ℕ => ((K*d:ℕ):ℝ)) atTop atTop :=
  tendsto_natCast_atTop_atTop.comp (tendsto_atTop_mono
    (fun K : ℕ => Nat.le_mul_of_pos_right K hd) tendsto_id)

private lemma above (hd : 1 ≤ d) {a b : ℝ} (h : a < b) (u : ℝ) :
    ∀ᶠ K : ℕ in atTop, (K*d:ℕ) * a + u < (K*d:ℕ) * b := by
  filter_upwards [(growing hd).eventually_gt_atTop (u/(b-a))] with K hK
  linarith [(div_lt_iff₀ (sub_pos.mpr h)).mp hK]

theorem Allowances.scale (A : Allowances P c D b) (hd : 1 ≤ d) (hk : 0 < k) (hc : 0 < c) :
    ∀ᶠ K : ℕ in atTop, ∃ m : ℕ,
      (∑ i, ⌈A.I i*K/k⌉₊) ≤ m ∧
      (∑ i, A.R i*K/k) ≤ c*m ∧
      (m:ℝ) < (K*d:ℕ)*b := by
  have load : avg A.R / k / c < b := (div_lt_iff₀' hc).mpr A.load_rate
  filter_upwards [above hd A.info_rate d,above hd load 1] with K hi hr
  let p (i : Fin d) := ⌈A.I i*K/k⌉₊
  let q := (∑ i, A.R i*K/k)/c
  let m := max (∑ i, p i) ⌈q⌉₊
  have pay : (∑ i, A.R i*K/k) ≤ c*m :=
    (div_le_iff₀' hc).mp ((Nat.le_ceil q).trans (Nat.cast_le.mpr (le_max_right _ _)))
  refine ⟨m,le_max_left _ _,pay,?_⟩
  unfold m; rw [Nat.cast_max]
  apply max_lt
  · have bound (i : Fin d) (_ : i ∈ univ) : (p i:ℝ) ≤ A.I i*K/k + 1 := by
      have nn := (info_nn _).trans (A.info_lt i).le
      exact (Nat.ceil_lt_add_one (by positivity : 0 ≤ A.I i*K/k)).le
    rw [Nat.cast_sum]
    apply lt_of_le_of_lt (sum_le_sum bound)
    rw [sum_add_distrib,scaled_total A.I hd hk,sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,mul_one]
    exact hi
  have nn (i : Fin d) : 0 ≤ A.R i := (load_nn _).trans (A.load_lt i).le
  have qn : 0 ≤ q := div_nonneg (sum_nonneg fun i _ =>
    div_nonneg (mul_nonneg (nn _) (Nat.cast_nonneg _)) (Nat.cast_nonneg _)) hc.le
  apply (Nat.ceil_lt_add_one qn).trans
  rw [show q = (K*d:ℕ) * (avg A.R / k / c) by
    unfold q; rw [scaled_total A.R hd hk, mul_div_assoc]]
  exact hr

end
end Crease.Law.Oracle
