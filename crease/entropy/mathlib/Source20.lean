import Carried20
import Mathlib.Dynamics.Ergodic.Ergodic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.MeasureTheory.MeasurableSpace.Constructions
import Mathlib.Data.Fintype.Pi

/-! A source is a probability law on the one-sided binary shift.
Using natural logarithms on both sides changes units from bits to nats.
The infimum is over strictly positive block lengths. -/
open MeasureTheory
open scoped BigOperators
namespace Crease.Entropy

noncomputable section
def prob (μ : Measure Ω) (n : ℕ) (w : Word n) : ℝ :=
  μ.real {x | pref n x = w}

def blockH (μ : Measure Ω) (n : ℕ) : ℝ :=
  ∑ w : Word n, -prob μ n w * Real.log (prob μ n w)

def rate (μ : Measure Ω) : ℝ :=
  ⨅ n : ℕ, blockH μ (n+1) / ((n : ℝ)+1)

def normalized (n : ℕ) (x : Ω) : ℝ :=
  turns n (pref n x) * Real.log n / (n : ℝ)

theorem orbit_index (x : Ω) (i j : ℕ) : shift^[i] x j = x (i+j) := by
  induction i generalizing x with
  | zero => simp
  | succ i ih =>
    rw [Function.iterate_succ_apply, ih]
    exact congrArg x (show i+j+1 = i+1+j by omega)

theorem measurable_shift : Measurable shift :=
  measurable_pi_lambda _ fun i => measurable_pi_apply (i+1)

theorem measurable_pref (n : ℕ) : Measurable (pref n) :=
  measurable_pi_lambda _ fun i => measurable_pi_apply i.val

theorem measurable_cylinder (n : ℕ) (w : Word n) :
    MeasurableSet {x | pref n x = w} :=
  (measurable_pref n) (measurableSet_singleton w)

end
end Crease.Entropy
