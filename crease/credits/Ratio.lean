import Price

/-!
Turn a finite price certificate into a bound with leading factor 1 + 7/e.
All comparisons use natural numbers, including the three relative errors.
The choice of parameters and the construction of the tree remain separate.
-/
namespace Crease.Credits.Ratio
open Price

variable {e s J B D P L b n T r : Nat}

private theorem inflate {x y : Nat} (h : e*y ≤ x) :
    e*(x+y) ≤ (e+1)*x := by
  rw [Nat.mul_add,Nat.succ_mul]
  exact Nat.add_le_add_left h _

/-- For e ≥ 2 the three relative factors together cost at most 5/e. -/
theorem cube (he : 2 ≤ e) : (e+1)*(e+1)*(e+1) ≤ e^2*(e+5) := by
  have sq := Nat.mul_le_mul_right e he
  simp only [Nat.pow_two, Nat.mul_add, Nat.add_mul, Nat.one_mul, Nat.mul_one]
  omega

theorem variable_cost (he : 2 ≤ e) (setup : e*(1+8*J^2+s) ≤ s^2)
    (growth : e*(2*B+17+2*D) ≤ J) (bits : e*L ≤ (e+1)*P) :
    e*L*price s J B D ≤ (e+5)*scale s J P := by
  have ep : 0 < e := by omega
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n:=2) ep)
  have main := Nat.mul_le_mul (Nat.mul_le_mul (inflate setup) (inflate growth)) bits
  unfold price scale
  calc
    _ = e*(s^2+(1+8*J^2+s)) * (e*(J+(2*B+17+2*D))) * (e*L) := by
      rw [Nat.pow_two e]; ac_rfl
    _ ≤ _ := main
    _ = (e+1)*(e+1)*(e+1) * (s^2*J*P) := by ac_rfl
    _ ≤ e^2*(e+5) * (s^2*J*P) := Nat.mul_le_mul_right _ (cube he)
    _ = _ := by ac_rfl

theorem compare (he : 2 ≤ e) (setup : e*(1+8*J^2+s) ≤ s^2)
    (growth : e*(2*B+17+2*D) ≤ J) (bits : e*L ≤ (e+1)*P)
    (tail : 6*e ≤ L) (fixedCost : e*L*2^b*(2*fixed L+1) ≤ n)
    (bound : den s J P L*(T+r) ≤ (price s J B D*L^2 + 6*scale s J P)*n +
      2^b*den s J P L*(2*fixed L+1)) :
    e*L*(T+r) ≤ (e+7)*n := by
  have ep : 0 < e := by omega
  have lp : 0 < L := by omega
  have sp : 0 < s^2 := Nat.lt_of_lt_of_le (Nat.mul_pos ep (by omega)) setup
  have jp : 0 < J := Nat.lt_of_lt_of_le (Nat.mul_pos ep (by omega)) growth
  have pp : 0 < P := Nat.pos_of_mul_pos_left (Nat.lt_of_lt_of_le (Nat.mul_pos ep lp) bits)
  have dp : 0 < den s J P L :=
    Nat.mul_pos (Nat.mul_pos (Nat.mul_pos sp jp) pp) (Nat.pow_pos lp)
  have core : e*L*(price s J B D*L^2 + 6*scale s J P) ≤ (e+6)*den s J P L := by
    rw [Nat.mul_add, show e+6 = (e+5)+1 by omega, Nat.succ_mul (e+5)]
    apply Nat.add_le_add
    · rw [← Nat.mul_assoc, den, ← Nat.mul_assoc]
      exact Nat.mul_le_mul_right _ (variable_cost he setup growth bits)
    · calc
        _ = scale s J P * (L * (6*e)) := by ac_rfl
        _ ≤ scale s J P * (L * L) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ tail)
        _ = _ := by rw [den,Nat.pow_two]
  have extra : e*L*(2^b*den s J P L*(2*fixed L+1)) ≤ den s J P L*n := by
    exact Nat.le_trans (Nat.le_of_eq (by ac_rfl)) (Nat.mul_le_mul_left _ fixedCost)
  apply Nat.le_of_mul_le_mul_left _ dp
  calc
    _ = e*L*(den s J P L*(T+r)) := by ac_rfl
    _ ≤ _ := Nat.mul_le_mul_left _ bound
    _ ≤ (e+6)*den s J P L*n + den s J P L*n := by
      rw [Nat.mul_add, ← Nat.mul_assoc (e*L) _ n]
      exact Nat.add_le_add (Nat.mul_le_mul_right n core) extra
    _ = _ := by
      rw [show e+7 = (e+6)+1 by omega, Nat.succ_mul (e+6), Nat.mul_add]
      ac_rfl

theorem tree (he : 2 ≤ e) (setup : e*(1+8*J^2+s) ≤ s^2)
    (growth : e*(2*B+17+2*D) ≤ J) (bits : e*L ≤ (e+1)*P)
    (tail : 6*e ≤ L) (fixedCost : e*L*2^b*(2*fixed L+1) ≤ n)
    (lb : 256*J^6 ≤ 2^B) (ld : 16*J ≤ 2^D) (cut : 2^b*L^2 ≤ 3^b)
    (t : Tree P J s L b n T r) : e*L*(T+r) ≤ (e+7)*n := by
  have hj : 8 ≤ J := Nat.le_trans
    (by decide : 8 ≤ 2*17)
    (Nat.le_trans (Nat.mul_le_mul he (by omega)) growth)
  exact compare he setup growth bits tail fixedCost (total hj (by omega) lb ld cut t)

#print axioms cube
#print axioms variable_cost
#print axioms compare
#print axioms tree
end Crease.Credits.Ratio
