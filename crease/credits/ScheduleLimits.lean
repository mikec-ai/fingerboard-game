import Run

/-!
All parameter inequalities for a single run. The lane length appears only
in the last room test. Every smaller parameter is shared across lanes.
-/
namespace Crease.Credits

private theorem schedule_ratios {e L s : Nat} (he : 2 ≤ e)
    (budget : 100*(e+1) ≤ s) (cube : s*s^2 ≤ 2*L) :
    120*s^2 ≤ L ∧ e*L ≤ (e+1)*(L-40*s^2) := by
  have major := Nat.le_trans (Nat.mul_le_mul_right (s^2) budget) cube
  rw [Nat.mul_assoc] at major
  have minor := Nat.mul_le_mul_right (s^2) (show 3 ≤ e+1 by omega)
  have large : 120*s^2 ≤ L := by omega
  refine ⟨large,?_⟩
  rw [Nat.mul_sub,Nat.succ_mul e L,Nat.mul_left_comm (e+1) 40]
  omega

private theorem schedule_large {s L : Nat} (hs : 10 ≤ s) (lb : 2^(s-1) ≤ L) :
    2^s * 74 ≤ L^4 := by
  have h : 148 ≤ L := Nat.le_trans (by decide : 148 ≤ 2^9)
    (Nat.le_trans (Nat.pow_le_pow_right (by decide : 0 < 2) (by omega : 9 ≤ s-1)) lb)
  have h3 : 148 ≤ L^3 := by
    have power : L^1 ≤ L^3 := Nat.pow_le_pow_right (by omega) (by decide)
    rw [Nat.pow_one] at power
    exact Nat.le_trans h power
  calc
    _ = 2^(s-1)*148 := by
      have p : 2^s = 2^(s-1)*2 := by rw [← Nat.pow_succ,show (s-1).succ=s by omega]
      rw [p,Nat.mul_assoc]
    _ ≤ L * L^3 := Nat.mul_le_mul lb h3
    _ = L^4 := Nat.pow_succ'.symm

private theorem schedule_trim {L s k D : Nat} (ub : L ≤ 2^s) (h : s*k ≤ D) :
    L^k ≤ 2^D := by
  apply Nat.le_trans (Nat.pow_le_pow_left ub _)
  rw [← Nat.pow_mul]
  exact Nat.pow_le_pow_right (by decide) h

theorem schedules {J e L s : Nat} (he : 2 ≤ e) (hj : 257 ≤ J) (hs : 10 ≤ s)
    (lb : 2^(s-1) ≤ L) (ub : L ≤ 2^s) (cube : s*s^2 ≤ 2*L)
    (scale : 100*(e+1) + (1+8*J^2) + 2*(J^7)^(2*J^7+1) ≤ s) :
    let P := L-40*s^2
    let C := L^4
    let T := 2^(2*s^2)
    P+40*s^2 ≤ L ∧ e*(1+8*J^2+s) ≤ s^2 ∧ e*L ≤ (e+1)*P ∧ 6*e ≤ L ∧
    ∀ N, 2*T*C^(s+1)*2^P+C ≤ N → Schedule P J s L N (J^7) C T := by
  obtain ⟨large,ratio⟩ := schedule_ratios he (by omega) cube
  have sq : 10*s ≤ s^2 := by rw [Nat.pow_two]; exact Nat.mul_le_mul_right _ hs
  have l4 : L ≤ L^4 := by
    have power : L^1 ≤ L^4 := Nat.pow_le_pow_right (by omega) (by decide)
    rwa [Nat.pow_one] at power
  have lin : J ≤ J^2 := by
    have power : J^1 ≤ J^2 := Nat.pow_le_pow_right (by omega) (by decide)
    rwa [Nat.pow_one] at power
  refine ⟨by omega,?_,ratio,by omega,?_⟩
  · calc
      _ ≤ e*(2*s) := Nat.mul_le_mul_left e (by omega)
      _ = (2*e)*s := by rw [Nat.mul_left_comm,Nat.mul_assoc]
      _ ≤ s*s := Nat.mul_le_mul_right _ (by omega)
      _ = s^2 := (Nat.pow_two _).symm
  intro N room
  refine ⟨⟨hj,rfl,by omega,by omega,by omega,?_,by omega,Nat.le_refl _⟩,
    schedule_large hs lb,by omega,by omega,?_,schedule_trim ub (by omega)⟩
  · rw [← Nat.pow_mul]
    exact schedule_trim ub (by omega)
  rw [Nat.succ_mul J J,←Nat.pow_two]
  omega

#print axioms schedules

end Crease.Credits
