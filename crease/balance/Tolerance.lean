import Avoid

/-! A scale-invariant spacing bound and an equality case. -/
namespace Crease.Balance

/-- One target must miss. The two signs of the residual give different
weights on the endpoint errors, but the sum of weights is the same. -/
theorem guaranteed_gap (m : Mask) (hs : delayedSafe m)
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f)
    (b r : ℝ) (_hr : 0 < r) :
    ∃ i : Fin 3, ∀ u ∈ limitSet a, r / (4 * (m.M:ℝ) - 2) ≤ |u - (b + i.val*r)| := by
  let D := 2 * (m.M:ℝ) - 1
  have hm : (2:ℝ) ≤ m.M := by exact_mod_cast m.base
  have hD : 1 < D := by unfold D; linarith
  have ht : 0 < 4 * (m.M:ℝ) - 2 := by linarith
  let t := r / (4 * (m.M:ℝ) - 2)
  have price : 2 * D * t = r := by
    rw [show 2*D = 4 * (m.M:ℝ) - 2 by unfold D; ring]
    exact mul_div_cancel₀ _ ht.ne'
  by_contra! bad
  obtain ⟨x,hx,px⟩ := bad 0
  obtain ⟨y,hy,py⟩ := bad 1
  obtain ⟨z,hz,pz⟩ := bad 2
  change |x - (b + ((0:Fin 3).val:ℝ) * r)| < t at px
  change |y - (b + ((1:Fin 3).val:ℝ) * r)| < t at py
  change |z - (b + ((2:Fin 3).val:ℝ) * r)| < t at pz
  norm_num [abs_lt] at px py pz
  have h : -(x-z) ≤ D * |x+z-2*y| :=
    (neg_le_abs _).trans (fixed_margin m hs a start step hx hy hz)
  have hp : 0 < D+1 := by linarith
  have hm' : 0 < D-1 := by linarith
  have hd : 0 < 2*D := by linarith
  rcases le_total 0 (x+z-2*y) with pos|neg
  · rw [abs_of_nonneg pos] at h
    linarith only [price,h,mul_lt_mul_of_pos_left px.2 hp,
      mul_lt_mul_of_pos_left py.1 hd,mul_lt_mul_of_pos_left pz.2 hm']
  · rw [abs_of_nonpos neg] at h
    linarith only [price,h,mul_lt_mul_of_pos_left px.1 hm',
      mul_lt_mul_of_pos_left py.2 hd,mul_lt_mul_of_pos_left pz.1 hp]

/-- The bound is attained whenever the indicated three points survive. -/
theorem sharp_gap (a : ℕ → Level) (M : ℕ) (hm : 3 ≤ M)
    (hx : 1 / (M:ℝ)^2 ∈ limitSet a) (hy : 1 / (M:ℝ) ∈ limitSet a)
    (hz : 2 / (M:ℝ) ∈ limitSet a) :
    ∃ b r : ℝ, 0 < r ∧ ∀ i : Fin 3, ∃ u ∈ limitSet a,
      |u - (b + i.val*r)| = r/(4*(M:ℝ)-2) := by
  have hM : (3:ℝ) ≤ M := by exact_mod_cast hm
  have hp : 0 < (M:ℝ) := by linarith
  let b := 3 / (4*(M:ℝ)^2)
  let r := (2*(M:ℝ)-1)/(2*(M:ℝ)^2)
  have hr : 0 < r := div_pos (by linarith) (by positivity)
  have hd : 0 < 4*(M:ℝ)-2 := by linarith
  have eq : r/(4*(M:ℝ)-2) = 1/(4*(M:ℝ)^2) := by
    unfold r
    field_simp
    ring
  refine ⟨b,r,hr,fun i => ?_⟩
  rw [eq]
  have pos : 0 < 1/(4*(M:ℝ)^2) := by positivity
  have choices : ∀ i : Fin 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide
  rcases choices i with rfl | rfl | rfl
  · refine ⟨_,hx,?_⟩
    rw [show 1/(M:ℝ)^2 - (b + (((0:Fin 3).val:ℝ)*r)) = 1/(4*(M:ℝ)^2)
      by norm_num [b,r]; field_simp; ring, abs_of_pos pos]
  · refine ⟨_,hy,?_⟩
    rw [show 1/(M:ℝ) - (b + (((1:Fin 3).val:ℝ)*r)) = -(1/(4*(M:ℝ)^2))
      by norm_num [b,r]; field_simp; ring, abs_neg, abs_of_pos pos]
  · refine ⟨_,hz,?_⟩
    rw [show 2/(M:ℝ) - (b + (((2:Fin 3).val:ℝ)*r)) = 1/(4*(M:ℝ)^2)
      by norm_num [b,r]; field_simp; ring, abs_of_pos pos]

#print axioms guaranteed_gap
#print axioms sharp_gap
end Crease.Balance
