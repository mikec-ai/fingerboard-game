import Ratio
import Limits

/-!
Dyadic prices for separate classes of equal-length blocks. The model supplies
one code length ℓ per class, fixed before the target is observed. The charge
for m selected addresses in a lane of N is m·(ℓ+1) + N/2^ℓ. Keeping the
denominator avoids rounding once per class. Summing the second terms uses
only the Kraft inequality. All arguments here are finite.
-/
namespace Crease.Entropy
open Credits.Price

/-- A finite Bernoulli inequality with a spare factor of two at i = d. -/
private theorem discount (d : Nat) (hd : 0 < d) :
    (2*d+1)^d ≤ 2*(2*d)^d := by
  have pay (i : Nat) (hi : i ≤ d) :
      (2*d+1)^i * (2*d-i) ≤ (2*d)^i * (2*d) := by
    induction i with
    | zero => simp
    | succ i ih =>
      have step : (2*d+1)*(2*d-(i+1)) ≤ (2*d-i)*(2*d) := by
        rw [Nat.succ_mul, Nat.mul_comm (2*d),
          show 2*d-i = (2*d-(i+1))+1 by omega, Nat.succ_mul (2*d-(i+1))]
        omega
      calc
        _ = (2*d+1)^i * ((2*d+1)*(2*d-(i+1))) := by rw [Nat.pow_succ, Nat.mul_assoc]
        _ ≤ (2*d+1)^i * ((2*d-i)*(2*d)) := Nat.mul_le_mul_left _ step
        _ ≤ _ := by
          rw [← Nat.mul_assoc, Nat.pow_succ (2*d)]
          exact Nat.mul_le_mul_right _ (ih (by omega))
  apply Nat.le_of_mul_le_mul_right _ hd
  simpa only [show 2*d-d = d by omega, Nat.mul_assoc 2, Nat.mul_left_comm 2] using pay d (Nat.le_refl _)

/-- No subtraction of a rounded logarithm. The exponent of the right-hand
side is the charge in units of one 2^ℓ-th of a bit. -/
theorem dyadic_exact (a m ℓ : Nat) :
    (paths a m)^(2^ℓ) ≤ 2^(m*(ℓ+1)*2^ℓ + (a+m)) := by
  let d := 2^ℓ
  let x := 2*d
  have hd : 0 < d := Nat.two_pow_pos _
  have hx : x = 2^(ℓ+1) := Nat.pow_succ'.symm
  have p := Nat.pow_le_pow_left (weighted a m x) d
  rw [Nat.mul_pow, Nat.pow_right_comm (x+1)] at p
  have q := Nat.pow_le_pow_left (discount d hd) (a+m)
  change ((x+1)^d)^(a+m) ≤ (2*x^d)^(a+m) at q
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n:=d) (Nat.pow_pos (n:=a)
    (show 0 < x by unfold x; omega)))
  calc
    _ ≤ (2*x^d)^(a+m) := Nat.le_trans p q
    _ = _ := by
      rw [Nat.mul_pow, Nat.pow_add 2 (_*_*_), Nat.pow_add (x^d), hx]
      simp only [← Nat.pow_mul]
      rw [show m*(ℓ+1)*2^ℓ = (ℓ+1)*d*m by unfold d; ac_rfl,
        show (ℓ+1)*a*d = (ℓ+1)*d*a by ac_rfl]
      ac_rfl

variable {e L P J B D W ℓ s N a r m H T U : Nat}

/-- W bounds the lengths for a fixed block code. The sparse cleanup
charge at even the longest codeword is absorbed into the relative error. -/
structure WeightGate (e L P J B D W : Nat) : Prop where
  he : 2 ≤ e
  bits : e*L ≤ (e+1)*P
  lb : 256*J^6 ≤ 2^B
  ld : 16*J ≤ 2^D
  growth : e*(2*B+17+2*(D*2^W)) ≤ J

/-- The dyadic factor increases the required J, but J still depends only
on the chosen accuracy and fixed code. The size of the input is free. -/
theorem WeightGate.params (e W : Nat) (he : 2 ≤ e) :
    ∃ J B D : Nat, 257 ≤ J ∧ ∀ L P, e*L ≤ (e+1)*P → WeightGate e L P J B D W := by
  have hd : 0 < 2^W := Nat.two_pow_pos _
  obtain ⟨J,B,D,hj,lb,ld,growth⟩ := Credits.Limits.params (e*2^W)
    (Nat.le_trans he (Nat.le_mul_of_pos_right _ hd))
  refine ⟨J,B,D,hj,fun _ _ bits => ⟨he,bits,lb,ld,?_⟩⟩
  apply Nat.le_trans _ growth
  rw [Nat.mul_assoc e, Nat.mul_comm (2^W), Nat.add_mul, Nat.mul_assoc 2 D]
  exact Nat.mul_le_mul_left e (Nat.add_le_add_right (Nat.le_mul_of_pos_right _ hd) _)

theorem WeightGate.hj (gate : WeightGate e L P J B D W) : 8 ≤ J :=
  Nat.le_trans (by decide : 8 ≤ 2*17) (Nat.le_trans (Nat.mul_le_mul gate.he (by omega)) gate.growth)

