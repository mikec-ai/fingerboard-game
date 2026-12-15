import GateSource
import SourceAssemblyCode

/-! Information and single-omission weight lower bounds hold on the
same full-measure set for every positive cap coefficient. -/
namespace Crease.Law.Gate
open MeasureTheory Filter Real Finset Crease.Entropy Crease.Entropy.Breadth
noncomputable section
open scoped Classical

theorem arranged_weight (order : AddressOrder) (L : ℕ) (w : Word (2^L)) :
    weight (arrange order L w) = Join.wt (List.ofFn w) := by
  rw [wt_sum,← Equiv.sum_comp (order L) (fun i => if w i then (1:ℕ) else 0),sum_boole]
  simp [weight,arrange]

theorem density_cut (order : AddressOrder) (L : ℕ) (x : Ω)
    {c : ℝ} (pos : 0 < c) {S : Type} [DecidableEq S] (g : Circuit (Fin L ⊕ S))
    (correct : table g (Version.start id) = source order L x)
    (cap : Capped g (Version.start id) ⌊c*L⌋₊) :
    (Join.wt (List.ofFn (pref (2^L) x)) : ℝ) / 2^L ≤ price L g * c := by
  have weightBound := capped_weight _ _ _ cap
  rw [correct,source,arranged_weight] at weightBound
  have raised : (Join.wt (List.ofFn (pref (2^L) x)) : ℝ) ≤
      (g.readout.length:ℝ)*⌊c*L⌋₊ := by exact_mod_cast weightBound
  have cost : (g.readout.length:ℝ) ≤ g.cost := by
    exact_mod_cast (show g.readout.length ≤ g.cost by unfold Circuit.cost; omega)
  have lim := raised.trans (mul_le_mul cost (Nat.floor_le (by positivity))
    (by positivity) (by positivity))
  rw [price,div_mul_eq_mul_div]
  exact div_le_div_of_nonneg_right (by linarith) (by positivity)

/-- Native lower price. Arbitrary clean scratch, cap checked by comparing
both actual executions for every single readout omission, and cost charged
in NOT, CNOT and Toffoli gates including the full reversal. -/
theorem lower (order : AddressOrder) (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) :
    ∀ᵐ x ∂μ, ∀ c : ℝ, 0 < c → ∀ a : ℝ, a < max (rate μ / log 2) (density μ / c) →
      ∀ᶠ L : ℕ in atTop, ∀ (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
        table g (Version.start id) = source order L x →
        Capped g (Version.start id) ⌊c*L⌋₊ → a < price L g := by
  filter_upwards [information order μ hμ,density_limit μ hμ] with x info wt c pos a lt
  rcases lt_max_iff.mp lt with hi|hd
  · filter_upwards [info a hi] with L h S d g out _
    exact h S d g out
  · have hd' := (lt_div_iff₀ pos).mp hd
    filter_upwards [power_top.eventually (wt.eventually_const_lt hd')] with L h S d g out cap
    push_cast at h
    exact lt_of_mul_lt_mul_right (h.trans_le (density_cut order L x pos g out cap)) pos.le

#print axioms lower
#print axioms density_cut
end
end Crease.Law.Gate
