import PoolCompact

/-!
Attain the fixed-width optima. With positive distortion allowance,
a slight mixture with the identity leaves room for rounding and boundary
errors while keeping the same prescribed source marginal in every lane.
-/
noncomputable section
namespace Crease.Law.Pool
open Filter Finset Topology
variable {d k : ℕ} {P : Fin d → Source k} {c D : ℝ}

lemma Approaches.target {Q : ℕ → Fin d → Source k} {J : ∀ n, Choices (Q n)} {L : Choices P}
    (h : Approaches J L) (pool : Bool) (c : ℝ) :
    Tendsto (fun n => Pool.target pool c (J n)) atTop (𝓝 (Pool.target pool c L)) :=
  objective_limit pool (f := fun n => Pool.bits (J n)) (g := fun n => quota c (J n))
    (h.bits) (h.load c)

private def step (n : ℕ) : ℝ := 1 / ((n:ℝ)+1)
private lemma step_pos (n : ℕ) : 0 < step n := by unfold step; positivity
private lemma left_nn (n : ℕ) : 0 ≤ 1 - step n :=
  sub_nonneg.mpr (div_le_one_of_le₀ (le_add_of_nonneg_left (Nat.cast_nonneg _)) (by positivity))
private lemma step_zero : Tendsto step atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat

theorem attained (pool : Bool) (P : Fin d → Source k) (c : ℝ) (hD : 0 ≤ D) :
    ∃ J : Choices P, loss J ≤ D ∧ target pool c J = price pool P c D := by
  have inst := feasible_exists P hD
  have near (n : ℕ) : ∃ J : Feasible P D, target pool c J.val < price pool P c D + step n := by
    have lt : price pool P c D < price pool P c D + step n := lt_add_of_pos_right _ (step_pos n)
    obtain ⟨_,⟨J,rfl⟩,h⟩ := exists_lt_of_csInf_lt (Set.range_nonempty _) lt
    exact ⟨J,h⟩
  choose J hj using near
  obtain ⟨L,φ,hφ,conv⟩ := compact (P := P) (Q := fun _ => P) (fun n => (J n).val)
    (fun _ _ => tendsto_const_nhds)
  have feasible : loss L ≤ D := le_of_tendsto_of_tendsto conv.loss tendsto_const_nhds
    (Eventually.of_forall fun n => (J (φ n)).property)
  have cost : target pool c L ≤ price pool P c D + 0 :=
    le_of_tendsto_of_tendsto (conv.target pool c)
      ((step_zero.comp hφ.tendsto_atTop).const_add (price pool P c D))
      (Eventually.of_forall fun n => (hj (φ n)).le)
  rw [add_zero] at cost
  exact ⟨L,feasible,le_antisymm cost
    (best_le (fun Z : Feasible P D => target_nn pool Z.val c) ⟨L,feasible⟩)⟩

private def lighten (J : Choices P) (n : ℕ) : Choices P := fun i => {
  p := fun x y => (1-step n)*(J i).p x y + step n * (diagonal (P i)).p x y
  nn := fun x y => add_nonneg (mul_nonneg (left_nn n) ((J i).nn x y))
    (mul_nonneg (step_pos n).le ((diagonal (P i)).nn x y))
  rows := by
    intro x
    rw [sum_add_distrib,← mul_sum,← mul_sum,Joint.rows,Joint.rows]
    ring
}

private lemma lighten_limit (J : Choices P) : Approaches (lighten J) J := by
  intro i a b
  have h := (((step_zero.const_sub 1).mul_const ((J i).p a b))).add
    (step_zero.mul_const ((diagonal (P i)).p a b))
  simpa only [sub_zero,one_mul,zero_mul,add_zero] using h

private lemma reduced (J : Choices P) (n : ℕ) :
    loss (lighten J n) = (1 - step n) * loss J := by
  have err (i : Fin d) : distortion (lighten J n i) =
      (1 - step n) * distortion (J i) + step n * distortion (diagonal (P i)) := by
    simp only [distortion,lighten,mul_sum,←sum_add_distrib,add_mul,mul_assoc]
  rw [loss,loss,avg_scale]
  simp only [err,diagonal_distortion,mul_zero,add_zero,mul_div_assoc]

