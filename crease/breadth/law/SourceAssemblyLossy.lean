import SourceAssemblyFees
import SourceAssemblyError
import SourceAssemblyLaw

/-!
Realization from a fixed finite list of reconstruction blocks.
The guarantee is deterministic on distortion, including uncovered blocks,
and almost sure on price. The uncovered mass is paid explicitly.
-/
namespace Crease.Entropy.Breadth
open Crease.Law MeasureTheory Filter Real Finset
open scoped Topology
noncomputable section

variable {k W : ℕ} {c D a b : ℝ}

private theorem tile_scale (k W : ℕ) (hc : 0 < c) (ha : 0 ≤ a) (ab : a < b) :
    ∀ᶠ n : ℕ in atTop, ∃ L : ℕ, W < L ∧ (L:ℝ)*c ≤ assemblyCap c n ∧
      ∀ t : ℕ, (t:ℝ) ≤ a*n →
      (((2*k+(L+1)*2^L*(L*k)+t/(L-W) : ℕ):ℝ)*log n < b*n*log 2) := by
  let H := ⌈1/c⌉₊
  have gap : 1 ≤ (H:ℝ)*c := (div_le_iff₀ hc).mp (Nat.le_ceil _)
  filter_upwards [assembly_scale k (W+H) a b ha ab, eventually_ge_atTop 1] with n pick hn
  obtain ⟨M,above,low,fee⟩ := pick
  let L := M-H
  have hm : L+H = M := by unfold L; omega
  have le : L ≤ M := by omega
  refine ⟨L,by omega,?_,?_⟩
  · have below : (n.log2:ℝ) ≤ logb 2 n := by
      simpa only [Nat.log2_eq_log_two,Nat.cast_ofNat] using natLog_le_logb n 2
    have width : (L:ℝ)+H ≤ logb 2 n := le_trans (by exact_mod_cast hm.le.trans low) below
    have floor : c*logb 2 n < assemblyCap c n + (1:ℝ) := Nat.lt_floor_add_one _
    linarith [mul_le_mul_of_nonneg_right width hc.le]
  · intro t paid
    refine lt_of_le_of_lt ?_ (fee t paid)
    refine mul_le_mul_of_nonneg_right (Nat.cast_le.mpr ?_)
      (log_nonneg (by exact_mod_cast hn : (1:ℝ)≤n))
    rw [show L-W = M-(W+H) by omega]
    gcongr
    norm_num

theorem assembly_map_upper (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) (hk : 0 < k) (hc : 0 < c) (hd : 0 ≤ D)
    (ℓ : Word k → ℕ) (F : Word k → Word k)
    (hi : ∀ w, 0 < ℓ w ∧ ℓ w ≤ W ∧ Pool.weight w ≤ c*ℓ w)
    (kraft : ∑ w, 2^(W-ℓ w) ≤ 2^W)
    (good : ∀ w, Pool.hamming w (F w) ≤ D*k)
    (cost : (∑ w, prob μ k w * (ℓ (F w):ℝ)) < k*b) :
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∃ y : Word n, ∃ g : ℕ,
      Pool.hamming (pref n x) y ≤ D*n ∧
      Join.Prints (assemblyCap c n) g (List.ofFn y) ∧ (g:ℝ)*log n < b*n*log 2 := by
  let s := ∑ w, prob μ k w * (ℓ (F w):ℝ)
  have ks : 0 < (k:ℝ) := by positivity
  have ns : 0 ≤ s := sum_nonneg fun _ _ => mul_nonneg measureReal_nonneg (by positivity)
  obtain ⟨a,avg,ab⟩ := exists_between ((div_lt_iff₀' ks).mpr cost)
  have ha := (div_nonneg ns ks.le).trans avg.le
  filter_upwards [length_average hμ (ℓ ∘ F)] with x lim
  filter_upwards [tile_scale k W hc ha ab, eventually_ge_atTop (2*k),
    lim.eventually_lt_const ((div_lt_iff₀' ks).mp avg)] with n scale hn mean
  obtain ⟨L,hw,bound,fee⟩ := scale
  have valid : ∀ w, 0 < ℓ w ∧ ℓ w ≤ W ∧
      L * Join.wt (List.ofFn w) ≤ ℓ w * assemblyCap c n := by
    intro w
    refine ⟨(hi w).1,(hi w).2.1,?_⟩
    have eq : (Join.wt (List.ofFn w):ℝ) = Pool.weight w := by
      simp [wt_sum,Pool.weight]
    have save := mul_le_mul_of_nonneg_left (hi w).2.2 (Nat.cast_nonneg (α:=ℝ) L)
    rw [← eq,← mul_assoc] at save
    rw [mul_comm (ℓ w)]
    exact_mod_cast save.trans (mul_le_mul_of_nonneg_right bound (Nat.cast_nonneg _))
  obtain ⟨o,ho,t,paid,plan⟩ := Repack.mapped x ℓ F valid kraft hk hn hw
  obtain ⟨y,eq,err⟩ := Repack.distortion x hk hn ho F hd good
  rw [eq] at plan
  refine ⟨y,_,err,plan,fee t ?_⟩
  have np : (0:ℝ) < n := Nat.cast_pos.mpr (by omega)
  have tot := (div_lt_iff₀ np).mp mean
  rw [← Nat.cast_sum] at tot
  have le := lt_of_le_of_lt (Nat.cast_le.mpr paid) tot
  rw [Nat.cast_mul,mul_assoc (k:ℝ)] at le
  exact ((mul_lt_mul_left ks).mp le).le

/-- Any finite list of low-weight words gives an actual approximation
at the indicated price. Misses cost at most W extra bits per tile. -/
theorem assembly_cover_upper (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) {m : ℕ} (hk : 0 < k) (hw : k ≤ W) (hc : 0 < c)
    (hcw : (k:ℝ) ≤ c*W) (hm : m ≤ W) (hd : 0 ≤ D) (C : Finset (Word k))
    (hC : C.card ≤ 2^m) (hh : ∀ v ∈ C, Pool.weight v ≤ c*m)
    (cost : (m:ℝ)+1+W*Cover.miss μ D C < k*b) :
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∃ y : Word n, ∃ g : ℕ,
      Pool.hamming (pref n x) y ≤ D*n ∧
      Join.Prints (assemblyCap c n) g (List.ofFn y) ∧ (g:ℝ)*log n < b*n*log 2 := by
  obtain ⟨ℓ,F,hi,K,dist,avg⟩ := Cover.priced_cover μ hk hw hc hcw hm hd C hC hh cost
  exact assembly_map_upper μ hμ hk hc hd ℓ F hi K dist avg

#print axioms assembly_cover_upper
end
end Crease.Entropy.Breadth
