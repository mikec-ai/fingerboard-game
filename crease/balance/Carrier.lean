import Address

/-! Closed cells in the target, including limit points on grid boundaries. -/
namespace Crease.Balance
open Filter Set
noncomputable section

def piece (a : Level) (i : Fin a.N) : Set ℝ :=
  Set.Icc ((a.labels i).val / (a.P:ℝ)) ((a.labels i).val / (a.P:ℝ) + 1 / (a.P:ℝ))

def limitSet (a : ℕ → Level) : Set ℝ := ⋂ n, ⋃ i, piece (a n) i

theorem grid_tendsto {masks : ℕ → Mask} {a : ℕ → Level}
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) :
    Tendsto (fun n => (a n).P) atTop atTop := by
  apply StrictMono.tendsto_atTop
  apply strictMono_nat_of_lt_succ
  intro n
  obtain ⟨f,h⟩ := step n
  rw [h]
  exact lt_mul_of_one_lt_right (a n).positive (masks n).base

theorem closed_limitSet (a : ℕ → Level) : IsClosed (limitSet a) :=
  isClosed_iInter fun _ => isClosed_iUnion_of_finite fun _ => isClosed_Icc

theorem unit_limitSet (a : ℕ → Level) (start : a 0 = root) :
    limitSet a ⊆ Icc (0:ℝ) 1 := by
  intro x hx
  have h := mem_iInter.mp hx 0
  rw [start] at h
  simpa [piece, root] using h

theorem compact_limitSet (a : ℕ → Level) (start : a 0 = root) :
    IsCompact (limitSet a) :=
  isCompact_Icc.of_isClosed_subset (closed_limitSet a) (unit_limitSet a start)
end
end Crease.Balance
