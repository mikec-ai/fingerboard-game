import SourceProduct

/-!
From a finite codebook to an almost-sure lower bound on the native price.
The coefficient u measures the number of log n nats paid by one step.
The machine can work only on a sparse set of admissible lengths.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
noncomputable section

theorem log_linear_cap {c d : ℝ} (dc : 0 < d) :
    ∀ᶠ n : ℕ in atTop, c * log n < d * n := by
  have h : Tendsto (fun n : ℕ => c * log n / n) atTop (nhds 0) := by
    simpa [Function.comp_def,← mul_div_assoc] using
      (tendsto_const_nhds (x:=c)).mul
       ((tendsto_pow_log_div_mul_add_atTop 1 0 1 one_ne_zero).comp
          tendsto_natCast_atTop_atTop)
  filter_upwards [h.eventually_lt_const dc,eventually_ge_atTop 1] with n sm hn
  exact (div_lt_iff₀ (by positivity : 0 < (n:ℝ))).mp sm

/-- Fixed multiplicative slack in the alphabet and a polynomial in the
length cost an arbitrarily small number of extra nats per symbol. -/
theorem code_slack {a b u A : ℝ} (ha : 0 ≤ a) (gap : a < b)
    (pu : 0 < u) (pA : 0 < A) :
    ∀ᶠ n : ℕ in atTop, ∀ g : ℕ, (g:ℝ)*(u*log n) ≤ a*n →
      g + 2 ≤ n ∧ (g:ℝ)*(u*log n + A) + A*log n ≤ b*n := by
  let δ := (b-a)/2
  have pos : 0 < δ := by unfold δ; linarith
  have large := Tendsto.const_mul_atTop pu (tendsto_log_atTop.comp
    (tendsto_natCast_atTop_atTop (R:=ℝ)))
  filter_upwards [large.eventually_ge_atTop (2*a+1),large.eventually_ge_atTop (a*A/δ),
    log_linear_cap (c:=A) pos,eventually_ge_atTop 4] with n first second tail hn g paid
  change 2*a + 1 ≤ u*log n at first
  change a*A/δ ≤ u*log n at second
  have lg : 0 < u*log n := by linarith
  have np : (4:ℝ) ≤ n := by exact_mod_cast hn
  constructor
  · have short : (g:ℝ)*2 ≤ n := by
      apply le_of_mul_le_mul_right _ lg
      linarith [mul_le_mul_of_nonneg_right first (by positivity : 0 ≤ (n:ℝ))]
    have hg : (g:ℝ)+2 ≤ n := by linarith
    exact_mod_cast hg
  · have loss : (g:ℝ)*A ≤ δ*n := by
      apply le_of_mul_le_mul_right _ lg
      have cmp := (div_le_iff₀ pos).mp second
      linarith [mul_le_mul_of_nonneg_right cmp (by positivity : 0 ≤ (n:ℝ)),
        mul_le_mul_of_nonneg_right paid pA.le]
    dsimp [δ] at tail loss
    linarith

variable (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (P : (n : ℕ) → ℕ → Word n → Prop) {u A : ℝ}
    (pu : 0 < u) (pA : 0 < A)
    (count : ∀ᶠ n in atTop, ∀ g : ℕ, g+2 ≤ n → ∀ D : Finset (Word n),
      (∀ w ∈ D, ∃ k ≤ g, P n k w) →
      (D.card : ℝ) ≤ exp (g*(u*log n + A) + A*log n))

include hμ pu pA count in
private theorem threshold {a : ℝ} (lt : a < rate μ) :
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∀ g : ℕ, P n g (pref n x) → a*n < g*(u*log n) := by
  classical
  rcases lt_or_ge a 0 with neg|nonneg
  · refine Eventually.of_forall fun x => ?_
    filter_upwards [eventually_ge_atTop 1] with n hn g _
    exact lt_of_lt_of_le (mul_neg_of_neg_of_pos neg (by positivity))
      (mul_nonneg (by positivity) (mul_nonneg pu.le (log_nonneg (by exact_mod_cast hn))))
  obtain ⟨b,gt,hb⟩ := exists_between lt
  let G (n : ℕ) := ⌊a*n/(u*log n)⌋₊
  let D (n : ℕ) := univ.filter (fun w => ∃ k ≤ G n, P n k w)
  have card : ∀ᶠ n in atTop, ((D n).card : ℝ) ≤ exp (b*n) := by
    filter_upwards [count,code_slack nonneg gt pu pA,eventually_ge_atTop 2] with n cap step hn
    have pos : 0 < u*log n := mul_pos pu (log_pos (by exact_mod_cast hn))
    have paid : (G n:ℝ)*(u*log n) ≤ a*n :=
      (le_div_iff₀ pos).mp (Nat.floor_le (div_nonneg (by positivity) pos.le))
    obtain ⟨s,c⟩ := step _ paid
    exact (cap _ s (D n) (fun _ m => (mem_filter.mp m).2)).trans (exp_le_exp.mpr c)
  filter_upwards [dictionary_lower μ hμ D b (nonneg.trans gt.le) hb card] with x avoid
  filter_upwards [avoid,eventually_ge_atTop 2] with n miss hn g found
  have pos : 0 < u*log n := mul_pos pu (log_pos (by exact_mod_cast hn))
  exact lt_of_not_ge fun cheap =>
    miss (mem_filter.mpr ⟨mem_univ _,g,Nat.le_floor ((le_div_iff₀ pos).mpr cheap),found⟩)

include hμ pu pA count in
/-- Simultaneous for all real thresholds, all late admissible lengths and
all executions on the observed word. No growth rate is assumed for the
number of steps in advance. -/
theorem native_information :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < rate μ → ∀ᶠ n : ℕ in atTop, ∀ g : ℕ,
      P n g (pref n x) → a*n < g*(u*log n) := by
  have steps := ae_all_iff.mpr fun k : ℕ => threshold μ hμ P pu pA count
    (a:=rate μ - 1/(k+1:ℝ)) (sub_lt_self _ (by positivity))
  filter_upwards [steps] with x all a lt
  obtain ⟨k,sm⟩ := exists_nat_one_div_lt (sub_pos.mpr lt)
  filter_upwards [all k] with n high g out
  exact lt_of_le_of_lt (mul_le_mul_of_nonneg_right (by linarith) (by positivity)) (high g out)

#print axioms native_information
end
end Crease.Entropy.Breadth
