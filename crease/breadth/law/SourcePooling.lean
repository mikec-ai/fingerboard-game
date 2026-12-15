import SourceProfile
import SourceCost

/-!
Two ways of paying for the same approximating outputs. Independent lanes
give a common information bound. Charging the entire load on the whole
plan suffices for a pooled lower bound. Deducting outside loads from each
projected budget gives a sum of separate maxima instead.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
noncomputable section
variable {ι : Type} [Fintype ι] {T : ℕ → Type} {types : (n : ℕ) → Finset (T n)}

/-- In particular this admits d 4^k joint counts for any fixed d and k. -/
theorem small_profiles_poly (q : ℕ)
    (cap : ∀ᶠ n in atTop, (types n).card ≤ (n+1)^q) : SmallProfiles types := by
  intro ε pos
  filter_upwards [cap,log_linear_cap (c:=2*q) pos,eventually_ge_atTop 2] with n count low hn
  apply (Nat.cast_le.mpr count).trans
  push_cast
  apply (log_le_iff_le_exp (by positivity)).mp
  rw [log_pow]
  have big : (2:ℝ) ≤ n := by exact_mod_cast hn
  have le : log ((n:ℝ)+1) ≤ log ((n:ℝ)^2) := log_le_log (by positivity) (by nlinarith)
  rw [log_pow] at le
  push_cast at le
  linarith [mul_le_mul_of_nonneg_left le (Nat.cast_nonneg (α:=ℝ) q)]

variable {P : ℕ → Type} {X : ℕ → Type} [∀ n, DecidableEq (X n)]

/-- Outputs need only be counted once. For each output count all compatible
targets, allowing unrestricted overlap between these sets. -/
theorem profile_cover_bound
    (plans : (n : ℕ) → T n → Finset (P n)) (targets : (n : ℕ) → T n → P n → Finset (X n))
    (fee slack : (n : ℕ) → T n → ℝ)
    (hc : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((plans n t).card : ℝ) ≤ exp ((fee n t + ε)*n))
    (hv : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n, ∀ p ∈ plans n t,
      ((targets n t p).card : ℝ) ≤ exp ((slack n t + ε)*n)) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (((plans n t).biUnion (targets n t)).card : ℝ) ≤ exp ((fee n t + slack n t + ε)*n) := by
  intro ε pos
  filter_upwards [hc (ε/2) (by positivity),hv (ε/2) (by positivity)] with n sizes vols t ht
  have upper : ((plans n t).biUnion (targets n t)).card ≤
      ∑ p ∈ plans n t, (targets n t p).card := card_biUnion_le
  apply (Nat.cast_le.mpr upper).trans
  rw [Nat.cast_sum]
  apply (sum_le_sum (vols t ht)).trans
  rw [sum_const,nsmul_eq_mul]
  apply (mul_le_mul_of_nonneg_right (sizes t ht) (exp_pos _).le).trans
  rw [← exp_add, show (fee n t + ε/2)*n + (slack n t + ε/2)*n =
        (fee n t + slack n t + ε)*n by ring]

/-- A pooled machine need only pay for the total load. No intermediate
subset deletion hypothesis appears in the two resulting tests. -/
theorem pooled_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (small : SmallProfiles types)
    (D : (n : ℕ) → T n → Finset (ι → Word n))
    (budget : (n : ℕ) → T n → ℝ) (load uncertainty : (n : ℕ) → T n → ι → ℝ)
    (hc : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((D n t).card : ℝ) ≤ exp ((budget n t + (∑ i, uncertainty n t i) + ε)*n))
    (hl : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (D n t).Nonempty → (∑ i, load n t i) ≤ budget n t + ε) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (fun i => pref n (x i)) ∈ D n t →
      max (∑ i, (rate (μ i) - uncertainty n t i)) (∑ i, load n t i) ≤ budget n t + δ := by
  classical
  let G := (univ : Finset ι)
  let D' (n : ℕ) (t : T n) := (D n t).image fun w => fun i : G => w i
  let r (n : ℕ) (t : T n) := budget n t + (∑ i, uncertainty n t i)
  have cap : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((D' n t).card : ℝ) ≤ exp ((r n t + ε)*n) := by
    intro ε pos
    filter_upwards [hc ε pos] with n h t ht
    exact (Nat.cast_le.mpr card_image_le).trans (h t ht)
  filter_upwards [profile_dictionary_lower μ hμ small G D' r cap] with x all δ pos
  filter_upwards [all δ pos,hl δ pos] with n info cost t ht hit
  have lower := info t ht (mem_image.mpr ⟨_,hit,rfl⟩)
  refine max_le ?_ (cost t ht ⟨_,hit⟩)
  rw [sum_sub_distrib]
  dsimp [r,G] at lower
  linarith

#print axioms pooled_lower
#print axioms small_profiles_poly
#print axioms profile_cover_bound

end
end Crease.Entropy.Breadth
