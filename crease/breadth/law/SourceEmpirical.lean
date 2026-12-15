import SourceCyclicTables
import SourceLanePrice
import SourceAssemblyMulti
import SourceRelayCount

/-!
A converse for actual approximate outputs. Work in nats per lane length.
A budget H in these units means H / (d log 2) in bits per total input
length. All cyclic profiles of an arbitrary output are covered. Distortion
can therefore be imposed after constructing the probability-one event.
-/

namespace Crease.Entropy.Breadth
open MeasureTheory Filter Real Finset
open Law.Join (Prints)
noncomputable section
variable {d n k : ℕ} {c H u A : ℝ}

namespace Lane

private def budget (u H : ℝ) (d n : ℕ) := ⌊H*n / (u*lengthFee d n)⌋₊

private def debit (G : Finset (Fin d)) (c : ℝ) (t : Tables (Fin d) k n) :=
  ⌈(∑ i ∈ univ \ G, tableLoad c (t i)) * n / (log 2/c)⌉₊

open scoped Classical in
private def outputs (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop)
    (u c H : ℝ) (G : Finset (Fin d)) (n : ℕ) (t : Tables (Fin d) k n) :
    Finset (G → Word n) :=
  univ.filter fun w => ∃ v : Fin d → Word n, debit G c t ≤ omitted G v ∧
    R n (budget u H d n) v ∧ (fun i : G => v i) = w

private theorem fee_pos (hd : 1 ≤ d) (hn : 2 ≤ n) : 0 < lengthFee d n := by
  apply log_pos
  exact lt_of_lt_of_le (by exact_mod_cast hn : (1:ℝ) < n)
    (le_mul_of_one_le_left (by positivity) (by exact_mod_cast hd))

private theorem cap (hd : 1 ≤ d) (hc : 0 < c) (hH : 0 ≤ H)
    {R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop}
    (pu : 0 < u) (pA : 0 < A) (count : Count R u A (log 2/c))
    (G : Finset (Fin d)) (ε : ℝ) (pos : 0 < ε) :
    ∀ᶠ n in atTop, ∀ t : Tables (Fin d) k n,
      ((outputs R u c H G n t).card:ℝ) ≤
      exp ((H - (∑ i ∈ univ \ G, tableLoad c (t i)) + ε)*n) := by
  classical
  filter_upwards [count G,overhead hd pu pA (half_pos pos) H,eventually_ge_atTop 2]
    with n bound fee hn t
  have price := mul_pos pu (fee_pos hd hn)
  have paid : (budget u H d n:ℝ)*(u*lengthFee d n) ≤ H*n :=
    (le_div_iff₀ price).mp (Nat.floor_le (div_nonneg (by positivity) price.le))
  obtain ⟨room,extra,meta⟩ := fee _ paid
  apply (bound _ _ _ (fun w hw =>
    ⟨room,show ∃ v : Fin d → Word n, debit G c t ≤ omitted G v ∧
      R n (budget u H d n) v ∧ (fun i : G => v i) = w from (mem_filter.mp hw).2⟩)).trans
  have q := div_pos (log_pos (by norm_num : (1:ℝ)<2)) hc
  have removed : (∑ i ∈ univ \ G, tableLoad c (t i))*n ≤ (debit G c t:ℝ)*(log 2/c) :=
    (div_le_iff₀ q).mp (Nat.le_ceil _)
  apply exp_le_exp.mpr
  unfold lengthFee at paid meta
  linarith

