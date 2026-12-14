import Std

/-!
# A triangular cost lower bound for reset phases

Only the two local inequalities in `Phase` are assumed. Connecting those
inequalities to a particular geometry is a separate proof obligation.

Multiply the desired weights by 2^K. On each band [2^s, 2^(s+1))
with s ≤ K, the scaled weight is (s+1) * 2^(K-s). Beyond that, keep
the last weight constant. K can be chosen after seeing the whole run.
No rounding, logarithm or bound on intermediate mark counts is needed.
-/

namespace Crease.Potential

def weight : Nat → Nat → Nat
  | 0, _ => 1
  | K+1, i => if i < 2^(K+1) then 2 * weight K i else K+2

-- Prefix sum on [0,n). Only differences are used, so index 0 cancels.
def total (K : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => total K n + weight K n

private theorem add_one (K n : Nat) : total K (n+1) = total K n + weight K n := rfl

variable {K s i j d k L M : Nat}

private theorem low (K i : Nat) : K+1 ≤ weight K i := by
  induction K with
  | zero => exact Nat.le_refl _
  | succ K ih =>
    rw [weight]
    split <;> omega

private theorem last (hi : 2^K ≤ i) : weight K i = K+1 := by
  cases K with
  | zero => rfl
  | succ K => simp [weight, Nat.not_lt_of_le hi]

theorem antitone (K : Nat) (le : i ≤ j) : weight K j ≤ weight K i := by
  induction K with
  | zero => exact Nat.le_refl _
  | succ K ih =>
    by_cases small : j < 2^(K+1)
    · rw [weight, weight, if_pos small, if_pos (show i < 2^(K+1) by omega)]
      omega
    · rw [last (Nat.le_of_not_lt small)]
      exact low _ _

-- Replacing index d by indices 2d and 2d+1 never loses weight.
theorem pair (K d : Nat) : weight K d ≤ weight K (2*d) + weight K (2*d+1) := by
  induction K with
  | zero => simp [weight]
  | succ K ih =>
    by_cases small : 2*d+1 < 2^(K+1)
    · rw [weight, weight, weight, if_pos (show d < 2^(K+1) by omega),
        if_pos (show 2*d < 2^(K+1) by omega), if_pos small]
      omega
    · have deep : 2^K ≤ d := by rw [Nat.pow_succ] at small; omega
      have first := low (K+1) (2*d)
      have second := low (K+1) (2*d+1)
      rw [weight, last deep]
      split <;> omega

theorem on_band (sk : s ≤ K) (lo : 2^s ≤ i) (hi : i < 2^(s+1)) :
    weight K i = (s+1) * 2^(K-s) := by
  induction K with
  | zero =>
    have : s = 0 := by omega
    simp [this,weight]
  | succ K ih =>
    by_cases eq : s = K+1
    · subst s
      simp [last lo]
    · have small := Nat.pow_le_pow_right (n:=2) (by decide)
        (show s+1 ≤ K+1 by omega)
      rw [weight, if_pos (show i < 2^(K+1) by omega), ih (by omega),
        show K+1-s = (K-s)+1 by omega, Nat.pow_succ, Nat.mul_left_comm]
      simp [Nat.mul_comm]

private theorem increasing (K : Nat) (le : i ≤ j) : total K i ≤ total K j := by
  induction le with
  | refl => exact Nat.le_refl _
  | step h ih => rw [total]; omega

-- Moving a fixed-length window to the right cannot increase its sum.
private theorem shift (K d : Nat) (le : i ≤ j) :
    total K (j+d) + total K i ≤ total K (i+d) + total K j := by
  induction d with
  | zero => simp [Nat.add_comm]
  | succ d ih =>
    have := antitone K (show i+d ≤ j+d by omega)
    rw [← Nat.add_assoc, ← Nat.add_assoc i, add_one, add_one K (i+d)]
    omega

-- The sum on [d,2d) is nondecreasing as d grows. One step removes
-- d and adds 2d,2d+1. This avoids interpolation inside a dyadic band.
theorem widening (K : Nat) (le : i ≤ j) :
    total K (2*i) + total K j ≤ total K (2*j) + total K i := by
  induction le with
  | refl => exact Nat.le_refl _
  | @step j _ ih =>
    have := pair K j
    rw [show 2*j.succ = 2*j+1+1 by omega, add_one K (2*j+1),
      add_one K (2*j), add_one K j]
    omega

private theorem constant_window (sk : s ≤ K) (range : d ≤ 2^s) :
    total K (2^s+d) = total K (2^s) + d*((s+1)*2^(K-s)) := by
  induction d with
  | zero => simp
  | succ d ih =>
    rw [← Nat.add_assoc, total, ih (by omega), on_band sk (by omega)
      (by rw [Nat.pow_succ]; omega), Nat.succ_mul d, Nat.add_assoc]

theorem band_sum (sk : s ≤ K) :
    total K (2*2^s) = total K (2^s) + (s+1)*2^K := by
  rw [Nat.two_mul, constant_window sk (Nat.le_refl _), Nat.mul_left_comm,
    ← Nat.pow_add, Nat.add_sub_of_le sk]

/-- A paid phase from L wrong marks to M. The two conditions have
content only for a positive net reduction d = L-M. A phase may stall
or increase the number of wrong marks. -/
structure Phase (L M k : Nat) : Prop where
  paid : 0 < k
  capacity : L-M ≤ 2^(k-1)
  covered : L-M ≤ M+1

/-- Chains of paid phases, including the empty chain. -/
inductive Run : Nat → Nat → Nat → Prop where
  | empty {L : Nat} : Run L L 0
  | next {L M R k c : Nat} (phase : Phase L M k) (tail : Run M R c) : Run L R (k+c)

-- A positive drop d discards the weight on [M+1,M+d+1).
-- Slide that window left to [d,2d), then widen to the entire
-- [2^(k-1), 2^k) band. Its weight is exactly k * 2^K.
theorem phase_drop (phase : Phase L M k) (scale : k-1 ≤ K) :
    total K (L+1) ≤ total K (M+1) + k*2^K := by
  by_cases gain : M < L
  · let d := L-M
    have slide := shift K d (i:=d) (j:=M+1) phase.covered
    rw [show M+1+d = L+1 by omega, ← Nat.two_mul] at slide
    have widen := widening K (i:=d) phase.capacity
    have bound := band_sum scale
    have := phase.paid
    rw [show k-1+1 = k by omega] at bound
    omega
  · have := increasing K (show L+1 ≤ M+1 by omega)
    omega

theorem run_drop {R c : Nat} (run : Run L R c) (scale : c ≤ K) :
    total K (L+1) ≤ total K (R+1) + c*2^K := by
  induction run with
  | empty => simp
  | next phase _ ih =>
    have := phase_drop phase (K:=K) (by omega)
    have := ih (by omega)
    rw [Nat.add_mul]
    omega

def triangle : Nat → Nat
  | 0 => 0
  | m+1 => triangle m + (m+1)

theorem twice_triangle (m : Nat) : 2*triangle m = m*(m+1) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [triangle, Nat.mul_add, ih, Nat.succ_mul m, Nat.mul_succ m (m+1)]
    omega

-- The potential at 2^m-1 is the sum of m complete bands.
theorem initial {m : Nat} (scale : m ≤ K) :
    total K (2^m) = total K 1 + triangle m * 2^K := by
  induction m with
  | zero => simp [triangle]
  | succ m ih =>
    have mk : m ≤ K := by omega
    rw [Nat.pow_succ', band_sum mk, ih mk, triangle, Nat.add_mul (triangle m), Nat.add_assoc]

-- Any larger source inherits the same lower bound. No assumption
-- that later phases stay below that source is made.
theorem at_least {m c : Nat} (start : 2^m-1 ≤ L) (run : Run L 0 c) :
    m*(m+1)/2 ≤ c := by
  let K := m+c
  have bound := run_drop run (K:=K) (by omega)
  have reach := increasing K (show 2^m ≤ L+1 by omega)
  rw [initial (show m ≤ K by omega)] at reach
  rw [show 0+1 = 1 by rfl] at bound
  have scaled : triangle m * 2^K ≤ c * 2^K := by omega
  have le := Nat.le_of_mul_le_mul_right scaled (Nat.pow_pos (by decide))
  rw [← twice_triangle]
  omega

theorem lower {m c : Nat} (run : Run (2^m-1) 0 c) : m*(m+1)/2 ≤ c :=
  at_least (Nat.le_refl _) run

-- Non-dyadic sources keep the fractional contribution of every
-- additional index in the last band. Multiply by 2^m to avoid rounding.
theorem partial_band {m c r : Nat} (inside : r ≤ 2^m) (start : 2^m+r ≤ L+1)
    (run : Run L 0 c) :
    triangle m * 2^m + r*(m+1) ≤ c * 2^m := by
  let K := m+c
  have scale : m ≤ K := by omega
  have bound := run_drop run (K:=K) (by omega)
  have reach := increasing K start
  rw [constant_window scale inside, initial scale] at reach
  rw [show 0+1 = 1 by rfl] at bound
  have scaled : triangle m * 2^K + r*((m+1)*2^(K-m)) ≤ c * 2^K := by omega
  apply Nat.le_of_mul_le_mul_right _ (show 0 < 2^(K-m) from Nat.pow_pos (by decide))
  rw [Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc r, Nat.mul_assoc c, ← Nat.pow_add,
    Nat.add_sub_of_le scale]
  exact scaled

-- In the abstract model the bound is sharp. Each phase removes the
-- top complete band. This construction makes no geometric assertion.
theorem sharp (m : Nat) : Run (2^m-1) 0 (m*(m+1)/2) := by
  have witness : Run (2^m-1) 0 (triangle m) := by
    induction m with
    | zero =>
      change Run 0 0 0
      exact .empty
    | succ m ih =>
      rw [triangle, Nat.add_comm (triangle m)]
      refine .next ?_ ih
      have pos : 0 < 2^m := Nat.pow_pos (by decide)
      rw [Nat.pow_succ]
      constructor
      · omega
      · rw [Nat.add_sub_cancel]
        omega
      · omega
  rw [← twice_triangle, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
  exact witness

#print axioms antitone
#print axioms pair
#print axioms on_band
#print axioms widening
#print axioms band_sum
#print axioms phase_drop
#print axioms run_drop
#print axioms initial
#print axioms twice_triangle
#print axioms lower
#print axioms at_least
#print axioms partial_band
#print axioms sharp

end Crease.Potential
