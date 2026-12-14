import Plain
import Powers
import MaskLift
import Growth
import Fixed

/-! Convert an ordinary line of unit cells into a circular mask.
Pass to words before paying for the closing gap, so even one
large gap changes the logarithmic growth rate arbitrarily little. -/
namespace Crease.Balance

theorem pad {K M : ℕ} (hK : 1 < K) (hm : 2 ≤ M) (f : Fin K ↪ ℕ)
    (bound : ∀ i, f i < M) (h : plain f) (s : ℝ) (hs : s < Real.log K / Real.log M) :
    ∃ m : Mask, 1 < m.K ∧ rating m 7 ∧ s < exponent m := by
  have line := (plain_iff f (M-1) (fun i => by have := bound i; omega)).mp h
  let grid (n : ℕ) := M^n - 1 + bridgeWidth (M^n - 1)
  have base (n : ℕ) : 1 < grid n := by
    unfold grid
    have := (bridge_space (M^n - 1)).1
    omega
  have upper (n : ℕ) : (grid n:ℝ) ≤ 3*(M:ℝ)^n := by
    have pos := pow_pos (by omega : 0 < M) n
    have size : grid n ≤ 3*M^n := by unfold grid bridgeWidth; omega
    exact_mod_cast size
  obtain ⟨n,hn,good⟩ := power_growth K M hK (Nat.one_lt_cast.mpr hm) grid base upper s hs
  obtain ⟨g,hg⟩ := line_power hm line n
  have many := one_lt_pow₀ hK hn.ne'
  obtain ⟨m,k,b,safe⟩ := wrap many g hg
  exact ⟨m, k.symm ▸ many, safe, by unfold exponent; rw [k,b]; exact good⟩

#print axioms pad
end Crease.Balance
