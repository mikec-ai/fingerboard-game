import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
The finite alphabets and distortion in the breadth question. A choice of a
reconstruction channel is represented by the entire joint mass table with
fixed first marginal. This avoids any convention on null input rows.
-/
noncomputable section
namespace Crease.Law.Pool
open Finset

abbrev Word (k : ℕ) := Fin k → Bool

structure Source (k : ℕ) where
  p : Word k → ℝ
  nn : ∀ x, 0 ≤ p x
  total : ∑ x, p x = 1

variable {k : ℕ}

structure Joint (P : Source k) where
  p : Word k → Word k → ℝ
  nn : ∀ x y, 0 ≤ p x y
  rows : ∀ x, ∑ y, p x y = P.p x

def weight (y : Word k) : ℝ := ∑ i, if y i then (1:ℝ) else 0

def hamming (x y : Word k) : ℝ := ∑ i, if x i = y i then (0:ℝ) else 1

lemma weight_nn (y : Word k) : 0 ≤ weight y := by
  apply sum_nonneg; intro i _; split <;> simp

lemma hamming_nn (x y : Word k) : 0 ≤ hamming x y := by
  apply sum_nonneg; intro i _; split <;> simp

@[simp] lemma hamming_self (x : Word k) : hamming x x = 0 := by simp [hamming]

lemma hamming_zero {x y : Word k} (h : hamming x y = 0) : x = y := by
  unfold hamming at h
  have eq := (sum_eq_zero_iff_of_nonneg (fun i _ => by split <;> simp)).mp h
  funext i
  simpa using eq i (mem_univ i)

def Joint.out {P : Source k} (J : Joint P) : Source k where
  p y := ∑ x, J.p x y
  nn y := sum_nonneg fun x _ => J.nn x y
  total := by rw [sum_comm]; simp only [J.rows, P.total]

def entropy (P : Source k) : ℝ := (∑ x, -(P.p x * Real.log (P.p x))) / Real.log 2

def load (P : Source k) : ℝ := ∑ y, P.p y * weight y

variable {P : Source k}

def distortion (J : Joint P) : ℝ := ∑ x, ∑ y, J.p x y * hamming x y

def hPair (J : Joint P) : ℝ :=
  (∑ x, ∑ y, -(J.p x y * Real.log (J.p x y))) / Real.log 2

/-- Mutual information in bits over one full block. -/
def info (J : Joint P) : ℝ := entropy P + entropy J.out - hPair J

lemma load_nn (P : Source k) : 0 ≤ load P :=
  sum_nonneg fun y _ => mul_nonneg (P.nn y) (weight_nn y)

lemma distortion_nn (J : Joint P) : 0 ≤ distortion J :=
  sum_nonneg fun x _ => sum_nonneg fun y _ => mul_nonneg (J.nn x y) (hamming_nn x y)

lemma log_two_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)

