import OracleSlide
import PoolBook

/-! The fee table is chosen once, before either the realization or
the address width. Only the positions of the row boundaries and
the selected words can depend on the sample. -/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth Filter Finset MeasureTheory
noncomputable section

structure Tariff (d K W : ℕ) (c D : ℝ) where
  hk : 0 < K
  F : Pool.Word (K*d) → Pool.Word (K*d)
  fee : Pool.Word (K*d) → ℕ
  prices : ∀ w, 0 < fee w ∧ fee w ≤ W ∧ Pool.weight w ≤ c*fee w
  kraft : ∑ w, 2^(W-fee w) ≤ 2^W
  dist : ∀ w, Pool.hamming w (F w) ≤ D*(K*d:ℕ)

variable {d K W : ℕ} {c D b : ℝ}

def affordable (p : Tariff d K W c D) (b : ℝ) (X : Fin d → Ω) (n : ℕ) :=
  ((∑ t ∈ range n, p.fee (p.F (sample K X t)) : ℕ):ℝ) ≤ ((K*d:ℕ):ℝ)*n*b

theorem tariff (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) (hc : 0 < c) (hD : 0 ≤ D)
    (hb : Pool.rateC (fun t => streams μ (t+1)) c D < b) :
    ∃ K W : ℕ, ∃ p : Tariff d K W c D,
      ∀ᵐ X ∂Measure.pi μ, ∀ᶠ n : ℕ in atTop, affordable p b X n := by
  obtain ⟨r,hr,rb⟩ := exists_between hb
  let g := (b-r)/2
  have pg : 0 < g := by unfold g; linarith
  obtain ⟨z,hz⟩ := exists_nat_gt (max r (max 1 (1/c)))
  obtain ⟨rz,hz'⟩ := max_lt_iff.mp hz
  obtain ⟨oz,cz⟩ := max_lt_iff.mp hz'
  have pz : (0:ℝ) < z := by linarith
  have pd : (0:ℝ) < d := by exact_mod_cast hd
  let η := g/(z*d)
  have pe : 0 < η := by unfold η; positivity
  obtain ⟨k,hk⟩ := exists_nat_gt (1/g)
  obtain ⟨K,m,kk,pk,C,E,card,wt,low,rare,covers⟩ := pooled_book μ hμ hd hc hD hr pe k
  let w := (K*d)*z
  have pw : (w:ℝ) = ((K*d:ℕ):ℝ)*z := Nat.cast_mul _ _
  have pkd : 0 < K*d := Nat.mul_pos pk hd
  have p : (0:ℝ) < ↑(K*d : ℕ) := by exact_mod_cast pkd
  have mw : m ≤ w := by
    have h := low.trans_le (mul_le_mul_of_nonneg_left rz.le p.le)
    rw [← pw] at h
    exact_mod_cast h.le
  have kw : K*d ≤ w := Nat.le_mul_of_pos_right _ (Nat.cast_pos.mp pz)
  have wc : ((K*d:ℕ):ℝ) ≤ c*w := by
    rw [pw]
    linarith [mul_le_mul_of_nonneg_left ((div_lt_iff₀ hc).mp cz).le p.le]
  obtain ⟨ℓ,F,prices,kraft,dist,hit⟩ := Cover.fallback pkd kw hc wc mw hD C card wt
  have ample : 1 ≤ ((K*d:ℕ):ℝ)*g := by
    apply (div_le_iff₀ pg).mp
    exact hk.le.trans (by exact_mod_cast kk.trans (Nat.le_mul_of_pos_right K hd))
  have balance : (w:ℝ)*d*η = ((K*d:ℕ):ℝ)*g := by
    rw [pw]; unfold η; field_simp; ring
  have slack : (m:ℝ)+1 + w*d*η ≤ (K*d:ℕ)*b := by
    rw [balance]; unfold g at ample ⊢; linarith
  refine ⟨K,w+1,⟨pk,F,ℓ,prices,kraft,dist⟩,?_⟩
  filter_upwards [miss_count μ hμ E rare] with X hx
  filter_upwards [hx] with n hn
  exact slide_fee E F ℓ (fun a => (prices a).2.1)
    (fun v hv => hit _ (covers v hv)) slack X n hn

#print axioms tariff
end
end Crease.Law.Oracle
