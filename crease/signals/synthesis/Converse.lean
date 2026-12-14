import Rate
import Floors

/-! A rational lower cut excludes almost every target below that price.
For each length the decoder may be any fixed function of the payload.
Uniformity is over decoders, not a union over decoders chosen after seeing x. -/
namespace Crease.Engine
open Crease.Credits Crease.Lossy Crease.Code
variable {a b n r t m g u v e : Nat}

theorem tail (ha : 0 < a) (hb : 2*a ≤ b) (hr : b*r ≤ a*n) :
    volume n r ^ b * weight a b ^ n ≤ (b^b)^n := by
  have rn : r ≤ n := Nat.le_of_mul_le_mul_left
    (Nat.le_trans hr (Nat.mul_le_mul_right n (by omega : a ≤ b))) (by omega)
  have mono : weight a b ^ n ≤ (a^r*(b-a)^(n-r))^b := by
    unfold weight
    rw [Nat.mul_pow,Nat.mul_pow,←Nat.pow_mul,←Nat.pow_mul,←Nat.pow_mul,←Nat.pow_mul,
      Nat.sub_mul,Nat.sub_mul,Nat.mul_comm r b,Nat.mul_comm n b]
    have bound := Nat.mul_le_mul_right n (show a ≤ b by omega)
    have split : b*n - b*r = a*n - b*r + (b*n-a*n) := by omega
    rw [split,Nat.pow_add,←Nat.mul_assoc,show a^(a*n)=a^(b*r)*a^(a*n-b*r) by
      rw [←Nat.pow_add,Nat.add_sub_of_le hr]]
    exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (by omega) _))
  refine Nat.le_trans (Nat.mul_le_mul_left _ mono) ?_
  rw [←Nat.mul_pow,←Nat.pow_mul b,Nat.mul_comm b n,Nat.pow_mul b]
  have h := Cover.volume_upper a b n r ha hb rn
  rw [Nat.mul_assoc] at h
  exact Nat.pow_le_pow_left h _

private theorem unpower {x y z : Nat} (pos : 0 < z) (p : x^z ≤ y^z) : x ≤ y := by
  by_cases h : x ≤ y
  · exact h
  have lt := Nat.pow_lt_pow_left (by omega : y < x) (by omega : z≠0)
  omega

theorem volume_rate (ha : 0 < a) (hb : 2*a ≤ b) (hr : b*r ≤ a*n)
    (low : Below a b u v) :
    volume n r ^ v * 2^(u*n) ≤ 2^(v*n) := by
  let V := volume n r
  let w := weight a b
  have big := Nat.pow_le_pow_left (tail ha hb hr) v
  have small := Nat.pow_le_pow_left low n
  have pos : 0 < w := Nat.mul_pos (Nat.pow_pos ha) (Nat.pow_pos (by omega))
  apply unpower (show 0 < b by omega)
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=n*v) pos)
  calc
    _ = (V^b*w^n)^v*(2^(u*b))^n := by
      unfold V
      simp only [Nat.mul_pow,←Nat.pow_mul]
      ac_rfl
    _ ≤ ((b^b)^n)^v*(2^(u*b))^n := Nat.mul_le_mul_right _ big
    _ = (2^(u*b)*(b^b)^v)^n := by rw [Nat.mul_pow,←Nat.pow_mul (b^b),←Nat.pow_mul (b^b)]; ac_rfl
    _ ≤ ((2^b*w)^v)^n := small
    _ = _ := by simp only [Nat.mul_pow,←Nat.pow_mul]; ac_rfl

theorem below_count {W : Device} (small : Small W) (ha : 0 < a) (hb : 2*a ≤ b)
    (hr : b*r ≤ a*n) (low : Below a b u v) (hv : 0 < v) (pos : 0 < m)
    (len : m ≤ n) (f : Word → Word)
    (budget : (1+(n.log2+4)*t+g)*v ≤ u*n)
    {xs : List Word} (nd : xs.Nodup)
    (ok : ∀ x ∈ xs, x.length=n ∧ ∃ j, available W m f x r j ∧ j ≤ t) :
    xs.length*2^g < 2^n := by
  have cap := finite_bound small f nd ok
  have h := Lower.sum_bound (k:=t) pos
  have ln : n < 2^(n.log2+1) := (Nat.log2_lt (by omega)).mp (by omega)
  have alphabet : 8*m ≤ 2^(n.log2+4) := by
    rw [show n.log2+4 = n.log2+1+3 by omega,Nat.pow_add]
    omega
  have costs : Lower.count m t * 2^g < 2^(1+(n.log2+4)*t+g) := by
    rw [Nat.pow_add,Nat.pow_add,Nat.pow_one,Nat.pow_mul]
    exact Nat.mul_lt_mul_of_pos_right
      (Nat.lt_of_lt_of_le (by omega : Lower.count m t < 2*(8*m)^t)
        (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left alphabet _))) (Nat.two_pow_pos _)
  have finish : volume n r * 2^(1+(n.log2+4)*t+g) ≤ 2^n := by
    apply unpower hv
    rw [Nat.mul_pow,←Nat.pow_mul,←Nat.pow_mul,Nat.mul_comm n v]
    exact Nat.le_trans (Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by decide) budget))
      (volume_rate ha hb hr low)
  refine Nat.lt_of_le_of_lt (Nat.mul_le_mul_right _ cap) ?_
  rw [Nat.mul_comm (Lower.count m t),Nat.mul_assoc]
  exact Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left costs
    (Cover.volume_limits n r).1) finish

