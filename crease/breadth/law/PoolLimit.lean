import PoolInformation
import PoolRates
import Mathlib.Analysis.Subadditive

/-! Block infima are limits for consecutive source marginals. An entire lane
profile is optimized at each width, permitting a single shared error budget. -/
noncomputable section
namespace Crease.Law.Pool
open Finset Filter Topology
variable {d k l : ℕ} {P : Fin d → Source k} {Q : Fin d → Source l}
  {R : Fin d → Source (k+l)} {c D : ℝ}

lemma avg_scale (a : ℝ) (f : Fin d → ℝ) :
    a * avg f = avg (fun j => a * f j) := by
  unfold avg
  rw [← mul_div_assoc, mul_sum]

def objective (pool : Bool) (i b : Fin d → ℝ) : ℝ :=
  if pool then poolCost i b else localCost i b

lemma scale (pool : Bool) (i b : Fin d → ℝ) (a : ℝ) (ha : 0 ≤ a) :
    a * objective pool i b =
      objective pool (fun j => a * i j) (fun j => a * b j) := by
  cases pool <;> simp only [objective, Bool.false_eq_true, ↓reduceIte, localCost, poolCost,
    avg_scale, mul_max_of_nonneg _ _ ha]

lemma combine (pool : Bool) {i b u v w z : Fin d → ℝ}
    (hi : ∀ j, i j ≤ u j + w j) (hb : ∀ j, b j ≤ v j + z j) :
    objective pool i b ≤ objective pool u v + objective pool w z := by
  have sumCap {x y a b r s : ℝ} (hx : x ≤ a + r) (hy : y ≤ b + s) :
      max x y ≤ max a b + max r s :=
    max_le (hx.trans (add_le_add (le_max_left _ _) (le_max_left _ _)))
      (hy.trans (add_le_add (le_max_right _ _) (le_max_right _ _)))
  cases pool
  · simp only [objective, Bool.false_eq_true, ↓reduceIte, localCost, ← avg_add]
    exact avg_mono fun j => sumCap (hi j) (hb j)
  · simp only [objective, ↓reduceIte, poolCost]
    apply sumCap
    · rw [← avg_add]; exact avg_mono hi
    · rw [← avg_add]; exact avg_mono hb

def target (pool : Bool) (c : ℝ) (J : Choices P) :=
  objective pool (bits J) (quota c J)

def price (pool : Bool) (P : Fin d → Source k) (c D : ℝ) :=
  best (fun J : Feasible P D => target pool c J.val)

lemma target_nn (pool : Bool) (J : Choices P) (c : ℝ) : 0 ≤ target pool c J := by
  have hi (j) : 0 ≤ bits J j := div_nonneg (info_nn (J j)) (by positivity)
  cases pool
  · exact avg_nn (fun j => le_max_of_le_left (hi j))
  · exact le_max_of_le_left (avg_nn hi)

lemma price_nn (pool : Bool) (P : Fin d → Source k) (c : ℝ) (hD : 0 ≤ D) :
    0 ≤ price pool P c D :=
  le_best (feasible_exists P hD) fun J => target_nn pool J.val c

lemma target_total (pool : Bool) (J : Choices P) (c : ℝ) (hk : 0 < k) :
    (k:ℝ) * target pool c J =
    objective pool (fun j => info (J j)) (fun j => load (J j).out / c) := by
  have nk : (k:ℝ) ≠ 0 := by positivity
  rw [target, scale _ _ _ _ (by positivity)]
  simp only [bits, quota, ← div_div, mul_div_cancel₀ _ nk]

lemma loss_total (J : Choices P) (hk : 0 < k) :
    (k:ℝ) * loss J = avg fun j => distortion (J j) := by
  have nk : (k:ℝ) ≠ 0 := by positivity
  rw [loss, avg_scale]
  simp only [mul_div_cancel₀ _ nk]

lemma target_join (pool : Bool) (c : ℝ)
    (hk : 0 < k) (hl : 0 < l) (h : ∀ j, Marginals (P j) (Q j) (R j))
    (J : Feasible P D) (K : Feasible Q D) :
    ∃ M : Feasible R D, ((k+l:ℕ):ℝ) * target pool c M.val ≤
        (k:ℝ) * target pool c J.val + (l:ℝ) * target pool c K.val := by
  let M : Choices R := fun j => glue (J.val j) (K.val j) (R j)
  have pos : 0 < k+l := by omega
  have ok : loss M ≤ D := by
    apply le_of_mul_le_mul_left _ (by positivity : (0:ℝ) < (k+l:ℕ))
    rw [loss_total M pos, Nat.cast_add, add_mul]
    have e : (fun j => distortion (M j)) =
        fun j => distortion (J.val j) + distortion (K.val j) :=
      funext fun j => distortion_glue (h j) _ _
    rw [e, avg_add, ← loss_total J.val hk, ← loss_total K.val hl]
    exact add_le_add (mul_le_mul_of_nonneg_left J.property (by positivity))
      (mul_le_mul_of_nonneg_left K.property (by positivity))
  refine ⟨⟨M,ok⟩,?_⟩
  rw [target_total _ _ _ pos, target_total _ _ _ hk, target_total _ _ _ hl]
  apply combine
  · exact fun j => information_glue (h j) (J.val j) (K.val j)
  · intro j
    exact (congrArg (fun x : ℝ => x / c) (load_glue (h j) (J.val j) (K.val j))).le.trans
      (add_div _ _ _).le

