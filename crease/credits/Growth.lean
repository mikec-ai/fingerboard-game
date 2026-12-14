import Price

/-!
Explicit ternary depth and the global width cutoff. Bound the powers
by powers of two before comparing exponents, so no logarithm or floor
conversion is needed.
-/
namespace Crease.Credits

variable {s L P n e : Nat}

/-- Four ternary levels cover six bits of leaf decay. -/
private theorem levels (hl : L ≤ 2^s) :
    2^(4*s)*L^2 ≤ 3^(4*s) ∧ 3^(4*s) ≤ 2^(8*s) := by
  constructor
  · calc
      _ ≤ 2^(4*s)*(2^s)^2 := Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hl 2)
      _ = (2^6)^s := by rw [←Nat.pow_mul,←Nat.pow_add,←Nat.pow_mul]; congr 1; omega
      _ ≤ _ := by rw [Nat.pow_mul 3]; exact Nat.pow_le_pow_left (by decide) _
  · rw [Nat.pow_mul, Nat.pow_mul]
    exact Nat.pow_le_pow_left (by decide) _

/-- A loose bound independent of any lower estimate for L. -/
private theorem fixed_cap (hl : L ≤ 2^s) :
    2*Price.fixed L+1 ≤ 2^(5+2*s) := by
  have pos := Nat.two_pow_pos s
  have bound : (L+1)*(L+2) ≤ (2*2^s)*(3*2^s) := Nat.mul_le_mul (by omega) (by omega)
  rw [show 2*2^s*(3*2^s) = 6*2^(2*s) by
    rw [Nat.mul_comm 2 s, Nat.pow_mul, Nat.pow_two,show 6 = 2*3 by decide]; ac_rfl] at bound
  have := Nat.two_pow_pos (2*s)
  unfold Price.fixed
  rw [Nat.pow_add,show 2^5 = 32 by decide]
  omega

theorem growth (hs : 10 ≤ s) (he : e ≤ s) (hl : L ≤ 2^s) (hn : 2^L ≤ n)
    (slack : P + 40*s^2 ≤ L) :
    let C := L^4
    let T := 2^(2*s^2)
    let b := 4*s
    let cutoff := 6*(2*T*C^(s+1)*2^P+C)+3
    3^b*cutoff ≤ n ∧ 2^b*L^2 ≤ 3^b ∧ e*L*2^b*(2*Price.fixed L+1) ≤ n := by
  dsimp only
  have sq : s ≤ s^2 := by
    rw [Nat.pow_two]
    exact Nat.le_mul_of_pos_right s (by omega)
  obtain ⟨leaves,branches⟩ := levels hl
  refine ⟨?_,leaves,?_⟩
  · let W := 1+2*s^2+4*s*(s+1)+P
    have margin : 8*s+(4+W) ≤ L := by
      unfold W
      rw [Nat.mul_succ, Nat.mul_assoc 4,←Nat.pow_two]
      omega
    have cw : L^4 ≤ 2^(4*s) := by
      rw [Nat.mul_comm 4 s,Nat.pow_mul]
      exact Nat.pow_le_pow_left hl _
    have cover : L^4 ≤ 2^W := by
      apply Nat.le_trans cw
      apply Nat.pow_le_pow_right (by decide)
      unfold W
      rw [Nat.mul_succ]
      omega
    have cell : 2*2^(2*s^2)*(L^4)^(s+1)*2^P ≤ 2^W := by
      calc
        _ ≤ 2*2^(2*s^2)*(2^(4*s))^(s+1)*2^P :=
          Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left cw _))
        _ = _ := by unfold W; simp only [Nat.pow_add,Nat.pow_one,Nat.pow_mul 2 (4*s)]
    have cut : 6*(2*2^(2*s^2)*(L^4)^(s+1)*2^P+L^4)+3 ≤ 2^(4+W) := by
      rw [Nat.pow_add 2 4,show 2^4 = 16 by decide]
      have := Nat.two_pow_pos W
      omega
    calc
      _ ≤ 2^(8*s)*2^(4+W) := Nat.mul_le_mul branches cut
      _ = 2^(8*s+(4+W)) := (Nat.pow_add _ _ _).symm
      _ ≤ _ := Nat.le_trans (Nat.pow_le_pow_right (by decide) margin) hn
  · have es : e ≤ 2^s := Nat.le_trans he (Nat.le_of_lt Nat.lt_two_pow_self)
    calc
      _ ≤ 2^s*2^s*2^(4*s)*2^(5+2*s) :=
        Nat.mul_le_mul (Nat.mul_le_mul_right _ (Nat.mul_le_mul es hl)) (fixed_cap hl)
      _ ≤ 2^L := by
        simp only [←Nat.pow_add]
        exact Nat.pow_le_pow_right (by decide) (by omega)
      _ ≤ _ := hn

#print axioms growth

end Crease.Credits
