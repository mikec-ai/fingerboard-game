import ReceiverPad
import Example

/-! Unit-separated alphabets at arbitrarily large scales give alphabets
at **every** sufficiently large scale, at each strictly smaller exponent. -/

namespace Crease.Balance
open Filter Topology
noncomputable section

def FrequentCodes {h : ℕ} (w : Fin h → ℝ) (D : ℝ) : Prop :=
  ∀ d : ℝ, 0 < d → d < D → ∀ T : ℕ, ∃ N K : ℕ, T ≤ N ∧ 0 < N ∧ 0 < K ∧
    (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧ (N:ℝ)^d < K

variable {h : ℕ} {w : Fin h → ℝ} {D : ℝ}

/-- The slack in the exponent absorbs any fixed enlargement of the grid. -/
private theorem frequent_above (freq : FrequentCodes w D) (d : ℝ) (hd : 0 < d) (hd' : d < D)
    (R : ℕ) (hR : 0 < R) (L : ℕ) :
    ∃ N K : ℕ, L ≤ N ∧ 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
      ((R*N:ℕ):ℝ)^d < K := by
  obtain ⟨e,he,he'⟩ := exists_between hd'
  have large : Tendsto (fun n : ℕ => (n:ℝ)^(e-d)) atTop atTop :=
    (tendsto_rpow_atTop (sub_pos.mpr he)).comp tendsto_natCast_atTop_atTop
  obtain ⟨T,ht⟩ := eventually_atTop.mp (large.eventually (eventually_ge_atTop ((R:ℝ)^d)))
  obtain ⟨N,K,ge,pos,hk,code,room⟩ := freq e (hd.trans he) he' (max T L)
  refine ⟨N,K,(le_max_right T L).trans ge,pos,hk,code,?_⟩
  rw [Nat.cast_mul, Real.mul_rpow (Nat.cast_pos.mpr hR).le (Nat.cast_nonneg _)]
  have hp : 0 < (N:ℝ) := Nat.cast_pos.mpr pos
  refine lt_of_le_of_lt (mul_le_mul_of_nonneg_right (ht N ((le_max_left T L).trans ge)) (Real.rpow_pos_of_pos hp d).le) ?_
  rw [← Real.rpow_add hp, sub_add_cancel]
  exact room

/-- The slack in the exponent absorbs any fixed enlargement of the grid. -/
theorem frequent_pad (freq : FrequentCodes w D) (d : ℝ) (hd : 0 < d) (hd' : d < D)
    (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
      ((R*N:ℕ):ℝ)^d < K := by
  obtain ⟨N,K,_,rest⟩ := frequent_above freq d hd hd' R hR 0
  exact ⟨N,K,rest⟩

/-- Trim the alphabet to the first integer strictly above the lower
target. At large widths there is room below the upper target too. -/
theorem frequent_capped (freq : FrequentCodes w D) (d : ℝ) (hd : 0 < d) (hd' : d < D)
    (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
      ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^D := by
  have lim : Tendsto (fun n : ℕ => (n:ℝ)^(D-d)) atTop atTop :=
    (tendsto_rpow_atTop (sub_pos.mpr hd')).comp tendsto_natCast_atTop_atTop
  obtain ⟨L,large⟩ := eventually_atTop.mp (lim.eventually (eventually_ge_atTop 2))
  obtain ⟨N,K,ge,pos,_,⟨b,hb⟩,win⟩ := frequent_above freq d hd hd' R hR L
  let M := ((R*N : ℕ):ℝ)
  have one : 1 ≤ M := Nat.one_le_cast.mpr (Nat.mul_pos hR pos)
  have wide : 2 ≤ M^(D-d) := large _ (ge.trans (Nat.le_mul_of_pos_left N hR))
  have width := Real.one_le_rpow one hd.le
  let J := ⌊M^d⌋₊ + 1
  have le : J ≤ K := (Nat.floor_lt (zero_le_one.trans width)).mpr win
  let cut := Fin.castLEEmb le
  refine ⟨N,J,pos,Nat.succ_pos _,⟨cut.trans b,?_⟩,?_,?_⟩
  · intro x y ne
    exact hb (cut ∘ x) (cut ∘ y) (fun h => ne (funext fun i => cut.injective (congrFun h i)))
  · change M^d < ((⌊M^d⌋₊ + 1:ℕ):ℝ)
    rw [Nat.cast_add,Nat.cast_one]
    exact Nat.lt_floor_add_one _
  · change ((⌊M^d⌋₊ + 1:ℕ):ℝ) ≤ M^D
    rw [Nat.cast_add,Nat.cast_one]
    have bound := mul_le_mul_of_nonneg_left wide (zero_le_one.trans width)
    rw [← Real.rpow_add (zero_lt_one.trans_le one), add_sub_cancel] at bound
    exact (add_le_add (Nat.floor_le (zero_le_one.trans width)) width).trans
      ((mul_two _).symm.le.trans bound)

/-- The gap at a paired level is measured in units of the sum of absolute
weights. One dilation restores a gap of one at all depths. -/
private theorem receiver_dilation (w : Fin h → ℝ) :
    ∃ C : ℕ, 0 < C ∧ ∀ z : Fin h → ℝ, (∑ i, |w i|) < |∑ i, w i * z i| →
      1 ≤ (C:ℝ) * |∑ i, w i * z i| := by
  by_cases hp : 0 < ∑ i, |w i|
  · obtain ⟨C,hc⟩ := exists_nat_gt (1 / ∑ i, |w i|)
    have pos := (div_pos zero_lt_one hp).trans hc
    exact ⟨C, Nat.cast_pos.mp pos, fun z hz =>
      ((div_lt_iff₀ hp).mp hc).le.trans (mul_le_mul_of_nonneg_left hz.le pos.le)⟩
  have zero (i : Fin h) : w i = 0 :=
    abs_nonpos_iff.mp ((Finset.single_le_sum (f := fun i => |w i|)
      (fun j _ => abs_nonneg _) (Finset.mem_univ i)).trans (le_of_not_gt hp))
  refine ⟨1,by decide,fun z hz => ?_⟩
  simp [zero] at hz

/-- Two consecutive powers of the same base bracket the target width.
The strict gain of the mask pays for both the dilation and this rounding. -/
private theorem interpolate_mask (m : Mask) {d : ℝ} (hd : 0 < d)
    (win : (m.M:ℝ)^d < m.K) (C : ℕ) (hc : 0 < C) :
    ∀ᶠ N : ℕ in atTop, ∃ n : ℕ, C * m.M^n ≤ N ∧ (N:ℝ)^d < ((m.K^n:ℕ):ℝ) := by
  have pos : 0 < (C:ℝ) := Nat.cast_pos.mpr hc
  have base : 1 < (m.M:ℝ) := Nat.one_lt_cast.mpr m.base
  have pm := zero_lt_one.trans base
  have gain := (one_lt_div (Real.rpow_pos_of_pos pm d)).mpr win
  obtain ⟨i,hi⟩ := pow_unbounded_of_one_lt (((C:ℝ) * m.M)^d) gain
  filter_upwards [eventually_ge_atTop (C * m.M^i)] with N hn
  have lo : (m.M:ℝ)^i ≤ (N:ℝ) / C := by
    rw [le_div_iff₀ pos, mul_comm]
    exact_mod_cast hn
  obtain ⟨n,small,big⟩ := exists_nat_pow_near ((one_le_pow₀ base.le).trans lo) base
  have bound := (le_div_iff₀ pos).mp small
  rw [mul_comm] at bound
  refine ⟨n,by exact_mod_cast bound,?_⟩
  have ni : i ≤ n := by
    by_contra! h
    exact not_lt_of_ge lo (big.trans_le (pow_le_pow_right₀ base.le h))
  have room := hi.trans_le (pow_le_pow_right₀ gain.le ni)
  rw [div_pow, lt_div_iff₀ (by positivity)] at room
  rw [div_lt_iff₀ pos, pow_succ] at big
  refine (Real.rpow_lt_rpow (Nat.cast_nonneg _) big hd).trans ?_
  rw [show (m.M:ℝ)^n * m.M * C = C * (m.M:ℝ) * (m.M:ℝ)^n by ring,
    Real.mul_rpow (by positivity) (by positivity), ← Real.rpow_natCast_mul pm.le,
    mul_comm _ d, Real.rpow_mul_natCast pm.le, Nat.cast_pow]
  exact room

theorem eventual_codes (freq : FrequentCodes w D) (d : ℝ) (hd : 0 < d) (hd' : d < D) :
    ∀ᶠ N : ℕ in atTop, ∃ K : ℕ, 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated w b) ∧
      (N:ℝ)^d < K := by
  obtain ⟨R,hR,pad⟩ := pad_receiver w
  obtain ⟨U,K,hU,hK,⟨b,sep⟩,win⟩ := frequent_pad freq d hd hd' R hR
  obtain ⟨m,hm,hk,safe⟩ := pad hU hK b sep
  have room : (m.M:ℝ)^d < m.K := by rwa [hm,hk]
  let a : ℕ → Level := Nat.rec root (fun _ u =>
    refineLevel u m (fun _ => ⟨0,lt_of_lt_of_le (by decide) m.base⟩))
  have start : a 0 = root := rfl
  have step (n : ℕ) : ∃ f, a (n+1) = refineLevel (a n) m f :=
    ⟨fun _ => ⟨0,lt_of_lt_of_le (by decide) m.base⟩, rfl⟩
  obtain ⟨C,hc,scale⟩ := receiver_dilation w
  filter_upwards [interpolate_mask m hd room C hc] with N hN
  obtain ⟨n,fit,rich⟩ := hN
  obtain ⟨hp,hn⟩ := fixed_counts m a start step n
  rw [← hp] at fit
  rw [← hn] at rich
  let f : Fin (a n).N ↪ Fin N := ⟨fun i => ⟨C * ((a n).labels i).val,
    (Nat.mul_lt_mul_of_pos_left ((a n).labels i).isLt hc).trans_le fit⟩,
    fun _ _ e => (a n).labels.injective (Fin.ext (Nat.mul_left_cancel hc (congrArg Fin.val e)))⟩
  refine ⟨(a n).N,(a n).nonempty,⟨f,?_⟩,rich⟩
  intro x y ne
  have good := paired_levels (masks := fun _ => m) (fun _ => safe) start step n
  have gap := lt_of_not_ge (mt (good x y) ne)
  have low := scale (fun i => (((a n).labels (x i)).val:ℝ) - ((a n).labels (y i)).val) gap
  refine low.trans_eq ?_
  rw [← Nat.abs_cast (R := ℝ) C, ← abs_mul, Finset.mul_sum]
  exact congrArg abs (Finset.sum_congr rfl fun i _ => by
    simp only [f, Function.Embedding.coeFn_mk, Nat.cast_mul]
    ring)

/-- Maximum size of a common unit-separated alphabet in [0,N). -/
noncomputable def codeCount (w : Fin h → ℝ) (N : ℕ) : ℕ := by
  classical
  exact Nat.findGreatest (fun K => ∃ b : Fin K ↪ Fin N, UnitSeparated w b) N

theorem codeCount_upper (w : Fin h → ℝ) (N : ℕ) : codeCount w N ≤ N := by
  classical
  exact Nat.findGreatest_le _

theorem codeCount_max {N K : ℕ} (b : Fin K ↪ Fin N) (hb : UnitSeparated w b) :
    K ≤ codeCount w N := by
  classical
  have le : K ≤ N := by simpa using Fintype.card_le_of_injective b b.injective
  exact Nat.le_findGreatest le ⟨b,hb⟩

theorem codeCount_attained (w : Fin h → ℝ) {N : ℕ} (pos : 0 < N) :
    0 < codeCount w N ∧ ∃ b : Fin (codeCount w N) ↪ Fin N, UnitSeparated w b := by
  classical
  let b := Fin.castLEEmb (show 1 ≤ N from pos)
  have hb : UnitSeparated w b := fun x y ne => (ne (Subsingleton.elim x y)).elim
  exact ⟨codeCount_max b hb, Nat.findGreatest_spec (P := fun K => ∃ b : Fin K ↪ Fin N, UnitSeparated w b) pos ⟨b,hb⟩⟩

noncomputable def codeRatio (w : Fin h → ℝ) (N : ℕ) := Real.log (codeCount w N) / Real.log N
noncomputable def codeExponent (w : Fin h → ℝ) := limsup (codeRatio w) atTop

private theorem ratio_range (w : Fin h → ℝ) :
    ∀ᶠ N : ℕ in atTop, 0 ≤ codeRatio w N ∧ codeRatio w N ≤ 1 := by
  filter_upwards [eventually_gt_atTop 1] with N hn
  have hK := (codeCount_attained w (Nat.zero_lt_of_lt hn)).1
  have pk : (1:ℝ) ≤ codeCount w N := by exact_mod_cast hK
  have pl := Real.log_pos (Nat.one_lt_cast.mpr hn : (1:ℝ) < N)
  exact ⟨div_nonneg (Real.log_nonneg pk) pl.le,
    (div_le_one pl).mpr (Real.log_le_log (zero_lt_one.trans_le pk)
      (Nat.cast_le.mpr (codeCount_upper w N)))⟩

private theorem ratio_iff (w : Fin h → ℝ) {N : ℕ} (hn : 1 < N) (d : ℝ) :
    d < codeRatio w N ↔ (N:ℝ)^d < codeCount w N := by
  have hp : 0 < (N:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt hn)
  have pk : 0 < (codeCount w N:ℝ) :=
    Nat.cast_pos.mpr (codeCount_attained w (Nat.zero_lt_of_lt hn)).1
  rw [codeRatio, lt_div_iff₀ (Real.log_pos (Nat.one_lt_cast.mpr hn)),
    ← Real.log_rpow hp,Real.log_lt_log_iff (Real.rpow_pos_of_pos hp _) pk]

theorem frequent_exponent (w : Fin h → ℝ) : FrequentCodes w (codeExponent w) := by
  intro d _ hd T
  have lower := isBoundedUnder_of_eventually_ge ((ratio_range w).mono (fun _ h => h.1))
  obtain ⟨N, rich, ge, hn⟩ := ((frequently_lt_of_lt_limsup lower.isCoboundedUnder_le hd).and_eventually
    ((eventually_ge_atTop T).and (eventually_gt_atTop 1))).exists
  have pos := Nat.zero_lt_of_lt hn
  obtain ⟨pk, code⟩ := codeCount_attained w pos
  exact ⟨N, codeCount w N, ge, pos, pk, code, (ratio_iff w hn d).mp rich⟩

/-- The limsup is a genuine limit, including the zero-exponent case. -/
theorem code_limit (w : Fin h → ℝ) :
    Tendsto (codeRatio w) atTop (𝓝 (codeExponent w)) := by
  have low := (ratio_range w).mono (fun _ h => h.1)
  have high := (ratio_range w).mono (fun _ h => h.2)
  have lower := isBoundedUnder_of_eventually_ge low
  have upper := isBoundedUnder_of_eventually_le high
  refine tendsto_of_liminf_eq_limsup (le_antisymm (liminf_le_limsup upper lower) ?_)
    rfl upper lower
  by_contra! gap
  obtain ⟨d,hd,hd'⟩ := exists_between gap
  have pos := (le_liminf_of_le upper.isCoboundedUnder_ge low).trans_lt hd
  apply not_le_of_gt hd
  apply le_liminf_of_le upper.isCoboundedUnder_ge
  filter_upwards [eventual_codes (frequent_exponent w) d pos hd',
    eventually_gt_atTop 1] with N hN hn
  obtain ⟨K,_,⟨b,hb⟩,win⟩ := hN
  exact ((ratio_iff w hn d).mpr (win.trans_le (Nat.cast_le.mpr (codeCount_max b hb)))).le

theorem code_exponent_range (w : Fin h → ℝ) : 0 ≤ codeExponent w ∧ codeExponent w ≤ 1 :=
  ⟨ge_of_tendsto (code_limit w) ((ratio_range w).mono (fun _ h => h.1)),
    le_of_tendsto (code_limit w) ((ratio_range w).mono (fun _ h => h.2))⟩

#print axioms frequent_pad
#print axioms eventual_codes
#print axioms code_limit
end
end Crease.Balance
