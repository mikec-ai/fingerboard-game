import TagBridge

/-! One finite table row controls all the frequencies in a mesh, and
one infinite table controls a countable family of target exponents. -/
namespace Crease.Transfer
open Filter Topology Finset

/-- Simultaneous mesh selection. The budget can move the start of each
family of tests arbitrarily far to the right. -/
theorem mesh_table {M L : ℕ → ℕ} {D : ℝ} (positive : 0 < D)
    (hM : ∀ n, 0 < M n) (hL : ∀ n, 0 < L n) (large : Tendsto M atTop atTop)
    (rate : Tendsto (fun n => Real.log (∏ i ∈ range n, L i : ℕ) /
      Real.log (∏ i ∈ range n, M i : ℕ)) atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (M n) / Real.log (∏ i ∈ range n, M i : ℕ))
      atTop (𝓝 0))
    (F : GridTable L (rowSites M) id → ℝ → ℂ)
    (cont : ∀ ξ, Continuous (fun t => F t ξ))
    (form : ∀ ξ n, 0 < n → HasRowForm (fun t => F t ξ) n (rowAngle M n ξ))
    (s : ℕ → ℝ) (strict : ∀ i, s i < D)
    (size : ℕ → ℕ) (mesh : ℕ → ℕ → ℝ)
    (annulus : ∀ᶠ n : ℕ in atTop, ∀ i < size n, (n:ℝ)/2 ≤ |mesh n i| ∧ |mesh n i| ≤ 3*n)
    (summable : ∀ A : ℕ → ℕ, ∃ cut : ℕ → ℕ, (∀ l, A l ≤ cut l) ∧
      ∀ u : Finset (ℕ × ℕ × ℕ), (∀ p ∈ u, cut p.1 ≤ p.2.1 ∧ p.2.2 < size p.2.1) →
        ∑ p ∈ u, 2 * (p.2.1:ℝ)^(-(7:ℝ)) < 1) :
    ∃ t, ∀ l, ∀ᶠ n : ℕ in atTop, ∀ i < size n, ‖F t (mesh n i)‖ ≤ (n:ℝ)^(-s l/2) := by
  choose m hm j _ tests using fun l =>
    subcritical_grid_budget positive (strict l) 7 hM hL large rate lag
  choose A after using fun l => eventually_atTop.mp
    ((eventually_gt_atTop (0:ℕ)).and (annulus.and
      (tendsto_natCast_atTop_atTop.eventually (tests l))))
  obtain ⟨cut,later,total⟩ := summable A
  let valid (p : ℕ × ℕ × ℕ) := cut p.1 ≤ p.2.1 ∧ p.2.2 < size p.2.1
  let J := Subtype valid
  let slot (p : J) := j p.val.1 p.val.2.1
  let order (p : J) := m p.val.1
  let ξ (p : J) := mesh p.val.2.1 p.val.2.2
  let angle (p : J) := rowAngle M (slot p) (ξ p)
  let target (p : J) := (p.val.2.1:ℝ)^(-s p.val.1/2)
  have ready (p : J) := after p.val.1 p.val.2.1 ((later _).trans p.property.1)
  have estimate (p : J) :
      0 < |angle p| ∧ (order p:ℝ)*|angle p| ≤ 1/2 ∧
      gridCost L (rowSites M) id (slot p) (order p) (angle p) (target p) ≤
        2 * (p.val.2.1:ℝ)^(-(7:ℝ)) := by
    obtain ⟨lo,hi⟩ := (ready p).2.1 p.val.2.2 p.property.2
    exact (ready p).2.2.2 (ξ p) lo hi
  have cost (u : Finset J) :
      ∑ p ∈ u, gridCost L (rowSites M) id (slot p) (order p) (angle p) (target p) < 1 := by
    have sum := total (u.map (Function.Embedding.subtype valid)) (by
      intro p hp
      obtain ⟨q,_,rfl⟩ := mem_map.mp hp
      exact q.property)
    rw [sum_map] at sum
    exact lt_of_le_of_lt (sum_le_sum fun p _ => (estimate p).2.2) sum
  have sites : ∀ n, 0 < rowSites M n :=
    fun n => pow_pos (prod_pos fun i _ => hM i) _
  obtain ⟨t,good⟩ := grid_table_selection (j := id) hL sites
    (fun p : J => fun t => F t (ξ p)) slot order angle target
    (fun p => cont _) (fun p => form _ _ (ready p).2.2.1)
    (fun p => hm _) (fun p => Real.rpow_pos_of_pos (Nat.cast_pos.mpr (ready p).1) _)
    (fun p => (estimate p).1) (fun p => (estimate p).2.1) cost
  refine ⟨t, fun l => ?_⟩
  filter_upwards [eventually_ge_atTop (cut l)] with n hn
  exact fun i hi => good ⟨(l,n,i),hn,hi⟩

#print axioms mesh_table
end Crease.Transfer
