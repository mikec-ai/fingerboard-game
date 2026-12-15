import ReceiverSeries

/-! A translated product of h sequences in ℓ^h has small total mass
after shifting just one coordinate. The bound holds simultaneously for
all finite windows. -/

namespace Crease.Balance
open MeasureTheory Finset
noncomputable section

variable {h : ℕ}

/-- Pay for a large multiplier on coordinate l by the h-th power of
that coordinate alone, leaving the other terms unchanged. -/
private theorem weighted_product (l : Fin h) (x : Fin h → ℝ) (hx : ∀ k, 0 ≤ x k)
    {L : ℝ} (hL : 0 < L) :
    L * (∏ k, x k) ≤ L^h * (x l)^h + ∑ k, (x k)^h := by
  let z := fun k => (if k = l then L else 1) * x k
  obtain ⟨i,hi,maxi⟩ := exists_max_image univ z ⟨l,mem_univ _⟩
  have nz (k) : 0 ≤ z k := by
    unfold z
    exact mul_nonneg (by split <;> positivity) (hx k)
  have total : 0 ≤ ∑ k, (x k)^h := sum_nonneg fun k _ => pow_nonneg (hx k) _
  calc
    L * (∏ k, x k) = ∏ k, z k := by
      simp only [z, prod_mul_distrib, prod_ite_eq', mem_univ, if_true]
    _ ≤ ∏ _ : Fin h, z i := Finset.prod_le_prod (fun k _ => nz k) maxi
    _ = (z i)^h := by simp
    _ ≤ _ := by
      by_cases eq : i = l
      · simp only [eq,z,if_true,mul_pow]
        exact le_add_of_nonneg_right total
      · simp only [z,if_neg eq,one_mul]
        exact (single_le_sum (f := fun k => (x k)^h)
          (fun k _ => pow_nonneg (hx k) _) hi).trans
            (le_add_of_nonneg_left (mul_nonneg (pow_nonneg hL.le _) (pow_nonneg (hx l) _)))

/-- Outside one finite set of indices of the l-th factor, the product
has small total mass even with independent reindexings of all factors. -/
private theorem small_subsum {f : Fin h → ℤ → ℝ}
    (posf : ∀ k z, 0 ≤ f k z) (hf : ∀ k, Summable fun z => (f k z)^h)
    {ε : ℝ} (pos : 0 < ε) (l : Fin h) :
    ∃ S : Finset ℤ, ∀ (s : Finset ℕ) (u : Fin h → ℕ → ℤ), (∀ k, Function.Injective (u k)) →
      (∀ i ∈ s, u l i ∉ S) → (∑ i ∈ s, ∏ k, f k (u k i)) < ε := by
  let B := ∑ k, ∑' z, (f k z)^h
  let L := (1 + B) / ε
  have nn : 0 ≤ B := sum_nonneg fun k _ => tsum_nonneg fun z => pow_nonneg (posf k z) _
  have hL : 0 < L := div_pos (by positivity) pos
  obtain ⟨S,cut⟩ := summable_iff_vanishing_norm.mp (hf l) (1/L^h) (by positivity)
  refine ⟨S,fun s u hu off => ?_⟩
  have left : (∑ i ∈ s, (f l (u l i))^h) < 1/L^h := by
    have disj : Disjoint (s.image (u l)) S := disjoint_left.mpr (by
      intro k hk
      obtain ⟨i,hi,rfl⟩ := mem_image.mp hk
      exact off i hi)
    have bound := cut _ disj
    rw [Real.norm_eq_abs, sum_image (hu l).injOn] at bound
    exact lt_of_le_of_lt (le_abs_self _) bound
  have right : (∑ i ∈ s, ∑ k, (f k (u k i))^h) ≤ B := by
    rw [sum_comm]
    refine sum_le_sum fun k _ => ?_
    have bound := (hf k).sum_le_tsum (s.image (u k)) fun z _ => pow_nonneg (posf k z) _
    rw [sum_image (hu k).injOn] at bound
    exact bound
  apply lt_of_mul_lt_mul_left _ hL.le
  rw [mul_sum]
  refine (sum_le_sum fun i _ =>
    weighted_product l (fun k => f k (u k i)) (fun k => posf _ _) hL).trans_lt ?_
  rw [sum_add_distrib, ← mul_sum, show L*ε = 1+B by exact div_mul_cancel₀ _ pos.ne']
  rw [div_eq_inv_mul] at left
  exact add_lt_add_of_lt_of_le ((lt_inv_mul_iff₀ (by positivity : 0 < L^h)).mp left) right

/-- Split the row according to a finite exceptional set for the translated
factor. A sufficiently large translation puts its exceptional indices
outside the exceptional set of a second factor. -/
theorem translated_rows (hh : 2 ≤ h) {f : Fin h → ℤ → ℝ}
    (posf : ∀ k z, 0 ≤ f k z) (hf : ∀ k, Summable fun z => (f k z)^h)
    {ε : ℝ} (pos : 0 < ε) (l : Fin h) :
    ∃ T : ℕ, ∀ (s : Finset ℕ) (j : ℕ),
      (∑ i ∈ s, ∏ k, f k ((i:ℤ)-j+(if k=l then (T:ℤ) else 0))) < ε := by
  haveI : Nontrivial (Fin h) := Fin.nontrivial_iff_two_le.mpr hh
  obtain ⟨r,ne⟩ := exists_ne l
  obtain ⟨U,cu⟩ := small_subsum posf hf (half_pos pos) l
  obtain ⟨V,cv⟩ := small_subsum posf hf (half_pos pos) r
  let T := U.sup Int.natAbs + V.sup Int.natAbs + 1
  refine ⟨T,fun s j => ?_⟩
  let u (k : Fin h) (i : ℕ) := (i:ℤ)-j+(if k=l then (T:ℤ) else 0)
  have hu (k) : Function.Injective (u k) := fun i m e => by unfold u at e; omega
  let p := fun i => u l i ∈ U
  have left := cu (s.filter (fun i => ¬p i)) u hu (fun _ hi => (mem_filter.mp hi).2)
  have right := cv (s.filter p) u hu (by
    intro i hi bad
    have b₁ := le_sup (f := Int.natAbs) (show u l i ∈ U from (mem_filter.mp hi).2)
    have b₂ := le_sup (f := Int.natAbs) bad
    simp only [u,T,if_true,if_neg ne,add_zero] at b₁ b₂
    omega)
  rw [← sum_filter_add_sum_filter_not s p]
  exact (add_lt_add right left).trans_eq (add_halves ε)

/-- Summability on every sampled lattice suffices. No pointwise power
estimate or compact support is required. -/
theorem receiver_power_tail {μ : Measure ℝ} (hh : 2 ≤ h)
    (powers : ∀ b : ℝ, b ≠ 0 → Summable fun k : ℤ => ‖transform μ (b*(k:ℝ))‖^(2*h))
    (b : Fin h → ℝ) (hb : ∀ k, b k ≠ 0) (l : Fin h) :
    ∃ T : ℕ, ∀ N : ℕ, 0 < N →
      (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
        ∏ k, ‖transform μ (b k * ((i:ℝ)-j+(if k=l then (T:ℝ) else 0)))‖^2) < (N:ℝ)/4 := by
  let f (k : Fin h) (z : ℤ) := ‖transform μ (b k * (z:ℝ))‖^2
  have hf (k) : Summable fun z => (f k z)^h := by
    simpa only [f, ← pow_mul] using powers _ (hb k)
  obtain ⟨T,bound⟩ := translated_rows hh (fun k z => sq_nonneg _) hf (by norm_num : (0:ℝ) < 1/4) l
  refine ⟨T,fun N pos => ?_⟩
  rw [sum_comm]
  have goal := sum_lt_sum_of_nonempty (show (range N).Nonempty from ⟨0,mem_range.mpr pos⟩)
    (fun j _ => bound (range N) j)
  simpa only [f,Int.cast_add,Int.cast_sub,Int.cast_natCast,Int.cast_ite,Int.cast_zero,
    sum_const,card_range,nsmul_eq_mul,mul_one_div] using goal

/-- One modulation works simultaneously for every finite window.
The required decay exponent is strictly greater than 1/(2h). -/
theorem receiver_tail {μ : Measure ℝ} {t : ℝ} (decay : PowerDecay μ t)
    (hh : 2 ≤ h) (ht : 1 / (h:ℝ) < 2*t) (b : Fin h → ℝ)
    (hb : ∀ k, b k ≠ 0) (l : Fin h) :
    ∃ T : ℕ, ∀ N : ℕ, 0 < N →
      (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
        ∏ k, ‖transform μ (b k * ((i:ℝ)-j+(if k=l then (T:ℝ) else 0)))‖^2) < (N:ℝ)/4 := by
  have hpos : 0 < (h:ℝ) := by positivity
  have tpos : 0 ≤ t := by linarith [div_pos zero_lt_one hpos]
  have hp : 1 < t * ((2*h:ℕ):ℝ) := by
    push_cast
    linarith only [(div_lt_iff₀ hpos).mp ht]
  exact receiver_power_tail hh (fun _ ha => sampled_power_summable decay tpos hp ha) b hb l

#print axioms receiver_power_tail
#print axioms receiver_tail
end
end Crease.Balance
