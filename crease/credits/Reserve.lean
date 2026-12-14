import LawCell

/-!
Only a factor of two is needed for the repeated loss across all levels.
The same depth-independent hypothesis works for a padded dense cell and
for a sparse lane, whose width needs no padding.
-/
namespace Crease.Credits

/-- Cleared-denominator Bernoulli inequality. Truncated subtraction
makes the bound valid even after the linear estimate reaches zero. -/
theorem bernoulli (x t k : Nat) : x^k * (x-k*t) ≤ x * (x-t)^k := by
  induction k with
  | zero => simp
  | succ k ih =>
    have linear : x*(x-k*t-t) ≤ (x-k*t)*(x-t) := by
      rw [Nat.mul_sub x (x-k*t),Nat.mul_sub (x-k*t) x,Nat.mul_comm x (x-k*t)]
      exact Nat.sub_le_sub_left (Nat.mul_le_mul_right _ (Nat.sub_le _ _)) _
    rw [Nat.pow_succ,Nat.succ_mul,Nat.sub_add_eq,Nat.mul_assoc]
    calc
      _ ≤ x^k*((x-k*t)*(x-t)) := Nat.mul_le_mul_left _ linear
      _ ≤ _ := by
        rw [← Nat.mul_assoc, Nat.pow_succ,← Nat.mul_assoc x ((x-t)^k)]
        exact Nat.mul_le_mul_right _ ih

theorem loss (x t k : Nat) (positive : 0 < x) (h : 2*(k*t) ≤ x) :
    x^k ≤ 2*(x-t)^k := by
  apply Nat.le_of_mul_le_mul_right _ positive
  calc
    _ ≤ x^k * (2*(x-k*t)) := Nat.mul_le_mul_left _ (by omega)
    _ = 2 * (x^k * (x-k*t)) := by ac_rfl
    _ ≤ 2 * (x * (x-t)^k) := Nat.mul_le_mul_left 2 (bernoulli _ _ _)
    _ = _ := by ac_rfl

variable {C s N P T r : Nat}

/-- The sparse case permits the smaller threshold with C^s. -/
theorem reserve_width (c : 64 ≤ C) (large : 2^s * 74 ≤ C)
    (room : 2*T*C^s*2^P ≤ N) (bound : r ≤ s) :
    T*C^r*2^P*C^(2^r) ≤ N*(C-37)^(2^r) := by
  have cp : 0 < C := by omega
  have depth := Nat.pow_le_pow_right (n:=2) (by decide) bound
  have half := loss C 37 (2^r) cp (by omega)
  calc
    _ ≤ T*C^s*2^P*(2*(C-37)^(2^r)) :=
      Nat.mul_le_mul (Nat.mul_le_mul_right _
        (Nat.mul_le_mul_left _ (Nat.pow_le_pow_right cp bound))) half
    _ = (2*T*C^s*2^P)*(C-37)^(2^r) := by ac_rfl
    _ ≤ _ := Nat.mul_le_mul_right _ room

theorem reserve (c : 64 ≤ C) (large : 2^s * 74 ≤ C)
    (room : 2*T*C^(s+1)*2^P ≤ N) (bound : r ≤ s) :
    T*C^r*2^P*C^(2^r) ≤ Law.cellWidth N C*(C-37)^(2^r) := by
  have cp : 0 < C := by omega
  have padded : N ≤ C*Law.cellWidth N C := by
    have := Nat.mod_add_div (N+C-1) C
    have := Nat.mod_lt (N+C-1) cp
    unfold Law.cellWidth
    omega
  apply reserve_width c large _ bound
  apply Nat.le_of_mul_le_mul_left _ cp
  calc
    _ = 2*T*C^(s+1)*2^P := by rw [Nat.pow_succ]; ac_rfl
    _ ≤ _ := Nat.le_trans room padded

theorem reserve_sparse (c : 64 ≤ C) (large : 2^s * 74 ≤ C)
    (room : 2*T*C^(s+1)*2^P ≤ N) (bound : r ≤ s) :
    T*C^r*2^P*C^(2^r) ≤ N*(C-37)^(2^r) := by
  apply reserve_width c large _ bound
  exact Nat.le_trans (Nat.mul_le_mul_right _
      (Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by omega) (Nat.le_succ s)))) room

#print axioms reserve
#print axioms reserve_sparse

end Crease.Credits
