import Ordinal

/-!
# Executable reference for signed directional limits

Enumerate candidate lengths explicitly. Unlike optimized word-parallel
tests, this implementation is intended for small differential checks.
-/
namespace Crease.Ordinal
open Crease.Mixed

def inside (g : Nat → Nat) (s : Nat → Bool) (h k : Nat) : Bool :=
  (List.range k).all fun d => decide (d = 0) ||
    (decide (g (h-d) = g (h+d-1)) && decide (s (h-d) ≠ s (h+d)))

def passes (g : Nat → Nat) (s : Nat → Bool) (n h k : Nat) (left : Bool) : Bool :=
  decide (0 < k ∧ k ≤ h ∧ h+k ≤ n) && inside g s h k &&
    decide (if left then g (h-k) ≤ g (h+k-1) else g (h+k-1) ≤ g (h-k))

def extent (g : Nat → Nat) (s : Nat → Bool) (n h : Nat) (left : Bool) : Nat :=
  ((List.range (n+1)).filter fun k => passes g s n h k left).max?.getD 0

variable {p : Strip} {g : Nat → Nat} {s : Nat → Bool} {n h k j : Nat} {left : Bool}

private theorem inside_iff : inside g s h k = true ↔
    ∀ d, d < k → 0 < d → g (h-d) = g (h+d-1) ∧ s (h-d) ≠ s (h+d) := by
  simp only [inside, List.all_eq_true, List.mem_range, Bool.or_eq_true,
    decide_eq_true_eq, Bool.and_eq_true]
  constructor
  · intro all d dk pos
    exact (all d dk).resolve_left (by omega)
  · intro all d dk
    by_cases zero : d = 0
    · exact Or.inl zero
    · exact Or.inr (all d dk (by omega))

private theorem equal_iff (kh : k ≤ h) :
    inside (gap p) (p.s ∘ p.P) h k = true ↔ EqualGaps p (h-k) h := by
  rw [inside_iff]
  constructor
  · intro pairs i j ai ih sum
    have eq := pairs (h-i) (by omega) (by omega)
    rw [show h-(h-i) = i by omega, show h+(h-i) = j by omega] at eq
    exact eq
  · intro pairs d dk pos
    exact pairs (h-d) (h+d) (by omega) (by omega) (by omega)

private theorem pass_iff : passes g s n h k left = true ↔
    (0 < k ∧ k ≤ h ∧ h+k ≤ n) ∧ inside g s h k = true ∧
    (if left then g (h-k) ≤ g (h+k-1) else g (h+k-1) ≤ g (h-k)) := by
  simp only [passes, Bool.and_eq_true, decide_eq_true_eq, and_assoc]

private theorem smaller (pass : passes g s n h k left = true) (pos : 0 < j) (jk : j ≤ k) :
    passes g s n h j left = true := by
  by_cases eq : j = k
  · exact eq.symm ▸ pass
  obtain ⟨⟨_, _, _⟩, pairs, _⟩ := pass_iff.mp pass
  have all := inside_iff.mp pairs
  refine pass_iff.mpr ⟨by omega, inside_iff.mpr ?_, ?_⟩
  · intro d dj
    exact all d (by omega)
  · rw [(all j (by omega) pos).1]
    split <;> exact Nat.le_refl _

theorem extent_iff (pos : 0 < k) :
    k ≤ extent g s n h left ↔ passes g s n h k left = true := by
  let ks := (List.range (n+1)).filter fun j => passes g s n h j left
  have mem (j) : j ∈ ks ↔ passes g s n h j left = true := by
    simp only [ks, List.mem_filter, List.mem_range]
    refine ⟨And.right, fun e => ⟨?_, e⟩⟩
    have := (pass_iff.mp e).1.2.2
    omega
  change k ≤ ks.max?.getD 0 ↔ _
  cases e : ks.max? with
  | none =>
    rw [← mem k, List.max?_eq_none_iff.mp e]
    simp [Nat.ne_of_gt pos]
  | some m =>
    obtain ⟨hit, last⟩ := List.max?_eq_some_iff'.mp e
    exact ⟨fun km => smaller ((mem m).mp hit) pos km, fun pass => last k ((mem k).mpr pass)⟩

