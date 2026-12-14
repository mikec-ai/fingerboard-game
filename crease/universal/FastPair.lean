import FastPeriodic

/-!
# A local mirror in an arbitrary phase

The interval is in material coordinates. Its endpoints may already be
folded tips. A world hinge through the open interval of a straight piece
forces opposite fresh ink at *every* subsequently marked reflected pair
in that interval, even with bends on the rest of the strip.
-/
namespace Crease.Universal.Window
open Reset Transfer

variable {a b x y z : Int} {f : Frame} {t : Turn}

/-- A straight piece with no new ink in the open interior. -/
def Straight (a b : Int) (f : Frame) :=
  (∃ d : Int, (∀ i, a ≤ i → i ≤ b → f.pos i = d+i) ∨
              (∀ i, a ≤ i → i ≤ b → f.pos i = d-i)) ∧
  ∀ i, a < i → i < b → f.ink i = none

theorem Straight.sub (s : Straight a b f) (l : a ≤ x) (r : y ≤ b) :
    Straight x y f := by
  obtain ⟨⟨d,p⟩,q⟩ := s
  refine ⟨⟨d,?_⟩,fun i u v => q i (by omega) (by omega)⟩
  rcases p with p|p
  · exact Or.inl fun i u v => p i (by omega) (by omega)
  · exact Or.inr fun i u v => p i (by omega) (by omega)

/-- A turn missing the interior either carries the entire piece or
leaves it fixed. Folding exactly at an endpoint is allowed. -/
theorem Straight.skip (s : Straight a b f) (t : Turn)
    (miss : ∀ i, a < i → i < b → f.pos i ≠ t.h) : Straight a b (turn f t) := by
  obtain ⟨⟨d,p⟩,q⟩ := s
  refine ⟨?_,fun i l r => by simp [turn,crosses,miss i l r,q i l r]⟩
  rcases p with p | p
  · have e : t.h ≤ d+a ∨ d+b ≤ t.h := by
      by_cases left : t.h ≤ d+a
      · exact .inl left
      by_cases right : d+b ≤ t.h
      · exact .inr right
      have h := p (t.h-d) (by omega) (by omega)
      exact (miss (t.h-d) (by omega) (by omega) (by omega)).elim
    cases m : t.moveLeft <;> rcases e with e|e
    · refine ⟨2*t.h-d,.inr ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; split <;> omega
    · refine ⟨d,.inl ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; omega
    · refine ⟨d,.inl ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; omega
    · refine ⟨2*t.h-d,.inr ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; split <;> omega
  · have e : t.h ≤ d-b ∨ d-a ≤ t.h := by
      by_cases left : t.h ≤ d-b
      · exact .inl left
      by_cases right : d-a ≤ t.h
      · exact .inr right
      have h := p (d-t.h) (by omega) (by omega)
      exact (miss (d-t.h) (by omega) (by omega) (by omega)).elim
    cases m : t.moveLeft <;> rcases e with e|e
    · refine ⟨2*t.h-d,.inl ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; split <;> omega
    · refine ⟨d,.inr ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; omega
    · refine ⟨d,.inr ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; omega
    · refine ⟨2*t.h-d,.inl ?_⟩
      intro i l r; simp [turn,bend,m,p i l r]; split <;> omega

structure SplitAt (a b x : Int) (f : Frame) (t : Turn) : Prop where
  line : Straight a b f
  l : a < x
  r : x < b
  hit : f.pos x = t.h

theorem SplitAt.unique (s : SplitAt a b x f t) (i : Int)
    (l : a < i) (r : i < b) (ne : i ≠ x) : f.pos i ≠ t.h := by
  obtain ⟨⟨d,p⟩,_⟩ := s.line
  have h := s.hit
  rcases p with p|p <;> have := p x (Int.le_of_lt s.l) (Int.le_of_lt s.r) <;>
    have := p i (by omega) (by omega) <;> omega

theorem SplitAt.children (s : SplitAt a b x f t) :
    Straight a x (turn f t) ∧ Straight x b (turn f t) := by
  have u := s.l
  have v := s.r
  exact ⟨(s.line.sub (Int.le_refl a) (Int.le_of_lt v)).skip t
           fun i l r => s.unique i l (by omega) (by omega),
         (s.line.sub (Int.le_of_lt u) (Int.le_refl b)).skip t
           fun i l r => s.unique i (by omega) r (by omega)⟩

