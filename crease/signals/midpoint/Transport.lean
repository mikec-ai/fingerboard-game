import Mathlib.Data.Complex.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/- A direct polynomial proof of the four-relation estimate. No division by
   a Fourier coefficient, unit phase or lower bound on a modulus is assumed. -/
namespace Midpoint
open Complex
open scoped ComplexConjugate

/-- Four times the pointwise deficit after setting aside vertex deficits. -/
def loss (x y u v : ℂ) : ℝ :=
  normSq x ^ 2 + normSq y ^ 2 + normSq u ^ 2 + normSq v ^ 2 -
    4 * (x * y * conj (u * v)).re

private theorem split_loss (x y u v : ℂ) :
    loss x y u v = (normSq x - normSq y)^2 + (normSq u - normSq v)^2 +
      2 * normSq (x*y-u*v) := by
  unfold loss
  rw [normSq_sub, normSq_mul x y, normSq_mul u v]
  ring

private theorem estimates (x y u v : ℂ) :
    2 * normSq (x*y-u*v) ≤ loss x y u v ∧
    (normSq x - normSq y)^2 ≤ loss x y u v ∧
    (normSq u - normSq y)^2 ≤ loss x y u v ∧
    (normSq v - normSq y)^2 ≤ loss x y u v := by
  have h : ∀ a b c d : ℂ, (normSq a - normSq b)^2 ≤ loss a b c d := by
    intro a b c d
    rw [split_loss]
    linarith only [sq_nonneg (normSq c - normSq d), normSq_nonneg (a*b-c*d)]
  refine ⟨?_,h x y u v,?_,?_⟩
  · rw [split_loss]
    linarith only [sq_nonneg (normSq x - normSq y), sq_nonneg (normSq u - normSq v)]
  · have h' := h (conj u) y (conj x) v
    unfold loss at *
    simp only [normSq_conj, map_mul, starRingEnd_self_apply] at h' ⊢
    convert h' using 2
    · ring
    · congr 2
      ring
  · have h' := h (conj v) y (conj x) u
    unfold loss at *
    simp only [normSq_conj, map_mul, starRingEnd_self_apply] at h' ⊢
    convert h' using 2
    · ring
    · congr 2
      ring

