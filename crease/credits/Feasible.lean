import AvgColors
import LawCell

/-!
The fixed-depth hypotheses admit actual lanes at every sufficiently large
length. These thresholds are sufficient for the finite theorem. They do
not choose a depth or prove the asymptotic cost of a sequence of batches.
-/

namespace Crease.Credits.Feasible
open Colors (num den count)

variable {N J C T j r P : Nat} {f : Nat → Option Bool}

/-- One additional bit per leaf is enough to round the logarithm upwards. -/
def bits (J j r : Nat) := ((256*J^6*(2*J)^j).log2+1)*2^r

theorem fit (hJ : 0 < J) (budget : bits J j r ≤ P) (active : N ≤ den f N J) :
    (256*J^6*(num f N J)^j)^(2^r) ≤ 2^P*((den f N J)^j)^(2^r) := by
  let B := 256*J^6*(2*J)^j
  have positive : 0 < B :=
    Nat.mul_pos (Nat.mul_pos (by decide) (Nat.pow_pos hJ))
      (Nat.pow_pos (Nat.mul_pos (by decide) hJ))
  have cost : B ≤ 2^(B.log2+1) :=
    Nat.le_of_lt ((Nat.log2_lt (Nat.ne_of_gt positive)).mp (Nat.lt_succ_self _))
  have charge : B^(2^r) ≤ 2^P := by
    apply Nat.le_trans (Nat.pow_le_pow_left cost _)
    rw [← Nat.pow_mul]
    exact Nat.pow_le_pow_right (by decide) budget
  have inc := Nat.pow_le_pow_left (Colors.num_upper hJ active) j
  rw [Nat.mul_pow] at inc
  have scale := Nat.mul_le_mul_left (256*J^6) inc
  rw [← Nat.mul_assoc] at scale
  apply Nat.le_trans (Nat.pow_le_pow_left scale _)
  rw [Nat.mul_pow]
  exact Nat.mul_le_mul_right _ charge

/-- Divide out the surviving (C-37) factor before choosing the lane size. -/
def lengthBound (C T r P : Nat) :=
  max C (C*(T*C^r*2^P*C^(2^r))/(C-37)^(2^r)+1)

theorem room (hc : 37 < C) (size : lengthBound C T r P ≤ N) :
    C ≤ N ∧ T*C^r*2^P*C^(2^r) ≤ Law.cellWidth N C*(C-37)^(2^r) := by
  have cp : 0 < C := by omega
  obtain ⟨cn,large⟩ := Nat.max_le.mp size
  have pos : 0 < (C-37)^(2^r) := Nat.pow_pos (by omega)
  have h := (Nat.div_lt_iff_lt_mul pos).mp (Nat.lt_of_succ_le large)
  have cover := (Law.cell_bounds cp cn).2.1
  refine ⟨cn,Nat.le_of_mul_le_mul_left ?_ cp⟩
  rw [← Nat.mul_assoc C (Law.cellWidth N C)]
  exact Nat.le_trans (Nat.le_of_lt h) (Nat.mul_le_mul_right _ cover)

theorem eventually (hJ : 0 < J) (hc : 37 < C) (j T r : Nat) :
    ∃ P₀, ∀ P, P₀ ≤ P → ∃ N₀, ∀ N, N₀ ≤ N → C ≤ N ∧
      ∀ f, N ≤ den f N J →
        (256*J^6*(num f N J)^j)^(2^r) ≤ 2^P*((den f N J)^j)^(2^r) ∧
        T*C^r*2^P*C^(2^r) ≤ Law.cellWidth N C*(C-37)^(2^r) := by
  refine ⟨bits J j r, fun P hp => ⟨lengthBound C T r P, fun N hn => ?_⟩⟩
  obtain ⟨cn,space⟩ := room hc hn
  exact ⟨cn, fun _ active => ⟨fit hJ hp active,space⟩⟩

/-- One explicit minority subset, with no reusable sites. -/
def half (N i : Nat) : Option Bool := if i < N/2 then some true else none

theorem dense (hJ : 3 ≤ J) (hn : 2 ≤ N) :
    N ≤ den (half N) N J ∧ count (half N) N true = N/2 ∧ count (half N) N false = 0 := by
  have numTrue : count (half N) N true = N/2 := by
    unfold count
    have split : List.range N = List.range (N/2) ++
        (List.range (N-N/2)).map (fun x => N/2+x) := by
      rw [← List.range_add, Nat.add_sub_of_le (by omega)]
    rw [split, List.filter_append, List.filter_eq_self.mpr, List.filter_eq_nil_iff.mpr]
    · simp
    · intro x h
      obtain ⟨y, _, rfl⟩ := List.mem_map.mp h
      simp [half]
    · intro x h
      simp [half, List.mem_range.mp h]
  refine ⟨?_,numTrue,?_⟩
  · rw [den,numTrue]
    exact Nat.le_trans (by omega) (Nat.mul_le_mul_right (N/2) hJ)
  · unfold count
    rw [List.filter_eq_nil_iff.mpr]
    · rfl
    · intro x _
      unfold half
      split <;> decide

#print axioms fit
#print axioms room
#print axioms eventually
#print axioms dense
end Crease.Credits.Feasible
