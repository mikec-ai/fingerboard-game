import FastBad

/-!
# A discrete periodic lower bound

Read the error bounds backwards. Short phases (at most h paid turns)
contribute additively at most 2^h per turn. A longer phase contributes a
factor of at most 2^(s*r), where the whole budget is below 2^s.
Interleaving the phases arbitrarily cannot exceed multiplying all the
additive allowances by all the factors. This avoids real logarithms and
even a monotone-progress hypothesis.
-/
namespace Crease.Universal.Window
open Reset Transfer

variable {goal : Goal} {r n h s : Nat} {ps : Program} {u : Memory}

theorem allowance (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (budget : cost ps + 1 ≤ 2^s) (done : errors n (total goal) (play ps u) = 0) (h : Nat) :
    ∃ g : Nat, g*h ≤ cost ps ∧
      errors n (total goal) u + 1 ≤ (cost ps+1)*2^(h+s*r*g) := by
  induction ps generalizing u with
  | nil =>
    simp only [play] at done
    refine ⟨0,by simp [cost],?_⟩
    simpa only [done,cost,Nat.zero_add,Nat.one_mul] using
      (show 1 ≤ 2^(h+s*r*0) from Nat.pow_pos (by decide))
  | cons ts ps ih =>
    rw [cost] at budget ⊢
    rw [play] at done
    obtain ⟨g,spent,prev⟩ := ih (by omega) done
    obtain ⟨factor,cap⟩ := phase_bounds rep hr n ts u
    by_cases short : ts.length ≤ h
    · refine ⟨g,by omega,?_⟩
      rw [Nat.add_assoc,Nat.add_mul ts.length]
      by_cases empty : ts.length = 0
      · rw [empty,Nat.pow_zero] at cap; omega
      have allowance := Nat.le_mul_of_pos_left (2^(h+s*r*g)) (show 0<ts.length by omega)
      have := Nat.pow_le_pow_right (show 0<2 by decide)
        (show ts.length ≤ h+s*r*g by omega)
      omega
    · refine ⟨g+1,by rw [Nat.succ_mul]; omega,?_⟩
      have per : (ts.length+1)^r ≤ 2^(s*r) := by
        rw [Nat.pow_mul]
        exact Nat.pow_le_pow_left (by omega) _
      have both := Nat.le_trans factor (Nat.mul_le_mul prev per)
      rw [Nat.mul_assoc,← Nat.pow_add] at both
      rw [Nat.mul_succ,← Nat.add_assoc h]
      exact Nat.le_trans both (Nat.mul_le_mul_right _ (by omega))

private theorem initial (goal : Goal) (n : Nat) : errors n (total goal) blank = n := by
  have all : (sites n).countP (missing (total goal) blank) = (sites n).length :=
    List.countP_eq_length.mpr (fun _ _ => rfl)
  simpa [errors,sites] using all

/-- A separate small-budget floor, including empty phases.
The bound A+B−1 ≤ AB for positive integers combines phase capacities. -/
private theorem accumulated (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (done : errors n (total goal) (play ps u) = 0) :
    errors n (total goal) u + 1 ≤ 2^cost ps := by
  induction ps generalizing u with
  | nil => simp only [play] at done; simp [done,cost]
  | cons ts ps ih =>
    rw [play] at done
    have next := ih done
    have cap := (phase_bounds rep hr n ts u).2
    rw [cost,Nat.pow_add]
    have slack := Nat.le_mul_of_pos_right (2^ts.length-1) (Nat.two_pow_pos (cost ps))
    rw [Nat.sub_mul,Nat.one_mul] at slack
    have := Nat.le_mul_of_pos_left (2^cost ps) (Nat.two_pow_pos ts.length)
    omega

/-- Explicit arithmetic form. If 2^(2h) ≤ n+1 and the budget occupies
at most s bits, the number of large phases forces h² ≤ 2srC once
h ≥ 2s. This also holds for arbitrary schedules with zero-length phases. -/
theorem bits (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (budget : cost ps + 1 ≤ 2^s) (small : 2*s ≤ h) (large : 2^(2*h) ≤ n+1)
    (done : Matches n (total goal) (play ps blank)) :
    h^2 ≤ 2*s*r*cost ps := by
  obtain ⟨g,spent,bound⟩ := allowance rep hr budget (exact_score done) h
  rw [initial] at bound
  have exp := Nat.le_trans large (Nat.le_trans bound (Nat.mul_le_mul_right _ budget))
  rw [← Nat.pow_add,Nat.pow_le_pow_iff_right (by decide : 1<2)] at exp
  have a := Nat.mul_le_mul_right h (show h ≤ 2*(s*r*g) by omega)
  rw [← Nat.mul_assoc 2,← Nat.mul_assoc 2,Nat.mul_assoc (2*s*r)] at a
  rw [Nat.pow_two]
  exact Nat.le_trans a (Nat.mul_le_mul_left _ spent)

private theorem linear_pow (k : Nat) : 4*(k+6) ≤ 2^(k+5) := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [show k.succ+5 = (k+5)+1 by omega,Nat.pow_succ]
    omega

theorem square (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (large : 2^(2*h) ≤ n+1)
    (done : Matches n (total goal) (play ps blank)) :
    h^2 ≤ 4*(h.log2+1)*r*cost ps := by
  by_cases base : h<32
  · have cap := accumulated rep hr (exact_score done)
    rw [initial] at cap
    have floor := (Nat.pow_le_pow_iff_right (by decide : 1<2)).mp (Nat.le_trans large cap)
    have ratio : h ≤ 8*(h.log2+1) := by
      by_cases tiny : h<8
      · omega
      have : 3 ≤ h.log2 := (Nat.le_log2 (by omega)).mpr (by omega)
      omega
    have a := Nat.mul_le_mul_right h ratio
    have b := Nat.mul_le_mul_left (4*(h.log2+1)) floor
    have c := Nat.le_mul_of_pos_right (4*(h.log2+1)) hr
    rw [Nat.mul_assoc 8] at a
    rw [Nat.mul_assoc 4,Nat.mul_left_comm (h.log2+1) 2] at b
    rw [Nat.pow_two]
    exact Nat.le_trans (show h*h ≤ 4*(h.log2+1)*cost ps by omega) (Nat.mul_le_mul_right _ c)
  by_cases high : h^2 ≤ cost ps
  · exact Nat.le_trans high (Nat.le_mul_of_pos_left _ (Nat.mul_pos (by omega) hr))
  let s := (h.log2+1)*2
  have budget : cost ps + 1 ≤ 2^s := by
    unfold s
    rw [Nat.pow_mul]
    exact Nat.le_trans (show cost ps+1 ≤ h^2 by omega)
      (Nat.pow_le_pow_left (Nat.le_of_lt Nat.lt_log2_self) 2)
  have lo : 5 ≤ h.log2 := (Nat.le_log2 (by omega)).mpr (by omega)
  have lin := linear_pow (h.log2-5)
  rw [show h.log2-5+5=h.log2 by omega] at lin
  have := Nat.log2_self_le (n:=h) (by omega)
  have a := bits rep hr budget (show 2*s ≤ h by unfold s; omega) large done
  rw [show 2*s=4*(h.log2+1) by unfold s; omega] at a
  exact a

/-- The order of the orbit under steps of two modulo a nonempty word. -/
def classes (p : Nat) := if p%2=0 then p/2 else p

theorem word_period (w : List Bool) :
    Periodic (2*(classes w.length:Int)) (Fast.request w) := by
  unfold classes
  split
  · rw [show 2*((w.length/2:Nat):Int) = (w.length:Int) by omega]
    exact Fast.periodic w
  · intro i z
    rw [Int.mul_comm 2 (w.length:Int),Int.mul_assoc]
    exact Fast.periodic w i (2*z)

/-- Cost floor for every finite nonempty motif at every length.
Legality and old-tip restrictions are unnecessary. -/
theorem lower {w : List Bool} (pos : 0<w.length)
    (large : 2^(2*h) ≤ n+1)
    (done : ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → play ps blank i = some (Fast.request w i)) :
    h^2 ≤ 4*(h.log2+1)*classes w.length*cost ps := by
  refine square (word_period w) (by unfold classes; split <;> omega) large ?_
  intro i lo hi v req
  rw [done i lo hi]
  exact req

#print axioms allowance
#print axioms bits
#print axioms square
#print axioms word_period
#print axioms lower

end Crease.Universal.Window
