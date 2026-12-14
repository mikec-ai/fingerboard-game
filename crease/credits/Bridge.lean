import Mass

/-!
From a common successful prefix to the reserve for translated binary
pairings. All thresholds are integer inequalities. In particular the two
rounding losses, grouping by prefix and padding a clipped cell, remain
visible and neither is attributed to an asymptotic approximation.
-/

namespace Crease.Credits

variable {J K j g m N M C q r P a d : Nat}

private theorem capacity (hk : K = 8*J*J) (hj : j < 2*J) :
    K ≤ 2*(K-2*J*j) := by
  have limit : 2*J*j ≤ 4*(J*J) := by
    calc
      _ ≤ (2*J)*(2*J) := Nat.mul_le_mul_left _ (Nat.le_of_lt hj)
      _ = (2*2)*(J*J) := by ac_rfl
      _ = _ := rfl
  rw [Nat.mul_assoc] at hk
  omega

/-- The selector gives m centers from the same one of K prefixes.
g counts all initially eligible centers. -/
theorem prefix_density (hJ : 2 ≤ J) (hk : K = 8*J*J)
    (_hj : J ≤ j) (hj' : j < 2*J) (hd : 0 < d) (_low : d ≤ a) (high : a ≤ 2*J*d)
    (cover : N ≤ 4*J^3*g)
    (hits : g*(K-2*J*j)*d^(j+1) ≤ K*(a^(j+1)*K)*m) :
    N*d^j ≤ 128*J^6*a^j*m := by
  have pos : 0 < J := by omega
  have pk : 0 < K := by
    rw [hk]
    exact Nat.mul_pos (Nat.mul_pos (by decide) pos) pos
  have ratio : g*d^j ≤ 2*(2*J)*a^j*K*m := by
    apply Nat.le_of_mul_le_mul_left _ (Nat.mul_pos pk hd)
    calc
      _ = g*K*d^(j+1) := by rw [Nat.pow_succ]; ac_rfl
      _ ≤ g*(2*(K-2*J*j))*d^(j+1) :=
        Nat.mul_le_mul_right _ (Nat.mul_le_mul_left g (capacity hk hj'))
      _ = 2*(g*(K-2*J*j)*d^(j+1)) := by ac_rfl
      _ ≤ 2*(K*(a^(j+1)*K)*m) := Nat.mul_le_mul_left _ hits
      _ = a*(2*K*a^j*K*m) := by rw [Nat.pow_succ]; ac_rfl
      _ ≤ 2*J*d*(2*K*a^j*K*m) := Nat.mul_le_mul_right _ high
      _ = _ := by ac_rfl
  calc
    _ ≤ 4*J^3*g*d^j := Nat.mul_le_mul_right _ cover
    _ = 4*J^3*(g*d^j) := Nat.mul_assoc _ _ _
    _ ≤ 4*J^3*(2*(2*J)*a^j*K*m) := Nat.mul_le_mul_left _ ratio
    _ = (4*2*2*8)*(J^3*J*J*J)*a^j*m := by rw [hk]; ac_rfl
    _ = _ := by rw [show J^6 = J^3*J*J*J by
                       rw [Nat.pow_succ J 5, Nat.pow_succ J 4, Nat.pow_succ J 3]]

/-- A most populous cell has q survivors. Padding to the common
width M costs a factor at most two. -/
theorem cell_density (hN : 0 < N) (dens : N*d^j ≤ 128*J^6*a^j*m)
    (sel : m ≤ C*q) (pad : C*M ≤ 2*N) :
    M*d^j ≤ 256*J^6*a^j*q := by
  apply Nat.le_of_mul_le_mul_left _ hN
  calc
    _ = (N*d^j)*M := by ac_rfl
    _ ≤ (128*J^6*a^j*m)*M := Nat.mul_le_mul_right _ dens
    _ ≤ (128*J^6*a^j*(C*q))*M := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ sel)
    _ = (C*M)*(128*J^6*a^j*q) := by ac_rfl
    _ ≤ (2*N)*(128*J^6*a^j*q) := Nat.mul_le_mul_right _ pad
    _ = N*((2*128)*J^6*a^j*q) := by ac_rfl
    _ = _ := rfl

/-- The arithmetic search threshold certifies the binary depth. -/
theorem cell_depth (hd : 0 < d) (cell : M*d^j ≤ 256*J^6*a^j*q)
    (fit : (256*J^6*a^j)^(2^r) ≤ 2^P*(d^j)^(2^r)) :
    M^(2^r) ≤ 2^P*q^(2^r) := by
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=2^r) (Nat.pow_pos (n:=j) hd))
  calc
    _ = (M*d^j)^(2^r) := (Nat.mul_pow _ _ _).symm
    _ ≤ (256*J^6*a^j*q)^(2^r) := Nat.pow_le_pow_left cell _
    _ = (256*J^6*a^j)^(2^r)*q^(2^r) := Nat.mul_pow _ _ _
    _ ≤ 2^P*(d^j)^(2^r)*q^(2^r) := Nat.mul_le_mul_right _ fit
    _ = _ := by ac_rfl

/-- Seed Study 018's survival induction at the actual selected cell.
The comparison with the desired number T of final bases remains explicit. -/
theorem cell_start {T : Nat} (hd : 0 < d)
    (cell : M*d^j ≤ 256*J^6*a^j*q)
    (fit : (256*J^6*a^j)^(2^r) ≤ 2^P*(d^j)^(2^r))
    (reserve : T*C^r*2^P*C^(2^r) ≤ M*(C-37)^(2^r)) :
    Crease.Referee.Mass.Budget C (C-37) C T r M q :=
  Crease.Referee.Mass.start (cell_depth hd cell fit) reserve

#print axioms prefix_density
#print axioms cell_density
#print axioms cell_depth
#print axioms cell_start

end Crease.Credits
