import Region
import Fit

/-! Transfer a compact upper bound to arbitrary subsets of the real line.
The same missing target works for the closure, including at equality. -/
namespace Crease.Balance
open Set
open scoped ENNReal

theorem avoids_closure {S : Set ℝ} {ε : ℝ} (safe : avoidsAt S ε) :
    avoidsAt (closure S) ε := by
  intro b r hr
  obtain ⟨i,hi⟩ := safe b r hr
  have closed : IsClosed {u : ℝ | ε*r ≤ |u - (b + i.val*r)|} :=
    isClosed_le continuous_const (continuous_id.sub continuous_const).abs
  exact ⟨i,fun _ hx => closure_minimal (fun u hu => hi u hu) closed hx⟩

theorem gap_spaced {S : Set ℝ} (safe : avoidsAt S (1/14)) : spaced S := by
  intro x hx y hy z hz xy yz
  rcases lt_or_eq_of_le (xy.trans yz) with lt|eq
  · have h := fit_bound safe hx hy hz lt
    rcases le_total 0 (x+z-2*y) with h'|h'
    · rw [abs_of_nonneg h'] at h
      left
      linarith
    · rw [abs_of_nonpos h'] at h
      right
      linarith
  · left
    linarith

theorem globalize (d : ℝ≥0∞) (upper : ∀ S : Set ℝ, IsCompact S → spaced S → dimH S ≤ d)
    (S : Set ℝ) (safe : avoidsAt S (1/14)) : dimH S ≤ d := by
  let piece (n : ℕ) := closure S ∩ Icc (-(n:ℝ)) (n:ℝ)
  have cover : S ⊆ ⋃ n, piece n := by
    intro x hx
    obtain ⟨n,hn⟩ := exists_nat_gt |x|
    exact mem_iUnion.mpr ⟨n,subset_closure hx,abs_le.mp hn.le⟩
  have spaced_closure := gap_spaced (avoids_closure safe)
  refine (dimH_mono cover).trans ?_
  rw [dimH_iUnion]
  refine iSup_le fun n => upper (piece n) (isCompact_Icc.inter_left isClosed_closure) ?_
  intro x hx y hy z hz
  exact spaced_closure x hx.1 y hy.1 z hz.1

#print axioms globalize
end Crease.Balance
