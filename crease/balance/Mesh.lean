import Balance
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Fintype.Prod
import Mathlib.Algebra.Ring.Periodic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity.Basic

/-!
From one finite choice to a bound on all real frequencies. The two
Boolean coordinates of the finite constraints encode a sign and a
component. A period has Q² grid points, with wrap handled by integer floor.
-/
namespace Crease.Balance

/-- Reduce an arbitrary real, including negative inputs, to within one
grid step of a frequency in the first period. -/
theorem grid_point {Q : ℕ} (hq : 2 ≤ Q) (x : ℝ) :
    ∃ k : ℤ, ∃ a : Fin (Q^2), |x - k • (Q:ℝ) - (a.val:ℝ) / Q| ≤ 1 / (Q:ℝ) := by
  have hp : 0 < (Q:ℝ) := by exact_mod_cast (show 0 < Q by omega)
  let k := ⌊x / (Q:ℝ)⌋
  let y := x - k • (Q:ℝ)
  have low : 0 ≤ y := by
    rw [show y = x - (k:ℝ) * Q by simp [y, zsmul_eq_mul]]
    exact sub_nonneg.mpr ((le_div_iff₀ hp).mp (Int.floor_le _))
  have high : y < Q := by
    have h : x < ((k:ℝ) + 1) * Q := (div_lt_iff₀ hp).mp (Int.lt_floor_add_one _)
    dsimp only [y]
    rw [zsmul_eq_mul]
    linarith
  have nonneg := mul_nonneg low hp.le
  have valid : ⌊y * Q⌋₊ < Q^2 := by
    rw [Nat.floor_lt nonneg, Nat.cast_pow, sq]
    exact mul_lt_mul_of_pos_right high hp
  refine ⟨k,⟨_,valid⟩,?_⟩
  change |y - (⌊y * Q⌋₊ : ℝ) / Q| ≤ 1 / (Q:ℝ)
  rw [abs_of_nonneg (sub_nonneg.mpr ((div_le_iff₀ hp).mpr (Nat.floor_le nonneg))),
    sub_le_iff_le_add, ← add_div, le_div_iff₀ hp, add_comm]
  exact (Nat.lt_floor_add_one _).le

