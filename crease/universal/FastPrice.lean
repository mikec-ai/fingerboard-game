import LiveOrbit

/-!
# A concrete schedule with a logarithmic saving

Let a = max(4, 1+floor(log₂ n)), s = floor(log₂ a / 2).
Use 1+3s binary rounds to make room and then 1+floor(a/s)
rounds of radix 2^s. The bound is an integer inequality, including
all preparation, auxiliary, edge and final singleton turns.
-/
namespace Crease.Universal.Fast
open Reset Transfer Engine

def size (n : Nat) := max 4 (1 + n.log2)
def bits (n : Nat) := (size n).log2 / 2
def radix (n : Nat) := 2^bits n
def warm (n : Nat) := 1+3*bits n
def runs (n : Nat) := size n / bits n + 1
def schedule (n : Nat) := List.replicate (warm n) 2 ++ List.replicate (runs n) (radix n)

variable {n x b t Q U : Nat}

theorem size_pos (n : Nat) : 4 ≤ size n := by unfold size; omega

theorem bits_pos (n : Nat) : 1 ≤ bits n := by
  have h := size_pos n
  have low : 2 ≤ (size n).log2 := (Nat.le_log2 (by omega)).mpr h
  unfold bits; omega

private theorem binary (h : 0 < U)
    (ok : Feasible (U*2^b) qs) : Feasible U (List.replicate b 2 ++ qs) := by
  induction b generalizing U with
  | zero => simpa using ok
  | succ b ih =>
    rw [List.replicate_succ, List.cons_append]
    rw [Nat.pow_succ,Nat.mul_comm (2^b),← Nat.mul_assoc] at ok
    exact ⟨by decide,.inl rfl,ih (by omega) ok⟩

private theorem many (q : 0 < Q) (room : 2*Q^3 ≤ U) :
    Feasible U (List.replicate t Q) := by
  induction t generalizing U with
  | zero => exact trivial
  | succ t ih =>
    rw [List.replicate_succ]
    exact ⟨q,.inr room,ih (Nat.le_trans room (Nat.le_mul_of_pos_right U q))⟩

theorem feasible (n : Nat) : Feasible 1 (schedule n) := by
  apply binary (by decide)
  apply many (Nat.two_pow_pos _)
  rw [warm,Nat.pow_add, Nat.mul_comm 3, Nat.pow_mul 2, Nat.one_mul]
  exact Nat.le_refl _

private theorem product_many (t Q : Nat) (qs : List Nat) :
    product (List.replicate t Q ++ qs) = Q^t * product qs := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [List.replicate_succ, List.cons_append, product, ih, Nat.pow_succ,
        Nat.mul_comm (Q^t) Q, Nat.mul_assoc]

theorem stride_large (n : Nat) : n < product (schedule n) := by
  have large : n < 2^size n := Nat.lt_of_lt_of_le Nat.lt_log2_self
    (Nat.pow_le_pow_right (by decide) (by unfold size; omega))
  have div := Nat.div_add_mod (size n) (bits n)
  have rem := Nat.mod_lt (size n) (bits_pos n)
  have steps : size n ≤ bits n * runs n := by
    rw [runs, Nat.mul_add,Nat.mul_one]; omega
  have h := product_many (runs n) (radix n) []
  rw [List.append_nil,product,Nat.mul_one] at h
  rw [schedule,product_many,h,radix,← Nat.pow_mul]
  exact Nat.lt_of_lt_of_le large (Nat.le_trans (Nat.pow_le_pow_right (by decide) steps)
    (Nat.le_mul_of_pos_left _ (Nat.two_pow_pos _)))

private theorem grow (k : Nat) : 2*k ≤ 2^k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Nat.pow_succ]
    have := Nat.two_pow_pos k
    omega

theorem radix_square (n : Nat) : radix n * radix n ≤ size n := by
  have h := size_pos n
  rw [radix,← Nat.pow_add]
  exact Nat.le_trans (Nat.pow_le_pow_right (by decide) (show bits n+bits n ≤ (size n).log2
    by unfold bits; omega)) (Nat.log2_self_le (by omega))

theorem rounds_price (n : Nat) :
    (warm n + runs n) * (size n).log2 ≤ 7*size n := by
  let s := bits n
  let a := size n
  have h : 1 ≤ s := bits_pos n
  have sq : (2*s)*(2*s) ≤ a :=
    Nat.le_trans (Nat.mul_le_mul (grow s) (grow s)) (radix_square n)
  rw [Nat.mul_assoc 2 s, Nat.mul_left_comm s 2] at sq
  have half : s ≤ s*s := Nat.le_mul_of_pos_left _ h
  have div := Nat.mul_div_le a s
  have lg : a.log2 ≤ 3*s := by unfold s bits a at *; omega
  change (1+3*s+(a/s+1))*a.log2 ≤ 7*a
  apply Nat.le_trans (Nat.mul_le_mul_left _ lg)
  rw [Nat.mul_comm _ (3*s), Nat.mul_assoc, Nat.mul_add s, Nat.mul_add s,
      Nat.mul_add s, Nat.mul_left_comm s 3]
  omega

private theorem turn_price (large : 2 ≤ Q) (small : Q*Q ≤ size n) :
    Round.allowance n Q ≤ 9*size n := by
  have h := Nat.mul_le_mul_right Q large
  have sz : n.log2+1 ≤ size n := by unfold size; omega
  unfold Round.allowance
  rw [Nat.mul_add Q Q 1,Nat.mul_one]
  omega

private theorem many_cost (t Q n : Nat) (qs : List Nat) :
    budget n (List.replicate t Q ++ qs) =
      t * Round.allowance n Q + budget n qs := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [List.replicate_succ,List.cons_append,budget,ih,Nat.add_mul,Nat.one_mul]
    omega

theorem cost_formula (n : Nat) :
    budget n (schedule n) = warm n * Round.allowance n 2 +
      (runs n * Round.allowance n (radix n) + 1) := by
  have hm := many_cost (runs n) (radix n) n []
  rw [List.append_nil,budget] at hm
  rw [schedule,many_cost,hm]

theorem cost_bound (n : Nat) :
    budget n (schedule n) * (size n).log2 ≤ 64 * (size n * size n) := by
  have a2 : 2 ≤ radix n := Nat.pow_le_pow_right (n:=2) (i:=1) (by decide) (bits_pos n)
  have left := Nat.mul_le_mul_left (warm n) (turn_price (Q:=2) (by decide) (size_pos n))
  have right := Nat.mul_le_mul_left (runs n) (turn_price a2 (radix_square n))
  have prep : budget n (schedule n) ≤ (warm n+runs n)*(9*size n)+1 := by
    rw [cost_formula, Nat.add_mul]; omega
  have fine := Nat.mul_le_mul_right (9*size n) (rounds_price n)
  have h := grow (size n).log2
  have sz := size_pos n
  have lg := Nat.log2_self_le (show size n ≠ 0 by omega)
  have diag := Nat.le_mul_of_pos_left (size n) (show 0 < size n by omega)
  apply Nat.le_trans (Nat.mul_le_mul_right _ prep)
  rw [Nat.add_mul,Nat.one_mul,Nat.mul_right_comm _ (9*size n)]
  rw [Nat.mul_assoc 7, Nat.mul_left_comm (size n) 9] at fine
  omega

#print axioms feasible
#print axioms stride_large
#print axioms rounds_price
#print axioms cost_formula
#print axioms cost_bound

end Crease.Universal.Fast
