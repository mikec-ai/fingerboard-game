import CoverTables
import CoverPool

/-!
Finite fixed-composition success under an output cap. Count the inputs
of one empirical composition approximated within a total Hamming budget.
All entries of the witnessing list respect the weight cap, and the upper
bound permits mixing arbitrary empirical reconstruction channels.
-/
namespace Crease.Entropy.Breadth.Cover
open Crease.Law Fintype Real
open scoped Classical
noncomputable section
variable {I : Type} [Fintype I] {k r : ℕ}

/-- Total distortion over disjoint binary blocks. -/
def loss (x y : I → Pool.Word k) := ∑ i, Pool.hamming (x i) (y i)

def mass (y : I → Pool.Word k) := ∑ i, Pool.weight (y i)

def successes (x : I → Pool.Word k) (D : ℝ) (l : Fin r → I → Pool.Word k) :=
  (Finset.univ.filter (fun u : Words x => ∃ j, loss u.val (l j) ≤ D)).card

private def criteria (W D : ℝ) (t : Pool.Word k × Pool.Word k → ℕ) : Prop :=
  (∑ ab, t ab * Pool.weight ab.2) ≤ W ∧
  (∑ ab, t ab * Pool.hamming ab.1 ab.2) ≤ D

private theorem counted {A : Type} [Fintype A] [DecidableEq A]
    (x : I → A) (f : A → ℝ) :
    (∑ a, freq x a * f a) = ∑ i, f (x i) := by
  have h (a : A) : (freq x a : ℝ) = Pool.Count.count x a := by
    unfold freq Pool.Count.count
    rw [card_subtype]
  simp only [h,Pool.Count.weighted]

private theorem checks (W D : ℝ) (x y : I → Pool.Word k) :
    criteria W D (freq (joint x y)) ↔ mass y ≤ W ∧ loss x y ≤ D := by
  unfold criteria
  rw [counted,counted]
  rfl

private theorem serve_size (W D : ℝ) (x : I → Pool.Word k) (l : Fin r → I → Pool.Word k)
    (hl : ∀ i, mass (l i) ≤ W) :
    (served x (criteria W D) l).card = successes x D l := by
  unfold served successes
  simp only [checks,hl,true_and]

private theorem mass_eq (y : I → Pool.Word k) (v : Words y) :
    mass v.val = mass y := by
  have h := Equiv.sum_comp (reorder y v) (fun i => Pool.weight (y i))
  simp only [reorder_spec] at h
  exact h

/-- The finite form of the success exponent, optimizing over all joint
tables with the given input type. W and D are total budgets. The number
of lists and the computation required to find them are unrestricted.
These bounds concern list realizations before charging a machine. -/
theorem fixed_composition (x : I → Pool.Word k) (W D : ℝ) (hr : 0 < r)
    (hm : 0 < card I) (ok : ∃ y, mass y ≤ W ∧ loss x y ≤ D) :
    ∃ y, mass y ≤ W ∧ loss x y ≤ D ∧
      (∀ z, mass z ≤ W → loss x z ≤ D → information x y ≤ information x z) ∧
      (∃ l : Fin r → I → Pool.Word k, (∀ i, mass (l i) ≤ W) ∧
        exp (prediction x y r - uncertainty I (Pool.Word k) (Pool.Word k)) / 2 ≤
          (successes x D l : ℝ)) ∧
      (∀ l : Fin r → I → Pool.Word k, (∀ i, mass (l i) ≤ W) →
        (successes x D l : ℝ) ≤
          (card I + 1 : ℝ) ^ (card (Pool.Word k) * card (Pool.Word k)) *
            exp (prediction x y r + uncertainty I (Pool.Word k) (Pool.Word k))) := by
  let S := Finset.univ.filter (fun y => mass y ≤ W ∧ loss x y ≤ D)
  have hn : S.Nonempty := by
    obtain ⟨y,hy⟩ := ok
    exact ⟨y,Finset.mem_filter.mpr ⟨Finset.mem_univ _,hy⟩⟩
  obtain ⟨y,hy,minimal⟩ := S.exists_min_image (information x) hn
  obtain ⟨hw,hd⟩ := (Finset.mem_filter.mp hy).2
  have least (z : I → Pool.Word k) (hz : mass z ≤ W) (hz' : loss x z ≤ D) :=
    minimal z (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hz,hz'⟩)
  refine ⟨y,hw,hd,least,?_,?_⟩
  · obtain ⟨l,h⟩ := (sandwich x y hr hm).1
    refine ⟨fun i => (l i).val,fun i => (mass_eq y (l i)).trans_le hw,h.trans ?_⟩
    apply Nat.cast_le.mpr
    unfold successes covered
    rw [card_subtype]
    apply Finset.card_le_card
    intro u hu
    obtain ⟨i,hi⟩ := (Finset.mem_filter.mp hu).2
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,i,(hit_additive hi Pool.hamming).trans_le hd⟩
  · intro l hl
    rw [← serve_size W D x l hl]
    refine mixed_upper x y _ (fun z h => ?_) l hr hm
    exact (checks W D x z).mp h |>.elim (least z)

/-- No feasible empirical table implies zero successes for every legal list. -/
theorem impossible (x : I → Pool.Word k) (W D : ℝ)
    (no : ¬ ∃ y, mass y ≤ W ∧ loss x y ≤ D)
    (l : Fin r → I → Pool.Word k) (hl : ∀ i, mass (l i) ≤ W) :
    successes x D l = 0 := by
  apply Finset.card_eq_zero.mpr
  rw [← Finset.not_nonempty_iff_eq_empty]
  rintro ⟨u,hu⟩
  obtain ⟨j,hj⟩ := (Finset.mem_filter.mp hu).2
  let e := reorder x u
  let y := l j ∘ e.symm
  have eq : mass y = mass (l j) :=
    Equiv.sum_comp e.symm (fun i => Pool.weight (l j i))
  have comp : loss x y = loss u.val (l j) := by
    unfold loss
    rw [← Equiv.sum_comp e (fun i => Pool.hamming (x i) (y i))]
    apply Finset.sum_congr rfl
    intro i _
    rw [show x (e i) = u.val i from reorder_spec x u i]
    simp [y]
  exact no ⟨y,eq.trans_le (hl j),comp.trans_le hj⟩

end
end Crease.Entropy.Breadth.Cover
