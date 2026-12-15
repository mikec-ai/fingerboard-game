import SourceRelayPatch
import SourceAssemblyFees

/-! A fixed list with a bounded distortion radius can be compiled
directly into native disjoint relays. The fallback price is proportional
to the uncovered source probability. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {k n W : ℕ} {c D a : ℝ}

theorem priced_reconstruction (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) (hk : 0 < k) (hc : 0 < c) (hd : 0 ≤ D)
    (f : Word k → ℕ) (F : Word k → Word k)
    (hf : ∀ w, 0 < f w ∧ f w ≤ W ∧ Pool.weight w ≤ c*f w)
    (kraft : ∑ w, 2^(W-f w) ≤ 2^W)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*k)
    (avg : (∑ w, prob μ k w * (f (F w):ℝ)) < k*a) :
    ∀ᵐ x ∂μ, ∀ᶠ m : ℕ in atTop, ∃ p : Plan m, legal (quota c m) p ∧
      (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧ area p = (output p).card ∧
      errors (source m x) (output p) ≤ D*(m:ℝ)^2 ∧ normalizedPrice p < a := by
  let g := f ∘ F
  let e := ∑ w, prob μ k w * (g w:ℝ)
  have ee : e < (k:ℝ)*a := avg
  have nn : 0 ≤ e := sum_nonneg fun _ _ => mul_nonneg measureReal_nonneg (Nat.cast_nonneg _)
  have kp : (0:ℝ) < k := Nat.cast_pos.mpr hk
  rw [mul_comm,← div_lt_iff₀ kp] at ee
  obtain ⟨b,mean,ba⟩ := exists_between ee
  have bp := (div_nonneg nn kp.le).trans mean.le
  have K : (∑ v : Tile k, 2^(W - (f ∘ word) v)) ≤ (2:ℕ)^W := by
    apply le_trans _ kraft
    exact le_of_eq (Fintype.sum_equiv word _ _ (fun _ => rfl))
  have build := normalized_partition hc bp ba hk (f ∘ word)
    (fun v => (hf (word v)).1) (fun v => (hf (word v)).2.1) K (fun v => by
      rw [tile_card,wt_sum,Nat.cast_sum]
      simpa [Pool.weight] using (hf (word v)).2.2)
  rw [div_lt_iff₀ kp,mul_comm] at mean
  filter_upwards [length_average hμ g] with x lim
  filter_upwards [build,eventually_ge_atTop k,
    square_top.eventually (lim.eventually (gt_mem_nhds mean))] with m pack hm hl
  obtain ⟨off,small,good⟩ := good_offsets x hk hm g
  have mp := hk.trans_le hm
  have cmp := Nat.cast_le (α:=ℝ) |>.mpr good
  rw [Nat.cast_mul,Nat.cast_sum (s:=range (m*m))] at cmp
  have step := (div_lt_iff₀ (by positivity : (0:ℝ) < ↑(m*m))).mp hl
  rw [mul_assoc, Nat.cast_mul, ← pow_two (m:ℝ)] at step
  have cost := le_of_mul_le_mul_left (cmp.trans step.le) kp
  obtain ⟨p,ok,nz,out,dis,fee⟩ := pack (patch F (source m x) off) off small (by
    simp_rw [patch_mass _ _ _ hk]
    exact cost)
  refine ⟨p,ok,nz,by rw [out]; exact dis,?_,fee⟩
  rw [out]
  exact patch_error hd F dist _ _

/-- A finite codebook of size ≤2ⁿ with weight ≤cn per entry. The
distortion budget is global on the delivered matrix, without slack.
No assumption on independence of aligned blocks is needed. -/
theorem cover_upper (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (hk : 0 < k) (hw : k ≤ W) (hc : 0 < c) (hcw : (k : ℝ) ≤ c*W)
    (hn : n ≤ W) (hd : 0 ≤ D) (C : Finset (Word k)) (hC : C.card ≤ 2^n)
    (hh : ∀ v ∈ C, Pool.weight v ≤ c*n)
    (cost : (n:ℝ)+1+W*Cover.miss μ D C < k*a) :
    ∀ᵐ x ∂μ, ∀ᶠ m : ℕ in atTop, ∃ p : Plan m, legal (quota c m) p ∧
      (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧ area p = (output p).card ∧
      errors (source m x) (output p) ≤ D*(m:ℝ)^2 ∧ normalizedPrice p < a := by
  obtain ⟨f,F,h,K,dist,avg⟩ := Cover.priced_cover μ hk hw hc hcw hn hd C hC hh cost
  exact priced_reconstruction μ hμ hk hc hd f F h K dist avg

#print axioms cover_upper
end
end Crease.Law.Relay
