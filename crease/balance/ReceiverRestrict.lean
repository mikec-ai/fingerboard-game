import ReceiverAverage
import ReceiverRows
import ReceiverSubmeasure

/-! Concentration on a compact subset preserves even sampling summability.
Use positivity of an entire Fejér sum under successive integrations,
since single Fourier coefficients need not decrease on restriction. -/
namespace Crease.Balance
open MeasureTheory Filter
open scoped ComplexConjugate
noncomputable section

private noncomputable def tableSum (N : ℕ) (b : ℝ) (c : ℕ → ℕ → ℂ) (x : ℝ) : ℂ :=
  ∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N, tone (b*((i:ℝ)-j)) x * c i j

/-- The unit coefficient table gives a nonnegative kernel at every x. -/
private theorem table_positive (N : ℕ) (b x : ℝ) :
    0 ≤ (tableSum N b (fun _ _ => 1) x).re := by
  let S := ∑ i ∈ Finset.range N, tone (b*i) x
  have eq : tableSum N b (fun _ _ => 1) x = S * conj S := by
    unfold S tableSum
    rw [map_sum, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    unfold tone
    rw [mul_one, ← Complex.exp_conj, map_mul, Complex.conj_ofReal, Complex.conj_I,
      ← Complex.exp_add]
    congr 1
    push_cast
    ring
  rw [eq, Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.ofReal_re]
  exact sq_nonneg _

private noncomputable def stepTable (μ : Measure ℝ) (s b : ℝ) (c : ℕ → ℕ → ℂ) (i j : ℕ) :=
  transform μ (s*(b*((i:ℝ)-j))) * c i j

private theorem table_integral (μ : Measure ℝ) [IsFiniteMeasure μ] (N : ℕ)
    (s b : ℝ) (c : ℕ → ℕ → ℂ) (x : ℝ) :
    Integrable (fun y => (tableSum N b c (x+s*y)).re) μ ∧
      (∫ y, (tableSum N b c (x+s*y)).re ∂μ) = (tableSum N b (stepTable μ s b c) x).re := by
  let f (i j : ℕ) (y : ℝ) := tone (b*((i:ℝ)-j)) (x+s*y) * c i j
  have split (i j : ℕ) : f i j =
      fun y => tone (s*(b*((i:ℝ)-j))) y * (tone (b*((i:ℝ)-j)) x * c i j) := by
    funext y
    unfold f
    rw [← mul_assoc]
    unfold tone
    rw [← Complex.exp_add]
    congr 2
    push_cast
    ring
  have ok (i j : ℕ) : Integrable (f i j) μ := by
    rw [split]
    apply Integrable.mul_const
    exact (integrable_const (1:ℝ)).mono' (tone_continuous _).aestronglyMeasurable
      (Eventually.of_forall fun _ => (tone_norm _ _).le)
  have row (i : ℕ) : Integrable (fun y => ∑ j ∈ Finset.range N, f i j y) μ :=
    integrable_finset_sum _ fun _ _ => ok i _
  have all : Integrable (fun y => tableSum N b c (x+s*y)) μ :=
    integrable_finset_sum _ fun _ _ => row _
  refine ⟨all.re, ?_⟩
  have h := integral_re all
  simp only [RCLike.re_to_complex] at h
  rw [h]
  congr 1
  change (∫ y, ∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N, f i j y ∂μ) = _
  rw [integral_finset_sum _ (fun i _ => row i)]
  unfold tableSum
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [integral_finset_sum _ (fun j _ => ok i j)]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [split, integral_mul_const, mul_left_comm]
  rfl

variable {μ ν : Measure ℝ} [IsFiniteMeasure μ] [IsFiniteMeasure ν] {N : ℕ} {b : ℝ}

/-- A common translation and integration against ordered measures
preserves positivity and the pointwise comparison. -/
private theorem step_compare (sub : ν ≤ μ) (s : ℝ)
    {c d : ℕ → ℕ → ℂ}
    (rel : ∀ x, 0 ≤ (tableSum N b c x).re ∧ (tableSum N b c x).re ≤ (tableSum N b d x).re)
    (x : ℝ) :
    0 ≤ (tableSum N b (stepTable ν s b c) x).re ∧
    (tableSum N b (stepTable ν s b c) x).re ≤ (tableSum N b (stepTable μ s b d) x).re := by
  rw [← (table_integral ν N s b c x).2, ← (table_integral μ N s b d x).2]
  have pos (y : ℝ) := (rel (x+s*y)).1
  refine ⟨integral_nonneg pos, ?_⟩
  exact (integral_mono_measure sub (Eventually.of_forall pos)
    (table_integral μ N s b c x).1).trans
    (integral_mono (table_integral μ N s b c x).1 (table_integral μ N s b d x).1
      (fun y => (rel (x+s*y)).2))

private noncomputable def powerTable (μ : Measure ℝ) (b : ℝ) (h i j : ℕ) : ℂ :=
  ((‖transform μ (b*((i:ℝ)-j))‖^(2*h):ℝ):ℂ)

private theorem power_step (μ : Measure ℝ) (b : ℝ) (h : ℕ) :
    powerTable μ b (h+1) =
      stepTable μ 1 b (stepTable μ (-1) b (powerTable μ b h)) := by
  funext i j
  simp only [powerTable,stepTable,one_mul,neg_one_mul,transform_flip, Complex.ofReal_pow]
  rw [← mul_assoc (transform μ _), Complex.mul_conj', mul_add, mul_one, add_comm, pow_add]

private theorem power_compare (sub : ν ≤ μ) (N : ℕ) (b : ℝ) (h : ℕ) :
    ∀ x, 0 ≤ (tableSum N b (powerTable ν b h) x).re ∧
      (tableSum N b (powerTable ν b h) x).re ≤ (tableSum N b (powerTable μ b h) x).re := by
  induction h with
  | zero =>
    intro x
    have init (ρ : Measure ℝ) : powerTable ρ b 0 = fun _ _ => 1 := by
      funext i j
      simp [powerTable]
    rw [init, init]
    exact ⟨table_positive N b x, le_rfl⟩
  | succ h ih =>
    rw [power_step, power_step μ]
    exact step_compare sub 1 (step_compare sub (-1) ih)

theorem restricted_fejer (sub : ν ≤ μ) (b : ℝ) (h N : ℕ) :
    (∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      ‖transform ν (b*(((i:ℤ)-j:ℤ):ℝ))‖^(2*h)) ≤
    ∑ i ∈ Finset.range N, ∑ j ∈ Finset.range N,
      ‖transform μ (b*(((i:ℤ)-j:ℤ):ℝ))‖^(2*h) := by
  have zero (b : ℝ) : tone b 0 = 1 := by simp [tone]
  simpa only [tableSum, powerTable, zero, one_mul, Complex.re_sum, Complex.ofReal_re,
    Int.cast_sub, Int.cast_natCast] using (power_compare sub N b h 0).2

/-- Every positive Borel carrier contains a compact carrier for a law
with the same summable sampling powers at each nonzero spacing. -/
theorem restrict_powers {h : ℕ} (_hh : 2 ≤ h) {μ : Measure ℝ} (prob : IsProbabilityMeasure μ)
    {E : Set ℝ} (hE : MeasurableSet E) (mass : μ E ≠ 0)
    (powers : ∀ b : ℝ, b ≠ 0 →
      Summable fun k : ℤ => ‖transform μ (b*(k:ℝ))‖^(2*h)) :
    ∃ K ⊆ E, ∃ ν : Measure ℝ, IsCompact K ∧ (IsProbabilityMeasure ν ∧ ν Kᶜ = 0) ∧
      ∀ b : ℝ, b ≠ 0 → Summable fun k : ℤ => ‖transform ν (b*(k:ℝ))‖^(2*h) := by
  haveI : IsProbabilityMeasure μ := prob
  refine compact_powers prob hE mass ?_
  intro K b hb
  exact fejer_domination (fun _ => by positivity) (fun _ => by positivity)
    (powers b hb) (restricted_fejer Measure.restrict_le_self b h)

#print axioms restricted_fejer
#print axioms restrict_powers
end
end Crease.Balance
