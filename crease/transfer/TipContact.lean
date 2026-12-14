import FiniteSweep

/-!
# Exactly when a dyadic sweep meets an old tip

A tip belongs to the current phase only. Full resets remove all tips.
This file treats the infinite integer strip. It imposes no restrictions on
the sense of each sweep turn. Exterior legality and sign coverage are
separate statements from the no-contact property.
-/
namespace Crease.Transfer
open Reset Lattice

def Clear : Frame → List Turn → Prop
  | _, [] => True
  | f, t::ts => (∀ i, f.ink i ≠ none → f.pos i ≠ t.h) ∧ Clear (turn f t) ts

variable {f : Frame} {b d u x p : Int} {t : Turn} {ts : List Turn}

private theorem through_append (f : Frame) (xs ys : List Turn) :
    Clear f (xs ++ ys) ↔ Clear f xs ∧ Clear (xs.foldl turn f) ys := by
  induction xs generalizing f with
  | nil => simp [Clear]
  | cons x xs ih => simp only [List.cons_append, List.foldl_cons, Clear, ih, and_assoc]

/-- The current phase mark predicate detects every geometric tangency. -/
theorem tip_iff (xs : List Turn) (i : Int) :
    (phase xs).ink i ≠ none ↔ (phase xs).pos (i-1) = (phase xs).pos (i+1) := by
  let seen (f : Frame) := f.ink i ≠ none ↔ f.pos (i-1) = f.pos (i+1)
  suffices ∀ ys, seen (phase ys) → seen (phase (ys ++ xs)) by
    simpa using this [] (by simp [seen, phase, flat]; omega)
  induction xs with
  | nil => simp
  | cons t xs ih =>
    intro ys h
    rw [show ys ++ t::xs = (ys ++ [t]) ++ xs by simp]
    apply ih
    have l := unit_edges ys (i-1)
    rw [show i-1+1=i by omega] at l
    have r := unit_edges ys i
    have eq : phase (ys ++ [t]) = turn (phase ys) t := by simp [phase, List.foldl_append]
    rw [eq]
    unfold seen at *
    by_cases hit : crosses (phase ys) t i
    · have tr := transverse hit
      cases s : t.moveLeft <;> simp [turn, hit, bend, s] <;> split <;> split <;> omega
    · have off := hit
      simp [crosses] at off
      cases s : t.moveLeft <;> simp only [turn, if_neg hit, h, bend, s,
        Bool.false_eq_true, ↓reduceIte] <;> split <;> split <;> omega

/-- Strictness is tested on successive gaps, starting at gap zero.
The side and interval checks are supplied by Sweep. -/
def Increasing (b d : Int) : List Turn → Prop
  | [] => True
  | t::ts => d < t.h-b ∧ Increasing t.h (t.h-b) ts

/-- The right ray stays flat. Every tip is either at the outer boundary
or in the last reflected interval. Both ends of the interval carry tips. -/
structure Front (f : Frame) (b d u : Int) : Prop where
  ray : ∀ i, b ≤ i → f.pos i = i
  region : ∀ i, f.ink i ≠ none → f.pos i = u ∨ (b ≤ f.pos i ∧ f.pos i ≤ b+d)
  low : ∃ i, f.ink i ≠ none ∧ f.pos i = b
  high : ∃ i, f.ink i ≠ none ∧ f.pos i = b+d

private theorem marked_after {i : Int} (old : f.ink i ≠ none) (t : Turn) :
    (turn f t).ink i ≠ none := by
  simp [turn]
  split <;> simp [old]

private theorem Front.next (front : Front f b d u) (side : t.moveLeft = true)
    (lo : b < t.h) (hi : t.h < u) (gap : d ≤ t.h-b) :
    Front (turn f t) t.h (t.h-b) u := by
  have straight : ∀ i, t.h ≤ i → (turn f t).pos i = i := by
    intro i ge
    simp [turn, bend, side, front.ray i (by omega), Int.not_lt.mpr ge]
  constructor
  · exact straight
  · intro i marked
    by_cases hit : crosses f t i
    · have eq := (of_decide_eq_true hit).1
      right
      simp [turn, bend, eq, side]; omega
    · have old : f.ink i ≠ none := by simpa [turn, hit] using marked
      have range := front.region i old
      simp only [turn, bend, side, ↓reduceIte]; split <;> omega
  · have hit : crosses f t t.h := by
      simp [crosses, front.ray t.h (by omega), front.ray (t.h-1) (by omega),
            front.ray (t.h+1) (by omega)]; omega
    exact ⟨t.h, by simp [turn, hit], straight _ (by omega)⟩
  · obtain ⟨i, old, eq⟩ := front.low
    exact ⟨i, marked_after old t, by simp [turn, bend, eq, side, lo]; omega⟩

