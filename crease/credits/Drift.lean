import Std

/-!
One-center step of the weighted selection argument in Study 018.
The tilt is a/d. Credit uses the common denominator d^(j+1).
Each draw has multiplicity in D. Nonselected draws still count in gain.
-/

namespace Crease.Credits

def pay (J j K a d i b : Nat) : Nat :=
  a^b * d^(j+1-b) * (K-i-2*J*(j-b))

def gain (a d : Nat) : Option Nat → Nat
  | none => 0
  | some x => a^x * d^(2-x)

variable {J j K a d i b w x : Nat}

/- Each pending center may receive a double hit even with only
one needed mark. Thus j+1-b ≥ 2 and no negative exponent is needed. -/
private theorem weight_step (pending : b < j) (two : x ≤ 2) :
    d^2 * (a^(b+x)*d^(j+1-(b+x))) = (a^b*d^(j+1-b))*gain a d (some x) := by
  have balance : 2 + (j+1-(b+x)) = (j+1-b) + (2-x) := by omega
  calc
    _ = (a^b*a^x)*d^(2+(j+1-(b+x))) := by
      simp only [Nat.pow_add]; ac_rfl
    _ = _ := by
      rw [balance, Nat.pow_add d (j+1-b), gain]; ac_rfl

/- The clock normally loses one. If at least one new endpoint
is obtained the number still needed drops by at least one. -/
private theorem clock_step (pending : b < j) (newhit : 0 < x)
    (hw : w = K-i-2*J*(j-b)) (pos : 0 < w) :
    w-1+2*J ≤ K-(i+1)-2*J*(j-(b+x)) := by
  have dec : j-(b+x)+1 ≤ j-b := by omega
  have drop := Nat.mul_le_mul_left (2*J) dec
  rw [Nat.mul_add, Nat.mul_one] at drop
  omega

private theorem include_draw (pending : b < j)
    (hw : w = K-i-2*J*(j-b)) (pos : 0 < w)
    (hit : Option Nat) (two : ∀ x, hit = some x → x ≤ 2) :
    (a^b*d^(j+1-b))*((w-1+2*J)*gain a d hit)
      ≤ d^2*((hit.map (fun x => pay J j K a d (i+1) (b+x))).getD 0)
          + (a^b*d^(j+1-b))*(2*J*d^2) := by
  cases hit with
  | none => simp [gain]
  | some x =>
    change _ ≤ d^2 * pay J j K a d (i+1) (b+x) + _
    unfold pay
    rw [← Nat.mul_assoc (d^2), weight_step pending (two x rfl)]
    by_cases hx : x = 0
    · subst x
      have clock : K-(i+1)-2*J*(j-b) = w-1 := by omega
      simp only [Nat.add_zero, clock, gain, Nat.pow_zero, Nat.one_mul, Nat.sub_zero]
      rw [Nat.add_mul, Nat.mul_add]
      apply Nat.le_of_eq
      ac_rfl
    · apply Nat.le_trans _ (Nat.le_add_right _ _)
      have clock := clock_step pending (Nat.pos_of_ne_zero hx) hw pos
      rw [Nat.mul_comm (w-1+2*J), ← Nat.mul_assoc]
      exact Nat.mul_le_mul_left _ clock

private theorem gain_upper (low : d ≤ a) (high : a ≤ 2*J*d)
    (hit : Option Nat) (two : ∀ x, hit = some x → x ≤ 2) :
    gain a d hit ≤ (2*J)^2*d^2 := by
  cases hit with
  | none => simp [gain]
  | some x =>
    calc
      _ ≤ a^x * a^(2-x) := Nat.mul_le_mul_left _ (Nat.pow_le_pow_left low _)
      _ = a^2 := by rw [← Nat.pow_add, Nat.add_sub_of_le (two x rfl)]
      _ ≤ (2*J*d)^2 := Nat.pow_le_pow_left high 2
      _ = _ := by rw [Nat.mul_pow]

variable {α : Type}

