import Rating

/-! Close a line into a cycle by leaving room for one longer gap.
Every triple crossing the cut then has one short gap and one long gap. -/
namespace Crease.Balance

private theorem gap_cases {m : Mask} (i j : Fin m.K) (pos : 0 < gap m i j) :
    ((m.digit i).val < (m.digit j).val ∧
      (m.digit i).val + gap m i j = (m.digit j).val) ∨
    ((m.digit j).val < (m.digit i).val ∧
      (m.digit i).val + gap m i j = m.M + (m.digit j).val) := by
  have hi := (m.digit i).isLt
  have hj := (m.digit j).isLt
  unfold gap at pos ⊢
  rcases le_or_gt (m.digit i).val (m.digit j).val with h|h
  · have eq : m.M - (m.digit i).val + (m.digit j).val =
        ((m.digit j).val - (m.digit i).val) + m.M := by omega
    rw [eq,Nat.add_mod_right,Nat.mod_eq_of_lt (by omega)] at pos ⊢
    exact Or.inl (by omega)
  · right
    rw [Nat.mod_eq_of_lt (by omega)]
    omega

private theorem circle_pair_cost (M v : ℕ) (h : 3 ≤ v) : pairCost M v 7 := by
  have hv : (3:ℝ) ≤ v := by exact_mod_cast h
  have hm : 0 ≤ (M:ℝ) := Nat.cast_nonneg _
  unfold pairCost
  nlinarith [mul_nonneg (sub_nonneg.mpr hv) hm]

private theorem separated_triple (v w : ℕ)
    (h : 4*v+7 ≤ 3*(w-v) ∨ 4*(w-v)+7 ≤ 3*v) : tripleCost v w 7 := by
  unfold tripleCost
  rcases h with h|h
  · have le : 7*(v:ℝ)+7 ≤ 3*w := by exact_mod_cast (show 7*v+7 ≤ 3*w by omega)
    linarith [le_abs_self ((w:ℝ)-2*v)]
  · have le : 4*(w:ℝ)+7 ≤ 7*v := by exact_mod_cast (show 4*w+7 ≤ 7*v by omega)
    linarith [neg_le_abs ((w:ℝ)-2*v)]

/-- A triple crossing the cut spends at least three units on the
unused ordinary gap. The gap being tested can therefore be at most
d−3, saving four units in the bridge required to dominate it. -/
theorem closure_improved (m : Mask) (d : ℕ) (hm : d + max 3 ((4*d+9)/3 - 4) ≤ m.M)
    (bound : ∀ i, (m.digit i).val ≤ d)
    (pair : ∀ i j, (m.digit i).val < (m.digit j).val →
      (m.digit i).val + 3 ≤ (m.digit j).val)
    (triple : ∀ i j k, (m.digit i).val < (m.digit j).val →
      (m.digit j).val < (m.digit k).val →
      4*((m.digit j).val-(m.digit i).val)+7 ≤ 3*((m.digit k).val-(m.digit j).val) ∨
      4*((m.digit k).val-(m.digit j).val)+7 ≤ 3*((m.digit j).val-(m.digit i).val)) :
    rating m 7 := by
  constructor
  · intro i j pos
    apply circle_pair_cost
    rcases gap_cases i j pos with ⟨lt,h⟩|⟨lt,h⟩
    · have := pair i j lt
      omega
    · have := bound i
      omega
  intro i j k pos order
  apply separated_triple
  have hi := bound i
  have hj := bound j
  have hk := bound k
  rcases gap_cases i j pos with ⟨ij,v⟩|⟨ji,v⟩ <;>
    rcases gap_cases i k (pos.trans order) with ⟨ik,w⟩|⟨ki,w⟩
  · have h := triple i j k ij (by omega)
    omega
  · left
    have := pair k i ki
    omega
  · omega
  · right
    have := pair k i ki
    omega

theorem circular_seven (m : Mask) (d : ℕ) (hm : m.M = d + ((4*d+9)/3))
    (bound : ∀ i, (m.digit i).val ≤ d)
    (pair : ∀ i j, (m.digit i).val < (m.digit j).val →
      (m.digit i).val + 3 ≤ (m.digit j).val)
    (triple : ∀ i j k, (m.digit i).val < (m.digit j).val →
      (m.digit j).val < (m.digit k).val →
      4*((m.digit j).val-(m.digit i).val)+7 ≤ 3*((m.digit k).val-(m.digit j).val) ∨
      4*((m.digit k).val-(m.digit j).val)+7 ≤ 3*((m.digit j).val-(m.digit i).val)) :
    rating m 7 :=
  closure_improved m d (by omega) bound pair triple

#print axioms closure_improved
#print axioms circular_seven
end Crease.Balance
