import Rating

/-! The finite inequalities bound every triple in a row of closed cells.
A pair in one cell can use only the span of its *shared* next row. -/
namespace Crease.Balance

theorem two_cost {R M d u v : ℝ} (hr : 1 ≤ R) (hm : 0 < M)
    (cost : pairCost M d R) (near : u*M ≤ M-d+1) (far : d-1 ≤ v) :
    u+v ≤ R*(v-u) := by
  unfold pairCost at cost
  apply le_of_mul_le_mul_right _ hm
  have h1 := mul_le_mul_of_nonneg_left near (by linarith : 0 ≤ R+1)
  have h2 := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right far hm.le)
    (by linarith : 0 ≤ R-1)
  linarith only [h1,cost,h2]

theorem three_cost {R i j k x y z : ℝ} (hr : 1 ≤ R)
    (cost : tripleCost (j-i) (k-i) R)
    (a : x ∈ Set.Icc i (i+1)) (b : y ∈ Set.Icc j (j+1))
    (c : z ∈ Set.Icc k (k+1)) : z-x ≤ R * |x+z-2*y| := by
  have hp : 0 ≤ R+1 := by linarith
  have hn : 0 ≤ R-1 := by linarith
  have h : 0 ≤ 2*R := by linarith
  unfold tripleCost at cost
  rcases le_total 0 (k-i-2*(j-i)) with pos|neg
  · rw [abs_of_nonneg pos] at cost
    apply le_trans _ (mul_le_mul_of_nonneg_left (le_abs_self _) (by linarith : 0 ≤ R))
    linarith only [cost, mul_le_mul_of_nonneg_left a.1 hp, mul_le_mul_of_nonneg_left b.2 h,
      mul_le_mul_of_nonneg_left c.1 hn]
  · rw [abs_of_nonpos neg] at cost
    apply le_trans _ (mul_le_mul_of_nonneg_left (neg_le_abs _) (by linarith : 0 ≤ R))
    linarith only [cost, mul_le_mul_of_nonneg_left a.2 hn, mul_le_mul_of_nonneg_left b.1 h,
      mul_le_mul_of_nonneg_left c.2 hp]

theorem row_cost {R M d i j k x y z : ℝ} (hr : 1 ≤ R) (hm : 0 < M)
    (pair : pairCost M d R) (dist : d ≤ k-i)
    (triple : i < j → j < k → tripleCost (j-i) (k-i) R)
    (ij : i ≤ j) (jk : j ≤ k)
    (a : x ∈ Set.Icc i (i+1)) (b : y ∈ Set.Icc j (j+1))
    (c : z ∈ Set.Icc k (k+1))
    (left : i = j → (y-x)*M ≤ M-d+1) (right : j = k → (z-y)*M ≤ M-d+1) :
    z-x ≤ R * |x+z-2*y| := by
  rcases ij.eq_or_lt with e|u
  · have bound := two_cost hr hm pair (left e) (show d-1 ≤ z-y by linarith [b.2,c.1])
    linarith only [bound,mul_le_mul_of_nonneg_left (le_abs_self (x+z-2*y)) (by linarith : 0 ≤ R)]
  rcases jk.eq_or_lt with e|v
  · have bound := two_cost hr hm pair (right e) (show d-1 ≤ y-x by linarith [a.2,b.1])
    linarith only [bound,mul_le_mul_of_nonneg_left (neg_le_abs (x+z-2*y)) (by linarith : 0 ≤ R)]
  exact three_cost hr (triple u v) a b c

theorem unscale_cost {p c x y z R : ℝ} (hp : 0 < p)
    (h : (z*p-c)-(x*p-c) ≤ R*|(x*p-c)+(z*p-c)-2*(y*p-c)|) :
    z-x ≤ R*|x+z-2*y| := by
  rw [show (x*p-c)+(z*p-c)-2*(y*p-c) = (x+z-2*y)*p by ring,
    abs_mul,abs_of_pos hp,← mul_assoc,show z*p-c-(x*p-c) = (z-x)*p by ring] at h
  exact le_of_mul_le_mul_right h hp

end Crease.Balance
