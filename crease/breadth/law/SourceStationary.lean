import PoolCompact
import Rate20

/-! Apply the finite and asymptotic block prices to genuine prefix laws.
This step uses no independence between consecutive blocks or lanes. -/
namespace Crease.Entropy.Breadth
open Crease.Law
open Filter MeasureTheory Real Finset Topology
noncomputable section
variable {d k l : ℕ}

def prefixLaw (μ : Measure Ω) [IsProbabilityMeasure μ] (k : ℕ) : Pool.Source k where
  p := prob μ k
  nn := fun _ => measureReal_nonneg
  total := prob_sum_one μ k

lemma marginal_pair {μ : Measure Ω} [IsProbabilityMeasure μ]
    (hs : MeasurePreserving shift μ μ) (k l : ℕ) :
    Pool.Marginals (prefixLaw μ k) (prefixLaw μ l) (prefixLaw μ (k+l)) := by
  constructor
  · intro f
    exact (block_observable μ (fun w : Word (k+l) => f (Pool.left w))).2.2.symm.trans
      (block_observable μ f).2.2
  intro g
  have right (x : Ω) : Pool.right (k:=k) (l:=l) (pref (k+l) x) = pref l (shift^[k] x) :=
    funext fun i => (orbit_index x k i.val).symm
  have a := (block_observable μ (fun w : Word (k+l) => g (Pool.right w))).2.2
  have b := block_observable μ g
  have h := hs.iterate k
  have c : (∫ x, g (pref l (shift^[k] x)) ∂μ) = ∫ x, g (pref l x) ∂μ := by
    rw [← integral_map h.measurable.aemeasurable b.1.aestronglyMeasurable, h.map_eq]
  simp_rw [right] at a
  exact a.symm.trans (c.trans b.2.2)

lemma load_linear {μ : Measure Ω} [IsProbabilityMeasure μ]
    (hs : MeasurePreserving shift μ μ) (k : ℕ) :
    Pool.load (prefixLaw μ k) = Pool.load (prefixLaw μ 1) * k := by
  induction k with
  | zero => simp [Pool.load,Pool.weight]
  | succ k ih =>
    have h := marginal_pair hs k 1
    rw [Nat.cast_succ, mul_add,mul_one,← ih]
    unfold Pool.load
    simp only [Pool.weight_split, mul_add, sum_add_distrib, h.fst, h.snd]

def streams (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)] : Pool.Process d :=
  fun k i => prefixLaw (μ i) k

theorem streams_stationary (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) : Pool.Stationary (streams μ) :=
  fun k l _ _ j => marginal_pair (hμ j).toMeasurePreserving k l

def informationRate (μ : Fin d → Measure Ω) (i : Fin d) := rate (μ i) / log 2

def loadRate (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (c : ℝ) (i : Fin d) := Pool.load (prefixLaw (μ i) 1) / c

theorem information_limit (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (i : Fin d) :
      Tendsto (fun k => Pool.hRate (streams μ k) i) atTop (𝓝 (informationRate μ i)) := by
    refine ((block_entropy_limit _ (hμ i)).div_const (log 2)).congr' (Eventually.of_forall ?_)
    intro k
    simp only [Pool.hRate,streams,prefixLaw,Pool.entropy,blockH,neg_mul]
    ring

theorem exact_rates (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 0 < d) (c : ℝ) :
    Pool.rateA (fun t => streams μ (t+1)) c 0 =
      Pool.localCost (informationRate μ) (loadRate μ c) ∧
    Pool.rateC (fun t => streams μ (t+1)) c 0 =
      Pool.poolCost (informationRate μ) (loadRate μ c) := by
  have hi := information_limit μ hμ
  have hb (i : Fin d) :
      Tendsto (fun k => Pool.wRate (streams μ k) c i) atTop (𝓝 (loadRate μ c i)) := by
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with k hk
    simp only [loadRate,Pool.wRate,streams,load_linear (hμ i).toMeasurePreserving k,
      mul_div_mul_right _ _ (by positivity : (k:ℝ) ≠ 0)]
  have lim := Pool.price_limits _ (streams_stationary μ hμ) c (le_refl 0)
  constructor
  · refine tendsto_nhds_unique lim.1 ?_
    apply Tendsto.congr' _ (Pool.average_limit
      (f := fun k i => max (Pool.hRate (streams μ k) i) (Pool.wRate (streams μ k) c i))
      (fun i => (hi i).max (hb i)))
    filter_upwards [eventually_gt_atTop 0] with k hk
    exact (Pool.exact_blocks (streams μ k) c hd hk).1.symm
  · refine tendsto_nhds_unique lim.2 ?_
    apply Tendsto.congr' _ ((Pool.average_limit (f := fun k => Pool.hRate (streams μ k)) hi).max
      (Pool.average_limit (f := fun k => Pool.wRate (streams μ k) c) hb))
    filter_upwards [eventually_gt_atTop 0] with k hk
    exact (Pool.exact_blocks (streams μ k) c hd hk).2.symm

theorem exact_gap (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 0 < d) (c : ℝ) :
    Pool.rateA (fun t => streams μ (t+1)) c 0 - Pool.rateC (fun t => streams μ (t+1)) c 0 =
      min (Pool.avg fun i => max (informationRate μ i - loadRate μ c i) 0)
          (Pool.avg fun i => max (loadRate μ c i - informationRate μ i) 0) := by
  obtain ⟨a,b⟩ := exact_rates μ hμ hd c
  rw [a,b,Pool.gap]

-- Share the equation across independently compiled consumers.
#print equations informationRate

#print axioms streams_stationary
#print axioms exact_gap

end
end Crease.Entropy.Breadth
