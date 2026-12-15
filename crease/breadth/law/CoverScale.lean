import CoverUnion

/-! Uniformly absorb the logarithmic list overhead, the polynomial
number of input compositions and the integer rounding of rates. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real Filter Topology
noncomputable section

private theorem small {d : ℝ} (a b : ℝ) (hd : 0 < d) :
    ∀ᶠ M : ℕ in atTop, a * log (M+1 : ℝ) + b ≤ M * d := by
  have ht := tendsto_natCast_atTop_atTop (R:=ℝ)
  have ht' : Tendsto (fun n : ℕ => (n : ℝ)+1) atTop atTop :=
    tendsto_atTop_mono (fun _ => le_add_of_nonneg_right zero_le_one) ht
  have hl : Tendsto (fun M : ℕ => log (M+1 : ℝ) / M) atTop (𝓝 0) := by
    simpa [Function.comp_def] using
      (tendsto_pow_log_div_mul_add_atTop 1 (-1) 1 one_ne_zero).comp ht'
  have hs : Tendsto (fun M : ℕ => (a * log (M+1 : ℝ) + b) / M) atTop (𝓝 0) := by
    simpa [add_div,← mul_div_assoc] using
      ((tendsto_const_nhds (x:=a)).mul hl).add ((tendsto_const_nhds (x:=b)).div_atTop ht)
  filter_upwards [hs.eventually_lt_const hd,eventually_gt_atTop 0] with M h hm
  rw [mul_comm _ d]
  exact ((div_lt_iff₀ (Nat.cast_pos.mpr hm)).mp h).le

theorem list_small (k : ℕ) {d : ℝ} (hd : 0 < d) :
    ∀ᶠ M : ℕ in atTop,
      listOverhead (Fin M) (Pool.Word k) (Pool.Word k) k ≤ M * d := by
  let A : ℝ := card (Pool.Word k)
  let B := 3 + A + A + A*A
  let T := 2 + k * log 2
  have hl := Pool.log_two_pos
  have ht : 0 < T := by unfold T; positivity
  filter_upwards [small (B+1) (B + log T) hd] with M h
  apply le_trans _ h
  have hlog : log (2 + (M:ℝ)*k*log 2) ≤ log T + log (M+1 : ℝ) := by
    rw [← log_mul ht.ne' (by positivity)]
    apply log_le_log (by positivity)
    unfold T
    linarith [Nat.cast_nonneg (α:=ℝ) M,mul_nonneg (Nat.cast_nonneg k) hl.le]
  unfold listOverhead
  rw [card_fin]
  change B * (1 + log (M + 1 : ℝ)) + _ ≤ _
  linarith

theorem combine_small (q : ℕ) {r s : ℝ} (hr : 0 < r) (hs : r < s) :
    ∀ᶠ M : ℕ in atTop, (M+1)^q * 2^⌈M*r⌉₊ ≤ (2 : ℕ)^⌈M*s⌉₊ := by
  have hl := Pool.log_two_pos
  filter_upwards [small q (log 2) (mul_pos (sub_pos.mpr hs) hl)] with M h
  have budget : (⌈M*r⌉₊ : ℝ) ≤ M*r+1 := (Nat.ceil_lt_add_one (by positivity)).le
  have total := Nat.le_ceil ((M:ℝ)*s)
  have h' : ((M : ℝ)+1)^q * (2 : ℝ)^⌈M*r⌉₊ ≤ (2 : ℝ)^⌈M*s⌉₊ := by
    apply (log_le_log_iff (by positivity) (by positivity)).mp
    rw [log_mul (by positivity) (by positivity),log_pow,log_pow,log_pow]
    linarith [mul_le_mul_of_nonneg_right budget hl.le,mul_le_mul_of_nonneg_right total hl.le]
  exact_mod_cast h'

end
end Crease.Entropy.Breadth.Cover
