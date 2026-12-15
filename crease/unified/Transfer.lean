import MatrixLawSupport
import MatrixLower
import MomentContinuity
import TagDecay
import TagFourier
import TagSchedule

/-! Combine the arithmetic construction with one deterministic table,
one probability measure and every subcritical Fourier power. -/
namespace Crease.Transfer
open MeasureTheory Filter Topology Finset
noncomputable section

/-- Explicit attainment convention. No endpoint estimate is assumed.
The same law has full support on the set whose dimension is computed. -/
def SalemCarrier (E : Set ℝ) (D : ℝ) : Prop :=
  IsCompact E ∧ E ⊆ Set.Icc (0:ℝ) 1 ∧ dimH E = ENNReal.ofReal D ∧
  ∃ μ : Measure ℝ, IsProbabilityMeasure μ ∧ μ Eᶜ = 0 ∧
    (∀ x ∈ E, ∀ r : ℝ, 0 < r → 0 < μ (Metric.ball x r)) ∧
    ∀ s : ℝ, 0 ≤ s → s < D → ∃ C : ℝ, ∀ ξ : ℝ,
      ‖fourierAt μ ξ‖ ≤ C / (max 1 |ξ|)^(s/2)

variable {K w : ℕ → ℕ} {c : ℕ} {D : ℝ}

/-- The conclusion is uniform in all finite systems sharing the alphabet
and margin. The order of quantifiers matters for an infinite family. -/
def Transfers (E : Set ℝ) (c : ℕ) (S : ∀ n, Fin (K n) ↪ ℝ) : Prop :=
  ∀ {R I : Type} [Fintype I] (A : R → I → ℝ),
    (∀ r, (∑ p, |A r p|) < c) → (∀ n, UnitGap A (Set.range (S n))) → OnlyBalanced A E

theorem scheduled_transfer (S : ∀ n, Fin (K n) ↪ ℝ)
    (hk : ∀ j, 2 ≤ K j) (hc : 2 ≤ c) (hw : ∀ j, 0 < w j)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) ((w n:ℝ) - 1))
    (integral : ∀ n i, ∃ z : ℤ, (z:ℝ) = S n i)
    (positive : 0 < D) (cap : D ≤ 1) (large : Tendsto w atTop atTop)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 D))
    (lag : Tendsto (fun n => Real.log (c * w n : ℕ) /
      Real.log (∏ i ∈ range n, c * w i : ℕ)) atTop (𝓝 0)) :
    ∃ E, SalemCarrier E D ∧ Transfers E c S := by
  obtain ⟨b,code⟩ := exists_code S
  let M := fun i => c * w i
  let L := fun i => K i / 2
  let T := GridTable L (rowSites M) id
  let X := fun t : T => bitPoint (K:=K) c (fun n => w n) b (gridShift t)
  let μ := fun t : T => (indexLaw hk).map (X t)
  have bounds (t : T) : BitBounds c (fun n => w n) S (gridShift t) :=
    grid_bit_bounds (by exact_mod_cast hc) (fun n => by exact_mod_cast hw n) letters t
  have support (t : T) := bit_full_support code (bounds t) hk
  haveI prob (t : T) : IsProbabilityMeasure (μ t) := (support t).1
  have unit (t : T) : ∀ᵐ z ∂(μ t), z ∈ Set.Icc (0:ℝ) 1 :=
    (ae_map_mem_range (X t) (bit_compact code (bounds t)).measurableSet (indexLaw hk)).mono
      fun _ hx => bit_unit code (bounds t) hx
  have hc' : 0 < c := by omega
  have grow : Tendsto M atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_mul_of_pos_left (w n) hc') large
  obtain ⟨t,decay⟩ := subcritical_table (M:=M) (L:=L) positive cap
    (fun n => Nat.mul_pos hc' (hw n)) (fun n => Nat.div_pos (hk n) (by decide)) grow
    (one_bit_product_rate hk hw large hc' rate) lag
    (fun t => fourierAt (μ t))
    (grid_fourier_continuous (ν:=indexLaw hk) code hc hw letters)
    (fun ξ n _ => grid_bit_row code hc hw letters hk (index_uniform hk) ξ n)
    (fun t => fourier_bound (μ t)) (fun t => fourier_lip (μ t) (unit t))
  refine ⟨Set.range (X t), ⟨bit_compact code (bounds t), bit_unit code (bounds t),
    bit_exact_dimension code (bounds t) hk large rate integral lag,
    μ t, (support t).1, (support t).2.1, (support t).2.2, decay⟩, ?_⟩
  exact fun _ => one_bit_transfer code (bounds t)

/-- No regularity of the good widths or of their ratios is required. -/
theorem alphabet_transfer (S : ∀ n, Fin (K n) ↪ ℝ)
    (hk : ∀ j, 2 ≤ K j) (hc : 2 ≤ c) (hw : ∀ j, 0 < w j)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) ((w n:ℝ) - 1))
    (integral : ∀ n i, ∃ z : ℤ, (z:ℝ) = S n i)
    (positive : 0 < D) (cap : D ≤ 1) (large : Tendsto w atTop atTop)
    (rate : Tendsto (fun j => Real.log (K j) / Real.log (w j)) atTop (𝓝 D)) :
    ∃ E, SalemCarrier E D ∧ Transfers E c S := by
  obtain ⟨f,_,far,_,_,lag⟩ := one_bit_schedule hk hw large (show 0 < c by omega) rate
  obtain ⟨E,law,works⟩ := scheduled_transfer (K:=K ∘ f) (w:=w ∘ f) (fun n => S (f n))
    (fun n => hk (f n)) hc (fun n => hw (f n)) (fun n => letters (f n))
    (fun n => integral (f n)) positive cap (large.comp far) (rate.comp far) lag
  refine ⟨E,law,?_⟩
  intro R I _ A bound gap
  exact works A bound fun n => gap (f n)

#print axioms scheduled_transfer
#print axioms alphabet_transfer
end
end Crease.Transfer
