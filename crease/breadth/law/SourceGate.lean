import SourceConverse
import SourceLanePrice
import GateCap

/-!
The pooled converse for actual three-stage circuits. Lane words are
read at fixed, arbitrarily permuted addresses. This proof uses the
whole truth-table count. It never deletes work assigned to other lanes.
-/
namespace Crease.Law.Gate
open MeasureTheory Filter Real Finset Crease.Entropy Crease.Entropy.Breadth
noncomputable section
open scoped Classical
variable {d k n L : ℕ} {c H : ℝ}

abbrev LaneOrder (d : ℕ) := ∀ L n : ℕ, 2^L = d*n → Bits L ≃ Fin d × Fin n

/-- Any address order specified in advance is allowed. -/
def laneOutput (ρ : LaneOrder d) (e : 2^L = d*n) (y : Fin d → Word n) (a : Bits L) :=
  y (ρ L n e a).1 (ρ L n e a).2

private lemma lane_inj (ρ : LaneOrder d) (e : 2^L = d*n) :
    Function.Injective (laneOutput ρ e) := by
  intro x y h
  funext i j
  obtain ⟨a,ha⟩ := (ρ L n e).surjective (i,j)
  simpa only [laneOutput,ha] using congrFun h a

private lemma lane_weight (ρ : LaneOrder d) (e : 2^L = d*n) (y : Fin d → Word n) :
    (weight (laneOutput ρ e y) : ℝ) = ∑ i, Pool.weight (y i) := by
  have p := Equiv.sum_comp (ρ L n e)
    (fun z => if y z.1 z.2 then (1:ℝ) else 0)
  rw [Fintype.sum_prod_type,sum_boole] at p
  exact p

