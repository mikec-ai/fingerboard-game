import Avoid

/-! A finite obstruction specifies a root shift and a second choice per
parent. Repeating that choice in its subtree keeps the indicated endpoints. -/
namespace Crease.Balance

def residue (m : Mask) (s : Fin m.M) (i : Fin m.K) : ℕ :=
  ((m.digit i).val + s.val) % m.M

theorem residue_eq (m : Mask) (s : Fin m.M) (i : Fin m.K) :
    residue m s i = (m.digit i + s).val := rfl

theorem residue_lt (m : Mask) (s : Fin m.M) (i : Fin m.K) :
    residue m s i < m.M := (m.digit i + s).isLt

def allows (m : Mask) (s : Fin m.M) (b : ℕ) : Prop :=
  b ≤ 1 ∧ ∃ i, residue m s i = b * (m.M - 1)

def obstructed (m : Mask) : Prop :=
  ∃ (s : Fin m.M) (g : Fin m.K → Fin m.M) (i j k : Fin m.K) (b c d : ℕ),
    allows m (g i) b ∧ allows m (g j) c ∧ allows m (g k) d ∧
    (residue m s i + b) + (residue m s k + d) = 2 * (residue m s j + c) ∧
    residue m s i + b ≠ residue m s k + d

theorem allows_shift (m : Mask) (b : ℕ) (hb : b ≤ 1) :
    ∃ s, allows m s b := by
  have hm := m.base
  letI : NeZero m.M := ⟨by omega⟩
  let i : Fin m.K := ⟨0,m.nonempty⟩
  let t : Fin m.M := ⟨b * (m.M - 1), by
    rcases Nat.eq_zero_or_pos b with h|h
    · simp [h]; omega
    · simp [show b = 1 by omega]; omega⟩
  refine ⟨t - m.digit i,hb,i,?_⟩
  rw [residue_eq, add_sub_cancel]

end Crease.Balance
