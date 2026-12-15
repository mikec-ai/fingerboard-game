import SourceProduct

/-!
A uniform projected converse. The empirical profile, the lane set, and
the approximating plan may all depend on the realized source words.
Only the enclosing sets and cardinality bounds are fixed in advance.
Units throughout are nats per lane length.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
noncomputable section

variable {ι : Type} [Fintype ι] {T : ℕ → Type}

/-- The number of possible profiles costs o(n) nats. -/
def SmallProfiles (types : (n : ℕ) → Finset (T n)) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ((types n).card : ℝ) ≤ exp (ε*n)

section
variable {types : (n : ℕ) → Finset (T n)}

private theorem rare_profiles (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (small : SmallProfiles types) (G : Finset ι)
    (D : (n : ℕ) → T n → Finset (G → Word n))
    (r : (n : ℕ) → T n → ℝ)
    (hc : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((D n t).card : ℝ) ≤ exp ((r n t + ε)*n))
    (δ : ℝ) (pos : 0 < δ) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ t ∈ types n,
      (fun i : G => pref n (x i)) ∈ D n t → ∑ i ∈ G, rate (μ i) ≤ r n t + δ := by
  classical
  let H := ∑ i ∈ G, rate (μ i)
  let bad (n : ℕ) := (types n).filter fun t => r n t + δ < H
  let union (n : ℕ) := (bad n).biUnion (D n)
  have count : ∀ᶠ n in atTop, ((union n).card : ℝ) ≤ exp ((H - δ/2)*n) := by
    have εpos : 0 < δ/4 := by positivity
    filter_upwards [small (δ/4) εpos,hc (δ/4) εpos] with n few cap
    have major (t : T n) (ht : t ∈ bad n) :
        ((D n t).card : ℝ) ≤ exp ((H - 3*δ/4)*n) := by
      obtain ⟨mem,lt⟩ := mem_filter.mp ht
      apply (cap t mem).trans
      exact exp_le_exp.mpr (mul_le_mul_of_nonneg_right (by linarith) (by positivity))
    have upper : (union n).card ≤ ∑ t ∈ bad n, (D n t).card := card_biUnion_le
    apply (Nat.cast_le.mpr upper : ((union n).card : ℝ) ≤ _).trans
    rw [Nat.cast_sum]
    apply (sum_le_sum major).trans
    rw [sum_const,nsmul_eq_mul]
    have coord : ((bad n).card : ℝ) ≤ exp (δ/4*n) :=
      (Nat.cast_le.mpr (card_filter_le _ _)).trans few
    apply (mul_le_mul_of_nonneg_right coord (exp_pos _).le).trans
    rw [← exp_add,show δ/4*n+(H-3*δ/4)*n=(H-δ/2)*n by ring]
  have gap : H - δ/2 < H := by linarith
  filter_upwards [projected_dictionary_lower μ hμ G union gap count] with x avoid
  filter_upwards [avoid] with n miss t ht hit
  exact le_of_not_gt fun lt => miss (mem_biUnion.mpr ⟨t,mem_filter.mpr ⟨ht,lt⟩,hit⟩)

/-- Every profile containing the realized projection eventually costs at
least the sum of projected rates, with arbitrarily small slack. -/
theorem profile_dictionary_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (small : SmallProfiles types) (G : Finset ι)
    (D : (n : ℕ) → T n → Finset (G → Word n))
    (r : (n : ℕ) → T n → ℝ)
    (hc : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((D n t).card : ℝ) ≤ exp ((r n t + ε)*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (fun i : G => pref n (x i)) ∈ D n t → ∑ i ∈ G, rate (μ i) ≤ r n t + δ := by
  have steps := ae_all_iff.mpr fun k : ℕ =>
    rare_profiles μ hμ small G D r hc (1/(k+1 : ℝ)) (by positivity)
  filter_upwards [steps] with x all δ pos
  obtain ⟨k,lt⟩ := exists_nat_one_div_lt pos
  filter_upwards [all k] with n lo t ht hit
  exact (lo t ht hit).trans (add_le_add_left lt.le _)

variable [DecidableEq ι]

/-- A projected description has a budget after deducting required load
outside G. Each description allows some residual uncertainty on G. -/
def projectedCost (budget : ℝ) (load uncertainty : ι → ℝ) (G : Finset ι) : ℝ :=
  budget - (∑ i ∈ univ \ G, load i) + ∑ i ∈ G, uncertainty i

private theorem choose_lanes (h b u : ι → ℝ) (cost δ : ℝ)
    (he : ∀ G : Finset ι, (∑ i ∈ G, h i) ≤ projectedCost cost b u G + δ) :
    ∑ i, max (h i - u i) (b i) ≤ cost + δ := by
  classical
  let G := univ.filter (fun i => b i ≤ h i - u i)
  have yes : ∑ i ∈ G, max (h i - u i) (b i) = (∑ i ∈ G, h i) - ∑ i ∈ G, u i := by
    rw [← sum_sub_distrib]
    exact sum_congr rfl fun i hi => max_eq_left (mem_filter.mp hi).2
  have no : ∑ i ∈ univ \ G, max (h i - u i) (b i) = ∑ i ∈ univ \ G, b i := by
    apply sum_congr rfl
    intro i hi
    apply max_eq_right
    exact le_of_not_ge fun ge => (mem_sdiff.mp hi).2 (mem_filter.mpr ⟨mem_univ _,ge⟩)
  rw [← sum_sdiff (subset_univ G),yes,no]
  have cut := he G
  unfold projectedCost at cut
  linarith

/-- The assembly and relay lower bound once every subset has the required
projected count. Neither the words nor the choice of retained lanes need
to be fixed in advance. -/
theorem all_projections_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (small : SmallProfiles types)
    (D : (G : Finset ι) → (n : ℕ) → T n → Finset (G → Word n))
    (budget : (n : ℕ) → T n → ℝ) (load uncertainty : (n : ℕ) → T n → ι → ℝ)
    (hc : ∀ G : Finset ι, ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((D G n t).card : ℝ) ≤ exp ((projectedCost (budget n t) (load n t) (uncertainty n t) G + ε)*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (∀ G : Finset ι, (fun i : G => pref n (x i)) ∈ D G n t) →
      ∑ i, max (rate (μ i) - uncertainty n t i) (load n t i) ≤ budget n t + δ := by
  have steps := ae_all_iff.mpr fun G : Finset ι =>
    profile_dictionary_lower μ hμ small G (D G)
      (fun n t => projectedCost (budget n t) (load n t) (uncertainty n t) G) (hc G)
  filter_upwards [steps] with x all δ pos
  filter_upwards [Filter.eventually_all.mpr (fun G => all G δ pos)] with n lower t ht h
  exact choose_lanes (fun i => rate (μ i)) _ _ _ _ fun G => lower G t ht (h G)

end
#print axioms profile_dictionary_lower
#print axioms all_projections_lower

end
end Crease.Entropy.Breadth