-- A positive k is permitted by the table exactly when the physical
-- k-against-k panel span admits the specified direction of opening.
theorem directed_iff (pos : 0 < k) :
    k ≤ extent (gap p) (p.s ∘ p.P) p.n h left ↔
      k ≤ h ∧ h+k ≤ p.n ∧ Valid p.m p.s (p.P (h-k)) (p.P (h+k)) (p.P h) ∧
      (if left then 2*p.P h ≤ p.P (h-k) + p.P (h+k)
       else p.P (h-k) + p.P (h+k) ≤ 2*p.P h) := by
  rw [extent_iff pos, pass_iff]
  by_cases bounds : k ≤ h ∧ h+k ≤ p.n
  · rw [equal_iff bounds.1]
    cases left
    · simp only [Bool.false_eq_true, ↓reduceIte, right_gaps bounds.2, show 2*h-(h+k) = h-k by omega]
      simp [pos, bounds.1, bounds.2, show h-k+(h+k) ≤ 2*h by omega]
    · simp only [↓reduceIte, left_gaps bounds.2, show 2*h-(h-k) = h+k by omega]
      simp [pos, bounds.1, bounds.2, show h-k < h by omega, show 2*h ≤ h-k+(h+k) by omega]
  · constructor
    · rintro ⟨⟨_, kh, hn⟩, _⟩
      exact False.elim (bounds ⟨kh, hn⟩)
    · rintro ⟨kh, hn, _⟩
      exact False.elim (bounds ⟨kh, hn⟩)

-- Reuse a table built once for the entire strip on any subinterval.
-- A length bound alone is insufficient without the room inequality.
theorem left_limit {x y : Nat} (yn : y ≤ p.n) :
    Valid p.m p.s (p.P x) (p.P y) (p.P h) ∧ 2*p.P h ≤ p.P x + p.P y ↔
    x < h ∧ 2*h ≤ x+y ∧ h-x ≤ extent (gap p) (p.s ∘ p.P) p.n h true := by
  rw [left_gaps yn]
  by_cases fits : x < h ∧ 2*h ≤ x+y
  · rw [extent_iff (by omega), pass_iff, equal_iff (by omega),
        show h-(h-x) = x by omega, show h+(h-x) = 2*h-x by omega]
    simp [show 0 < h-x by omega, show h-x ≤ h by omega, show 2*h-x ≤ p.n by omega]
  · exact ⟨fun t => False.elim (fits ⟨t.1,t.2.1⟩), fun t => False.elim (fits ⟨t.1,t.2.1⟩)⟩

theorem right_limit {x y : Nat} (yn : y ≤ p.n) :
    Valid p.m p.s (p.P x) (p.P y) (p.P h) ∧ p.P x + p.P y ≤ 2*p.P h ↔
    h < y ∧ x+y ≤ 2*h ∧ y-h ≤ extent (gap p) (p.s ∘ p.P) p.n h false := by
  rw [right_gaps yn]
  by_cases fits : h < y ∧ x+y ≤ 2*h
  · rw [extent_iff (by omega), pass_iff, equal_iff (by omega),
        show h-(y-h) = 2*h-y by omega, show h+(y-h) = y by omega]
    simp [show 0 < y-h by omega, show y-h ≤ h by omega, yn]
  · exact ⟨fun t => False.elim (fits ⟨t.1,t.2.1⟩), fun t => False.elim (fits ⟨t.1,t.2.1⟩)⟩

#print axioms extent_iff
#print axioms directed_iff
#print axioms left_limit
#print axioms right_limit
end Crease.Ordinal
