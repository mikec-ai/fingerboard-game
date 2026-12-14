import Upper20
import Source20
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity.Basic
import Mathlib.Tactic.Ring

/-!
Convert the finite individual-sequence theorem into a pointwise inequality
in nats. All parameters except n and the sequence are fixed before the
threshold is chosen. This step uses no source law or frequency hypothesis.
-/
namespace Crease.Entropy
open Crease.Credits Filter

private theorem sum_match (n k : ℕ) (x : Ω) (ℓ : Word k → ℕ) :
    total (List.range n) (fun i => ℓ (window k x i)) =
      ∑ i ∈ Finset.range n, ℓ (pref k (shift^[i] x)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.range_succ, append_total, ih, Finset.sum_range_succ, tc, tn, Nat.add_zero]
    have eq : window k x n = pref k (shift^[n] x) :=
      funext fun j => (orbit_index x n j.val).symm
    rw [eq]

private theorem finite_code {k : ℕ} (ℓ : Word k → ℕ)
    (kraft : (∑ w, (2:ℝ)⁻¹ ^ ℓ w) ≤ 1) :
    ∃ W labels, Code k W labels ℓ := by
  classical
  let W := Finset.univ.sup ℓ
  have width : ∀ w, ℓ w ≤ W := fun w => Finset.le_sup (f:=ℓ) (Finset.mem_univ w)
  refine ⟨W, Finset.univ.toList, Finset.nodup_toList _, fun w => by simp, width, ?_⟩
  unfold total
  rw [Finset.sum_map_toList]
  have h : (∑ w, (2:ℝ)^(W-ℓ w)) ≤ (2:ℝ)^W := by
    calc
      _ = (2:ℝ)^W * ∑ w, (2:ℝ)⁻¹ ^ ℓ w := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun w _ => ?_
        rw [pow_sub₀ _ (by norm_num) (width w),inv_pow]
      _ ≤ (2:ℝ)^W * 1 := mul_le_mul_of_nonneg_left kraft (by positivity)
      _ = _ := mul_one _
  exact_mod_cast h

private theorem log_slack {e n : ℕ} (he : 0 < e) (size : 2^e ≤ n) :
    Real.log n ≤ (n.log2:ℝ) * ((1+1/(e:ℝ))*Real.log 2) := by
  have hn : 0 < n := lt_of_lt_of_le (Nat.two_pow_pos e) size
  have h : e ≤ n.log2 := (Nat.le_log2 hn.ne').mpr size
  have er : 0 < (e:ℝ) := by exact_mod_cast he
  have nr : 0 < (n:ℝ) := by exact_mod_cast hn
  have big : (n:ℝ) ≤ 2^(n.log2+1) := by exact_mod_cast (Nat.lt_log2_self (n:=n)).le
  have div : 1 ≤ (n.log2:ℝ)/e :=
    (one_le_div₀ er).mpr (by exact_mod_cast h)
  calc
    _ ≤ Real.log ((2:ℝ)^(n.log2+1)) := Real.log_le_log nr big
    _ = ((n.log2:ℝ)+1)*Real.log 2 := by rw [Real.log_pow,Nat.cast_add_one]
    _ ≤ ((n.log2:ℝ)+(n.log2:ℝ)/e)*Real.log 2 :=
      mul_le_mul_of_nonneg_right (add_le_add le_rfl div) (by positivity)
    _ = _ := by ring

private theorem rescale {T S n L e k : ℝ} (hn : 0 < n) (hk : 0 < k) (he : 0 < e)
    (ht : 0 ≤ T) (hl : Real.log n ≤ L*((1+1/e)*Real.log 2))
    (price : e*L*k*T ≤ (e+5)*(S+4*n)) :
    T*Real.log n/n ≤ (1+5/e)*(1+1/e)*((S/n+4)*Real.log 2/k) := by
  let q := (1+1/e)*Real.log 2
  have hq : 0 ≤ q := by unfold q; positivity
  calc
    _ ≤ T*(L*q)/n := div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hl ht) hn.le
    _ = e*L*k*T*q/(e*k*n) := by field_simp; ring
    _ ≤ (e+5)*(S+4*n)*q/(e*k*n) := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right price hq) (by positivity)
    _ = _ := by unfold q; field_simp; ring

/-- A fixed code pays for *all* sliding windows. The finite program
    chooses an aligned offset separately for each input. -/
theorem sliding_real {k e : ℕ} (hk : 0 < k) (he : 2 ≤ e) (ℓ : Word k → ℕ)
    (kraft : (∑ w, (2:ℝ)⁻¹ ^ ℓ w) ≤ 1) :
    ∀ᶠ n : ℕ in atTop, ∀ x : Ω,
      normalized n x ≤ (1+5/(e:ℝ))*(1+1/(e:ℝ))*
        (((∑ i ∈ Finset.range n, (ℓ (pref k (shift^[i] x)) : ℝ))/(n:ℝ)+4)*
          Real.log 2/(k:ℝ)) := by
  obtain ⟨W,labels,code⟩ := finite_code ℓ kraft
  obtain ⟨n₀,offer⟩ := sliding hk he code
  filter_upwards [eventually_ge_atTop n₀,eventually_ge_atTop (2^e)] with n hn large
  intro x
  have h := offer n hn x
  rw [sum_match] at h
  have ne : 0 < n := lt_of_lt_of_le (Nat.two_pow_pos e) large
  have pe : 0 < e := by omega
  unfold normalized
  refine rescale ?_ ?_ ?_
    (Nat.cast_nonneg _) (log_slack pe large) ?_
  · exact_mod_cast ne
  · exact_mod_cast hk
  · exact_mod_cast pe
  exact_mod_cast h

#print axioms sliding_real
end Crease.Entropy
