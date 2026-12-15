import ValuationTransfer
import PrimeRate

/-! The matching converse for integer alphabets. -/
namespace Crease.Transfer
open Finset
noncomputable section

/-- The constant depends only on the system. The estimate is uniform
over every width N and every alphabet of size K within this width. -/
theorem valuation_count {p h r : ℕ} [Fact p.Prime] (hr : 0 < r) (hp : h ≤ p) :
    ∃ C : ℕ, 0 < C ∧ ∀ {N K : ℕ}, 0 < N → ∀ a : Fin K ↪ Fin N,
      OnlyBalanced (paired (primeMatrix p h r)) (Set.range (fun j => ((a j).val : ℝ))) →
      K^h ≤ (C*N)^r := by
  let coeff (k : Fin r) (i : Fin h) := p^i.val * i.val^k.val
  let size (k : Fin r) := ∑ i, coeff k i
  let C := (∑ k, size k) + 1
  refine ⟨C, Nat.succ_pos _, ?_⟩
  intro N K hn a avoid
  let f (x : Fin h → Fin K) (k : Fin r) := ∑ i, coeff k i * (a (x i)).val
  have bound (x) (k) : f x k < C * N := by
    have strict : size k < C :=
      Nat.lt_succ_of_le (single_le_sum (fun _ _ => Nat.zero_le _) (mem_univ k))
    apply lt_of_le_of_lt _ (Nat.mul_lt_mul_of_pos_right strict hn)
    unfold size
    rw [sum_mul]
    exact sum_le_sum (fun i _ => Nat.mul_le_mul_left _ (a (x i)).isLt.le)
  let F := fun (x : Fin h → Fin K) (k : Fin r) => (⟨f x k, bound x k⟩ : Fin (C*N))
  have inj : Function.Injective F := by
    intro x y eq
    have same : (fun i => ((a (x i)).val : ℝ)) = (fun i => ((a (y i)).val : ℝ)) := by
      apply (ordered_iff (prime_subset_unique hr hp)).mp avoid _ _
        (fun i => ⟨x i, rfl⟩) (fun i => ⟨y i, rfl⟩)
      funext k
      have row : f x k = f y k := congrArg Fin.val (congrFun eq k)
      simp only [f, coeff] at row
      simp only [rowValue, primeMatrix]
      exact_mod_cast row
    exact funext (fun i => a.injective (Fin.ext (Nat.cast_injective (congrFun same i))))
  simpa only [Fintype.card_fun, Fintype.card_fin] using Fintype.card_le_of_injective F inj

/-- Actual maximum alphabet size for the balanced-pair convention. -/
noncomputable def primeCount (p h r : ℕ) : ℕ → ℕ :=
  alphabetCount (OnlyBalanced (paired (primeMatrix p h r)))

