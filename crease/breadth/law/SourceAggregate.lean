import SourceLossy
import PoolAttain
import NativeRates
import SourceAssemblyChannel

/-!
Combining approximate lane programs into one join program. Distortion
allowances and prices are chosen jointly, and need not agree across lanes.
The comparison uses the cap and the logarithm at the full output length.
-/
namespace Crease.Entropy.Breadth
open MeasureTheory Filter Finset Real Law
open Law.Join (Prints)
open scoped Topology
noncomputable section
variable {d : ℕ} {c D a : ℝ}

namespace Aggregate

private theorem scale (hd : 1 ≤ d) (b : Fin d → ℝ) (small : Pool.avg b < a) :
    ∀ᶠ n : ℕ in atTop, ∀ g : Fin d → ℕ,
      (∀ i, (g i:ℝ)*log n < b i*n*log 2) →
      (((∑ i, g i)+(d-1):ℕ):ℝ)*logb 2 ((d:ℝ)*n)/((d:ℝ)*n) < a := by
  have pd : (1:ℝ) ≤ d := by exact_mod_cast hd
  have dp : (0:ℝ) < d := by positivity
  have p := log_pos (by norm_num : (1:ℝ)<2)
  have high := (div_lt_iff₀ dp).mp small
  let B := (∑ i, b i)*log 2
  let ε := (a*d*log 2 - B)/3
  have pos : 0 < ε := by
    unfold ε B
    linarith [mul_lt_mul_of_pos_right high p]
  have A := add_pos_of_nonneg_of_pos (log_nonneg pd) zero_lt_one
  filter_upwards [Lane.overhead (d:=1) le_rfl zero_lt_one A pos B,
    log_linear_cap (c:=2*d) pos,eventually_ge_atTop d] with n fee tail hn g costs
  have pn : 0 < n := by omega
  have dn : 0 < ((d:ℝ)*n) := by positivity
  let G := ∑ i, g i
  have paid : (G:ℝ)*log n ≤ B*n := by
    have all := sum_le_sum (s:=univ) (fun i _ => (costs i).le)
    rw [← sum_mul,← sum_mul,← sum_mul] at all
    rw [show (G:ℝ) = ∑ i, (g i:ℝ) by simp [G], show B*n = (∑ i, b i)*n*log 2 by unfold B; ring]
    exact all
  have smallG := (fee G (by simpa [Lane.lengthFee] using paid)).2.1
  have plus : (G:ℝ) * log d ≤ ε*n := by linarith [Nat.cast_nonneg (α:=ℝ) G]
  have lg : log d ≤ log n := log_le_log dp (Nat.cast_le.mpr hn)
  have overhead : ((d-1:ℕ):ℝ)*(log d + log n) ≤ ε*n := by
    have m : ((d-1:ℕ):ℝ) ≤ d := Nat.cast_le.mpr (Nat.sub_le _ _)
    have logpos := log_nonneg pd
    apply (mul_le_mul_of_nonneg_right m (by linarith : 0 ≤ log d + log n)).trans
    linarith [mul_le_mul_of_nonneg_left lg dp.le]
  rw [div_lt_iff₀ dn,Real.logb,← mul_div_assoc,div_lt_iff₀ p,
      log_mul dp.ne' (by positivity),Nat.cast_add]
  change ((G:ℝ)+_)*_ < _
  have slack : B+2*ε < a*d*log 2 := by unfold ε at *; linarith
  linarith [mul_lt_mul_of_pos_right slack (by positivity : 0 < (n:ℝ))]

private theorem combine (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hd : 1 ≤ d) (hc : 0 < c) (b E : Fin d → ℝ)
    (cost : Pool.avg b < a) (errors : Pool.avg E ≤ D)
    (single : ∀ i, ∀ᵐ x ∂μ i, ∀ᶠ n : ℕ in atTop, ∃ y : Word n, ∃ g : ℕ,
      Pool.hamming (pref n x) y ≤ E i*n ∧
      Prints (assemblyCap c n) g (List.ofFn y) ∧ (g:ℝ)*log n < b i*n*log 2) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n : ℕ in atTop, ∃ y : Fin d → Word n, ∃ g : ℕ,
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D*d*n ∧
      Prints (assemblyCap c (d*n)) g (assembled y) ∧
      (g:ℝ)*logb 2 ((d:ℝ)*n)/((d:ℝ)*n) < a := by
  have paths := eventually_all.mpr fun i => (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually
    (single i)
  filter_upwards [paths] with x good
  filter_upwards [eventually_all.mpr good,scale hd b cost,eventually_ge_atTop 1] with n all fees hn
  choose y g ok using all
  refine ⟨y,_,?_,?_,fees g (fun i => (ok i).2.2)⟩
  · apply (sum_le_sum (s:=univ) (fun i _ => (ok i).1)).trans
    rw [← sum_mul]
    exact mul_le_mul_of_nonneg_right ((div_le_iff₀ (by positivity : 0 < (d:ℝ))).mp errors)
      (by positivity)
  · have larger : assemblyCap c n ≤ assemblyCap c (d*n) := by
      have le : (n:ℝ) ≤ ↑(d*n) := by exact_mod_cast Nat.le_mul_of_pos_left _ hd
      exact Nat.floor_mono (mul_le_mul_of_nonneg_left
        (div_le_div_of_nonneg_right (log_le_log (by positivity) le)
          (log_nonneg (by norm_num : (1:ℝ) ≤ 2))) hc.le)
    exact Prints.all hd _ g (fun i => (ok i).2.1.inc larger)
end Aggregate

/-- A single lane must realize any fixed channel with strict slack
in both prices and the selected distortion. -/
def ChannelPrograms (μ : Measure Ω) [IsProbabilityMeasure μ] (c : ℝ) :=
  ∀ k : ℕ, 0 < k → ∀ J : Pool.Joint (prefixLaw μ k), ∀ r b E : ℝ,
    Pool.info J < r → Pool.load J.out < c*r → Pool.distortion J < E*k → r < k*b →
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∃ y : Word n, ∃ g : ℕ,
      Pool.hamming (pref n x) y ≤ E*n ∧
      Prints (assemblyCap c n) g (List.ofFn y) ∧ (g:ℝ)*log n < b*n*log 2

/-- Feasible costs include every join execution producing any acceptable
word. The partition into lanes only determines how distortion is measured. -/
def assemblyCosts (c D : ℝ) (x : Fin d → Ω) (n : ℕ) : Set ℕ :=
  {g | ∃ y : Fin d → Word n, (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D*d*n ∧
    Prints (assemblyCap c (d*n)) g (assembled y)}

def assemblyPrice (c D : ℝ) (x : Fin d → Ω) (n : ℕ) : ℝ :=
  ((sInf (assemblyCosts c D x n):ℕ):ℝ)*logb 2 ((d:ℝ)*n)/((d:ℝ)*n)

/-- Every positive lane length has a legal solution, even if D = 0.
In particular the infimum in the price is always realized there. -/
theorem assembly_feasible (hd : 1 ≤ d) (hD : 0 ≤ D) (c : ℝ) (x : Fin d → Ω)
    {n : ℕ} (hn : 1 ≤ n) : sInf (assemblyCosts c D x n) ∈ assemblyCosts c D x n := by
  let y := fun i => pref n (x i)
  have ne : assembled y ≠ [] :=
    List.ne_nil_of_length_pos (by rw [Lane.length]; exact Nat.mul_pos hd hn)
  refine Nat.sInf_mem ⟨_,y,?_,assemblyMin_prints _ ne⟩
  simp only [y,Pool.hamming_self,sum_const_zero]
  positivity

namespace Aggregate
private theorem attain (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (single : ∀ i, ChannelPrograms (μ i) c)
    (above : Pool.rateA (fun t => streams μ (t+1)) c D < a) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n : ℕ in atTop, ∃ g ∈ assemblyCosts c D x n,
      (g:ℝ)*logb 2 ((d:ℝ)*n)/((d:ℝ)*n) < a := by
  rcases hD.eq_or_lt with zero|pos
  · subst D
    filter_upwards [shared_limit μ hμ hd hc] with x exactPath
    filter_upwards [exactPath.1.eventually_lt_const above,eventually_ge_atTop 1] with n cheap hn
    let y := fun i => pref n (x i)
    have ne : assembled y ≠ [] :=
      List.ne_nil_of_length_pos (by rw [Lane.length]; exact Nat.mul_pos hd hn)
    refine ⟨_,⟨y,?_,assemblyMin_prints _ ne⟩,?_⟩
    · simp [y]
    · simpa only [joinBill,y,Nat.cast_mul] using cheap
  obtain ⟨k,hk,J,r,E,valid,err,sm⟩ := Pool.rate_slack (streams μ) hd hc pos above
  obtain ⟨b,hb,cost⟩ := Pool.split_prices hd hk sm
  have good := combine μ hd hc b E cost err.le fun i =>
    single i k hk (J i) (r i) (b i) (E i)
      (valid i).1 (valid i).2.1 (valid i).2.2 (hb i)
  filter_upwards [good] with x plans
  filter_upwards [plans] with n plan
  obtain ⟨y,g,ok,out,price⟩ := plan
  exact ⟨g,⟨y,ok,out⟩,price⟩
end Aggregate

/-- Combine per-lane channel realizations with the independent converse.
The lower bound is against all plans, including arbitrary reuse between
lanes. There is only one additive Hamming allowance across the output. -/
theorem limit_of_channel (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (single : ∀ i, ChannelPrograms (μ i) c) :
    ∀ᵐ x ∂Measure.pi μ, Tendsto (assemblyPrice c D x) atTop
      (𝓝 (Pool.rateA (fun t => streams μ (t+1)) c D)) := by
  let C := Pool.rateA (fun t => streams μ (t+1)) c D
  have paths := ae_all_iff.mpr fun j : ℕ =>
    Aggregate.attain μ hμ hd hc hD single
      (a:=C+1/(j+1:ℝ)) (lt_add_of_pos_right C (by positivity))
  filter_upwards [paths,assembly_lossy_lower μ hμ hd hc hD] with x high low
  apply tendsto_order.mpr
  constructor
  · intro a below
    filter_upwards [low a below,eventually_ge_atTop 1] with n h hn
    obtain ⟨y,ok,out⟩ := assembly_feasible hd hD c x hn
    exact h y _ out ok
  · intro a above
    obtain ⟨j,small⟩ := exists_nat_one_div_lt (sub_pos.mpr above)
    have room : C + 1/(j+1:ℝ) < a := by unfold C; linarith
    filter_upwards [high j,eventually_ge_atTop 1] with n ok hn
    obtain ⟨g,hg,cheap⟩ := ok
    apply lt_of_le_of_lt _ (cheap.trans room)
    have nonneg : 0 ≤ logb 2 ((d:ℝ)*n) :=
      div_nonneg (log_nonneg (one_le_mul_of_one_le_of_one_le
        (by exact_mod_cast hd) (by exact_mod_cast hn))) (log_nonneg (by norm_num))
    exact div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (Nat.sInf_le hg)) nonneg) (by positivity)

/-- Full operational rate for joins with a logarithmic reuse cap and a
single global Hamming allowance. Each lane contributes an independent
stationary ergodic stream, with arbitrary internal dependence. -/
theorem assembly_lossy_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, Tendsto (assemblyPrice c D x) atTop
      (𝓝 (Pool.rateA (fun t => streams μ (t+1)) c D)) := by
  apply limit_of_channel μ hμ hd hc hD
  intro i k hk J r b E hi hw he rb
  exact assembly_channel_upper (μ i) (hμ i) hk J hc hi hw he rb

#print axioms assembly_feasible
#print axioms assembly_lossy_limit
end
end Crease.Entropy.Breadth
