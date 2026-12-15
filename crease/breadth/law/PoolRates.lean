import PoolLaw

/-! Pooling compares *different* minima over a common feasible set.
Both objectives charge the same reconstruction for information and weight.
All d lanes share a single error budget, even inside the infimum. -/
noncomputable section
namespace Crease.Law.Pool
open Finset

variable {k d : ℕ} {P : Fin d → Source k} {D c : ℝ}

def avg (u : Fin d → ℝ) : ℝ := (∑ j, u j) / d
def localCost (i b : Fin d → ℝ) : ℝ := avg (fun j => max (i j) (b j))
def poolCost (i b : Fin d → ℝ) : ℝ := max (avg i) (avg b)

lemma avg_mono {u v : Fin d → ℝ} (h : ∀ j, u j ≤ v j) : avg u ≤ avg v :=
  div_le_div_of_nonneg_right (sum_le_sum fun j _ => h j) (by positivity)

lemma avg_nn {u : Fin d → ℝ} (h : ∀ j, 0 ≤ u j) : 0 ≤ avg u :=
  div_nonneg (sum_nonneg fun j _ => h j) (by positivity)

lemma avg_add (u v : Fin d → ℝ) :
    avg (fun j => u j + v j) = avg u + avg v := by
  unfold avg
  rw [sum_add_distrib, add_div]

lemma avg_sub (u v : Fin d → ℝ) :
    avg (fun j => u j - v j) = avg u - avg v := by
  unfold avg
  rw [sum_sub_distrib, sub_div]

lemma pool_le_local (i b : Fin d → ℝ) : poolCost i b ≤ localCost i b :=
  max_le (avg_mono fun _ => le_max_left _ _) (avg_mono fun _ => le_max_right _ _)

lemma local_le_two {i b : Fin d → ℝ} (hi : ∀ j, 0 ≤ i j) (hb : ∀ j, 0 ≤ b j) :
    localCost i b ≤ 2 * poolCost i b := by
  rw [two_mul]
  calc
    _ ≤ avg (fun j => i j + b j) := avg_mono fun j =>
      max_le (le_add_of_nonneg_right (hb j)) (le_add_of_nonneg_left (hi j))
    _ = _ := avg_add i b
    _ ≤ _ := add_le_add (le_max_left _ _) (le_max_right _ _)

/-- Exact difference at a fixed reconstruction. In particular this applies
to the unique zero-error reconstruction. -/
theorem gap (i b : Fin d → ℝ) :
    localCost i b - poolCost i b =
      min (avg (fun j => max (i j - b j) 0)) (avg (fun j => max (b j - i j) 0)) := by
  have e (x y : ℝ) : max (x - y) 0 = max x y - y := by
    rcases le_total x y with h|h
    · rw [max_eq_right (sub_nonpos.mpr h), max_eq_right h, sub_self]
    · rw [max_eq_left (sub_nonneg.mpr h), max_eq_left h]
  simp_rw [e, avg_sub]
  have swap : (fun j => max (b j) (i j)) = (fun j => max (i j) (b j)) :=
    funext fun j => max_comm _ _
  rw [swap, min_comm]
  unfold localCost poolCost
  rcases le_total (avg i) (avg b) with h|h
  · rw [max_eq_right h, min_eq_right (sub_le_sub_left h _)]
  · rw [max_eq_left h, min_eq_left (sub_le_sub_left h _)]