theorem valuation_bounds {p h r : ℕ} [Fact p.Prime] (hr : 0 < r) (rh : r ≤ h) (hp : h ≤ p) :
    ∃ C : ℕ, 0 < C ∧ ∀ N : ℕ, 0 < N →
      N^r ≤ (p^r * primeCount p h r N)^h ∧
      (primeCount p h r N)^h ≤ (C*N)^r := by
  classical
  obtain ⟨C, pos, upper⟩ := valuation_count hr hp
  refine ⟨C, pos, ?_⟩
  intro N hn
  let b := Nat.log (p^h) N
  have pp : 1 < p := (Fact.out : p.Prime).two_le
  have lo : p^(h*b) ≤ N := by rw [pow_mul]; exact Nat.pow_log_le_self _ hn.ne'
  have hi : N < (p^h)^(b+1) :=
    Nat.lt_pow_succ_log_self (Nat.one_lt_pow (hr.trans_le rh).ne' pp) N
  obtain ⟨x, hx, integral, gap⟩ := valuation_gap hr rh hp b
  choose z ez using integral
  have zn (j) : 0 ≤ z j := by
    have t := (hx j).1
    rw [← ez] at t
    exact_mod_cast t
  have cast (j) : ((z j).toNat : ℝ) = x j := by
    rw [← ez]
    exact_mod_cast Int.toNat_of_nonneg (zn j)
  have bound (j) : (z j).toNat < N := by
    have lt := sub_one_lt (↑(p^(h*b) : ℕ) : ℝ)
    have cmp : x j < N := ((hx j).2.trans_lt lt).trans_le (Nat.cast_le.mpr lo)
    rw [← cast] at cmp
    exact_mod_cast cmp
  let a : Fin (p^(r*b)) ↪ Fin N :=
    ⟨fun j => ⟨_, bound j⟩, fun i j eq => x.injective (by
      rw [← cast i, ← cast j, show (z i).toNat = (z j).toNat from congrArg Fin.val eq])⟩
  have fit : p^(r*b) ≤ N := by simpa using Fintype.card_le_of_injective a a.injective
  let Q := fun K => ∃ v : Fin K ↪ Fin N,
    OnlyBalanced (paired (primeMatrix p h r)) (Set.range (fun j => ((v j).val : ℝ)))
  have permit : Q (p^(r*b)) := by
    refine ⟨a, ?_⟩
    simpa only [a, Function.Embedding.coeFn_mk, cast] using gap.exact_solutions
  have cap : p^(r*b) ≤ primeCount p h r N := Nat.le_findGreatest fit permit
  have maxok : Q (primeCount p h r N) := Nat.findGreatest_spec fit permit
  obtain ⟨v,hv⟩ := maxok
  refine ⟨?_, upper hn v hv⟩
  calc
    _ ≤ ((p^h)^(b+1))^r := Nat.pow_le_pow_left hi.le _
    _ = (p^r * p^(r*b))^h := by
      rw [← pow_add, ← pow_mul, ← pow_mul, ← pow_mul]
      congr 1
      ring
    _ ≤ _ := Nat.pow_le_pow_left (Nat.mul_le_mul_left _ cap) _

/-- The sharp exponent is an ordinary limit for these systems. -/
theorem valuation_exponent {p h r : ℕ} [Fact p.Prime] (hr : 0 < r)
    (rh : r ≤ h) (hp : h ≤ p) :
    Filter.Tendsto (fun N => Real.log (primeCount p h r N) / Real.log (N : ℝ))
      Filter.atTop (nhds ((r:ℝ) / h)) := by
  obtain ⟨C,hc,bounds⟩ := valuation_bounds hr rh hp
  have hh := hr.trans_le rh
  have pc : 0 < (p : ℝ)^r := pow_pos (Nat.cast_pos.mpr (Fact.out : p.Prime).pos) _
  have logN : Filter.Tendsto (fun N : ℕ => Real.log (N:ℝ)) Filter.atTop Filter.atTop :=
    Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  have low := (logN.const_div_atTop ((h:ℝ) * Real.log ((p:ℝ)^r))).const_sub (r:ℝ)
  have high := (logN.const_div_atTop ((r:ℝ)*Real.log C)).const_add (r:ℝ)
  rw [sub_zero] at low
  rw [add_zero] at high
  have pk (n : ℕ) (hn : 1 < n) : (0:ℝ) < primeCount p h r n := by
    apply Nat.cast_pos.mpr
    by_contra! zero
    have est := (bounds n (by omega)).1
    rw [Nat.eq_zero_of_le_zero zero, mul_zero, zero_pow hh.ne'] at est
    exact (not_le_of_gt (Nat.pow_pos (show 0 < n by omega))) est
  have rate : Filter.Tendsto
      (fun N => h * Real.log (primeCount p h r N) / Real.log (N:ℝ))
      Filter.atTop (nhds (r:ℝ)) := by
    apply tendsto_of_tendsto_of_tendsto_of_le_of_le' low high
    · filter_upwards [Filter.eventually_gt_atTop 1] with n hn
      have pos : 0 < (n:ℝ) := Nat.cast_pos.mpr (by omega)
      have logpos := Real.log_pos (Nat.one_lt_cast.mpr hn : (1:ℝ) < n)
      have est : (n:ℝ)^r ≤ ((p:ℝ)^r * primeCount p h r n)^h := by
        exact_mod_cast (bounds n (by omega)).1
      have log := Real.log_le_log (pow_pos pos r) est
      rw [Real.log_pow, Real.log_pow, Real.log_mul pc.ne' (pk n hn).ne'] at log
      rw [sub_le_iff_le_add, ← add_div, le_div_iff₀ logpos]
      linarith only [log]
    · filter_upwards [Filter.eventually_gt_atTop 1] with n hn
      have pos : 0 < (n:ℝ) := Nat.cast_pos.mpr (by omega)
      have logpos := Real.log_pos (Nat.one_lt_cast.mpr hn : (1:ℝ) < n)
      have est : (primeCount p h r n : ℝ)^h ≤ ((C:ℝ) * n)^r := by
        exact_mod_cast (bounds n (by omega)).2
      have log := Real.log_le_log (pow_pos (pk n hn) h) est
      rw [Real.log_pow, Real.log_pow, Real.log_mul (Nat.cast_pos.mpr hc).ne' pos.ne'] at log
      rw [div_le_iff₀ logpos, add_mul, div_mul_cancel₀ _ logpos.ne']
      linarith only [log]
  apply (rate.div_const h).congr
  intro n
  rw [div_right_comm, mul_div_cancel_left₀ _ (Nat.cast_ne_zero.mpr hh.ne')]

#print axioms valuation_count
#print axioms valuation_bounds
#print axioms valuation_exponent
end
end Crease.Transfer
