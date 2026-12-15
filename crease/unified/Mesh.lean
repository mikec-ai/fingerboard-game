import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Complex.Trigonometric
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Sample both signs of the annulus n ≤ |ξ| ≤ 2n at intervals n⁻².
A uniform Lipschitz bound extends estimates to all real frequencies. -/
namespace Crease.Transfer
open Filter
noncomputable section

def meshSize (n : ℕ) := 2 * (n^3+1)

private noncomputable def positiveSite (n i : ℕ) : ℝ :=
  n + (i:ℝ)/(n:ℝ)^2

noncomputable def mesh (n i : ℕ) : ℝ :=
  if i < n^3+1 then positiveSite n i else -positiveSite n (i-(n^3+1))

theorem mesh_card : ∀ᶠ n : ℕ in atTop, (meshSize n:ℝ) ≤ (n:ℝ)^4 := by
  filter_upwards [eventually_ge_atTop 4] with n hn
  have low : 0 < n^3 := Nat.pow_pos (by omega)
  have high := Nat.mul_le_mul_left (n^3) hn
  have size : meshSize n ≤ n ^ 4 := by
    rw [meshSize, pow_succ n 3]
    omega
  exact_mod_cast size

private theorem site_bounds {n i : ℕ} (hn : 0 < n) (hi : i < n^3+1) :
    (n:ℝ)/2 ≤ |positiveSite n i| ∧ |positiveSite n i| ≤ 3*n := by
  have pos : 0 < (n:ℝ) := Nat.cast_pos.mpr hn
  have cap : (i:ℝ)/(n:ℝ)^2 ≤ (n:ℝ) := by
    apply (div_le_iff₀ (pow_pos pos 2)).mpr
    rw [← pow_succ' (n:ℝ) 2]
    exact_mod_cast (show i ≤ n^3 by omega)
  have nn : 0 ≤ (i:ℝ)/(n:ℝ)^2 := by positivity
  rw [positiveSite, abs_of_nonneg (by positivity)]
  constructor <;> linarith

theorem mesh_bounds : ∀ᶠ n : ℕ in atTop, ∀ i < meshSize n,
    (n:ℝ)/2 ≤ |mesh n i| ∧ |mesh n i| ≤ 3*n := by
  filter_upwards [eventually_gt_atTop 0] with n hn
  intro i hi
  unfold meshSize at hi
  by_cases h : i < n^3+1
  · rw [mesh, if_pos h]
    exact site_bounds hn h
  · rw [mesh, if_neg h, abs_neg]
    exact site_bounds hn (by omega)

theorem mesh_cover {n : ℕ} (hn : 0 < n) {ξ : ℝ}
    (lo : (n:ℝ) ≤ |ξ|) (hi : |ξ| ≤ 2*n) :
    ∃ i < meshSize n, |ξ - mesh n i| ≤ 1/(n:ℝ)^2 := by
  let z := (|ξ| - n) * (n:ℝ)^2
  let k := ⌊z⌋₊
  have pos : 0 < (n:ℝ) := Nat.cast_pos.mpr hn
  have kMax : k ≤ n^3 := by
    apply Nat.floor_le_of_le
    push_cast
    rw [pow_succ' (n:ℝ) 2]
    exact mul_le_mul_of_nonneg_right (by linarith : |ξ| - n ≤ n) (sq_nonneg _)
  have kBound : k < n^3+1 := by omega
  have lower : (k:ℝ) ≤ z := Nat.floor_le (mul_nonneg (sub_nonneg.mpr lo) (sq_nonneg _))
  have upper : z < (k:ℝ) + 1 := Nat.lt_floor_add_one z
  have near : |(|ξ| - positiveSite n k)| ≤ 1/(n:ℝ)^2 := by
    have posSq := pow_pos pos 2
    have l := (div_le_iff₀ posSq).mpr lower
    have u : |ξ| - n ≤ ((k:ℝ) + 1)/(n:ℝ)^2 := (le_div_iff₀ posSq).mpr upper.le
    rw [add_div] at u
    rw [positiveSite, abs_of_nonneg (by linarith)]
    linarith
  by_cases hξ : 0 ≤ ξ
  · refine ⟨k,by unfold meshSize; omega,?_⟩
    rw [mesh, if_pos kBound]
    rwa [abs_of_nonneg hξ] at near
  · let i := k + (n^3+1)
    have notfirst : ¬ i < n^3+1 := by unfold i; omega
    refine ⟨i,by unfold meshSize i; omega,?_⟩
    rw [mesh, if_neg notfirst, show i - (n^3+1) = k from Nat.add_sub_cancel k _]
    rw [abs_of_neg (lt_of_not_ge hξ), show -ξ - positiveSite n k = -(ξ + positiveSite n k) by ring, abs_neg] at near
    simpa only [sub_neg_eq_add] using near

private theorem annulus_decay {F : ℝ → ℂ} {s : ℝ} (hs : 0 ≤ s) (cap : s ≤ 1)
    (lip : ∀ x y, ‖F x - F y‖ ≤ (2*Real.pi)*|x-y|) {n : ℕ} (hn : 0 < n)
    (test : ∀ i < meshSize n, ‖F (mesh n i)‖ ≤ (n:ℝ)^(-s/2))
    {ξ : ℝ} (lo : (n:ℝ) ≤ |ξ|) (hi : |ξ| ≤ 2*n) :
    ‖F ξ‖ * (max 1 |ξ|)^(s/2) ≤ (2*Real.pi+1) * (2:ℝ)^(s/2) := by
  obtain ⟨i,hcard,close⟩ := mesh_cover hn lo hi
  have pos : 0 < (n:ℝ) := Nat.cast_pos.mpr hn
  have one : 1 ≤ (n:ℝ) := by exact_mod_cast hn
  have expo : 0 ≤ s/2 := div_nonneg hs (by norm_num)
  have den := Real.rpow_pos_of_pos pos (s/2)
  have compare : (n:ℝ)^(s/2) ≤ (n:ℝ)^2 := by
    rw [← Real.rpow_two]
    exact Real.rpow_le_rpow_of_exponent_le one (by linarith)
  have approx := (lip ξ (mesh n i)).trans (mul_le_mul_of_nonneg_left close
    (show 0 ≤ 2*Real.pi by positivity))
  have small := approx.trans (mul_le_mul_of_nonneg_left
    (div_le_div_of_nonneg_left zero_le_one den compare) (by positivity))
  have sample := test i hcard
  rw [neg_div, Real.rpow_neg pos.le, ← one_div] at sample
  have triangle : ‖F ξ‖ ≤ ‖F ξ - F (mesh n i)‖ + ‖F (mesh n i)‖ := by
    simpa only [sub_add_cancel] using norm_add_le (F ξ - F (mesh n i)) (F (mesh n i))
  have combined : ‖F ξ‖ * (n:ℝ)^(s/2) ≤ 2*Real.pi + 1 := by
    apply (le_div_iff₀ den).mp
    rw [add_div, ← mul_one (2 * Real.pi), mul_div_assoc]
    exact triangle.trans (add_le_add small sample)
  rw [max_eq_right (one.trans lo)]
  refine (mul_le_mul_of_nonneg_left
    (Real.rpow_le_rpow (abs_nonneg ξ) hi expo) (norm_nonneg _)).trans ?_
  rw [Real.mul_rpow (by norm_num : (0:ℝ) ≤ 2) pos.le, mul_comm ((2:ℝ)^(s/2)), ← mul_assoc]
  exact mul_le_mul_of_nonneg_right combined (by positivity)

/-- Estimates sampled on every sufficiently large mesh imply decay for every
real frequency. The initial bounded interval only changes the constant. -/
theorem mesh_decay {F : ℝ → ℂ} {s : ℝ} (hs : 0 ≤ s) (cap : s ≤ 1)
    (bound : ∀ x, ‖F x‖ ≤ 1) (lip : ∀ x y, ‖F x - F y‖ ≤ (2*Real.pi)*|x-y|)
    (test : ∀ᶠ n : ℕ in atTop, ∀ i < meshSize n, ‖F (mesh n i)‖ ≤ (n:ℝ)^(-s/2)) :
    ∃ C : ℝ, ∀ ξ : ℝ, ‖F ξ‖ ≤ C / (max 1 |ξ|)^(s/2) := by
  obtain ⟨N,after⟩ := eventually_atTop.mp (test.and (eventually_gt_atTop 0))
  have pos : 0 < N := (after N le_rfl).2
  have one : 1 ≤ (N:ℝ) := by exact_mod_cast pos
  refine ⟨max ((N:ℝ)^(s/2)) ((2*Real.pi+1) * (2:ℝ)^(s/2)),fun ξ => ?_⟩
  apply (le_div_iff₀ (Real.rpow_pos_of_pos (lt_of_lt_of_le zero_lt_one (le_max_left _ _)) _)).mpr
  by_cases hi : (N:ℝ) ≤ |ξ|
  · obtain ⟨samples,hn⟩ := after _ (Nat.le_floor hi)
    have low : 1 ≤ (⌊|ξ|⌋₊:ℝ) := by exact_mod_cast hn
    refine le_max_of_le_right (annulus_decay hs cap lip hn samples (Nat.floor_le (abs_nonneg ξ)) ?_)
    linarith [Nat.lt_floor_add_one |ξ|]
  · refine le_max_of_le_left ?_
    have small := mul_le_mul_of_nonneg_right (bound ξ) (by positivity : 0 ≤ (max 1 |ξ|)^(s/2))
    rw [one_mul] at small
    exact small.trans (Real.rpow_le_rpow (by positivity) (max_le one (le_of_not_ge hi)) (div_nonneg hs (by norm_num)))

#print axioms mesh_card
#print axioms mesh_bounds
#print axioms mesh_cover
#print axioms mesh_decay
end
end Crease.Transfer
