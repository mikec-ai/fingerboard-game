import OraclePrice
import OracleTariff
import AlignRebuild
import AddressCompiler
import RowPack
import Scale

/-! Assemble the implementation upper bound, including row fringes,
literal escapes, the mask bank, preparation and uncomputation. -/
namespace Crease.Law.Oracle
open Crease.Entropy Crease.Entropy.Breadth Gate MeasureTheory Filter
noncomputable section
variable {d K W : ℕ} {c D b a : ℝ}

theorem Tariff.cap (p : Tariff d K W c D) {S B : ℕ} (h : (S:ℝ)*c ≤ B)
    (w : Pool.Word (K*d)) : S * Join.wt (List.ofFn w) ≤ B * p.fee w := by
  have weight : (Join.wt (List.ofFn w):ℝ) = Pool.weight w := by
    rw [wt_sum,Pool.weight,Nat.cast_sum]; simp
  have bound := mul_le_mul_of_nonneg_left (p.prices w).2.2 (Nat.cast_nonneg (α:=ℝ) S)
  rw [← weight,← mul_assoc] at bound
  exact_mod_cast bound.trans (mul_le_mul_of_nonneg_right h (Nat.cast_nonneg (p.fee w)))

theorem compile (δ : ℕ) (p : Tariff (2^δ) K W c D) (X : Fin (2^δ) → Ω)
    (hc : 0 < c) (hD : 0 ≤ D) (hb : 0 ≤ b) (ba : b < a)
    (low : ∀ᶠ t : ℕ in atTop, affordable p b X t) :
    ∀ᶠ L : ℕ in atTop, (costs c D X L).Nonempty ∧ normalized c D X L < a := by
  have hd : 0 < (2:ℕ)^δ := by positivity
  filter_upwards [oracle_scale δ W (K*2^δ) hb ba hc, long_lanes hd _ low] with L hL big
  obtain ⟨n,u,k,S,split,eq,room,ws,pos,cap,hc',limit⟩ := hL
  subst k
  have e : 2^L = 2^δ*(2^n*2^u) := by rw [← split,pow_add,pow_add]; ring
  have fit := (Nat.le_mul_of_pos_right K hd).trans room
  obtain ⟨y,off,small,err,fee⟩ := reconstruct (R:=2^n) hd p.hk fit hD X p.F p.fee p.dist (big _ e)
  have plan := packed (rows y) off (Nat.mul_pos p.hk hd) small p.fee (fun w => (p.prices w).1)
    (fun w => (p.prices w).2.1) p.kraft (p.cap hc') pos cap ws
  obtain ⟨S',inst,g,budget,legal,correct⟩ := lane_packed split.symm e y plan
  have valid : g.cost ∈ costs c D X L := ⟨_,e,y,S',inst,g,correct,legal,err,rfl⟩
  have size : (2:ℝ)^L = (↑((2:ℕ)^δ):ℝ)*↑((2:ℕ)^n*2^u) := by exact_mod_cast e
  have upper := limit (charge p.fee (rows y) off) (by rw [size]; exact fee)
  rw [pow_add 2 u δ] at upper
  refine ⟨⟨_,valid⟩,lt_of_le_of_lt ?_ upper⟩
  exact div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr ((Nat.sInf_le valid).trans budget))
      (by positivity)) (by positivity)

theorem upper (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) {δ : ℕ} (dims : d = 2^δ)
    (hc : 0 < c) (hD : 0 ≤ D) (ha : Pool.rateC (fun t => streams μ (t+1)) c D < a) :
    ∀ᵐ X ∂Measure.pi μ, ∀ᶠ L : ℕ in atTop,
      (costs c D X L).Nonempty ∧ normalized c D X L < a := by
  subst d
  obtain ⟨b,hb,ba⟩ := exists_between ha
  obtain ⟨K,W,p,ok⟩ := tariff μ hμ (Nat.one_le_iff_ne_zero.mpr (by positivity)) hc hD hb
  have nn := (Pool.rate_factor (fun t => streams μ (t+1)) hc hD).1.trans hb.le
  filter_upwards [ok] with X hx
  exact compile δ p X hc hD nn ba hx

#print axioms upper
end
end Crease.Law.Oracle
