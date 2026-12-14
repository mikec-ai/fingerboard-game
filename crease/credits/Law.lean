import Common

/-!
Study 019. Draw a scale uniformly, then two independent points on that scale.
Keep the whole list, with repetitions, when computing the unrestricted average.
-/

namespace Crease.Credits.Law

abbrev Draw := Nat × Nat

def radii (W : Nat) : List Nat :=
  (List.range W).flatMap fun a => (List.range W).map fun b => (a-b)+(b-a)

def block (copies : Nat → Nat) (w : Nat) : List Draw :=
  (List.range (copies w)).flatMap fun _ => (radii w).map fun r => (w,r)

def sample (copies : Nat → Nat) (widths : List Nat) : List Draw :=
  widths.flatMap (block copies)

def allowed (t : Nat) (hist : List Draw) (x : Draw) : Bool :=
  decide (x.1 ∉ hist.map Prod.fst ∧ x.1 ≤ x.2*t)

private theorem flat_length {α β : Type} {xs : List α} {f : α → List β} {m : Nat}
    (same : ∀ x ∈ xs, (f x).length = m) :
    (xs.flatMap f).length = xs.length * m := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.flatMap_cons, List.length_append, List.length_cons, Nat.succ_mul]
    rw [same x (by simp), ih (fun y hy => same y (by simp [hy])), Nat.add_comm]

theorem radii_length (w : Nat) : (radii w).length = w*w := by
  unfold radii
  rw [flat_length (m:=w) (by simp), List.length_range]

theorem block_length (copies : Nat → Nat) (w : Nat) :
    (block copies w).length = copies w * (w*w) := by
  unfold block
  rw [flat_length (m:=w*w) (by simp [radii_length]), List.length_range]

theorem sample_length {copies : Nat → Nat} {widths : List Nat} {M : Nat}
    (eq : ∀ w ∈ widths, copies w * (w*w) = M) :
    (sample copies widths).length = widths.length * M := by
  exact flat_length (fun w hw => (block_length copies w).trans (eq w hw))

private theorem flat_le {α β : Type} {xs : List α} {f : α → List β} {t m : Nat}
    (bound : ∀ x ∈ xs, t * (f x).length ≤ m) :
    t * (xs.flatMap f).length ≤ xs.length * m := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.flatMap_cons, List.length_append, Nat.mul_add, List.length_cons, Nat.succ_mul]
    rw [Nat.add_comm (xs.length * m)]
    exact Nat.add_le_add (bound x (by simp)) (ih (fun y hy => bound y (by simp [hy])))

