import Blank
import Strip
import PriceHard

/-!
The leading constant in the strict reset model is one.
For every requested relative error 1/d, the upper bound holds for every
target. The lower bound holds even outside a set of fraction < 2/n.
All inequalities are integral. Logarithms are rounded down, base two.
-/
namespace Crease.Credits
open Crease.Reset

/-- Sufficient and deliberately conservative. Do not evaluate it. -/
def sufficient (d : Nat) : Nat := 2^(2^threshold (7*d) (Limits.size (7*d)))

/-- A single model on both sides. Certified means no exterior writes,
    a real crossing on every paid turn, and no old tip at the hinge.
    Complete includes the blank input and every other incoming memory. -/
theorem sharp (d : Nat) (hd : 2 ≤ d) :
    ∀ n : Nat, sufficient d ≤ n →
      (∀ target : Int → Bool, ∃ p : Program, Certified n p ∧ Complete n p target ∧
        d*n.log2*cost p ≤ (d+1)*n) ∧
      (∃ target : Int → Bool, ∀ p : Program, Certified n p → Complete n p target →
        (d-1)*n ≤ d*n.log2*cost p) ∧
      (∀ ws : List (List Bool), ws.Nodup →
        (∀ w ∈ ws, w.length = n ∧ ∃ p : Program, Certified n p ∧
          Complete n p (Lower.decode w) ∧ d*n.log2*cost p ≤ (d-1)*n) →
        ws.length*n < 2*2^n) := by
  have he : 2 ≤ 7*d := by omega
  obtain ⟨hj,lb,ld,hp,_⟩ := Limits.explicit (7*d) he
  let J := Limits.size (7*d)
  intro n hn
  change 2^(2^threshold (7*d) J) ≤ n at hn
  have bits : 4*d ≤ n.log2 := by
    have pos : n ≠ 0 := Nat.ne_of_gt (Nat.lt_of_lt_of_le (Nat.two_pow_pos _) hn)
    have h := (Nat.le_log2 pos).mpr hn
    have h' : threshold (7*d) J < 2^threshold (7*d) J := Nat.lt_two_pow_self
    unfold threshold at *
    omega
  refine ⟨?_,Lower.hard_ratio hd bits,fun _ => Lower.almost_ratio hd bits⟩
  intro target
  obtain ⟨p,ok,done,fee⟩ := upper he hj lb ld hp hn target
  refine ⟨p,ok,done,?_⟩
  rw [Nat.mul_assoc 7 d, Nat.mul_assoc 7,
      show 7*d+7 = 7*(d+1) by omega, Nat.mul_assoc 7] at fee
  omega

/-- Same inequalities for the usual start from an unmarked strip. -/
theorem sharp_blank (d : Nat) (hd : 2 ≤ d) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n →
      (∀ g : Int → Bool, ∃ p : Program, Certified n p ∧
        (∀ z : Int, 1 ≤ z → z ≤ (n:Int) → play p blank z = some (g z)) ∧
        d*n.log2*cost p ≤ (d+1)*n) ∧
      (∃ g : Int → Bool, ∀ p : Program, Certified n p →
        (∀ z : Int, 1 ≤ z → z ≤ (n:Int) → play p blank z = some (g z)) →
        (d-1)*n ≤ d*n.log2*cost p) := by
  refine ⟨sufficient d,?_⟩
  intro n hn
  obtain ⟨up,⟨g,lo⟩,_⟩ := sharp d hd n hn
  constructor
  · intro target
    obtain ⟨p,ok,done,fee⟩ := up target
    exact ⟨p,ok,complete_iff_blank.mp done,fee⟩
  · exact ⟨g,fun p ok done => lo p ok (complete_iff_blank.mpr done)⟩

#print axioms sharp
#print axioms sharp_blank
end Crease.Credits
