import Mesh
import Cyclic
import Wave
import Cells

/-!
The two distributions compared here give each parent the same mass.
In the first distribution its children are the given digit list after
one cyclic shift. In the second all M children have equal mass.
-/
namespace Crease.Balance
open Real Finset
noncomputable section

variable {P M N K : ℕ} [NeZero P] [NeZero N] [NeZero M] [NeZero K]

/-- Change in the transform of the left endpoints, before convolving
both distributions with the same uniform cell. -/
def changeAt (p : Fin N → Fin P) (digit : Fin K → Fin M)
    (f : Fin N → Fin M) (x : ℝ) : ℂ :=
  (∑ i, ((∑ k, phase (P*M) ((p i).val*M + (digit k + f i).val) x) / K -
    (∑ a : Fin M, phase (P*M) ((p i).val*M + a.val) x) / M)) / N

omit [NeZero P] in
/-- One assignment of shifts controls all real frequencies. -/
theorem endpoints (p : Fin N → Fin P) (digit : Fin K → Fin M)
    (hq : 2 ≤ P*M) (size : N ≤ P*M) :
    ∃ f : Fin N → Fin M, ∀ x : ℝ, ‖changeAt p digit f x‖ ≤
      (16 + 8*π) * √(Real.log ((P*M:ℕ) : ℝ) / N) := by
  let L := 2 * (2 * π)
  have hL : 0 ≤ L := by unfold L; positivity
  obtain ⟨f,hf⟩ := continuum hq hL (delta digit (wave p))
    (delta_bound digit _ (wave_bound p)) (delta_zero digit _)
    (delta_period digit _ (wave_period p)) (delta_lip digit _ (wave_lip p))
  refine ⟨f,fun x => ?_⟩
  have bound (b : Bool) :
      |(∑ i, delta digit (wave p) i (f i) b x) / N| ≤
      (8+L) * √(Real.log ((P*M:ℕ):ℝ) / N) := by
    rw [abs_div,abs_of_nonneg (Nat.cast_nonneg N : (0:ℝ) ≤ N)]
    exact (div_le_div_of_nonneg_right (hf b x) (Nat.cast_nonneg _)).trans
      (mesh_rescale hq size hL)
  have character (i : Fin N) (a : Fin M) :
      phase (P*M) ((p i).val*M + a.val) x =
        (wave p i a false x:ℂ) + (wave p i a true x:ℂ) * Complex.I :=
    wave_character p i a x
  refine (Complex.norm_le_abs_re_add_abs_im _).trans ?_
  have re : (changeAt p digit f x).re =
      (∑ i, delta digit (wave p) i (f i) false x) / N := by
    simp only [changeAt,delta,character,Complex.div_natCast_re,Complex.re_sum,
      Complex.sub_re, Complex.add_re, Complex.mul_I_re, Complex.ofReal_im,
      Complex.ofReal_re, neg_zero, add_zero]
  have im : (changeAt p digit f x).im =
      (∑ i, delta digit (wave p) i (f i) true x) / N := by
    simp only [changeAt,delta,character,Complex.div_natCast_im,Complex.im_sum,
      Complex.sub_im, Complex.add_im, Complex.mul_I_im, Complex.ofReal_im,
      Complex.ofReal_re, zero_add]
  rw [re,im]
  exact (add_le_add (bound false) (bound true)).trans (le_of_eq (by unfold L; ring))

/-- The full normalized cell transform, including frequency zero. -/
theorem kernel_bound {Q : ℕ} [NeZero Q] (x : ℝ) :
    ‖kernel Q x‖ ≤ (Q:ℝ) / max (Q:ℝ) |x| := by
  have hq : 0 < (Q:ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero (NeZero.ne _))
  by_cases hx : x = 0
  · simp [kernel,hx,max_eq_left hq.le,div_self hq.ne']
  let t := -(2 * π) * (1 / (Q:ℝ)) * x
  have ht : |t| = 2 * π * |x| / Q := by
    unfold t
    rw [abs_mul,abs_mul,abs_neg, abs_of_pos (by positivity : (0:ℝ) < 2*π),
      abs_of_pos (by positivity : (0:ℝ) < 1/Q)]
    ring
  have hp : 0 < |t| := ht.symm ▸ (by positivity : 0 < 2*π*|x| / Q)
  rw [kernel, if_neg hx, norm_div, norm_mul, Complex.norm_I, mul_one,
    Complex.norm_real,Real.norm_eq_abs,phase,Nat.cast_one]
  change ‖Complex.exp ((t:ℂ) * Complex.I) - 1‖ / |t| ≤ _
  rcases le_total |x| (Q:ℝ) with h|h
  · rw [max_eq_left h,div_self hq.ne']
    exact (div_le_one hp).mpr (chord t)
  rw [max_eq_right h, div_le_div_iff₀ hp (hq.trans_le h)]
  have num := norm_sub_le (Complex.exp ((t:ℂ)*Complex.I)) 1
  rw [Complex.norm_exp_ofReal_mul_I, norm_one] at num
  rw [ht, mul_div_cancel₀ _ hq.ne']
  exact mul_le_mul_of_nonneg_right (num.trans (by linarith [Real.two_le_pi])) (abs_nonneg _)

def parentLevel (p : Fin N → Fin P) (x : ℝ) : ℂ :=
  (∑ i, cell P (p i).val x) / N

def nextLevel (p : Fin N → Fin P) (digit : Fin K → Fin M)
    (f : Fin N → Fin M) (x : ℝ) : ℂ :=
  (∑ i, (∑ k, cell (P*M) ((p i).val*M + (digit k + f i).val) x) / (K:ℂ)) / N

omit [NeZero N] [NeZero K] in
theorem factor (p : Fin N → Fin P) (digit : Fin K → Fin M) (f : Fin N → Fin M) (x : ℝ) :
    nextLevel p digit f x - parentLevel p x = changeAt p digit f x * kernel (P*M) x := by
  unfold parentLevel nextLevel changeAt
  rw [← sub_div, ← Finset.sum_sub_distrib, div_mul_eq_mul_div, Finset.sum_mul]
  refine congrArg (fun z : ℂ => z / N) (Finset.sum_congr rfl ?_)
  intro i _
  rw [sub_mul, div_mul_eq_mul_div, div_mul_eq_mul_div, Finset.sum_mul, Finset.sum_mul,
    ← split_cell (M:=M) (P:=P) (p i).val x]
  rfl

/-- A single choice of shifts for this refinement controls the change in
the normalized cell coefficients at every real frequency, with high-frequency decay. -/
theorem increment (p : Fin N → Fin P) (digit : Fin K → Fin M)
    (hq : 2 ≤ P*M) (size : N ≤ P*M) :
    ∃ f : Fin N → Fin M, ∀ x : ℝ,
    ‖nextLevel p digit f x - parentLevel p x‖ ≤
      ((16+8*π)*√(Real.log ((P*M:ℕ):ℝ) / N)) *
      (((P*M:ℕ):ℝ) / max ((P*M:ℕ):ℝ) |x|) := by
  obtain ⟨f,hf⟩ := endpoints p digit hq size
  refine ⟨f,fun x => ?_⟩
  rw [factor, norm_mul]
  exact mul_le_mul (hf x) (kernel_bound x) (norm_nonneg _) (by positivity)

#print axioms increment
end
end Crease.Balance
