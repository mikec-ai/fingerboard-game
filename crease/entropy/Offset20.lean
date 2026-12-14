import Common

/-!
Lanes in material order. The offset, column, row parity and row number
are four digits in a mixed-radix expansion. Summing over all offsets
recovers an exact prefix of the sliding sum, without any independence
assumption on the input or on its k-shift.
-/
namespace Crease.Entropy
open Crease.Credits

theorem append_total (xs ys : List Nat) (f : Nat → Nat) :
    total (xs++ys) f = total xs f + total ys f := by
  induction xs with
  | nil => simp
  | cons x xs ih => rw [List.cons_append,tc,tc,ih,Nat.add_assoc]

theorem total_radix (m n : Nat) (len : Nat → Nat) :
    total (List.range (m*n)) len =
      total (List.range m) (fun x => total (List.range n) (fun y => len (x + m*y))) := by
  induction n with
  | zero => simp [tconst]
  | succ n ih =>
    rw [Nat.mul_succ, List.range_add, append_total,ih]
    simp only [List.range_succ (n:=n), append_total,tc,tn,Nat.add_zero]
    rw [tplus]
    congr 1
    simp only [total,List.map_map,Function.comp_def,Nat.add_comm (m*n)]

def laneTotal (n k L o : Nat) (len : Nat → Nat) :=
  total (List.range (3*L^2)) fun c =>
  total (List.range 2) fun u =>
  total (List.range (n/(6*(k*L^2))-1)) fun i =>
  len (o+k*(c+3*L^2*u)+6*(k*L^2)*i)

private theorem stride (k L : Nat) : k*(3*L^2*2) = 6*(k*L^2) := by
  rw [Nat.mul_right_comm 3,show 3*2=6 by decide]
  ac_rfl

theorem offset_sum (n k L : Nat) (len : Nat → Nat) :
    total (List.range k) (fun o => laneTotal n k L o len) =
      total (List.range (6*(k*L^2)*(n/(6*(k*L^2))-1))) len := by
  let r := n/(6*(k*L^2))-1
  have eq : 6*(k*L^2)*r = k*(3*L^2*(2*r)) := by
    rw [←stride k L, Nat.mul_assoc k, Nat.mul_assoc (3*L^2)]
  change _ = total (List.range (6*(k*L^2)*r)) len
  rw [eq,total_radix]
  apply tcongr
  intro o _
  rw [total_radix]
  apply tcongr
  intro c _
  rw [total_radix]
  apply tcongr
  intro u _
  apply tcongr
  intro i _
  have sub : k*(3*L^2*(2*i)) = 6*(k*L^2)*i := by
    rw [← Nat.mul_assoc (3*L^2), ← Nat.mul_assoc k,stride]
  rw [Nat.mul_add (3*L^2),← Nat.add_assoc c,Nat.mul_add k (c+3*L^2*u),sub,Nat.add_assoc]

theorem best_offset (n k L : Nat) (len : Nat → Nat) (hk : 1 ≤ k) (_hl : 2 ≤ L) :
    ∃ o, o < k ∧ k * laneTotal n k L o len ≤ total (List.range n) len := by
  let f := fun o => laneTotal n k L o len
  let t := total (List.range n) len
  have small : total (List.range k) f ≤ t := by
    let m := 6*(k*L^2)
    have h : m*(n/m-1) ≤ n :=
      Nat.le_trans (Nat.mul_le_mul_left m (Nat.sub_le _ _)) (Nat.mul_div_le _ _)
    unfold f t
    rw [offset_sum]
    conv => rhs; rw [← Nat.add_sub_of_le h,List.range_add,append_total]
    exact Nat.le_add_right _ _
  apply Classical.byContradiction
  intro no
  have lower : total (List.range k) (fun _ => t/k+1) ≤ total (List.range k) f := by
    apply tmono
    intro o ho
    apply (Nat.div_lt_iff_lt_mul hk).mpr
    rw [Nat.mul_comm]
    exact Nat.lt_of_not_le (fun h => no ⟨o,List.mem_range.mp ho,h⟩)
  rw [tconst,List.length_range,Nat.mul_comm] at lower
  have := (Nat.le_div_iff_mul_le hk).mpr (Nat.le_trans lower small)
  omega

