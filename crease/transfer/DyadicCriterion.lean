import TipContact
import FiniteGain

/-!
# Power-of-two preparation is necessary for the centers routine

An extra initial shift in the non-dyadic case puts the first tip
strictly inside the remaining grid. Repeated bisection must eventually
choose its position as the next axis. The claim concerns this template
and does not restrict other preparations.
-/
namespace Crease.Transfer
open Reset Lattice

variable {f : Frame} {x p s i : Int} {k q : Nat}

private theorem bisect_contact (pos : 0 < p) (old : f.ink i ≠ none)
    (hit : f.pos i = x+p*s) (lo : 0 < s) (hi : s < 2^k) :
    ¬ Clear f (halve x p k) := by
  induction k generalizing f x s with
  | zero => simp at hi; omega
  | succ k ih =>
    rw [Int.pow_succ] at hi
    intro ok
    obtain ⟨safe, rest⟩ := ok
    have neq : s ≠ 2^k := by
      intro eq
      apply safe i old
      rw [hit, eq]
      rfl
    let t := up (x+width p k)
    have diff := safe i old
    have miss : ¬crosses f t i := by simp [crosses, t, diff]
    have keep : (turn f t).ink i ≠ none := by simpa [turn, miss] using old
    by_cases left : s < 2^k
    · have sm : p*s < width p k := Int.mul_lt_mul_of_pos_left left pos
      have eq : (turn f t).pos i = x+width p k + p*(2^k-s) := by
        have under : x+p*s < x+width p k := by omega
        simp [turn, t, up, bend, hit, under, Int.mul_sub]
        unfold width; omega
      exact ih keep eq (by omega) (by omega) rest
    · have sm : width p k < p*s :=
        Int.mul_lt_mul_of_pos_left (show 2^k < s by omega) pos
      have eq : (turn f t).pos i = x+width p k + p*(s-2^k) := by
        have over : ¬ x+p*s < x+width p k := by omega
        simp [turn, t, up, bend, hit, over, Int.mul_sub]
        unfold width; omega
      exact ih keep eq (by omega) (by omega) rest

theorem extra_contact (x : Int) (pos : 0 < p) (lo : 0 < s) (hi : s < 2^k) :
    ¬Clear flat (pile x p s k) := by
  have n : s ≠ 0 := by omega
  have right := Int.mul_pos pos lo
  have lt : x < x+p*s := by omega
  let f := turn flat (up x)
  let t := up (x+p*s)
  have old : f.ink x ≠ none := by simp [f, turn, flat, up, crosses]; omega
  have at0 : f.pos x = x := by simp [f, turn, flat, bend, up]
  have miss : ¬crosses f t x := by simp [crosses, t, up, at0]; omega
  have keep : (turn f t).ink x ≠ none := by simpa [turn, miss] using old
  have eq : (turn f t).pos x = x+p*s+p*s := by simp [turn, t, up, bend, at0, lt]; omega
  intro safe
  simp only [pile, shift, if_neg n, List.singleton_append] at safe
  exact bisect_contact pos keep eq lo hi safe.2.2

theorem centers_clear_iff (x : Int) (pos : 0 < p) (hq : 0 < q) :
    Clear flat (centers x p q) ↔ ∃ k : Nat, q = 2^k := by
  constructor
  · intro ok
    by_cases one : q = 1
    · exact ⟨0,by simp [one]⟩
    have lo := Nat.log2_self_le (n:=q-1) (by omega)
    have hi := Nat.lt_log2_self (n:=q-1)
    have cast : (2:Int)^depth q = ((2^(q-1).log2 : Nat) : Int) := by
      rw [Int.natCast_pow]; rfl
    rw [Nat.pow_succ] at hi
    by_cases dyadic : q=2^((q-1).log2+1)
    · exact ⟨_,dyadic⟩
    rw [Nat.pow_succ] at dyadic
    have a : 0 < excess q := by rw [excess, cast]; omega
    have b : excess q < 2^depth q := by rw [excess, cast]; omega
    exact (extra_contact x pos a b ok).elim
  · rintro ⟨k,rfl⟩
    rw [dyadic_pile]; exact (dyadic_clear x k pos).1

private theorem prefix_clear (f : Frame) (xs ys : List Turn)
    (safe : Clear f (xs ++ ys)) : Clear f xs := by
  induction xs generalizing f with
  | nil => trivial
  | cons x xs ih => exact ⟨safe.1, ih _ safe.2⟩

theorem template_iff {ts : List Turn} (hq : 0 < q) (pos : 0 < p)
    (good : Sweep (x+p*q-p) 0 (x+p*q) ts) :
    Clear flat (centers x p q ++ ts) ↔
      (∃ k : Nat, q = 2^k) ∧ Increasing (x+p*q-p) 0 ts := by
  constructor
  · intro all
    obtain ⟨k,rfl⟩ := (centers_clear_iff x pos hq).mp (prefix_clear _ _ _ all)
    rw [dyadic_pile] at all
    rw [Int.natCast_pow] at good ⊢
    exact ⟨⟨k,rfl⟩,(dyadic_sweep_iff (x:=x) (k:=k) pos good).mp all⟩
  · rintro ⟨⟨k,rfl⟩,strict⟩
    rw [dyadic_pile]
    rw [Int.natCast_pow] at good strict
    exact (dyadic_sweep_iff (x:=x) (k:=k) pos good).mpr strict

#print axioms extra_contact
#print axioms centers_clear_iff
#print axioms template_iff

end Crease.Transfer
