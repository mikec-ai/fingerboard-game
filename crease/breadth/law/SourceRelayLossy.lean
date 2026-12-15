import SourceRelayMulti
import SourceRelayFees
import SourceRelayBook
import PoolAttain

/-! Lossy relay upper bound. The tiles and rates of the lanes may all
differ. Each lane uses the physical column set of the original matrix. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {d r k W m : ℕ} {c D a : ℝ}

def capture (i : Fin d) (X : Matrix (d*r)) : Word (r*(d*r)) :=
  fun z => bits X (bandRow i (finProdFinEquiv.symm z).1) (finProdFinEquiv.symm z).2

theorem capture_bits (i : Fin d) (X : Matrix (d*r)) (j : Fin r) :
    bits (slice i (capture i X)) (bandRow i j) = bits X (bandRow i j) := by
  funext b
  simp [bits,slice,capture]

theorem capture_error (i : Fin d) (v : Word (r*(d*r))) (X : Matrix (d*r))
    (hd : ∀ j : Fin r,
      Pool.hamming (bits (slice i v) (bandRow i j)) (bits X (bandRow i j)) ≤ D*↑(d*r)) :
    Pool.hamming v (capture i X) ≤ D*↑(r*(d*r)) := by
  unfold Pool.hamming
  rw [← Equiv.sum_comp finProdFinEquiv,Fintype.sum_prod_type]
  apply le_trans _ (show ∑ _ : Fin r, D*↑(d*r) ≤ D*↑(r*(d*r)) by
    rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,mul_left_comm,← Nat.cast_mul])
  apply sum_le_sum
  intro j _
  simpa [Pool.hamming,capture,bits,slice] using hd j

private theorem tiles_congr {X Y : Matrix m} {i : Fin m} (h : bits X i = bits Y i)
    (k : ℕ) (j : Fin m) (n : ℕ) : tiles k X i j n = tiles k Y i j n := by
  induction n generalizing j with
  | zero => rfl
  | succ n ih =>
    rw [tiles,tiles,ih]
    congr 1
    ext b
    simpa [tile,bits] using congrFun h (jump j b.val)

