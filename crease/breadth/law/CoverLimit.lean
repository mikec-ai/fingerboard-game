import CoverScale
import CoverContinuous

/-!
A simultaneous output dictionary at every sufficiently large disjoint
block count. The target law need not be rational and may have null cells.
The input tolerance is fixed before growing the number of blocks.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real Filter Topology
noncomputable section

/-- Every rate strictly above both charges and every strict distortion
allowance are attained uniformly on a whole neighborhood of the source. -/
theorem eventual_codebook {k : ℕ} {P : Pool.Source k} (J : Pool.Joint P)
    {r c D : ℝ} (hc : 0 < c) (hi : Pool.info J < r) (hw : Pool.load J.out < c*r)
    (he : Pool.distortion J < D*k) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ᶠ M : ℕ in atTop,
      ∃ C : Finset (Pool.Word (M*k)), C.card ≤ 2^⌈M*r⌉₊ ∧
        (∀ v ∈ C, Pool.weight v ≤ c*⌈M*r⌉₊) ∧
        ∀ x : Fin M → Pool.Word k, Near P δ x →
          ∃ v ∈ C, Pool.hamming (flatten x) v ≤ D*(M*k : ℕ) := by
  obtain ⟨s,low,less⟩ := exists_between (max_lt hi ((div_lt_iff₀' hc).mpr hw))
  obtain ⟨a,b⟩ := max_lt_iff.mp low
  have pos := (Pool.info_nn J).trans_lt a
  obtain ⟨ε,hε,slack⟩ := exists_between (lt_min (sub_pos.mpr a)
    (lt_min (sub_pos.mpr ((div_lt_iff₀' hc).mp b)) (sub_pos.mpr he)))
  obtain ⟨d,pd,hδ⟩ := stable J hε
  refine ⟨d/2,by positivity,?_⟩
  obtain ⟨i,w,e⟩ := (show ε < s - Pool.info J ∧ ε < c*s - Pool.load J.out ∧
      ε < D*k - Pool.distortion J by simpa only [lt_min_iff] using slack)
  have scale := list_small k (mul_pos (show 0 < s - (Pool.info J + ε) by linarith)
    Pool.log_two_pos)
  have small := combine_small (card (Pool.Word k)) pos less
  have freq : Tendsto (fun M : ℕ => (card (Pool.Word k) : ℝ) / M) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_natCast_atTop_atTop
  filter_upwards [scale,small,freq.eventually_lt_const (half_pos pd),
    eventually_gt_atTop 0] with M rate count freqM hm
  have ceil := Nat.le_ceil ((M:ℝ)*s)
  have budget : M * ((Pool.info J + ε) * log 2) +
      listOverhead (Fin M) (Pool.Word k) (Pool.Word k) k ≤ (⌈M*s⌉₊ : ℝ) * log 2 := by
    linarith [mul_le_mul_of_nonneg_right ceil Pool.log_two_pos.le]
  have load : M * (Pool.load J.out + ε) ≤ c * ⌈M*s⌉₊ := by
    linarith [mul_le_mul_of_nonneg_left ceil hc.le,
      mul_le_mul_of_nonneg_left w.le (Nat.cast_nonneg (α:=ℝ) M)]
  obtain ⟨C,size,wt,all⟩ := union_codebook (J:=J) (ε:=ε) (δ:=d) (D:=D)
    hδ hm freqM.le budget load (by linarith)
  refine ⟨C,size.trans count,fun v hv => (wt v hv).trans ?_,all⟩
  exact mul_le_mul_of_nonneg_left (Nat.cast_le.mpr
    (Nat.ceil_mono (mul_le_mul_of_nonneg_left less.le (Nat.cast_nonneg M)))) hc.le

end
end Crease.Entropy.Breadth.Cover
