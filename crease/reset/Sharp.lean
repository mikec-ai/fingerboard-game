import Blocks

/-!
# The sharp dyadic lower bound for abstract blocks

Write T(m) = m(m+1)/2. At a budget c = T(m)-2-r, with 0 ≤ r < m,
at most 2^m-2-reserve(m,r) errors can be eliminated. The reserve for
r > 0 is 2^(r-1)+m-1. A phase staying in this budget band spends at
most its own capacity. A phase entering the previous band also obeys
L ≤ 2M+k. A longer phase leaves so little budget that we can return
to the top of the band two levels below by single-error repairs.

This argument only concerns the numerical hypotheses in Blocks.lean.
-/

namespace Crease.Blocks

open Crease.Potential (triangle twice_triangle)

private def reserve (m r : Nat) := if r = 0 then 0 else 2^(r-1) + (m-1)

private def Band (m : Nat) : Prop :=
  ∀ {L c r : Nat}, Run L 0 c → c+r+2 = triangle m → r < m → L+2+reserve m r ≤ 2^m

-- The first six bands. Both the table and its use are checked by the kernel.
private def small : Nat → Nat
  | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 5 | 5 => 6 | 6 => 8
  | 7 => 10 | 8 => 13 | 9 => 15 | 10 => 17 | 11 => 21 | 12 => 25 | _ => 29

set_option maxRecDepth 4000 in
set_option maxHeartbeats 800000 in
private theorem small_step : ∀ j k : Fin 14, 0 < k.val → j.val+k.val ≤ 13 →
    min (small j.val + 2^(k.val-1)) (2*small j.val + k.val) ≤ small (j.val+k.val) := by
  decide

variable {L M R c m k r : Nat}

private theorem small_bound (run : Run L R c) (endZero : R = 0) (budget : c ≤ 13) :
    L ≤ small c := by
  induction run with
  | empty => subst endZero; exact Nat.le_refl _
  | @next L M R k c p tail ih =>
    have h := ih endZero (by omega)
    obtain ⟨paid, capacity, covered⟩ := p
    have lim := small_step ⟨c, by omega⟩ ⟨k, by omega⟩ paid (by simp; omega)
    simp only [Nat.add_comm c k] at lim
    omega

private theorem base (lo : m ≤ 5) : Band m := by
  intro L c r run eq width
  have check : ∀ i j : Fin 6, j.val < i.val → j.val+2 ≤ triangle i.val →
      triangle i.val - (j.val+2) ≤ 13 ∧
      small (triangle i.val-(j.val+2)) + 2 + reserve i.val j.val ≤ 2^i.val := by decide
  have lem := check ⟨m, by omega⟩ ⟨r, by omega⟩ width (by simp; omega)
  simp only [show triangle m - (r+2) = c by omega] at lem
  have := small_bound run rfl lem.1
  omega

private theorem prepend (run : Run L R c) (extra : Nat) :
    Run (L+extra) R (extra+c) := by
  induction extra with
  | zero => simpa using run
  | succ d ih =>
    rw [show d+1+c = 1+(d+c) by omega]
    exact .next ⟨by decide, by simp; omega, by omega⟩ ih

private theorem power (lo : 4 ≤ m) : 3*m+2 ≤ 2^m := by
  induction lo with
  | refl => decide
  | @step n h ih =>
    have : 4 ≤ n := h
    rw [Nat.pow_succ]; omega

private theorem stay (paid : 0 < k) :
    reserve m r + 2^(k-1) ≤ reserve m (r+k) := by
  have nz : r+k ≠ 0 := by omega
  unfold reserve
  rw [if_neg nz]
  split
  · subst r; simp
  · have one := Nat.pow_le_pow_right (n := 2) (by decide) (show r-1 ≤ r+k-2 by omega)
    have two := Nat.pow_le_pow_right (n := 2) (by decide) (show k-1 ≤ r+k-2 by omega)
    rw [show r+k-1 = r+k-2+1 by omega, Nat.pow_succ]
    omega

-- A phase landing exactly at the top budget of the previous band.
private theorem boundary (lo : 4 ≤ m) (paid : 0 < k) (hit : r+k = m+2) :
    reserve (m+2) r + 2^(k-1) ≤ 2*2^m := by
  have big := power lo
  by_cases zero : r = 0
  · rw [show k = m+2 by omega, show m+2-1 = m+1 by omega, Nat.pow_succ]
    simp [reserve, zero, Nat.mul_comm]
  have a := Nat.pow_le_pow_right (n := 2) (by decide) (show r-1 ≤ m by omega)
  have b := Nat.pow_le_pow_right (n := 2) (by decide) (show k-1 ≤ m by omega)
  simp only [reserve, if_neg zero]
  by_cases edge : r = 1 ∨ k = 1
  · rcases edge with eq | eq <;> simp only [eq, Nat.reduceSub, Nat.pow_zero] <;> omega
  have a' := Nat.pow_le_pow_right (n := 2) (by decide) (show r-1 ≤ m-1 by omega)
  have b' := Nat.pow_le_pow_right (n := 2) (by decide) (show k-1 ≤ m-1 by omega)
  have aux : 2^m = 2^(m-1)*2 := by
    rw [← Nat.pow_succ, show (m-1).succ = m by omega]
  omega

