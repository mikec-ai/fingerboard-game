import AvgGood
import Drift

/-!
The two-color weights in the dense regime. None means out of play, true is
pending and false is reusable. All counts use the half-open lane [0,N).
-/

namespace Crease.Credits.Colors

def weight (a d : Nat) (x : Option Bool) : Nat :=
  match x with
  | none => 0
  | some true => a
  | some false => d

def pair (f : Nat → Option Bool) (N c r : Nat) : Option Nat :=
  if r ≤ c ∧ c+r < N then
    (f (c-r)).bind fun l => (f (c+r)).map fun b => l.toNat + b.toNat
  else none

theorem two (f : Nat → Option Bool) (N c r x : Nat) (ok : pair f N c r = some x) :
    x ≤ 2 := by
  unfold pair at ok
  split at ok
  · revert ok
    cases f (c-r) with
    | none => simp
    | some l =>
      cases f (c+r) with
      | none => simp
      | some b =>
        cases l <;> cases b <;> simp <;> omega
  · contradiction

theorem pair_gain (f : Nat → Option Bool) (N c r a d : Nat) :
    gain a d (pair f N c r) = Avg.atRadius N (fun i => weight a d (f i)) c r := by
  unfold pair Avg.atRadius
  split
  · simp only
    cases f (c-r) with
    | none => simp [gain,weight]
    | some l =>
      cases f (c+r) with
      | none => simp [gain,weight]
      | some b =>
        cases l <;> cases b <;> simp [gain,weight,Nat.pow_two,Nat.mul_comm]
  · rfl

theorem max_weight {a d : Nat} (x : Option Bool) (h : d ≤ a) : weight a d x ≤ a := by
  cases x with
  | none => exact Nat.zero_le _
  | some b => cases b <;> simp [weight,h]

def count (f : Nat → Option Bool) (N : Nat) (b : Bool) : Nat :=
  ((List.range N).filter fun i => f i == some b).length

def num (f : Nat → Option Bool) (N J : Nat) : Nat := (J+1)*N - J*count f N false

def den (f : Nat → Option Bool) (N J : Nat) : Nat := J*count f N true

private theorem sum_weights (f : Nat → Option Bool) (N a d : Nat) :
    ((List.range N).map fun i => weight a d (f i)).sum =
    count f N true * a + count f N false * d := by
  unfold count
  rw [← tconst, ← tconst, tfilt, tfilt, ← tplus]
  apply tcongr
  intro x _
  cases f x with
  | none => simp [weight]
  | some b => cases b <;> simp [weight]

theorem mass (f : Nat → Option Bool) (N J : Nat) :
    (J+1)*N*den f N J ≤ J*((List.range N).map (fun i => weight (num f N J) (den f N J) (f i))).sum := by
  rw [sum_weights]
  calc
    _ ≤ (num f N J + J * count f N false) * den f N J :=
      Nat.mul_le_mul_right _ (by unfold num; omega)
    _ = _ := by rw [Nat.add_mul, Nat.mul_add]; unfold den; ac_rfl

private theorem counts (f : Nat → Option Bool) (N : Nat) :
    count f N true + count f N false ≤ N := by
  have cmp : ((List.range N).map fun i => weight 1 1 (f i)).sum ≤
      total (List.range N) (fun _ => 1) :=
    tmono (fun x _ => max_weight (f x) (Nat.le_refl 1))
  simpa only [sum_weights,tconst,Nat.mul_one,List.length_range] using cmp

theorem num_lower (f : Nat → Option Bool) (N J : Nat) : den f N J ≤ num f N J := by
  have bound := Nat.mul_le_mul_left J (counts f N)
  rw [Nat.mul_add] at bound
  unfold den num
  rw [Nat.succ_mul]
  omega

theorem num_upper {f : Nat → Option Bool} {N J : Nat} (jpos : 0 < J)
    (dense : N ≤ den f N J) : num f N J ≤ 2*J*den f N J := by
  apply Nat.le_trans (Nat.sub_le _ _)
  exact Nat.mul_le_mul (by omega) dense

#print axioms two
#print axioms pair_gain
#print axioms max_weight
#print axioms mass
#print axioms num_lower
#print axioms num_upper

end Crease.Credits.Colors
