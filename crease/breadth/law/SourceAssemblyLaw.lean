import SourceAssemblyTiles
import SourceScale
import SourceJoin

/-!
Exact native assembly law for one stationary ergodic binary source.
Both bounds use the original operational machine, with per-slot accounting
and the rounded cap. Neither a compressor nor an optimal circuit is supplied
as a hypothesis.
-/

namespace Crease.Entropy.Breadth
open Crease.Law.Join (wt Prints)
open MeasureTheory Filter Real Finset
open scoped Topology
noncomputable section

def assemblyCap (c : ℝ) (n : ℕ) := ⌊c * logb 2 n⌋₊

def assemblyMin (B : ℕ) (x : List Bool) := sInf {g : ℕ | Prints B g x}

theorem cap_slack {c' c : ℝ} (hc' : 0 < c') (small : c' < c) :
    ∀ᶠ n : ℕ in atTop, 1 ≤ assemblyCap c n ∧
      (n.log2 : ℝ) * c' ≤ assemblyCap c n ∧ (assemblyCap c n : ℝ) ≤ c * logb 2 n := by
  have pos := log_pos (by norm_num : (1:ℝ) < 2)
  have gap := sub_pos.mpr small
  have large := tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R:=ℝ))
  filter_upwards [large.eventually (eventually_gt_atTop (1 / (c-c') * log 2))] with n h
  have wide := (lt_div_iff₀ pos).mpr h
  have hh : 1 < logb 2 n * (c-c') := (div_lt_iff₀ gap).mp wide
  have low : (n.log2 : ℝ) ≤ logb 2 n := by
    simpa only [Nat.log2_eq_log_two,Nat.cast_ofNat] using natLog_le_logb n 2
  have nn : 0 ≤ logb 2 n := le_trans (by positivity) low
  have one : 1 ≤ c * logb 2 n := by linarith [mul_nonneg nn hc'.le]
  refine ⟨(Nat.one_le_floor_iff _).mpr one,?_,Nat.floor_le (by linarith)⟩
  unfold assemblyCap
  linarith [mul_le_mul_of_nonneg_right low hc'.le, Nat.lt_floor_add_one (c * logb 2 n)]

theorem density_nonneg (μ : Measure Ω) : 0 ≤ density μ :=
  integral_nonneg (fun _ => by split <;> simp)

theorem assembly_upper (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {c b : ℝ} (hc : 0 < c) (above : max (rate μ / log 2) (density μ/c) < b) :
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∃ g : ℕ,
      Prints (assemblyCap c n) g (List.ofFn (pref n x)) ∧ (g:ℝ)*log n < b*n*log 2 := by
  obtain ⟨a,aa,ab⟩ := exists_between above
  have pa := lt_of_le_of_lt (div_nonneg (density_nonneg μ) hc.le) (max_lt_iff.mp aa).2
  have adj : density μ / a < c := (div_lt_iff₀ pa).mpr
    ((div_lt_iff₀' hc).mp (max_lt_iff.mp aa).2)
  obtain ⟨c',wide,small⟩ := exists_between adj
  have hc' := lt_of_le_of_lt (div_nonneg (density_nonneg μ) pa.le) wide
  have enough := (div_lt_iff₀' hc').mpr ((div_lt_iff₀ pa).mp wide)
  obtain ⟨k,W,hk,ℓ,hi,K,avg⟩ :=
    priced μ hμ hc' (max_lt (max_lt_iff.mp aa).1 enough)
  filter_upwards [length_average hμ ℓ] with x lim
  filter_upwards [assembly_scale k W a b pa.le ab, eventually_ge_atTop (2*k),
    cap_slack hc' small, lim.eventually_lt_const avg] with n scale hn floor mean
  obtain ⟨L,hw,low,cost⟩ := scale
  have bound : (L:ℝ)*c' ≤ assemblyCap c n :=
    (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr low) hc'.le).trans floor.2.1
  have valid : ∀ w, 0 < ℓ w ∧ ℓ w ≤ W ∧ L * wt (List.ofFn w) ≤ ℓ w * assemblyCap c n := by
    intro w
    refine ⟨(hi w).1,(hi w).2.1,?_⟩
    have save := mul_le_mul_of_nonneg_left (hi w).2.2 (Nat.cast_nonneg (α:=ℝ) L)
    rw [← mul_assoc] at save
    rw [mul_comm (ℓ w)]
    exact_mod_cast save.trans (mul_le_mul_of_nonneg_right bound (Nat.cast_nonneg _))
  obtain ⟨t,paid,plan⟩ := aligned_price x ℓ valid K hk hn hw
  refine ⟨_,plan,cost t ?_⟩
  have np : (0:ℝ) < n := Nat.cast_pos.mpr (by omega)
  have tot := (div_lt_iff₀ np).mp mean
  rw [← Nat.cast_sum] at tot
  have le := lt_of_le_of_lt (Nat.cast_le.mpr paid) tot
  rw [Nat.cast_mul,mul_assoc (k:ℝ)] at le
  exact ((mul_lt_mul_left (Nat.cast_pos.mpr hk : (0:ℝ)<k)).mp le).le

theorem assembly_lower (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {c : ℝ} (hc : 0 < c) :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < max (rate μ / log 2) (density μ/c) →
      ∀ᶠ n : ℕ in atTop, ∀ g : ℕ, Prints (assemblyCap c n) g (List.ofFn (pref n x)) →
        a*n*log 2 < (g:ℝ)*log n := by
  have pos := log_pos (by norm_num : (1:ℝ) < 2)
  filter_upwards [assembly_information μ hμ (assemblyCap c), density_limit μ hμ] with x info den
  intro a ha
  rcases lt_max_iff.mp ha with ent|mass
  · filter_upwards [info _ ((lt_div_iff₀ pos).mp ent)] with n h g ok
    simpa only [mul_right_comm a] using h g ok
  obtain ⟨q,width,weight⟩ := exists_between mass
  filter_upwards [cap_slack (half_pos hc) (half_lt_self hc),
    den.eventually_const_lt ((lt_div_iff₀ hc).mp weight),
    log_linear_cap (c:=1) (mul_pos (sub_pos.mpr width) pos),
    eventually_ge_atTop 1] with n bound high small hn g ok
  have paid := Crease.Law.Join.capacity bound.1 ok
  have total : (wt (List.ofFn (pref n x)) : ℝ) ≤ ((g : ℝ)+1) * (assemblyCap c n) :=
    by exact_mod_cast paid
  have exactWeight := total.trans (mul_le_mul_of_nonneg_left bound.2.2 (by positivity))
  have wide := (lt_of_lt_of_le ((lt_div_iff₀ (by positivity : (0:ℝ)<n)).mp high) exactWeight)
  rw [Real.logb,← mul_div_assoc,← mul_div_assoc,lt_div_iff₀ pos] at wide
  apply (mul_lt_mul_left hc).mp
  linarith only [wide,mul_lt_mul_of_pos_left small hc]

/-- With a logarithmic reuse cap, normalized minimum gate count converges
to the larger of entropy in bits and required weight throughput. -/
theorem assembly_limit (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {c : ℝ} (hc : 0 < c) :
    ∀ᵐ x ∂μ, Tendsto (fun n : ℕ =>
      (assemblyMin (assemblyCap c n) (List.ofFn (pref n x)):ℝ) * logb 2 n / n) atTop
      (𝓝 (max (rate μ / log 2) (density μ/c))) := by
  let R := max (rate μ / log 2) (density μ/c)
  let d := fun i : ℕ => (1:ℝ)/((i:ℝ)+1)
  have dp (i : ℕ) : 0 < d i := by unfold d; positivity
  have dz : Tendsto d atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  have hi := ae_all_iff.mpr fun i : ℕ =>
    assembly_upper μ hμ hc (lt_add_of_pos_right R (dp i))
  have pos := log_pos (by norm_num : (1:ℝ) < 2)
  filter_upwards [assembly_lower μ hμ hc,hi] with x lower upper
  refine tendsto_order.2 ⟨?_,?_⟩
  · intro a ha
    filter_upwards [lower a ha,upper 0,eventually_ge_atTop 1] with n below witness hn
    obtain ⟨g,ok,_⟩ := witness
    rw [Real.logb,← mul_div_assoc,lt_div_iff₀ (by positivity : (0:ℝ)<n),lt_div_iff₀ pos]
    exact below _ (Nat.sInf_mem (s:={g : ℕ | Prints (assemblyCap c n) g (List.ofFn (pref n x))}) ⟨g,ok⟩)
  · intro b hb
    obtain ⟨i,small⟩ := (dz.eventually_lt_const (sub_pos.mpr hb)).exists
    have gap : R+d i < b := by linarith
    filter_upwards [upper i,eventually_ge_atTop 1] with n h hn
    obtain ⟨g,ok,cheap⟩ := h
    have le : assemblyMin (assemblyCap c n) (List.ofFn (pref n x)) ≤ g := Nat.sInf_le ok
    have np : (0:ℝ) < n := by positivity
    rw [Real.logb,← mul_div_assoc,div_lt_iff₀ np,div_lt_iff₀ pos]
    exact (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr le)
      (log_nonneg (by exact_mod_cast hn : (1:ℝ) ≤ n))).trans_lt
      (cheap.trans (mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_right gap np) pos))

#print axioms assembly_limit
end
end Crease.Entropy.Breadth
