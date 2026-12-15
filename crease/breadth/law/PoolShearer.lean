import PoolCover

/-! Shearer's inequality for fixed finite target classes. The input
representation can be any injection into n-bit words. -/
noncomputable section
namespace Crease.Law.Pool.Count
open Finset
variable {Ω A B ι : Type} [Fintype Ω] [Fintype ι] {k n : ℕ}

lemma score_same [DecidableEq A] [DecidableEq B] (f : Ω → A) (g : Ω → B)
    (h : ∀ u v, f u = f v ↔ g u = g v) : score f = score g := by
  have e (w : Ω) : count f (f w) = count g (g w) :=
    congrArg (fun t : Finset Ω => (t.card : ℝ)) (filter_congr fun u _ => h u w)
  simp only [score,e]

lemma score_inj [DecidableEq A] (f : Ω → A) (hf : Function.Injective f) :
    score f = Fintype.card Ω * Real.log (Fintype.card Ω) := by
  classical
  have e (w : Ω) : count f (f w) = 1 := by
    have sing : univ.filter (fun y => f y = f w) = {w} := by
      ext y; simp [hf.eq_iff]
    simp [count,sing]
  simp [score,e,nsmul_eq_mul]

def mask (x : Ω → Word n) (S : Finset (Fin n)) (w : Ω) : Word n :=
  fun i => if i ∈ S then x w i else false

omit [Fintype Ω] in
lemma mask_eq (x : Ω → Word n) (S : Finset (Fin n)) (u v : Ω) :
    mask x S u = mask x S v ↔ ∀ i ∈ S, x u i = x v i := by
  constructor
  · intro e i hi
    simpa [mask,hi] using congrFun e i
  intro h
  funext i
  by_cases hi : i ∈ S
  · simp [mask,hi,h i hi]
  simp [mask,hi]

lemma mask_gain (x : Ω → Word n) (S : Finset (Fin n)) (i : Fin n) :
    score (mask x (insert i S)) = score (both (mask x S) (fun w => x w i)) := by
  apply score_same
  intro u v
  simp only [mask_eq, forall_mem_insert, both, Prod.mk.injEq]
  exact and_comm

lemma mask_mono_gain (x : Ω → Word n) (S R : Finset (Fin n)) (i : Fin n) (h : R ⊆ S) :
    score (mask x (insert i S)) - score (mask x S) ≤
    score (mask x (insert i R)) - score (mask x R) := by
  rw [mask_gain,mask_gain]
  apply refine_gain
  intro u v e
  exact (mask_eq x R u v).mpr fun j hj => (mask_eq x S u v).mp e j (h hj)

lemma mask_empty (x : Ω → Word n) : score (mask x ∅) = 0 := by
  have e (u v) : mask x ∅ u = mask x ∅ v := by funext i; simp [mask]
  have full (w) : univ.filter (fun y => mask x ∅ y = mask x ∅ w) = univ := by
    ext y
    simp [e y w]
  unfold score count
  simp only [full, card_univ, sub_self, sum_const_zero]

lemma mask_bound (x : Ω → Word n) (M : ι → Finset (Fin n))
    (reg : ∀ i, (univ.filter (fun j => i ∈ M j)).card = k)
    (S : Finset (Fin n)) :
    (k:ℝ) * score (mask x S) ≤ ∑ j, score (mask x (S ∩ M j)) := by
  induction S using Finset.induction_on with
  | empty => simp [mask_empty]
  | @insert i S hi ih =>
    let d := score (mask x (insert i S)) - score (mask x S)
    have step (j : ι) : (if i ∈ M j then d else 0) ≤
        score (mask x (insert i S ∩ M j)) - score (mask x (S ∩ M j)) := by
      by_cases h : i ∈ M j
      · rw [if_pos h, insert_inter_of_mem h]
        exact mask_mono_gain x S (S ∩ M j) i inter_subset_left
      have e : insert i S ∩ M j = S ∩ M j := by
        ext a
        by_cases ha : a = i
        · simp [ha,h]
        simp [ha]
      rw [if_neg h, e, sub_self]
    have s := sum_le_sum (s := univ) (fun j _ => step j)
    rw [← sum_filter, sum_const, reg, nsmul_eq_mul, sum_sub_distrib] at s
    unfold d at s
    rw [mul_sub] at s
    linarith

/-- Conditional observations can be indexed by arbitrary masks including
wrapped intervals. The covering number below is exact. -/
theorem shearer (x : Ω → Word n) (hx : Function.Injective x)
    (M : ι → Finset (Fin n)) (reg : ∀ i, (univ.filter (fun j => i ∈ M j)).card = k)
    (window : ι → Ω → Word k)
    (h : ∀ j u v, window j u = window j v ↔ ∀ i ∈ M j, x u i = x v i) :
    (k:ℝ) * (Fintype.card Ω * Real.log (Fintype.card Ω)) ≤ ∑ j, score (window j) := by
  have all := mask_bound x M reg univ
  have e (j) : score (mask x (M j)) = score (window j) :=
    score_same _ _ (fun u v => (mask_eq x (M j) u v).trans (h j u v).symm)
  have unit : mask x univ = x := by funext w i; simp [mask]
  simpa only [univ_inter, e, unit, score_inj x hx] using all

end Crease.Law.Pool.Count
