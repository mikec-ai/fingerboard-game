import AddressOrder

/-! Cost minimization is over actual capped circuits and their outputs.
The equality forces the unique lane length. Nonemptiness is proved
separately so the default value of the empty infimum cannot affect a limit. -/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth Gate MeasureTheory Filter
noncomputable section
variable {d : ℕ} {c D : ℝ}

def costs (c D : ℝ) (X : Fin d → Ω) (L : ℕ) : Set ℕ :=
  {q | ∃ (t : ℕ) (e : 2^L = d*t) (y : Fin d → Word t)
    (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
    table g (Version.start id) = laneOutput (order d) e y ∧
    Capped g (Version.start id) ⌊c*L⌋₊ ∧
    (∑ i, Pool.hamming (pref t (X i)) (y i)) ≤ D*d*t ∧ g.cost = q}

def normalized (c D : ℝ) (X : Fin d → Ω) (L : ℕ) : ℝ :=
  ((sInf (costs c D X L):ℕ):ℝ)*L / (2:ℝ)^L

theorem long_lanes (hd : 1 ≤ d) (P : ℕ → Prop) (h : ∀ᶠ t in atTop, P t) :
    ∀ᶠ L : ℕ in atTop, ∀ t : ℕ, 2^L = d*t → P t := by
  obtain ⟨N,hN⟩ := eventually_atTop.1 h
  filter_upwards [power_top.eventually_ge_atTop (d*N)] with L hL t e
  apply hN
  exact Nat.le_of_mul_le_mul_left (hL.trans_eq e) hd

theorem floor_price (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D) :
    ∀ᵐ X ∂Measure.pi μ, ∀ a < Pool.rateC (fun t => streams μ (t+1)) c D,
      ∀ᶠ L : ℕ in atTop, (costs c D X L).Nonempty → a < normalized c D X L := by
  filter_upwards [lossy_lower (order d) μ hμ hd hc hD] with X hx a ha
  filter_upwards [long_lanes hd _ (hx a ha)] with L h nonempty
  obtain ⟨t,e,y,S,inst,g,table_eq,cap,err,price_eq⟩ := Nat.sInf_mem nonempty
  unfold normalized
  rw [← price_eq]
  exact h t e L e y S inst g table_eq cap err

end
end Crease.Law.Oracle
