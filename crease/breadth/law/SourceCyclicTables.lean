import SourceCyclic

/-! Explicit profile alphabet, including the actual empirical table
of each target and candidate output. No arbitrary profile oracle. -/
namespace Crease.Entropy.Breadth
open Crease.Law
open MeasureTheory Filter Real Finset
noncomputable section
variable {ι : Type} [Fintype ι] [DecidableEq ι] {n k : ℕ}

abbrev CyclicTable (k n : ℕ) :=
  {t : (Word k × Word k) → Fin (n+1) // 0 < n ∧ ∑ p, ((t p).val : ℝ) = n}

abbrev Tables (ι : Type) (k n : ℕ) := ι → CyclicTable k n

theorem small_tables (ι : Type) [Fintype ι] [DecidableEq ι] (k : ℕ) :
    SmallProfiles (fun n => (univ : Finset (Tables ι k n))) := by
  apply small_profiles_poly (Fintype.card (Word k × Word k) * Fintype.card ι)
  apply Eventually.of_forall
  intro n
  rw [card_univ,Fintype.card_fun,pow_mul]
  apply Nat.pow_le_pow_left
  apply (Fintype.card_subtype_le _).trans
  rw [Fintype.card_fun,Fintype.card_fin]

namespace CyclicTable

def mass (t : CyclicTable k n) (a b : Word k) : ℝ := (t.val (a,b)).val / (n:ℝ)

lemma mass_total (t : CyclicTable k n) : ∑ a, ∑ b, mass t a b = 1 := by
    have hp : (0:ℝ) < n := Nat.cast_pos.mpr t.property.1
    have h := t.property.2
    rw [Fintype.sum_prod_type] at h
    simp only [mass, ← sum_div,h,div_self hp.ne']
def law (t : CyclicTable k n) : Pool.Source k where
  p a := ∑ b, mass t a b
  nn := by intro a; apply sum_nonneg; intro b _; unfold mass; positivity
  total := mass_total t

def joint (t : CyclicTable k n) : Pool.Joint t.law where
  p := mass t
  nn := by intro a b; unfold mass; positivity
  rows := fun _ => rfl

def observe (hk : 0 < k) (e : k ≤ n) (x y : Word n) : CyclicTable k n := by
  let f := fun j => (Pool.cyclicWindow e x j,Pool.cyclicWindow e y j)
  have bound (p : Word k × Word k) : (univ.filter fun j => f j = p).card < n+1 := by
    apply Nat.lt_succ_of_le
    exact (card_filter_le _ _).trans (by rw [card_univ,Fintype.card_fin])
  refine ⟨fun p => ⟨_,bound p⟩,hk.trans_le e,?_⟩
  have s := Pool.Count.weighted f (fun _ => 1)
  simpa only [mul_one,sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul] using s

theorem observed (hk : 0 < k) (e : k ≤ n) (x y : Word n) :
    Pool.HasProfile (observe hk e x y).joint e x y := by
  intro a b
  have hp : (0:ℝ) < n := Nat.cast_pos.mpr (hk.trans_le e)
  unfold joint mass
  rw [mul_div_cancel₀ _ hp.ne']
  rfl

end CyclicTable

def observed (hk : 0 < k) (e : k ≤ n) (x : ι → Ω) (y : ι → Word n) : Tables ι k n :=
  fun i => CyclicTable.observe hk e (pref n (x i)) (y i)

def tableLoad (c : ℝ) (t : CyclicTable k n) : ℝ :=
  Pool.load t.joint.out / (c*k) * log 2

omit [Fintype ι] [DecidableEq ι] in
theorem observed_charges (hk : 0 < k) (e : k ≤ n) (x : ι → Ω) (y : ι → Word n)
    (i : ι) (c : ℝ) :
    Pool.distortion (observed hk e x y i).joint / k = Pool.hamming (pref n (x i)) (y i) / n ∧
    tableLoad c (observed hk e x y i) = Pool.weight (y i) / (c*n) * log 2 := by
  have hp : (0:ℝ) < n := Nat.cast_pos.mpr (hk.trans_le e)
  have hq : (0:ℝ) < k := by positivity
  obtain ⟨a,b⟩ := (CyclicTable.observed hk e (pref n (x i)) (y i)).charges
  constructor
  · apply (div_eq_div_iff hq.ne' hp.ne').mpr
    rw [mul_comm, mul_comm _ (k:ℝ)]
    exact a.symm
  unfold tableLoad
  rw [mul_comm c,mul_comm c,div_mul_eq_div_div,div_mul_eq_div_div]
  congr 2
  apply (div_eq_div_iff hq.ne' hp.ne').mpr
  rw [mul_comm,mul_comm _ (k:ℝ)]
  exact b.symm

theorem empirical_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hk : 0 < k) (c : ℝ)
    (plans : (G : Finset ι) → (n : ℕ) → Tables ι k n → Finset (G → Word n))
    (budget : ℕ → ℝ)
    (hc : ∀ G : Finset ι, ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t,
      ((plans G n t).card : ℝ) ≤ exp ((budget n - (∑ i ∈ univ \ G, tableLoad c (t i)) + ε)*n)) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : ι → Word n,
      (∀ G : Finset ι, (fun i : G => y i) ∈ plans G n (observed hk e x y)) →
      ∑ i, max (rate (μ i) - residual (observed hk e x y i).joint)
        (tableLoad c (observed hk e x y i)) ≤ budget n + δ := by
  have low := cyclic_lower μ hμ hk (small_tables ι k) (fun _ t i => (t i).joint)
    plans (fun n _ => budget n) (fun _ t i => tableLoad c (t i))
    (fun G ε pos => (hc G ε pos).mono fun _ h t _ => h t)
  filter_upwards [low] with x bound δ pos
  filter_upwards [bound δ pos] with n step e y hit
  exact step e (observed hk e x y) (mem_univ _) y (fun i =>
    CyclicTable.observed hk e (pref n (x i)) (y i)) hit

theorem empirical_pooled_lower (μ : ι → Measure Ω)
    [∀ i, IsProbabilityMeasure (μ i)] (hμ : ∀ i, Ergodic shift (μ i))
    (hk : 0 < k) (c : ℝ)
    (plans : (n : ℕ) → Tables ι k n → Finset (ι → Word n)) (budget : ℕ → ℝ)
    (hc : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t,
      ((plans n t).card : ℝ) ≤ exp ((budget n + ε)*n))
    (hl : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop, ∀ t,
      (plans n t).Nonempty → (∑ i, tableLoad c (t i)) ≤ budget n + ε) :
    ∀ᵐ x ∂Measure.pi μ, ∀ δ : ℝ, 0 < δ → ∀ᶠ n in atTop, ∀ e : k ≤ n, ∀ y : ι → Word n,
      y ∈ plans n (observed hk e x y) →
      max (∑ i, (rate (μ i) - residual (observed hk e x y i).joint))
        (∑ i, tableLoad c (observed hk e x y i)) ≤ budget n + δ := by
  have low := cyclic_pooled_lower μ hμ hk (small_tables ι k) (fun _ t i => (t i).joint)
    plans (fun n _ => budget n) (fun _ t i => tableLoad c (t i))
    (fun ε pos => (hc ε pos).mono fun _ h t _ => h t)
    (fun ε pos => (hl ε pos).mono fun _ h t _ => h t)
  filter_upwards [low] with x bound δ pos
  filter_upwards [bound δ pos] with n step e y hit
  exact step e (observed hk e x y) (mem_univ _) y hit (fun i =>
    CyclicTable.observed hk e (pref n (x i)) (y i))

#print axioms observed_charges
#print axioms empirical_lower
#print axioms empirical_pooled_lower

end
end Crease.Entropy.Breadth