theorem SplitAt.coincide (s : SplitAt a b x f t) (i j : Int)
    (li : a ≤ i) (ri : i ≤ b) (lj : a ≤ j) (rj : j ≤ b) (e : i+j=2*x) :
    (turn f t).pos i = (turn f t).pos j := by
  have pair : f.pos i + f.pos j = 2*t.h := by
    obtain ⟨⟨d,p⟩,_⟩ := s.line
    have h := s.hit
    rcases p with p|p <;> have := p x (Int.le_of_lt s.l) (Int.le_of_lt s.r) <;>
      have := p i li ri <;> have := p j lj rj <;> omega
  cases m : t.moveLeft <;> simp [turn,bend,m] <;> split <;> split <;> omega

theorem SplitAt.written (s : SplitAt a b x f t) (rest : List Turn) :
    (rest.foldl turn (turn f t)).ink x ≠ none := by
  have u := s.l
  have v := s.r
  have cross : crosses f t x := by
    simp [crosses,s.hit]
    obtain ⟨⟨d,p⟩,_⟩ := s.line
    rcases p with p|p <;> have := p (x-1) (by omega) (by omega) <;>
      have := p (x+1) (by omega) (by omega) <;> omega
  rw [tangent_stays (s.coincide (x-1) (x+1) (by omega) (by omega)
    (by omega) (by omega) (by omega))]
  simp [turn,cross]

private structure Mirrors (y z : Int) (f : Frame) : Prop where
  mid : f.pos z = f.pos y
  left : f.pos (z-1) = f.pos (y+1)
  right : f.pos (z+1) = f.pos (y-1)
  flip : f.ink z = (f.ink y).map (!·)

private theorem Mirrors.step (s : Mirrors y z f) (t : Turn) : Mirrors y z (turn f t) := by
  refine ⟨congrArg (bend t) s.mid, congrArg (bend t) s.left, congrArg (bend t) s.right, ?_⟩
  simp only [turn,crosses,s.left,s.right,s.mid,s.flip,decide_eq_true_eq]
  by_cases eq : f.pos (y-1) = f.pos (y+1)
  · simp [eq]
  by_cases hinge : f.pos y = t.h
  · have flip : decide (f.pos (y+1) < f.pos (y-1)) =
          !decide (f.pos (y-1) < f.pos (y+1)) := by
      by_cases d : f.pos (y+1) < f.pos (y-1)
      · simp [d, show ¬ f.pos (y-1) < f.pos (y+1) by omega]
      · simp [d, show f.pos (y-1) < f.pos (y+1) by omega]
    simp [hinge, eq, Ne.symm eq, flip]
    cases t.sense <;> cases decide (f.pos (y-1) < f.pos (y+1)) <;> rfl
  · simp [hinge]

theorem SplitAt.mirror (s : SplitAt a b x f t) (rest : List Turn)
    (ly : a < y) (ry : y < b) (lz : a < z) (rz : z < b)
    (ne : y ≠ x) (e : y+z=2*x) :
    (rest.foldl turn (turn f t)).ink z = ((rest.foldl turn (turn f t)).ink y).map (!·) := by
  have mir : Mirrors y z (turn f t) := by
    refine ⟨s.coincide _ _ (by omega) (by omega) (by omega) (by omega) (by omega),
            s.coincide _ _ (by omega) (by omega) (by omega) (by omega) (by omega),
            s.coincide _ _ (by omega) (by omega) (by omega) (by omega) (by omega),?_⟩
    simp [turn,crosses,s.unique y ly ry ne,s.unique z lz rz (by omega),
          s.line.2 y ly ry,s.line.2 z lz rz]
  suffices ∀ g, Mirrors y z g → Mirrors y z (rest.foldl turn g) from (this _ mir).flip
  induction rest with
  | nil => exact fun _ h => h
  | cons v _ ih => exact fun _ h => ih _ (h.step v)

#print axioms Straight.skip
#print axioms SplitAt.children
#print axioms SplitAt.written
#print axioms SplitAt.mirror

end Crease.Universal.Window