/- Sum the pointwise lower bound over allowed draws, adding the full
loss budget for every excluded draw. Invalid markings themselves score zero. -/
private theorem sum_step (D : List α) (valid : α → Bool) (hits : α → Option Nat)
    (low : d ≤ a) (high : a ≤ 2*J*d) (pending : b < j)
    (hw : w = K-i-2*J*(j-b)) (pos : 0 < w)
    (two : ∀ r ∈ D, ∀ x, hits r = some x → x ≤ 2) :
    (a^b*d^(j+1-b)) * ((w-1+2*J)*(D.map fun r => gain a d (hits r)).sum)
      ≤ d^2 * (D.map fun r => if valid r then
          ((hits r).map (fun x => pay J j K a d (i+1) (b+x))).getD 0 else 0).sum
        + (a^b*d^(j+1-b)) * (2*J*(D.length*d^2)
          + K*(2*J)^2*(D.filter fun r => !valid r).length*d^2) := by
  induction D with
  | nil => simp
  | cons r rs ih =>
    have here := two r List.mem_cons_self
    have rest := ih (fun y hy => two y (List.mem_cons_of_mem r hy))
    cases use : valid r with
    | true =>
      have now := include_draw (a:=a) (d:=d) pending hw pos (hits r) here
      simp only [List.map_cons, List.sum_cons, List.length_cons,
        List.filter_cons, use, Bool.not_true, Bool.false_eq_true, if_false, if_true]
      simp only [Nat.add_mul, Nat.mul_add, Nat.one_mul] at now rest ⊢
      omega
    | false =>
      have le : w-1+2*J ≤ K := by
        have mul := Nat.mul_le_mul_left (2*J) (show 1 ≤ j-b by omega)
        rw [Nat.mul_one] at mul
        omega
      have now : (a^b*d^(j+1-b))*((w-1+2*J)*gain a d (hits r))
          ≤ (a^b*d^(j+1-b))*(K*(2*J)^2*d^2) := by
        rw [Nat.mul_assoc K]
        exact Nat.mul_le_mul_left _ (Nat.mul_le_mul le (gain_upper low high _ here))
      simp only [List.map_cons, List.sum_cons, List.length_cons,
        List.filter_cons, use, Bool.not_false, Bool.false_eq_true, if_false, if_true]
      simp only [Nat.add_mul, Nat.mul_add, Nat.one_mul, Nat.mul_one, Nat.zero_add] at now rest ⊢
      omega

private theorem finance {N G B : Nat}
    (hJ : 0 < J) (pos : 0 < w)
    (good : (J+1)*N ≤ J*G) (budget : B ≤ N) :
    w*N + (2*J*N + B) ≤ (w-1+2*J)*G := by
  have nle : N ≤ G := by
    apply Nat.le_of_mul_le_mul_left _ hJ
    exact Nat.le_trans (Nat.mul_le_mul_right _ (Nat.le_succ J)) good
  have reserve := Nat.mul_le_mul_left (w-1) nle
  have balance : w*N = (w-1)*N+N := by
    rw [← Nat.succ_mul, show (w-1).succ = w by omega]
  rw [Nat.add_mul, Nat.one_mul] at good
  rw [Nat.add_mul, Nat.mul_assoc 2 J, Nat.mul_assoc 2 J]
  omega

/-- A pending eligible center preserves its total credit in expectation
after zeroing forbidden draws. The list may contain repeated entries.
Credit after a double endpoint uses both factors of a/d, including on
the jump from j−1 to j+1. -/
theorem drift (D : List α) (valid : α → Bool) (hits : α → Option Nat)
    {J j K a d i b : Nat}
    (hJ : 0 < J) (hd : 0 < d) (low : d ≤ a) (high : a ≤ 2*J*d)
    (pending : b < j) (_early : i < K)
    (two : ∀ r ∈ D, ∀ x, hits r = some x → x ≤ 2)
    (good : (J+1)*D.length*d^2 ≤ J*(D.map fun r => gain a d (hits r)).sum)
    (budget : K*(2*J)^2*(D.filter fun r => !valid r).length ≤ D.length) :
    D.length * pay J j K a d i b ≤ (D.map fun r => if valid r then
      ((hits r).map (fun x => pay J j K a d (i+1) (b+x))).getD 0 else 0).sum := by
  let A := a^b*d^(j+1-b)
  let w := K-i-2*J*(j-b)
  by_cases pos : 0 < w
  · have paid := sum_step D valid hits low high pending rfl pos two
    rw [Nat.mul_assoc] at good
    have balanced := finance hJ pos good (Nat.mul_le_mul_right _ budget)
    have all := Nat.le_trans (Nat.mul_le_mul_left A balanced) paid
    rw [Nat.mul_add A] at all
    apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n:=2) hd)
    calc
      _ = A*(w*(D.length*d^2)) := by unfold pay; dsimp [A, w]; ac_rfl
      _ ≤ _ := Nat.le_of_add_le_add_right all
  · have zero : K-i-2*J*(j-b) = 0 := Nat.eq_zero_of_not_pos pos
    simp [pay, zero]

#print axioms drift

end Crease.Credits