lemma point_lower {α : Type} (ha : Nonempty α) {f : α → ℝ} {a b w : ℝ}
    (hw : 0 < w) (h : ∀ x, a ≤ w * f x + b) :
    a ≤ w * best f + b := by
  rw [← sub_le_iff_le_add, ← div_le_iff₀' hw]
  apply le_best ha
  intro x
  rw [div_le_iff₀' hw, sub_le_iff_le_add]
  exact h x

lemma block_join (pool : Bool) (c : ℝ) (hD : 0 ≤ D)
    (hk : 0 < k) (hl : 0 < l) (h : ∀ j, Marginals (P j) (Q j) (R j)) :
    ((k+l:ℕ):ℝ) * price pool R c D ≤
      (k:ℝ) * price pool P c D + (l:ℝ) * price pool Q c D := by
  apply point_lower (feasible_exists P hD) (by positivity)
  intro J
  conv_rhs => rw [add_comm]
  apply point_lower (feasible_exists Q hD) (by positivity)
  intro K
  obtain ⟨M,le⟩ := target_join pool c hk hl h J K
  conv_rhs => rw [add_comm]
  exact le_trans (mul_le_mul_of_nonneg_left
    (best_le (fun Z : Feasible R D => target_nn pool Z.val c) M) (by positivity)) le

/-- Marginals indexed by all widths, including the unique empty block. -/
abbrev Process (d : ℕ) := (k : ℕ) → Fin d → Source k

def Stationary (X : Process d) : Prop :=
  ∀ k l, 0 < k → 0 < l → ∀ j, Marginals (X k j) (X l j) (X (k+l) j)

theorem full_limit (X : Process d) (hs : Stationary X)
    (pool : Bool) (c : ℝ) (hD : 0 ≤ D) :
    Tendsto (fun k => price pool (X k) c D) atTop
      (𝓝 (best (fun t => price pool (X (t+1)) c D))) := by
  let u := fun k : ℕ => (k:ℝ) * price pool (X k) c D
  have sub : Subadditive u := by
    intro k l
    by_cases hk : k = 0
    · simp [u,hk]
    by_cases hl : l = 0
    · simp [u,hl]
    exact block_join pool c hD (Nat.pos_of_ne_zero hk) (Nat.pos_of_ne_zero hl)
      (hs k l (Nat.pos_of_ne_zero hk) (Nat.pos_of_ne_zero hl))
  have bb : BddBelow (Set.range fun n => u n / ↑n) := by
    refine ⟨0, ?_⟩
    rintro _ ⟨n,rfl⟩
    exact div_nonneg (mul_nonneg (by positivity) (price_nn pool (X n) c hD)) (by positivity)
  have pos (n : ℕ) (hn : 0 < n) : u n / n = price pool (X n) c D :=
    mul_div_cancel_left₀ _ (by positivity)
  have lim : sub.lim = best (fun t => price pool (X (t+1)) c D) := by
    unfold Subadditive.lim best
    apply congrArg sInf
    ext a
    constructor
    · rintro ⟨n,hn,rfl⟩
      have p : n ≠ 0 := Nat.ne_of_gt (show 1 ≤ n from hn)
      obtain ⟨t, rfl⟩ := Nat.exists_eq_succ_of_ne_zero p
      exact ⟨t, (pos _ (Nat.succ_pos t)).symm⟩
    · rintro ⟨t,rfl⟩
      exact ⟨t+1, show 1 ≤ t+1 by omega, pos _ (Nat.succ_pos t)⟩
  rw [← lim]
  exact (sub.tendsto_lim bb).congr' ((eventually_gt_atTop 0).mono pos)

theorem price_limits (X : Process d) (hs : Stationary X) (c : ℝ) (hD : 0 ≤ D) :
    Tendsto (fun k => blockA (X k) c D) atTop (𝓝 (rateA (fun t => X (t+1)) c D)) ∧
    Tendsto (fun k => blockC (X k) c D) atTop (𝓝 (rateC (fun t => X (t+1)) c D)) :=
  ⟨full_limit X hs false c hD,full_limit X hs true c hD⟩

end Crease.Law.Pool
