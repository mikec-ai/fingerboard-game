import SourceRelayLanes

/-! Each lane may have a different code, tile length and chosen row
offsets. The column universe, dimensions and physical cap stay fixed. -/
namespace Crease.Law.Relay
open Filter Topology Finset MeasureTheory Real Crease.Entropy Crease.Entropy.Breadth
noncomputable section
variable {d r B : ℕ} {c : ℝ}

theorem side_top (hd : 0 < d) : Tendsto (fun r : ℕ => d*r) atTop atTop :=
  tendsto_atTop.mpr (fun n => (eventually_ge_atTop n).mono fun r h =>
    h.trans (Nat.le_mul_of_pos_left r hd))

theorem lane_top (hd : 0 < d) : Tendsto (fun r : ℕ => r*(d*r)) atTop atTop :=
  tendsto_id.atTop_mul_atTop₀ (side_top hd)

theorem slice_upper (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    (hd : 0 < d) (i : Fin d) (hc : 0 < c) {a : ℝ} (ha : threshold μ c < a) :
    ∀ᵐ x ∂μ, ∀ᶠ r : ℕ in atTop, ∃ p : Plan (d*r),
      legal (quota c (d*r)) p ∧ output p = slice i (pref (r*(d*r)) x) ∧
      area p = (output p).card ∧ normalizedPrice p < a/d := by
  obtain ⟨b,hb,ba⟩ := exists_between ha
  obtain ⟨k,W,hk,f,hf,kraft,avg⟩ := priced μ hμ hc hb
  have nonneg : 0 ≤ density μ := integral_nonneg (fun _ => by split <;> norm_num)
  have bp : 0 ≤ b := (div_nonneg nonneg hc.le).trans ((le_max_right _ _).trans hb.le)
  have K : (∑ v : Tile k, 2^(W - (f ∘ word) v)) ≤ (2:ℕ)^W := by
    apply le_trans _ kraft
    exact le_of_eq (Fintype.sum_equiv word _ _ (fun _ => rfl))
  have build := normalized_partition_on hc (div_nonneg bp (Nat.cast_nonneg d))
    ((div_lt_div_iff_of_pos_right (Nat.cast_pos.mpr hd)).mpr ba) hk (f ∘ word)
    (fun v => (hf (word v)).1) (fun v => (hf (word v)).2.1) K
    (fun v => by rw [tile_card]; exact (hf (word v)).2.2)
  filter_upwards [length_average hμ f] with x lim
  filter_upwards [(side_top hd).eventually build,(side_top hd).eventually_ge_atTop k,
    eventually_gt_atTop 0,(lane_top hd).eventually (lim.eventually (gt_mem_nhds avg))]
    with r pack hm hr hl
  let v := pref (r*(d*r)) x
  obtain ⟨off,small,good⟩ := good_offsets_on x hk hm f (slice i v) (bandRow i) (row_inj i)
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
  obtain ⟨p,leg,_,out,dis,cheap⟩ := pack _ off _ (slice_active i v) small
    (le_of_mul_le_mul_left fits (Nat.cast_pos.mpr hk))
  exact ⟨p,leg,out,by rw [out]; exact dis,cheap⟩

theorem combine (v : Fin d → Word (r*(d*r))) (p : Fin d → Plan (d*r))
    (ok : ∀ i, legal B (p i) ∧ output (p i) = slice i (v i) ∧ area (p i) = (output (p i)).card)
    (G : Finset (Fin d)) :
    ∃ q : Plan (d*r), legal B q ∧ output q = (display v).filter (fun z => band z.1 ∈ G) ∧
      area q = (output q).card ∧ price q = ∑ i ∈ G, price (p i) := by
  induction G using Finset.induction_on with
  | empty => exact ⟨[],by simp [legal],by simp [output],rfl,by simp [price]⟩
  | @insert i G hi ih =>
    obtain ⟨q,leg,out,dis,fee⟩ := ih
    obtain ⟨h,e,s⟩ := ok i
    rw [← display_slice] at e
    obtain ⟨x,t,a⟩ := append (p i) q
    refine ⟨p i ++ q,fun _ hr => (List.mem_append.mp hr).elim (h _) (leg _),?_,?_,?_⟩
    · rw [x,e,out]
      ext z
      simp
      tauto
    · rw [x,a,dis,s,card_union_of_disjoint]
      rw [e,out]
      exact disjoint_left.mpr fun z ha hb =>
        hi ((mem_filter.mp ha).2 ▸ (mem_filter.mp hb).2)
    · rw [t,fee,sum_insert hi]

def target (r : ℕ) (x : Fin d → Ω) := display fun i => pref (r*(d*r)) (x i)

def lanePrice (μ : Fin d → Measure Ω) (c : ℝ) := (∑ i, threshold (μ i) c) / d

theorem lanes_upper (μ : Fin d → Measure Ω) [∀ i, IsProbabilityMeasure (μ i)]
    (hμ : ∀ i, Ergodic shift (μ i)) (hd : 0 < d) (hc : 0 < c) {a : ℝ}
    (ha : lanePrice μ c < a) :
    ∀ᵐ x ∂Measure.pi μ, ∀ᶠ r : ℕ in atTop, ∃ p : Plan (d*r),
      legal (quota c (d*r)) p ∧ output p = target r x ∧
      area p = (output p).card ∧ normalizedPrice p < a := by
  let ε := a - lanePrice μ c
  have hε := sub_pos.mpr ha
  let b := fun i => threshold (μ i) c + ε
  have high := eventually_all.mpr fun i : Fin d =>
    (Measure.tendsto_eval_ae_ae (μ:=μ) (i:=i)).eventually
      (slice_upper _ (hμ i) hd i hc (a:=b i) (lt_add_of_pos_right _ hε))
  filter_upwards [high] with x hx
  filter_upwards [eventually_all.mpr hx] with r h
  choose p leg out dis fee using h
  obtain ⟨q,ok,hit,exactly,total⟩ := combine (fun i => pref (r*(d*r)) (x i))
    p (fun i => ⟨leg i,out i,dis i⟩) univ
  refine ⟨q,ok,by simpa [target] using hit,exactly,?_⟩
  calc
    _ = ∑ i, normalizedPrice (p i) := by
      simp only [normalizedPrice,total,Nat.cast_sum,sum_mul,sum_div]
    _ < ∑ i, b i/d := sum_lt_sum_of_nonempty (univ_nonempty_iff.mpr ⟨⟨0,hd⟩⟩) (fun i _ => fee i)
    _ = a := by
      simp only [b,← sum_div,sum_add_distrib,sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul]
      unfold ε lanePrice
      field_simp

end
end Crease.Law.Relay
