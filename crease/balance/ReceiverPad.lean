import Paired

/-! A fixed cost, independent of the alphabet size, converts a minimum
output separation into a test stable under independent cyclic shifts. -/
namespace Crease.Balance
open Filter
noncomputable section

variable {h N K : ℕ}

def UnitSeparated (w : Fin h → ℝ) (b : Fin K ↪ Fin N) : Prop :=
  ∀ x y : Fin h → Fin K, x ≠ y →
    1 ≤ |∑ i, w i * (((b (x i)).val : ℝ) - (b (y i)).val)|

private noncomputable def wrapSum (w : Fin h → ℝ) (u v : Fin h → Fin 2) : ℝ :=
  ∑ i, w i * (((u i).val : ℝ) - (v i).val)

/-- Only finitely many wrap patterns are possible, even for real weights.
A zero signed subset sum does not need a lower bound. -/
private theorem wrap_budget (w : Fin h → ℝ) (C : ℕ) (A : ℝ) :
    ∃ R : ℕ, C < R ∧ ∀ u v, wrapSum w u v ≠ 0 →
      C * A + A < R * |wrapSum w u v| := by
  have ev : ∀ᶠ R : ℕ in atTop, ∀ u v, wrapSum w u v ≠ 0 →
      C * A + A < R * |wrapSum w u v| := by
    refine eventually_all.mpr fun u => eventually_all.mpr fun v => ?_
    by_cases e : wrapSum w u v = 0
    · exact Eventually.of_forall fun _ ne => (ne e).elim
    obtain ⟨r,hr⟩ := exists_nat_gt ((C * A + A) / |wrapSum w u v|)
    filter_upwards [eventually_ge_atTop r] with R hR
    exact fun _ => (div_lt_iff₀ (abs_pos.mpr e)).mp (hr.trans_le (by exact_mod_cast hR))
  exact ((eventually_gt_atTop C).and ev).exists

private theorem one_wrap (m : Mask) (s : Fin m.M) (i : Fin m.K) :
    ∃ e : Fin 2, (residue m s i : ℝ) =
      (m.digit i).val + (s.val : ℝ) - m.M * (e.val : ℝ) := by
  have hs := s.isLt
  have hi := (m.digit i).isLt
  unfold residue
  by_cases lt : (m.digit i).val + s.val < m.M
  · refine ⟨0, ?_⟩
    rw [Nat.mod_eq_of_lt lt]
    simp
  · refine ⟨1, ?_⟩
    have ge := le_of_not_gt lt
    rw [Nat.mod_eq_sub_mod ge, Nat.mod_eq_of_lt (by omega), Nat.cast_sub ge]
    simp

private theorem digit_bound (w : Fin h → ℝ) (b : Fin K ↪ Fin N)
    (x y : Fin h → Fin K) :
    |∑ i, w i * (((b (x i)).val : ℝ) - (b (y i)).val)| ≤ (N : ℝ) * ∑ i, |w i| := by
  refine (reading_span w (b ∘ x) (b ∘ y)).trans ?_
  rw [mul_comm]
  exact mul_le_mul_of_nonneg_right (sub_le_self _ zero_le_one)
    (Finset.sum_nonneg fun i _ => abs_nonneg _)

/-- The multiplier R is chosen once for the weights, before the width N,
alphabet size K and alphabet itself. -/
theorem pad_receiver (w : Fin h → ℝ) :
    ∃ R : ℕ, 0 < R ∧ ∀ {N K : ℕ}, 0 < N → 0 < K → ∀ b : Fin K ↪ Fin N,
      UnitSeparated w b → ∃ m : Mask, m.M = R*N ∧ m.K = K ∧ PairedSafe w m := by
  let A := ∑ i, |w i|
  have hA : 0 ≤ A := Finset.sum_nonneg fun _ _ => abs_nonneg _
  obtain ⟨C,hC⟩ := exists_nat_gt A
  have cpos : 0 < C := Nat.cast_pos.mp (hA.trans_lt hC)
  obtain ⟨R,hR,cost⟩ := wrap_budget w C A
  refine ⟨R,by omega,?_⟩
  intro N K hN hK b sep
  have base : 2 ≤ R*N := (show 2 ≤ R by omega).trans (Nat.le_mul_of_pos_right _ hN)
  let f : Fin K ↪ Fin (R*N) :=
    ⟨fun i => ⟨C * (b i).val, (Nat.mul_lt_mul_of_pos_left (b i).isLt cpos).trans
      (Nat.mul_lt_mul_of_pos_right hR hN)⟩,
     fun _ _ eq => b.injective (Fin.ext (Nat.eq_of_mul_eq_mul_left cpos (congrArg Fin.val eq)))⟩
  let m : Mask := ⟨R*N,K,base,hK,f⟩
  refine ⟨m,rfl,rfl,?_⟩
  intro s x y close
  by_contra ne
  choose u hu using fun i => one_wrap m (s i) (x i)
  choose v hv using fun i => one_wrap m (s i) (y i)
  let z := ∑ i, w i * (((b (x i)).val : ℝ) - (b (y i)).val)
  have small : |(C:ℝ)*z - (R:ℝ)*N*wrapSum w u v| ≤ A := by
    apply le_trans (le_of_eq _) close
    apply congrArg abs
    unfold z wrapSum
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [hu i, hv i]
    change _ = w i * ((((C * (b (x i)).val : ℕ):ℝ) + s i - ((R*N : ℕ):ℝ) * (u i).val) -
      (((C * (b (y i)).val : ℕ):ℝ) + s i - ((R*N : ℕ):ℝ) * (v i).val))
    push_cast
    ring
  by_cases e : wrapSum w u v = 0
  · rw [e, mul_zero, sub_zero, abs_mul, Nat.abs_cast] at small
    exact (not_le_of_gt hC) ((le_mul_of_one_le_right (Nat.cast_nonneg _) (sep x y ne)).trans small)
  · have lower := mul_lt_mul_of_pos_left (cost u v e) (Nat.cast_pos.mpr hN : (0:ℝ) < N)
    have upper := (abs_sub_abs_le_abs_sub ((R:ℝ)*N*wrapSum w u v) ((C:ℝ)*z))
    rw [abs_sub_comm, abs_mul, abs_of_nonneg (by positivity : 0 ≤ (R:ℝ)*N),
      abs_mul, Nat.abs_cast] at upper
    have bound : |z| ≤ (N:ℝ)*A := digit_bound w b x y
    have na := le_mul_of_one_le_left hA (show (1:ℝ) ≤ N by exact_mod_cast hN)
    linarith only [lower, upper, small, na, mul_le_mul_of_nonneg_left bound (Nat.cast_nonneg C : (0:ℝ) ≤ C)]

#print axioms pad_receiver
end
end Crease.Balance
