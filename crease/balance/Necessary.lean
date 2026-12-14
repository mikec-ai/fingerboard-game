import Rating
import Extremes
import Fit

/-! Every pair and triple cost is necessary. Each invocation constructs
one history attaining that particular constraint. -/
namespace Crease.Balance

private theorem grid_fit {s : Set ℝ} {P R x y z : ℝ} (hp : 0 < P) (hR : 1 ≤ R)
    (h : avoidsAt s (1 / (2*R))) (hx : x / P ∈ s) (hy : y / P ∈ s)
    (hz : z / P ∈ s) (lt : x < z) : z-x ≤ R * |x+z-2*y| := by
  have ht := fit_bound h hx hy hz ((div_lt_div_iff_of_pos_right hp).mpr lt)
  rw [← mul_div_assoc, div_mul_eq_mul_div, div_le_iff₀ (by linarith : 0 < 2*R)] at ht
  have bound : z/P - x/P ≤ R * |x/P + z/P - 2*(y/P)| := by linarith
  rw [← sub_div, ← add_div, ← mul_div_assoc 2, ← sub_div, abs_div, abs_of_pos hp,
    ← mul_div_assoc, div_le_div_iff_of_pos_right hp] at bound
  exact bound

private theorem pair_necessary {m : Mask} {R : ℝ} (hR : 1 ≤ R)
    (h : uniformGap m (1 / (2*R))) (d : ℕ) (hd : 2 ≤ d)
    (pair : ∃ i j : Fin m.K, gap m i j = d) : pairCost m.M d R := by
  obtain ⟨a,start,step,hx,hy,hz⟩ := pair_points m d hd pair
  have hm : (2:ℝ) ≤ m.M := by exact_mod_cast m.base
  have hd' : (2:ℝ) ≤ d := by exact_mod_cast hd
  have hp : 0 < (m.M:ℝ) := by linarith
  have scale (u : ℝ) : u / m.M = (u * m.M) / (m.M:ℝ)^2 := by
    field_simp
    ring
  rw [scale, one_mul] at hy
  rw [scale] at hz
  have lt : (d:ℝ)-1 < (d:ℝ)*m.M := by nlinarith
  have cost := grid_fit (by positivity) hR (h a start step) hx hy hz lt
  rw [abs_of_nonneg (by nlinarith : 0 ≤ (d:ℝ)-1 + d*m.M - 2*m.M)] at cost
  unfold pairCost
  linarith

private theorem triple_necessary {m : Mask} {R : ℝ} (hR : 1 ≤ R)
    (h : uniformGap m (1 / (2*R))) (hs : gapSafe m)
    (i j k : Fin m.K) (hv : 0 < gap m i j) (hw : gap m i j < gap m i k) :
    tripleCost (gap m i j) (gap m i k) R := by
  let v : ℝ := gap m i j
  let w : ℝ := gap m i k
  have pos : 0 < w := Nat.cast_pos.mpr (hv.trans hw)
  have hp : 0 < (m.M:ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) m.base)
  have corner (b c : ℕ) (hb : b ≤ 1) (hc : c ≤ 1) :
      w ≤ R * |(b:ℝ) + (w+b) - 2*(v+c)| := by
    obtain ⟨a,start,step,hx,hy,hz⟩ := triple_points m i j k hv hw b c hb hc
    have cost := grid_fit hp hR (h a start step) hx hy hz (lt_add_of_pos_left _ pos)
    rw [add_sub_cancel_right] at cost
    exact cost
  have out : ¬ labelNear 0 (gap m i j) (gap m i k) := by
    intro near
    have pattern := hs i j k near
    unfold endpointPattern at pattern
    omega
  have split : 2*v + 2 < w ∨ w + 2 < 2*v := by
    unfold labelNear at out
    unfold v w
    exact_mod_cast (show 2*gap m i j + 2 < gap m i k ∨ gap m i k + 2 < 2*gap m i j by omega)
  change w ≤ R * (|w - 2*v| - 2)
  rcases split with above|below
  · have cost := corner 0 1 (by decide) (by decide)
    norm_num at cost
    rw [abs_of_nonneg (by linarith)] at cost ⊢
    linarith
  · have cost := corner 1 0 (by decide) (by decide)
    norm_num at cost
    rw [abs_of_nonpos (by linarith)] at cost ⊢
    linarith

/-- Uniform avoidance pays for all possible placements of a repeated
parent and all choices of three different root labels. -/
theorem rating_of_gap (m : Mask) (R : ℝ) (hR : 1 ≤ R)
    (h : uniformGap m (1 / (2*R))) : rating m R := by
  have accepted := (decide_gap m).mpr ⟨_,one_div_pos.mpr (by linarith : 0 < 2*R),h⟩
  have hs := (gapSafe_iff m).mpr ((universal_iff_delayed m).mp ((decide_universal m).mp accepted))
  refine ⟨?_, triple_necessary hR h hs⟩
  intro i j hpos
  have ne := gap_unit_excluded hs i j
  exact pair_necessary hR h (gap m i j) (by omega) ⟨i,j,rfl⟩

#print axioms rating_of_gap
end Crease.Balance