private theorem eligible (hd : 1 ≤ d) (hc : 0 < c)
    {R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop} (pu : 0 < u)
    (mono : ∀ n g g' y, g ≤ g' → R n g y → R n g' y)
    (x : Fin d → Ω) (hn : 2 ≤ n) (hk : 0 < k) (e : k ≤ n) (y : Fin d → Word n)
    (cheap : ∃ g : ℕ, g*(u*log ((d:ℝ)*n)) ≤ H*n ∧ R n g y) (G : Finset (Fin d)) :
    (fun i : G => y i) ∈ outputs R u c H G n (observed hk e x y) := by
  classical
  obtain ⟨g,price,ok⟩ := cheap
  have fit : g ≤ budget u H d n :=
    Nat.le_floor ((le_div_iff₀ (mul_pos pu (fee_pos hd hn))).mpr price)
  refine mem_filter.mpr ⟨mem_univ _,y,?_,mono _ _ _ _ fit ok,rfl⟩
  apply Nat.ceil_le.mpr
  apply le_of_eq
  rw [omitted,Nat.cast_sum,sum_mul,sum_div]
  refine sum_congr rfl fun i _ => ?_
  rw [(observed_charges hk e x y i c).2]
  have w : Law.Pool.weight (y i) = (Law.Join.wt (List.ofFn (y i)):ℝ) := by
    simp [Law.Pool.weight,wt_sum]
  rw [w]
  have p : 0 < log 2 := log_pos (by norm_num)
  have nn : 0 < (n:ℝ) := by positivity
  field_simp
  ring

end Lane

theorem native_empirical (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) {c H : ℝ} (hc : 0 < c) (hH : 0 ≤ H)
    (R : (n : ℕ) → ℕ → (Fin d → Word n) → Prop) {u A : ℝ} (pu : 0 < u) (pA : 0 < A)
    (mono : ∀ n g g' y, g ≤ g' → R n g y → R n g' y)
    (count : Lane.Count R u A (log 2/c)) {k : ℕ} (hk : 0 < k) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n,
      (∃ g : ℕ, g*(u*log ((d:ℝ)*n)) ≤ H*n ∧ R n g y) →
      ∑ i, max (rate (μ i) - residual (observed hk e x y i).joint)
        (tableLoad c (observed hk e x y i)) ≤ H + δ := by
  have cut := empirical_lower μ hμ hk c (Lane.outputs R u c H)
    (fun _ => H) (Lane.cap hd hc hH pu pA count)
  filter_upwards [cut] with x all δ pos
  filter_upwards [all δ pos,eventually_ge_atTop 2] with n step hn e y cheap
  exact step e y (Lane.eligible hd hc pu mono x hn hk e y cheap)

/-- Every approximate word actually printed by the join machine obeys
the empirical bound, under the precise rounded global cap. -/
theorem assembly_empirical (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) (hH : 0 ≤ H) (hk : 0 < k) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n,
      (∃ g : ℕ, g*log ((d:ℝ)*n) ≤ H*n ∧ Prints (assemblyCap c (d*n)) g (assembled y)) →
      ∑ i, max (rate (μ i) - residual (observed hk e x y i).joint)
        (tableLoad c (observed hk e x y i)) ≤ H + δ := by
  let R (n g : ℕ) (y : Fin d → Word n) := Prints (assemblyCap c (d*n)) g (assembled y)
  have mono : ∀ n g g' y, g ≤ g' → R n g y → R n g' y := by
    rintro n g g' y le ⟨i,p,h,r,fee,out⟩
    exact ⟨i,p,h,r,fee.trans le,out⟩
  have cnt : Lane.Count R 1 3 (log 2/c) := by
    intro G
    filter_upwards [assembly_global_cap hd hc,eventually_ge_atTop 2] with n ok hn g K D valid
    exact Lane.count_exp (K:=K) (g:=g) (div_pos (log_pos (by norm_num)) hc) ok.2 ok.1 hd hn G D valid
  simpa only [R,one_mul] using native_empirical μ hμ hd hc hH R zero_lt_one
    (by norm_num) mono cnt hk

/-- The same conclusion for actual legal relay plans including repeated
deliveries. The factor one half converts log(total length) to log(side). -/
theorem relay_empirical (μ : Fin d → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hd : 1 ≤ d) (hc : 0 < c) (hH : 0 ≤ H) (hk : 0 < k) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : Fin d → Word n,
      (∃ g : ℕ, g*((1/2)*log ((d:ℝ)*n)) ≤ H*n ∧ Law.Relay.prints d c n g y) →
      ∑ i, max (rate (μ i) - residual (observed hk e x y i).joint)
        (tableLoad c (observed hk e x y i)) ≤ H + δ := by
  refine native_empirical μ hμ hd hc hH (Law.Relay.prints d c) (by norm_num)
    (by norm_num) ?_ (Law.Relay.lane_count hd hc) hk
  rintro n g g' y le ⟨r,e,p,h,fee,out⟩
  exact ⟨r,e,p,h,fee.trans le,out⟩

#print axioms native_empirical
#print axioms assembly_empirical
#print axioms relay_empirical
end
end Crease.Entropy.Breadth