theorem slice_lossy (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (hd : 1 ≤ d) (i : Fin d) (hk : 0 < k) (hc : 0 < c) (hD : 0 ≤ D)
    (f : Word k → ℕ) (F : Word k → Word k)
    (hf : ∀ w, 0 < f w ∧ f w ≤ W ∧ Pool.weight w ≤ c*f w)
    (kraft : ∑ w, 2^(W-f w) ≤ 2^W)
    (dist : ∀ w, Pool.hamming w (F w) ≤ D*k)
    (avg : (∑ w, prob μ k w * (f (F w):ℝ)) < k*a) :
    ∀ᵐ x ∂μ, ∀ᶠ r : ℕ in atTop, ∃ (p : Plan (d*r)) (y : Word (r*(d*r))),
      legal (quota c (d*r)) p ∧ output p = slice i y ∧ area p = (output p).card ∧
      Pool.hamming (pref (r*(d*r)) x) y ≤ D*↑(r*(d*r)) ∧ normalizedPrice p < a/d := by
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
  have build := normalized_partition_on hc (div_nonneg bp (Nat.cast_nonneg d))
    ((div_lt_div_iff_of_pos_right (Nat.cast_pos.mpr hd)).mpr ba) hk (f ∘ word)
    (fun v => (hf (word v)).1) (fun v => (hf (word v)).2.1) K (fun v => by
      rw [tile_card,wt_sum,Nat.cast_sum]
      simpa [Pool.weight] using (hf (word v)).2.2)
  rw [div_lt_iff₀ kp,mul_comm] at mean
  filter_upwards [length_average hμ g] with x lim
  filter_upwards [(side_top hd).eventually build,(side_top hd).eventually_ge_atTop k,
    eventually_gt_atTop 0,(lane_top hd).eventually (lim.eventually (gt_mem_nhds mean))]
    with r pack hm hr hl
  let v := pref (r*(d*r)) x
  obtain ⟨off,small,good⟩ := good_offsets_on x hk hm g (slice i v) (bandRow i) (row_inj i)
    (fun j a => by simp [slice,v,pref,finProdFinEquiv])
  have cmp := Nat.cast_le (α:=ℝ) |>.mpr good
  rw [Nat.cast_mul,Nat.cast_sum (s:=range (r*(d*r)))] at cmp
  have e := (div_lt_iff₀ (by positivity : (0:ℝ) < ↑(r*(d*r)))).mp hl
  have fits := le_of_lt (lt_of_le_of_lt cmp e)
  have eq : (k:ℝ)*b*↑(r*(d*r)) = k*(b/d*(↑(d*r):ℝ)^2) := by
    push_cast
    field_simp
    ring
  rw [eq] at fits
  let Y := patch F (slice i v) off
  let y := capture i Y
  have cmp' := le_of_mul_le_mul_left fits (Nat.cast_pos.mpr hk)
  obtain ⟨p,leg,_,out,dis,cheap⟩ := pack _ off _ (slice_active i y) small (by
    refine le_trans ?_ cmp'
    apply le_of_eq
    congr 1
    apply sum_congr rfl
    intro a ha
    obtain ⟨j,_,rfl⟩ := mem_image.mp ha
    have eq : aligned k (slice i y) off (bandRow i j) = aligned k Y off (bandRow i j) :=
      tiles_congr (capture_bits i Y j) _ _ _
    rw [eq]
    exact patch_mass _ _ _ hk _ _)
  exact ⟨p,y,leg,out,by rw [out]; exact dis,
    capture_error _ _ _ (fun j => patch_row_error hD F dist _ _ _),cheap⟩

/-- At every positive distortion allowance, any strictly larger price
than the constrained block infimum eventually suffices for partitions. -/
theorem lossy_upper (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 1 ≤ d) {c D a : ℝ} (hc : 0 < c) (hD : 0 < D)
    (ha : Pool.rateA (fun t => streams μ (t+1)) c D < a) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ r : ℕ in atTop, ∃ (p : Plan (d*r)) (y : Fin d → Word (r*(d*r))),
      legal (quota c (d*r)) p ∧ output p = display y ∧ area p = (output p).card ∧
      (∑ i, Pool.hamming (pref (r*(d*r)) (x i)) (y i)) ≤ D*d*↑(r*(d*r)) ∧
      normalizedPrice p < a := by
  obtain ⟨k,hk,J,R,E,slack,err,cost⟩ := Pool.rate_slack (streams μ) hd hc hD ha
  obtain ⟨b,rb,budget⟩ := Pool.split_prices hd hk cost
  have each (i : Fin d) :
      ∀ᵐ x ∂μ i, ∀ᶠ r : ℕ in atTop, ∃ (p : Plan (d*r)) (y : Word (r*(d*r))),
        legal (quota c (d*r)) p ∧ output p = slice i y ∧ area p = (output p).card ∧
        Pool.hamming (pref (r*(d*r)) x) y ≤ E i*↑(r*(d*r)) ∧ normalizedPrice p < b i/d := by
    obtain ⟨hi,hw,he⟩ := slack i
    have ep : 0 ≤ E i := le_of_mul_le_mul_right
      (by rw [zero_mul]; exact (Pool.distortion_nn (J i)).trans he.le) (Nat.cast_pos.mpr hk)
    obtain ⟨l,n,W,hl,lw,cl,nw,C,size,wt,small⟩ :=
      Cover.good_book (μ i) (hμ i) hk (J i) hc ep hi hw he (rb i)
    obtain ⟨f,F,hf,kg,dist,avg⟩ :=
      Cover.priced_cover (μ i) hl lw hc cl nw ep C size wt small
    exact slice_lossy (μ i) (hμ i) hd i hl hc ep f F hf kg dist avg
  have high := eventually_all.mpr fun i : Fin d =>
    (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually (each i)
  filter_upwards [high] with x hx
  filter_upwards [eventually_all.mpr hx] with r h
  choose p y leg out dis e fee using h
  obtain ⟨q,ok,hit,exactly,total⟩ := combine y p (fun i => ⟨leg i,out i,dis i⟩) univ
  refine ⟨q,y,ok,by simpa using hit,exactly,?_,?_⟩
  · apply (sum_le_sum (fun i _ => e i)).trans
    rw [← sum_mul]
    exact mul_le_mul_of_nonneg_right
      ((div_lt_iff₀ (Nat.cast_pos.mpr hd)).mp err).le (by positivity)
  calc
    _ = ∑ i, normalizedPrice (p i) := by
      simp only [normalizedPrice,total,Nat.cast_sum,sum_mul,sum_div]
    _ < ∑ i, b i/d := sum_lt_sum_of_nonempty (univ_nonempty_iff.mpr ⟨⟨0,hd⟩⟩) (fun i _ => fee i)
    _ < a := by rwa [← sum_div]

#print axioms lossy_upper

end
end Crease.Law.Relay
