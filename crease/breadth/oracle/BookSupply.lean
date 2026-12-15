import BookMargin
import BookZero
import SourceAssemblyPhase
import SourceRelayMiss

/-!
Supply one list for *every* sufficiently large tile counter t. Independent
ergodic marginals, even with incompatible periods, can therefore share a
single t. The two strict budgets are per k-block and may be chosen
independently. The case of exact reconstruction pays no distortion slack.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law MeasureTheory Filter
noncomputable section

private theorem disjoint {k : ℕ} {P : Pool.Source k} (J : Pool.Joint P)
    {s c e : ℝ} (hc : 0 < c) (hi : Pool.info J < s) (hr : Pool.load J.out < c*s)
    (hd : Pool.distortion J < e*k ∨ (e = 0 ∧ J = Pool.diagonal P)) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ᶠ M : ℕ in atTop,
      ∃ C : Finset (Pool.Word (M*k)), C.card ≤ 2^⌈M*s⌉₊ ∧
        (∀ v ∈ C, Pool.weight v ≤ c*⌈M*s⌉₊) ∧
        ∀ x : Fin M → Pool.Word k, Near P δ x →
          ∃ v ∈ C, Pool.hamming (flatten x) v ≤ e*(M*k : ℕ) := by
  rcases hd with h|⟨rfl,rfl⟩
  · exact eventual_codebook J hc hi hr h
  · rw [Pool.diagonal_info] at hi
    rw [Pool.diagonal_out] at hr
    exact exact_disjoint hc hi hr

theorem supply (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {k : ℕ} (hk : 0 < k) (J : Pool.Joint (prefixLaw μ k)) {i r e η : ℝ}
    (hi : Pool.info J < i) (hr : Pool.load J.out < r) (he : 0 ≤ e)
    (hd : Pool.distortion J < e*k ∨ (e = 0 ∧ J = Pool.diagonal (prefixLaw μ k)))
    (hη : 0 < η) :
    ∀ᶠ t : ℕ in atTop, let K := (t*k+1)*k
      ∃ C : Finset (Pool.Word K), C.card ≤ 2^⌈i*K/k⌉₊ ∧
        (∀ v ∈ C, Pool.weight v ≤ r*K/k) ∧ miss μ e C < η := by
  obtain ⟨s,hs,si⟩ := exists_between hi
  have ps := (Pool.info_nn J).trans_lt hs
  obtain ⟨w,hw,wr⟩ := exists_between hr
  have pw := (Pool.load_nn J.out).trans_lt hw
  let c := w/s
  have pc : 0 < c := div_pos pw ps
  have eq : c*s = w := div_mul_cancel₀ _ ps.ne'
  obtain ⟨δ,hδ,all⟩ := disjoint J pc hs (hw.trans_eq eq.symm) hd
  have lim := bad_zero μ (prefixLaw μ k) δ (spaced_near μ hμ hk hδ)
  have grow : Tendsto (fun t : ℕ => k*t) atTop atTop :=
    tendsto_atTop_mono (fun t => Nat.le_mul_of_pos_left t hk) tendsto_id
  filter_upwards [lim.eventually_lt_const hη,grow.eventually all,
    room hk ps pc si (eq.trans_lt wr)] with t tiny code slack
  obtain ⟨C,size,wt,hit⟩ := code
  obtain ⟨B,num,weight,tail⟩ := lift μ (prefixLaw μ k) δ he C size wt hit
  exact ⟨B,num.trans (Nat.pow_le_pow_right (by decide) slack.1),
    fun v hv => (weight v hv).trans slack.2,tail.trans_lt tiny⟩

#print axioms supply

end
end Crease.Entropy.Breadth.Cover
