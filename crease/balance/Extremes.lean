import Sharp

/-! Witness histories for three distinct labels. The endpoints may be
chosen independently only after those three branches have split.
The corresponding two-label witness is `pair_points` in Sharp. -/
namespace Crease.Balance

theorem triple_points (m : Mask) (i j k : Fin m.K)
    (hv : 0 < gap m i j) (hw : gap m i j < gap m i k)
    (b c : ℕ) (hb : b ≤ 1) (hc : c ≤ 1) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) ∧
      (b:ℝ) / (m.M:ℝ) ∈ limitSet a ∧
      ((gap m i j:ℝ) + c) / (m.M:ℝ) ∈ limitSet a ∧
      ((gap m i k:ℝ) + b) / (m.M:ℝ) ∈ limitSet a := by
  letI : NeZero m.M := ⟨by have := m.base; omega⟩
  let s := -m.digit i
  have anchor (l : Fin m.K) : residue m s l = gap m i l := by
    rw [residue_eq, ← sub_eq_add_neg, Fin.coe_sub]
    rfl
  have zero : residue m s i = 0 := by
    rw [residue_eq,show m.digit i + s = 0 from add_neg_cancel _, Fin.val_zero]
  have ij : i ≠ j := by
    rintro rfl
    exact hv.ne (zero.symm.trans (anchor i))
  have kj : k ≠ j := by rintro rfl; exact lt_irrefl _ hw
  obtain ⟨u,hu⟩ := allows_shift m b hb
  obtain ⟨v,hv'⟩ := allows_shift m c hc
  obtain ⟨a,start,step,keep⟩ := keep_one s (fun p => if p = j then v else u)
  have hx := keep i b (by simpa [ij] using hu)
  have hy := keep j c (by simpa using hv')
  have hz := keep k b (by simpa [kj] using hu)
  rw [zero,zero_add] at hx
  rw [anchor, Nat.cast_add] at hy hz
  exact ⟨a,start,step,hx,hy,hz⟩

#print axioms triple_points
end Crease.Balance
