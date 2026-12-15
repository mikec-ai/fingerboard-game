import PoolWindow
import PoolGlue

/-! Cyclic k-block profiles at a fixed proposed reconstruction. The
estimate is finite, uniform in the word, and pays no boundary penalty. -/
noncomputable section
namespace Crease.Law.Pool
open Finset
variable {k n : ℕ}

def cyclicWindow (e : k ≤ n) (x : Word n) (j : Fin n) : Word k :=
  fun i => x (j + Fin.castLE e i)

def maskAt (e : k ≤ n) (j : Fin n) : Finset (Fin n) :=
  univ.image (fun i : Fin k => j + Fin.castLE e i)

lemma window_iff (e : k ≤ n) (x z : Word n) (j : Fin n) :
    cyclicWindow e x j = cyclicWindow e z j ↔ ∀ i ∈ maskAt e j, x i = z i := by
  constructor
  · intro h i hi
    obtain ⟨i,_,rfl⟩ := mem_image.mp hi
    exact congrFun h i
  intro h
  funext i
  exact h _ (mem_image.mpr ⟨i,mem_univ _,rfl⟩)

lemma regular (e : k ≤ n) (i : Fin n) :
    (univ.filter fun j : Fin n => i ∈ maskAt e j).card = k := by
  letI : NeZero n := ⟨Nat.ne_of_gt (lt_of_le_of_lt (Nat.zero_le i.val) i.isLt)⟩
  let f := fun a : Fin k => i - Fin.castLE e a
  have inj : Function.Injective f := by
    intro a b hab
    exact Fin.castLE_injective e (sub_right_inj.mp hab)
  have sets : (univ.filter fun j : Fin n => i ∈ maskAt e j) = univ.image f := by
    ext j
    simp only [mem_filter, mem_univ, true_and, maskAt, mem_image, f, sub_eq_iff_eq_add]
    constructor <;> rintro ⟨a,h⟩ <;> exact ⟨a,h.symm⟩
  rw [sets, card_image_of_injective _ inj, card_univ,Fintype.card_fin]

/-- Equality to the normalized counts of *all* n windows. -/
def HasProfile {P : Source k} (J : Joint P) (e : k ≤ n) (x y : Word n) : Prop :=
  ∀ a b, Count.count (fun j => (cyclicWindow e x j, cyclicWindow e y j)) (a,b) = n * J.p a b

theorem cyclic_volume {P : Source k} (J : Joint P) (hk : 0 < k) (e : k ≤ n)
    (y : Word n) (A : Finset (Word n)) (h : ∀ x ∈ A, HasProfile J e x y) :
    (A.card : ℝ) ≤ Real.exp ((entropy P - info J) * Real.log 2 / k * n) := by
  let f : Fin n → A → Word k := fun i w => cyclicWindow e w.val i
  have prof : Count.Matches J f (cyclicWindow e y) := by
    intro w u v
    rw [Fintype.card_fin]
    exact h _ w.property u v
  have r := Count.profile_volume J (fun w : A => w.val) Subtype.val_injective
    (maskAt e) (regular e) f (fun j u v => window_iff e u.val v.val j) (cyclicWindow e y)
    prof hk
  simpa only [Fintype.card_coe,Fintype.card_fin] using r

/-- Test statistics are read directly from the empirical joint law. -/
lemma HasProfile.test {P : Source k} {J : Joint P} {e : k ≤ n} {x y : Word n}
    (h : HasProfile J e x y) (g : Word k → Word k → ℝ) :
    ∑ j, g (cyclicWindow e x j) (cyclicWindow e y j) = (n:ℝ) * J.eval g := by
  let f := fun j => (cyclicWindow e x j, cyclicWindow e y j)
  have sum := Count.weighted f (fun p => g p.1 p.2)
  rw [Fintype.sum_prod_type] at sum
  unfold f at sum
  rw [← sum]
  unfold HasProfile at h
  simp only [h, Joint.eval, mul_sum, mul_assoc]

lemma cyclic_sum (e : k ≤ n) (f : Fin n → ℝ) :
    ∑ j : Fin n, ∑ i : Fin k, f (j + Fin.castLE e i) = (k:ℝ) * ∑ j, f j := by
  by_cases hn : n = 0
  · subst n
    simp
  letI : NeZero n := ⟨hn⟩
  have eq (i : Fin k) : ∑ j, f (j + Fin.castLE e i) = ∑ j, f j :=
    Fintype.sum_equiv (Equiv.addRight (Fin.castLE e i)) _ _ (fun _ => rfl)
  rw [sum_comm]
  simp_rw [eq]
  rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul]

theorem HasProfile.charges {P : Source k} {J : Joint P} {e : k ≤ n} {x y : Word n}
    (h : HasProfile J e x y) :
    k * hamming x y = n * distortion J ∧ k * weight y = n * load J.out := by
  constructor
  · have test := h.test hamming
    rw [← show J.eval hamming = distortion J from rfl, ← test]
    exact (cyclic_sum e (fun i => if x i = y i then 0 else 1)).symm
  · have test := h.test (fun _ b => weight b)
    rw [eval_out] at test
    unfold load
    rw [← test]
    exact (cyclic_sum e (fun i => if y i then 1 else 0)).symm

end Crease.Law.Pool
