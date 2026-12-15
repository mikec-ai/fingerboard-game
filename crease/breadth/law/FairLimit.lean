import FairCost
import Mathlib.Tactic.LinearCombination

/-! Sharp asymptotics for the two different optimizations. No optimizer
existence hypothesis. In both expressions the tolerance is 1/2 − ε. -/
open Filter Real Topology Set
noncomputable section
namespace Crease.Law.Fair

private def upper (x : ℝ) :=
  max (K/(1-(x/K)^2) + (K^2*x/(1-K*x))/(1-(x^2/(1-K*x))^2)) K

private theorem upper_limit : Tendsto upper (𝓝[>] 0) (𝓝 K) := by
  have hk := K_pos.ne'
  have h : ContinuousAt upper 0 := by
    unfold upper
    fun_prop (disch:=simp [hk])
  have v : upper 0 = K := by simp [upper]
  exact v ▸ (show Tendsto upper (𝓝[>] 0) (𝓝 (upper 0)) from
    h.continuousWithinAt)

private theorem upper_price {x : ℝ} (hx : 0 < x) (hs : x < K)
    (hr : x^2 < 1-K*x) :
    joint (x^2) / x^3 ≤ upper x := by
  have hk := K_pos
  have ht : x^2 < K*x := by nlinarith
  have hp : 0 < x^2 := by positivity
  have hu := joint_le hp (show feasible (x^2) (K*x) (x^2) from ⟨le_rfl,ht.le,hr.le⟩)
  apply (div_le_iff₀ (by positivity : 0 < x^3)).mpr
  refine hu.trans ?_
  rw [upper, max_mul_of_nonneg _ _ (by positivity : 0 ≤ x^3)]
  apply max_le_max
  · refine (add_le_add (term_upper hp ht) (term_upper hp hr)).trans (le_of_eq ?_)
    rw [show x^2/(K*x) = x/K by field_simp; ring,
      show K^2*(x^2)^2/(K*x) = K*x^3 by field_simp; ring]
    ring
  · exact le_of_eq (by ring)

private lemma small : ∀ᶠ x : ℝ in 𝓝[>] 0, 0 < x ∧ x < K ∧ x^2 < 1-K*x ∧ x^2 < 1/2 := by
  have z : Tendsto (fun x : ℝ => x) (𝓝[>] (0:ℝ)) (𝓝 0) := nhdsWithin_le_nhds
  have a : Tendsto (fun x : ℝ => x^2) (𝓝[>] (0:ℝ)) (𝓝 0) := by simpa using z.pow 2
  have b : Tendsto (fun x : ℝ => x^2+K*x) (𝓝[>] (0:ℝ)) (𝓝 0) := by
    simpa using a.add (z.const_mul K)
  filter_upwards [self_mem_nhdsWithin, z.eventually_lt_const K_pos,
    a.eventually_lt_const (by norm_num : (0:ℝ) < 1/2), b.eventually_lt_const zero_lt_one]
    with x hx hk ha hb
  exact ⟨hx,hk,by linarith,ha⟩

private lemma square_limit : Tendsto (fun x : ℝ => joint (x^2)/x^3) (𝓝[>] 0) (𝓝 K) := by
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds upper_limit ?_ ?_
  · filter_upwards [small] with x hs
    obtain ⟨hx,_,_,h⟩ := hs
    have v := joint_ge (by positivity : 0 < x^2) h.le
    rw [sqrt_sq hx.le] at v
    apply (le_div_iff₀ (by positivity : 0 < x^3)).mpr
    exact le_trans (le_of_eq (by ring)) v
  · filter_upwards [small] with x hs
    exact upper_price hs.1 hs.2.1 hs.2.2.1

