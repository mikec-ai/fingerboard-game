import PoolLaw

/-! Conditional product reconstruction for consecutive blocks. Only the
source's two marginal laws are prescribed. In particular no independence of
adjacent input blocks is assumed. -/
noncomputable section
namespace Crease.Law.Pool
open Finset
variable {k l : ℕ} {P : Source k} {Q : Source l} {R : Source (k+l)}

def Joint.kernel (J : Joint P) (x y : Word k) : ℝ :=
  if P.p x = 0 then (if y = x then 1 else 0) else J.p x y / P.p x

lemma Joint.kernel_nn (J : Joint P) (x y : Word k) : 0 ≤ J.kernel x y := by
  rw [kernel]
  split
  · split <;> simp
  exact div_nonneg (J.nn x y) (P.nn x)

lemma Joint.kernel_total (J : Joint P) (x : Word k) : ∑ y, J.kernel x y = 1 := by
  by_cases h : P.p x = 0
  · simp [kernel, h]
  simp only [kernel, h, ↓reduceIte, div_eq_mul_inv, ← sum_mul, rows, mul_inv_cancel₀ h]

lemma Joint.recover (J : Joint P) (x y : Word k) : P.p x * J.kernel x y = J.p x y := by
  unfold Joint.kernel
  split
  · rename_i h
    have u := single_le_sum (s := univ) (f := J.p x) (fun i _ => J.nn x i) (mem_univ y)
    rw [J.rows, h] at u
    rw [h, zero_mul]
    exact le_antisymm (J.nn x y) u
  · exact mul_div_cancel₀ _ (by assumption)

def split (k l : ℕ) : Word (k+l) ≃ Word k × Word l := (Fin.appendEquiv k l).symm
def left (x : Word (k+l)) := (split k l x).1
def right (x : Word (k+l)) := (split k l x).2

lemma weight_split (x : Word (k+l)) :
    weight x = weight (left x) + weight (right x) := by
  obtain ⟨⟨u,v⟩,rfl⟩ := (split k l).symm.surjective x
  unfold left right
  rw [Equiv.apply_symm_apply]
  unfold weight
  rw [Fin.sum_univ_add]
  simp [split,Fin.append_left,Fin.append_right]

lemma hamming_split (x y : Word (k+l)) :
    hamming x y = hamming (left x) (left y) + hamming (right x) (right y) := by
  obtain ⟨⟨u,v⟩,rfl⟩ := (split k l).symm.surjective x
  obtain ⟨⟨s,t⟩,rfl⟩ := (split k l).symm.surjective y
  unfold left right
  rw [Equiv.apply_symm_apply, Equiv.apply_symm_apply]
  unfold hamming
  rw [Fin.sum_univ_add]
  simp [split,Fin.append_left,Fin.append_right]

lemma factor (f : Word k → ℝ) (g : Word l → ℝ) :
    (∑ x : Word (k+l), f (left x) * g (right x)) = (∑ x, f x) * ∑ y, g y := by
  rw [Fintype.sum_equiv (split k l) (fun x => f (left x) * g (right x)) (fun p => f p.1 * g p.2) (fun _ => rfl),
      Fintype.sum_prod_type]
  simp only [← mul_sum, ← sum_mul]

structure Marginals (P : Source k) (Q : Source l) (R : Source (k+l)) : Prop where
  fst : ∀ f : Word k → ℝ, ∑ z, R.p z * f (left z) = ∑ x, P.p x * f x
  snd : ∀ g : Word l → ℝ, ∑ z, R.p z * g (right z) = ∑ y, Q.p y * g y

def glue (J : Joint P) (K : Joint Q) (R : Source (k+l)) : Joint R where
  p x y := R.p x * (J.kernel (left x) (left y) * K.kernel (right x) (right y))
  nn x y := mul_nonneg (R.nn x) (mul_nonneg (J.kernel_nn _ _) (K.kernel_nn _ _))
  rows x := by
    rw [← mul_sum, factor]
    simp [Joint.kernel_total]

def Joint.eval (J : Joint P) (f : Word k → Word k → ℝ) : ℝ :=
  ∑ x, ∑ y, J.p x y * f x y

lemma eval_add (J : Joint P) (f g : Word k → Word k → ℝ) :
    J.eval (fun x y => f x y + g x y) = J.eval f + J.eval g := by
  simp only [Joint.eval, mul_add, sum_add_distrib]

lemma eval_sub (J : Joint P) (f g : Word k → Word k → ℝ) :
    J.eval (fun x y => f x y - g x y) = J.eval f - J.eval g := by
  simp only [Joint.eval, mul_sub, sum_sub_distrib]

lemma eval_out (J : Joint P) (f : Word k → ℝ) :
    J.eval (fun _ y => f y) = ∑ y, J.out.p y * f y := by
  unfold Joint.eval
  rw [sum_comm]
  simp only [← sum_mul]
  rfl

lemma eval_split (h : Marginals P Q R) (J : Joint P) (K : Joint Q)
    (f : Word k → Word k → ℝ) (g : Word l → Word l → ℝ) :
    (glue J K R).eval (fun x y => f (left x) (left y) + g (right x) (right y)) =
      J.eval f + K.eval g := by
  have aux (x : Word (k+l)) :
      (∑ y, (glue J K R).p x y * (f (left x) (left y) + g (right x) (right y))) =
        R.p x * (∑ a, J.kernel (left x) a * f (left x) a) +
        R.p x * (∑ b, K.kernel (right x) b * g (right x) b) := by
    have hxy (y : Word (k+l)) :
        (glue J K R).p x y * (f (left x) (left y) + g (right x) (right y)) =
          R.p x * ((J.kernel (left x) (left y) * f (left x) (left y)) *
            K.kernel (right x) (right y)) +
          R.p x * (J.kernel (left x) (left y) *
            (K.kernel (right x) (right y) * g (right x) (right y))) := by
      change R.p x * (_ * _) * _ = _
      ring
    simp_rw [hxy]
    rw [sum_add_distrib, ← mul_sum, ← mul_sum,
        factor (fun a => J.kernel (left x) a * f (left x) a) (K.kernel (right x)),
        factor (J.kernel (left x)) (fun b => K.kernel (right x) b * g (right x) b),
        J.kernel_total,K.kernel_total,mul_one,one_mul]
  unfold Joint.eval
  simp_rw [aux]
  rw [sum_add_distrib, h.fst (fun u => ∑ a, J.kernel u a * f u a),
    h.snd (fun v => ∑ b, K.kernel v b * g v b)]
  simp only [mul_sum, ← mul_assoc, Joint.recover]

lemma distortion_glue (h : Marginals P Q R) (J : Joint P) (K : Joint Q) :
    distortion (glue J K R) = distortion J + distortion K := by
  rw [show distortion (glue J K R) = (glue J K R).eval hamming from rfl]
  have hh : @hamming (k+l) = fun x y =>
      hamming (left x) (left y) + hamming (right x) (right y) :=
    funext fun x => funext fun y => hamming_split x y
  rw [hh, eval_split h J K hamming hamming]
  rfl

lemma load_glue (h : Marginals P Q R) (J : Joint P) (K : Joint Q) :
    load (glue J K R).out = load J.out + load K.out := by
  unfold load
  rw [← eval_out, ← eval_out, ← eval_out]
  have hw : @weight (k+l) = fun y => weight (left y) + weight (right y) :=
    funext fun y => weight_split y
  rw [hw]
  exact eval_split h J K (fun _ y => weight y) (fun _ y => weight y)

end Crease.Law.Pool