/-- In the nondecreasing-gap template, a tie and an old-tip contact
are the same obstruction, even with arbitrary world senses. -/
theorem sweep_clear_iff (front : Front f b d u) (good : Sweep b d u ts) :
    Clear f ts ↔ Increasing b d ts := by
  induction ts generalizing f b d with
  | nil => simp [Clear, Increasing]
  | cons t ts ih =>
    obtain ⟨side, lo, hi, gap, tail⟩ := good
    rw [Clear, Increasing, ih (front.next side lo hi gap) tail]
    apply and_congr_left
    intro _
    constructor
    · intro safe
      obtain ⟨i,ink,eq⟩ := front.high
      have := safe i ink
      omega
    · intro strict i ink
      have := front.region i ink
      omega

private theorem first (x u : Int) : Front (turn flat (up x)) x 0 u := by
  have tip : (turn flat (up x)).ink x ≠ none := by
    simp [turn, flat, up, crosses]; omega
  have pos : (turn flat (up x)).pos x = x := by simp [turn, flat, bend, up]
  constructor
  · intro i le
    simp [turn, flat, up, bend, Int.not_lt.mpr le]
  · intro i ink
    by_cases eq : i=x
    · subst i; exact .inr ⟨by omega, by omega⟩
    · simp [turn, flat, up, crosses, eq] at ink
  · exact ⟨x,tip,pos⟩
  · exact ⟨x,tip,by omega⟩

/-- A bisection keeps the old tips at the unchanged upper boundary.
The new center is the only other position of a tip. -/
private theorem half (front : Front f b 0 u)
    (lo : b < x) (bisect : 2*x=b+u) :
    Front (turn f (up x)) x 0 u := by
  have next := front.next (t:=up x) rfl lo (by simp only [up]; omega)
    (by simp only [up]; omega)
  refine ⟨next.ray, ?_, next.low, by simpa [up] using next.low⟩
  intro i ink
  by_cases hit : crosses f (up x) i
  · have eq : f.pos i = x := (of_decide_eq_true hit).1
    simp [turn, up, eq, bend]
  · have old : f.ink i ≠ none := by simpa [turn, hit] using ink
    have := front.region i old
    simp [turn, up, bend]; split <;> omega

private theorem halves (k : Nat) (pos : 0 < p) (front : Front f x 0 (x+width p k)) :
    Clear f (halve x p k) ∧
    Front ((halve x p k).foldl turn f) (x+width p k-p) 0 (x+width p k) := by
  induction k generalizing f x with
  | zero => simpa [Clear, halve, width] using front
  | succ k ih =>
    rw [width_next] at front
    have small := width_pos p k pos
    have right : x+2*width p k = x+width p k+width p k := by omega
    have after := half (x:=x+width p k) front (by omega) (by omega)
    rw [right] at after
    have next := ih after
    rw [width_next, right, halve, Clear, List.foldl_cons]
    refine ⟨⟨?_,next.1⟩,next.2⟩
    intro i ink
    have := front.region i ink
    simp only [up]; omega

/-- A power-of-two packing is always clear, including the single cell. -/
theorem dyadic_clear (x : Int) (k : Nat) (pos : 0 < p) :
    Clear flat (pile x p 0 k) ∧
    Front (phase (pile x p 0 k)) (x+width p k-p) 0 (x+width p k) := by
  have next := halves k pos (first x (x+width p k))
  simp only [phase, pile, shift, ↓reduceIte, List.nil_append, Int.mul_zero,
    Int.add_zero, List.foldl_cons, Clear]
  exact ⟨⟨fun _ h => (h rfl).elim,next.1⟩,next.2⟩

theorem dyadic_sweep_iff {k : Nat} (pos : 0 < p)
    (good : Sweep (x+width p k-p) 0 (x+width p k) ts) :
    Clear flat (swept x p 0 k ts) ↔ Increasing (x+width p k-p) 0 ts := by
  have prep := dyadic_clear x k pos
  rw [swept, through_append, and_iff_right prep.1]
  exact sweep_clear_iff prep.2 good

/-- A single last hinge in the open cell always clears the old tips. -/
theorem one_turn {k : Nat} (side : t.moveLeft = true)
    (lo : x+width p k-p < t.h) (hi : t.h < x+width p k) :
    Clear flat (swept x p 0 k [t]) := by
  have good : Sweep (x+width p k-p) 0 (x+width p k) [t] :=
    ⟨side,lo,hi,by omega,trivial⟩
  exact (dyadic_sweep_iff (by omega) good).mpr ⟨by omega,trivial⟩

-- The first tie. A tip made at zero is carried onto hinge two.
example : ¬Clear flat [up 0, up 1, up 2] := by
  intro h
  exact h.2.2.1 0 (by decide) (by decide)

#print axioms tip_iff
#print axioms sweep_clear_iff
#print axioms dyadic_clear
#print axioms dyadic_sweep_iff
#print axioms one_turn

end Crease.Transfer
