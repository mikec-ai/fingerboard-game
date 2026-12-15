import PoolCycle
import SourcePooling

/-!
Bind the finite cyclic estimate to the independent-source converse.
The only count needed from a machine is the number of possible outputs,
or their projections. The allowance for targets per output follows here.
-/
namespace Crease.Entropy.Breadth
open Crease.Law
open MeasureTheory Filter Real Finset
noncomputable section
variable {ι : Type} [Fintype ι] [DecidableEq ι] {n k : ℕ}

def residual {P : Pool.Source k} (J : Pool.Joint P) : ℝ :=
  (Pool.entropy P - Pool.info J) * log 2 / k

open scoped Classical in
def fibers {P : ι → Pool.Source k} (J : ∀ i, Pool.Joint (P i)) (y : ι → Word n) :
    Finset (ι → Word n) :=
  if e : k ≤ n then
    Fintype.piFinset (fun i => univ.filter (fun x => Pool.HasProfile (J i) e x (y i)))
  else ∅

lemma fibers_mem {P : ι → Pool.Source k} (J : ∀ i, Pool.Joint (P i)) (e : k ≤ n)
    (x y : ι → Word n) (h : ∀ i, Pool.HasProfile (J i) e (x i) (y i)) :
    x ∈ fibers J y := by
  classical
  rw [fibers,dif_pos e,Fintype.mem_piFinset]
  exact fun i => mem_filter.mpr ⟨mem_univ _,h i⟩

theorem joint_volume {P : ι → Pool.Source k} (J : ∀ i, Pool.Joint (P i))
    (hk : 0 < k) (y : ι → Word n) :
    ((fibers J y).card : ℝ) ≤ exp ((∑ i, residual (J i))*n) := by
  classical
  by_cases e : k ≤ n
  · rw [fibers,dif_pos e,Fintype.card_piFinset,Nat.cast_prod,sum_mul,exp_sum]
    exact prod_le_prod (fun i _ => Nat.cast_nonneg _) fun i _ =>
      Pool.cyclic_volume (J i) hk e (y i) _ fun _ h => (mem_filter.mp h).2
  · rw [fibers,dif_neg e,card_empty,Nat.cast_zero]
    exact (exp_pos _).le

variable {T : ℕ → Type} {types : (n : ℕ) → Finset (T n)}
    {P : (n : ℕ) → T n → ι → Pool.Source k}

/-- For fixed block width and arbitrary data-dependent reconstruction,
the projected descriptions only have to pay for the possible output
words. The correction term is the empirical conditional entropy rate. -/
theorem cyclic_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hk : 0 < k) (small : SmallProfiles types) (J : ∀ n t i, Pool.Joint (P n t i))
    (plans : (G : Finset ι) → (n : ℕ) → T n → Finset (G → Word n))
    (budget : (n : ℕ) → T n → ℝ) (load : (n : ℕ) → T n → ι → ℝ)
    (hc : ∀ G : Finset ι, ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((plans G n t).card : ℝ) ≤ exp ((budget n t - (∑ i ∈ univ \ G, load n t i) + ε)*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ t ∈ types n,
      ∀ y : ι → Word n, (∀ i, Pool.HasProfile (J n t i) e (pref n (x i)) (y i)) →
      (∀ G : Finset ι, (fun i : G => y i) ∈ plans G n t) →
      ∑ i, max (rate (μ i) - residual (J n t i)) (load n t i) ≤ budget n t + δ := by
  classical
  let targets := fun (G : Finset ι) (n : ℕ) (t : T n) =>
    fun y : G → Word n => fibers (fun i : G => J n t i) y
  let D := fun G n t => (plans G n t).biUnion (targets G n t)
  let u := fun n t i => residual (J n t i)
  have cap (G : Finset ι) : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((D G n t).card : ℝ) ≤ exp ((projectedCost (budget n t) (load n t) (u n t) G + ε)*n) := by
    apply profile_cover_bound (plans G) (targets G)
      (fun n t => budget n t - ∑ i ∈ univ \ G, load n t i)
      (fun n t => ∑ i ∈ G, u n t i) (hc G)
    intro ε pos
    apply Eventually.of_forall
    intro n t _ y _
    apply (joint_volume (fun i : G => J n t i) hk y).trans
    change exp ((∑ i : G, u n t i)*n) ≤ _
    rw [sum_coe_sort]
    exact exp_le_exp.mpr (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right pos.le)
      (Nat.cast_nonneg _))
  filter_upwards [all_projections_lower μ hμ small D budget load u cap] with x bound δ pos
  filter_upwards [bound δ pos] with n lower e t ht y hy hit
  exact lower t ht fun G => mem_biUnion.mpr ⟨_,hit G,
    fibers_mem (fun i : G => J n t i) e _ _ (fun i => hy i)⟩

/-- The pooled machine needs only a bound on whole plans and total
load. It has no projection hypothesis. -/
theorem cyclic_pooled_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hk : 0 < k) (small : SmallProfiles types) (J : ∀ n t i, Pool.Joint (P n t i))
    (plans : (n : ℕ) → T n → Finset (ι → Word n))
    (budget : (n : ℕ) → T n → ℝ) (load : (n : ℕ) → T n → ι → ℝ)
    (hc : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      ((plans n t).card : ℝ) ≤ exp ((budget n t + ε)*n))
    (hl : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (plans n t).Nonempty → (∑ i, load n t i) ≤ budget n t + ε) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ t ∈ types n,
      ∀ y ∈ plans n t, (∀ i, Pool.HasProfile (J n t i) e (pref n (x i)) (y i)) →
      max (∑ i, (rate (μ i) - residual (J n t i))) (∑ i, load n t i) ≤ budget n t + δ := by
  classical
  let targets := fun (n : ℕ) (t : T n) => fun y : ι → Word n => fibers (J n t) y
  let D := fun n t => (plans n t).biUnion (targets n t)
  let u := fun n t i => residual (J n t i)
  have cap := profile_cover_bound plans targets budget (fun n t => ∑ i, u n t i) hc
    (fun _ pos => Eventually.of_forall fun n t _ y _ =>
      (joint_volume (J n t) hk y).trans (exp_le_exp.mpr
        (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right pos.le) (Nat.cast_nonneg _))))
  have loadCap : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t ∈ types n,
      (D n t).Nonempty → (∑ i, load n t i) ≤ budget n t + ε := by
    intro ε pos
    filter_upwards [hl ε pos] with n cost t ht hit
    obtain ⟨x,hx⟩ := hit
    obtain ⟨y,hy,_⟩ := mem_biUnion.mp hx
    exact cost t ht ⟨y,hy⟩
  filter_upwards [pooled_lower μ hμ small D budget load u cap loadCap] with x bound δ pos
  filter_upwards [bound δ pos] with n lower e t ht y hy h
  exact lower t ht (mem_biUnion.mpr ⟨y,hy,fibers_mem _ e _ _ h⟩)

#print axioms cyclic_lower
#print axioms cyclic_pooled_lower

end
end Crease.Entropy.Breadth
