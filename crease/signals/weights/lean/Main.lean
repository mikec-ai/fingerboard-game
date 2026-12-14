import MaskBridge
import Parameters
import Sizing
import Histogram
import Projection
import Robust
import Paths

/-!
A single mask attains any prescribed subcritical exponent. It works for
all normalized equations on the given finite set of weights, uniformly
over shifts and perturbations near each prescribed vector. The proof
uses only finite constructions up to the statement about infinite paths.
-/
namespace Weights
open Finset
open Avoidance

theorem least_weight (T : Finset ℝ) :
    ∃ α : ℝ, 0 < α ∧ ∀ x ∈ T, 0 < x → α ≤ x := by
  classical
  let U := insert (1 : ℝ) (T.filter (fun t => 0 < t))
  obtain ⟨a,ha,hmin⟩ := exists_min_image U id ⟨1, mem_insert_self _ _⟩
  refine ⟨a, ?_, fun x hx hp => hmin x (mem_insert_of_mem (mem_filter.mpr ⟨hx,hp⟩))⟩
  rcases mem_insert.mp ha with rfl|ha
  · norm_num
  exact (mem_filter.mp ha).2

set_option maxHeartbeats 550000 in
/-- One finite mask for every vector over T up to a given arity.
The strict logarithmic inequality is the quantitative conclusion. -/
theorem finite_weights (T : Finset ℝ) (k0 : ℕ) (s : ℝ) (hs : 0 < s) (hs1 : s < 1) :
    ∃ (M : ℤ) (D : Finset ℤ), 2 ≤ M ∧ D.Nonempty ∧
      (∀ d ∈ D, 0 ≤ d ∧ d < M) ∧ s * Real.log M < Real.log D.card ∧
      ∀ (ι : Type) [Fintype ι], Fintype.card ι ≤ k0 →
      ∀ t : ι → ℝ, (∀ i, t i ∈ T) → (∀ i, 0 < t i) → (∑ i, t i = 1) →
        ∀ j : ℤ, 0 ≤ j → j < M → Safe t (rotate D M j) := by
  classical
  obtain ⟨α,ha,hα⟩ := least_weight T
  obtain ⟨k,n,δ,H,hδ,hH,hgap,hbox,hlog⟩ := parameters T k0 α s ha hs hs1
  let A := alphabet T k0 k
  let B := alphabet T k0 (k+1)
  obtain ⟨W,r,hn,hsize,hw,hr⟩ := exists_sphere A ⟨0,alphabet_zero T k0 k⟩ n
  obtain ⟨p,hp,hpr⟩ := exists_projection B (alphabet_zero T k0 (k+1)) δ hδ hgap n
  obtain ⟨L,c,K,M,hsL,hL,hK,hM,hKa,hup,hd⟩ := size_control p hp δ H α hδ hH ha
  let D := W.image (label p L c)
  have hd' (w) (h : w ∈ W) : 0 ≤ label p L c w ∧ (label p L c w : ℝ) + 1 ≤ K :=
    hd w (fun i => hbox _ (hw w h i))
  have hcard : D.card = W.card :=
    card_image_iff.mpr (fun _ hu _ hv => inject_labels hpr hL hsL c (hw _ hu) (hw _ hv))
  have hm : 0 < (M:ℝ) := hK.trans hM
  refine ⟨M,D,?_,hn.image _,?_,?_,?_⟩
  · obtain ⟨w,h⟩ := hn
    have hn0 : (0:ℝ) ≤ label p L c w := Int.cast_nonneg.mpr (hd' w h).1
    have h1 : (1:ℤ) < M := by
      exact_mod_cast (show (1:ℝ) < M by linarith [(hd' w h).2])
    omega
  · intro d hh
    obtain ⟨w,h,rfl⟩ := mem_image.mp hh
    exact ⟨(hd' w h).1, by exact_mod_cast
      (show (label p L c w:ℝ) < (M:ℝ) by linarith [(hd' w h).2])⟩
  · rw [hcard]
    have l : (A.card:ℝ)^n / (n+1:ℝ)^A.card ≤ W.card := by
      apply (div_le_iff₀ (by positivity : (0:ℝ) < (n+1:ℝ)^A.card)).mpr
      exact_mod_cast hsize
    have hc : (0:ℝ) < A.card := by
      exact_mod_cast (card_pos.mpr ⟨0,alphabet_zero T k0 k⟩ : 0 < A.card)
    exact lt_of_le_of_lt (mul_le_mul_of_nonneg_left (Real.log_le_log hm hup) hs.le)
      (lt_of_lt_of_le hlog (Real.log_le_log (div_pos (pow_pos hc n) (pow_pos (by positivity : (0:ℝ) < n+1) _)) l))
  · intro ι inst hι t ht htpos ht1 j hj hj'
    exact rotated_safe t ht1 ha (fun i => hα _ (ht i) (htpos i)) ht hι hpr
      hL hsL hK hM hKa W r hw hr hd' j ⟨hj,hj'⟩

#print axioms least_weight
#print axioms finite_weights
end Weights
