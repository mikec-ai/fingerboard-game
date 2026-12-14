import Barrier

/-! The anchor i determines a cut of the cycle. Checking all ordered
triples at just these anchored cuts suffices, without enumerating shifts. -/
namespace Crease.Balance

/-- Clockwise distance from digit i to digit j, in cells. -/
def gap (m : Mask) (i j : Fin m.K) : ℕ :=
  (m.M - (m.digit i).val + (m.digit j).val) % m.M

/-- K³ ordered tests. Repeated indices detect adjacent digits. -/
def gapSafe (m : Mask) : Prop :=
  ∀ i j k : Fin m.K, labelNear 0 (gap m i j) (gap m i k) →
    endpointPattern 0 (gap m i j) (gap m i k)

private theorem gap_shift (m : Mask) (s : Fin m.M) (i j : Fin m.K) :
    gap m i j = (m.digit j + s - (m.digit i + s)).val := by
  letI : NeZero m.M := ⟨by have := m.base; omega⟩
  rw [add_sub_add_right_eq_sub, Fin.coe_sub]
  rfl

private theorem gap_forward (m : Mask) (s : Fin m.M) (i j : Fin m.K)
    (h : residue m s i ≤ residue m s j) :
    gap m i j = residue m s j - residue m s i := by
  rw [gap_shift m s]
  exact Fin.sub_val_of_le h

private theorem gap_unit_excluded {m : Mask} (h : gapSafe m) (i j : Fin m.K) :
    gap m i j ≠ 1 := by
  have zero : gap m i i = 0 := by
    rw [gap_forward m (m.digit i) i i le_rfl, Nat.sub_self]
  intro e
  have bad := h i i j (by rw [zero,e]; unfold labelNear; decide)
  rw [zero,e] at bad
  exact (by unfold endpointPattern; decide : ¬ endpointPattern 0 0 1) bad

private theorem anchor_first {m : Mask} (h : gapSafe m) (s : Fin m.M)
    (i j k : Fin m.K) (hij : residue m s i ≤ residue m s j)
    (hik : residue m s i ≤ residue m s k)
    (near : labelNear (residue m s i) (residue m s j) (residue m s k)) :
    endpointPattern (residue m s i) (residue m s j) (residue m s k) := by
  have test := h i j k
  rw [gap_forward m s i j hij, gap_forward m s i k hik] at test
  unfold labelNear at near test
  have hp := test (by omega)
  unfold endpointPattern at hp ⊢
  omega

private theorem from_anchors {m : Mask} (h : gapSafe m) : delayedSafe m := by
  intro s
  constructor
  · intro i j
    change residue m s i + 2 ≤ residue m s j + m.M
    by_contra! bad
    have hi := residue_lt m s i
    have hm := m.base
    apply gap_unit_excluded h i j
    rw [gap_shift m s i j, Fin.coe_sub, ← residue_eq, ← residue_eq,
      show m.M - residue m s i + residue m s j = 1 by omega, Nat.mod_eq_of_lt hm]
  intro i j k near
  change labelNear (residue m s i) (residue m s j) (residue m s k) at near
  change endpointPattern (residue m s i) (residue m s j) (residue m s k)
  by_cases hi : residue m s i ≤ residue m s j ∧ residue m s i ≤ residue m s k
  · exact anchor_first h s i j k hi.1 hi.2 near
  by_cases hk : residue m s k ≤ residue m s j ∧ residue m s k ≤ residue m s i
  · have rev := anchor_first h s k j i hk.1 hk.2 (by
      unfold labelNear at near ⊢
      omega)
    unfold endpointPattern at rev ⊢
    omega
  -- If the middle digit is uniquely smallest, both gaps are at least two.
  have u := gap_unit_excluded h j i
  have v := gap_unit_excluded h j k
  rw [gap_forward m s j i (by omega)] at u
  rw [gap_forward m s j k (by omega)] at v
  unfold labelNear at near
  omega

/-- Equivalence to the full cyclic-shift test used by the Salem construction. -/
theorem gapSafe_iff (m : Mask) : gapSafe m ↔ delayedSafe m := by
  refine ⟨from_anchors,?_⟩
  letI : NeZero m.M := ⟨by have := m.base; omega⟩
  intro h i j k
  have anchored (l : Fin m.K) : residue m (-m.digit i) l = gap m i l := by
    rw [residue_eq, ← sub_eq_add_neg, Fin.coe_sub]
    rfl
  have zero : residue m (-m.digit i) i = 0 := by
    rw [residue_eq, add_neg_cancel, Fin.val_zero]
  have test := (h (-m.digit i)).2 i j k
  change labelNear (residue m (-m.digit i) i) (residue m (-m.digit i) j)
      (residue m (-m.digit i) k) →
    endpointPattern (residue m (-m.digit i) i) (residue m (-m.digit i) j)
      (residue m (-m.digit i) k) at test
  rw [zero, anchored, anchored] at test
  exact test

#print axioms gapSafe_iff
end Crease.Balance