/-- At every frequency and in both components the same assignment of
shifts works. The last term pays only the interpolation error. -/
theorem continuum
    {N M Q : ℕ} [NeZero N] [NeZero M] (hq : 2 ≤ Q) {L : ℝ} (hL : 0 ≤ L)
    (v : Fin N → Fin M → Bool → ℝ → ℝ)
    (bound : ∀ i j b x, |v i j b x| ≤ 2)
    (zero : ∀ i b x, ∑ j, v i j b x = 0)
    (period : ∀ i j b, Function.Periodic (v i j b) (Q:ℝ))
    (lip : ∀ i j b x y, |v i j b x - v i j b y| ≤ L * |x - y|) :
    ∃ f : Fin N → Fin M, ∀ b x, |∑ i, v i (f i) b x| ≤
      4 * Real.sqrt ((N : ℝ) * Real.log (4*(Q:ℝ)^2)) + (N:ℝ)*L/Q := by
  let C := Bool × Bool × Fin (Q^2)
  have card : Fintype.card C = 4 * Q^2 := by
    simp only [C, Fintype.card_prod, Fintype.card_bool, Fintype.card_fin]
    ring
  have many : 1 < Fintype.card C := by
    rw [card]
    have : 1 < Q^2 := Nat.one_lt_pow (by decide) hq
    omega
  let w := fun (i : Fin N) (j : Fin M) (c : C) =>
    let z := v i j c.2.1 ((c.2.2.val:ℝ) / Q)
    if c.1 then -z else z
  have bd : ∀ i j c, |w i j c| ≤ 2 := by
    rintro i j ⟨s,b,a⟩
    cases s <;> simpa [w] using bound i j b ((a.val:ℝ) / Q)
  have center : ∀ i c, ∑ j, w i j c = 0 := by
    rintro i ⟨s,b,a⟩
    cases s <;> simp [w, zero, Finset.sum_neg_distrib]
  obtain ⟨f,hf⟩ := select many w bd center
  rw [card, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat] at hf
  refine ⟨f, fun b x => ?_⟩
  obtain ⟨k,a,dist⟩ := grid_point hq x
  let y := (a.val:ℝ) / Q
  have sampled : |∑ i, v i (f i) b y| ≤
      4 * Real.sqrt ((N : ℝ) * Real.log (4*(Q:ℝ)^2)) := by
    rw [abs_le, neg_le]
    constructor
    · simpa [w, y, Finset.sum_neg_distrib] using hf (true,b,a)
    · simpa [w, y] using hf (false,b,a)
  have error : |∑ i, v i (f i) b x - ∑ i, v i (f i) b y| ≤ (N:ℝ)*L/Q := by
    rw [← Finset.sum_sub_distrib]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    calc
      _ ≤ ∑ _i : Fin N, L * (1 / (Q:ℝ)) := by
        refine Finset.sum_le_sum (fun i _ => ?_)
        rw [← (period i (f i) b).sub_zsmul_eq (x := x) k]
        exact (lip _ _ _ _ _).trans (mul_le_mul_of_nonneg_left dist hL)
      _ = _ := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        ring
  exact (sub_le_iff_le_add'.mp ((abs_sub_abs_le_abs_sub _ _).trans error)).trans
    (add_le_add_right sampled _)

/-- For a genuine grid with at most Q active parents, absorb the mesh
error into a single square-root term after averaging. -/
theorem mesh_rescale {N Q : ℕ} [NeZero N] (hq : 2 ≤ Q) (size : N ≤ Q)
    {L : ℝ} (hL : 0 ≤ L) :
    (4 * Real.sqrt ((N:ℝ) * Real.log (4*(Q:ℝ)^2)) + (N:ℝ)*L/Q) / N ≤
      (8 + L) * Real.sqrt (Real.log Q / (N:ℝ)) := by
  have hn : 0 < (N:ℝ) := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne N)
  have hq' : 2 ≤ (Q:ℝ) := by exact_mod_cast hq
  have hp : 0 < (Q:ℝ) := by linarith
  have sz : (N:ℝ) ≤ Q := by exact_mod_cast size
  have lo : 1/2 ≤ Real.log Q := by
    refine le_trans ?_ (Real.log_le_log (by norm_num : (0:ℝ)<2) hq')
    exact le_trans (by norm_num) (Real.one_sub_inv_le_log_of_pos (by norm_num : (0:ℝ)<2))
  have logpos : 0 ≤ Real.log Q := by linarith
  let A := Real.sqrt (Real.log Q / (N:ℝ))
  have pos : 0 ≤ A := Real.sqrt_nonneg _
  have hi : Real.log (4*(Q:ℝ)^2) ≤ 4 * Real.log Q := by
    have h : 4 * (Q:ℝ)^2 ≤ (Q:ℝ)^4 := by
      rw [show (Q:ℝ)^4 = (Q:ℝ)^2 * (Q:ℝ)^2 by ring]
      exact mul_le_mul_of_nonneg_right (by nlinarith) (sq_nonneg _)
    simpa using Real.log_le_log (by positivity) h
  have a : Real.sqrt ((N:ℝ) * Real.log (4*(Q:ℝ)^2)) ≤ 2 * N * A := by
    refine Real.sqrt_le_iff.mpr ⟨by positivity, ?_⟩
    rw [mul_pow, show A^2 = Real.log Q / (N:ℝ) from
      Real.sq_sqrt (div_nonneg logpos hn.le)]
    refine (mul_le_mul_of_nonneg_left hi hn.le).trans ?_
    rw [← mul_div_assoc, le_div_iff₀ hn]
    exact le_of_eq (by ring)
  have b : 1/(Q:ℝ) ≤ A := by
    refine (Real.le_sqrt (by positivity) (div_nonneg logpos hn.le)).mpr ?_
    rw [div_pow, one_pow]
    refine (one_div_le_one_div_of_le (by positivity : (0:ℝ) < 2*N)
      (show 2*(N:ℝ) ≤ (Q:ℝ)^2 by nlinarith)).trans ?_
    rw [←div_div]
    exact div_le_div_of_nonneg_right lo hn.le
  rw [div_le_iff₀ hn]
  have c := mul_le_mul_of_nonneg_left b (mul_nonneg hn.le hL)
  rw [mul_one_div] at c
  change _ ≤ (8 + L) * A * N
  linarith

#print axioms mesh_rescale
#print axioms grid_point
#print axioms continuum
end Crease.Balance