/-- Joint masses divided by the actual block width, in bits per symbol. -/
abbrev Choices (P : Fin d → Source k) := ∀ j, Joint (P j)
def bits (J : Choices P) (j : Fin d) : ℝ := info (J j) / k
def quota (c : ℝ) (J : Choices P) (j : Fin d) : ℝ := load (J j).out / (c * k)
def loss (J : Choices P) : ℝ := avg (fun j => distortion (J j) / k)
def Feasible (P : Fin d → Source k) (D : ℝ) := {J : Choices P // loss J ≤ D}

def ident (P : Fin d → Source k) : Choices P := fun j => diagonal (P j)

lemma ident_loss (P : Fin d → Source k) : loss (ident P) = 0 := by
  simp [loss, avg, ident]

lemma feasible_exists (P : Fin d → Source k) (hD : 0 ≤ D) : Nonempty (Feasible P D) :=
  ⟨⟨ident P, (ident_loss P).le.trans hD⟩⟩

theorem zero_unique (hd : 0 < d) (hk : 0 < k) (J : Feasible P 0) : J.val = ident P := by
  have dk : 0 < (k:ℝ) := by positivity
  have dd : 0 < (d:ℝ) := by positivity
  have nonneg (j : Fin d) := div_nonneg (distortion_nn (J.val j)) dk.le
  have e : (∑ i, distortion (J.val i) / k) ≤ 0 := by
    simpa using ((div_le_iff₀ dd).mp J.property)
  funext j
  apply (exact_iff (J.val j)).mp
  have le := (single_le_sum (s := univ) (f := fun j => distortion (J.val j) / k)
    (fun j _ => nonneg j) (mem_univ j)).trans e
  exact le_antisymm (by simpa using (div_le_iff₀ dk).mp le) (distortion_nn _)

/-- Elementary optimization on a shared nonempty domain, avoiding any
selection of a particular minimizer. -/
def best {α : Type} (f : α → ℝ) : ℝ := sInf (Set.range f)

lemma best_le {α : Type} {f : α → ℝ} (hf : ∀ x, 0 ≤ f x) (x : α) :
    best f ≤ f x := by
  have bb : BddBelow (Set.range f) := ⟨0, by rintro _ ⟨y,rfl⟩; exact hf y⟩
  exact csInf_le bb (Set.mem_range_self x)

lemma le_best {α : Type} {f : α → ℝ} (ha : Nonempty α) {a : ℝ} (h : ∀ x, a ≤ f x) :
    a ≤ best f := by
  apply le_csInf (Set.range_nonempty f)
  rintro _ ⟨x,rfl⟩
  exact h x

lemma best_const {α : Type} {f : α → ℝ} (ha : Nonempty α) {a : ℝ} (h : ∀ x, f x = a) :
    best f = a := by
  suffices Set.range f = {a} by rw [best, this, csInf_singleton]
  ext x
  simp [h, Set.mem_range, ha, eq_comm]

lemma optimize {α : Type} (ha : Nonempty α) (f g : α → ℝ)
    (h : ∀ x, 0 ≤ g x ∧ g x ≤ f x ∧ f x ≤ 2 * g x) :
    0 ≤ best g ∧ best g ≤ best f ∧ best f ≤ 2 * best g := by
  have lng : ∀ x, 0 ≤ g x := fun x => (h x).1
  have lnf : ∀ x, 0 ≤ f x := fun x => (h x).1.trans (h x).2.1
  refine ⟨le_best ha lng, le_best ha fun x => (best_le lng x).trans (h x).2.1, ?_⟩
  suffices best f / 2 ≤ best g by linarith
  apply le_best ha
  intro x
  exact (div_le_iff₀' (by norm_num : (0:ℝ) < 2)).mpr ((best_le lnf x).trans (h x).2.2)

def blockA (P : Fin d → Source k) (c D : ℝ) :=
  best (fun J : Feasible P D => localCost (bits J.val) (quota c J.val))
def blockC (P : Fin d → Source k) (c D : ℝ) :=
  best (fun J : Feasible P D => poolCost (bits J.val) (quota c J.val))

theorem block_factor (P : Fin d → Source k) (hc : 0 < c) (hD : 0 ≤ D) :
    0 ≤ blockC P c D ∧ blockC P c D ≤ blockA P c D ∧ blockA P c D ≤ 2 * blockC P c D := by
  apply optimize (feasible_exists P hD)
  intro J
  have hi : ∀ j, 0 ≤ bits J.val j :=
    fun j => div_nonneg (info_nn (J.val j)) (by positivity)
  have hb : ∀ j, 0 ≤ quota c J.val j :=
    fun j => div_nonneg (load_nn (J.val j).out) (by positivity)
  exact ⟨le_max_of_le_left (avg_nn hi), pool_le_local _ _, local_le_two hi hb⟩

def hRate (P : Fin d → Source k) (j : Fin d) : ℝ := entropy (P j) / k
def wRate (P : Fin d → Source k) (c : ℝ) (j : Fin d) : ℝ := load (P j) / (c * k)

theorem exact_blocks (P : Fin d → Source k) (c : ℝ) (hd : 0 < d) (hk : 0 < k) :
    blockA P c 0 = localCost (hRate P) (wRate P c) ∧
    blockC P c 0 = poolCost (hRate P) (wRate P c) := by
  have heq (J : Feasible P 0) : bits J.val = hRate P ∧ quota c J.val = wRate P c := by
    rw [zero_unique hd hk J]
    constructor <;> funext j <;> simp [bits, quota, ident, hRate, wRate]
  constructor
  · apply best_const (feasible_exists P le_rfl)
    intro J
    rw [(heq J).1, (heq J).2]
  · apply best_const (feasible_exists P le_rfl)
    intro J
    rw [(heq J).1, (heq J).2]

/-- Supply every positive-width source marginal. The inequality needs no
consistency hypothesis. In particular it holds for stationary sources. -/
abbrev Lanes (d : ℕ) := (t : ℕ) → Fin d → Source (t+1)

def rateA (X : Lanes d) (c D : ℝ) := best fun t => blockA (X t) c D
def rateC (X : Lanes d) (c D : ℝ) := best fun t => blockC (X t) c D

theorem rate_factor (X : Lanes d) (hc : 0 < c) (hD : 0 ≤ D) :
    0 ≤ rateC X c D ∧ rateC X c D ≤ rateA X c D ∧ rateA X c D ≤ 2 * rateC X c D :=
  optimize (inferInstance : Nonempty ℕ) _ _ (fun t => block_factor (X t) hc hD)

-- Generate the equations here so independent imports reuse one declaration.
#print equations localCost
#print equations poolCost

end Crease.Law.Pool
