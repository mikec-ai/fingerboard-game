import MatrixBalance

/-! Deterministic recovery for a system of real linear equations.
Level indices start at zero. A translation table may include the
averaging factor in each entry. Nothing probabilistic is assumed. -/
namespace Crease.Transfer
open Finset
noncomputable section

variable {R I : Type*} [Fintype I] {A : R → I → ℝ}
variable {F : ℕ → Type*}

/-- A different late symbol may be used for each candidate path v.
There are only finitely many positions to distinguish from v. -/
theorem balance_from_tags (b : ℕ → ((i : ℕ) → F i) → ℝ)
    (tag : ∀ v, ∀ k : ℕ, ∃ n, ∀ a, b n a = b n v → ∀ i < k, a i = v i)
    (x : I → (i : ℕ) → F i)
    (good : ∀ n, Balanced A (b n ∘ x)) : Balanced A x := by
  classical
  intro r v
  have witness (p : I) : ∃ i, x p i = v i → x p = v := by
    by_cases e : x p = v
    · exact ⟨0, fun _ => e⟩
    obtain ⟨i, ne⟩ := not_forall.mp (fun h => e (funext h))
    exact ⟨i, fun ei => (ne ei).elim⟩
  choose i hi using witness
  obtain ⟨n, decode⟩ := tag v ((∑ p, i p)+1)
  have fiber : (univ.filter fun p => x p = v) =
      (univ.filter fun p => (b n ∘ x) p = b n v) := by
    refine filter_congr fun p _ => ⟨fun e => congrArg (b n) e, fun e => ?_⟩
    have le : i p ≤ ∑ q, i q := single_le_sum (fun _ _ => Nat.zero_le _) (mem_univ p)
    exact hi p (decode _ e _ (Nat.lt_succ_of_le le))
  rw [fiber]
  exact good n r (b n v)

/-- The arithmetic margin only needs to dominate the absolute row sums.
The closed boundary of the tail box is allowed. -/
theorem balance_step {C : ℝ} (margin : ∀ r, (∑ p, |A r p|) < C)
    {S : Set ℝ} (gap : UnitGap A S)
    {b z : I → ℝ} (digit : ∀ p, b p ∈ S) (box : ∀ p, |z p| ≤ 1)
    (link : ∀ r, C * rowValue A b r + rowValue A z r = 0) :
    Balanced A b ∧ ∀ r, rowValue A z r = 0 := by
  have good : Balanced A b := by
    apply gap b digit
    intro r
    have pos := lt_of_le_of_lt (sum_nonneg (fun p _ => abs_nonneg (A r p))) (margin r)
    apply lt_of_mul_lt_mul_left _ pos.le
    rw [mul_one, ← abs_of_pos pos, ← abs_mul, abs_of_pos pos,
      eq_neg_of_add_eq_zero_left (link r), abs_neg]
    refine lt_of_le_of_lt ((abs_sum_le_sum_abs _ _).trans (sum_le_sum fun p _ => ?_)) (margin r)
    rw [abs_mul]
    exact mul_le_of_le_one_right (abs_nonneg _) (box p)
  refine ⟨good, fun r => ?_⟩
  simpa only [good.zero r, mul_zero, zero_add] using link r

