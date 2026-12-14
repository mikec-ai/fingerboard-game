import Fan
import AllPacket

/-! Turn an abstract fan into the integral tail heights of the packet theorem. -/
namespace Crease.Credits.Fan
open AllPacket

/-- Up uses the mirrored phase. Down uses the unmoved orientation. -/
def offset (up : Bool) (b x : Nat) : Int :=
  6 * (jump up x b : Int) + (if up then 1 else 2)

def ticks (up : Bool) (b : Nat) (xs : List Nat) := xs.reverse.map (offset up b)

private theorem anchored {up : Bool} {x b : Nat} {xs : List Nat}
    (inc : Increasing up (x :: xs)) (start : (x :: xs).getLast? = some b) :
    ∀ y ∈ x :: xs, if up then b ≤ y else y ≤ b := by
  induction xs generalizing x with
  | nil =>
    simp at start
    simp [start]
  | cons y ys ih =>
    rw [Increasing] at inc
    rw [List.getLast?_cons_cons] at start
    have tail := ih inc.2.2 start
    intro z hz
    rcases List.mem_cons.mp hz with rfl | h
    · have side := tail y (by simp)
      have head := inc.1
      cases up <;> simp [jump] at side head ⊢ <;> omega
    · exact tail z h

private def lastStep (up : Bool) (b x : Nat) : List Nat → Int
  | [] => offset up b x
  | y :: _ => offset up b x - offset up b y

/-- Keep the continuation explicit. Extending a fan by a new extreme then
needs only the last two heights, regardless of the number of earlier steps. -/
private theorem execute {up : Bool} {x b : Nat} {xs : List Nat} {ts : List Int} {T : Int}
    (inc : Increasing up (x :: xs)) (start : (x :: xs).getLast? = some b)
    (limit : offset up b x ≤ T)
    (tail : increasing T (offset up b x) (lastStep up b x xs) ts) :
    increasing T 0 0 (ticks up b (x :: xs) ++ ts) := by
  induction xs generalizing x ts with
  | nil =>
    simp only [ticks, List.reverse_cons, List.reverse_nil, List.map_cons, List.map_nil,
      List.cons_append, List.nil_append, increasing]
    refine ⟨?_, limit, ?_⟩
    · cases up <;> simp [offset] <;> omega
    · simpa [lastStep] using tail
  | cons y ys ih =>
    rw [Increasing] at inc
    rw [List.getLast?_cons_cons] at start
    have head := inc.1
    have sy := anchored inc.2.2 start y (by simp)
    have smaller : offset up b y < offset up b x := by
      cases up <;> simp [offset, jump] at head sy ⊢ <;> omega
    have next : offset up b y + lastStep up b y ys < offset up b x := by
      cases ys with
      | nil =>
        simp at start
        subst y
        cases up <;> simp [lastStep, offset, jump] at head ⊢ <;> omega
      | cons z zs =>
        have sz := anchored inc.2.2 start z (by simp)
        have grow := inc.2.1 z (by simp)
        cases up <;> simp [lastStep, offset, jump] at grow head sy sz ⊢ <;> omega
    have ticks_eq : ticks up b (x :: y :: ys) ++ ts =
        ticks up b (y :: ys) ++ (offset up b x :: ts) := by
      unfold ticks
      rw [List.reverse_cons, List.map_append, List.append_assoc]
      rfl
    rw [ticks_eq]
    apply ih inc.2.2 start (by omega)
    rw [increasing]
    exact ⟨next, limit, tail⟩

/-- The last base is the pivot. The first, farthest base gives the precise
maximum offset. Both orientations meet the packet geometry's strict test. -/
theorem scaled {up : Bool} {x b : Nat} {xs : List Nat}
    (inc : Increasing up (x :: xs)) (start : (x :: xs).getLast? = some b) :
    AllPacket.increasing (offset up b x) 0 0 (ticks up b (x::xs)) ∧
    (∀ t ∈ ticks up b (x::xs), t % 3 = (if up then 1 else 2)) ∧
    (∀ y ∈ x::xs, if up then b ≤ y else y ≤ b) ∧
    (ticks up b (x::xs)).length = (x::xs).length := by
  refine ⟨?_, ?_, anchored inc start, by simp [ticks]⟩
  · simpa only [List.append_nil] using
      execute (ts := []) inc start (Int.le_refl _) (by rw [increasing]; trivial)
  · intro t ht
    obtain ⟨y, _, rfl⟩ := List.mem_map.mp ht
    cases up <;> simp [offset] <;> omega

/-- Width of the half-open interval controls the height budget. -/
theorem bound {up : Bool} {x b l w : Nat} (hx : l ≤ x ∧ x < l+w)
    (hb : l ≤ b ∧ b < l+w) :
    0 < offset up b x ∧ offset up b x ≤ 6*((w:Int)-1) + 2 := by
  cases up <;> simp [offset, jump] <;> omega

#print axioms scaled
#print axioms bound
end Crease.Credits.Fan
