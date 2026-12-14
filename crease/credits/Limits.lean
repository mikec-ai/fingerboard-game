import Std

/-!
Elementary growth bounds for the finite parameter choices. Given a
desired accuracy e, the witnesses take two logarithms and arithmetic.
-/
namespace Crease.Credits.Limits

/-- The exponential dominates the cubic from the first permanent crossing. -/
theorem cube {s : Nat} (h : 10 ≤ s) : s^3 ≤ 2^s := by
  induction s with
  | zero => omega
  | succ s ih =>
    by_cases base : s = 9
    · subst s; decide
    specialize ih (by omega)
    have step := Nat.pow_le_pow_left (show 5*(s+1) ≤ 6*s by omega) 3
    rw [Nat.mul_pow,Nat.mul_pow] at step
    rw [Nat.pow_succ 2]
    omega

theorem scale {s L : Nat} (h : 10 ≤ s) (hl : 2^(s-1) ≤ L) : s*s^2 ≤ 2*L := by
  have bound := cube h
  rw [show s^3 = s*s^2 by rw [Nat.pow_succ,Nat.mul_comm _ s]] at bound
  have eq : 2^s = 2^(s-1)*2 := by
    rw [← Nat.pow_succ,show (s-1).succ=s by omega]
  omega

theorem logs {k n : Nat} (h : 2^(2^k) ≤ n) :
    k ≤ n.log2.log2+1 ∧ 2^(n.log2.log2) ≤ n.log2 ∧ n.log2 < 2^(n.log2.log2+1) ∧
    2^n.log2 ≤ n ∧ n < 2^(n.log2+1) := by
  have nm : n ≠ 0 := Nat.ne_of_gt (Nat.lt_of_lt_of_le (Nat.pow_pos (by decide)) h)
  have inner := (Nat.le_log2 nm).mpr h
  have lm : n.log2 ≠ 0 := Nat.ne_of_gt (Nat.lt_of_lt_of_le (Nat.pow_pos (by decide)) inner)
  exact ⟨Nat.le_succ_of_le ((Nat.le_log2 lm).mpr inner), Nat.log2_self_le lm,
    (Nat.log2_lt lm).mp (Nat.lt_succ_self _), Nat.log2_self_le nm,
    (Nat.log2_lt nm).mp (Nat.lt_succ_self _)⟩

/-- One estimate of the bit budget uses the bit lengths of e and its
bit length. A second pass rounds the resulting J up to a power of two
to tighten that estimate. We keep the unrounded J in the final cost. -/
def cap (e : Nat) : Nat :=
  let k := e.log2+1
  6+k+(k.log2+1)

def bits (e : Nat) := (e*(41+14*cap e)-1).log2+1

def size (e : Nat) := e*(41+14*bits e)

private theorem cap_bound (e : Nat) (he : 2 ≤ e) :
    e*(41+14*cap e) ≤ 2^(cap e) ∧ cap e ≤ 6+2*(e.log2+1) := by
  let k := e.log2+1
  have ne : e ≠ 0 := by omega
  have ke : 2 ≤ k := Nat.succ_le_succ ((Nat.le_log2 ne).mpr he)
  have kn : k ≠ 0 := by omega
  have upper : e < 2^k := (Nat.log2_lt ne).mp (Nat.lt_succ_self _)
  have len : k.log2 < k := (Nat.log2_lt kn).mpr Nat.lt_two_pow_self
  have count : k < 2^(k.log2+1) := (Nat.log2_lt kn).mp (Nat.lt_succ_self _)
  have eq : cap e = 6+k+(k.log2+1) := rfl
  have c : cap e ≤ 6+2*k := by omega
  refine ⟨?_,c⟩
  have budget : 41+14*cap e ≤ 64*2^(k.log2+1) := by omega
  apply Nat.le_trans (Nat.mul_le_mul (Nat.le_of_lt upper) budget)
  rw [eq,Nat.pow_add 2 (6+k),Nat.pow_add 2 6,Nat.mul_left_comm _ 64]
  rw [←Nat.mul_assoc]
  exact Nat.le_refl _

theorem explicit (e : Nat) (he : 2 ≤ e) :
    257 ≤ size e ∧ 256*(size e)^6 ≤ 2^(8+6*bits e) ∧
    16*size e ≤ 2^(4+bits e) ∧ e*(2*(8+6*bits e)+17+2*(4+bits e)) ≤ size e ∧
    size e ≤ e*(125+28*(e.log2+1)) := by
  obtain ⟨capBound,capSize⟩ := cap_bound e he
  have atLeast := Nat.mul_le_mul he (show 125 ≤ 41+14*cap e by dsimp [cap]; omega)
  have nz : e*(41+14*cap e)-1 ≠ 0 := by omega
  have le : bits e ≤ cap e := (Nat.log2_lt nz).mpr (by omega)
  have large : 8 ≤ bits e := Nat.succ_le_succ ((Nat.le_log2 nz).mpr (by omega))
  have pos : 257 ≤ size e :=
    Nat.le_trans (show 257 ≤ 2*153 by decide)
      (Nat.mul_le_mul he (show 153 ≤ 41+14*bits e by omega))
  have fit : size e ≤ 2^(bits e) := by
    have b : e*(41+14*cap e)-1 < 2^(bits e) := (Nat.log2_lt nz).mp (Nat.lt_succ_self _)
    exact Nat.le_trans (Nat.mul_le_mul_left e (show 41+14*bits e ≤ 41+14*cap e by omega))
      (by omega)
  refine ⟨pos,?_,?_,?_,Nat.mul_le_mul_left e (by omega)⟩
  · rw [Nat.pow_add 2 8,Nat.mul_comm 6,Nat.pow_mul 2 (bits e) 6]
    exact Nat.mul_le_mul_left 256 (Nat.pow_le_pow_left fit 6)
  · rw [Nat.pow_add 2 4]
    exact Nat.mul_le_mul_left 16 fit
  · exact Nat.mul_le_mul_left e (by omega)

theorem params (e : Nat) (he : 2 ≤ e) :
    ∃ J B D : Nat, 257 ≤ J ∧ 256*J^6 ≤ 2^B ∧ 16*J ≤ 2^D ∧ e*(2*B+17+2*D) ≤ J := by
  obtain ⟨p,b,d,c,_⟩ := explicit e he
  exact ⟨size e,8+6*bits e,4+bits e,p,b,d,c⟩

#print axioms cube
#print axioms scale
#print axioms logs
#print axioms explicit
#print axioms params
end Crease.Credits.Limits
