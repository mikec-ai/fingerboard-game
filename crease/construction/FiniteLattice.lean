import Finite

/-!
# Residue classes under whole-side reflections

The world hinges of the preparation may be anywhere in c + pℤ,
in arbitrary order and with either side moving. At a non-lattice
point we track both the original residue and the direction of the
material. This identifies the new signs, not just their support.
-/

namespace Crease.Lattice
open Reset

def Grid (c p i : Int) := ∃ z : Int, i = c + p*z

def Class (c p j i : Int) := ∃ z : Int, i = c+j + 2*(p*z)

def Rising (f : Frame) (i : Int) :=
  f.pos (i-1) = f.pos i - 1 ∧ f.pos (i+1) = f.pos i + 1

def Falling (f : Frame) (i : Int) :=
  f.pos (i-1) = f.pos i + 1 ∧ f.pos (i+1) = f.pos i - 1

def Track (c p : Int) (f : Frame) (i : Int) :=
  (Grid c p i ∧ Grid c p (f.pos i)) ∨
  (Rising f i ∧ ∃ z : Int, i = f.pos i + 2*(p*z)) ∨
  (Falling f i ∧ ∃ z : Int, i = 2*c-f.pos i + 2*(p*z))

variable {c p i j : Int} {f : Frame} {t : Turn}

private theorem track_flat (c p i : Int) : Track c p flat i :=
  Or.inr (.inl ⟨⟨rfl,rfl⟩, 0, by simp [flat]⟩)

theorem original_grid (tr : Track c p f i) (here : Grid c p (f.pos i)) : Grid c p i := by
  obtain ⟨h, eh⟩ := here
  rcases tr with ⟨orig, _⟩ | ⟨_, z, eq⟩ | ⟨_, z, eq⟩
  · exact orig
  · exact ⟨h+z+z, by simp only [Int.mul_add]; omega⟩
  · exact ⟨z+z-h, by simp only [Int.mul_sub, Int.mul_add]; omega⟩

private theorem bend_grid (atH : Grid c p t.h) (here : Grid c p i) :
    Grid c p (bend t i) := by
  obtain ⟨h, eh⟩ := atH
  obtain ⟨z, ez⟩ := here
  by_cases same : bend t i = i
  · exact ⟨z, same.trans ez⟩
  · have folded : bend t i = 2*t.h-i := by
      unfold bend at *; split <;> split <;> simp_all
    exact ⟨h+h-z, by simp only [Int.mul_sub, Int.mul_add]; omega⟩

-- A unit panel with its midpoint on one side of the hinge obeys the
-- same affine rule at both endpoints, even when one endpoint is fixed.
private theorem local_motion (ne : f.pos i ≠ t.h) :
    ((turn f t).pos i = f.pos i ∧
      bend t (f.pos i - 1) = f.pos i - 1 ∧ bend t (f.pos i + 1) = f.pos i + 1) ∨
    ((turn f t).pos i = 2*t.h-f.pos i ∧
      bend t (f.pos i - 1) = 2*t.h-f.pos i + 1 ∧
      bend t (f.pos i + 1) = 2*t.h-f.pos i - 1) := by
  cases h : t.moveLeft <;> simp only [turn, bend, h, Bool.false_eq_true, ↓reduceIte] <;>
    split <;> split <;> split <;> omega

