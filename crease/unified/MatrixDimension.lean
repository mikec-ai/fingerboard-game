import MatrixTower
import TagRate
import Mathlib.Topology.MetricSpace.HausdorffDimension
import Mathlib.Analysis.SpecificLimits.Basic

/-! The image is compact. Covering by the retained finite prefixes yields
a Hausdorff upper bound for the very same set, under the finite rate
hypothesis. The estimates hold for every allowed table. -/
namespace Crease.Transfer
open Finset Filter Topology MeasureTheory
open scoped ENNReal NNReal
noncomputable section

variable {K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}
variable {U : ShiftTable K} {C : ℝ} {N : ℕ → ℝ}

theorem BitBounds.growth (h : BitBounds C N S U) :
    Tendsto (radixLevel (fun i => C * N i)) atTop atTop := by
  apply tendsto_atTop_mono _ (tendsto_pow_atTop_atTop_of_one_lt (by norm_num : (1:ℝ) < 2))
  intro n
  rw [← card_range n, ← prod_const, card_range]
  exact prod_le_prod (fun _ _ => by norm_num) (fun i _ => h.pad.trans
    (le_mul_of_one_le_right (le_trans (by norm_num) h.pad) (h.width i)))

theorem bit_continuous (code : TagCode S b) (h : BitBounds C N S U) :
    Continuous (bitPoint C N b U) := by
  rw [continuous_iff_continuousAt]
  intro a
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  have small := h.growth.const_div_atTop 1
  obtain ⟨n, hn⟩ := (small.eventually (gt_mem_nhds hε)).exists
  have agree : ∀ᶠ a' in 𝓝 a, ∀ i ∈ range n, a' i = a i := by
    apply (eventually_all_finset _).mpr
    intro i _
    have proj := continuousAt_apply i a
    rw [ContinuousAt, nhds_discrete (Fin (K i / 2))] at proj
    exact tendsto_pure.mp proj
  exact agree.mono fun a' eq => by
    rw [Real.dist_eq]
    exact lt_of_le_of_lt (bit_diameter code h a' a (fun i hi => eq i (mem_range.mpr hi))) hn

theorem bit_compact (code : TagCode S b) (h : BitBounds C N S U) :
    IsCompact (Set.range (bitPoint C N b U)) :=
  isCompact_range (bit_continuous code h)

/-- The bound needs only arbitrarily deep affordable covers. -/
theorem bit_cover (code : TagCode S b) (h : BitBounds C N S U) {d : ℝ} (hd : 0 ≤ d)
    (cost : ∃ᶠ n in atTop, ((∏ i ∈ range n, K i / 2 : ℕ) : ℝ) ≤
      (radixLevel (fun i => C * N i) n)^d) :
    Measure.hausdorffMeasure d (Set.range (bitPoint C N b U)) ≤ 1 := by
  let M := fun i => C * N i
  let X := bitPoint C N b U
  let Word := fun n => (i : Fin n) → Fin (K i / 2)
  let cell := fun n (w : Word n) => X '' {a | ∀ i : Fin n, a i = w i}
  let r := fun n => ENNReal.ofReal (1 / radixLevel M n)
  have width : Tendsto r atTop (𝓝 0) := by
    simpa only [ENNReal.ofReal_zero] using ENNReal.tendsto_ofReal (h.growth.const_div_atTop 1)
  have diam (n) (w : Word n) : EMetric.diam (cell n w) ≤ r n := by
    apply Metric.ediam_le_of_forall_dist_le
    rintro _ ⟨a,ha,rfl⟩ _ ⟨a',ha',rfl⟩
    rw [Real.dist_eq]
    exact bit_diameter code h a a' fun i hi => (ha ⟨i,hi⟩).trans (ha' ⟨i,hi⟩).symm
  have cover (n) : Set.range X ⊆ ⋃ w, cell n w := by
    rintro _ ⟨a,rfl⟩
    exact Set.mem_iUnion.mpr ⟨fun i => a i, a, fun _ => rfl, rfl⟩
  have bound := Measure.hausdorffMeasure_le_liminf_sum (ι := Word) d (Set.range X) r width
    cell (Eventually.of_forall diam) (Eventually.of_forall cover)
  refine bound.trans (liminf_le_of_frequently_le (cost.mono fun n hn => ?_))
  refine (sum_le_sum fun w _ => ENNReal.rpow_le_rpow (diam n w) hd).trans ?_
  have pos : 0 < radixLevel M n := radix_pos h.base n
  have card : Fintype.card (Word n) = ∏ i ∈ range n, K i / 2 := by
    simp only [Word, Fintype.card_pi, Fintype.card_fin]
    exact Fin.prod_univ_eq_prod_range (fun i => K i / 2) n
  simp only [sum_const, card_univ, card, nsmul_eq_mul, r]
  rw [ENNReal.ofReal_rpow_of_pos (one_div_pos.mpr pos), Real.div_rpow zero_le_one pos.le,
    Real.one_rpow, ← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (Nat.cast_nonneg _),
    ← ENNReal.ofReal_one, ← mul_div_assoc, mul_one]
  exact ENNReal.ofReal_le_ofReal ((div_le_one (Real.rpow_pos_of_pos pos d)).mpr hn)

