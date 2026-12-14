import Tower

/-! An address parameter y in [0,1) chooses the index floor(Ny).
The order refers to the enumeration, not to the locations on the line. -/
namespace Crease.Balance
noncomputable section

def slot (N : ℕ) (h : 0 < N) (y : ℝ) : Fin N :=
  ⟨min ⌊(N:ℝ)*y⌋₊ (N-1), by omega⟩

theorem slot_val {N : ℕ} (h : 0 < N) {y : ℝ} (hy : y ∈ Set.Ico (0:ℝ) 1) :
    (slot N h y).val = ⌊(N:ℝ)*y⌋₊ := by
  have lt : ⌊(N:ℝ)*y⌋₊ < N := by
    rw [Nat.floor_lt (mul_nonneg (Nat.cast_nonneg N) hy.1)]
    exact mul_lt_of_lt_one_right (by positivity) hy.2
  exact min_eq_left (by omega)

def left (a : Level) (y : ℝ) : ℝ :=
  ((a.labels (slot a.N a.nonempty y)).val:ℝ) / a.P

theorem Level.positive (a : Level) : 0 < a.P := a.nonempty.trans_le a.size

end
end Crease.Balance
