import MeasureBridge
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap

/-! Integrate a finite character sum one variable at a time. No regular
conditional probability, Fourier inversion or product integral is needed. -/
namespace Crease.Balance
open MeasureTheory Filter
open scoped ComplexConjugate
noncomputable section

variable {E : Set ℝ} {μ : Measure ℝ} {L : ℝ} {N : ℕ}
private theorem tone_diff (s x y : ℝ) : tone s (x-y) = tone s x * tone (-s) y := by
  unfold tone
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

theorem transform_flip (μ : Measure ℝ) (s : ℝ) :
    transform μ (-s) = conj (transform μ s) := by
  unfold transform
  rw [← integral_conj]
  congr 1
  funext x
  unfold tone
  rw [← Complex.exp_conj]
  simp [map_ofNat]

private theorem integrate_grid (law : IsProbabilityMeasure μ ∧ μ Eᶜ = 0)
    (a b : ℕ → ℕ → ℝ) (c d : ℕ → ℕ → ℂ)
    (valid : ∀ x ∈ E, L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      (tone (a i j) x * c i j - tone (b i j) x * d i j)).re) :
    L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      (transform μ (a i j) * c i j - transform μ (b i j) * d i j)).re := by
  haveI : IsProbabilityMeasure μ := law.1
  have it (s : ℝ) : Integrable (tone s) μ := by
    exact (integrable_const (1:ℝ)).mono' (tone_continuous s).aestronglyMeasurable
      (Eventually.of_forall fun x => (tone_norm s x).le)
  let f (i j : ℕ) (x : ℝ) := tone (a i j) x * c i j - tone (b i j) x * d i j
  have ok (i j) : Integrable (f i j) μ :=
    ((it _).mul_const _).sub ((it _).mul_const _)
  let s := Finset.range N
  have row (i) : Integrable (fun x => ∑ j ∈ s, f i j x) μ :=
    integrable_finset_sum s fun j _ => ok i j
  have all : Integrable (fun x => ∑ i ∈ s, ∑ j ∈ s, f i j x) μ :=
    integrable_finset_sum s fun i _ => row i
  have bound := integral_mono_ae (integrable_const (μ := μ) L) all.re
    (show ∀ᵐ x ∂μ, L ≤ RCLike.re (∑ i ∈ s, ∑ j ∈ s, f i j x) from by
      have mem : ∀ᵐ x ∂μ, x ∈ E := ae_iff.mpr law.2
      filter_upwards [mem] with x hx using valid x hx)
  rw [integral_re all, integral_finset_sum s (fun i _ => row i)] at bound
  have one (i j : ℕ) : ∫ x, f i j x ∂μ =
      transform μ (a i j) * c i j - transform μ (b i j) * d i j := by
    unfold f
    rw [integral_sub ((it _).mul_const _) ((it _).mul_const _),
      integral_mul_const, integral_mul_const]
    rfl
  have inner (i) := integral_finset_sum s (fun j _ => ok i j)
  simp only [inner,one,RCLike.re_to_complex,integral_const,Measure.real,measure_univ,ENNReal.toReal_one,one_smul] at bound
  exact bound

