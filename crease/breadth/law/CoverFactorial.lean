import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
An elementary uniform factorial estimate. Empty cells contribute zero,
so the resulting entropy error does not depend on a minimum cell mass.
-/
namespace Crease.Entropy.Breadth.Cover
open Real
noncomputable section

def massLog (n : ℕ) := (n : ℝ) * log n

private lemma one_step {z : ℝ} (hz : 0 < z) :
    z * (log (z+1) - log z) ≤ 1 ∧ 1 ≤ (z+1) * (log (z+1) - log z) := by
  have hp : 0 < z+1 := by linarith
  constructor
  · have h := log_le_sub_one_of_pos (div_pos hp hz)
    rw [log_div hp.ne' hz.ne'] at h
    apply (mul_le_mul_of_nonneg_left h hz.le).trans
    rw [mul_sub, mul_div_cancel₀ _ hz.ne']
    linarith
  · have h := log_le_sub_one_of_pos (div_pos hz hp)
    rw [log_div hz.ne' hp.ne'] at h
    have h' := mul_le_mul_of_nonneg_left h hp.le
    rw [mul_sub, mul_sub, mul_div_cancel₀ _ hp.ne'] at h'
    linarith

private lemma positive_bound (n : ℕ) (hn : 0 < n) :
    massLog n - n ≤ log (n.factorial : ℝ) ∧
    log (n.factorial : ℝ) ≤ massLog n - n + 1 + log n := by
  induction n, hn using Nat.le_induction with
  | base => simp [massLog]
  | succ n hn ih =>
    have hp : (0:ℝ) < n := Nat.cast_pos.mpr hn
    obtain ⟨lo,hi⟩ := one_step hp
    have hf : (0:ℝ) < n.factorial := Nat.cast_pos.mpr (Nat.factorial_pos _)
    rw [Nat.factorial_succ,Nat.cast_mul,Nat.cast_add,Nat.cast_one,log_mul (by positivity) hf.ne']
    unfold massLog at *
    push_cast
    constructor <;> linarith

/-- A uniform O(log(M+1)) bound for all 0 ≤ n ≤ M at once. -/
theorem factorial_bound {n M : ℕ} (h : n ≤ M) :
    |log (n.factorial : ℝ) - (massLog n - n)| ≤ 1 + log (M+1 : ℝ) := by
  have h₀ : 0 ≤ log (M+1 : ℝ) := log_nonneg (by simp)
  by_cases hz : n = 0
  · subst n
    simp only [Nat.factorial_zero, Nat.cast_one, log_one, massLog, Nat.cast_zero,
      zero_mul,sub_zero,abs_zero]
    linarith
  have hp : 0 < n := Nat.pos_of_ne_zero hz
  obtain ⟨lo,hi⟩ := positive_bound n hp
  have hlog : log n ≤ log (M+1 : ℝ) :=
    log_le_log (Nat.cast_pos.mpr hp) ((Nat.cast_le.mpr h).trans (by linarith))
  rw [abs_of_nonneg (sub_nonneg.mpr lo)]
  linarith

end
end Crease.Entropy.Breadth.Cover
