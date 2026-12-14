import Tile20
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity.Basic
import Mathlib.Tactic.Ring

/-!
Finite source coding via variable-length dictionaries. The entries may
overlap or begin with shorter entries. The estimated cost of a word charges
all missed starts, including those bypassed by taking a long dictionary
entry. This makes the expected cost easy to bound without assuming any
independence or stationarity of the parsing decisions.
-/

noncomputable section

namespace Crease.Entropy.Tile
open Filter Finset Real
open scoped BigOperators Topology

theorem gibbs_prob {ι : Type*} [Fintype ι] (p q : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (sum_p : ∑ i, p i = 1) (hq : ∀ i, 0 ≤ q i)
    (support : ∀ i, 0 < p i → 0 < q i) (sum_q : ∑ i, q i ≤ 1) :
    ∑ i, -p i * log (p i) ≤ ∑ i, -p i * log (q i) := by
  have pt (i : ι) : -p i * log (p i) ≤ -p i * log (q i) + (q i - p i) := by
    rcases (hp i).eq_or_lt with h | h
    · simpa [← h] using hq i
    have u := support i h
    have t := mul_le_mul_of_nonneg_right (log_le_sub_one_of_pos (div_pos u h)) h.le
    rw [log_div u.ne' h.ne', sub_mul (q i / p i), div_mul_cancel₀ _ h.ne'] at t
    linarith
  have total := sum_le_sum (s := univ) fun i _ => pt i
  rw [sum_add_distrib, sum_sub_distrib, sum_p] at total
  linarith

theorem gibbs {ι : Type*} [Fintype ι] (p cost : ι → ℝ) (hp : ∀ i, 0 ≤ p i)
    (sum_p : ∑ i, p i = 1) (kraft : ∑ i, exp (-cost i) ≤ 1) :
    ∑ i, -p i * log (p i) ≤ ∑ i, p i * cost i := by
  simpa using gibbs_prob p (fun i => exp (-cost i)) hp sum_p
    (fun _ => (exp_pos _).le) (fun _ _ => exp_pos _) kraft

abbrev Book := (n : ℕ) → Finset (Bits n)
def lookup (D : Book) : Dict := fun k w => w ∈ D k

def overhead : ℝ := log 4
theorem overhead_pos : 0 < overhead := log_pos (by norm_num)

def price (D : Book) (r : ℝ) (n : ℕ) (w : Bits n) : ℝ :=
  r * n + overhead * charge (lookup D) w

def weight (D : Book) (r : ℝ) (n : ℕ) (w : Bits n) := exp (-price D r n w)

def splitEquiv {k n : ℕ} (h : k ≤ n) : Bits n ≃ Bits k × Bits (n-k) where
  toFun w := (first w k h, rest w k)
  invFun uv := join uv.1 uv.2
  left_inv := join_first_rest h
  right_inv uv := Prod.ext (first_join h uv.1 uv.2) (rest_join (n:=n) uv.1 uv.2)

/-- Mass of all length-n words starting with a word in S, weighted by
    the residual part. -/
private theorem split_sum {k n : ℕ} (h : k ≤ n) (S : Finset (Bits k))
    (a : ℝ) (g : Bits (n-k) → ℝ) :
    (∑ w : Bits n, if first w k h ∈ S then a * g (rest w k) else 0) =
      (S.card : ℝ) * a * ∑ v, g v := by
  let f := fun uv : Bits k × Bits (n-k) => if uv.1 ∈ S then a * g uv.2 else 0
  change (∑ w : Bits n, f (splitEquiv h w)) = _
  rw [Equiv.sum_comp, Fintype.sum_prod_type]
  have eq (u : Bits k) :
      (∑ v, f (u,v)) = if u ∈ S then a * ∑ v, g v else 0 := by
    by_cases hu : u ∈ S <;> simp [f, hu, mul_sum]
  simp_rw [eq]
  rw [Fintype.sum_ite_mem, sum_const, nsmul_eq_mul, mul_assoc]

open Classical in
private def token (D : Book) (r : ℝ) (n k : ℕ) (w : Bits n) :=
  if h : k ≤ n then
    if first w k h ∈ D k then exp (-(r * k)) * weight D r (n-k) (rest w k) else 0
  else 0

private theorem token_nonneg (D : Book) (r : ℝ) (n k : ℕ) (w : Bits n) :
    0 ≤ token D r n k w := by
  unfold token weight
  split_ifs <;> positivity

private theorem pay (D : Book) (r : ℝ) (hr : 0 ≤ r) (n : ℕ) (hn : 0 < n)
    (w : Bits n) :
    weight D r n w ≤ exp (-overhead) * weight D r (n-1) (rest w 1) +
      ∑ k ∈ Icc 1 n, token D r n k w := by
  rcases Tile.split (lookup D) w hn with miss | ⟨k, hk, h, a, small⟩
  · apply le_add_of_le_of_nonneg _ (sum_nonneg fun k _ => token_nonneg D r n k w)
    unfold weight price
    rw [← exp_add, exp_le_exp, Nat.cast_sub hn, Nat.cast_one]
    have tax : (1:ℝ) + charge (lookup D) (rest w 1) ≤ charge (lookup D) w := by
      exact_mod_cast miss
    linarith [mul_le_mul_of_nonneg_left tax overhead_pos.le]
  · apply le_add_of_nonneg_of_le (by unfold weight; positivity)
    refine le_trans ?_ (single_le_sum (f:=fun j => token D r n j w)
      (fun j _ => token_nonneg D r n j w) (mem_Icc.mpr ⟨hk,h⟩))
    change first w k h ∈ D k at a
    simp only [token, dif_pos h, if_pos a]
    unfold weight price
    rw [← exp_add, exp_le_exp, Nat.cast_sub h]
    have tax : (charge (lookup D) (rest w k) : ℝ) ≤ charge (lookup D) w := by
      exact_mod_cast small
    linarith [mul_le_mul_of_nonneg_left tax overhead_pos.le]

theorem kraft (D : Book) (r : ℝ) (hr : 0 ≤ r)
    (budget : ∀ n, ∑ k ∈ Icc 1 n, ((D k).card : ℝ) * exp (-(r*k)) ≤ 1/2)
    (n : ℕ) : ∑ w, weight D r n w ≤ 1 := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hn : n = 0
    · subst n
      simp [weight, price, charge, hits]
    have pos : 0 < n := by omega
    have left : ∑ w : Bits n, exp (-overhead) * weight D r (n-1) (rest w 1) ≤ 1/2 := by
      have e := split_sum (k:=1) pos univ (exp (-overhead)) (weight D r (n-1))
      simp only [mem_univ, if_true, card_univ] at e
      rw [e]
      have sz : Fintype.card (Bits 1) = 2 := by simp [Bits, Fintype.card_fun]
      rw [sz, overhead, exp_neg, exp_log (by norm_num : (0:ℝ) < 4)]
      norm_num
      linarith [ih (n-1) (by omega)]
    have right : (∑ k ∈ Icc 1 n, ∑ w : Bits n, token D r n k w) ≤ 1/2 := by
      refine le_trans (sum_le_sum ?_) (budget n)
      intro k hk
      obtain ⟨hk₁,hk₂⟩ := mem_Icc.mp hk
      simp only [token, dif_pos hk₂]
      rw [split_sum hk₂ (D k) _ (weight D r (n-k))]
      exact mul_le_of_le_one_right (mul_nonneg (Nat.cast_nonneg _) (exp_pos _).le) (ih _ (by omega))
    have est := sum_le_sum (s := univ) fun w _ => pay D r hr n pos w
    rw [sum_add_distrib, sum_comm (s := univ) (t := Icc 1 n)] at est
    linarith

/-- Truncation to dictionary lengths between m and M. -/
def cut (A : Book) (m M : ℕ) : Book :=
  fun k => if m ≤ k ∧ k ≤ M then A k else ∅

/-- Discarding finitely many short lengths suffices to reserve half the
    one-step mass for transmitting raw symbols. The cutoff m is uniform
    in both the maximum token length M and the total word length n. -/
theorem budget (A : Book) {b r : ℝ} (lt : b < r)
    (hc : ∀ᶠ k in atTop, ((A k).card : ℝ) ≤ exp (b*k)) :
    ∃ m : ℕ, 0 < m ∧ ∀ M n : ℕ,
      ∑ k ∈ Icc 1 n, ((cut A m M k).card : ℝ) * exp (-(r*k)) ≤ 1/2 := by
  let q := exp ((b-r)/2)
  have hq : 0 ≤ q := (exp_pos _).le
  have q1 : q < 1 := exp_lt_one_iff.mpr (by linarith)
  have hp := (tendsto_pow_atTop_nhds_zero_of_lt_one hq q1).eventually
    (gt_mem_nhds (show 0 < (1-q)/2 by linarith))
  obtain ⟨m, hm⟩ := eventually_atTop.1 (hc.and (hp.and (eventually_ge_atTop (1:ℕ))))
  refine ⟨m, (hm m le_rfl).2.2, ?_⟩
  intro M n
  calc
    _ ≤ ∑ k ∈ Icc 1 n, (1-q)/2 * q^k := by
      apply sum_le_sum
      intro k _
      by_cases h : m ≤ k ∧ k ≤ M
      · rw [cut, if_pos h]
        calc
          _ ≤ exp (b*k) * exp (-(r*k)) :=
            mul_le_mul_of_nonneg_right (hm k h.1).1 (exp_pos _).le
          _ = q^k * q^k := by
            unfold q
            rw [← exp_nat_mul, ← exp_add, ← exp_add]
            congr 1
            ring
          _ ≤ _ := mul_le_mul_of_nonneg_right (hm k h.1).2.1.le (pow_nonneg hq k)
      · rw [cut, if_neg h, card_empty, Nat.cast_zero, zero_mul]
        exact mul_nonneg (by linarith) (pow_nonneg hq k)
    _ ≤ (1-q)/2 * (1-q)⁻¹ := by
      rw [← mul_sum, ← tsum_geometric_of_lt_one hq q1]
      exact mul_le_mul_of_nonneg_left
        ((summable_geometric_of_lt_one hq q1).sum_le_tsum _ (fun i _ => pow_nonneg hq i))
        (by linarith)
    _ = 1/2 := by
      rw [div_mul_eq_mul_div, mul_inv_cancel₀ (sub_ne_zero.mpr q1.ne')]

#print axioms gibbs_prob
#print axioms gibbs
#print axioms kraft
#print axioms budget

end Crease.Entropy.Tile
