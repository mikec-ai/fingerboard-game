import FairReduce

/-! A concrete one-bit channel attains every admissible point, even
when a cell of the table is zero. -/
open Finset Real
noncomputable section
namespace Crease.Law.Fair
open Pool
variable {e q t : ℝ}

private lemma one_sum (f : Word 1 → ℝ) :
    ∑ x, f x = f (fun _ => true) + f (fun _ => false) := by
  rw [← Equiv.sum_comp (Equiv.funUnique (Fin 1) Bool).symm f, Fintype.sum_bool]
  rfl

def realize (he : 0 < e) (h : feasible e q t) : Joint (fair 1) where
  p x y := pairMass q t (x 0) (y 0)
  nn x y := pairMass_nn he h _ _
  rows x := by
    rw [one_sum]
    cases hx : x 0 <;> simp [pairMass,marginal,fair] <;> ring

private lemma realize_out (he : 0 < e) (h : feasible e q t) (y : Word 1) :
    (realize he h).out.p y = marginal q (y 0) := by
  unfold Joint.out
  simp only [one_sum,realize]
  cases hy : y 0 <;> simp [pairMass] <;> ring

lemma realize_load (he : 0 < e) (h : feasible e q t) :
    load (realize he h).out = q := by
  unfold load
  rw [one_sum]
  simp [realize_out,weight,marginal]

lemma realize_error (he : 0 < e) (h : feasible e q t) :
    distortion (realize he h) = 1/2 - t := by
  unfold distortion
  simp only [one_sum]
  simp [realize,hamming,pairMass,marginal]
  ring

private lemma log_cell (he : 0 < e) (h : feasible e q t) (a b : Bool) :
    pairMass q t a b * log (pairMass q t a b) =
      pairMass q t a b * log (marginal q b) +
      pairMass q t a b * log (posterior q t a b) := by
  by_cases z : pairMass q t a b = 0
  · simp [z]
  have hm := posterior_mass he h a b
  have hp : posterior q t a b ≠ 0 := right_ne_zero_of_mul (hm ▸ z)
  rw [← mul_add, ← log_mul (marginal_pos he h b).ne' hp, ← hm]

private lemma realize_hPair (he : 0 < e) (h : feasible e q t) :
    hPair (realize he h) = entropy (realize he h).out - tableLog q t / log 2 := by
  have col (b : Bool) : pairMass q t true b + pairMass q t false b = marginal q b := by
    cases b <;> simp [pairMass] <;> ring
  have tr := congrArg (fun z => z * log (marginal q true)) (col true)
  have fl := congrArg (fun z => z * log (marginal q false)) (col false)
  dsimp only at tr fl
  unfold hPair entropy tableLog
  simp only [one_sum,realize_out]
  simp only [realize,log_cell he h]
  rw [← sub_div]
  congr 1
  linarith

lemma realize_info (he : 0 < e) (h : feasible e q t) :
    Pool.info (realize he h) = Fair.info q t := by
  rw [Pool.info,fair_entropy,realize_hPair,info_table he h,Nat.cast_one]
  ring

theorem attain_fair (he : 0 < e) (h : feasible e q t) :
    ∃ J : Joint (fair 1),
      load J.out = q ∧ distortion J = 1/2 - t ∧ Pool.info J = Fair.info q t :=
  ⟨realize he h,realize_load he h,realize_error he h,realize_info he h⟩

end Crease.Law.Fair