theorem keep_track (tr : Track c p f i) (atH : Grid c p t.h) :
    Track c p (turn f t) i := by
  by_cases here : Grid c p (f.pos i)
  · exact .inl ⟨original_grid tr here, bend_grid atH here⟩
  have ne : f.pos i ≠ t.h := fun eq => here (eq.symm ▸ atH)
  obtain ⟨h, eh⟩ := atH
  rcases tr with ⟨_, fp⟩ | ⟨⟨l,r⟩, z, eq⟩ | ⟨⟨l,r⟩, z, eq⟩
  · contradiction
  · rcases local_motion ne with ⟨e, el, er⟩ | ⟨e, el, er⟩
    · right; left
      exact ⟨⟨by rw [e]; exact (congrArg (bend t) l).trans el,
               by rw [e]; exact (congrArg (bend t) r).trans er⟩, z, by omega⟩
    · right; right
      exact ⟨⟨by rw [e]; exact (congrArg (bend t) l).trans el,
               by rw [e]; exact (congrArg (bend t) r).trans er⟩,
               z+h, by rw [Int.mul_add]; omega⟩
  · rcases local_motion ne with ⟨e, el, er⟩ | ⟨e, el, er⟩
    · right; right
      exact ⟨⟨by rw [e]; exact (congrArg (bend t) l).trans er,
               by rw [e]; exact (congrArg (bend t) r).trans el⟩, z, by omega⟩
    · right; left
      exact ⟨⟨by rw [e]; exact (congrArg (bend t) l).trans er,
               by rw [e]; exact (congrArg (bend t) r).trans el⟩,
               z-h, by rw [Int.mul_sub]; omega⟩

def Coarse (c p : Int) (ts : List Turn) := ∀ t ∈ ts, Grid c p t.h

theorem prepare {ts : List Turn} (g : Coarse c p ts) (x : Int) :
    Track c p (phase ts) x ∧ ((phase ts).ink x ≠ none → Grid c p x) := by
  suffices ∀ f, Track c p f x → (f.ink x ≠ none → Grid c p x) →
      Track c p (ts.foldl turn f) x ∧ ((ts.foldl turn f).ink x ≠ none → Grid c p x)
    from this flat (track_flat c p x) (by intro ne; exact (ne rfl).elim)
  induction ts with
  | nil => exact fun _ h a => ⟨h,a⟩
  | cons t ts ih =>
    intro f h a
    have gh := g t (by simp)
    apply ih (fun s el => g s (List.mem_cons_of_mem _ el)) _ (keep_track h gh)
    intro touched
    by_cases hit : crosses f t x
    · exact original_grid h ((of_decide_eq_true hit).1.symm ▸ gh)
    · apply a
      simpa only [turn, if_neg hit] using touched

private theorem not_grid (lo : 0 < j) (hi : j < p) : ¬Grid c p (c+j) := by
  rintro ⟨z, ez⟩
  by_cases positive : 0 < z
  · have := Int.mul_le_mul_of_nonneg_left (c:=p) (show 1 ≤ z by omega) (by omega)
    rw [Int.mul_one] at this
    omega
  · have := Int.mul_le_mul_of_nonneg_left (c:=p) (show z ≤ 0 by omega) (by omega)
    rw [Int.mul_zero] at this
    omega

theorem purity {ts : List Turn} (g : Coarse c p ts) (lo : 0 < j) (hi : j < p)
    (atH : t.h = c+j) (hit : crosses (phase ts) t i) :
    (Class c p j i ∧ (turn (phase ts) t).ink i = some t.sense) ∨
    (Class c p (-j) i ∧ (turn (phase ts) t).ink i = some (!t.sense)) := by
  have eq := (of_decide_eq_true hit).1.trans atH
  rcases (prepare g i).1 with ⟨_, fp⟩ | ⟨⟨l,r⟩, z, e⟩ | ⟨⟨l,r⟩, z, e⟩
  · exact (not_grid lo hi (eq ▸ fp)).elim
  · left
    refine ⟨⟨z, by omega⟩, ?_⟩
    have rise : (phase ts).pos (i-1) < (phase ts).pos (i+1) := by omega
    simp [turn, hit, rise]
  · right
    refine ⟨⟨z, by omega⟩, ?_⟩
    have fall : ¬(phase ts).pos (i-1) < (phase ts).pos (i+1) := by omega
    simp [turn, hit, fall]

#print axioms keep_track
#print axioms prepare
#print axioms purity

end Crease.Lattice
