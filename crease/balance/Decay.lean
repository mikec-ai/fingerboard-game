import Tower
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Normed.Group.InfiniteSum

/-! Pass from a sequence of finite estimates to Fourier decay of the
limiting coefficients. No identification of the limit with a measure here. -/
namespace Crease.Balance
open Real Finset Filter Topology
noncomputable section

/-- Pay a power of the scale to obtain a uniform inverse power of frequency. -/
theorem trade {t Q : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) (hq : 1 ≤ Q) (x : ℝ) :
    Q / max Q |x| ≤ Q ^ t / (max 1 |x|) ^ t := by
  have h : 0 < Q := by linarith
  have h' : 0 < max 1 |x| := by positivity
  rw [← Real.div_rpow h.le h'.le]
  rcases le_total |x| Q with hx|hx
  · rw [max_eq_left hx, div_self h.ne']
    exact one_le_rpow ((one_le_div h').mpr (max_le hq hx)) ht
  rw [max_eq_right hx, max_eq_right (hq.trans hx)]
  exact (rpow_one _).symm.le.trans
    (Real.rpow_le_rpow_of_exponent_ge (div_pos h (h.trans_le hx)) ((div_le_one (by linarith)).mpr hx) ht')

def weight (t : ℝ) (N Q : ℕ) : ℝ :=
  (16 + 8*π) * √(Real.log Q / N) * (Q:ℝ)^t

/-- This part applies to arbitrary sequences of levels, with no probability
space or choice of masks in its hypotheses. -/
theorem decay_of_summable {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1)
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n x, ‖coeff (a (n+1)) x - coeff (a n) x‖ ≤
      estimate (a n).N (a (n+1)).P x)
    (hs : Summable (fun n => weight t (a n).N (a (n+1)).P)) :
    ∃ C : ℝ, ∀ x : ℝ, ∃ z : ℂ,
      Tendsto (fun n => coeff (a n) x) atTop (𝓝 z) ∧ ‖z‖ ≤ C / (max 1 |x|)^t := by
  let w (n : ℕ) := weight t (a n).N (a (n+1)).P
  refine ⟨(∑' n, w n) + 1, fun x => ?_⟩
  let D := (max 1 |x|)^t
  let change (n : ℕ) := coeff (a (n+1)) x - coeff (a n) x
  have bound (n : ℕ) : ‖change n‖ ≤ w n / D := by
    refine (step n x).trans ?_
    have hp : 1 ≤ ((a (n+1)).P:ℝ) := by
      exact_mod_cast (a (n+1)).nonempty.trans_le (a (n+1)).size
    unfold estimate w weight D
    rw [mul_div_assoc]
    exact mul_le_mul_of_nonneg_left (trade ht ht' hp x) (by positivity)
  have s : Summable (fun n => w n / D) := hs.div_const D
  have sc := Summable.of_norm_bounded _ s bound
  have sn := Summable.of_nonneg_of_le (fun n => norm_nonneg (change n)) bound s
  refine ⟨(∑' n, change n) + coeff (a 0) x, ?_, ?_⟩
  · have lim := sc.hasSum.tendsto_sum_nat.add_const (coeff (a 0) x)
    simpa only [change, sum_range_sub (fun i => coeff (a i) x), sub_add_cancel] using lim
  have init : ‖coeff (a 0) x‖ ≤ 1 / D := by
    rw [start]
    have h := (kernel_bound (Q:=1) x).trans (trade ht ht' (by simp) x)
    simpa [D, coeff, parentLevel, root, cell, phase] using h
  have tail := (norm_tsum_le_tsum_norm sn).trans (sn.tsum_le_tsum bound s)
  rw [tsum_div_const] at tail
  exact (norm_add_le _ _).trans ((add_le_add tail init).trans (le_of_eq (add_div _ _ _).symm))

/-- Any spare positive exponent in the population growth absorbs both the
logarithm and the summation over scales. -/
theorem summable_weights {t d : ℝ} (gap : 2*t < d) (N Q : ℕ → ℕ)
    (scale : ∀ n, 2^n ≤ Q n)
    (growth : ∀ᶠ n in atTop, (Q n : ℝ)^d ≤ N n) :
    Summable (fun n => weight t (N n) (Q n)) := by
  let ε := (d - 2*t)/2
  have he : 0 < ε := by unfold ε; linarith
  let r := (2:ℝ)^(-ε/2)
  have hr : 0 < r := by unfold r; positivity
  have hlt : r < 1 := Real.rpow_lt_one_of_one_lt_of_neg (by norm_num) (by linarith : -ε/2 < 0)
  refine Summable.of_norm_bounded_eventually _
    ((summable_geometric_of_lt_one hr.le hlt).mul_left ((16+8*π)/√ε)) ?_
  rw [Nat.cofinite_eq_atTop]
  filter_upwards [growth] with n hn
  have hscale : (2:ℝ)^n ≤ Q n := by exact_mod_cast scale n
  have hp : 0 < (Q n:ℝ) := lt_of_lt_of_le (by positivity) hscale
  have bound : √(Real.log (Q n:ℝ) / N n) ≤ (Q n:ℝ)^((ε-d)/2) / √ε := by
    have h := Real.sqrt_le_sqrt (div_le_div₀
      (by positivity) (Real.log_le_rpow_div hp.le he) (by positivity) hn)
    rw [div_right_comm, ← Real.rpow_sub hp, Real.sqrt_div (by positivity : 0 ≤ (Q n:ℝ)^(ε-d)) ε,
      Real.sqrt_eq_rpow ((Q n:ℝ)^(ε-d)), ← Real.rpow_mul hp.le, mul_one_div] at h
    exact h
  have geo : (Q n:ℝ)^(-ε/2) ≤ r^n := by
    unfold r
    rw [← Real.rpow_mul_natCast (by norm_num), mul_comm, Real.rpow_natCast_mul (by norm_num)]
    exact Real.rpow_le_rpow_of_nonpos (by positivity) hscale (by linarith)
  unfold weight
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  refine (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left bound
    (by positivity : 0 ≤ 16 + 8*π)) (by positivity : 0 ≤ (Q n:ℝ)^t)).trans ?_
  convert mul_le_mul_of_nonneg_left geo (by positivity : 0 ≤ (16+8*π)/√ε) using 1
  rw [show -ε/2 = (ε-d)/2 + t by unfold ε; ring, Real.rpow_add hp]
  ring

/-- One tower for all exponents. The population condition uses the current
number of parents and the *next* grid size. -/
theorem decay_tower (masks : ℕ → Mask) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) ∧
      ∀ t d : ℝ, 0 ≤ t → t ≤ 1 → 2*t < d →
        (∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) →
        ∃ C : ℝ, ∀ x : ℝ, ∃ z : ℂ,
          Tendsto (fun n => coeff (a n) x) atTop (𝓝 z) ∧ ‖z‖ ≤ C / (max 1 |x|)^t := by
  obtain ⟨a,start,h⟩ := tower masks
  refine ⟨a,start,fun n => (h n).1,fun t d ht ht' gap growth => ?_⟩
  have doubles (n : ℕ) : (a n).P * 2 ≤ (a (n+1)).P := by
    obtain ⟨f,hf⟩ := (h n).1
    rw [hf]
    exact Nat.mul_le_mul_left _ (masks n).base
  have geom (n : ℕ) : 2^n ≤ (a n).P := by
    induction n with
    | zero => rw [start]; exact Nat.le_refl _
    | succ n ih => rw [pow_succ]; exact (Nat.mul_le_mul_right _ ih).trans (doubles n)
  exact decay_of_summable ht ht' a start (fun n => (h n).2)
    (summable_weights gap (fun n => (a n).N) (fun n => (a (n+1)).P)
      (fun n => (geom n).trans ((Nat.le_mul_of_pos_right _ (by decide : 0 < 2)).trans
        (doubles n))) growth)

#print axioms decay_tower
end
end Crease.Balance
