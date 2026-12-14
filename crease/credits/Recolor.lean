import AvgColors

/-!
Recolor a batch of selected sites from pending to reusable.
Already reusable sites are fixed points, so counts transfer only once.
-/
namespace Crease.Credits.Colors

def recolor (f : Nat → Option Bool) (ys : List Nat) (x : Nat) : Option Bool :=
  if x ∈ ys then some false else f x

private theorem indicator (xs : List Nat) (p : Nat → Bool) :
    (xs.filter p).length = total xs (fun x => if p x then 1 else 0) := by
  rw [← Nat.mul_one (xs.filter p).length, ← tconst, tfilt]

theorem recolored {N : Nat} {ys : List Nat} {f : Nat → Option Bool}
    (nd : ys.Nodup) (inside : ∀ y ∈ ys, y < N ∧ (f y).isSome) :
    count (recolor f ys) N true + (ys.filter fun y => f y == some true).length = count f N true ∧
    count (recolor f ys) N false = count f N false + (ys.filter fun y => f y == some true).length ∧
    ∀ x, (recolor f ys x).isSome = (f x).isSome := by
  let used := fun y => decide (y ∈ ys) && (f y == some true)
  have same : (ys.filter fun y => f y == some true).length =
      ((List.range N).filter used).length := by
    apply Nat.le_antisymm
    · apply card_le (keepDistinct nd _)
      intro y hy
      obtain ⟨mem,ok⟩ := List.mem_filter.mp hy
      exact List.mem_filter.mpr ⟨List.mem_range.mpr (inside y mem).1,by simp [used,mem,ok]⟩
    apply card_le (keepDistinct List.nodup_range _)
    intro y hy
    have ok := (List.mem_filter.mp hy).2
    simpa [used] using ok
  rw [same]
  have avail (x : Nat) : (recolor f ys x).isSome = (f x).isSome := by
    by_cases h : x ∈ ys
    · simp [recolor,h,(inside x h).2]
    simp [recolor,h]
  refine ⟨?_,?_,avail⟩
  all_goals
    simp only [count, indicator, ←tplus]
    apply tcongr
    intro x _
    by_cases h : x ∈ ys
    · have present := (inside x h).2
      cases e : f x with
      | none => simp [e] at present
      | some b => cases b <;> simp [recolor,h,used,e]
    simp [recolor,h,used]

#print axioms recolored

end Crease.Credits.Colors
