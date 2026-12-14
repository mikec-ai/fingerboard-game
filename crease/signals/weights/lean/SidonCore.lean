import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Data.Fintype.Perm

/-! Deterministic sum rigidity. R s n is the remaining scaled tail after
n symbols, with R s 0 the realized point. The vector U includes the
level-dependent averaging factor. Levels here start at zero. -/

namespace SidonCore
open Finset
variable {d h : ℕ}

theorem digit_unique {C : ℝ} (hc : (h:ℝ) < C) {a b : ℤ}
    (x y : Fin h → ℝ) (hx : ∀ i, 0 ≤ x i ∧ x i ≤ 1) (hy : ∀ i, 0 ≤ y i ∧ y i ≤ 1)
    (he : C*a + ∑ i, x i = C*b + ∑ i, y i) :
    a = b ∧ (∑ i, x i) = ∑ i, y i := by
  have box (z : Fin h → ℝ) (hz : ∀ i, 0 ≤ z i ∧ z i ≤ 1) :
      0 ≤ ∑ i, z i ∧ (∑ i, z i) ≤ (h:ℝ) := by
    refine ⟨sum_nonneg (fun i _ => (hz i).1), ?_⟩
    simpa using (sum_le_sum (s := univ) (fun i _ => (hz i).2))
  have hpos : (0:ℝ) < C := lt_of_le_of_lt (Nat.cast_nonneg h) hc
  have hab : a = b := by
    rcases lt_trichotomy a b with hlt | heq | hgt
    · have hle : (a:ℝ)+1 ≤ b := by exact_mod_cast Int.add_one_le_of_lt hlt
      linarith [box x hx, box y hy, mul_le_mul_of_nonneg_left hle hpos.le]
    · exact heq
    · have hle : (b:ℝ)+1 ≤ a := by exact_mod_cast Int.add_one_le_of_lt hgt
      linarith [box x hx, box y hy, mul_le_mul_of_nonneg_left hle hpos.le]
  subst b
  exact ⟨rfl, add_left_cancel he⟩

/-- Matching each level by potentially different permutations suffices
when a symbol at a sufficiently late level encodes an arbitrary prefix. -/
theorem prefix_match {P : Type} (S : P → ℕ → Fin d → ℤ)
    (hdet : ∀ a b, (∀ i, S a i = S b i) → a = b)
    (htag : ∀ k : ℕ, ∃ n : ℕ, ∀ a b, S a n = S b n → ∀ i < k, S a i = S b i)
    (x y : Fin h → P)
    (hl : ∀ n, ∃ e : Equiv.Perm (Fin h), ∀ a, S (x a) n = S (y (e a)) n) :
    ∃ e : Equiv.Perm (Fin h), ∀ a, x a = y (e a) := by
  classical
  by_contra! hn
  have diff (e : Equiv.Perm (Fin h)) : ∃ i a, S (x a) i ≠ S (y (e a)) i := by
    obtain ⟨a, ha⟩ := hn e
    by_contra! hall
    exact ha (hdet _ _ (fun i => hall i a))
  choose i a hi using diff
  obtain ⟨n, htag'⟩ := htag ((∑ e, i e)+1)
  obtain ⟨e, he⟩ := hl n
  have hle : i e ≤ ∑ e, i e := single_le_sum (fun _ _ => Nat.zero_le _) (mem_univ e)
  exact hi e (htag' _ _ (he (a e)) _ (Nat.lt_succ_of_le hle))

theorem sum_rigid {P : Type} (S : P → ℕ → Fin d → ℤ)
    (hdet : ∀ a b, (∀ i, S a i = S b i) → a = b)
    (htag : ∀ k : ℕ, ∃ n : ℕ, ∀ a b, S a n = S b n → ∀ i < k, S a i = S b i)
    (hsid : ∀ n (x y : Fin h → P),
      (∀ q, (∑ a, S (x a) n q) = ∑ a, S (y a) n q) →
      ∃ e : Equiv.Perm (Fin h), ∀ a, S (x a) n = S (y (e a)) n)
    (R : P → ℕ → Fin d → ℝ) (hr : ∀ s n q, 0 ≤ R s n q ∧ R s n q ≤ 1)
    (C : ℝ) (hc : (h:ℝ) < C) (M : ℕ → ℝ)
    (U : ℕ → ℕ → (Fin d → ℤ) → Fin d → ℝ)
    (step : ∀ s n q, M n * R s n q = C * (S s n q : ℝ) +
       (∑ i ∈ range n, U n i (S s i) q) + R s (n+1) q)
    (x y : Fin h → P)
    (he : ∀ q, (∑ a, R (x a) 0 q) = ∑ a, R (y a) 0 q) :
    ∃ e : Equiv.Perm (Fin h), ∀ a, x a = y (e a) := by
  let matched (i : ℕ) := ∃ e : Equiv.Perm (Fin h), ∀ a, S (x a) i = S (y (e a)) i
  have inv (n : ℕ) : (∀ i < n, matched i) ∧
      ∀ q, (∑ a, R (x a) n q) = ∑ a, R (y a) n q := by
    induction n with
    | zero => exact ⟨by simp, he⟩
    | succ n ih =>
      have atn (q : Fin d) : (∑ a, S (x a) n q) = (∑ a, S (y a) n q) ∧
          (∑ a, R (x a) (n+1) q) = ∑ a, R (y a) (n+1) q := by
        have tr : (∑ i ∈ range n, ∑ a, U n i (S (x a) i) q) =
            ∑ i ∈ range n, ∑ a, U n i (S (y a) i) q := by
          apply sum_congr rfl
          intro i hi
          obtain ⟨e, hem⟩ := ih.1 i (mem_range.mp hi)
          simp_rw [hem]
          exact Equiv.sum_comp e (fun a => U n i (S (y a) i) q)
        apply digit_unique hc _ _ (fun a => hr _ _ _) (fun a => hr _ _ _)
        have hh := congrArg (fun v => M n * v) (ih.2 q)
        dsimp only at hh
        simp_rw [mul_sum, step, sum_add_distrib] at hh
        rw [sum_comm (s := univ) (t := range n), tr,
          sum_comm (s := univ) (t := range n)] at hh
        rw [Int.cast_sum, Int.cast_sum, mul_sum, mul_sum]
        linarith only [hh]
      refine ⟨?_, fun q => (atn q).2⟩
      intro i hi
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with hlt | rfl
      · exact ih.1 i hlt
      · exact hsid _ _ _ (fun q => (atn q).1)
  exact prefix_match S hdet htag x y (fun n => (inv (n+1)).1 n (Nat.lt_succ_self _))

end SidonCore
#print axioms SidonCore.digit_unique
#print axioms SidonCore.prefix_match
#print axioms SidonCore.sum_rigid