theorem room (he : 0 < e) (uv : u ≤ v) (hv : 0 < v)
    (bits : 8*e ≤ n.log2)
    (fast : e*v*n.log2*t + v*n ≤ e*u*n) :
    (1+(n.log2+4)*t+n/(4*e))*v ≤ u*n := by
  have main : e*v*n.log2*t + v*n ≤ e*v*n :=
    Nat.le_trans fast (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ uv))
  have lt : n.log2 < n := Nat.lt_of_not_ge fun h => by
    have hn : n ≠ 0 := by intro z; rw [z,Nat.log2_zero] at bits; omega
    have p := Nat.le_trans (Nat.pow_le_pow_right (by decide : 0 < 2) h) (Nat.log2_self_le hn)
    have := Nat.lt_two_pow_self (n:=n)
    omega
  have fee : n.log2*t ≤ n := by
    apply Nat.le_of_mul_le_mul_left _ (Nat.mul_pos he hv)
    rw [←Nat.mul_assoc]
    omega
  have extra : (4*t+1+n/(4*e))*e ≤ n := by
    have h : 8*e*t ≤ n := Nat.le_trans (Nat.mul_le_mul_right _ bits) fee
    rw [show 8*e*t=2*(4*e*t) by rw [←Nat.mul_assoc,←Nat.mul_assoc]] at h
    have hl := Nat.div_mul_le_self n (4*e)
    rw [Nat.mul_left_comm _ 4 e] at hl
    rw [Nat.add_mul,Nat.add_mul,Nat.one_mul,Nat.mul_right_comm]
    omega
  have add := Nat.mul_le_mul_right v extra
  apply Nat.le_of_mul_le_mul_left _ he
  calc
    _ = e*v*n.log2*t + (4*t+1+n/(4*e))*e*v := by
      rw [Nat.add_mul n.log2 4,show 1+(n.log2*t+4*t)+n/(4*e)=n.log2*t+(4*t+1+n/(4*e)) by omega,
          Nat.add_mul,Nat.mul_add]
      ac_rfl
    _ ≤ e*v*n.log2*t + v*n := Nat.add_le_add_left (by rwa [Nat.mul_comm v]) _
    _ ≤ e*u*n := fast
    _ = _ := by ac_rfl

theorem below_lower {W : Device} (small : Small W) (ha : 0 < a) (hb : 2*a ≤ b)
    (low : Below a b u v) (hv : 0 < v) (uv : u ≤ v)
    (he : 0 < e) (bits : 8*e ≤ n.log2) (pos : 0 < m) (len : m ≤ n)
    (f : Word → Word) {xs : List Word} (nd : xs.Nodup)
    (ok : ∀ x ∈ xs, x.length=n ∧ ∃ j, available W m f x (a*n/b) j ∧
      e*v*n.log2*j + v*n ≤ e*u*n) :
    xs.length*2^(n/(4*e)) < 2^n := by
  by_cases h : v*n ≤ e*u*n
  · let t := (e*u*n-v*n)/(e*v*n.log2)
    have hp : 0 < e*v*n.log2 := Nat.mul_pos (Nat.mul_pos he hv) (by omega)
    have fast : e*v*n.log2*t + v*n ≤ e*u*n := by
      have := Nat.mul_div_le (e*u*n-v*n) (e*v*n.log2)
      unfold t; omega
    apply below_count small ha hb (Nat.mul_div_le _ _) low hv pos len f (room he uv hv bits fast) nd
    intro x hx
    obtain ⟨l,j,q,p⟩ := ok x hx
    exact ⟨l,j,q,(Nat.le_div_iff_mul_le hp).mpr (by rw [Nat.mul_comm]; omega)⟩
  · have z : xs=[] := by
      cases xs with
      | nil => rfl
      | cons x xs =>
        obtain ⟨_,j,_,p⟩ := ok x (by simp)
        omega
    rw [z,List.length_nil,Nat.zero_mul]
    exact Nat.two_pow_pos _

#print axioms volume_rate
#print axioms below_lower
end Crease.Engine