theorem joint_limit :
    Tendsto (fun e : ℝ => joint e / (e * √e)) (𝓝[>] 0) (𝓝 (√(1/(2*log 2)))) := by
  have z : Tendsto (fun x : ℝ => x) (𝓝[>] (0:ℝ)) (𝓝 0) := nhdsWithin_le_nhds
  have b : Tendsto Real.sqrt (𝓝[>] 0) (𝓝[>] 0) := by
    rw [tendsto_nhdsWithin_iff]
    refine ⟨by simpa using z.sqrt,?_⟩
    filter_upwards [self_mem_nhdsWithin] with e he using Real.sqrt_pos.mpr he
  refine (square_limit.comp b).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with e he
  change 0 < e at he
  simp only [Function.comp_apply, pow_succ _ 2, sq_sqrt he.le]

private theorem four_pos : 1 ≤ 4*K^2 := by
  rw [K_sq, ← mul_div_assoc]
  have h := log_le_sub_one_of_pos (show (0:ℝ)<2 by norm_num)
  exact (le_div_iff₀ (mul_pos (by norm_num) log_pos_two)).mpr (by linarith)

theorem apart_limit :
    Tendsto (fun e : ℝ => apart e/e^2) (𝓝[>] (0:ℝ)) (𝓝 (4*K^2)) := by
  let f (e : ℝ) := max ((4*K^2)/(1-(2*e)^2)) 1
  have a : ContinuousAt f 0 := by unfold f; fun_prop (disch:=norm_num)
  have b : Tendsto f (𝓝[>] (0:ℝ)) (𝓝 (4*K^2)) := by
    have u : f 0 = 4*K^2 := by simpa [f] using max_eq_left four_pos
    rw [← u]
    exact a.continuousWithinAt
  have small' := (show Tendsto (fun x : ℝ => x) (𝓝[>] (0:ℝ)) (𝓝 0) from nhdsWithin_le_nhds
    ).eventually_lt_const (by norm_num : (0:ℝ)<1/2)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds b ?_ ?_
  · filter_upwards [self_mem_nhdsWithin,small'] with e he hu
    change 0 < e at he
    exact (le_div_iff₀ (by positivity : 0 < e^2)).mpr (apart_ge he hu.le)
  · filter_upwards [self_mem_nhdsWithin,small'] with e he hu
    change 0 < e at he
    apply (div_le_iff₀ (by positivity : 0 < e^2)).mpr
    unfold f
    rw [max_mul_of_nonneg _ _ (sq_nonneg e), one_mul, div_mul_eq_mul_div]
    exact apart_le he hu

theorem gap_limit :
    Tendsto (fun e : ℝ => √e * (joint e/apart e)) (𝓝[>] (0:ℝ)) (𝓝 (K/(4*K^2))) := by
  have hk := K_pos
  refine (joint_limit.div apart_limit (by positivity)).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with e he
  change 0 < e at he
  have he' : 0 < √e := sqrt_pos.mpr he
  change joint e / (e * √e) / (apart e / e^2) = _
  rw [div_div_eq_mul_div]
  by_cases h : apart e = 0
  · simp [h]
  field_simp
  linear_combination -joint e * e * apart e * (sq_sqrt he.le)

theorem unbounded_penalty :
    Tendsto (fun e : ℝ => joint e / apart e) (𝓝[>] (0:ℝ)) atTop := by
  have hk := K_pos
  have z : Tendsto (fun x : ℝ => x) (𝓝[>] (0:ℝ)) (𝓝 0) := nhdsWithin_le_nhds
  apply tendsto_atTop.2
  intro M
  have a : Tendsto (fun x : ℝ => √x * M) (𝓝[>] 0) (𝓝 0) := by simpa using z.sqrt.mul_const M
  have lt : 0 < K / (4*K^2) := by positivity
  obtain ⟨w,hw,hw'⟩ := exists_between lt
  filter_upwards [a.eventually_lt_const hw, gap_limit.eventually_const_le hw'] with e h1 h2
  have ht := h1.trans_le h2
  exact (lt_of_mul_lt_mul_left ht (Real.sqrt_nonneg e)).le

end Crease.Law.Fair
