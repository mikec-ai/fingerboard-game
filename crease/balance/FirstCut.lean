import Sharp

/-! For a safe mask, a failed first cut is exactly a circular gap of two. -/
namespace Crease.Balance

def oneCut (m : Mask) : Prop :=
  ∀ (s : Fin m.M) (i j k : Fin m.K),
    labelNear (residue m s i) (residue m s j) (residue m s k) →
      residue m s i = residue m s j ∧ residue m s j = residue m s k

theorem delayed_only_iff (m : Mask) (safe : delayedSafe m) : ¬oneCut m ↔ twoApart m := by
  have hm := m.base
  letI : NeZero m.M := ⟨by omega⟩
  constructor
  · intro fail
    by_contra no
    apply fail
    intro s i j k h
    have forbidden (u v : Fin m.K) : residue m s u + 2 ≠ residue m s v := by
      intro eq
      apply no
      refine ⟨u,v,?_⟩
      have shift : gap m u v = (m.digit v + s - (m.digit u + s)).val := by
        rw [add_sub_add_right_eq_sub, Fin.coe_sub]
        rfl
      have le : residue m s u ≤ residue m s v := by omega
      rw [shift, Fin.sub_val_of_le le, ← residue_eq, ← residue_eq]
      omega
    have fwd := forbidden i k
    have rev := forbidden k i
    have test : endpointPattern (residue m s i) (residue m s j) (residue m s k) :=
      (safe s).2 i j k h
    unfold endpointPattern at test
    omega
  · rintro ⟨i,j,h⟩ pass
    have zero : residue m (-m.digit i) i = 0 := by
      rw [residue_eq, add_neg_cancel, Fin.val_zero]
    have two : residue m (-m.digit i) j = 2 := by
      rw [residue_eq, ← sub_eq_add_neg, Fin.coe_sub]
      exact h
    have test := pass (-m.digit i) i i j
    rw [zero,two] at test
    exact (by unfold labelNear; decide : ¬ (labelNear 0 0 2 → 0 = 0 ∧ 0 = 2)) test

#print axioms delayed_only_iff
end Crease.Balance