-- Every rejected second point lies in the interval [a-q, a+q] clipped at 0,
-- q=floor(w/t). The interval has length at most 2q+1.
theorem near_row (w t a : Nat) (ht : 0 < t) (hw : t ≤ w) :
    t * ((List.range w).filter (fun b => decide (((a-b)+(b-a))*t < w))).length ≤
      3 * w := by
  let q := w / t
  have nd : ((List.range w).filter (fun b => decide (((a-b)+(b-a))*t < w))).Nodup :=
    List.Nodup.sublist List.filter_sublist List.nodup_range
  have subset : ∀ b ∈ (List.range w).filter (fun b => decide (((a-b)+(b-a))*t < w)),
      b ∈ List.range' (a-q) (q+q+1) := by
    intro b hb
    have close : ((a-b)+(b-a))*t < w := of_decide_eq_true (List.mem_filter.mp hb).2
    have h : (a-b)+(b-a) ≤ q := (Nat.le_div_iff_mul_le ht).mpr (Nat.le_of_lt close)
    apply List.mem_range'.mpr
    exact ⟨b-(a-q), by omega, by rw [Nat.one_mul]; omega⟩
  have size := card_le nd subset
  rw [List.length_range'] at size
  apply Nat.le_trans (Nat.mul_le_mul_left t size)
  have h : t*q ≤ w := by rw [Nat.mul_comm]; exact Nat.div_mul_le_self w t
  rw [Nat.mul_add, Nat.mul_add, Nat.mul_one]
  omega

theorem near_scale (w t : Nat) (ht : 0 < t) (hw : t ≤ w) :
    t * ((radii w).filter (fun r => decide (r*t < w))).length ≤ 3 * (w*w) := by
  unfold radii
  rw [List.filter_flatMap]
  apply Nat.le_trans (flat_le (m:=3*w) ?_)
  · rw [List.length_range, Nat.mul_left_comm w 3]; exact Nat.le_refl _
  intro a _
  rw [List.filter_map, List.length_map]
  exact near_row w t a ht hw

private def used (hist : List Draw) (w : Nat) : Bool := decide (w ∈ hist.map Prod.fst)

private theorem block_ok {copies : Nat → Nat} {M w t : Nat} (ht : 0 < t) (hw : t ≤ w)
    (weight : copies w * (w*w) = M) (hist : List Draw) (fresh : used hist w = false) :
    t * ((block copies w).filter fun r => !allowed t hist r).length ≤ 3*M := by
  have fw : w ∉ hist.map Prod.fst := by simpa [used] using fresh
  unfold block
  rw [List.filter_flatMap]
  apply Nat.le_trans (flat_le (m:=3*(w*w)) ?_)
  · rw [List.length_range, Nat.mul_left_comm (copies w) 3, weight]
    exact Nat.le_refl _
  intro a _
  rw [List.filter_map, List.length_map]
  have neg : ∀ u : Nat, (!decide (w ≤ u)) = decide (u < w) := by
    intro u
    by_cases h : w ≤ u
    · simp [h, Nat.not_lt_of_le h]
    · simp [h, Nat.lt_of_not_ge h]
  simpa [Function.comp_def, allowed, fw, neg] using near_scale w t ht hw

private theorem used_bound {copies : Nat → Nat} {widths : List Nat} {t M : Nat}
    (ht : 0 < t) (wide : ∀ w ∈ widths, t ≤ w)
    (eq : ∀ w ∈ widths, copies w * (w*w) = M) (hist : List Draw) :
    t * ((sample copies widths).filter fun r => !allowed t hist r).length ≤
    (widths.filter (used hist)).length * (t*M) + widths.length*(3*M) := by
  induction widths with
  | nil => simp [sample]
  | cons w ws ih =>
    have sub := ih (fun x hx => wide x (by simp [hx])) (fun x hx => eq x (by simp [hx]))
    have hM := eq w (by simp)
    have hw := wide w (by simp)
    rw [show sample copies (w::ws) = block copies w ++ sample copies ws from List.flatMap_cons,
      List.filter_append, List.length_append, Nat.mul_add, List.filter_cons, List.length_cons, Nat.succ_mul]
    split
    · have hb := List.length_filter_le (fun r => !allowed t hist r) (block copies w)
      rw [block_length, hM] at hb
      have := Nat.mul_le_mul_left t hb
      rw [List.length_cons, Nat.succ_mul]
      omega
    · next h =>
      have := block_ok ht hw hM hist (by simpa using h)
      omega

/-- At most `(hist.length + 3)/t` of a draw's original mass is removed. -/
theorem excluded {t M : Nat} {widths : List Nat} {copies : Nat → Nat}
    (ht : 0 < t) (hn : widths.length = t) (nd : widths.Nodup)
    (wide : ∀ w ∈ widths, t ≤ w) (eq : ∀ w ∈ widths, copies w * (w*w) = M)
    (hist : List Draw) :
    t * ((sample copies widths).filter fun r => !allowed t hist r).length ≤
    (hist.length + 3) * (sample copies widths).length := by
  have few : (widths.filter (used hist)).length ≤ (hist.map Prod.fst).length := by
    refine card_le (List.Nodup.sublist List.filter_sublist nd) ?_
    intro w hw
    exact of_decide_eq_true (List.mem_filter.mp hw).2
  rw [List.length_map] at few
  apply Nat.le_trans (used_bound ht wide eq hist)
  rw [sample_length eq, hn, Nat.add_mul, Nat.mul_left_comm t 3]
  exact Nat.add_le_add_right (Nat.mul_le_mul_right _ few) _

theorem numeric {J t K : Nat} (hJ : 257 ≤ J) (ht : t = J^7) (hk : K = 8*J*J) :
    K*(2*J)^2*(K+3) ≤ t := by
  have h : 96 ≤ J^2 := Nat.le_trans (by decide : 96 ≤ 257^2) (Nat.pow_le_pow_left hJ 2)
  rw [hk, ht, Nat.mul_add]
  calc
    _ = (256 * J^2 + 96) * J^4 := by
      rw [Nat.add_mul]
      simp only [Nat.pow_succ, Nat.pow_zero, Nat.one_mul]
      congr 1
      · rw [show 256 = 8 * 2 * 2 * 8 by decide]; ac_rfl
      · rw [show 96 = 8 * 2 * 2 * 3 by decide]; ac_rfl
    _ ≤ (257 * J^2) * J^4 := Nat.mul_le_mul_right _ (by omega)
    _ ≤ (J * J^2) * J^4 := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ hJ)
    _ = J^7 := by rw [← Nat.pow_succ', ← Nat.pow_add]

/-- Admissible budget for the per-center drift bound. The history needs
no validity invariant, just the bound on its length. -/
theorem budget {J t K M : Nat} {widths : List Nat} {copies : Nat → Nat}
    (hJ : 257 ≤ J) (ht : t = J^7) (hk : K = 8*J*J)
    (hn : widths.length = t) (nd : widths.Nodup)
    (wide : ∀ w ∈ widths, t ≤ w) (eq : ∀ w ∈ widths, copies w * (w*w) = M)
    (hist : List Draw) (len : hist.length < K) :
    K*(2*J)^2*((sample copies widths).filter fun r => !allowed t hist r).length ≤
    (sample copies widths).length := by
  have pos : 0 < t := by rw [ht]; exact Nat.pow_pos (by omega)
  apply Nat.le_of_mul_le_mul_left _ pos
  rw [Nat.mul_left_comm t (K*(2*J)^2)]
  apply Nat.le_trans (Nat.mul_le_mul_left _ (excluded pos hn nd wide eq hist))
  rw [← Nat.mul_assoc]
  exact Nat.mul_le_mul_right _ (Nat.le_trans (Nat.mul_le_mul_left _ (show hist.length+3 ≤ K+3 by omega))
    (numeric hJ ht hk))

theorem sample_cons (copies : Nat → Nat) (w : Nat) (ws : List Nat) :
    sample copies (w::ws) = block copies w ++ sample copies ws := List.flatMap_cons

theorem block_sum (copies : Nat → Nat) (w : Nat) (F : Nat → Nat) :
    ((block copies w).map (fun r => F r.2)).sum =
    copies w * ((radii w).map F).sum := by
  unfold block
  generalize copies w = n
  induction n with
  | zero => simp
  | succ n ih =>
    have sa (l k : List Nat) : (l ++ k).sum = l.sum + k.sum := by
      induction l with
      | nil => simp
      | cons x l h => simp [h, Nat.add_assoc]
    rw [List.range_succ, List.flatMap_append, List.map_append, sa, ih]
    simp [List.map_map, Function.comp_def, Nat.succ_mul]

#print axioms sample_cons
#print axioms block_sum
#print axioms radii_length
#print axioms block_length
#print axioms sample_length
#print axioms near_row
#print axioms near_scale
#print axioms excluded
#print axioms numeric
#print axioms budget

end Crease.Credits.Law
