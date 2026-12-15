import PoolSharp
import FairLimit

/-! A product reference distribution gives the one-coordinate conditional
entropy bound without requiring a chain rule or coordinate independence
of the reconstruction. The source may be arbitrary in this file. -/

open Finset Real
noncomputable section
namespace Crease.Law.Fair
open Pool
variable {k : ℕ} {P : Source k} (J : Joint P)

/-- Total expected number of occurrences of a particular bit pair. -/
def cells (a b : Bool) : ℝ :=
  ∑ x, ∑ y, J.p x y * (∑ i, if x i = a ∧ y i = b then 1 else 0)

theorem cells_nn (a b : Bool) : 0 ≤ cells J a b := by
  apply sum_nonneg; intro x _
  apply sum_nonneg; intro y _
  apply mul_nonneg (J.nn x y)
  exact sum_nonneg fun i _ => by split <;> simp

theorem cells_pos {x y : Word k} (h : 0 < J.p x y) (i : Fin k) :
    0 < cells J (x i) (y i) := by
  unfold cells
  refine lt_of_lt_of_le ?_ (single_le_sum (a:=x) (fun u _ =>
    sum_nonneg fun v _ => mul_nonneg (J.nn u v)
      (sum_nonneg fun j _ => by split <;> simp)) (mem_univ x))
  refine lt_of_lt_of_le ?_ (single_le_sum (a:=y) (fun v _ =>
    mul_nonneg (J.nn x v) (sum_nonneg fun j _ => by split <;> simp)) (mem_univ y))
  apply mul_pos h
  refine lt_of_lt_of_le ?_ (single_le_sum (a:=i) (fun j _ => by split <;> simp) (mem_univ i))
  simp

theorem dot (f : Bool → Bool → ℝ) :
    (∑ x, ∑ y, J.p x y * (∑ i, f (x i) (y i))) =
      cells J true true * f true true + cells J true false * f true false +
      cells J false true * f false true + cells J false false * f false false := by
  unfold cells
  simp only [sum_mul, ← sum_add_distrib]
  apply sum_congr rfl; intro x _
  apply sum_congr rfl; intro y _
  simp only [mul_assoc, sum_mul, ← mul_add, ← sum_add_distrib]
  congr 1
  apply sum_congr rfl
  intro i _
  cases hx : x i <;> cases hy : y i <;> simp

theorem cells_input :
    cells J true true + cells J true false = load P := by
  have a := dot J (fun x _ => if x then 1 else 0)
  change (∑ x, ∑ y, J.p x y * weight x) = _ at a
  simpa [← sum_mul, J.rows, load] using a.symm

theorem cells_output :
    cells J true true + cells J false true = load J.out := by
  have a := dot J (fun _ y => if y then 1 else 0)
  change (∑ x, ∑ y, J.p x y * weight y) = _ at a
  rw [sum_comm] at a
  simpa [← sum_mul, load, Joint.out] using a.symm

theorem cells_error :
    cells J true false + cells J false true = distortion J := by
  simpa [distortion,hamming] using (dot J (fun x y => if x = y then 0 else 1)).symm

theorem cells_total :
    cells J true true + cells J true false + cells J false true + cells J false false = k := by
  have a := dot J (fun _ _ => 1)
  simpa [← sum_mul, J.rows, P.total] using a.symm

/-- KL comparison with an independent conditional bit law. -/
theorem tensor (w : Bool → Bool → ℝ) (hn : ∀ a b, 0 ≤ w a b)
    (hs : ∀ b, w true b + w false b = 1)
    (live : ∀ a b, 0 < cells J a b → 0 < w a b) :
    entropy P + ((∑ x, ∑ y, J.p x y * (∑ i, log (w (x i) (y i)))) / log 2) ≤
      Pool.info J := by
  let z (x y : Word k) := ∏ i, w (x i) (y i)
  have norm (y : Word k) : (∑ x, z x y) = 1 := by
    have h := Fintype.prod_sum (κ:=fun _ : Fin k => Bool) (fun i a => w a (y i))
    rw [← show _ = ∑ x, z x y from h]
    simp [Fintype.sum_bool, hs]
  have cell (x y : Word k) :
      J.p x y * log (J.out.p y) + J.p x y * (∑ i, log (w (x i) (y i))) -
      J.p x y * log (J.p x y) ≤ J.out.p y * z x y - J.p x y := by
    have pos (h : 0 < J.p x y) : 0 < J.out.p y :=
      lt_of_lt_of_le h (single_le_sum (s:=univ) (f:=fun a => J.p a y)
        (fun u _ => J.nn u y) (mem_univ x))
    have obs (h : 0 < J.p x y) (i : Fin k) := live (x i) (y i) (cells_pos J h i)
    have pp (h : 0 < J.p x y) : 0 < z x y := prod_pos fun i _ => obs h i
    have c := gibbs_cell (J.nn x y)
      (mul_nonneg (J.out.nn y) (show 0 ≤ z x y from prod_nonneg fun i _ => hn _ _))
      (fun h => mul_pos (pos h) (pp h))
    rcases (J.nn x y).eq_or_lt with h|h
    · simpa [← h] using c
    · rw [Real.log_mul (pos h).ne' (pp h).ne', mul_add] at c
      unfold z at c
      rw [Real.log_prod _ _ (fun i _ => (obs h i).ne')] at c
      exact c
  have a := sum_le_sum (s:=univ) (fun x _ => sum_le_sum (s:=univ) (fun y _ => cell x y))
  have clear : (∑ x, ∑ y, (J.out.p y * z x y - J.p x y)) = 0 := by
    rw [sum_comm]
    apply sum_eq_zero; intro y _
    rw [sum_sub_distrib, ← mul_sum, norm, mul_one]
    exact sub_self _
  rw [clear] at a
  simp only [sum_sub_distrib, sum_add_distrib] at a
  have fold : (∑ x, ∑ y, J.p x y * log (J.out.p y)) = ∑ y, J.out.p y * log (J.out.p y) := by
    rw [sum_comm]; simp only [← sum_mul]; rfl
  rw [fold] at a
  unfold Pool.info
  rw [add_sub_assoc, add_le_add_iff_left]
  unfold entropy hPair
  simp only [sum_neg_distrib, ← sub_div]
  apply div_le_div_of_nonneg_right _ log_pos_two.le
  linarith

end Crease.Law.Fair