/-- The pointwise supporting line for the relative entropy inequality.
It applies on null rows and columns since support is only required at u > 0. -/
lemma gibbs_cell {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) (hs : 0 < u → 0 < v) :
    u * Real.log v - u * Real.log u ≤ v - u := by
  rcases hu.eq_or_lt with h|h
  · simpa [← h]
  have ineq := mul_le_mul_of_nonneg_left
    (Real.log_le_sub_one_of_pos (div_pos (hs h) h)) h.le
  rw [Real.log_div (hs h).ne' h.ne', mul_sub, mul_sub, mul_div_cancel₀ _ h.ne', mul_one] at ineq
  exact ineq

lemma info_nn (J : Joint P) : 0 ≤ info J := by
  have cell (x y : Word k) :
      J.p x y * Real.log (P.p x) + J.p x y * Real.log (J.out.p y) -
        J.p x y * Real.log (J.p x y) ≤ P.p x * J.out.p y - J.p x y := by
    have support (h : 0 < J.p x y) : 0 < P.p x ∧ 0 < J.out.p y := by
      constructor
      · rw [← J.rows x]
        exact lt_of_lt_of_le h (single_le_sum (f := J.p x) (fun i _ => J.nn x i) (mem_univ y))
      · exact lt_of_lt_of_le h (single_le_sum (f := fun t => J.p t y)
          (fun i _ => J.nn i y) (mem_univ x))
    have g := gibbs_cell (J.nn x y) (mul_nonneg (P.nn x) (J.out.nn y))
      (fun h => mul_pos (support h).1 (support h).2)
    rcases (J.nn x y).eq_or_lt with h|h
    · simpa [← h] using g
    · rw [Real.log_mul (support h).1.ne' (support h).2.ne', mul_add] at g
      exact g
  have b := sum_le_sum (s := univ) (fun x _ => sum_le_sum (s := univ) (fun y _ => cell x y))
  simp only [sum_sub_distrib, sum_add_distrib, ← sum_mul, ← mul_sum, J.rows, J.out.total,
    mul_one, sub_self, sum_const_zero] at b
  have eq : ∑ x, ∑ y, J.p x y * Real.log (J.out.p y) =
      ∑ y, J.out.p y * Real.log (J.out.p y) := by
    rw [sum_comm]
    simp only [← sum_mul]
    rfl
  unfold info entropy hPair
  simp only [sum_neg_distrib]
  rw [← add_div, ← sub_div]
  apply div_nonneg _ log_two_pos.le
  rw [eq] at b
  linarith

def diagonal (P : Source k) : Joint P where
  p x y := if y = x then P.p x else 0
  nn x _ := by split; exact P.nn x; exact le_rfl
  rows x := by simp

@[simp] lemma diagonal_out (P : Source k) : (diagonal P).out = P := by
  have eq : (diagonal P).out.p = P.p := by
    funext y
    simp [Joint.out, diagonal]
  have ext (A B : Source k) (h : A.p = B.p) : A = B := by
    cases A; cases B; simp_all
  exact ext _ _ eq

@[simp] lemma diagonal_distortion (P : Source k) : distortion (diagonal P) = 0 := by
  apply sum_eq_zero
  intro x _
  rw [Fintype.sum_eq_single x]
  · simp
  · intro y hy
    simp [diagonal, hy]

@[simp] lemma diagonal_info (P : Source k) : info (diagonal P) = entropy P := by
  have joint : hPair (diagonal P) = entropy P := by
    unfold hPair entropy
    congr 1
    apply sum_congr rfl
    intro x _
    rw [Fintype.sum_eq_single x]
    · simp [diagonal]
    intro y hy
    simp [diagonal, hy]
  rw [info, diagonal_out, joint, add_sub_cancel_right]

/-- No errors on average forces the entire reconstruction law, including
all mass-zero entries. -/
theorem exact_iff (J : Joint P) : distortion J = 0 ↔ J = diagonal P := by
  refine ⟨fun hz => ?_, fun e => e ▸ diagonal_distortion P⟩
  have prod (x y : Word k) : J.p x y * hamming x y = 0 := by
    have leRow := single_le_sum (s := univ)
      (f := fun a => ∑ b, J.p a b * hamming a b)
      (fun a _ => sum_nonneg fun b _ => mul_nonneg (J.nn a b) (hamming_nn a b)) (mem_univ x)
    have leCell := single_le_sum (s := univ)
      (f := fun b => J.p x b * hamming x b)
      (fun b _ => mul_nonneg (J.nn x b) (hamming_nn x b)) (mem_univ y)
    exact le_antisymm (leCell.trans (leRow.trans hz.le))
      (mul_nonneg (J.nn x y) (hamming_nn x y))
  have off (x y : Word k) (h : y ≠ x) : J.p x y = 0 :=
    (mul_eq_zero.mp (prod x y)).resolve_right fun e => h (hamming_zero e).symm
  have eq : J.p = (diagonal P).p := by
    funext x y
    by_cases h : y = x
    · subst y
      simpa [diagonal] using ((Fintype.sum_eq_single x (off x)).symm.trans (J.rows x))
    · simp [off x y h, diagonal, h]
  cases J
  simp_all [diagonal]

-- Generate the equations here so independent imports reuse one declaration.
#print equations weight
#print equations entropy
#print equations load
#print equations distortion

end Crease.Law.Pool
