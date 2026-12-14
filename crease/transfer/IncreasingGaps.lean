import Std

/-!
# Filling equal-length sections with globally increasing integer gaps

A section split into k gaps starts at floor(U/k)−(k−1), steps by
two, and adds one to its last U mod k values. Use sections of sizes
Q,Q−1,…,2. The bound U≥2Q³ suffices to separate consecutive sections.
All gap values in this module are in units of the motif length.
-/
namespace Crease.Transfer

def jump (U k i : Nat) := U/k-(k-1)+2*i + (if k-U%k ≤ i then 1 else 0)
def splitGaps (U k : Nat) := (List.range k).map (jump U k)

def gaps (U : Nat) : Nat → List Nat
  | 0 => []
  | k+1 => if k = 0 then [] else splitGaps U (k+1) ++ gaps U k

variable {U k Q : Nat}

theorem sum_append (xs ys : List Nat) : (xs++ys).sum = xs.sum + ys.sum := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.add_assoc]

private theorem prefix_sum (U k n : Nat) :
    ((List.range n).map (jump U k)).sum =
    n*(U/k-(k-1)) + n*(n-1) + (n-(k-U%k)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have eq : n*(n-1)+n = n*n := by
      cases n with
      | zero => rfl
      | succ m => rw [Nat.add_sub_cancel]; rw [Nat.mul_succ (m+1) m]
    rw [List.range_succ, List.map_append, sum_append, ih]
    simp only [List.map_singleton, List.sum_cons, List.sum_nil, Nat.add_zero, jump,
      Nat.add_sub_cancel, Nat.succ_mul]
    split <;> omega

theorem section_sum (positive : 0 < k) (large : k ≤ U/k) :
    (splitGaps U k).sum = U := by
  rw [splitGaps, prefix_sum]
  have d := Nat.div_add_mod U k
  have m := Nat.mod_lt U positive
  have h := Nat.mul_le_mul_left k (show k-1 ≤ U/k by omega)
  rw [Nat.mul_sub k (U/k)]
  omega

theorem section_strict (U k : Nat) : (splitGaps U k).Pairwise (· < ·) := by
  rw [splitGaps, List.pairwise_map]
  apply List.Pairwise.imp _ List.pairwise_lt_range
  intro i j le
  unfold jump; split <;> split <;> omega

private theorem section_bounds {v : Nat} (large : k ≤ U/k) (mem : v ∈ splitGaps U k) :
    U/k-(k-1) ≤ v ∧ v ≤ U/k+k := by
  obtain ⟨i,hi,rfl⟩ := List.mem_map.mp mem
  have := List.mem_range.mp hi
  unfold jump; split <;> omega

private theorem ample (positive : 0 < k) (size : 2*k^3 ≤ U) :
    2*(k*k) ≤ U/k ∧ k ≤ U/k := by
  have h : 2*(k*k) ≤ U/k := by
    apply (Nat.le_div_iff_mul_le positive).mpr
    simpa only [Nat.pow_succ, Nat.pow_zero, Nat.one_mul, Nat.mul_assoc] using size
  have := Nat.le_mul_of_pos_right k positive
  omega

/-- The smallest gap in the next section exceeds the largest in this one. -/
theorem section_separation (pos : 1 < k) (size : 2*k^3 ≤ U) :
    U/k+k < U/(k-1)-((k-1)-1) := by
  have room := (ample (by omega) size).1
  have enough : U/k+2*k ≤ U/(k-1) := by
    apply (Nat.le_div_iff_mul_le (by omega : 0 < k-1)).mpr
    rw [Nat.mul_sub, Nat.mul_one, Nat.add_mul, Nat.mul_assoc]
    have := Nat.div_mul_le_self U k
    omega
  omega

private theorem shrink (size : 2*(k+1)^3 ≤ U) : 2*k^3 ≤ U :=
  Nat.le_trans (Nat.mul_le_mul_left 2 (Nat.pow_le_pow_left (Nat.le_succ k) 3)) size

private theorem strict_min (size : 2*Q^3 ≤ U) :
    (gaps U Q).Pairwise (· < ·) ∧
    ∀ v ∈ gaps U Q, U/Q-(Q-1) ≤ v ∧ 0 < v := by
  induction Q with
  | zero => simp [gaps]
  | succ k ih =>
    by_cases z : k=0
    · simp [gaps, z]
    have split : gaps U (k+1) = splitGaps U (k+1) ++ gaps U k := by simp [gaps, z]
    obtain ⟨strict,prev⟩ := ih (shrink size)
    have sep := section_separation (by omega) size
    rw [Nat.add_sub_cancel] at sep
    have large := (ample (by omega) size).2
    rw [split]
    constructor
    · apply List.pairwise_append.mpr
      refine ⟨section_strict _ _,strict,?_⟩
      intro u hu v hv
      have := (section_bounds large hu).2
      have := (prev v hv).1
      omega
    · intro v hv
      rcases List.mem_append.mp hv with m|m
      · have := section_bounds large m
        omega
      · have := prev v m
        omega

theorem gaps_strict (size : 2*Q^3 ≤ U) :
    (gaps U Q).Pairwise (· < ·) ∧ ∀ v ∈ gaps U Q, 0 < v := by
  obtain ⟨strict,h⟩ := strict_min size
  exact ⟨strict, fun v m => (h v m).2⟩

theorem gaps_sum (size : 2*Q^3 ≤ U) : (gaps U Q).sum = U*(Q-1) := by
  induction Q with
  | zero => simp [gaps]
  | succ k ih =>
    by_cases z : k=0
    · simp [gaps,z]
    rw [gaps, if_neg z, sum_append, ih (shrink size),
        section_sum (by omega) (ample (by omega) size).2, Nat.add_sub_cancel]
    rw [Nat.mul_sub, Nat.mul_one]
    have := Nat.le_mul_of_pos_right U (show 0 < k by omega)
    omega

theorem gaps_count (pos : 0 < Q) (U : Nat) :
    2*((gaps U Q).length+1) = Q*(Q+1) := by
  induction Q with
  | zero => omega
  | succ k ih =>
    by_cases z : k=0
    · simp [gaps,z]
    have h := ih (by omega)
    rw [gaps, if_neg z, List.length_append, splitGaps, List.length_map, List.length_range,
      Nat.succ_mul k (k+1+1), Nat.mul_succ k (k+1)]
    omega

#print axioms section_sum
#print axioms section_separation
#print axioms gaps_strict
#print axioms gaps_sum
#print axioms gaps_count

end Crease.Transfer
