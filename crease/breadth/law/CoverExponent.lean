import CoverCompiler

/-!
Quantitative fixed-composition success exponents. The estimate includes
both the low-rate and high-rate regimes with no regularity assumptions on
the joint table. All logarithms are natural.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype Real
open scoped Classical
noncomputable section
variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

/-- The log count predicted by the empirical channel and list size. -/
def prediction (x : I → A) (y : I → B) (r : ℕ) :=
  card I * entropy x - max 0 (card I * information x y - log r)

/-- Uniform in both the table and the list size. -/
def uncertainty (I A B : Type) [Fintype I] [Fintype A] [Fintype B] :=
  (4 + 2 * card A + card B + card A * card B : ℝ) * (1 + log (card I + 1 : ℝ))

private lemma max_error {a b E : ℝ} (h : |a-b| ≤ E) :
    |max 0 a - max 0 b| ≤ E := by
  have hp := (abs_nonneg _).trans h
  obtain ⟨lo,hi⟩ := abs_le.mp h
  apply abs_le.mpr
  constructor
  · rcases le_total 0 b with hb|hb
    · rw [max_eq_right hb]
      linarith [le_max_right (0:ℝ) a]
    · rw [max_eq_left hb]
      linarith [le_max_left (0:ℝ) a]
  · rcases le_total 0 a with ha|ha
    · rw [max_eq_right ha]
      linarith [le_max_right (0:ℝ) b]
    · rw [max_eq_left ha]
      linarith [le_max_left (0:ℝ) b]

private theorem log_factor {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    log (min 1 (a*b)) = -max 0 (-log b - log a) := by
  have h := log_mul ha.ne' hb.ne'
  rcases le_total 1 (a*b) with le|le
  · have l := log_nonneg le
    rw [min_eq_left le,log_one,max_eq_left (by linarith : -log b - log a ≤ 0),neg_zero]
  · have l := log_nonpos (mul_pos ha hb).le le
    rw [min_eq_right le,max_eq_right (by linarith : 0 ≤ -log b - log a)]
    linarith

theorem prediction_error (x : I → A) (y : I → B) {r : ℕ} (hr : 0 < r)
    (hm : 0 < card I) :
    |log (card (Words x) * min 1 (r * chance x y)) - prediction x y r| ≤
      uncertainty I A B := by
  have hc := chance_pos x y
  have hx : (0:ℝ) < card (Words x) := Nat.cast_pos.mpr (words_pos x)
  have hp : (0:ℝ) < r := Nat.cast_pos.mpr hr
  rw [log_mul hx.ne' (by positivity),log_factor hp hc,prediction]
  have err := chance_error x y hm
  rw [← sub_sub_sub_cancel_right _ _ (log r)] at err
  have hm' := abs_le.mp (max_error err)
  have hw := abs_le.mp (words_error x hm)
  unfold uncertainty
  apply abs_le.mpr
  constructor <;> linarith

/-- The exponential scale holds uniformly, including r=1. -/
theorem sandwich (x : I → A) (y : I → B) {r : ℕ} (hr : 0 < r) (hm : 0 < card I) :
    (∃ l : Fin r → Words y, exp (prediction x y r - uncertainty I A B) / 2 ≤
      (covered x y l : ℝ)) ∧
    (∀ l : Fin r → Words y, (covered x y l : ℝ) ≤
      exp (prediction x y r + uncertainty I A B)) := by
  obtain ⟨lo,hi⟩ := abs_le.mp (prediction_error x y hr hm)
  have hc := chance_pos x y
  have hx : (0:ℝ) < card (Words x) := Nat.cast_pos.mpr (words_pos x)
  have pos : (0:ℝ) < card (Words x) * min 1 (r * chance x y) := by positivity
  constructor
  · obtain ⟨l,hl⟩ := half_cover x y r
    refine ⟨l,le_trans ?_ hl⟩
    apply div_le_div_of_nonneg_right _ (by norm_num)
    exact (exp_le_exp.mpr (show prediction x y r - uncertainty I A B ≤
      log (card (Words x) * min 1 (r * chance x y)) by linarith)).trans_eq (exp_log pos)
  · intro l
    exact (cover_upper x y r l).trans ((log_le_iff_le_exp pos).mp (by linarith))

end
end Crease.Entropy.Breadth.Cover