private theorem prev_band (lo : 4 ≤ m) (width : r < m+2)
    (p : Phase L M k) {s : Nat} (cross : r+k = m+2+s)
    (bound : M+2+reserve (m+1) s ≤ 2*2^m) :
    L+2+reserve (m+2) r ≤ 4*2^m := by
  obtain ⟨paid, capacity, covered⟩ := p
  by_cases zero : s = 0
  · have := boundary (r:=r) lo paid (by omega)
    omega
  have a := Nat.pow_le_pow_right (n := 2) (by decide) (show r-1 ≤ m by omega)
  simp only [reserve, if_neg zero, Nat.add_sub_cancel] at bound
  have pos := Nat.two_pow_pos (s-1)
  by_cases low : k < m+2
  · have b := Nat.pow_le_pow_right (n := 2) (by decide) (show k-1 ≤ m by omega)
    unfold reserve
    split <;> omega
  have large : s ≤ 2^(s-1) := by have := Nat.lt_two_pow_self (n := s-1); omega
  have cmp := Nat.pow_le_pow_right (n := 2) (by decide) (show r-1 ≤ s-1 by omega)
  unfold reserve
  split <;> omega

private theorem jump (lo : 4 ≤ m) (two_back : Band m) (width : r < m+2)
    (p : Phase L M k) (tail : Run M 0 c) (eq : c+k+r+2 = triangle (m+2))
    (far : m+2+(m+1) ≤ r+k) : L+2+reserve (m+2) r ≤ 4*2^m := by
  let extra := r+k-(m+2+(m+1))
  rw [triangle, triangle] at eq
  have lim := two_back (r:=0) (prepend tail extra) (by unfold extra; omega) (by omega)
  have a := Nat.pow_le_pow_right (n := 2) (by decide) (show r-1 ≤ m by omega)
  have big := power lo
  have h := p.covered
  simp only [reserve, if_pos rfl, Nat.add_zero] at lim
  unfold extra at lim
  unfold reserve
  split <;> omega

private theorem forward (lo : 4 ≤ m) (two_back : Band m) (prev : Band (m+1)) :
    Band (m+2) := by
  intro L c
  induction c using Nat.strongRecOn generalizing L with
  | ind c ih =>
    intro r run eq width
    rw [Nat.pow_succ, Nat.pow_succ, show 2^m*2*2 = 4*2^m by omega]
    cases run with
    | empty =>
      rw [triangle, triangle] at eq
      omega
    | @next _ M _ k d p tail =>
      have paid := p.paid
      by_cases same : r+k < m+2
      · have limit := ih d (by omega) tail (by omega) same
        have h := stay (m:=m+2) (r:=r) paid
        have cap := p.capacity
        rw [Nat.pow_succ, Nat.pow_succ] at limit
        omega
      by_cases far : m+2+(m+1) ≤ r+k
      · exact jump lo two_back width p tail (by omega) far
      let s := r+k-(m+2)
      rw [triangle] at eq
      have prevlim := prev (r:=s) tail (by unfold s; omega) (by unfold s; omega)
      rw [Nat.pow_succ'] at prevlim
      exact prev_band lo width p (by unfold s; omega) prevlim

private theorem all_bands (m : Nat) : Band m := by
  induction m using Nat.strongRecOn with
  | ind m ih =>
    by_cases tiny : m ≤ 5
    · exact base tiny
    obtain ⟨n, rfl⟩ : ∃ n, m = n+2 := ⟨m-2, by omega⟩
    exact forward (by omega) (ih _ (by omega)) (ih _ (by omega))

theorem sharp_lower (run : Run L 0 c) (start : 2^m-1 ≤ L) :
    m*(m+1)/2 ≤ c+1 := by
  rw [← twice_triangle]
  by_cases small : m = 0
  · simp [small, triangle]
  by_cases bad : triangle m ≤ c+1
  · omega
  let extra := triangle m - (c+2)
  have bound := all_bands m (r:=0) (prepend run extra) (by unfold extra; omega) (by omega)
  omega

-- In this relaxed model a single turn can finish one remaining error.
-- Equality is attained at m=4 by 15 → 5 → 1 → 0, then prepending
-- each full dyadic band gives equality for every larger exponent.
theorem sharp_witness (lo : 4 ≤ m) : Run (2^m-1) 0 (m*(m+1)/2-1) := by
  rw [← twice_triangle, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
  induction lo with
  | refl =>
    exact .next (M := 5) (k := 5) (c := 4) ⟨by decide, by decide, by decide⟩
      (.next (M := 1) (k := 3) (c := 1) ⟨by decide, by decide, by decide⟩
        (.next (M := 0) (k := 1) (c := 0) ⟨by decide, by decide, by decide⟩ .empty))
  | @step i le ih =>
    have il : 4 ≤ i := le
    have h : 0 < triangle i := by
      cases i with
      | zero => omega
      | succ => rw [triangle]; omega
    rw [triangle, show triangle i+(i+1)-1 = i+1+(triangle i-1) by omega]
    refine .next ?_ ih
    have p := Nat.two_pow_pos i
    rw [Nat.pow_succ]
    constructor
    · omega
    · rw [Nat.add_sub_cancel]; omega
    · omega

#print axioms sharp_lower
#print axioms sharp_witness

end Crease.Blocks
