import Tower
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! Each fixed mask keeps the same number of children under every allowed shift.
Its growth threshold is strict because the bound uses the next grid. -/
namespace Crease.Balance
open Filter

/-- The unshifted digits are 0 and 2. -/
def fourMask : Mask where
  M := 4
  K := 2
  base := by decide
  nonempty := by decide
  digit := ⟨fun i => ⟨i.val * 2, by omega⟩, by
    intro i j h
    have he : i.val * 2 = j.val * 2 := congrArg Fin.val h
    exact Fin.ext (by omega)⟩

/-- The unshifted digits are 0 and 3. -/
def sixMask : Mask where
  M := 6
  K := 2
  base := by decide
  nonempty := by decide
  digit := ⟨fun i => ⟨i.val * 3, by omega⟩, by
    intro i j h
    have he : i.val * 3 = j.val * 3 := congrArg Fin.val h
    exact Fin.ext (by omega)⟩

section Fixed
variable (m : Mask) (a : ℕ → Level) (start : a 0 = root)
  (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f)
include start step

theorem fixed_counts (n : ℕ) : (a n).P = m.M^n ∧ (a n).N = m.K^n := by
  induction n with
  | zero => rw [start]; exact ⟨rfl, rfl⟩
  | succ n ih =>
    obtain ⟨f,hf⟩ := step n
    rw [hf, pow_succ, pow_succ]
    exact ⟨congrArg (· * m.M) ih.1, congrArg (· * m.K) ih.2⟩

/-- On the current grid, the critical power equals the occupied count. -/
theorem fixed_power (n : ℕ) :
    ((a n).P:ℝ)^(Real.log m.K / Real.log m.M) = (a n).N := by
  have hm : 1 < (m.M:ℝ) := Nat.one_lt_cast.mpr m.base
  have hp : 0 < (m.M:ℝ) := lt_trans zero_lt_one hm
  have hk : 0 < (m.K:ℝ) := Nat.cast_pos.mpr m.nonempty
  obtain ⟨hP,hN⟩ := fixed_counts m a start step n
  rw [hP, hN, Nat.cast_pow, Nat.cast_pow, ← Real.rpow_natCast_mul hp.le, mul_comm,
      Real.rpow_mul_natCast hp.le, Real.rpow_def_of_pos hp, mul_div_cancel₀ _
        (Real.log_pos hm).ne', Real.exp_log hk]

/-- Exact cutoff at depth n, including the first step from the unit root. -/
theorem fixed_growth_at (n : ℕ) (d : ℝ) :
    ((a (n+1)).P:ℝ)^d ≤ (a n).N ↔
      d * Real.log m.M ≤ (n:ℝ) * (Real.log m.K - d * Real.log m.M) := by
  have hm : 0 < (m.M : ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) m.base)
  have hk : 0 < (m.K : ℝ) := Nat.cast_pos.mpr m.nonempty
  rw [(fixed_counts m a start step (n+1)).1, (fixed_counts m a start step n).2,
    Nat.cast_pow, Nat.cast_pow, ← Real.log_le_log_iff (by positivity) (by positivity),
    Real.log_rpow (by positivity), Real.log_pow, Real.log_pow, Nat.cast_add_one]
  constructor <;> intro h <;> linarith

theorem fixed_growth {d : ℝ} (hd : d < Real.log m.K / Real.log m.M) :
    ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N := by
  have hm : 0 < Real.log m.M := Real.log_pos (Nat.one_lt_cast.mpr m.base)
  have gap := sub_pos.mpr ((lt_div_iff₀ hm).mp hd)
  obtain ⟨k,hk⟩ := exists_nat_gt (d * Real.log m.M / (Real.log m.K - d * Real.log m.M))
  refine eventually_atTop.mpr ⟨k,fun n hn => (fixed_growth_at m a start step n d).mpr ?_⟩
  exact (div_le_iff₀ gap).mp (hk.le.trans (Nat.cast_le.mpr hn))

/-- Every nonsingleton fixed mask misses the endpoint growth bound at every depth. -/
theorem fixed_endpoint (hk : 1 < m.K) (n : ℕ) :
    ¬ ((a (n+1)).P:ℝ)^(Real.log m.K / Real.log m.M) ≤ (a n).N := by
  have hm : 0 < Real.log m.M := Real.log_pos (Nat.one_lt_cast.mpr m.base)
  rw [fixed_growth_at m a start step, div_mul_cancel₀ _ hm.ne', sub_self, mul_zero]
  exact not_le_of_gt (Real.log_pos (Nat.one_lt_cast.mpr hk))

end Fixed

theorem four_ratio : Real.log fourMask.K / Real.log fourMask.M = 1/2 := by
  change Real.log (2:ℕ) / Real.log (4:ℕ) = 1/2
  norm_num
  have h2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [show (4:ℝ) = 2 * 2 by norm_num, Real.log_mul (by norm_num) (by norm_num)]
  apply (div_eq_iff (by positivity)).mpr
  ring

theorem six_ratio : 0 < Real.log 2 / Real.log 6 ∧ Real.log 2 / Real.log 6 < 1 := by
  have h2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have h6 : 0 < Real.log 6 := Real.log_pos (by norm_num)
  exact ⟨div_pos h2 h6, (div_lt_one h6).mpr (Real.log_lt_log (by norm_num) (by norm_num))⟩

variable (a : ℕ → Level) (start : a 0 = root)
include start

theorem four_growth (h : ∀ n, ∃ f, a (n+1) = refineLevel (a n) fourMask f)
    {d : ℝ} (hd : d < 1/2) : ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N :=
  fixed_growth fourMask a start h (four_ratio.symm ▸ hd)

theorem four_endpoint (h : ∀ n, ∃ f, a (n+1) = refineLevel (a n) fourMask f)
    (n : ℕ) : ¬ ((a (n+1)).P:ℝ)^(1/2:ℝ) ≤ (a n).N := by
  rw [← four_ratio]
  exact fixed_endpoint fourMask a start h (by decide) n

theorem six_growth (h : ∀ n, ∃ f, a (n+1) = refineLevel (a n) sixMask f)
    {d : ℝ} (hd : d < Real.log 2 / Real.log 6) :
    ∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N :=
  fixed_growth sixMask a start h (by simpa [sixMask] using hd)

#print axioms four_growth
#print axioms four_endpoint
#print axioms six_growth
end Crease.Balance
