import SourceEmpirical
import SourceConverse

/-!
Operational lossy converse. For fixed source laws, fixed c and total error
fraction D, every sufficiently long legal join or relay output within D
pays at least the optimized block price, up to arbitrarily small slack.
The statement is simultaneous over all outputs and prices. It makes no
claim about the existence of cheap approximations.
-/
namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset Law
open Law.Join (Prints)
noncomputable section
variable {d : ℕ} {u c D : ℝ}

private theorem eventual_cuts (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hd : 1 ≤ d) (pu : 0 < u)
    (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop)
    (bound : ∀ H : ℝ, 0 ≤ H → ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ y : Fin d → Word n,
      (∃ g : ℕ, g*(u*log ((d:ℝ)*n)) ≤ H*n ∧ R n g y) →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D*d*n →
      d*log 2*Pool.rateA (fun t => streams μ (t+1)) c D ≤ H) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < Pool.rateA (fun t => streams μ (t+1)) c D →
      ∀ᶠ n in atTop, ∀ y : Fin d → Word n, ∀ g : ℕ, R n g y →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D*d*n →
      a < g * (u * logb 2 ((d:ℝ)*n)) / ((d:ℝ)*n) := by
  let C := d*log 2*Pool.rateA (fun t => streams μ (t+1)) c D
  let H (j : ℕ) := max 0 (C - 1/(j+1:ℝ))
  have steps := ae_all_iff.mpr fun j : ℕ => bound (H j) (le_max_left _ _)
  filter_upwards [steps] with x all a lt
  have pd : (1:ℝ) ≤ d := by exact_mod_cast hd
  have dd : (0:ℝ) < d := by linarith
  have p : 0 < log 2 := log_pos (by norm_num)
  rcases lt_or_ge a 0 with neg|nn
  · filter_upwards [eventually_ge_atTop 1] with n hn y g out good
    have hl := log_nonneg (one_le_mul_of_one_le_of_one_le pd (by exact_mod_cast hn : (1:ℝ) ≤ n))
    rw [Real.logb]
    exact neg.trans_le (by positivity)
  have h : d*log 2*a < C := mul_lt_mul_of_pos_left lt (by positivity)
  obtain ⟨k,small⟩ := exists_nat_one_div_lt (sub_pos.mpr h)
  have cp : 0 < C := lt_of_le_of_lt (by positivity) h
  have gap : H k < C := max_lt cp (sub_lt_self _ (by positivity))
  have low : d*log 2*a ≤ H k := le_max_of_le_right (by linarith)
  filter_upwards [all k,eventually_ge_atTop 1] with n cut hn y g out good
  rw [lt_div_iff₀ (by positivity),Real.logb,← mul_div_assoc,← mul_div_assoc,lt_div_iff₀ p]
  apply lt_of_not_ge
  intro cheap
  have fee : (g:ℝ)*(u*log ((d:ℝ)*n)) ≤ H k*n := by
    linarith [mul_le_mul_of_nonneg_right low (Nat.cast_nonneg (α:=ℝ) n)]
  exact (not_le.mpr gap) (cut y ⟨g,fee,out⟩ good)


/-- The benchmark is in bits per input symbol, with no empirical table
or projection hypothesis remaining on the actual join machine. -/
theorem assembly_lossy_lower (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < Pool.rateA (fun t => streams μ (t+1)) c D →
      ∀ᶠ n in atTop, ∀ y : Fin d → Word n, ∀ g : ℕ, Prints (assemblyCap c (d*n)) g (assembled y) →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D*d*n →
      a < g * logb 2 ((d:ℝ)*n) / ((d:ℝ)*n) := by
  let R (n g : ℕ) (y : Fin d → Word n) := Prints (assemblyCap c (d*n)) g (assembled y)
  have cut := eventual_cuts (c:=c) (D:=D) μ hd zero_lt_one R (fun H hH =>
    lossy_lower μ hμ hd hD _ (fun hk => by
      simpa only [R,one_mul] using assembly_empirical μ hμ hd hc hH hk))
  simpa only [R,one_mul] using cut

/-- In the native relay machine only lane lengths n = r (d r) admit plans.
Half the total bit width is the side length in bits. The Hamming budget
is shared over all d lanes. -/
theorem relay_lossy_lower (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < Pool.rateA (fun t => streams μ (t+1)) c D →
      ∀ᶠ n in atTop, ∀ y : Fin d → Word n, ∀ g : ℕ, Relay.prints d c n g y →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D*d*n →
      a < g * ((1/2) * logb 2 ((d:ℝ)*n)) / ((d:ℝ)*n) := by
  exact eventual_cuts μ hd (by norm_num) (Relay.prints d c) (fun H hH =>
    lossy_lower μ hμ hd hD _ (fun hk => relay_empirical μ hμ hd hc hH hk))

#print axioms assembly_lossy_lower
#print axioms relay_lossy_lower
end
end Crease.Entropy.Breadth
