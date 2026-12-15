import FairConcrete
import GateSource

/-! Fix the resource parameter before taking the size limit. At gate
address length 2L, each machine reads the very same 2^L by 2^L square.
The only open input to this transfer is convergence of the third bill. -/
namespace Crease.Entropy.Breadth.FairTape
open Crease.Law Filter MeasureTheory Real Topology
noncomputable section

variable (a : ℝ → (Fin 1 → Ω) → ℕ → ℝ)
    (lim : ∀ e : ℝ, 0 < e → e < 1/2 →
      ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), Tendsto (a e x) atTop
        (𝓝 (Pool.rateC (fun t => streams (fun _ : Fin 1 => stream) (t+1)) (1/e) (1/2-e))))

private lemma positive {e : ℝ} (he : 0 < e) (hu : e ≤ 1/2) : 0 < Fair.separate e := by
  rw [(Fair.rates he hu).2.2]
  have := Fair.K_pos
  exact lt_of_lt_of_le (by positivity) (Fair.apart_ge he hu)

include lim in
theorem triple (A : ℝ) :
    ∀ᶠ e : ℝ in 𝓝[>] 0, ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream),
      ∀ once : Bool, ∀ᶠ L : ℕ in atTop, A * Fair.separate e <
        min (min (assemblyPrice (1/e) (1/2-e) x (2^L*2^L)) (fairPinPrice once e x (2^L)))
          (a e x (2*L)) := by
  filter_upwards [both A,Fair.block_penalty.eventually_gt_atTop A,self_mem_nhdsWithin,
    mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds (by norm_num : (0:ℝ) < 1/2))]
    with e pair gap he hu
  have hi : e < 1/2 := hu
  have ep : 0 < e := he
  have cmp := (lt_div_iff₀ (positive ep hi.le)).mp gap
  have table : (fun t => streams (fun _ : Fin 1 => stream) (t+1)) = Fair.coin := by
    funext t i
    exact uniform _
  have gate := lim e ep hi
  rw [table,(Fair.rates ep hi.le).2.1,← (Fair.rates ep hi.le).1] at gate
  have twice : Tendsto (fun L : ℕ => 2*L) atTop atTop :=
    tendsto_atTop_mono (f:=fun i => i) (fun L => Nat.le_mul_of_pos_left L (by decide)) tendsto_id
  filter_upwards [pair,gate] with x joined oracle once
  filter_upwards [Gate.power_top.eventually (joined once),
    twice.eventually (oracle.eventually_const_lt cmp)] with L first last
  exact lt_min first last

include lim in
/-- A predetermined sequence of positive parameters works on one
conull set for every requested factor. No uniform size cutoff is claimed. -/
theorem triple_path (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), ∀ A : ℝ,
      ∀ᶠ i : ℕ in atTop, ∀ once : Bool, ∀ᶠ L : ℕ in atTop,
        A * Fair.separate (ε i) <
        min (min (assemblyPrice (1/ε i) (1/2-ε i) x (2^L*2^L))
          (fairPinPrice once (ε i) x (2^L))) (a (ε i) x (2*L)) := by
  let P := fun (n i : ℕ) (x : Fin 1 → Ω) => ∀ once : Bool, ∀ᶠ L : ℕ in atTop,
    n * Fair.separate (ε i) <
    min (min (assemblyPrice (1/ε i) (1/2-ε i) x (2^L*2^L))
      (fairPinPrice once (ε i) x (2^L))) (a (ε i) x (2*L))
  have all := ae_all_iff.mpr fun n : ℕ => ae_all_iff.mpr fun i : ℕ =>
    ae_all_iff.mpr fun h : ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), P n i x => h
  filter_upwards [all] with x hx A
  obtain ⟨n,hn⟩ := exists_nat_gt A
  filter_upwards [small.eventually (triple a lim n),small.eventually self_mem_nhdsWithin,
    small.eventually (mem_nhdsWithin_of_mem_nhds
      (Iio_mem_nhds (by norm_num : (0:ℝ) < 1/2)))] with i step ep eu once
  have lt := mul_lt_mul_of_pos_right hn (positive ep (le_of_lt eu))
  filter_upwards [hx n i step once] with L h
  exact lt.trans h

