import SourceRelayAlign
import SourceAssemblyCode

/-! Pin price on a square prefix of a stationary ergodic binary source.
The converse allows overlaps. Achievability realizes an exact partition. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {m k : ℕ} {c : ℝ}

theorem source_card (m : ℕ) (x : Ω) :
    (source m x).card = Join.wt (List.ofFn (pref (m*m) x)) := by
  rw [source, matrix, card_filter, wt_sum]
  exact Fintype.sum_equiv finProdFinEquiv _ _ (fun _ => rfl)

theorem tile_card (v : Tile k) : v.card = Join.wt (List.ofFn (word v)) := by
  rw [wt_sum]
  simp [word, ← card_filter]

def threshold (μ : Measure Ω) (c : ℝ) := max (rate μ / log 2) (density μ / c)

theorem load_bound (hc : 0 < c) (hw : 0 ≤ width m) {p : Plan m}
    (ok : legal (quota c m) p) :
    ((output p).card:ℝ) / (↑(m*m):ℝ) / c ≤ normalizedPrice p := by
  have h : ((output p).card:ℝ) ≤ (price p:ℝ) * quota c m := by
    exact_mod_cast (serves_le p).trans (total_weight ok)
  rw [Nat.cast_mul, normalizedPrice, div_le_iff₀' hc] -- normalize common denominator
  rw [← mul_div_assoc, pow_two]
  apply div_le_div_of_nonneg_right _ (by positivity)
  apply h.trans
  rw [mul_left_comm c]
  exact mul_le_mul_of_nonneg_left (Nat.floor_le (mul_nonneg hc.le hw)) (by positivity)

variable (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)

include hμ in
theorem lower (hc : 0 < c) :
    ∀ᵐ x ∂μ, ∀ a : ℝ, a < threshold μ c → ∀ᶠ m : ℕ in atTop, ∀ p : Plan m,
      legal (quota c m) p → output p = source m x → a < normalizedPrice p := by
  filter_upwards [information μ hμ,density_limit μ hμ] with x info freq a ha
  rcases lt_max_iff.mp ha with h|h
  · filter_upwards [info a h] with m large p _ out
    exact large p out
  have low := ((freq.comp square_top).div_const c).eventually (lt_mem_nhds h)
  filter_upwards [low,width_top.eventually_ge_atTop 0] with m l hw p ok out
  have bound := load_bound hc hw ok
  rw [out,source_card] at bound
  exact lt_of_lt_of_le l bound

include hμ in
theorem upper (hc : 0 < c) {a : ℝ} (ha : threshold μ c < a) :
    ∀ᵐ x ∂μ, ∀ᶠ m : ℕ in atTop, ∃ p : Plan m,
      legal (quota c m) p ∧ (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧
      output p = source m x ∧ area p = (source m x).card ∧ normalizedPrice p < a := by
  obtain ⟨b,hb,ba⟩ := exists_between ha
  obtain ⟨k,W,hk,f,hf,kraft,avg⟩ := priced μ hμ hc hb
  have nonneg : 0 ≤ density μ := by
    exact integral_nonneg (fun _ => by split <;> norm_num)
  have bp : 0 ≤ b := (div_nonneg nonneg hc.le).trans ((le_max_right _ _).trans hb.le)
  have K : (∑ v : Tile k, 2^(W - (f ∘ word) v)) ≤ (2:ℕ)^W := by
    apply le_trans _ kraft
    exact le_of_eq (Fintype.sum_equiv word _ _ (fun _ => rfl))
  have build := normalized_partition hc bp ba hk (f ∘ word)
    (fun v => (hf (word v)).1) (fun v => (hf (word v)).2.1) K
    (fun v => by rw [tile_card]; exact (hf (word v)).2.2)
  filter_upwards [length_average hμ f] with x lim
  filter_upwards [build,eventually_ge_atTop k,
    square_top.eventually (lim.eventually (gt_mem_nhds avg))] with m pack hm hl
  obtain ⟨off,small,good⟩ := good_offsets x hk hm f
  apply pack _ off small
  have mp := hk.trans_le hm
  have cmp := Nat.cast_le (α:=ℝ) |>.mpr good
  rw [Nat.cast_mul,Nat.cast_sum (s:=range (m*m))] at cmp
  have e := (div_lt_iff₀ (by positivity : (0:ℝ) < ↑(m*m))).mp hl
  apply le_of_mul_le_mul_left _ (Nat.cast_pos.mpr hk : 0 < (k:ℝ))
  apply cmp.trans
  rw [mul_assoc, Nat.cast_mul, ← pow_two (m:ℝ)] at e
  exact e.le

include hμ in
/-- Strict lower and upper cuts hold simultaneously, almost surely.
The lower cut even allows empty relays and repeated deliveries.
The upper cut uses neither. -/
theorem relay_cuts (hc : 0 < c) :
    ∀ᵐ x ∂μ, (∀ a : ℝ, a < threshold μ c → ∀ᶠ m : ℕ in atTop, ∀ p : Plan m,
      legal (quota c m) p → output p = source m x → a < normalizedPrice p) ∧
    (∀ b : ℝ, threshold μ c < b → ∀ᶠ m : ℕ in atTop, ∃ p : Plan m,
      legal (quota c m) p ∧ (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧
      output p = source m x ∧ area p = (source m x).card ∧ normalizedPrice p < b) := by
  have steps := ae_all_iff.mpr fun k : ℕ => upper μ hμ hc
    (a:=threshold μ c + 1/(k+1:ℝ)) (lt_add_of_pos_right _ (by positivity))
  filter_upwards [lower μ hμ hc,steps] with x low high
  refine ⟨low,fun b hb => ?_⟩
  obtain ⟨k,small⟩ := exists_nat_one_div_lt (sub_pos.mpr hb)
  filter_upwards [high k] with m ok
  obtain ⟨p,h₁,h₂,h₃,h₄,h₅⟩ := ok
  exact ⟨p,h₁,h₂,h₃,h₄,h₅.trans (by linarith)⟩

/-- At zero quota the minimum of the empty set defaults to 0.
The cuts above give explicit feasible plans for every sufficiently large size. -/
def prices (once : Bool) (B : ℕ) (X : Matrix m) : Set ℕ :=
  {t | ∃ p : Plan m, legal B p ∧ output p = X ∧ (once → area p = X.card) ∧ price p = t}

def optimum (once : Bool) (B : ℕ) (X : Matrix m) := sInf (prices once B X)

include hμ in
/-- Both native optima converge after normalization, for the whole
sequence of side lengths. The source entropy rate is in nats here. -/
theorem relay_rate (hc : 0 < c) :
    ∀ᵐ x ∂μ, ∀ once : Bool,
      Tendsto (fun m : ℕ => (optimum once (quota c m) (source m x):ℝ) * width m / (m:ℝ)^2)
        atTop (𝓝 (max (rate μ / log 2) (density μ / c))) := by
  filter_upwards [relay_cuts μ hμ hc] with x cuts once
  apply tendsto_order.mpr
  constructor
  · intro a lt
    filter_upwards [cuts.1 a lt,cuts.2 (threshold μ c + 1) (by linarith)] with m low high
    obtain ⟨p,leg,_,out,dis,_⟩ := high
    have witness : (prices once (quota c m) (source m x)).Nonempty :=
      ⟨price p,p,leg,out,fun _ => dis,rfl⟩
    obtain ⟨q,hq,eq,_,ismin⟩ := Nat.sInf_mem witness
    rw [optimum,← ismin]
    exact low q hq eq
  · intro b gt
    filter_upwards [cuts.2 b gt,width_top.eventually_ge_atTop 0] with m high hw
    obtain ⟨p,leg,_,out,dis,hp⟩ := high
    have witness : price p ∈ prices once (quota c m) (source m x) :=
      ⟨p,leg,out,fun _ => dis,rfl⟩
    apply lt_of_le_of_lt _ hp
    exact div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (Nat.sInf_le witness)) hw) (by positivity)

#print axioms relay_cuts
#print axioms relay_rate

end
end Crease.Law.Relay
