import Std

/-!
The arithmetic of the localization argument in section 4 of all-words.tex.
An exponent a certifies M^s ≤ m^s * 2^a, so it is measured in 1/s bits.
The loss in the number of survivors is measured at the same scale.
-/
namespace AllCostMass

/-- Cost remaining with at most d more pairings, multiplied by s.
A pairing costs at most a+B*s ticks. A concentration costs at most K*s.
Here B and K bound log₂(4C) and log₂(19s) from above. -/
def budget (s B K d a : Nat) :=
  s*((2^d-1)*(a+8)+d*(B*s)) + K*(2^d*(a+8))

theorem pairing_budget (s B K d a : Nat) :
    s * (a+B*s) + budget s B K d (2*a+8) ≤ budget s B K (d+1) a := by
  have pos : 1 ≤ (2:Nat)^d := Nat.pow_pos (by decide)
  have r : 2^(d+1)-1 = 2*(2^d-1)+1 := by rw [Nat.pow_succ]; omega
  unfold budget
  rw [r, Nat.pow_succ, (show 2*a+8+8 = 2*(a+8) by omega),
      Nat.add_mul (2*(2^d-1)), Nat.one_mul, Nat.mul_assoc 2 (2^d-1),
      Nat.mul_left_comm (2^d-1) 2, Nat.mul_assoc (2^d) 2, Nat.succ_mul d]
  simp only [Nat.mul_add]
  omega

theorem concentration_budget {s B K d a b : Nat} (gain : b+s*s ≤ a) :
    s * (K*s) + budget s B K d b ≤ budget s B K d a := by
  have pos : 1 ≤ (2:Nat)^d := Nat.pow_pos (by decide)
  have x := Nat.mul_le_mul_left (s*(2^d-1)) (by omega : b+8 ≤ a+8)
  have y := Nat.mul_le_mul_left (K*2^d) (by omega : s*s+(b+8) ≤ a+8)
  have z := Nat.mul_le_mul_left (K*(s*s)) pos
  rw [Nat.mul_one, Nat.mul_right_comm K] at z
  rw [Nat.mul_add] at y
  unfold budget
  rw [Nat.mul_left_comm s K, Nat.mul_add s, Nat.mul_add s _ (d*(B*s)),
    ← Nat.mul_assoc s (2^d-1), ← Nat.mul_assoc s (2^d-1),
    ← Nat.mul_assoc K (2^d), ← Nat.mul_assoc K (2^d)]
  omega

/-- Abstract prefix ending at p survivors, including a possible first drop.
Local density and count inequalities are hypotheses here. The initial exponent a
can be rounded upward. -/
inductive Prefix (s B K : Nat) : (d M m a p : Nat) → Prop
  | halt (d M m a : Nat) : Prefix s B K d M m a m
  | focus {d M m a w v b p : Nat}
      (density : w^s ≤ v^s * 2^b) (gain : b+s*s ≤ a) (count : m ≤ 2^K*v)
      (rest : Prefix s B K d w v b p) : Prefix s B K d M m a p
  | pair {d M m a w v p : Nat}
      (density : w^s ≤ v^s * 2^(2*a+8)) (count : m*m ≤ 2^B*M*v)
      (rest : Prefix s B K d w v (2*a+8) p) : Prefix s B K (d+1) M m a p

theorem loss {s B M m v a : Nat} (density : M^s ≤ m^s * 2^a)
    (count : m*m ≤ 2^B*M*v) : m^s ≤ v^s * 2^(a+B*s) := by
  have c := Nat.pow_le_pow_left count s
  rw [Nat.mul_pow,Nat.mul_pow,Nat.mul_pow,← Nat.pow_mul] at c
  by_cases z : m^s = 0
  · rw [z]; exact Nat.zero_le _
  apply Nat.le_of_mul_le_mul_left _ (Nat.pos_of_ne_zero z)
  rw [Nat.pow_add]
  exact Nat.le_trans c (Nat.le_trans (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ density))
    (Nat.le_of_eq (by ac_rfl)))

theorem survivors {s B K d M m a p : Nat} (path : Prefix s B K d M m a p)
    (initial : M^s ≤ m^s * 2^a) :
    ∃ j, m^s ≤ p^s * 2^j ∧ s*j ≤ budget s B K d a := by
  induction path with
  | halt => exact ⟨0, by simp, by simp⟩
  | @focus d M m a w v b p density gain count _ ih =>
    obtain ⟨j,c,l⟩ := ih density
    have h := Nat.pow_le_pow_left count s
    rw [Nat.mul_pow, ← Nat.pow_mul] at h
    refine ⟨K*s+j, ?_, ?_⟩
    · rw [Nat.pow_add]
      exact Nat.le_trans h (Nat.le_trans (Nat.mul_le_mul_left _ c) (Nat.le_of_eq (by ac_rfl)))
    rw [Nat.mul_add]
    exact Nat.le_trans (Nat.add_le_add_left l _) (concentration_budget gain)
  | @pair d M m a w v p density count _ ih =>
    obtain ⟨j,c,l⟩ := ih density
    have h := loss initial count
    refine ⟨a+B*s+j, ?_, ?_⟩
    · rw [Nat.pow_add 2 (a+B*s)]
      exact Nat.le_trans h (Nat.le_trans (Nat.mul_le_mul_right _ c) (Nat.le_of_eq (by ac_rfl)))
    rw [Nat.mul_add]
    exact Nat.le_trans (Nat.add_le_add_left l _) (pairing_budget s B K d a)

theorem no_drop {s B K d M m a p minCount : Nat} (path : Prefix s B K d M m a p)
    (initial : M^s ≤ m^s * 2^a)
    (room : minCount^(s*s) * 2^(budget s B K d a) < m^(s*s)) :
    minCount < p := by
  obtain ⟨j,c,l⟩ := survivors path initial
  have h := Nat.pow_le_pow_left c s
  rw [Nat.mul_pow, ← Nat.pow_mul, ← Nat.pow_mul, ← Nat.pow_mul, Nat.mul_comm j s] at h
  apply Nat.lt_of_not_ge
  intro small
  exact (Nat.not_le_of_lt room) (Nat.le_trans h (Nat.mul_le_mul (Nat.pow_le_pow_left small _)
    (Nat.pow_le_pow_right (by decide) l)))

end AllCostMass

#print axioms AllCostMass.no_drop
#print axioms AllCostMass.survivors