private def can (ρ : LaneOrder d) (c H : ℝ) (n : ℕ) (y : Fin d → Word n) : Prop :=
  ∃ L : ℕ, ∃ e : 2^L = d*n, ∃ (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
    (g.cost:ℝ) * log ((d:ℝ)*n) ≤ H*n ∧
    Capped g (Version.start id) ⌊c*L⌋₊ ∧
    table g (Version.start id) = laneOutput ρ e y

private def plans (ρ : LaneOrder d) (c H : ℝ) (n : ℕ) (t : Tables (Fin d) k n) :=
  univ.filter fun y : Fin d → Word n =>
    can ρ c H n y ∧ ∀ i, tableLoad c (t i) = Pool.weight (y i) / (c*n) * log 2

private lemma log_eq (e : 2^L = d*n) :
    log ((d:ℝ)*n) = L*log 2 := by
  rw [← Nat.cast_mul, ← e,Nat.cast_pow,Nat.cast_ofNat,log_pow]

private lemma plan_load (ρ : LaneOrder d) (hc : 0 < c) (hn : 0 < n)
    (t : Tables (Fin d) k n) (hit : (plans ρ c H n t).Nonempty) :
    (∑ i, tableLoad c (t i)) ≤ H := by
  obtain ⟨y,hy⟩ := hit
  obtain ⟨⟨L,e,S,inst,g,paid,cap,out⟩,load⟩ := (mem_filter.mp hy).2
  have weightBound := capped_weight _ _ _ cap
  rw [out] at weightBound
  have bound : (∑ i, Pool.weight (y i)) ≤
      (g.readout.length:ℝ)*⌊c*L⌋₊ := by
    rw [← lane_weight ρ e]
    exact_mod_cast weightBound
  have cost : (g.readout.length:ℝ) ≤ g.cost := by
    exact_mod_cast (show g.readout.length ≤ g.cost by unfold Circuit.cost; omega)
  have lim := bound.trans (mul_le_mul cost (Nat.floor_le (by positivity))
    (by positivity) (by positivity))
  rw [log_eq e] at paid
  simp_rw [load]
  rw [← sum_mul,← sum_div,div_mul_eq_mul_div,div_le_iff₀ (by positivity)]
  linarith [mul_le_mul_of_nonneg_right lim Pool.log_two_pos.le,
    mul_le_mul_of_nonneg_left paid hc.le]

private lemma size_bound (ρ : LaneOrder d) (hd : 1 ≤ d) (hn : 2 ≤ n)
    (t : Tables (Fin d) k n) (g : ℕ) (room : g+2 ≤ n)
    (fit : ∀ y ∈ plans ρ c H n t, ∀ (L : ℕ) (e : 2^L = d*n),
      Version.Implemented (id : Bits L → Bits L) g (laneOutput ρ e y)) :
    ((plans ρ c H n t).card:ℝ) ≤ exp (g*(log ((d:ℝ)*n)+10) + 10*log ((d:ℝ)*n)) := by
  rcases (plans ρ c H n t).eq_empty_or_nonempty with empty|⟨y,hy⟩
  · rw [empty,card_empty,Nat.cast_zero]
    exact (exp_pos _).le
  obtain ⟨L,e,_⟩ := (mem_filter.mp hy).2.1
  have sub : (plans ρ c H n t).image (laneOutput ρ e) ⊆ Version.cheap L g := by
    intro z hz
    obtain ⟨u,hu,rfl⟩ := mem_image.mp hz
    exact Version.mem_cheap (fit u hu L e)
  have big : n ≤ 2^L := e.symm ▸ Nat.le_mul_of_pos_left n hd
  have b := (card_le_card sub).trans (Version.bits_bound L g ((by omega : g ≤ n).trans big))
  rw [card_image_of_injective _ (lane_inj ρ e)] at b
  apply (Nat.cast_le.mpr b).trans
  push_cast
  apply (log_le_iff_le_exp (by positivity)).mp
  rw [log_pow,log_eq e]
  push_cast
  have large : (1:ℝ) ≤ L := by
    have pos : 1 ≤ L := by
      by_cases zero : L = 0
      · simp [zero] at big; omega
      · omega
    exact_mod_cast pos
  have small : log 2 ≤ 1 := by linarith [log_le_sub_one_of_pos (show (0:ℝ)<2 by norm_num)]
  linarith [mul_le_mul_of_nonneg_left small (Nat.cast_nonneg g),
    mul_le_mul_of_nonneg_right large Pool.log_two_pos.le, Pool.log_two_pos]

private lemma plan_count (ρ : LaneOrder d) (hd : 1 ≤ d) (hH : 0 ≤ H)
    (c : ℝ) (k : ℕ) (ε : ℝ) (pos : 0 < ε) :
    ∀ᶠ n in atTop, ∀ t : Tables (Fin d) k n,
      ((plans ρ c H n t).card:ℝ) ≤ exp ((H+ε)*n) := by
  have aux := Lane.overhead hd (u:=1) (A:=10) (by norm_num) (by norm_num)
    (δ:=ε/3) (by positivity) H
  filter_upwards [aux,eventually_ge_atTop 2] with n est hn t
  have pd : (1:ℝ) ≤ d := by exact_mod_cast hd
  have px : 0 < log ((d:ℝ)*n) := log_pos (lt_of_lt_of_le
    (by exact_mod_cast hn : (1:ℝ) < n) (le_mul_of_one_le_left (by positivity) pd))
  let g := ⌊H*n / log ((d:ℝ)*n)⌋₊
  have paid : (g:ℝ)*log ((d:ℝ)*n) ≤ H*n :=
    (le_div_iff₀ px).mp (Nat.floor_le (by positivity))
  obtain ⟨room,fee,meta⟩ := est g (by simpa only [one_mul,Lane.lengthFee] using paid)
  have fit (y : Fin d → Word n) (hy : y ∈ plans ρ c H n t) (L : ℕ) (e : 2^L = d*n) :
      Version.Implemented (id : Bits L → Bits L) g (laneOutput ρ e y) := by
    obtain ⟨l,f,S,inst,p,h,_,out⟩ := (mem_filter.mp hy).2.1
    obtain rfl := (Nat.pow_right_inj (by decide : 2 ≤ 2)).mp (f.trans e.symm)
    exact ⟨S,inst,p,Nat.le_floor ((le_div_iff₀ px).mpr h),out⟩
  apply (size_bound ρ hd hn t g room fit).trans
  unfold Lane.lengthFee at meta
  apply exp_le_exp.mpr
  have cmp := mul_le_mul_of_nonneg_right
    (by linarith : (10:ℝ) ≤ 2*(4*d+3)) px.le
  linarith

private lemma threshold (ρ : LaneOrder d) (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) {D : ℝ} (hD : 0 ≤ D) (hH : 0 ≤ H) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ n in atTop, ∀ y : Fin d → Word n, can ρ c H n y →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n →
      d * log 2 * Pool.rateC (fun t => streams μ (t+1)) c D ≤ H := by
  apply lossy_pooled_lower μ hμ hd hD (can ρ c H)
  intro k hk
  have load : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t : Tables (Fin d) k n,
      (plans ρ c H n t).Nonempty → (∑ i, tableLoad c (t i)) ≤ H + ε := by
    intro ε pos
    filter_upwards [eventually_gt_atTop 0] with n hn t h
    exact (plan_load ρ hc hn t h).trans (le_add_of_nonneg_right pos.le)
  have cut := empirical_pooled_lower μ hμ hk c (plans ρ c H) (fun _ => H)
    (plan_count ρ hd hH c k) load
  filter_upwards [cut] with x all δ pos
  filter_upwards [all δ pos] with n bound e y cheap
  exact bound e y (mem_filter.mpr ⟨mem_univ _,cheap,fun i =>
    (observed_charges hk e x y i c).2⟩)

/-- Every fixed ordering of d lanes enjoys the pooled lossy converse.
The high probability statement is simultaneous over all large admissible
lengths, all clean scratch spaces and all candidate approximations. -/
theorem lossy_lower (ρ : LaneOrder d) (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) {D : ℝ} (hD : 0 ≤ D) :
    ∀ᵐ x ∂Measure.pi μ, ∀ a : ℝ, a < Pool.rateC (fun t => streams μ (t+1)) c D →
      ∀ᶠ n in atTop, ∀ (L : ℕ) (e : 2^L = d*n) (y : Fin d → Word n),
      ∀ (S : Type) (_ : DecidableEq S) (g : Circuit (Fin L ⊕ S)),
      table g (Version.start id) = laneOutput ρ e y →
      Capped g (Version.start id) ⌊c*L⌋₊ →
      (∑ i, Pool.hamming (pref n (x i)) (y i)) ≤ D * d * n → a < price L g := by
  let C := d * log 2 * Pool.rateC (fun t => streams μ (t+1)) c D
  let H (j : ℕ) := max 0 (C - 1/(j+1:ℝ))
  have steps := ae_all_iff.mpr fun j : ℕ => threshold ρ μ hμ hd hc hD
    (show 0 ≤ H j from le_max_left _ _)
  filter_upwards [steps] with x all a lt
  have gap : d * log 2 * a < C :=
    mul_lt_mul_of_pos_left lt (mul_pos (by positivity) Pool.log_two_pos)
  obtain ⟨j,small⟩ := exists_nat_one_div_lt (sub_pos.mpr gap)
  filter_upwards [all j] with n cut L e y S inst g out cap err
  apply lt_of_not_ge
  intro cheap
  change price L g ≤ a at cheap
  have nonneg : 0 ≤ a := le_trans (by unfold price; positivity) cheap
  have pos : 0 < C := (mul_nonneg (mul_nonneg (Nat.cast_nonneg _) Pool.log_two_pos.le)
    nonneg).trans_lt gap
  have h₁ : H j < C := max_lt pos (sub_lt_self _ (by positivity))
  have h₂ : d * log 2 * a ≤ H j := le_max_of_le_right (by linarith)
  have paid : (g.cost:ℝ) * log ((d:ℝ)*n) ≤ H j * n := by
    rw [price,div_le_iff₀ (by positivity)] at cheap
    have eq : (2:ℝ)^L = d*n := by exact_mod_cast e
    rw [eq] at cheap
    rw [log_eq e]
    linarith [mul_le_mul_of_nonneg_right cheap Pool.log_two_pos.le,
      mul_le_mul_of_nonneg_right h₂ (Nat.cast_nonneg (α:=ℝ) n)]
  exact (not_le.mpr h₁) (cut y ⟨L,e,S,inst,g,paid,cap,out⟩ err)

#print axioms lossy_lower
end
end Crease.Law.Gate
