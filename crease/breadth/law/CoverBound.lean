import CoverList
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
Convert exact counts into a list length with the natural-log factor.
The same statement controls every additive loss, including Hamming
distance and output weight, without probability or independence axioms.
-/
namespace Crease.Entropy.Breadth.Cover
open Fintype Real
open scoped Classical
noncomputable section

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

theorem words_pos (x : I → A) : 0 < card (Words x) :=
  card_pos_iff.mpr ⟨⟨x, fun _ => rfl⟩⟩

theorem hits_pos (x : I → A) (y : I → B) : 0 < hits x y := by
  rw [← matches_regular x y ⟨x,fun _ => rfl⟩]
  exact card_pos_iff.mpr ⟨⟨⟨y,fun _ => rfl⟩,fun _ => rfl⟩⟩

theorem hits_le (x : I → A) (y : I → B) : hits x y ≤ card (Words y) := by
  rw [← matches_regular x y ⟨x,fun _ => rfl⟩]
  exact card_subtype_le _

def chance (x : I → A) (y : I → B) := (hits x y : ℝ) / card (Words y)

theorem chance_pos (x : I → A) (y : I → B) : 0 < chance x y :=
  div_pos (Nat.cast_pos.mpr (hits_pos x y)) (Nat.cast_pos.mpr (words_pos y))

/-- The list length needed for a union bound over all k-bit block strings. -/
def lengthBound (x : I → A) (y : I → B) (k : ℕ) :=
  ⌈(1 + (card I : ℝ) * k * log 2) / chance x y⌉₊

private theorem sufficient {m v h r : ℕ} {s : ℝ} (hv : 0 < v) (hh : h ≤ v)
    (hm : (m : ℝ) ≤ exp s) (hr : 1 + s ≤ (r : ℝ) * ((h : ℝ) / v)) :
    m * (v - h)^r < v^r := by
  have hp : (0 : ℝ) < v := Nat.cast_pos.mpr hv
  have step : ((v - h : ℕ) : ℝ) ≤ exp (-(h : ℝ) / v) * v := by
    rw [Nat.cast_sub hh]
    apply le_trans _ (mul_le_mul_of_nonneg_right (add_one_le_exp _) hp.le)
    rw [add_mul,div_mul_cancel₀ _ hp.ne',one_mul]
    linarith
  have comp := mul_le_mul hm (pow_le_pow_left₀ (by positivity) step r)
    (by positivity) (exp_pos _).le
  rw [mul_pow,← mul_assoc,← exp_nat_mul,← exp_add] at comp
  have e : exp (s + (r : ℝ) * (-(h : ℝ) / v)) < 1 := by
    rw [exp_lt_one_iff, neg_div]
    linarith
  have final := comp.trans_lt (mul_lt_of_lt_one_left (pow_pos hp r) e)
  exact_mod_cast final

/-- Page 6, finite type-covering lemma including the ceiling. -/
theorem cover_binary_blocks (x : I → A) (y : I → B) (k : ℕ) (hk : card A ≤ 2^k) :
    ∃ l : Fin (lengthBound x y k) → Words y, ∀ u : Words x, ∃ j, hit x y u (l j) := by
  apply type_cover
  apply sufficient (s := (card I : ℝ) * k * log 2) (words_pos y) (hits_le x y)
  · have h : card (Words x) ≤ (2^k)^(card I) := by
      apply (card_subtype_le _).trans
      rw [card_fun]
      exact Nat.pow_le_pow_left hk _
    rw [mul_assoc,exp_nat_mul,exp_nat_mul,exp_log (by norm_num : (0:ℝ) < 2)]
    exact_mod_cast h
  · exact (div_le_iff₀ (chance_pos x y)).mp (Nat.le_ceil _)

omit [Fintype A] [Fintype B] in
/-- Every additive cost is preserved at a hit. Instantiate with a cost
depending on the output alone for the exact resource constraint. -/
theorem hit_additive {x : I → A} {y : I → B} {u : Words x} {v : Words y}
    (h : hit x y u v) (cost : A → B → ℝ) :
    ∑ i, cost (u.val i) (v.val i) = ∑ i, cost (x i) (y i) := by
  let w : Words (joint x y) := ⟨joint u.val v.val,h⟩
  let e := reorder (joint x y) w
  have point (i : I) : (x (e i),y (e i)) = (u.val i,v.val i) :=
    reorder_spec (joint x y) w i
  rw [← Equiv.sum_comp e (fun i => cost (x i) (y i))]
  apply Finset.sum_congr rfl
  intro i _
  exact (congrArg (Function.uncurry cost) (point i)).symm

end
end Crease.Entropy.Breadth.Cover
