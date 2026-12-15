import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! The binary entropy deficit with exact curvature bounds, in nats.
The lower estimate includes both deterministic posteriors. -/
open Set Real
noncomputable section
namespace Crease.Law.Fair

def deficit (z : ℝ) := log 2 - binEntropy ((1 + z) / 2)

private def slope (z : ℝ) :=
  (log ((1 + z) / 2) - log ((1 - z) / 2)) / 2

@[simp] theorem deficit_zero : deficit 0 = 0 := by
  simp [deficit, one_div]

private lemma d_deficit {z : ℝ} (h : z ∈ Ioo (-1 : ℝ) 1) :
    HasDerivAt deficit (slope z) z := by
  obtain ⟨lo,hi⟩ := h
  have a := ((hasDerivAt_id' z).const_add (1:ℝ)).div_const 2
  have b := (hasDerivAt_binEntropy (p:=(1+z)/2) (by linarith) (by linarith)).comp z a
  convert b.const_sub (log 2) using 1
  unfold slope
  rw [show 1 - (1 + z)/2 = (1-z)/2 by ring]
  ring

private lemma d_slope {z : ℝ} (h : z ∈ Ioo (-1 : ℝ) 1) :
    HasDerivAt slope (1 / (1 - z^2)) z := by
  obtain ⟨lo,hi⟩ := h
  have a := (((hasDerivAt_id' z).const_add (1:ℝ)).div_const 2).log (by linarith)
  have b := (((hasDerivAt_id' z).const_sub (1:ℝ)).div_const 2).log (by linarith)
  convert (a.sub b).div_const 2 using 1
  have h1 : 1 + z ≠ 0 := by linarith
  have h2 : 1 - z ≠ 0 := by linarith
  rw [show 1 - z^2 = (1-z)*(1+z) by ring]
  field_simp
  ring

private lemma compare_at {a : ℝ} (ha : 0 ≤ a) {f g f' g' : ℝ → ℝ}
    (cf : ContinuousOn f (Icc 0 a)) (cg : ContinuousOn g (Icc 0 a))
    (df : ∀ x ∈ Ioo 0 a, HasDerivAt f (f' x) x)
    (dg : ∀ x ∈ Ioo 0 a, HasDerivAt g (g' x) x)
    (z : f 0 ≤ g 0) (m : ∀ x ∈ Ioo 0 a, f' x ≤ g' x) : f a ≤ g a := by
  have mon : MonotoneOn (fun x => g x - f x) (Icc 0 a) := by
    apply monotoneOn_of_hasDerivWithinAt_nonneg (f':=fun x => g' x - f' x)
      (convex_Icc 0 a) (cg.sub cf)
    · rw [interior_Icc]
      exact fun x hx => ((dg x hx).sub (df x hx)).hasDerivWithinAt
    · rw [interior_Icc]
      exact fun x hx => sub_nonneg.mpr (m x hx)
  have h : g 0 - f 0 ≤ g a - f a := mon (left_mem_Icc.mpr ha) (right_mem_Icc.mpr ha) ha
  linarith

private lemma ds {k z : ℝ} : HasDerivAt (fun y : ℝ => k * y^2 / 2) (k*z) z := by
  convert (((hasDerivAt_id' z).pow 2).const_mul k).div_const 2 using 1
  ring

private lemma dl {k z : ℝ} : HasDerivAt (fun y : ℝ => k*y) k z := by
  simpa using (hasDerivAt_id' z).const_mul k

private lemma open_bound {z x : ℝ} (hz : z ≤ 1) (hx : x ∈ Ioo 0 z) :
    x ∈ Ioo (-1 : ℝ) 1 := ⟨by linarith [hx.1],hx.2.trans_le hz⟩

private lemma interior_pos {x : ℝ} (hx : x ∈ Ioo (-1 : ℝ) 1) : 0 < 1-x^2 := by
  nlinarith [mul_pos (sub_pos.mpr hx.2) (sub_pos.mpr hx.1)]

private lemma cs {x : ℝ} (h : x < 1) : ContinuousOn slope (Icc 0 x) := by
  intro u hu
  exact (d_slope ⟨by linarith [hu.1],hu.2.trans_lt h⟩).continuousAt.continuousWithinAt

private lemma cf : Continuous deficit := by unfold deficit; fun_prop

theorem curve_lower {z : ℝ} (hz : 0 ≤ z) (hu : z ≤ 1) :
    z^2 / 2 ≤ deficit z := by
  rw [← one_mul (z ^ 2)]
  apply compare_at (f:=fun x => 1*x^2/2) (f':=fun x => 1*x) (g':=slope)
    hz (by fun_prop) cf.continuousOn (fun _ _ => ds) (fun _ h => d_deficit (open_bound hu h))
    (by simp)
  intro x hx
  apply compare_at (f:=fun y => 1*y) (f':=fun _ => 1) (g':=fun y => 1/(1-y^2))
    hx.1.le (by fun_prop) (cs (hx.2.trans_le hu)) (fun _ _ => dl)
    (fun _ h => d_slope (open_bound (hx.2.le.trans hu) h)) (by simp [slope])
  intro y hy
  exact (le_div_iff₀ (interior_pos (open_bound (hx.2.le.trans hu) hy))).mpr (by nlinarith)

theorem curve_upper {z : ℝ} (hz : 0 ≤ z) (hu : z < 1) :
    deficit z ≤ (1/(1-z^2)) * z^2 / 2 := by
  let k := 1/(1-z^2)
  apply compare_at (g:=fun x => k*x^2/2) (g':=fun x => k*x) (f':=slope)
    hz cf.continuousOn (by fun_prop) (fun _ h => d_deficit (open_bound hu.le h))
    (fun _ _ => ds) (by simp)
  intro x hx
  apply compare_at (g:=fun y => k*y) (g':=fun _ => k) (f':=fun y => 1/(1-y^2))
    hx.1.le (cs (hx.2.trans hu)) (by fun_prop)
    (fun _ h => d_slope (open_bound (hx.2.le.trans hu.le) h)) (fun _ _ => dl) (by simp [slope])
  intro y hy
  apply one_div_le_one_div_of_le (interior_pos (x:=z) ⟨by linarith,hu⟩)
  nlinarith [hy.1,hy.2,hx.2]

end Crease.Law.Fair
