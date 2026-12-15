import CoverCompiler
import PoolCover
import PoolGlue

/-!
The disjoint-block list and the block optimizer use the same empirical
information, distortion and load. The formula explicitly converts the
optimizer's bits to the natural logarithm of the dictionary size.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real
open scoped Classical
noncomputable section
variable {I : Type} [Fintype I] {k : ℕ} {P : Pool.Source k}

private lemma count_eq {A : Type} [DecidableEq A] (f : I → A) (a : A) :
    (freq f a : ℝ) = Pool.Count.count f a := by
  unfold freq Pool.Count.count
  rw [card_subtype]

/-- A joint law realized exactly by a finite disjoint-block sample. -/
def Realizes (J : Pool.Joint P) (x y : I → Pool.Word k) : Prop :=
  ∀ a b, Pool.Count.count (Pool.Count.both x y) (a,b) = card I * J.p a b

variable {J : Pool.Joint P} {x y : I → Pool.Word k}

theorem Realizes.cost (h : Realizes J x y) (g : Pool.Word k → Pool.Word k → ℝ) :
    ∑ i, g (x i) (y i) = card I * J.eval g := by
  have hs := Pool.Count.weighted (Pool.Count.both x y) (fun p => g p.1 p.2)
  rw [Fintype.sum_prod_type] at hs
  rw [← show _ = ∑ i, g (x i) (y i) from hs]
  unfold Realizes at h
  simp only [h, Pool.Joint.eval, Finset.mul_sum, mul_assoc]

private lemma ent_eq {A : Type} [Fintype A] [DecidableEq A] (hm : 0 < card I)
    (f : I → A) (p : A → ℝ) (h : ∀ a, Pool.Count.count f a = card I * p a) :
    entropy f = ∑ a, -(p a * log (p a)) := by
  have hp : (0 : ℝ) < card I := Nat.cast_pos.mpr hm
  simp only [entropy,count_eq,h,mul_div_cancel_left₀ _ hp.ne',Finset.sum_neg_distrib]

theorem Realizes.information_eq (h : Realizes J x y) (hm : 0 < card I) :
    information x y = Pool.info J * log 2 := by
  have hx (a : Pool.Word k) : Pool.Count.count x a = card I * P.p a := by
    rw [← Pool.Count.count_sum x y,← J.rows a,Finset.mul_sum]
    exact Finset.sum_congr rfl fun b _ => h a b
  have hy (b : Pool.Word k) : Pool.Count.count y b = card I * J.out.p b := by
    rw [← Pool.Count.count_sum y x,Pool.Joint.out, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro a _
    rw [← h a b]
    simp only [Pool.Count.count,Pool.Count.both,Prod.mk.injEq,and_comm]
  have hp (p : Pool.Word k × Pool.Word k) :
      Pool.Count.count (joint x y) p = card I * J.p p.1 p.2 := h p.1 p.2
  unfold information Pool.info Pool.hPair Pool.entropy
  rw [ent_eq hm x P.p hx,ent_eq hm y J.out.p hy,ent_eq hm (joint x y) (fun p => J.p p.1 p.2) hp,
      Fintype.sum_prod_type,sub_mul,add_mul]
  simp only [div_mul_cancel₀ _ Pool.log_two_pos.ne']

/-- A list in the optimizer's own units. No independence assumption. -/
theorem optimizer_codebook (h : Realizes J x y) (hm : 0 < card I) :
    ∃ C : Finset (Words y), C.Nonempty ∧
      log C.card ≤ card I * (Pool.info J * log 2) +
        listOverhead I (Pool.Word k) (Pool.Word k) k ∧
      ∀ u : Words x, ∃ v ∈ C,
        (∑ i, Pool.hamming (u.val i) (v.val i)) = card I * Pool.distortion J ∧
        (∑ i, Pool.weight (v.val i)) = card I * Pool.load J.out := by
  have hk : card (Pool.Word k) ≤ 2^k := by simp [Pool.Word,card_fun]
  obtain ⟨C,hc,size,ok⟩ := local_codebook x y k hk hm
  rw [h.information_eq hm] at size
  refine ⟨C,hc,size,fun u => ?_⟩
  obtain ⟨v,hv,_,test⟩ := ok u
  have err := (test Pool.hamming).trans (h.cost Pool.hamming)
  have load := (test (fun _ b => Pool.weight b)).trans (h.cost (fun _ b => Pool.weight b))
  rw [Pool.eval_out] at load
  exact ⟨v,hv,err,load⟩

end
end Crease.Entropy.Breadth.Cover