#print axioms triple
#print axioms triple_path

/-- The sharp coefficient in the ratio of joint to separate costs. -/
def penaltyK := Fair.K / (4*Fair.K^2)

/-- Each component is the normalized machine price divided by the
separate optimum, scaled by √e. The three sample lengths coincide. -/
def scaled (once : Bool) (e : ℝ) (x : Fin 1 → Ω) (L : ℕ) : ℝ × ℝ × ℝ :=
  (√e * (assemblyPrice (1/e) (1/2-e) x (2^L*2^L) / Fair.separate e),
   √e * (fairPinPrice once e x (2^L) / Fair.separate e),
   √e * (a e x (2*L) / Fair.separate e))

private def atScale (e : ℝ) := √e * (Fair.joint e / Fair.apart e)

include lim in
private theorem fixed_scale {e : ℝ} (he : 0 < e) (hu : e < 1/2) :
    ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), ∀ once : Bool,
      Tendsto (scaled a once e x) atTop (𝓝 (atScale e, atScale e, atScale e)) := by
  let ρ := fun _ : Fin 1 => stream
  have table : (fun t => streams ρ (t+1)) = Fair.coin := by
    funext t i
    exact uniform _
  have joins := assembly_lossy_limit ρ (fun _ => ergodic) le_rfl
    (one_div_pos.mpr he) (sub_nonneg.mpr hu.le)
  have pins := Relay.native_limit ρ (fun _ => ergodic) le_rfl
    (one_div_pos.mpr he) (sub_nonneg.mpr hu.le)
  have oracle := lim e he hu
  obtain ⟨ha,hc,hs⟩ := Fair.rates he hu.le
  rw [table,ha] at joins pins
  rw [table,hc] at oracle
  have twice : Tendsto (fun L : ℕ => 2*L) atTop atTop :=
    tendsto_atTop_mono (f:=fun i => i) (fun L => Nat.le_mul_of_pos_left L (by decide)) tendsto_id
  have sq := Gate.power_top.atTop_mul_atTop₀ Gate.power_top
  filter_upwards [joins,pins,oracle] with x j p g once
  unfold atScale
  rw [← hs]
  exact (((j.comp sq).div_const (Fair.separate e)).const_mul (√e)).prodMk_nhds
    (((((p once).2.comp Gate.power_top).div_const (Fair.separate e)).const_mul (√e)).prodMk_nhds
      (((g.comp twice).div_const (Fair.separate e)).const_mul (√e)))

include lim in
/-- Any predetermined sequence of positive parameters tending to zero
admits one conull set for all three machines. In each neighborhood one
first goes far enough down that sequence, then takes a sufficiently
large square. No uniform convergence in the shrinking parameter is used. -/
theorem triple_sharp (ε : ℕ → ℝ) (small : Tendsto ε atTop (𝓝[>] 0)) :
    ∀ᵐ x ∂Measure.pi (fun _ : Fin 1 => stream), ∀ once : Bool,
      ∀ U ∈ 𝓝 (penaltyK,penaltyK,penaltyK), ∀ᶠ i : ℕ in atTop, ∀ᶠ L : ℕ in atTop,
        scaled a once (ε i) x L ∈ U := by
  have all := ae_all_iff.mpr fun i : ℕ => ae_all_iff.mpr fun hi : 0 < ε i =>
    ae_all_iff.mpr fun hu : ε i < 1/2 => fixed_scale a lim hi hu
  have gap : Tendsto (fun i => atScale (ε i)) atTop (𝓝 penaltyK) := Fair.gap_limit.comp small
  have diag := gap.prodMk_nhds (gap.prodMk_nhds gap)
  filter_upwards [all] with x hx once U hU
  obtain ⟨V,sub,op,inside⟩ := mem_nhds_iff.mp hU
  filter_upwards [diag.eventually (op.mem_nhds inside),small.eventually self_mem_nhdsWithin,
    small.eventually (mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds
      (by norm_num : (0:ℝ) < 1/2)))] with i hit he hu
  exact (hx i he hu once).eventually (Filter.mem_of_superset (op.mem_nhds hit) sub)

#print axioms triple_sharp

end
end Crease.Entropy.Breadth.FairTape