/-- The full charge for a run, including the two sparse factors in
`Price.reserve`, before estimating the fixed setup cost per batch. -/
theorem run_scaled (ℓ : Nat) (hj : 8 ≤ J) (lb : 256*J^6 ≤ 2^B) (ld : 16*J ≤ 2^D)
    (hma : m ≤ a) (hn : a+m=N) (run : Run P J s N a r m H T) :
    P*(J*H)*2^ℓ ≤ (m*(ℓ+1)*2^ℓ + N)*(J+2*B+17) + N*(2*D)*2^ℓ := by
  have main : (paths a m)^(2^ℓ) ≤ 2^(m*(ℓ+1)*2^ℓ + N) := by
    rw [← hn]
    exact dyadic_exact a m ℓ
  have sparseCost : (paths N (min m (N/J)))^(2*J) ≤ 2^(N*(2*D)) := by
    have sx : paths N (min m (N/J)) ≤ (2^D)^(N/J) :=
      Nat.le_trans (mono N (Nat.min_le_right _ _))
        (Nat.le_trans (sparse_entropy N J (by omega)) (Nat.pow_le_pow_left ld _))
    calc
      _ ≤ ((2^D)^(N/J))^(2*J) := Nat.pow_le_pow_left sx _
      _ = 2^((N/J*J)*(2*D)) := by rw [←Nat.pow_mul, ←Nat.pow_mul]; congr 1; ac_rfl
      _ ≤ _ := Nat.pow_le_pow_right (by decide) (Nat.mul_le_mul_right _ (Nat.div_mul_le_self N J))
  apply (Nat.pow_le_pow_iff_right (a:=2) (by decide)).mp
  rw [Nat.pow_mul 2 (P*(J*H))]
  apply Nat.le_trans (Nat.pow_le_pow_left (cumulative hj lb (by omega) hma run) _)
  unfold reserve
  rw [Nat.mul_pow, Nat.pow_right_comm (paths a m), Nat.pow_add 2 (_*_), Nat.pow_mul 2 _ (J+2*B+17),
    Nat.pow_mul 2 (N*_) (2^ℓ)]
  exact Nat.mul_le_mul (Nat.pow_le_pow_left main _) (Nat.pow_le_pow_left sparseCost _)

/-- The extra-cost assumption includes every batch's terminal block roll.
For U it counts non-singleton turns. The residual r is charged separately. -/
theorem weighted_run (gate : WeightGate e L P J B D W) (width : ℓ ≤ W)
    (hma : m ≤ a) (hn : a+m=N) (run : Run P J s N a r m H T)
    (extra : e*U ≤ (e+1)*H) :
    e*L*2^ℓ*U ≤ (e+5)*(m*(ℓ+1)*2^ℓ + N) := by
  let q := m*(ℓ+1)*2^ℓ + N
  have pay : P*(J*H)*2^ℓ ≤ q*(J+(2*B+17+2*(D*2^W))) := by
    apply Nat.le_trans (run_scaled ℓ gate.hj gate.lb gate.ld hma hn run)
    rw [show J+(2*B+17+2*(D*2^W)) = J+2*B+17+2*(D*2^W) by omega,
      Nat.mul_add q (J+2*B+17)]
    apply Nat.add_le_add_left
    rw [Nat.mul_assoc N, Nat.mul_assoc 2]
    exact Nat.mul_le_mul (Nat.le_add_left _ _) (Nat.mul_le_mul_left 2
      (Nat.mul_le_mul_left D (Nat.pow_le_pow_right (by decide) width)))
  have loss : e*(J+(2*B+17+2*(D*2^W))) ≤ (e+1)*J := by
    rw [Nat.mul_add, Nat.succ_mul e J]
    exact Nat.add_le_add_left gate.growth _
  have good : 0 < e := Nat.lt_of_lt_of_le (by decide) gate.he
  apply Nat.le_of_mul_le_mul_left _ (Nat.mul_pos (Nat.pow_pos (n:=2) good)
    (Nat.lt_of_lt_of_le (by decide) gate.hj))
  calc
    _ = e*J*2^ℓ*((e*L)*(e*U)) := by rw [Nat.pow_two e]; ac_rfl
    _ ≤ e*J*2^ℓ*(((e+1)*P)*((e+1)*H)) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul gate.bits extra)
    _ = (e+1)*(e+1)*(e*(P*(J*H)*2^ℓ)) := by ac_rfl
    _ ≤ (e+1)*(e+1)*(e*(q*(J+(2*B+17+2*(D*2^W))))) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ pay)
    _ = (e+1)*(e+1)*(q*(e*(J+(2*B+17+2*(D*2^W))))) := by ac_rfl
    _ ≤ (e+1)*(e+1)*(q*((e+1)*J)) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ loss)
    _ = ((e+1)*(e+1)*(e+1))*(J*q) := by ac_rfl
    _ ≤ (e^2*(e+5))*(J*q) := Nat.mul_le_mul_right _ (Credits.Ratio.cube gate.he)
    _ = _ := by unfold q; ac_rfl

/-- Same price with a common denominator, ready to sum over values and
over disjoint sublanes. There is no rounding overhead per class. -/
theorem weighted_wide (gate : WeightGate e L P J B D W) (width : ℓ ≤ W)
    (hma : m ≤ a) (hn : a+m=N) (run : Run P J s N a r m H T)
    (extra : e*U ≤ (e+1)*H) :
    e*L*2^W*U ≤ (e+5)*(m*(ℓ+1)*2^W + N*2^(W-ℓ)) := by
  have bound := Nat.mul_le_mul_right (2^(W-ℓ)) (weighted_run gate width hma hn run extra)
  rw [Nat.mul_right_comm (e*L*2^ℓ), Nat.mul_assoc (e*L), ← Nat.pow_add, Nat.add_sub_of_le width,
    Nat.mul_assoc (e+5), Nat.add_mul _ N, Nat.mul_assoc (m*(ℓ+1)), ← Nat.pow_add,
    Nat.add_sub_of_le width] at bound
  exact bound

#print axioms WeightGate.params
#print axioms dyadic_exact
#print axioms run_scaled
#print axioms weighted_run
#print axioms weighted_wide
end Crease.Entropy
