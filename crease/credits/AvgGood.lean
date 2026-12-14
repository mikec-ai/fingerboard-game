import Averaging
import Common
import Law

/-!
From one triangular draw law to many scales, then to many eligible centers.
No division is used. The averaging step holds for arbitrary repetitions of
each scale, provided at least one ordered pair was sampled.
-/

namespace Crease.Credits.Avg

open Law

variable {J N d a W : Nat} {f : Nat → Nat} {copies : Nat → Nat} {widths : List Nat}

private theorem room (w : 2*W*(J*J + 2*J) ≤ N) :
    J*(J+2)*(N+2*W) ≤ (J+1)^2*N := by
  have h : (J+1)^2 = J*(J+2)+1 := by
    simp only [Nat.pow_two, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
    omega
  rw [h, Nat.add_mul, Nat.one_mul, Nat.mul_add]
  apply Nat.add_le_add_left
  rw [Nat.mul_comm, Nat.mul_add J J 2, Nat.mul_comm J 2]
  exact w

/-- At every scale the total score exceeds the eligibility threshold
with one extra unit of mass per denominator and center. -/
theorem one_scale (jpos : 0 < J) (npos : 0 < N)
    (mass : (J+1)*N*d ≤ J*((List.range N).map f).sum)
    (wide : 2*W*(J*J + 2*J) ≤ N) :
    N*((J+2)*W^2*d^2) ≤
    J*total (List.range N) (fun c => total (law W) (atRadius N f c)) := by
  let T := total (List.range N) (fun c => total (law W) (atRadius N f c))
  let S := total (List.range N) f
  apply Nat.le_of_mul_le_mul_left (c := J*(N+2*W)) _
    (Nat.mul_pos jpos (by omega))
  calc
    _ = (J*(J+2)*(N+2*W))*(N*d^2*W^2) := by ac_rfl
    _ ≤ ((J+1)^2*N)*(N*d^2*W^2) := Nat.mul_le_mul_right _ (room wide)
    _ = ((J+1)*N*d)^2*W^2 := by simp only [Nat.pow_two]; ac_rfl
    _ ≤ (J*S)^2*W^2 := Nat.mul_le_mul_right _ (Nat.pow_le_pow_left mass _)
    _ = J^2*(S^2*W^2) := by rw [Nat.mul_pow, Nat.mul_assoc]
    _ ≤ J^2*((N+2*W)*T) := Nat.mul_le_mul_left _ (weighted N W f)
    _ = _ := by rw [Nat.pow_two]; ac_rfl

private theorem total_append' {A : Type} (xs ys : List A) (F : A → Nat) :
    total (xs++ys) F = total xs F + total ys F := by
  induction xs with
  | nil => simp
  | cons x xs ih => rw [List.cons_append,tc,tc,ih,Nat.add_assoc]

/-- The weighted total survives mixing triangular laws of different widths.
The geometric scale bound applies to each separately. -/
theorem mixed (jpos : 0 < J) (npos : 0 < N)
    (mass : (J+1)*N*d ≤ J*((List.range N).map f).sum)
    (wide : ∀ w ∈ widths, 2*w*(J*J+2*J) ≤ N) :
    N*((J+2)*(sample copies widths).length*d^2) ≤
    J*total (List.range N) (fun c =>
      total (sample copies widths) (fun r => atRadius N f c r.2)) := by
  induction widths with
  | nil => simp [sample,tconst]
  | cons w ws ih =>
    have sub := ih (fun b hb => wide b (by simp [hb]))
    have main := one_scale jpos npos mass (wide w (by simp))
    rw [sample_cons,List.length_append,Nat.mul_add (J+2),Nat.add_mul,Nat.mul_add N]
    simp only [total_append',tplus,Nat.mul_add J]
    apply Nat.add_le_add _ sub
    have per (c : Nat) :
        total (block copies w) (fun r => atRadius N f c r.2) =
        copies w * total (law w) (atRadius N f c) :=
      block_sum copies w (atRadius N f c)
    simp only [per,tmul,block_length]
    calc
      _ = copies w * (N*((J+2)*w^2*d^2)) := by rw [Nat.pow_two w]; ac_rfl
      _ ≤ _ := Nat.mul_le_mul_left _ main
      _ = _ := by ac_rfl

private theorem maximum (fmax : ∀ x, x < N → f x ≤ a) (amax : a ≤ 2*J*d)
    (D : List Draw) (c : Nat) :
    J * total D (fun r => atRadius N f c r.2) ≤ (4*J^3)*(D.length*d^2) := by
  have h : total D (fun r => atRadius N f c r.2) ≤
      total D (fun _ => (2*J*d)^2) := by
    apply tmono
    intro r _
    unfold atRadius
    split
    · rename_i pair
      rw [Nat.pow_two]
      exact Nat.mul_le_mul (Nat.le_trans (fmax _ (by omega)) amax)
        (Nat.le_trans (fmax _ pair.2) amax)
    · exact Nat.zero_le _
  rw [tconst] at h
  calc
    _ ≤ J*(D.length*(2*J*d)^2) := Nat.mul_le_mul_left _ h
    _ = _ := by
      rw [show J^3 = J*(J*J) from by rw [Nat.pow_succ,Nat.pow_two]; ac_rfl]
      rw [show (4:Nat) = 2*2 from rfl, Nat.pow_two, Nat.pow_two]
      ac_rfl

private theorem filtered (D : List Draw)
    (fmax : ∀ x, x < N → f x ≤ a) (amax : a ≤ 2*J*d) :
    J*total (List.range N) (fun c => total D (fun r => atRadius N f c r.2)) ≤
      N*((J+1)*D.length*d^2) +
      ((List.range N).filter (fun c => decide ((J+1)*D.length*d^2 ≤
        J*((D.map (fun r => atRadius N f c r.2)).sum)))).length * (4*J^3*(D.length*d^2)) := by
  let A := (J+1)*D.length*d^2
  let T := 4*J^3*(D.length*d^2)
  let gain := fun c => J*total D (fun r => atRadius N f c r.2)
  let p := fun c => decide (A ≤ gain c)
  have h : total (List.range N) gain ≤
      total (List.range N) (fun c => A + (if p c then T else 0)) := by
    apply tmono
    intro c _
    by_cases b : A ≤ gain c
    · have yes : p c = true := decide_eq_true b
      rw [if_pos yes]
      exact Nat.le_trans (maximum fmax amax D c) (Nat.le_add_left _ _)
    · have lt := Nat.le_of_not_ge b
      exact Nat.le_trans lt (Nat.le_add_right _ _)
  rw [tplus,tconst,List.length_range,
    ← tfilt (List.range N) p (fun _ => T), tconst] at h
  unfold gain at h
  rw [tmul] at h
  exact h

/-- Good centers for the hypothetical sampling law. Every repeated draw
earns full weight, even those removed later for legality reasons. -/
theorem good (jpos : 0 < J) (npos : 0 < N) (dpos : 0 < d)
    (fmax : ∀ x, x < N → f x ≤ a) (amax : a ≤ 2*J*d)
    (mass : (J+1)*N*d ≤ J*((List.range N).map f).sum)
    (wide : ∀ w ∈ widths, 2*w*(J*J+2*J) ≤ N)
    (nonempty : 0 < (sample copies widths).length) :
    N ≤ 4*J^3*((List.range N).filter (fun c =>
      decide ((J+1)*(sample copies widths).length*d^2 ≤
        J*((sample copies widths).map (fun r => atRadius N f c r.2)).sum))).length := by
  let D := sample copies widths
  have cap := Nat.le_trans (mixed (copies := copies) jpos npos mass wide) (filtered D fmax amax)
  have add : N*((J+2)*D.length*d^2) =
      N*((J+1)*D.length*d^2) + N*(D.length*d^2) := by
    rw [Nat.succ_mul (J+1), Nat.add_mul, Nat.mul_add]
  rw [add] at cap
  apply Nat.le_of_mul_le_mul_right _ (Nat.mul_pos nonempty (Nat.pow_pos (n:=2) dpos))
  exact Nat.le_trans (Nat.le_of_add_le_add_left cap) (Nat.le_of_eq (by ac_rfl))

#print axioms one_scale
#print axioms mixed
#print axioms good
end Crease.Credits.Avg
