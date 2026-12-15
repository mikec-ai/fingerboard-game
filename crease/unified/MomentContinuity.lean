import MomentTower

/-! Continuity in the whole infinite translation table. A fixed path
changes by at most one cylinder width when the first n rows agree.
Domination transfers table continuity to the Fourier integral. -/
namespace Crease.Transfer
open Finset MeasureTheory Filter Topology
noncomputable section

variable {H K : ℕ → ℕ} {S : ∀ n, Fin (K n) ↪ ℝ} {b : ℕ → BitPath K → ℝ}

theorem grid_point_continuous {C : ℝ} {N : ℕ → ℝ}
    (code : TagCode S b) (pad : 2 ≤ C) (width : ∀ n, 1 ≤ N n)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) (N n - 1))
    (x : BitPath K) :
    Continuous (fun t : GridTable (fun i => K i / 2) H id =>
      bitPoint C N b (gridShift t) x) := by
  let B := fun t : GridTable (fun i => K i / 2) H id => grid_bit_bounds pad width letters t
  rw [continuous_iff_continuousAt]
  intro t
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  have small := (B t).growth.const_div_atTop 1
  obtain ⟨n, hn⟩ := (small.eventually (gt_mem_nhds hε)).exists
  have agree : ∀ᶠ u in 𝓝 t, ∀ i ∈ range n, u i = t i := by
    apply (eventually_all_finset _).mpr
    intro i _
    have proj := continuousAt_apply i t
    rw [ContinuousAt, nhds_discrete (GridRow (fun k => K k / 2) H id i)] at proj
    exact tendsto_pure.mp proj
  refine agree.mono fun u hu => ?_
  rw [Real.dist_eq]
  have exactPrefix : (∑ i ∈ range n,
        radixTerm (fun k => C * N k) (bitDigit C b (gridShift u) x) i) =
      (∑ i ∈ range n, radixTerm (fun k => C * N k) (bitDigit C b (gridShift t) x) i) := by
    refine sum_congr rfl fun i hi => ?_
    simp only [radixTerm, bitDigit, gridShift, hu i hi]
  have ct := radix_cylinder (B t).base (digit_bound code (B t) x) n
  have cu := radix_cylinder (B u).base (digit_bound code (B u) x) n
  refine lt_of_le_of_lt ?_ hn
  rw [abs_sub_le_iff]
  unfold bitPoint
  constructor <;> linarith only [ct.1,ct.2,cu.1,cu.2,exactPrefix]

/-- The continuity assumption in grid_table_selection holds for the
Fourier transforms of the actual pushforward, for every finite path law. -/
theorem grid_fourier_continuous {c : ℕ} {w : ℕ → ℕ} {ν : Measure (BitPath K)}
    [IsFiniteMeasure ν] (code : TagCode S b) (pad : 2 ≤ c) (width : ∀ n, 0 < w n)
    (letters : ∀ n i, S n i ∈ Set.Icc (0:ℝ) ((w n : ℝ) - 1)) (ξ : ℝ) :
    Continuous (fun t : GridTable (fun i => K i / 2) (rowSites (fun i => c*w i)) id =>
      fourierAt (ν.map (bitPoint c (fun i => w i) b (gridShift t))) ξ) := by
  let T := GridTable (fun i => K i / 2) (rowSites (fun i => c*w i)) id
  let X := fun t : T => bitPoint (c:ℝ) (fun i => (w i:ℝ)) b (gridShift t)
  have hc : 2 ≤ (c:ℝ) := by exact_mod_cast pad
  have hw : ∀ i, 1 ≤ (w i:ℝ) := fun i => Nat.one_le_cast.mpr (width i)
  have cont (t : T) : Continuous (X t) :=
    bit_continuous code (grid_bit_bounds hc hw letters t)
  have phase := charPhase_continuous ξ
  have eq (t : T) : fourierAt (ν.map (X t)) ξ = ∫ x, charPhase ξ (X t x) ∂ν :=
    integral_map (cont t).measurable.aemeasurable phase.measurable.aestronglyMeasurable
  change Continuous (fun t : T => fourierAt (ν.map (X t)) ξ)
  simp_rw [eq]
  apply continuous_of_dominated (F:=fun (t : T) x => charPhase ξ (X t x)) _ _
    (integrable_const (1:ℝ))
  · exact Eventually.of_forall fun x => phase.comp (grid_point_continuous code hc hw letters x)
  · exact fun t => (phase.comp (cont t)).measurable.aestronglyMeasurable
  · exact fun _ => Eventually.of_forall fun _ => (Complex.norm_exp_ofReal_mul_I _).le

#print axioms grid_point_continuous
#print axioms grid_fourier_continuous
end
end Crease.Transfer
