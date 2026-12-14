import Address

/-! The same address parameter selects nested cells under every cyclic shift.
The enumeration uses K children per parent. Geometric labels use base M. -/
namespace Crease.Balance
noncomputable section

/-- Recover the parent index, including when y lands exactly on a partition boundary. -/
theorem slot_parent {N K : ℕ} (hn : 0 < N) (hk : 0 < K)
    {y : ℝ} (hy : y ∈ Set.Ico (0:ℝ) 1) :
    (slot (N*K) (Nat.mul_pos hn hk) y).divNat = slot N hn y := by
  apply Fin.ext
  rw [Fin.coe_divNat, slot_val _ hy, slot_val _ hy, ← Nat.floor_div_natCast,
    Nat.cast_mul, mul_right_comm, mul_div_cancel_right₀ _ (by positivity)]

/-- The closed geometric child cell is contained in the selected parent cell. -/
theorem nested (a : Level) (d : Mask) (f : Fin a.N → Fin d.M)
    {y : ℝ} (hy : y ∈ Set.Ico (0:ℝ) 1) :
    left a y ≤ left (refineLevel a d f) y ∧
    left (refineLevel a d f) y + 1 / ((refineLevel a d f).P:ℝ) ≤
      left a y + 1 / (a.P:ℝ) := by
  have hm : 0 < d.M := lt_of_lt_of_le (by decide) d.base
  letI : NeZero d.M := ⟨hm.ne'⟩
  let j := slot (a.N*d.K) (Nat.mul_pos a.nonempty d.nonempty) y
  let i := slot a.N a.nonempty y
  let b := d.digit j.modNat + f i
  have addr : j.divNat = i := slot_parent a.nonempty d.nonempty hy
  have child : left (refineLevel a d f) y =
      (b.val + (d.M:ℝ) * (a.labels i).val) / ((a.P:ℝ) * d.M) := by
    change (((d.digit j.modNat + f j.divNat).val +
      d.M * (a.labels j.divNat).val : ℕ) : ℝ) / ((a.P*d.M : ℕ) : ℝ) = _
    rw [addr, Nat.cast_add, Nat.cast_mul, Nat.cast_mul]
  have hp : 0 < (a.P:ℝ) := Nat.cast_pos.mpr a.positive
  have hm' : 0 < (d.M:ℝ) := by positivity
  have hb : (b.val:ℝ) + 1 ≤ d.M := by exact_mod_cast b.isLt
  rw [child]
  change (↑(a.labels i).val:ℝ) / a.P ≤ _ ∧
    _ + 1 / ((a.P*d.M:ℕ):ℝ) ≤ (↑(a.labels i).val:ℝ) / a.P + 1 / a.P
  rw [Nat.cast_mul, ← add_div, ← add_div, mul_comm (a.P:ℝ)]
  simp only [← div_div, div_le_div_iff_of_pos_right hp, le_div_iff₀ hm', div_le_iff₀ hm']
  constructor <;> linarith [Nat.cast_nonneg (α := ℝ) b.val]

#print axioms nested
end
end Crease.Balance