/-- No pending mark at an earlier or equal column can damage a finished
    block, even if the pending row is outside the retained strip. -/
theorem offset_separation {o k L c c' u u' i j : Nat}
    (lo : 6 ≤ c) (le : c ≤ c') (hi : c' < 3*L^2) (hj : 1 ≤ j) (bj : j ≤ k) (r : Int) :
    let a : Int := ↑(o+k*(c+3*L^2*u):Nat)
    let z : Int := ↑(o+k*(c'+3*L^2*u')+6*(k*L^2)*i+j:Nat)
    ¬ (a + 3*↑(k*L^2)*r - 5*↑k ≤ z ∧ z ≤ a + 3*↑(k*L^2)*r) := by
  intro a z
  let M : Int := ↑(3*L^2:Nat)
  have factor : 3*↑(k*L^2) = (k:Int)*M := by
    simp only [M,Int.natCast_mul,show ((3:Nat):Int) = 3 by rfl]
    ac_rfl
  have endcol : a + 3*↑(k*L^2)*r = (o:Int)+k*(c+M*(u+r)) := by
    rw [factor, Int.mul_add M, Int.mul_add (k:Int), Int.mul_assoc (k:Int) M r]
    simp only [a,M,Int.natCast_add,Int.natCast_mul,show ((3:Nat):Int) = 3 by rfl,Int.mul_add]
    ac_rfl
  have target : z = (o:Int)+k*(c'+M*(u'+2*(i:Int)))+j := by
    have dr : 6*↑(k*L^2) = (k:Int)*M*2 := by
      rw [←factor,Int.mul_right_comm 3]
      rfl
    unfold z
    rw [Int.natCast_add,Int.natCast_add,Int.natCast_mul  (6*(k*L^2)),
      Int.natCast_mul 6,show ((6:Nat):Int) = 6 by rfl,dr]
    simp only [M,Int.natCast_add,Int.natCast_mul,show ((3:Nat):Int) = 3 by rfl,Int.mul_add]
    ac_rfl
  rw [endcol,target]
  have nn : 0 ≤ (k:Int) := by omega
  have pos : 0 ≤ M := by unfold M;omega
  by_cases early : (u:Int)+r ≤ u'+2*(i:Int)
  · have q := Int.mul_le_mul_of_nonneg_left early pos
    have := Int.mul_le_mul_of_nonneg_left
      (show (c:Int)+M*(u+r) ≤ c'+M*(u'+2*(i:Int)) by omega) nn
    omega
  · have q := Int.mul_le_mul_of_nonneg_left
      (show (u':Int)+2*(i:Int)+1 ≤ u+r by omega) pos
    rw [Int.mul_add M _ 1, Int.mul_one] at q
    have h : (c':Int) < M := by unfold M; omega
    have p := Int.mul_le_mul_of_nonneg_left
      (show (c':Int)+M*(u'+2*(i:Int))+7 ≤ c+M*(u+r) by omega) nn
    rw [Int.mul_add (k:Int) _ 7, Int.mul_comm (k:Int) 7] at p
    omega

/-- Five initial columns would be insufficient. The last site of the last
    block in the first half-row hits the left end of the pending interval
    for column five and row index one, exactly. -/
theorem fifth_column_collision (k L : Nat) (hk : 1 ≤ k) (hl : 2 ≤ L) :
    let c := 3*L^2 - 1
    let a : Int := ↑(k*5 : Nat)
    let z : Int := ↑(k*c+k : Nat)
    5 ≤ c ∧ c < 3*L^2 ∧ a + 3*↑(k*L^2)*1 - 5*↑k = z ∧ z ≤ a + 3*↑(k*L^2)*1 := by
  intro c a z
  have low : 4 ≤ L^2 := Nat.pow_le_pow_left hl 2
  have p : c.succ = 3*L^2 := by unfold c;omega
  have f : k*c + k = 3*(k*L^2) := by
    rw [← Nat.mul_succ, p,Nat.mul_left_comm]
  have z' : z = 3*↑(k*L^2) := by unfold z; rw [f];omega
  have a' : a = 5*(k:Int) := by unfold a; omega
  omega

#print axioms best_offset
#print axioms offset_sum
#print axioms offset_separation
#print axioms fifth_column_collision

end Crease.Entropy
