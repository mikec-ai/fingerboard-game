import ReceiverConverse
import ReceiverRestrict
import ReceiverSlopes

/-! Sharp capacity for weighted readings. The upper bound is on arbitrary
Borel sets of positive mass. The lower bound includes a compact carrier,
one full-support measure and the ordinary finite-code growth limit. -/
namespace Crease.Balance
open MeasureTheory Filter Set Topology
noncomputable section

variable {h : ℕ} {w : Fin h → ℝ}

theorem borel_receiver_cap (hh : 2 ≤ h) (nz : ∀ i, w i ≠ 0)
    {E : Set ℝ} (meas : MeasurableSet E) (unique : UniqueReading w E)
    {μ : Measure ℝ} (prob : IsProbabilityMeasure μ) (mass : μ E ≠ 0)
    {t : ℝ} (decay : PowerDecay μ t) : 2*t ≤ 1 / (h:ℝ) := by
  by_contra! over
  obtain ⟨K,sub,ν,compact,law,powers⟩ :=
    restrict_powers hh prob meas mass (decay_forces_powers hh decay over)
  exact no_compact_reading hh nz compact law powers fun x y hx hy =>
    unique x y (fun i => sub (hx i)) (fun i => sub (hy i))

/-- Fourier powers witnessed on some uniquely decodable Borel set.
We use full probability on the carrier, without requiring compactness. -/
def achievable (w : Fin h → ℝ) (s : ℝ) : Prop :=
  ∃ E : Set ℝ, ∃ μ : Measure ℝ, MeasurableSet E ∧ UniqueReading w E ∧
    IsProbabilityMeasure μ ∧ μ Eᶜ = 0 ∧ ∀ t : ℝ, 0 ≤ t → 2*t < s → PowerDecay μ t

theorem receiver_achievable {s : ℝ} (has : HasReceiver w s) : achievable w s := by
  obtain ⟨E,μ,compact,_,law,unique,_,decay⟩ := has
  exact ⟨E,μ,compact.measurableSet,unique,law.1,law.2.1,decay⟩

theorem achievable_cap (hh : 2 ≤ h) (nz : ∀ i, w i ≠ 0) {s : ℝ}
    (hs : achievable w s) : s ≤ 1 / (h:ℝ) := by
  obtain ⟨E,μ,meas,unique,prob,supp,decay⟩ := hs
  by_contra! gap
  have mass : μ E ≠ 0 := by
    haveI := prob
    intro zero
    have le := measure_union_le (μ := μ) E Eᶜ
    simp [zero, supp] at le
  obtain ⟨d,over,less⟩ := exists_between gap
  have pd : 0 < d := lt_trans (by positivity) over
  have test := borel_receiver_cap hh nz meas unique prob mass
    (decay (d/2) (by positivity) (by linarith))
  linarith

theorem integer_independent_nonzero (ind : IntegerIndependent w) (i : Fin h) : w i ≠ 0 := by
  intro eq
  have bad := ind (fun j => if j = i then 1 else 0) (by simp [eq]) i
  simp at bad

theorem independent_sharp (hh : 2 ≤ h) (ind : IntegerIndependent w) :
    Tendsto (codeRatio w) atTop (𝓝 (1 / (h:ℝ))) ∧
    HasReceiver w (1 / (h:ℝ)) ∧
    IsGreatest {s | achievable w s} (1 / (h:ℝ)) := by
  have has := independent_receiver hh ind
  have lim := code_limit w
  rw [independent_exponent hh ind] at lim
  exact ⟨lim,has,receiver_achievable has,fun _ hs =>
    achievable_cap hh (integer_independent_nonzero ind) hs⟩

theorem slope_sharp {t : ℝ} (ht : t ≠ 0) (hp : t ≠ 1) (hm : t ≠ -1) :
    Tendsto (codeRatio ![(1:ℝ),t]) atTop (𝓝 (1/2)) ∧
    HasReceiver ![(1:ℝ),t] (1/2) ∧
    IsGreatest {s | achievable ![(1:ℝ),t] s} (1/2) := by
  have lim := code_limit ![(1:ℝ),t]
  rw [slope_exponent ht hp hm] at lim
  have has := slope_receiver ht hp hm
  refine ⟨lim,has,receiver_achievable has,?_⟩
  intro s hs
  have nz : ∀ i, ![(1:ℝ),t] i ≠ 0 := by intro i; fin_cases i <;> simp [ht]
  simpa using achievable_cap (by decide) nz (s := s) hs

/-- A single example where exact integer observations are injective but
the best Borel receiver has Fourier dimension 1/2. -/
theorem sqrt_counterexample :
    Function.Injective (fun x : Fin 2 → ℤ => ∑ i, sqrtWeights i * (x i:ℝ)) ∧
    Tendsto (codeRatio sqrtWeights) atTop (𝓝 (1/2)) ∧
    HasReceiver sqrtWeights (1/2) ∧
    IsGreatest {s | achievable sqrtWeights s} (1/2) := by
  have ind : IntegerIndependent sqrtWeights := by
    intro z eq i
    have e : z = (fun _ => 0) := sqrt_integer_injective (by simpa using eq)
    exact congrFun e i
  exact ⟨sqrt_integer_injective, by simpa using independent_sharp (by decide) ind⟩

#print axioms borel_receiver_cap
#print axioms independent_sharp
#print axioms slope_sharp
#print axioms sqrt_counterexample
end
end Crease.Balance
