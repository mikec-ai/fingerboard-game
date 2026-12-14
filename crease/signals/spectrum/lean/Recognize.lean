import PairCode

namespace Spectral
namespace Code

variable (C : Code)

theorem interior_allowed (x : Pair) (hx : C.inside x) : C.allowed x := by
  have hp := C.margin
  unfold inside at hx
  unfold allowed
  omega

private theorem diff_bound {B x i j : ℤ} (hx : Short B x)
    (hi : Carry i) (hj : Carry j) :
    -B ≤ 2*((i-j)*x) ∧ 2*((i-j)*x) ≤ B := by
  unfold Short at hx
  unfold Carry at hi hj
  generalize hk : i - j = k
  have : k = -3 ∨ k = -2 ∨ k = -1 ∨ k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 := by omega
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl <;> omega

/-- A short exact kernel vector must vanish. Use the Bezout relation
directly instead of a determinant or a lattice-index argument. -/
theorem narrow_zero (x y : ℤ) (hxy : C.p*x + C.r*y = 0)
    (hsmall : -C.r < x ∧ x < C.r) : x = 0 ∧ y = 0 := by
  have dv : C.r ∣ x := by
    refine ⟨(1-C.h)*x-C.h*y, ?_⟩
    linear_combination C.h * hxy - x * C.step
  have hx : x = 0 := by
    by_cases pos : 0 ≤ x
    · exact Int.eq_zero_of_dvd_of_nonneg_of_lt pos hsmall.2 dv
    · have hn : C.r ∣ -x := by
        obtain ⟨v, hv⟩ := dv
        exact ⟨-v, by rw [hv]; ring⟩
      have he : -x = 0 := Int.eq_zero_of_dvd_of_nonneg_of_lt (by omega) (by omega) hn
      omega
  have hr := C.right
  have hm := C.margin
  refine ⟨hx, Int.eq_of_mul_eq_mul_left (a := C.r) (by omega) ?_⟩
  simpa [hx] using hxy

/-- Stronger than interior/interior recognition. The competing symbols
may be anywhere in the expanded alphabet. Both records use valid carries. -/
theorem recognize (x y : Pair) (t u z a b : ℤ)
    (hx : C.inside x) (hy : C.allowed y)
    (ht : Carry t) (hu : Carry u) (ha : Carry a) (hb : Carry b)
    (ex : C.emits x t z a) (ey : C.emits y u z b) :
    a = b ∧ (t = u → x = y) := by
  let X := x.1 - y.1 + (t-u)*C.h - (a-b)*C.c
  let Y := x.2 - y.2 + (t-u)*(1-C.h) - (a-b)*(C.q+C.d)
  have eq : C.p*X + C.r*Y = 0 := by
    unfold emits raw at ex ey
    dsimp [X,Y]
    linear_combination ex - ey + (t-u) * C.step - (a-b) * C.lift
  have hm := C.margin
  have hr := C.right
  have hh := diff_bound C.sh ht hu
  have hw := diff_bound C.sw ht hu
  have hc := diff_bound C.sc ha hb
  have hd := C.sd
  unfold Short at hd
  unfold inside at hx
  unfold allowed at hy
  have small : -C.r < X ∧ X < C.r := by unfold X; omega
  obtain ⟨x0,y0⟩ := C.narrow_zero X Y eq small
  unfold Y at y0
  have ab : a = b := by
    have pos : 0 < C.q+C.d := by omega
    rcases lt_trichotomy a b with h | h | h
    · have hn := Int.mul_le_mul_of_nonneg_right (show a-b ≤ -1 by omega) pos.le
      omega
    · exact h
    · have hn := Int.mul_le_mul_of_nonneg_right (show 1 ≤ a-b by omega) pos.le
      omega
  refine ⟨ab, fun hh' => ?_⟩
  unfold X at x0
  simp only [ab, hh', sub_self, zero_mul, add_zero, sub_zero] at x0 y0
  exact Prod.ext (by omega) (by omega)

end Code
end Spectral