theorem strict_slack (pool : Bool) (P : Fin d → Source k) (hD : 0 < D)
    {a : ℝ} (ha : price pool P c D < a) :
    ∃ J : Choices P, loss J < D ∧ target pool c J < a := by
  obtain ⟨J,hj,h⟩ := attained pool P c hD.le
  obtain ⟨n,lt⟩ := (((lighten_limit J).target pool c).eventually_lt_const (h.trans_lt ha)).exists
  refine ⟨lighten J n,?_,lt⟩
  rw [reduced]
  exact (mul_le_mul_of_nonneg_left hj (left_nn n)).trans_lt
    (mul_lt_of_lt_one_left hD (sub_lt_self _ (step_pos n)))

#print axioms attained
#print axioms strict_slack


private lemma raise_avg {f : Fin d → ℝ} {a : ℝ} (hd : 1 ≤ d) (h : avg f < a) :
    ∃ g : Fin d → ℝ, (∀ i, f i < g i) ∧ avg g < a := by
  let δ := (a-avg f)/2
  have pd : 0 < δ := by unfold δ; linarith
  have c : avg (fun _ : Fin d => δ) = δ := by
    have p : (d:ℝ) ≠ 0 := by positivity
    simp only [avg,sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,mul_div_cancel_left₀ _ p]
  refine ⟨fun i => f i + δ,fun _ => lt_add_of_pos_right _ pd,?_⟩
  rw [avg_add f (fun _ => δ),c]
  unfold δ
  linarith

/-- Choose all lanes simultaneously, leaving room for local type
rounding and a single shared distortion allowance. Each r is measured
in bits per block and each E is measured in errors per symbol. -/
theorem rate_slack (X : Process d) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 < D)
    {a : ℝ} (ha : rateA (fun t => X (t+1)) c D < a) :
    ∃ k : ℕ, 0 < k ∧ ∃ (J : Choices (X k)) (r E : Fin d → ℝ),
      (∀ i, info (J i) < r i ∧ load (J i).out < c*r i ∧ distortion (J i) < E i*k) ∧
      avg E < D ∧ avg r < a*k := by
  obtain ⟨_,⟨t,rfl⟩,lt⟩ := exists_lt_of_csInf_lt (Set.range_nonempty _) ha
  let k := t+1
  have hk : 0 < k := Nat.succ_pos _
  have pk : (0:ℝ) < k := by positivity
  obtain ⟨J,hj,target_lt⟩ := strict_slack false (X k) (c:=c) hD lt
  have block : avg (fun i => max (info (J i)) (load (J i).out / c)) < a*k := by
    have l := mul_lt_mul_of_pos_left target_lt pk
    rw [target_total false J c hk,mul_comm (k:ℝ) a] at l
    exact l
  obtain ⟨r,hr,rb⟩ := raise_avg hd block
  obtain ⟨E,he,eb⟩ := raise_avg (f := fun i => distortion (J i) / k) hd hj
  refine ⟨k,hk,J,r,E,fun i => ?_,eb,rb⟩
  obtain ⟨h₁,h₂⟩ := max_lt_iff.mp (hr i)
  exact ⟨h₁,(div_lt_iff₀' hc).mp h₂,(div_lt_iff₀ pk).mp (he i)⟩

#print axioms rate_slack

/-- Convert a strict block price average into strict per-lane budgets
measured in bits per symbol. -/
theorem split_prices {a : ℝ} {r : Fin d → ℝ} (hd : 1 ≤ d) (hk : 0 < k) (hr : avg r < a*k) :
    ∃ b : Fin d → ℝ, (∀ i, r i < k*b i) ∧ avg b < a := by
  obtain ⟨g,hg,ga⟩ := raise_avg hd hr
  have pk : (0:ℝ) < k := by positivity
  refine ⟨fun i => g i / k,fun i => ?_,?_⟩
  · rw [mul_div_cancel₀ _ pk.ne']
    exact hg i
  apply (mul_lt_mul_left pk).mp
  rw [avg_scale, mul_comm (k:ℝ) a]
  simp only [mul_div_cancel₀ _ pk.ne']
  exact ga

#print axioms split_prices
end Crease.Law.Pool
