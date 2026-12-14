import Sphere
/-! A weight error can change by at most two inside the closed cells.
A mixed wrap introduces an error at least the smallest input weight. -/
namespace Weights
open Finset
variable {ι : Type} [Fintype ι] {t : ι → ℝ} {α K : ℝ} {M : ℤ}

theorem err_add (t : ι → ℝ) (z u : ℝ) (x y : ι → ℝ) :
    err t (z + u) (fun i => x i + y i) = err t z x + err t u y := by
  unfold err
  simp_rw [mul_add, sum_add_distrib]
  ring

theorem err_bound (hp : ∀ i, 0 ≤ t i) (ht : ∑ i, t i = 1)
    {a b z : ℝ} {x : ι → ℝ}
    (hz : a ≤ z ∧ z ≤ b) (hx : ∀ i, a ≤ x i ∧ x i ≤ b) :
    |err t z x| ≤ b-a := by
  have l : ∑ i, t i*a ≤ ∑ i, t i*x i :=
    sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (hx i).1 (hp i))
  have r : ∑ i, t i*x i ≤ ∑ i, t i*b :=
    sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (hx i).2 (hp i))
  rw [← sum_mul, ht, one_mul] at l r
  unfold err
  apply abs_le.mpr
  constructor <;> linarith

theorem round_err (hp : ∀ i, 0 ≤ t i) (ht : ∑ i, t i = 1)
    {z w : ℝ} {x y : ι → ℝ}
    (hz : (⌊z⌋ : ℤ) ≤ w ∧ w ≤ (⌊z⌋ : ℤ) + (1:ℝ))
    (hx : ∀ i, (⌊x i⌋ : ℤ) ≤ y i ∧ y i ≤ (⌊x i⌋ : ℤ) + (1:ℝ))
    (he : err t w y = 0) : |err t z x| ≤ 2 := by
  have close {a b : ℝ} (h : (⌊a⌋ : ℤ) ≤ b ∧ b ≤ (⌊a⌋ : ℤ) + (1:ℝ)) :
      -1 ≤ a-b ∧ a-b ≤ 1 := by
    constructor <;> linarith [Int.floor_le a, Int.lt_floor_add_one a]
  have e := err_bound hp ht (close hz) (fun i => close (hx i))
  have he' := err_add t (z-w) w (fun i => x i - y i) y
  simp only [sub_add_cancel, he, add_zero] at he'
  rw [he']
  norm_num at e
  exact e

theorem wrap_gap (ha : 0 < α) (hp : ∀ i, α ≤ t i) (ht : ∑ i, t i = 1)
    {z : ℝ} {x : ι → ℝ} (hz : z = 0 ∨ z = 1) (hx : ∀ i, x i = 0 ∨ x i = 1)
    (hd : ∃ i, x i ≠ z) : α ≤ |err t z x| := by
  obtain ⟨k,hk⟩ := hd
  have hn (i : ι) : 0 ≤ t i := (ha.trans_le (hp i)).le
  rcases hz with rfl|rfl
  · have h := single_le_sum (f := fun i => t i * x i) (s := univ)
      (fun i _ => mul_nonneg (hn i) (by rcases hx i with h|h <;> simp [h])) (mem_univ k)
    dsimp only at h
    rw [(hx k).resolve_left hk, mul_one] at h
    simpa [err] using (hp k).trans (h.trans (le_abs_self _))
  · have h := single_le_sum (f := fun i => t i * (1-x i)) (s := univ)
      (fun i _ => mul_nonneg (hn i) (by rcases hx i with h|h <;> simp [h])) (mem_univ k)
    dsimp only at h
    rw [(hx k).resolve_right hk, sub_zero, mul_one] at h
    simp_rw [mul_sub, mul_one, sum_sub_distrib, ht] at h
    exact (hp k).trans (h.trans (le_abs_self _))

theorem unrotate (hM : K < (M:ℝ)) {d j : ℤ} (hd : 0 ≤ d)
    (hu : (d:ℝ)+1 ≤ K) (hj : 0 ≤ j ∧ j < M)
    {x : ℝ} (hx : (((d+j)%M : ℤ) : ℝ) ≤ x ∧ x ≤ (((d+j)%M : ℤ):ℝ) + 1) :
    ∃ u e : ℝ, ((d:ℝ) ≤ u ∧ u ≤ (d:ℝ)+1) ∧ (e=0 ∨ e=1) ∧
      x = u + ((j:ℝ) - (M:ℝ)*e) := by
  have hdm : d < M := by exact_mod_cast (show (d:ℝ) < M by linarith)
  by_cases h : d + j < M
  · rw [Int.emod_eq_of_lt (by omega) h] at hx
    push_cast at hx
    exact ⟨x-j,0, by constructor <;> linarith, Or.inl rfl, by ring⟩
  · rw [← Int.sub_emod_right (d+j) M, Int.emod_eq_of_lt (by omega) (by omega)] at hx
    push_cast at hx
    exact ⟨x-j+M,1, by constructor <;> linarith, Or.inr rfl, by ring⟩

theorem undo (ha : 0 < α) (hp : ∀ i, α ≤ t i) (ht : ∑ i, t i = 1)
    (hm : 0 < (M:ℝ)) (hα : K < (M:ℝ)*α)
    {u z j : ℝ} {y x : ι → ℝ}
    (hu : 0 ≤ u ∧ u ≤ K) (hy : ∀ i, 0 ≤ y i ∧ y i ≤ K)
    (hz : z=0 ∨ z=1) (hx : ∀ i, x i=0 ∨ x i=1)
    (he : err t (u + (j-M*z)) (fun i => y i + (j-M*x i)) = 0) :
    err t u y = 0 := by
  have hf := err_affine t ht z x (-(M:ℝ)) j
  simp only [neg_mul, neg_add_eq_sub] at hf
  rw [err_add t u (j-M*z) y (fun i => j-M*x i), hf] at he
  by_cases hh : ∃ i, x i ≠ z
  · have hj := wrap_gap ha hp ht hz hx hh
    have hb := err_bound (fun i => (ha.trans_le (hp i)).le) ht hu hy
    rw [show err t u y = M * err t z x by linarith, abs_mul, abs_of_pos hm] at hb
    linarith [mul_le_mul_of_nonneg_left hj hm.le]
  push_neg at hh
  have hzero : err t z x = 0 := by
    unfold err
    simp_rw [hh, ← sum_mul, ht, one_mul, sub_self]
  simpa [hzero] using he

#print axioms err_add
#print axioms err_bound
#print axioms round_err
#print axioms wrap_gap
#print axioms unrotate
#print axioms undo
end Weights
