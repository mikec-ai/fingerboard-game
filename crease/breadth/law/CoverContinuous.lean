import CoverPool
import PoolCompact

/-! Uniform entrywise proximity to a fixed joint table controls all
three charges simultaneously, even as the input marginal changes. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Filter Topology
noncomputable section
variable {k : ℕ} {P : Pool.Source k}

theorem stable (J : Pool.Joint P) {ε : ℝ} (he : 0 < ε) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ {Q : Pool.Source k} (K : Pool.Joint Q),
      (∀ a b, |K.p a b - J.p a b| < δ) →
      Pool.info K ≤ Pool.info J + ε ∧ Pool.load K.out ≤ Pool.load J.out + ε ∧
      Pool.distortion K ≤ Pool.distortion J + ε := by
  by_contra fail
  let e := fun n : ℕ => 1 / ((n : ℝ) + 1)
  have ez : Tendsto e atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  have bad (n : ℕ) : ∃ Q : Pool.Source k, ∃ K : Pool.Joint Q,
      (∀ a b, |K.p a b - J.p a b| < e n) ∧
      ¬ (Pool.info K ≤ Pool.info J + ε ∧ Pool.load K.out ≤ Pool.load J.out + ε ∧
         Pool.distortion K ≤ Pool.distortion J + ε) := by
    by_contra safe
    apply fail
    refine ⟨e n, by unfold e; positivity, ?_⟩
    intro Q K h
    exact of_not_not fun hh => safe ⟨Q,K,h,hh⟩
  choose Q K close miss using bad
  have h : ∀ a b, Tendsto (fun n => (K n).p a b) atTop (𝓝 (J.p a b)) := by
    intro a b
    apply Metric.tendsto_nhds.mpr
    intro δ pos
    filter_upwards [ez.eventually_lt_const pos] with n small
    rw [Real.dist_eq]
    exact (close n a b).trans small
  have one := (Pool.info_limit (K:=K) (M:=J) h).eventually_lt_const (lt_add_of_pos_right _ he)
  have two := (Pool.load_limit (K:=K) (M:=J) h).eventually_lt_const (lt_add_of_pos_right _ he)
  have three := (Pool.distortion_limit (K:=K) (M:=J) h).eventually_lt_const (lt_add_of_pos_right _ he)
  obtain ⟨n,hn⟩ := (one.and (two.and three)).exists
  exact miss n ⟨hn.1.le,hn.2.1.le,hn.2.2.le⟩

#print axioms stable

end
end Crease.Entropy.Breadth.Cover
