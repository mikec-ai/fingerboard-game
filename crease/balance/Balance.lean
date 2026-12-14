import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
Choose one action per row to bound all test coordinates at once.
The row-by-row choice works for any order, with no probability space.
All sums are unnormalized. Include both signs to obtain absolute bounds.
-/
namespace Crease.Balance
open Real Finset
noncomputable section

variable {N M : ℕ} {ι : Type} [Fintype ι]

/-- A bounded centered action has a small exponential average. For large t
the bound follows from the maximum, without a small-argument condition. -/
theorem exponential (t : ℝ) (ht : 0 ≤ t) (u : Fin M → ℝ)
    (bound : ∀ j, |u j| ≤ 2) (zero : ∑ j, u j = 0) :
    ∑ j, exp (t * u j) ≤ ∑ _j : Fin M, exp (4 * t^2) := by
  have hb (j) : |t * u j| ≤ t*2 := by
    rw [abs_mul, abs_of_nonneg ht]
    exact mul_le_mul_of_nonneg_left (bound j) ht
  by_cases small : t * 2 ≤ 1
  · calc
      _ ≤ ∑ j, (exp (4*t^2) + t*u j) := by
        refine sum_le_sum fun j _ => ?_
        have a := (abs_le.mp (Real.abs_exp_sub_one_sub_id_le ((hb j).trans small))).2
        have b : (t*u j)^2 ≤ (t*2)^2 := by
          rw [← sq_abs (t*u j)]
          exact pow_le_pow_left₀ (abs_nonneg _) (hb j) _
        nlinarith [add_one_le_exp (4*t^2)]
      _ = _ := by rw [sum_add_distrib, ← mul_sum, zero, mul_zero, add_zero]
  · refine sum_le_sum fun j _ => exp_le_exp.mpr ?_
    exact (le_abs_self _).trans ((hb j).trans (by nlinarith))

/-- The next choice controls the sum of exponential penalties even with
an arbitrary accumulated score x. A minimizer also satisfies this bound. -/
theorem next_action [NeZero M] (t : ℝ) (ht : 0 ≤ t)
    (x : ι → ℝ) (u : Fin M → ι → ℝ)
    (bound : ∀ j c, |u j c| ≤ 2) (zero : ∀ c, ∑ j, u j c = 0) :
    ∃ j, ∑ c, exp (t * (u j c + x c)) ≤
      exp (4*t^2) * ∑ c, exp (t*x c) := by
  have avg : ∑ j, ∑ c, exp (t * (u j c + x c)) ≤
      ∑ _j : Fin M, (exp (4*t^2) * ∑ c, exp (t*x c)) := by
    simp only [mul_add, exp_add, mul_sum]
    rw [sum_comm, sum_comm (s := univ (α := Fin M)) (t := univ (α := ι))
          (f := fun _ c => exp (4*t^2) * exp (t*x c))]
    refine sum_le_sum fun c _ => ?_
    rw [← sum_mul, ← sum_mul]
    exact mul_le_mul_of_nonneg_right
      (exponential t ht (fun j => u j c) (fun j => bound j c) (zero c)) (exp_pos _).le
  obtain ⟨j,_,h⟩ := exists_le_of_sum_le univ_nonempty avg
  exact ⟨j,h⟩

theorem potential [NeZero M] (t : ℝ) (ht : 0 ≤ t)
    (v : Fin N → Fin M → ι → ℝ)
    (bound : ∀ i j c, |v i j c| ≤ 2) (zero : ∀ i c, ∑ j, v i j c = 0)
    (s : Finset (Fin N)) :
    ∃ f : Fin N → Fin M, ∑ c, exp (t * ∑ i ∈ s, v i (f i) c) ≤
      Fintype.card ι * exp (s.card * (4*t^2)) := by
  induction s using Finset.induction_on with
  | empty => exact ⟨fun _ => 0, by simp⟩
  | @insert a s ha ih =>
    obtain ⟨f,hf⟩ := ih
    obtain ⟨j,hj⟩ := next_action t ht (fun c => ∑ i ∈ s, v i (f i) c) (v a)
      (bound a) (zero a)
    let g := Function.update f a j
    have step (c : ι) : ∑ i ∈ insert a s, v i (g i) c =
        v a j c + ∑ i ∈ s, v i (f i) c := by
      rw [sum_insert ha]
      simp only [g,Function.update_self]
      congr 1
      exact sum_congr rfl fun i hi => by
        rw [Function.update_of_ne (show i ≠ a from fun e => ha (e ▸ hi))]
    refine ⟨g,?_⟩
    simp only [step]
    refine hj.trans ((mul_le_mul_of_nonneg_left hf (exp_pos _).le).trans ?_)
    rw [card_insert_of_not_mem ha, Nat.cast_add_one, add_mul, one_mul, exp_add]
    exact le_of_eq (by ring)

/-- One simultaneous choice with square-root error, for any finite test set. -/
theorem select [NeZero N] [NeZero M] (many : 1 < Fintype.card ι)
    (v : Fin N → Fin M → ι → ℝ) (bound : ∀ i j c, |v i j c| ≤ 2)
    (zero : ∀ i c, ∑ j, v i j c = 0) :
    ∃ f : Fin N → Fin M, ∀ c, ∑ i, v i (f i) c ≤
      4 * Real.sqrt ((N : ℝ) * Real.log (Fintype.card ι)) := by
  let L := Real.log (Fintype.card ι)
  let R := Real.sqrt ((N:ℝ)*L)
  let t := R / (2 * (N:ℝ))
  have hn : 0 < (N:ℝ) := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne N)
  have hc : 1 < (Fintype.card ι:ℝ) := by exact_mod_cast many
  have hl : 0 < L := Real.log_pos hc
  have hp : 0 < R := Real.sqrt_pos_of_pos (mul_pos hn hl)
  have hs : R^2 = (N:ℝ)*L := Real.sq_sqrt (mul_pos hn hl).le
  have ht : 0 < t := div_pos hp (by positivity)
  obtain ⟨f,hf⟩ := potential t ht.le v bound zero univ
  rw [card_univ, Fintype.card_fin] at hf
  refine ⟨f, fun c => ?_⟩
  have cost : exp (t * ∑ i, v i (f i) c) ≤
      (Fintype.card ι:ℝ) * exp ((N:ℝ)*(4*t^2)) :=
    le_trans (single_le_sum (f := fun c => exp (t * ∑ i, v i (f i) c))
      (fun _ _ => (exp_pos _).le) (mem_univ c)) hf
  have eq : L + (N:ℝ)*(4*t^2) = t*(4*R) := by
    unfold t
    field_simp
    nlinarith
  apply le_of_mul_le_mul_left _ ht
  apply exp_le_exp.mp
  change _ ≤ exp (t * (4*R))
  rw [← eq,exp_add, show exp L = (Fintype.card ι:ℝ) from exp_log (by linarith)]
  exact cost

#print axioms next_action
#print axioms select
end
end Crease.Balance
