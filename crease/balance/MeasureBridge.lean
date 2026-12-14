import Transform
import Support
import Decay

/-! Choosing the levels also fixes a single probability law. Its support
and identification with the coefficient limit require no growth assumption. -/
namespace Crease.Balance
open MeasureTheory Set Filter Topology
noncomputable section

/-- Concentration and positive mass in every neighborhood give both
directions of the assertion that the closed set is the support. -/
def Carries (s : Set ℝ) (μ : Measure ℝ) : Prop :=
  IsProbabilityMeasure μ ∧ μ sᶜ = 0 ∧
    ∀ x ∈ s, ∀ r : ℝ, 0 < r → 0 < μ (Metric.ball x r)

def PowerDecay (μ : Measure ℝ) (t : ℝ) : Prop :=
  ∃ C : ℝ, ∀ x : ℝ, ‖transform μ x‖ ≤ C / (max 1 |x|)^t

theorem carries_path {a : ℕ → Level} {masks : ℕ → Mask}
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) :
    Carries (limitSet a) (pathLaw a) :=
  ⟨path_probability a, path_concentrated step, fun _ hx _ hr =>
    full_support (address_measurable a) (grid_tendsto step) (address_inside step) hx hr⟩

/-- The measure is fixed once, before any frequency or decay exponent.
N at depth n is compared to the whole grid at depth n+1. -/
theorem measure_tower (masks : ℕ → Mask) :
    ∃ a : ℕ → Level, a 0 = root ∧
      (∀ n, ∃ f, a (n+1) = refineLevel (a n) (masks n) f) ∧
      IsCompact (limitSet a) ∧ limitSet a ⊆ Icc (0:ℝ) 1 ∧
      Carries (limitSet a) (pathLaw a) ∧
      (∀ x : ℝ, Tendsto (fun n => coeff (a n) x) atTop (𝓝 (transform (pathLaw a) x))) ∧
      ∀ t d : ℝ, 0 ≤ t → t ≤ 1 → 2*t < d →
        (∀ᶠ n in atTop, ((a (n+1)).P:ℝ)^d ≤ (a n).N) → PowerDecay (pathLaw a) t := by
  obtain ⟨a,start,step,decay⟩ := decay_tower masks
  refine ⟨a, start, step, compact_limitSet a start, unit_limitSet a start,
    carries_path step, coeff_limit step, ?_⟩
  intro t d ht ht' gap growth
  obtain ⟨C,hC⟩ := decay t d ht ht' gap growth
  refine ⟨C,fun x => ?_⟩
  obtain ⟨z,hz,bd⟩ := hC x
  rw [tendsto_nhds_unique (coeff_limit step x) hz]
  exact bd

#print axioms measure_tower
end
end Crease.Balance
