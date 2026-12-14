import Ordinal
import Index

/-!
# Gap comparisons decide coordinate plausibility (unknown signs)

Upstream `Gap.query_correct` shows the executable gap query equals the
predicate `Gap.Direct` on a *gap word*, and `Ordinal.left_gaps` relates gap
tests to `Valid` for fully signed strips. Nothing upstream connects
`Gap.Direct` to the coordinate predicate `Mixed.Plausible` that
`decision_iff` and `universal` are stated with (Study 008's notebook lists
this as the next proof task). This file supplies that link.

`p : Ordinal.Strip` is a strip whose cuts `0..n` sit at strictly increasing
coordinates `p.P i`, with a mark at every interior cut and nowhere else.
`gap p i = p.P (i+1) - p.P i` is the width of panel `i`.
-/

namespace Crease.GapBridge
open Crease.Mixed Crease.Ordinal

variable {m : Nat → Bool} {l r h x y : Nat}

/-- Plausibility is validity for the sign word "true left of the hinge,
false right of it", which satisfies every opposition test at `h`. -/
theorem plausible_iff_valid :
    Plausible m l r h ↔ Valid m (fun u => decide (u < h)) l r h := by
  constructor
  · intro geo
    refine ⟨geo, fun a b la ah br sum _ => ?_⟩
    simp [ah, show ¬ b < h by omega]
  · exact fun valid => valid.1

private def probe (p : Strip) (h : Nat) : Strip :=
  { p with s := fun u => decide (u < p.P h) }

private theorem probe_equal (p : Strip) (a : Nat) :
    EqualGaps (probe p h) a h ↔
    ∀ i j, a < i → i < h → i+j = 2*h → gap p i = gap p (j-1) := by
  constructor
  · intro eq i j ai ih sum
    exact (eq i j ai ih sum).1
  · intro eq i j ai ih sum
    refine ⟨eq i j ai ih sum, ?_⟩
    have lo : p.P i < p.P h := p.inc ih
    have hi : p.P h < p.P j := p.inc (by omega)
    simp [probe, lo, show ¬ p.P j < p.P h by omega]

/-- **Left turns.** In the interval between cuts `x` and `y`, hinge `h` is
plausible with the left side no longer than the right iff the gap word
passes the directional test `Gap.Direct` for `k = h-x` panels with `y-h`
panels of room. -/
theorem left_direct (p : Strip) (yn : y ≤ p.n) :
    Plausible p.m (p.P x) (p.P y) (p.P h) ∧ 2*p.P h ≤ p.P x + p.P y ↔
    x < h ∧ Gap.Direct (gap p) h (h-x) (y-h) true := by
  rw [plausible_iff_valid]
  have key := left_gaps (p := probe p h) (x := x) (y := y) (h := h) yn
  simp only [probe_equal] at key
  refine (show _ ↔ _ from key).trans ?_
  constructor
  · rintro ⟨xh, fits, equal, edge⟩
    refine ⟨xh, by omega, fun d small => ?_, ?_⟩
    · have := equal (h-1-d) (h+1+d) (by omega) (by omega) (by omega)
      rw [show h+1+d-1 = h+d by omega] at this
      exact this
    · simp only [Gap.outer, if_true]
      rw [show h-(h-x) = x by omega, show h+(h-x-1) = 2*h-x-1 by omega]
      exact edge
  · rintro ⟨xh, fits, equal, edge⟩
    refine ⟨xh, by omega, fun i j xi ih sum => ?_, ?_⟩
    · have := equal (h-1-i) (by omega)
      unfold Gap.Pair at this
      rw [show h-1-(h-1-i) = i by omega, show h+(h-1-i) = j-1 by omega] at this
      exact this
    · simp only [Gap.outer, if_true] at edge
      rw [show h-(h-x) = x by omega, show h+(h-x-1) = 2*h-x-1 by omega] at edge
      exact edge

/-- **Right turns.** The mirrored statement. -/
theorem right_direct (p : Strip) (yn : y ≤ p.n) :
    Plausible p.m (p.P x) (p.P y) (p.P h) ∧ p.P x + p.P y ≤ 2*p.P h ↔
    h < y ∧ Gap.Direct (gap p) h (y-h) (h-x) false := by
  rw [plausible_iff_valid]
  have key := right_gaps (p := probe p h) (x := x) (y := y) (h := h) yn
  simp only [probe_equal] at key
  refine (show _ ↔ _ from key).trans ?_
  constructor
  · rintro ⟨hy, fits, equal, edge⟩
    refine ⟨hy, by omega, fun d small => ?_, ?_⟩
    · have := equal (h-1-d) (h+1+d) (by omega) (by omega) (by omega)
      rw [show h+1+d-1 = h+d by omega] at this
      exact this
    · simp only [Gap.outer, Bool.false_eq_true, if_false]
      rw [show h+(y-h-1) = y-1 by omega, show h-(y-h) = 2*h-y by omega]
      exact edge
  · rintro ⟨hy, fits, equal, edge⟩
    refine ⟨hy, by omega, fun i j xi ih sum => ?_, ?_⟩
    · have := equal (h-1-i) (by omega)
      unfold Gap.Pair at this
      rw [show h-1-(h-1-i) = i by omega, show h+(h-1-i) = j-1 by omega] at this
      exact this
    · simp only [Gap.outer, Bool.false_eq_true, if_false] at edge
      rw [show h+(y-h-1) = y-1 by omega, show h-(y-h) = 2*h-y by omega] at edge
      exact edge

/-- The executable table lookup (`Gap.index` + `Gap.query`) decides left
plausibility in coordinates. -/
theorem query_left (p : Strip) (yn : y ≤ p.n) (xh : x < h) (hn : h < p.n) :
    Gap.query (gap p) h (h-x) (y-h) (Gap.index (gap p) p.n h) true = true ↔
    Plausible p.m (p.P x) (p.P y) (p.P h) ∧ 2*p.P h ≤ p.P x + p.P y := by
  rw [Gap.query_correct (Gap.index_exact (gap p) p.n h (by omega) hn) (by omega)
    (fun _ => by omega) (fun _ => by omega), left_direct p yn]
  exact ⟨fun d => ⟨xh, d⟩, fun d => d.2⟩

/-- The executable table lookup decides right plausibility in coordinates. -/
theorem query_right (p : Strip) (yn : y ≤ p.n) (hy : h < y) (hp : 0 < h) (xh : x ≤ h) :
    Gap.query (gap p) h (y-h) (h-x) (Gap.index (gap p) p.n h) false = true ↔
    Plausible p.m (p.P x) (p.P y) (p.P h) ∧ p.P x + p.P y ≤ 2*p.P h := by
  rw [Gap.query_correct (Gap.index_exact (gap p) p.n h hp (by omega)) (by omega)
    (fun _ => by omega) (fun _ => by omega), right_direct p yn]
  exact ⟨fun d => ⟨hy, d⟩, fun d => d.2⟩

#print axioms plausible_iff_valid
#print axioms left_direct
#print axioms right_direct
#print axioms query_left
#print axioms query_right
end Crease.GapBridge
