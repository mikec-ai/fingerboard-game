import Volume

namespace Crease.Cover
open Crease.Lossy

theorem volume_upper (a b n r : Nat) (ha : 0 < a) (hb : 2*a ≤ b) (rn : r ≤ n) :
    volume n r * a^r * (b-a)^(n-r) ≤ b^n := by
  have h := weighted_tail a (b-a) n r (by omega) rn
  rw [show a+(b-a)=b by omega] at h
  exact h

theorem floor_upper (a b n : Nat) (ha : 0 < a) (hb : 2*a ≤ b) :
    volume n (a*n/b) * a^(a*n/b) * (b-a)^(n-a*n/b) ≤ b^n := by
  apply volume_upper _ _ _ _ ha hb
  have low := Nat.div_mul_le_self (a*n) b
  have high := Nat.mul_le_mul_right n (show a ≤ b by omega)
  rw [Nat.mul_comm b] at high
  exact Nat.le_of_mul_le_mul_right (Nat.le_trans low high) (by omega)

#print axioms floor_upper

theorem volume_chunks (a b k : Nat) (ha : 0 < a) (hb : 2*a ≤ b) :
    (b^b)^k ≤ (k*b+1)*volume (k*b) (k*a)*(a^a*(b-a)^(b-a))^k ∧
    volume (k*b) (k*a)*(a^a*(b-a)^(b-a))^k ≤ (b^b)^k := by
  have h := volume_bounds a b k ha hb
  rw [show b^(k*b)=(b^b)^k by rw [Nat.mul_comm,Nat.pow_mul],
      show a^(k*a)=(a^a)^k by rw [Nat.mul_comm,Nat.pow_mul],
      show (b-a)^(k*b-k*a)=((b-a)^(b-a))^k by
        rw [←Nat.mul_sub,Nat.mul_comm,Nat.pow_mul],
      Nat.mul_assoc _ ((a^a)^k),←Nat.mul_pow,
      Nat.mul_assoc _ ((a^a)^k),←Nat.mul_pow] at h
  exact h

/-- Arbitrary block lengths with the actual allowed integer error budget.
The neighboring multiples of b cost at most one extra block. -/
theorem volume_floor (a b n : Nat) (ha : 0 < a) (hb : 2*a ≤ b) :
    (b^b)^(n/b) ≤ (n+1)*volume n (n*a/b)*(a^a*(b-a)^(b-a))^(n/b) ∧
    volume n (n*a/b)*(a^a*(b-a)^(b-a))^(n/b+1) ≤ (b^b)^(n/b+1) := by
  have pos : 0 < b := by omega
  have lo : n/b*b ≤ n := Nat.div_mul_le_self n b
  have hi : n < (n/b+1)*b := (Nat.div_lt_iff_lt_mul pos).mp (by omega)
  have l : n/b*a ≤ n*a/b := by
    rw [Nat.le_div_iff_mul_le pos, Nat.mul_right_comm]
    exact Nat.mul_le_mul_right _ lo
  have h : n*a/b ≤ (n/b+1)*a := by
    apply Nat.le_of_lt
    rw [Nat.div_lt_iff_lt_mul pos, Nat.mul_right_comm]
    exact Nat.mul_lt_mul_of_pos_right hi ha
  constructor
  · refine Nat.le_trans (volume_chunks a b (n/b) ha hb).1 ?_
    exact Nat.mul_le_mul_right _ (Nat.mul_le_mul (by omega) (volume_mono lo l))
  · refine Nat.le_trans ?_ (volume_chunks a b (n/b+1) ha hb).2
    exact Nat.mul_le_mul_right _ (volume_mono (by omega) h)

#print axioms volume_floor

end Crease.Cover
