import PoolGlue

/-! A charged pair of consecutive symbols transmits no more mutual
information than the sum of the two constituent reconstruction channels. -/
noncomputable section
namespace Crease.Law.Pool
open Finset
variable {k l : ℕ} {P : Source k} {Q : Source l} {R : Source (k+l)}

lemma conditional_formula (J : Joint P) :
    J.eval (fun x y => Real.log (J.kernel x y)) =
      (entropy P - hPair J) * Real.log 2 := by
  have step (x y : Word k) :
      J.p x y * Real.log (J.kernel x y) =
        J.p x y * Real.log (J.p x y) - J.p x y * Real.log (P.p x) := by
    rcases (J.nn x y).eq_or_lt with h|h
    · simp [← h]
    have hp : 0 < P.p x := by
      rw [← J.rows x]
      exact lt_of_lt_of_le h (single_le_sum (f := J.p x) (fun i _ => J.nn x i) (mem_univ y))
    rw [Joint.kernel, if_neg hp.ne', Real.log_div h.ne' hp.ne', mul_sub]
  unfold Joint.eval entropy hPair
  rw [sub_mul, div_mul_cancel₀ _ log_two_pos.ne', div_mul_cancel₀ _ log_two_pos.ne']
  simp_rw [step, sum_sub_distrib, ← sum_mul, J.rows, sum_neg_distrib]
  ring

lemma out_marginals (h : Marginals P Q R) (J : Joint P) (K : Joint Q) :
    Marginals J.out K.out (glue J K R).out := by
  constructor
  · intro f
    have e := eval_split h J K (fun _ y => f y) (fun _ _ => 0)
    simpa only [add_zero, eval_out, mul_zero, sum_const_zero] using e
  · intro g
    have e := eval_split h J K (fun _ _ => 0) (fun _ y => g y)
    simpa only [zero_add, eval_out, mul_zero, sum_const_zero] using e

lemma entropy_subadd (h : Marginals P Q R) : entropy R ≤ entropy P + entropy Q := by
  let s (z : Word (k+l)) := P.p (left z) * Q.p (right z)
  have hs : ∑ z, s z = 1 := by
    rw [show (∑ z, s z) = (∑ x, P.p x) * ∑ y, Q.p y from factor P.p Q.p,
      P.total, Q.total, one_mul]
  have pos (z : Word (k+l)) (hz : 0 < R.p z) :
      0 < P.p (left z) ∧ 0 < Q.p (right z) := by
    constructor
    · have e := h.fst (fun x => if x = left z then 1 else 0)
      simp only [mul_ite, mul_one, mul_zero, sum_ite_eq', mem_univ, ↓reduceIte] at e
      rw [← e]
      apply lt_of_lt_of_le _ (single_le_sum (f := fun t => if left t = left z then R.p t else 0)
        (fun t _ => by dsimp only; split; exact R.nn t; exact le_rfl) (mem_univ z))
      simpa
    · have e := h.snd (fun y => if y = right z then 1 else 0)
      simp only [mul_ite, mul_one, mul_zero, sum_ite_eq', mem_univ, ↓reduceIte] at e
      rw [← e]
      apply lt_of_lt_of_le _ (single_le_sum (f := fun t => if right t = right z then R.p t else 0)
        (fun t _ => by dsimp only; split; exact R.nn t; exact le_rfl) (mem_univ z))
      simpa
  have cell (z : Word (k+l)) :
      R.p z * Real.log (P.p (left z)) + R.p z * Real.log (Q.p (right z)) -
        R.p z * Real.log (R.p z) ≤ s z - R.p z := by
    have g := gibbs_cell (R.nn z) (mul_nonneg (P.nn (left z)) (Q.nn (right z)))
      (fun h => mul_pos (pos z h).1 (pos z h).2)
    unfold s
    rcases (R.nn z).eq_or_lt with e|e
    · simpa [← e] using g
    rw [Real.log_mul (pos z e).1.ne' (pos z e).2.ne', mul_add] at g
    exact g
  have g := sum_le_sum (s := univ) (fun z _ => cell z)
  rw [sum_sub_distrib, sum_add_distrib, sum_sub_distrib, hs, R.total,
      h.fst (fun x => Real.log (P.p x)), h.snd (fun y => Real.log (Q.p y))] at g
  unfold entropy
  rw [← add_div]
  apply div_le_div_of_nonneg_right _ log_two_pos.le
  simp only [sum_neg_distrib]
  linarith

lemma log_kernel_add (h : Marginals P Q R) (J : Joint P) (K : Joint Q) :
    (glue J K R).eval (fun x y => Real.log ((glue J K R).kernel x y)) =
      J.eval (fun x y => Real.log (J.kernel x y)) +
      K.eval (fun x y => Real.log (K.kernel x y)) := by
  rw [← eval_split h J K (fun x y => Real.log (J.kernel x y))
                        (fun x y => Real.log (K.kernel x y))]
  unfold Joint.eval
  apply sum_congr rfl
  intro x _
  apply sum_congr rfl
  intro y _
  by_cases e : (glue J K R).p x y = 0
  · rw [e, zero_mul, zero_mul]
  change R.p x * (J.kernel (left x) (left y) * K.kernel (right x) (right y)) ≠ 0 at e
  have hx : R.p x ≠ 0 := left_ne_zero_of_mul e
  have nz := right_ne_zero_of_mul e
  dsimp only
  rw [Joint.kernel, if_neg hx, show (glue J K R).p x y / R.p x =
        J.kernel (left x) (left y) * K.kernel (right x) (right y) by
          unfold glue; exact mul_div_cancel_left₀ _ hx,
       Real.log_mul (left_ne_zero_of_mul nz) (right_ne_zero_of_mul nz)]

theorem information_glue (h : Marginals P Q R) (J : Joint P) (K : Joint Q) :
    info (glue J K R) ≤ info J + info K := by
  have e := log_kernel_add h J K
  rw [conditional_formula, conditional_formula, conditional_formula, ← add_mul] at e
  have eq := mul_right_cancel₀ log_two_pos.ne' e
  have out := entropy_subadd (out_marginals h J K)
  unfold info
  linarith

end Crease.Law.Pool