private theorem upper (x y u v : ℂ) :
    loss x y u v ≤ 2*(normSq x ^ 2 + normSq y ^ 2 + normSq u ^ 2 + normSq v ^ 2) := by
  have h := (estimates (-x) y u v).1
  have h' := (mul_nonneg (by norm_num : (0:ℝ) ≤ 2)
    (normSq_nonneg (-x*y-u*v))).trans h
  unfold loss at *
  simp only [normSq_neg, neg_mul, neg_re] at h'
  linarith only [h']

private theorem tri (x y z : ℝ) :
    (x-z)^2 ≤ 2*((x-y)^2+(z-y)^2) := by
  linarith only [sq_nonneg (x+z-2*y)]

private theorem four (x y u v : ℂ) :
    normSq ((x+y)-(u+v)) ≤ 4 * (normSq x + normSq y + normSq u + normSq v) := by
  have hadd : ∀ a b : ℂ, normSq (a+b) ≤ 2*(normSq a + normSq b) := by
    intro a b
    have h := normSq_nonneg (a-b)
    rw [normSq_sub] at h
    rw [normSq_add]
    linarith only [h]
  have hsub : normSq ((x+y)-(u+v)) ≤ 2*(normSq (x+y)+normSq (u+v)) := by
    simpa only [sub_eq_add_neg,normSq_neg] using hadd (x+y) (-(u+v))
  linarith only [hsub,hadd x y,hadd u v]

private theorem rescale {X A E : ℝ} (hx : (X-A)^2 ≤ 2*E)
    (ha : 0 ≤ A) (he : 2*E < A^2) : X ≤ 2*A := by
  by_contra! h
  have hh := mul_nonneg (show 0 ≤ X-2*A by linarith) (show 0 ≤ X by linarith)
  linarith only [hx,he,hh]

private theorem small {X A E : ℝ} (hx : (X-A)^2 ≤ 2*E)
    (he : A^2 ≤ 2*E) : X^2 ≤ 8*E := by
  linarith only [hx,he,tri X A 0]


/-- A targeted relation is controlled by four auxiliary relations at
the same frequency, even if some of the ten inputs coincide or vanish. -/
theorem transport (x y u v a b c r s p : ℂ) :
    loss x y u v ≤ 64 * (loss x a r b + loss y b s c + loss u a p c + loss v p r s) := by
  let E := loss x a r b + loss y b s c + loss u a p c + loss v p r s
  obtain ⟨e1,hx,hr,hb⟩ := estimates x a r b
  obtain ⟨e2,hy,_,_⟩ := estimates y b s c
  obtain ⟨e3,hu,hp,hc⟩ := estimates u a p c
  obtain ⟨e4,hv,_,_⟩ := estimates v p r s
  have nn : ∀ a b c d : ℂ, 0 ≤ loss a b c d := fun a b c d =>
    (sq_nonneg _).trans (estimates a b c d).2.1
  have n1 := nn x a r b
  have n2 := nn y b s c
  have n3 := nn u a p c
  have n4 := nn v p r s
  have nx : (normSq x-normSq a)^2 ≤ 2*E := by unfold E; linarith only [hx,n1,n2,n3,n4]
  have nu : (normSq u-normSq a)^2 ≤ 2*E := by unfold E; linarith only [hu,n1,n2,n3,n4]
  have ny : (normSq y-normSq a)^2 ≤ 2*E := by
    unfold E
    linarith only [tri (normSq y) (normSq b) (normSq a),hy,hb,n3,n4]
  have nv : (normSq v-normSq a)^2 ≤ 2*E := by
    unfold E
    linarith only [tri (normSq v) (normSq p) (normSq a),hv,hp,n1,n2]
  change loss x y u v ≤ 64*E
  by_cases h : normSq a ^ 2 ≤ 2 * E
  · linarith only [upper x y u v,small nx h,small ny h,small nu h,small nv h]
  have hlarge := lt_of_not_ge h
  have ha : 0 < normSq a := by
    have he : 0 ≤ E := by unfold E; linarith only [n1,n2,n3,n4]
    exact lt_of_le_of_ne (normSq_nonneg a) (fun hh => by rw [← hh] at hlarge; linarith)
  have nr : (normSq r-normSq a)^2 ≤ 2*E := by unfold E; linarith only [hr,n1,n2,n3,n4]
  have nc : (normSq c-normSq a)^2 ≤ 2*E := by unfold E; linarith only [hc,n1,n2,n3,n4]
  have factor : ∀ w z : ℂ, (normSq w - normSq a)^2 ≤ 2*E →
      normSq (w*z) ≤ 2*normSq a * normSq z := by
    intro w z hw
    rw [normSq_mul]
    exact mul_le_mul_of_nonneg_right (rescale hw ha.le hlarge) (normSq_nonneg z)
  have hbound : normSq (x*y-u*v) ≤ 4*E := by
    apply le_of_mul_le_mul_left _ ha
    rw [← normSq_mul]
    have ident : a*(x*y-u*v) = (y*(x*a-r*b)+r*(y*b-s*c)) -
        (v*(u*a-p*c)+c*(v*p-r*s)) := by ring
    rw [ident]
    refine le_trans (four _ _ _ _) ?_
    have hsum := mul_le_mul_of_nonneg_left
      (add_le_add (add_le_add (add_le_add e1 e2) e3) e4) ha.le
    unfold E at *
    linarith only [hsum, factor y (x*a-r*b) ny, factor r (y*b-s*c) nr,
      factor v (u*a-p*c) nv, factor c (v*p-r*s) nc]
  rw [split_loss]
  linarith only [nx,ny,nu,nv,tri (normSq x) (normSq a) (normSq y),
    tri (normSq u) (normSq a) (normSq v),hbound, sq_nonneg (normSq x - normSq a)]

end Midpoint
