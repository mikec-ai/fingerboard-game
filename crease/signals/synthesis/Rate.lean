import Engine
import Volume

/-! Sharp asymptotic upper bound in rational cuts. For D = a/b,
(2^b * weight a b / b^b)^(1/b) = 2^(1 - H₂(D)).
No analytic library or numerical logarithm is used. -/
namespace Crease.Engine
open Crease.Credits Crease.Lossy Crease.Code

def weight (a b : Nat) := a^a * (b-a)^(b-a)

def Above (a b u v : Nat) :=
  (2^b * weight a b)^v < 2^(u*b) * (b^b)^v

def Below (a b u v : Nat) :=
  2^(u*b) * (b^b)^v ≤ (2^b * weight a b)^v

variable {x y a b u v k n m r t : Nat}

private theorem bern (x i : Nat) :
    (x+i)*x^i ≤ x*(x+1)^i := by
  induction i with
  | zero => simp
  | succ i ih =>
    have h := Nat.mul_le_mul_right (x+1) ih
    rw [Nat.pow_succ, Nat.pow_succ,←Nat.mul_assoc x]
    refine Nat.le_trans ?_ h
    rw [←Nat.mul_assoc,Nat.mul_right_comm (x+(i+1)),Nat.mul_right_comm (x+i)]
    apply Nat.mul_le_mul_right
    rw [Nat.mul_add (x+i),←Nat.add_assoc,Nat.add_mul (x+i) 1, Nat.mul_one,Nat.one_mul]
    omega

/-- A geometric ratio above one pays for both polynomial factors. -/
theorem absorb (hx : 0 < x) (lt : x < y) (c : Nat) :
    ∃ j : Nat, 0 < j ∧ 2*(j*c+1)^2*x^j ≤ y^j := by
  have dbl : 2*x^x ≤ y^x := by
    apply Nat.le_of_mul_le_mul_left _ hx
    have h := bern x x
    rw [←Nat.mul_assoc x,show x*2=x+x by omega]
    exact Nat.le_trans h (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left lt _))
  let s := 10 + 2*(x*c+1)^2
  have hs : 10 ≤ s := Nat.le_add_right _ _
  have base : s*x*c+1 ≤ s*(x*c+1) := by rw [Nat.mul_add s,←Nat.mul_assoc]; omega
  have pay : 2*(s*x*c+1)^2 ≤ 2^s := by
    calc
      _ ≤ 2*(s*(x*c+1))^2 := Nat.mul_le_mul_left _ (Nat.pow_le_pow_left base _)
      _ = s^2*(2*(x*c+1)^2) := by rw [Nat.mul_pow,Nat.mul_left_comm]
      _ ≤ s^2*s := Nat.mul_le_mul_left _ (Nat.le_add_left _ _)
      _ ≤ _ := by rw [←Nat.pow_succ]; exact Limits.cube hs
  refine ⟨s*x,Nat.mul_pos (by omega) hx,?_⟩
  rw [Nat.mul_comm s x] at *
  rw [Nat.pow_mul,Nat.pow_mul y]
  refine Nat.le_trans (Nat.mul_le_mul_right _ pay) ?_
  rw [←Nat.mul_pow]
  exact Nat.pow_le_pow_left dbl _

theorem books (ha : 0 < a) (hb : 2*a ≤ b) (hu : 0 < u) (hv : u ≤ v)
    (room : Above a b u v) :
    ∃ k r d : Nat, 0 < k ∧ 0 < d ∧ d ≤ k ∧ v*d = u*k ∧ b*r = a*k ∧
      2 * (k+1) * 2^k ≤ 2^d * volume k r := by
  have wx : 0 < weight a b :=
    Nat.mul_pos (Nat.pow_pos ha) (Nat.pow_pos (by omega))
  unfold Above at room
  obtain ⟨j,hj,pay⟩ := absorb (Nat.pow_pos (Nat.mul_pos (Nat.two_pow_pos _) wx))
    room (v*b)
  let k := j*v*b
  let d := j*u*b
  let r := j*v*a
  have hk : 0 < k := Nat.mul_pos (Nat.mul_pos hj (by omega)) (by omega)
  have hd : 0 < d := Nat.mul_pos (Nat.mul_pos hj hu) (by omega)
  refine ⟨k,r,d,hk,hd,Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ hv),?_,?_,?_⟩
  · unfold d k; ac_rfl
  · unfold r k; ac_rfl
  have vk : b^k ≤ (k+1)*volume k r*(weight a b)^(j*v) := by
    have lo := (Cover.volume_bounds a b (j*v) ha hb).1
    unfold weight k r
    rw [Nat.mul_pow,←Nat.pow_mul,←Nat.pow_mul, Nat.mul_comm a (j*v),
        Nat.mul_comm (b-a) (j*v),Nat.mul_sub,←Nat.mul_assoc]
    exact lo
  have xeq : ((2^b*weight a b)^v)^j = 2^k*(weight a b)^(j*v) := by
    rw [←Nat.pow_mul,Nat.mul_pow,←Nat.pow_mul,show b*(v*j)=k by unfold k; ac_rfl,
        Nat.mul_comm v j]
  have yeq : (2^(u*b)*(b^b)^v)^j = 2^d*b^k := by
    rw [Nat.mul_pow,←Nat.pow_mul,←Nat.pow_mul,←Nat.pow_mul,
        show u*b*j=d by unfold d; ac_rfl,show b*(v*j)=k by unfold k; ac_rfl]
  rw [xeq,yeq,show j*(v*b)=k by unfold k; ac_rfl] at pay
  apply Nat.le_of_mul_le_mul_right _ (Nat.mul_pos (show 0<k+1 by omega) (Nat.pow_pos (n:=j*v) wx))
  calc
    _ = 2*(k+1)^2*(2^k*weight a b^(j*v)) := by rw [Nat.pow_two]; ac_rfl
    _ ≤ _ := pay
    _ ≤ 2^d*((k+1)*volume k r*weight a b^(j*v)) := Nat.mul_le_mul_left _ vk
    _ = _ := by ac_rfl

/-- For every rational upper cut u/v and slack 1/e there is one fixed
book (independent even of N) working on every sufficiently long input.
The residual partial block is copied exactly. -/
theorem above_upper {W : Device} (all : Universal W)
    (ha : 0 < a) (hb : 2*a ≤ b) (hu : 0 < u) (hv : u ≤ v)
    (room : Above a b u v) :
    ∃ k d : Nat, ∃ C : List Word, 0 < d ∧ d ≤ k ∧ C.length ≤ 2^d ∧
      (∀ y ∈ C, y.length=k) ∧
      ∀ e : Nat, 0 < e → ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n →
        let M := (n/k)*d + n%k
        0 < M ∧ M ≤ n ∧
        ∀ x : Word, x.length=n → ∃ t : Nat, ∃ z : Word,
          z.length=M ∧ W z t ∧ e*v*n.log2*t ≤ (e*u+v)*n ∧
          (unpack C d (n/k) z).length=n ∧
          b*distance x (unpack C d (n/k) z) ≤ a*n := by
  obtain ⟨k,r,d,hk,hd,small,fee,err,pay⟩ := books ha hb hu hv room
  obtain ⟨C,short,lens,hit⟩ := find_book pay
  exact ⟨k,d,C,hd,small,short,lens,fun _ he =>
    fixed_upper all he hv hk hd small (Nat.le_of_eq fee) (Nat.le_of_eq err) short lens hit⟩

#print axioms books
#print axioms above_upper
end Crease.Engine
