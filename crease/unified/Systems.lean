import Transfer
import PrimeRate

/-! The compact carrier attains the limsup of the actual finite maxima.
A family is indexed by J. The equations of one system, indexed by R j,
are imposed simultaneously on a tuple with positions I j. -/
namespace Crease.Transfer
open MeasureTheory Filter Topology Finset
noncomputable section

theorem point_carrier : SalemCarrier {0} 0 := by
  refine ⟨isCompact_singleton, Set.singleton_subset_iff.mpr ⟨le_rfl, zero_le_one⟩,
    by simp, Measure.dirac 0, inferInstance, by simp, ?_, ?_⟩
  · intro x hx r hr
    rw [Set.mem_singleton_iff] at hx
    subst x
    simp [Measure.dirac_apply_of_mem, Metric.mem_ball_self hr]
  · exact fun _ hs h => (not_lt_of_ge hs h).elim

/-- All matrix tests implied by one finite predicate transfer at once. -/
theorem predicate_transfer {good : Set ℝ → Prop} (single : good {0}) (c : ℕ) (hc : 2 ≤ c) :
    ∃ E, SalemCarrier E (alphabetExponent good) ∧
      ∀ {R I : Type} [Fintype I] (A : R → I → ℝ), (∀ r, (∑ i, |A r i|) < c) →
        (∀ S : Set ℝ, (∀ x ∈ S, ∃ z : ℤ, (z:ℝ) = x) → good S → UnitGap A S) →
        OnlyBalanced A E := by
  obtain ⟨low,cap⟩ := alphabet_exponent_range single
  rcases low.eq_or_lt with zero|positive
  · refine ⟨{0}, zero ▸ point_carrier, ?_⟩
    intro R I _ A _ imply
    exact (imply {0} (by simp) single).exact_solutions
  obtain ⟨K,w,S,hk,hw,letters,intg,large,rate,ok⟩ := alphabet_sequence single positive
  obtain ⟨E,law,works⟩ := alphabet_transfer S hk hc hw letters intg positive cap large rate
  refine ⟨E,law,?_⟩
  intro R I _ A bound imply
  apply works A bound
  intro n
  refine imply _ ?_ (ok n)
  rintro _ ⟨i,rfl⟩
  exact intg n i

theorem singleton_gap {R I : Type} [Fintype I] {A : R → I → ℝ}
    (invariant : ∀ r, ∑ i, A r i = 0) : UnitGap A {0} := by
  intro x mem _ r v
  have hx : ∀ i, x i = 0 := fun i => mem i
  by_cases h : v = 0
  · simpa [hx,h] using invariant r
  · simp [hx,Ne.symm h]

variable {J : Type} {R I : J → Type} [∀ j, Fintype (I j)]

/-- Real coefficients require a unit residual gap in each alphabet.
No cardinality restriction on the family is needed with a common margin. -/
theorem real_systems (A : ∀ j, R j → I j → ℝ)
    (invariant : ∀ j r, ∑ i, A j r i = 0)
    {c : ℕ} (hc : 2 ≤ c) (margin : ∀ j r, (∑ i, |A j r i|) < c) :
    ∃ E, SalemCarrier E (alphabetExponent (fun S => ∀ j, UnitGap (A j) S)) ∧
      ∀ j, OnlyBalanced (A j) E := by
  obtain ⟨E,law,works⟩ := predicate_transfer (good := fun S => ∀ j, UnitGap (A j) S)
    (fun j => singleton_gap (invariant j)) c hc
  exact ⟨E,law,fun j => works _ (margin j) fun _ _ all => all j⟩

/-- A finite list of integer systems. The same exact avoidance predicate
defines both the integer maximum and the constraint on the compact set. -/
theorem integer_systems [Fintype J] [∀ j, Fintype (R j)]
    (Z : ∀ j, R j → I j → ℤ) (invariant : ∀ j r, ∑ i, Z j r i = 0) :
    let A := fun j r i => (Z j r i : ℝ)
    ∃ E, SalemCarrier E (alphabetExponent (fun S => ∀ j, OnlyBalanced (A j) S)) ∧
      ∀ j, OnlyBalanced (A j) E := by
  let A := fun j r i => (Z j r i : ℝ)
  let W := fun j r => ∑ i, |A j r i|
  have nn (j r) : 0 ≤ W j r := sum_nonneg fun _ _ => abs_nonneg _
  obtain ⟨c,big⟩ := exists_nat_gt (max (2:ℝ) (∑ j, ∑ r, W j r))
  obtain ⟨lo,hi⟩ := max_lt_iff.mp big
  have margin (j r) : W j r < c :=
    lt_of_le_of_lt ((single_le_sum (fun i _ => nn j i) (mem_univ r)).trans
      (single_le_sum (f:=fun i => ∑ t, W i t) (fun i _ => sum_nonneg fun t _ => nn i t) (mem_univ j))) hi
  have single (j) : OnlyBalanced (A j) {0} :=
    (singleton_gap (A:=A j) (fun r => by dsimp only [A]; exact_mod_cast invariant j r)).exact_solutions
  obtain ⟨E,law,works⟩ := predicate_transfer (good:=fun S => ∀ j, OnlyBalanced (A j) S)
    single c (by exact_mod_cast lo.le)
  exact ⟨E,law,fun j => works _ (margin j) fun S lat all =>
    (integer_gap_iff (Z j) lat).mpr (all j)⟩

#print axioms real_systems
#print axioms integer_systems
end
end Crease.Transfer
