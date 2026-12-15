import TagSelection
import Mesh
import GridBudget

/-! One table handles every real frequency and all subcritical powers.
The inputs are the dependence on a single row, continuity in the table,
and uniform bounds in the frequency variable. -/
namespace Crease.Transfer
open Filter Topology Finset

theorem subcritical_table {M L : ℕ → ℕ} {D : ℝ}
    (positive : 0 < D) (cap : D ≤ 1)
    (hM : ∀ n, 0 < M n) (hL : ∀ n, 0 < L n) (large : Tendsto M atTop atTop)
    (rate : Tendsto (fun n => Real.log (∏ i ∈ range n, L i : ℕ) /
      Real.log (∏ i ∈ range n, M i : ℕ)) atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (M n) / Real.log (∏ i ∈ range n, M i : ℕ))
      atTop (𝓝 0))
    (F : GridTable L (rowSites M) id → ℝ → ℂ)
    (cont : ∀ ξ, Continuous (fun t => F t ξ))
    (form : ∀ ξ n, 0 < n → HasRowForm (fun t => F t ξ) n (rowAngle M n ξ))
    (bound : ∀ t ξ, ‖F t ξ‖ ≤ 1)
    (lip : ∀ t x y, ‖F t x - F t y‖ ≤ (2*Real.pi)*|x-y|) :
    ∃ t, ∀ s : ℝ, 0 ≤ s → s < D → ∃ C : ℝ, ∀ ξ : ℝ, ‖F t ξ‖ ≤ C / (max 1 |ξ|)^(s/2) := by
  obtain ⟨p,_,inside,cofinal⟩ := exists_seq_strictMono_tendsto' positive
  obtain ⟨t,all⟩ := mesh_table positive hM hL large rate lag F cont form p
    (fun i => (inside i).2) meshSize mesh mesh_bounds (fun A => summable_grid A meshSize mesh_card)
  refine ⟨t, fun s hs hsD => ?_⟩
  obtain ⟨i,hi⟩ := (cofinal.eventually (lt_mem_nhds hsD)).exists
  apply mesh_decay hs (hsD.le.trans cap) (bound t) (lip t)
  filter_upwards [all i, eventually_ge_atTop 1] with n hn one
  exact fun a ha => (hn a ha).trans (Real.rpow_le_rpow_of_exponent_le
    (Nat.one_le_cast.mpr one) (by linarith only [hi]))

#print axioms subcritical_table
end Crease.Transfer
