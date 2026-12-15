import SourceAssemblyPhase
import SourceRelayMiss
import CoverLimit
import SourceStationary

/-! Turn a strict joint-law test into a single, fully priced dictionary.
Spacers and rounding consume a bounded number of extra bits. The literal
fallback fee grows linearly with tile length, multiplied by a probability
which tends to zero. -/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Finset Filter Topology MeasureTheory
noncomputable section

theorem book_of_near (μ : Measure Ω) [IsProbabilityMeasure μ] {k : ℕ} (hk : 0 < k)
    (J : Pool.Joint (prefixLaw μ k)) {c D r b : ℝ} (hc : 0 < c) (hd : 0 ≤ D)
    (hi : Pool.info J < r) (hw : Pool.load J.out < c*r)
    (he : Pool.distortion J < D*k) (hb : r < k*b)
    (near : ∀ δ : ℝ, 0 < δ → ∀ᵐ x ∂μ, ∀ᶠ t : ℕ in atTop,
      Near (prefixLaw μ k) δ (spaced (pref ((t*k+1)*k) x))) :
    ∃ k m W : ℕ, 0 < k ∧ k ≤ W ∧ (k:ℝ) ≤ c*W ∧ m ≤ W ∧
      ∃ C : Finset (Pool.Word k), C.card ≤ 2^m ∧
        (∀ v ∈ C, Pool.weight v ≤ c*m) ∧ (m:ℝ)+1+W*miss μ D C < k*b := by
  have hr := (Pool.info_nn J).trans_lt hi
  obtain ⟨δ,hδ,uniform⟩ := eventual_codebook J hc hi hw he
  let P := prefixLaw μ k
  let q := ⌈(k:ℝ)/c⌉₊
  have qk : (k:ℝ) ≤ c*q := (div_le_iff₀' hc).mp (Nat.le_ceil _)
  let L := ⌈r⌉₊ + 1 + k + q
  have lp : 0 < L := by unfold L; omega
  let θ := ((k:ℝ)*b-r)/2
  have hθ : 0 < θ := by unfold θ; linarith
  have div : 0 < θ/L := by positivity
  have small := (bad_zero μ P δ (near δ hδ)).eventually_lt_const div
  have grow : Tendsto (fun t : ℕ => k*t) atTop atTop :=
    tendsto_atTop.mpr (fun n => (eventually_ge_atTop n).mono fun t h =>
      h.trans (Nat.le_mul_of_pos_left t hk))
  have grow' : Tendsto (fun t : ℕ => ((k*t:ℕ):ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp grow
  have slack := grow'.eventually_gt_atTop ((k+(q:ℝ)+2)/θ)
  obtain ⟨t,gap,tiny,book⟩ := (slack.and (small.and (grow.eventually uniform))).exists
  let M := k*t
  let n := ⌈(M:ℝ)*r⌉₊
  let W := (M+1)*L
  have nsmall : (n:ℝ) < (M:ℝ)*r + 1 := Nat.ceil_lt_add_one (by positivity)
  have Lk : k ≤ L := by unfold L; omega
  have Lq : q ≤ L := by unfold L; omega
  have Ln : r + 1 + k + (q:ℝ) ≤ (L:ℝ) := by
    unfold L
    push_cast
    linarith [Nat.le_ceil r]
  have mW : n+k+q ≤ W := by
    apply Nat.cast_le (α:=ℝ) |>.mp
    unfold W
    push_cast only [Nat.cast_add, Nat.cast_one, Nat.cast_mul]
    have h := mul_le_mul_of_nonneg_left Ln (show 0 ≤ (M:ℝ)+1 by positivity)
    nlinarith [show (0:ℝ) ≤ (M:ℝ)*k by positivity, show (0:ℝ) ≤ (M:ℝ)*q by positivity]
  obtain ⟨C,size,wt,hit⟩ := book
  obtain ⟨B,bsize,weight,tail⟩ := lift μ P δ hd C size wt hit
  refine ⟨(t*k+1)*k,n+k+q,W,by positivity,?_,?_,mW,B,?_,?_,?_⟩
  · rw [Nat.mul_comm t k]
    exact Nat.mul_le_mul_left _ Lk
  · rw [Nat.mul_comm t k]
    change (↑((M+1)*k) : ℝ) ≤ c*↑((M+1)*L)
    rw [Nat.cast_mul,Nat.cast_mul,mul_left_comm c]
    exact mul_le_mul_of_nonneg_left
      (qk.trans (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr Lq) hc.le)) (Nat.cast_nonneg _)
  · exact bsize.trans (Nat.pow_le_pow_right (by decide) (Nat.le_add_right _ _))
  · intro v hv
    apply (weight v hv).trans
    change c*n + k ≤ c*↑(n+k+q)
    simp only [Nat.cast_add]
    nlinarith [mul_nonneg hc.le (Nat.cast_nonneg (α:=ℝ) k)]
  · have misslim := (mul_lt_mul_of_pos_left (tail.trans_lt tiny)
      (show (0:ℝ) < W by unfold W; positivity))
    have mul : (W:ℝ)*(θ/L) = (M+1:ℝ)*θ := by
      unfold W
      simp only [Nat.cast_mul,Nat.cast_add,Nat.cast_one]
      field_simp
      ring
    rw [mul] at misslim
    have big : (k:ℝ)+q+2 < M*θ := (div_lt_iff₀ hθ).mp gap
    conv_rhs => rw [Nat.mul_comm t k]
    change (↑(n+k+q):ℝ)+1+W*miss μ D B < (↑((M+1)*k):ℝ)*b
    simp only [Nat.cast_mul,Nat.cast_add,Nat.cast_one]
    unfold θ at *
    linarith

theorem good_book (μ : Measure Ω) [IsProbabilityMeasure μ] (hμ : Ergodic shift μ)
    {k : ℕ} (hk : 0 < k) (J : Pool.Joint (prefixLaw μ k)) {c D r b : ℝ}
    (hc : 0 < c) (hd : 0 ≤ D) (hi : Pool.info J < r) (hw : Pool.load J.out < c*r)
    (he : Pool.distortion J < D*k) (hb : r < k*b) :
    ∃ k m W : ℕ, 0 < k ∧ k ≤ W ∧ (k:ℝ) ≤ c*W ∧ m ≤ W ∧
      ∃ C : Finset (Pool.Word k), C.card ≤ 2^m ∧
        (∀ v ∈ C, Pool.weight v ≤ c*m) ∧ (m:ℝ)+1+W*miss μ D C < k*b :=
  book_of_near μ hk J hc hd hi hw he hb fun _ h => spaced_near μ hμ hk h

#print axioms good_book
end
end Crease.Entropy.Breadth.Cover