private theorem integrate_pair (law : IsProbabilityMeasure μ ∧ μ Eᶜ = 0)
    (a b : ℕ → ℕ → ℝ) (c d : ℕ → ℕ → ℂ)
    (valid : ∀ x ∈ E, ∀ u ∈ E, L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      (tone (a i j) (x-u) * c i j - tone (b i j) (x-u) * d i j)).re) :
    L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      (((‖transform μ (a i j)‖^2:ℝ):ℂ) * c i j -
       ((‖transform μ (b i j)‖^2:ℝ):ℂ) * d i j)).re := by
  have first (u : ℝ) (hu : u ∈ E) := integrate_grid (L:=L) (N:=N) law a b
    (fun i j => tone (-(a i j)) u * c i j) (fun i j => tone (-(b i j)) u * d i j)
    (by intro x hx; simpa only [tone_diff, mul_assoc] using valid x hx u hu)
  have second := integrate_grid (L:=L) (N:=N) law (fun i j => -a i j) (fun i j => -b i j)
    (fun i j => transform μ (a i j) * c i j) (fun i j => transform μ (b i j) * d i j)
    (by
      intro u hu
      simp_rw [mul_left_comm (tone _ u)]
      exact first u hu)
  have sq (z : ℂ) : conj z * z = ((‖z‖^2:ℝ):ℂ) := by
    rw [mul_comm, Complex.mul_conj', Complex.ofReal_pow]
  simpa only [transform_flip, ← mul_assoc, sq] using second



/-- Integrate the coordinates indexed by s. The two arbitrary coefficient
tables keep the induction independent of the modulation and truncation. -/
theorem integrate_many {h : ℕ} (law : IsProbabilityMeasure μ ∧ μ Eᶜ = 0)
    (a b : ℕ → ℕ → Fin h → ℝ) (s : Finset (Fin h)) (c d : ℕ → ℕ → ℂ)
    (valid : ∀ x u : Fin h → ℝ, (∀ k ∈ s, x k ∈ E) → (∀ k ∈ s, u k ∈ E) →
      L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      ((∏ k ∈ s, tone (a i j k) (x k-u k)) * c i j -
       (∏ k ∈ s, tone (b i j k) (x k-u k)) * d i j)).re) :
    L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      (((∏ k ∈ s, ‖transform μ (a i j k)‖^2:ℝ):ℂ) * c i j -
       ((∏ k ∈ s, ‖transform μ (b i j k)‖^2:ℝ):ℂ) * d i j)).re := by
  induction s using Finset.induction_on generalizing c d with
  | empty => simpa using valid (fun _ => 0) (fun _ => 0) (by simp) (by simp)
  | @insert k s hk ih =>
    let P (a : ℕ → ℕ → Fin h → ℝ) (i j : ℕ) := ((‖transform μ (a i j k)‖^2:ℝ):ℂ)
    have small := ih (fun i j => P a i j * c i j) (fun i j => P b i j * d i j)
    have inside (x : Fin h → ℝ) (hx : ∀ l ∈ s, x l ∈ E) (r) (hr : r ∈ E) :
        ∀ l ∈ insert k s, Function.update x k r l ∈ E := by
      intro l hl
      by_cases eq : l = k
      · subst l; rw [Function.update_self]; exact hr
      · simpa [eq] using hx l ((Finset.mem_insert.mp hl).resolve_left eq)
    have split (a : ℕ → ℕ → Fin h → ℝ) (x u : Fin h → ℝ) (r t : ℝ) (i j : ℕ) :
        (∏ l ∈ insert k s, tone (a i j l)
          (Function.update x k r l - Function.update u k t l)) =
        tone (a i j k) (r-t) * ∏ l ∈ s, tone (a i j l) (x l-u l) := by
      rw [Finset.prod_insert hk, Function.update_self, Function.update_self]
      congr 1
      refine Finset.prod_congr rfl fun l hl => ?_
      simp [show l ≠ k from fun e => hk (e ▸ hl)]
    have main : L ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
        (((∏ l ∈ s, ‖transform μ (a i j l)‖^2:ℝ):ℂ) * (P a i j * c i j) -
         ((∏ l ∈ s, ‖transform μ (b i j l)‖^2:ℝ):ℂ) * (P b i j * d i j))).re := by
      apply small
      intro x u hx hu
      have pair := integrate_pair (L:=L) (N:=N) law (fun i j => a i j k) (fun i j => b i j k)
        (fun i j => (∏ l ∈ s, tone (a i j l) (x l-u l)) * c i j)
        (fun i j => (∏ l ∈ s, tone (b i j l) (x l-u l)) * d i j)
        (by
          intro r hr t ht
          simpa only [split,mul_assoc] using
            valid (Function.update x k r) (Function.update u k t) (inside x hx r hr) (inside u hu t ht))
      refine pair.trans (le_of_eq ?_)
      congr 1
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      unfold P
      ring
    refine main.trans (le_of_eq ?_)
    congr 1
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [Finset.prod_insert hk, Finset.prod_insert hk, Complex.ofReal_mul, Complex.ofReal_mul]
    unfold P
    ring

/-- Averaging the peak inequality forces a large translated correlation.
The diagonal alone contributes N to the unshifted sum. -/
theorem receiver_average {h : ℕ} (law : IsProbabilityMeasure μ ∧ μ Eᶜ = 0) (b : Fin h → ℝ) (l : Fin h) (T : ℕ)
    (valid : ∀ x u : Fin h → ℝ, (∀ k, x k ∈ E) → (∀ k, u k ∈ E) →
      (N:ℝ)*(1/4) ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
       ((∏ k, tone (b k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0))) (x k-u k)) -
        (1/2:ℂ) * (∏ k, tone (b k*((i:ℝ)-j)) (x k-u k)))).re + (N:ℝ)*(1/2)) :
    (N:ℝ)/4 ≤ ∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      ∏ k, ‖transform μ (b k*((i:ℝ)-j+(if k=l then (T:ℝ) else 0)))‖^2 := by
  haveI : IsProbabilityMeasure μ := law.1
  let p (i j : ℕ) (k : Fin h) := b k *((i:ℝ)-j+(if k=l then (T:ℝ) else 0))
  let q (i j : ℕ) (k : Fin h) := b k *((i:ℝ)-j)
  let W (s : Fin h → ℝ) := ∏ k, ‖transform μ (s k)‖^2
  have bound := integrate_many (L:=(N:ℝ)*(1/4)-(N:ℝ)*(1/2)) (N:=N) law p q
    Finset.univ (fun _ _ => 1) (fun _ _ => 1/2)
    (by
      intro x u hx hu
      simpa only [mul_one,mul_comm (1/2:ℂ),p,q] using sub_le_iff_le_add.mpr
        (valid x u (fun k => hx k (Finset.mem_univ k)) (fun k => hu k (Finset.mem_univ k))))
  change (N:ℝ)*(1/4)-(N:ℝ)*(1/2) ≤ (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
    ((W (p i j):ℂ) * 1 - (W (q i j):ℂ) * (1/2))).re at bound
  have re (x y : ℝ) : ((x:ℂ) * 1 - (y:ℂ) * (1/2)).re = x - 1/2*y := by
    simp
    ring
  simp only [Complex.re_sum, re] at bound
  simp only [Finset.sum_sub_distrib, ← Finset.mul_sum] at bound
  have diag : (N:ℝ) ≤ ∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N, W (q i j) := by
    calc
      _ = ∑ _ ∈ Finset.range N, (1:ℝ) := by simp
      _ ≤ _ := Finset.sum_le_sum fun i hi => by
        have one : (1:ℝ) = W (q i i) := by simp [q,W,transform,tone,Measure.real]
        exact one.trans_le (Finset.single_le_sum (f := fun j => W (q i j))
          (fun j _ => Finset.prod_nonneg (fun _ _ => sq_nonneg _)) hi)
  change (N:ℝ)/4 ≤ ∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N, W (p i j)
  linarith only [bound,diag]

#print axioms receiver_average
end
end Crease.Balance
