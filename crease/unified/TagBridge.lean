import TagScale
import TagAngle
import MomentSelection

/-! Combine the row choice, angular cutoff and matched-index count.
The resulting bound concerns the actual cost in grid_table_selection. -/
namespace Crease.Transfer
open Filter Topology Finset

/-- Row n uses Q(n+1)² grid sites and n independent draws per site. -/
def rowSites (M : ℕ → ℕ) (n : ℕ) : ℕ := (∏ i ∈ range (n+1), M i)^2

/-- At stage zero no entry is used. The estimates below select a positive row. -/
noncomputable def rowAngle (M : ℕ → ℕ) (n : ℕ) (ξ : ℝ) : ℝ :=
  -2 * Real.pi * ξ /
    ((n:ℝ)^2 * (rowSites M n : ℝ) * (↑(∏ i ∈ range (n+1), M i : ℕ) : ℝ))

private theorem normalized_cost {L M : ℕ → ℕ} {n m : ℕ} {θ R s k : ℝ} (hr : 0 < R)
    (cancel : (4 / ((rowSites M n : ℝ) * |θ|))^n ≤ R ^ (-(k + m*s)))
    (count : (m.factorial:ℝ)^n / ((∏ i ∈ range n, L i : ℕ):ℝ)^m ≤ R ^ (-(k + m*s))) :
    gridCost L (rowSites M) id n m θ (R ^ (-s/2)) ≤ 2 * R ^ (-k) := by
  have mass : wordMass L n = ((∏ i ∈ range n, L i : ℕ):ℝ) := by
    rw [wordMass, Nat.cast_prod]
    exact Fin.prod_univ_eq_prod_range (fun i => (L i:ℝ)) n
  rw [gridCost, mass, div_le_iff₀ (pow_pos (Real.rpow_pos_of_pos hr _) _),
    ← Real.rpow_mul_natCast hr.le, mul_assoc, ← Real.rpow_add hr]
  rw [show -k + (-s/2) * ((2*m:ℕ):ℝ) = -(k + (m:ℝ) * s) by push_cast; ring, two_mul]
  exact add_le_add cancel count

/-- Every strict subcritical threshold admits the stated power of decay
for grid cost if m is sufficiently large. The selected row is uniform over
the entire annulus, including frequencies with arbitrary real coordinates. -/
theorem scheduled_grid_cost {M L : ℕ → ℕ} {D α s k : ℝ} {m : ℕ}
    (hm : 0 < m) (low : 1/2 < α) (high : α < 1) (target : k < (m:ℝ) * (D * α - s))
    (hM : ∀ n, 0 < M n) (hL : ∀ n, 0 < L n) (large : Tendsto M atTop atTop)
    (rate : Tendsto (fun n => Real.log (∏ i ∈ range n, L i : ℕ) /
      Real.log (∏ i ∈ range n, M i : ℕ)) atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (M n) / Real.log (∏ i ∈ range n, M i : ℕ))
      atTop (𝓝 0)) :
    ∃ j : ℝ → ℕ, Tendsto j atTop atTop ∧ ∀ᶠ R in atTop, 0 < j R ∧
      ∀ ξ : ℝ, R/2 ≤ |ξ| → |ξ| ≤ 3*R →
        0 < |rowAngle M (j R) ξ| ∧ (m:ℝ) * |rowAngle M (j R) ξ| ≤ 1/2 ∧
        gridCost L (rowSites M) id (j R) m (rowAngle M (j R) ξ) (R ^ (-s/2)) ≤ 2 * R ^ (-k) := by
  let P (n : ℕ) := ∏ i ∈ range n, L i
  let Q (n : ℕ) := ∏ i ∈ range n, M i
  have hp (n) : 0 < P n := prod_pos fun i _ => hL i
  have hq (n) : 0 < Q n := prod_pos fun i _ => hM i
  obtain ⟨j,steps,bracket,grid,pr,cost⟩ := frequency_schedule (P := P)
    (show 0 < α by linarith) hM large rate lag
  have lower : ∀ᶠ R in atTop, (1/2) * Real.log R ≤ Real.log (Q (j R + 1)) := by
    filter_upwards [grid.eventually (lt_mem_nhds low),
      Real.tendsto_log_atTop.eventually (eventually_gt_atTop 0)] with R h hr
    have next : Q (j R) ≤ Q (j R + 1) := by
      simp only [Q, prod_range_succ]
      exact Nat.le_mul_of_pos_right _ (hM _)
    exact ((lt_div_iff₀ hr).mp h).le.trans
      (Real.log_le_log (Nat.cast_pos.mpr (hq _)) (Nat.cast_le.mpr next))
  have cancel := grid_angle_decay (Q := fun R => Q (j R + 1)) hm high steps cost
    lower (bracket.mono fun _ h => h.1) (k + m*s)
  have count := matched_power (m := m) (β := k + m*s)
    (Nat.cast_pos.mpr (Nat.factorial_pos m)) hp pr cost (by linarith only [target])
  refine ⟨j,steps,?_⟩
  filter_upwards [cancel, count, eventually_gt_atTop 0] with R c h hr
  refine ⟨c.2.1,?_⟩
  intro ξ lo hi
  obtain ⟨nz,ok,decay⟩ := c.2.2 ξ lo hi
  exact ⟨nz,ok,normalized_cost hr decay h⟩

/-- A fixed moment order can pay for any desired polynomial test budget
at any strictly subcritical threshold, independently of the frequency. -/
theorem subcritical_grid_budget {M L : ℕ → ℕ} {D s : ℝ} (positive : 0 < D)
    (strict : s < D) (k : ℝ)
    (hM : ∀ n, 0 < M n) (hL : ∀ n, 0 < L n) (large : Tendsto M atTop atTop)
    (rate : Tendsto (fun n => Real.log (∏ i ∈ range n, L i : ℕ) /
      Real.log (∏ i ∈ range n, M i : ℕ)) atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (M n) / Real.log (∏ i ∈ range n, M i : ℕ))
      atTop (𝓝 0)) :
    ∃ m : ℕ, 0 < m ∧ ∃ j : ℝ → ℕ, Tendsto j atTop atTop ∧
      ∀ᶠ R in atTop, 0 < j R ∧ ∀ ξ : ℝ, R/2 ≤ |ξ| → |ξ| ≤ 3*R →
        0 < |rowAngle M (j R) ξ| ∧ (m:ℝ) * |rowAngle M (j R) ξ| ≤ 1/2 ∧
        gridCost L (rowSites M) id (j R) m (rowAngle M (j R) ξ) (R ^ (-s/2)) ≤ 2 * R ^ (-k) := by
  obtain ⟨α,lo,hi⟩ := exists_between (max_lt (by norm_num : (1:ℝ)/2 < 1)
    ((div_lt_one positive).mpr strict))
  have above := (div_lt_iff₀ positive).mp (max_lt_iff.mp lo).2
  have gain : 0 < D * α - s := by linarith only [above]
  obtain ⟨m,hm⟩ := exists_nat_gt (max 0 (k / (D * α - s)))
  have pos := Nat.cast_pos.mp (max_lt_iff.mp hm).1
  exact ⟨m,pos,scheduled_grid_cost pos (max_lt_iff.mp lo).1 hi
    ((div_lt_iff₀ gain).mp (max_lt_iff.mp hm).2) hM hL large rate lag⟩

#print axioms scheduled_grid_cost
#print axioms subcritical_grid_budget
end Crease.Transfer
