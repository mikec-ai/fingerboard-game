import Circular
import Doubling

/-! The base four exception matters. At any larger base a rating
of seven forces spacing at least three even across the cyclic cut. -/
namespace Crease.Balance

private theorem oriented {m : Mask} {i j : Fin m.K}
    (lt : (m.digit i).val < (m.digit j).val) :
    gap m i j = (m.digit j).val - (m.digit i).val ∧
    gap m j i = m.M - (m.digit j).val + (m.digit i).val := by
  have hi := (m.digit i).isLt
  have hj := (m.digit j).isLt
  unfold gap
  rw [show m.M - (m.digit i).val + (m.digit j).val =
    ((m.digit j).val - (m.digit i).val) + m.M by omega,
    Nat.add_mod_right,Nat.mod_eq_of_lt (by omega),Nat.mod_eq_of_lt (by omega)]
  exact ⟨rfl,rfl⟩

private theorem min_gap {m : Mask} (hr : rating m 7) (i j : Fin m.K)
    (pos : 0 < gap m i j) : 2 ≤ gap m i j ∧ (4 < m.M → 3 ≤ gap m i j) := by
  have h := hr.1 i j pos
  have hm : (2:ℝ) ≤ m.M := by exact_mod_cast m.base
  unfold pairCost at h
  have ne : gap m i j ≠ 1 := by
    intro eq
    rw [eq,Nat.cast_one] at h
    linarith
  refine ⟨by omega,fun lt => ?_⟩
  by_contra! bad
  have lt' : (4:ℝ) < m.M := by exact_mod_cast lt
  rw [show gap m i j = 2 by omega, Nat.cast_ofNat] at h
  linarith

theorem linearize (m : Mask) (hm : 4 < m.M) (hr : rating m 7) :
    ∃ f : Fin m.K ↪ ℕ, lineRule f (m.M-1) := by
  let f : Fin m.K ↪ ℕ := ⟨fun i => (m.digit i).val,
    fun _ _ h => m.digit.injective (Fin.ext h)⟩
  have bound (i : Fin m.K) : f i < m.M := (m.digit i).isLt
  have forward {i j : Fin m.K} (h : f i < f j) : gap m i j = f j - f i :=
    (oriented h).1
  refine ⟨f,fun i => Nat.le_sub_one_of_lt (bound i),?_,?_⟩
  · intro i j h
    have eq := forward h
    have := (min_gap hr i j (by omega)).2 hm
    omega
  intro i j k hij hjk
  have v := forward hij
  have w := forward (hij.trans hjk)
  have cost := hr.2 i j k (by omega) (by omega)
  unfold tripleCost at cost
  rcases le_total 0 ((gap m i k:ℝ) - 2*gap m i j) with pos|neg
  · rw [abs_of_nonneg pos] at cost
    have : 7*gap m i j+7 ≤ 3*gap m i k := by
      exact_mod_cast (show 7*(gap m i j:ℝ)+7 ≤ 3*gap m i k by linarith)
    omega
  · rw [abs_of_nonpos neg] at cost
    have : 4*gap m i k+7 ≤ 7*gap m i j := by
      exact_mod_cast (show 4*(gap m i k:ℝ)+7 ≤ 7*gap m i j by linarith)
    omega

theorem small_mask (m : Mask) (hm : m.M ≤ 4) (hr : rating m 7) :
    m.K ^ 2 ≤ m.M := by
  have forced {i j : Fin m.K} (h : (m.digit i).val < (m.digit j).val) :
      m.M = 4 ∧ (m.digit i).val + 2 = (m.digit j).val := by
    obtain ⟨v,w⟩ := oriented h
    have hj := (m.digit j).isLt
    have lo := (min_gap hr i j (by omega)).1
    have hi := (min_gap hr j i (by omega)).1
    omega
  have sep {i j : Fin m.K} (ne : i ≠ j) : m.M = 4 ∧
      ((m.digit i).val + 2 = (m.digit j).val ∨
        (m.digit j).val + 2 = (m.digit i).val) := by
    have h : (m.digit i).val ≠ (m.digit j).val :=
      fun e => ne (m.digit.injective (Fin.ext e))
    rcases lt_or_gt_of_ne h with l|l
    · exact ⟨(forced l).1,Or.inl (forced l).2⟩
    · exact ⟨(forced l).1,Or.inr (forced l).2⟩
  by_cases hs : m.K ≤ 1
  · have := m.base
    exact (Nat.pow_le_pow_left hs 2).trans (by omega)
  let i : Fin m.K := ⟨0,by omega⟩
  let j : Fin m.K := ⟨1,by omega⟩
  have ij := sep (show i ≠ j by simp [i,j])
  have two : m.K ≤ 2 := by
    by_contra! big
    let k : Fin m.K := ⟨2,by omega⟩
    have ik := sep (show i ≠ k by simp [i,k])
    have jk := sep (show j ≠ k by simp [j,k])
    omega
  exact (Nat.pow_le_pow_left two 2).trans (by omega)

#print axioms linearize
#print axioms small_mask
end Crease.Balance
