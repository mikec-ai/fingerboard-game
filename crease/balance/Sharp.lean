import Persistent
import SharpCells

/-! A single admissible shift history realizes all three extremal points.
The shifts used for Fourier decay can be different. -/
namespace Crease.Balance

def twoApart (m : Mask) : Prop :=
  ∃ i j : Fin m.K, gap m i j = 2

theorem twoApart.of_pair {m : Mask}
    (p : ∃ i j : Fin m.K, (m.digit i).val + 2 = (m.digit j).val) : twoApart m := by
  obtain ⟨i,j,h⟩ := p
  have := (m.digit j).isLt
  refine ⟨i,j,?_⟩
  unfold gap
  rw [show m.M - (m.digit i).val + (m.digit j).val = m.M + 2 by omega,
    Nat.add_mod_left, Nat.mod_eq_of_lt (by omega)]

theorem twoApart.base {m : Mask} (p : twoApart m) : 3 ≤ m.M := by
  obtain ⟨i,j,h⟩ := p
  unfold gap at h
  have t := Nat.mod_lt (m.M - (m.digit i).val + (m.digit j).val)
    (by have := m.base; omega : 0 < m.M)
  omega

theorem sharp_points (m : Mask) (pair : twoApart m) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) ∧
      1 / (m.M:ℝ)^2 ∈ limitSet a ∧ 1 / (m.M:ℝ) ∈ limitSet a ∧
      2 / (m.M:ℝ) ∈ limitSet a := by
  have hm := pair.base
  obtain ⟨s,g,⟨i,hi⟩,⟨j,hj⟩,⟨k,hk⟩⟩ := sharp_cells m pair
  obtain ⟨u,hu⟩ := allows_shift m 0 (by decide)
  obtain ⟨v,hv⟩ := allows_shift m 1 (by decide)
  have ij : i ≠ j := by rintro rfl; omega
  have kj : k ≠ j := by rintro rfl; omega
  obtain ⟨a,start,step,keep⟩ := keep_two s g (fun p => if p = j then v else u)
  have hx := keep i 0 (by simpa [ij] using hu)
  have hy := keep j 1 (by simpa using hv)
  have hz := keep k 0 (by simpa [kj] using hu)
  have hp : 0 < (m.M:ℝ) := by exact_mod_cast (show 0 < m.M by omega)
  rw [hi,Nat.cast_one,Nat.cast_zero,add_zero] at hx
  rw [hj,← Nat.cast_add,Nat.sub_add_cancel (by omega),pow_two,
    mul_comm,← div_div,div_self hp.ne'] at hy
  rw [hk,Nat.cast_zero,add_zero,Nat.cast_mul,Nat.cast_ofNat,pow_two,
    ← div_div,mul_div_cancel_right₀ _ hp.ne'] at hz
  exact ⟨a,start,step,hx,hy,hz⟩

#print axioms sharp_points
end Crease.Balance
