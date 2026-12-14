import Std

/-!
Finite offset selection for Study 018 p. 4. The input need not be sorted.
Read a fan from the end, starting at its last element. The surviving
center of the bisections is used only in the proof. Taking the innermost
discarded extreme as the first base avoids a special case at exact doubling.
-/

namespace Crease.Credits.Fan

/-- Positive for progress from `y` to `x` in the indicated direction. -/
def jump (up : Bool) (x y : Nat) := if up then x - y else y - x

/-- Farthest first. Each jump is larger than even the entire preceding
span to its starting point, hence larger than the preceding jump. -/
def Increasing (up : Bool) : List Nat → Prop
  | [] | [_] => True
  | x :: y :: zs => 0 < jump up x y ∧
      (∀ z ∈ zs, jump up y z < jump up x y) ∧ Increasing up (y :: zs)

private def Doubles (up : Bool) (b : Nat) : List Nat → Prop
  | [] => True
  | x :: xs => 0 < jump up x b ∧
      (∀ y ∈ xs, 2 * jump up y b ≤ jump up x b) ∧ Doubles up b xs

private theorem positive {up : Bool} {b : Nat} {xs : List Nat}
    (h : Doubles up b xs) : ∀ x ∈ xs, 0 < jump up x b := by
  induction xs with
  | nil => simp
  | cons y ys ih =>
    rw [Doubles] at h
    intro x hx
    rcases List.mem_cons.mp hx with rfl | ht
    · exact h.1
    · exact ih h.2.2 x ht

private theorem strict {up : Bool} {b : Nat} {xs : List Nat}
    (h : Doubles up b xs) : xs.Nodup ∧ Increasing up xs := by
  induction xs with
  | nil => simp [Increasing]
  | cons x ys ih =>
    rw [Doubles] at h
    obtain ⟨nd, inc⟩ := ih h.2.2
    have out : x ∉ ys := by
      intro hx
      have := h.2.1 x hx
      omega
    refine ⟨List.nodup_cons.mpr ⟨out, nd⟩, ?_⟩
    cases ys with
    | nil => exact True.intro
    | cons y zs =>
      have hd := h.2.1 y (by simp)
      have hy := positive h.2.2 y (by simp)
      rw [Increasing]
      refine ⟨?_, ?_, inc⟩
      · cases up <;> simp [jump] at hd hy ⊢ <;> omega
      · intro z hz
        have hp := positive h.2.2 z (List.mem_cons_of_mem _ hz)
        cases up <;> simp [jump] at hd hy hp ⊢ <;> omega

private theorem extremes {xs : List Nat} (nd : xs.Nodup) (len : 2 ≤ xs.length) :
    ∃ l r, l ∈ xs ∧ r ∈ xs ∧ l < r ∧ ∀ x ∈ xs, l ≤ x ∧ x ≤ r := by
  have ne : xs ≠ [] := List.length_pos_iff.mp (by omega)
  cases hl : xs.min? with
  | none => exact (ne (List.min?_eq_none_iff.mp hl)).elim
  | some l =>
    obtain ⟨lm, low⟩ := (List.min?_eq_some_iff Nat.le_refl
      (by intros; rw [Nat.min_def]; split <;> simp) (fun _ _ _ => Nat.le_min)).mp hl
    cases hr : xs.max? with
    | none => exact (ne (List.max?_eq_none_iff.mp hr)).elim
    | some r =>
      obtain ⟨rm, high⟩ := (List.max?_eq_some_iff Nat.le_refl
        (by intros; rw [Nat.max_def]; split <;> simp) (fun _ _ _ => Nat.max_le)).mp hr
      refine ⟨l, r, lm, rm, ?_, fun x hx => ⟨low x hx, high x hx⟩⟩
      match xs with
      | [] | [_] => simp at len
      | x :: y :: ys =>
        have distinct : x ≠ y := by
          intro e
          exact (List.nodup_cons.mp nd).1 (by simp [e])
        have := low x (by simp)
        have := low y (by simp)
        have := high x (by simp)
        have := high y (by simp)
        omega

