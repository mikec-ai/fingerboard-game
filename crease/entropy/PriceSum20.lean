import Offset20
import Contracts20

/-!
Sum a fixed code's charges over the rectangular family of lanes. There are
three bits per occupied block for the lane overhead. The per-label setup and
all remaining singletons fit into one more bit per site after scaling by k.
-/
namespace Crease.Entropy
open Crease.Credits

private theorem affine_sum (xs ys : List Nat) (f : Nat → Nat → Nat) (a b : Nat) :
    total xs (fun x => total ys (fun y => a * f x y + b)) =
    a * total xs (fun x => total ys (f x)) + xs.length * ys.length * b := by
  simp only [tplus, tmul, tconst]
  ac_rfl

theorem sum_fees (n k L e W size o t r : Nat) (len : Nat → Nat)
    (_hk : 1 ≤ k) (hl : 2 ≤ L) (large : k*(2*size+30) ≤ L)
    (best : k * laneTotal n k L o len ≤ total (List.range n) len)
    (tail : r*L^2 ≤ 30*n)
    (pay : let N := n/(6*(k*L^2))-1
           e*L^2*2^W*t ≤ total (List.range (3*L^2)) (fun c =>
             total (List.range 2) (fun u => laneFee e W k L N size
               (total (List.range N) (fun i => len (o+k*(c+3*L^2*u)+6*(k*L^2)*i)))))) :
    e*L*k*(t+r) ≤ (e+5)*(total (List.range n) len + 4*n) := by
  let N := n/(6*(k*L^2))-1
  let R := 3*L^2*2
  let X := laneTotal n k L o len
  let V := total (List.range n) len
  let S := L*2^W
  let M := S*(e+5)
  let D := e*2^W*k
  let B := 3*M + 2*size*D
  have affine (m v : Nat) : laneFee e W k L m size v = M*v + B*m := by
    unfold laneFee B M S D
    simp only [Nat.mul_add, Nat.add_mul]
    ac_rfl
  have bills : e*L^2*2^W*t ≤ M*X + R*(B*N) := by
    dsimp only at pay
    simp only [affine, affine_sum, List.length_range] at pay
    exact pay
  have room : R*k*N ≤ n := by
    have eR : R*k = 6*(k*L^2) := by
      unfold R
      change 3*L^2*2*k = (3*2)*(k*L^2)
      ac_rfl
    rw [eR]
    exact Nat.le_trans (Nat.mul_le_mul_left _ (Nat.sub_le _ _)) (Nat.mul_div_le _ _)
  have slack : D*(2*size+30) ≤ M := by
    calc
      _ = 2^W*(e*(k*(2*size+30))) := by unfold D; ac_rfl
      _ ≤ 2^W*((e+5)*L) := Nat.mul_le_mul_left _ (Nat.mul_le_mul (by omega) large)
      _ = M := by unfold M S; ac_rfl
  have hs : 0 < S := Nat.mul_pos (by omega) (Nat.pow_pos (by omega))
  apply Nat.le_of_mul_le_mul_left _ hs
  calc
    _ = k*(e*L^2*2^W*t) + D*(r*L^2) := by
      unfold S D
      rw [Nat.pow_two, Nat.mul_add _ t, Nat.mul_add]
      ac_rfl
    _ ≤ k*(M*X + R*(B*N)) + D*(30*n) :=
      Nat.add_le_add (Nat.mul_le_mul_left _ bills) (Nat.mul_le_mul_left _ tail)
    _ = M*(k*X + 3*(R*k*N)) + D*(2*size*(R*k*N) + 30*n) := by
      unfold B
      simp only [Nat.mul_add, Nat.add_mul]
      ac_rfl
    _ ≤ M*(V + 3*n) + D*((2*size+30)*n) := by
      rw [Nat.add_mul (2*size)]
      exact Nat.add_le_add
        (Nat.mul_le_mul_left _ (Nat.add_le_add best (Nat.mul_le_mul_left _ room)))
        (Nat.mul_le_mul_left _ (Nat.add_le_add
          (Nat.mul_le_mul_left _ room) (Nat.le_refl _)))
    _ ≤ M*(V+3*n) + M*n := by
      rw [← Nat.mul_assoc D]
      exact Nat.add_le_add (Nat.le_refl _) (Nat.mul_le_mul_right _ slack)
    _ = _ := by
      rw [← Nat.mul_add, show V+3*n+n = V+4*n by omega, Nat.mul_assoc S]

#print axioms sum_fees
end Crease.Entropy