/-- The uncompensated raw alphabet exponent is the upper bound despite
restricting to a half-sized alphabet and enlarging every width by c. -/
theorem bit_dimension {w : ℕ → ℕ} {c : ℕ} {D : ℝ} (code : TagCode S b)
    (h : BitBounds c (fun j => w j) S U)
    (hk : ∀ j, 2 ≤ K j) (large : Tendsto w atTop atTop)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 D)) :
    dimH (Set.range (bitPoint c (fun j => w j) b U)) ≤ ENNReal.ofReal D := by
  by_contra! above
  obtain ⟨d,hd,lo,hi⟩ := ENNReal.lt_iff_exists_real_btwn.mp above
  have gap : D < d := (ENNReal.ofReal_lt_ofReal_iff
    (ENNReal.ofReal_pos.mp (lt_of_le_of_lt bot_le lo))).mp lo
  have hw (j) : 0 < w j := by exact_mod_cast h.width j
  have hc : 0 < c := lt_of_lt_of_le (by decide : 0 < 2) (by exact_mod_cast h.pad)
  have lim := one_bit_product_rate hk hw large hc rate
  let M := fun i => (c:ℝ) * (w i:ℝ)
  have cover : Measure.hausdorffMeasure d (Set.range (bitPoint c (fun j => w j) b U)) ≤ 1 := by
    apply bit_cover code h hd
    apply Eventually.frequently
    filter_upwards [lim.eventually (gt_mem_nhds gap),
      h.growth.eventually (eventually_gt_atTop 1)] with n low high
    have pos : 0 < ((∏ i ∈ range n, K i / 2 : ℕ):ℝ) :=
      Nat.cast_pos.mpr (prod_pos fun i _ => Nat.div_pos (hk i) (by decide))
    have base : 1 < radixLevel M n := high
    have eq : ((∏ i ∈ range n, c * w i : ℕ):ℝ) = radixLevel M n := by
      simp only [Nat.cast_prod, Nat.cast_mul, radixLevel, M]
    rw [eq] at low
    have mp := lt_trans zero_lt_one base
    exact ((Real.log_lt_log_iff pos (Real.rpow_pos_of_pos mp d)).mp
      (by rw [Real.log_rpow mp]; exact (div_lt_iff₀ (Real.log_pos base)).mp low)).le
  exact not_le_of_gt hi ((dimH_le_of_hausdorffMeasure_ne_top (d := ⟨d,hd⟩)
    (cover.trans_lt ENNReal.one_lt_top).ne).trans_eq (ENNReal.coe_nnreal_eq _))

#print axioms bit_compact
#print axioms bit_cover
#print axioms bit_dimension
end
end Crease.Transfer