private theorem partition (xs : List Nat) (p : Nat → Bool) :
    (xs.filter p).length + (xs.filter (fun x => !(p x))).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases hp : p x <;> simp [List.filter_cons, hp] <;> omega

/-- Each bisection provides a discarded outer point, on one of the two sides.
The inner points are at most half as far from the final center on that side. -/
private theorem halve {k : Nat} {xs : List Nat} (nd : xs.Nodup)
    (big : 2^k ≤ xs.length) :
    ∃ b ∈ xs, ∃ below above : List Nat,
      k ≤ below.length + above.length ∧ below ⊆ xs ∧ above ⊆ xs ∧
      Doubles false b below ∧ Doubles true b above := by
  induction k generalizing xs with
  | zero =>
    obtain ⟨b, hb⟩ := xs.exists_mem_of_ne_nil (List.length_pos_iff.mp big)
    exact ⟨b, hb, [], [], by simp [Doubles]⟩
  | succ k ih =>
    rw [Nat.pow_succ] at big
    have pos : 0 < 2^k := Nat.pow_pos (by decide)
    obtain ⟨l, r, lm, rm, lr, bounds⟩ := extremes nd (by omega)
    let p := fun x : Nat => decide (2*x ≤ l+r)
    by_cases enough : 2^k ≤ (xs.filter p).length
    · obtain ⟨b, hb, lo, hi, count, sublo, subhi, dlo, dhi⟩ :=
        ih (nd.sublist List.filter_sublist) enough
      have mb := (List.mem_filter.mp hb).1
      have side (x : Nat) (hx : x ∈ xs.filter p) : 2*x ≤ l+r :=
        of_decide_eq_true (List.mem_filter.mp hx).2
      have := side b hb
      have := bounds b mb
      refine ⟨b, mb, lo, r :: hi, by simp; omega, fun _ h => (List.mem_filter.mp (sublo h)).1,
        List.cons_subset.mpr ⟨rm, fun _ h => (List.mem_filter.mp (subhi h)).1⟩, dlo, ?_⟩
      rw [Doubles]
      refine ⟨by simp [jump]; omega, ?_, dhi⟩
      intro x hx
      have := side x (subhi hx)
      simp [jump]
      omega
    · have right : 2^k ≤ (xs.filter (fun x => !(p x))).length := by
        have := partition xs p
        omega
      obtain ⟨b, hb, lo, hi, count, sublo, subhi, dlo, dhi⟩ :=
        ih (nd.sublist List.filter_sublist) right
      have mb := (List.mem_filter.mp hb).1
      have side (x : Nat) (hx : x ∈ xs.filter (fun x => !(p x))) : l+r < 2*x := by
        simpa [p] using (List.mem_filter.mp hx).2
      have := side b hb
      have := bounds b mb
      refine ⟨b, mb, l :: lo, hi, by simp; omega,
        List.cons_subset.mpr ⟨lm, fun _ h => (List.mem_filter.mp (sublo h)).1⟩,
        fun _ h => (List.mem_filter.mp (subhi h)).1, ?_, dhi⟩
      rw [Doubles]
      refine ⟨by simp [jump]; omega, ?_, dlo⟩
      intro x hx
      have := side x (sublo hx)
      simp [jump]
      omega

/-- A one-sided fan with strictly increasing jumps. Its final list entry
is the starting base. Every selected base retains any input membership
properties, such as carrying all translations by a cube of binary gaps. -/
theorem fan {m : Nat} {points : List Nat} (nd : points.Nodup)
    (big : 2^(2*m) ≤ points.length) :
    ∃ up : Bool, ∃ selected : List Nat, m ≤ selected.length ∧ selected.Nodup ∧
      (∀ x ∈ selected, x ∈ points) ∧ Increasing up selected := by
  obtain ⟨b, _, lo, hi, count, sublo, subhi, dlo, dhi⟩ := halve nd big
  by_cases enough : m ≤ lo.length
  · exact ⟨false, lo, enough, (strict dlo).1, fun _ h => sublo h, (strict dlo).2⟩
  · exact ⟨true, hi, by omega, (strict dhi).1, fun _ h => subhi h, (strict dhi).2⟩

#print axioms fan
end Crease.Credits.Fan