/-- Fresh-index translations are sums of functions of individual older
symbols. A joint function of the entire past would not suffice. -/
theorem translation_zero {n : ℕ} {b : ℕ → ((i : ℕ) → F i) → ℝ}
    (fresh : ∀ i a a', b i a = b i a' → a i = a' i)
    (U : ∀ i, F i → ℝ) (x : I → (i : ℕ) → F i)
    (past : ∀ i < n, Balanced A (b i ∘ x)) (r : R) :
    rowValue A (fun p => ∑ i ∈ range n, U i (x p i)) r = 0 := by
  simp only [rowValue, mul_sum]
  rw [sum_comm]
  apply sum_eq_zero
  intro i hi
  have bal : Balanced A (fun p => x p i) :=
    (past i (mem_range.mp hi)).factor fun _ _ e => fresh i _ _ e
  exact balanced_iff.mp bal (U i) r

/-- Closed-tail induction. It recovers every symbol and passes the
matrix equation to the next scaled tail. -/
theorem tail_induction (b : ℕ → ((i : ℕ) → F i) → ℝ)
    (fresh : ∀ i a a', b i a = b i a' → a i = a' i)
    {S : ℕ → Set ℝ} (digit : ∀ n a, b n a ∈ S n) (gap : ∀ n, UnitGap A (S n))
    {C : ℝ} (margin : ∀ r, (∑ p, |A r p|) < C)
    (M : ℕ → ℝ) (U : ℕ → ∀ i, F i → ℝ)
    (X : ℕ → ((i : ℕ) → F i) → ℝ) (box : ∀ n a, |X n a| ≤ 1)
    (step : ∀ n a, M n * X n a = C * b n a +
      (∑ i ∈ range n, U n i (a i)) + X (n+1) a)
    (x : I → (i : ℕ) → F i) (sol : ∀ r, rowValue A (X 0 ∘ x) r = 0)
    (n : ℕ) : (∀ i < n, Balanced A (b i ∘ x)) ∧ ∀ r, rowValue A (X n ∘ x) r = 0 := by
  induction n with
  | zero => exact ⟨by simp, sol⟩
  | succ n ih =>
    have link (r : R) :
        C * rowValue A (b n ∘ x) r + rowValue A (X (n+1) ∘ x) r = 0 := by
      have tr := translation_zero fresh (U n) x ih.1 r
      have recEq := congrArg (fun v => M n * v) (ih.2 r)
      simp only [rowValue, Function.comp_apply, mul_sum, mul_zero] at recEq
      simp_rw [mul_left_comm (M n), step, mul_add, sum_add_distrib,
        mul_left_comm _ C] at recEq
      unfold rowValue at tr
      rw [tr, add_zero, ← mul_sum] at recEq
      exact recEq
    obtain ⟨bal, next⟩ := balance_step (b := b n ∘ x) (z := X (n+1) ∘ x)
      margin (gap n) (fun p => digit n (x p)) (fun p => box _ (x p)) link
    refine ⟨?_, next⟩
    intro i hi
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt | rfl
    · exact ih.1 _ lt
    · exact bal

/-- Exact avoidance on the whole image, with no uniqueness of addresses
or almost-everywhere qualification. -/
theorem tagged_recovery (b : ℕ → ((i : ℕ) → F i) → ℝ)
    (fresh : ∀ i a a', b i a = b i a' → a i = a' i)
    (tag : ∀ v, ∀ k : ℕ, ∃ n, ∀ a, b n a = b n v → ∀ i < k, a i = v i)
    {S : ℕ → Set ℝ} (digit : ∀ n a, b n a ∈ S n) (gap : ∀ n, UnitGap A (S n))
    {C : ℝ} (margin : ∀ r, (∑ p, |A r p|) < C)
    (M : ℕ → ℝ) (U : ℕ → ∀ i, F i → ℝ)
    (X : ℕ → ((i : ℕ) → F i) → ℝ) (box : ∀ n a, |X n a| ≤ 1)
    (step : ∀ n a, M n * X n a = C * b n a +
      (∑ i ∈ range n, U n i (a i)) + X (n+1) a) :
    OnlyBalanced A (Set.range (X 0)) := by
  intro y mem sol
  choose x hx using mem
  have eq : y = X 0 ∘ x := (funext hx).symm
  rw [eq] at sol ⊢
  have inv := tail_induction b fresh digit gap margin M U X box step x sol
  exact (balance_from_tags b tag x fun n => (inv (n+1)).1 n n.lt_succ_self).map (X 0)

#print axioms tagged_recovery
end
end Crease.Transfer
