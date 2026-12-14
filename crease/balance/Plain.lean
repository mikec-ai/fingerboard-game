import Doubling
import Fit
import LocalCost

/-! Closed unit cells on the line. Neither cyclic shifts nor a further
refinement are required to test the three-target condition here. -/
namespace Crease.Balance
open Set

/-- Different owners may both be used, and two points may occupy one
cell. A violation requires three errors strictly below one fourteenth
of the common target spacing. -/
def plain {K : ℕ} (f : Fin K ↪ ℕ) : Prop :=
  ∀ i j k : Fin K, ¬ (i = j ∧ j = k) →
    ∀ x ∈ Icc (f i:ℝ) ((f i:ℝ)+1),
    ∀ y ∈ Icc (f j:ℝ) ((f j:ℝ)+1),
    ∀ z ∈ Icc (f k:ℝ) ((f k:ℝ)+1),
    ∀ b r : ℝ, 0 < r →
      r/14 ≤ |x-b| ∨ r/14 ≤ |y-(b+r)| ∨ r/14 ≤ |z-(b+2*r)|

/-- Give the outer points identical offsets, keeping their span fixed.
Moving the middle point independently uses up to two units of defect. -/
private theorem plain_cost {K : ℕ} {f : Fin K ↪ ℕ} (safe : plain f)
    (i j k : Fin K) (ik : f i < f k) :
    tripleCost ((f j:ℝ)-f i) ((f k:ℝ)-f i) 7 := by
  have mixed : ¬ (i = j ∧ j = k) := by
    rintro ⟨e,h⟩
    exact ik.ne (congrArg f (e.trans h))
  have pos : (f i:ℝ) < f k := by exact_mod_cast ik
  let D := (f i:ℝ) + f k - 2*f j
  have use (t u : ℝ) (ht : t ∈ Icc (0:ℝ) 1) (hu : u ∈ Icc (0:ℝ) 1) :
      (f k:ℝ)-f i ≤ 7*|D + 2*(t-u)| := by
    have shift (n : ℕ) (a : ℝ) (ha : a ∈ Icc (0:ℝ) 1) :
        (n:ℝ)+a ∈ Icc (n:ℝ) ((n:ℝ)+1) :=
      ⟨le_add_of_nonneg_right ha.1,add_le_add_left ha.2 _⟩
    have miss := safe i j k mixed _ (shift _ t ht) _ (shift _ u hu) _ (shift _ t ht)
    have h := fit_points (ε:=1/14) (x:=(f i:ℝ)+t) (y:=(f j:ℝ)+u) (z:=(f k:ℝ)+t)
      (by simpa only [one_div,inv_mul_eq_div] using miss) (by linarith)
    rw [show (f i:ℝ)+t + (f k+t) - 2*(f j+u) = D+2*(t-u) by unfold D; ring] at h
    linarith
  unfold tripleCost
  rw [show (f k:ℝ)-f i-2*(f j-f i) = D by unfold D; ring]
  have one : (1:ℝ) ∈ Icc (0:ℝ) 1 := ⟨zero_le_one,le_rfl⟩
  have zero : (0:ℝ) ∈ Icc (0:ℝ) 1 := ⟨le_rfl,zero_le_one⟩
  rcases le_or_gt 2 D with pos|small
  · have h := use 0 1 zero one
    rw [abs_of_nonneg (by linarith : 0 ≤ D + 2*(0-1))] at h
    rw [abs_of_nonneg (by linarith : 0 ≤ D)]
    linarith
  rcases le_or_gt D (-2) with neg|big
  · have h := use 1 0 one zero
    rw [abs_of_nonpos (by linarith : D + 2*(1-0) ≤ 0)] at h
    rw [abs_of_nonpos (by linarith : D ≤ 0)]
    linarith
  have mid (w : ℝ) (lo : -2 < w) (hi : w < 2) :
      (2 + w)/4 ∈ Icc (0:ℝ) 1 := ⟨by linarith, by linarith⟩
  have left := mid (-D) (neg_lt_neg small) (by simpa using neg_lt_neg big)
  have h := use ((2-D)/4) ((2+D)/4) (by rwa [sub_eq_add_neg]) (mid D big small)
  rw [show D + 2*((2-D)/4-(2+D)/4) = 0 by ring, abs_zero] at h
  linarith

private theorem seven_rule {i j k : ℕ} (ij : i ≤ j) (jk : j ≤ k) :
    tripleCost ((j:ℝ)-i) ((k:ℝ)-i) 7 ↔
      4*(j-i)+7 ≤ 3*(k-j) ∨ 4*(k-j)+7 ≤ 3*(j-i) := by
  have refl : (4*(j-i)+7 ≤ 3*(k-j) ∨ 4*(k-j)+7 ≤ 3*(j-i)) ↔
      (7*j+7 ≤ 4*i+3*k ∨ 3*i+4*k+7 ≤ 7*j) := by omega
  rw [refl]
  have lift : (7*j+7 ≤ 4*i+3*k ∨ 3*i+4*k+7 ≤ 7*j) ↔
      (7*(j:ℝ)+7 ≤ 4*i+3*k ∨ 3*(i:ℝ)+4*k+7 ≤ 7*j) := by norm_cast
  rw [lift]
  unfold tripleCost
  constructor
  · intro cost
    rcases le_total 0 ((k:ℝ)-i-2*(j-i)) with pos|neg
    · rw [abs_of_nonneg pos] at cost
      left
      linarith
    · rw [abs_of_nonpos neg] at cost
      right
      linarith
  rintro (h|h)
  · linarith [le_abs_self ((k:ℝ)-i-2*(j-i))]
  · linarith [neg_le_abs ((k:ℝ)-i-2*(j-i))]

theorem plain_iff {K : ℕ} (f : Fin K ↪ ℕ) (d : ℕ) (bound : ∀ i, f i ≤ d) :
    plain f ↔ lineRule f d := by
  constructor
  · intro safe
    refine ⟨bound,fun i j h => ?_,fun i j k hij hjk => ?_⟩
    · have row := (seven_rule le_rfl h.le).mp (plain_cost safe i i j h)
      omega
    exact (seven_rule hij.le hjk.le).mp (plain_cost safe i j k (hij.trans hjk))
  intro rule i j k mixed x hx y hy z hz b r hr
  by_contra! hit
  simp only [abs_lt] at hit
  have ordered {i j : ℕ} {x y : ℝ}
      (hi : x ∈ Icc (i:ℝ) ((i:ℝ)+1)) (hj : y ∈ Icc (j:ℝ) ((j:ℝ)+1))
      (lt : x < y) : i ≤ j := by
    by_contra! h
    have : (j:ℝ)+1 ≤ i := by exact_mod_cast h
    linarith [hi.1,hj.2]
  have ij := ordered hx hy (by linarith)
  have jk := ordered hy hz (by linarith)
  have ik : f i < f k := by
    by_contra! bad
    exact mixed ⟨f.injective (by omega), f.injective (by omega)⟩
  have row : tripleCost ((f j:ℝ)-f i) ((f k:ℝ)-f i) 7 := by
    apply (seven_rule ij jk).mpr
    have pair := rule.2.1 i k ik
    rcases ij.eq_or_lt with e|lt
    · omega
    rcases jk.eq_or_lt with e|lt'
    · omega
    exact rule.2.2 i j k lt lt'
  have h := three_cost (by norm_num) row hx hy hz
  rcases le_total 0 (x+z-2*y) with pos|neg
  · rw [abs_of_nonneg pos] at h
    linarith
  · rw [abs_of_nonpos neg] at h
    linarith

#print axioms plain_iff
end Crease.Balance
