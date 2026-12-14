import Script

/-!
A subproblem on each third site runs as one program on the entire strip.
Three consecutive unit edges whose endpoints are distance three apart must
be parallel. This recovers both neighboring signs from the grid positions
alone. An axis still has a crossing, and no folded tip can reach it.
-/
namespace Crease.Credits
open Crease.Reset
namespace Lift

def move (a : Int) (t : Turn) : Turn := { t with h := 3*t.h+a }
def plan (a : Int) (p : Program) : Program := p.map (List.map (move a))

variable {a : Int} {ts : List Turn} {m n : Nat} {p : Program}

private theorem parallel {f g : Frame} (ef : UnitEdges f) (eg : UnitEdges g)
    (scaled : ∀ z, g.pos (3*z+a) = 3*f.pos z+a) (x : Int) :
    g.pos (3*x+a-1) = 2*f.pos x + a + f.pos (x-1) ∧
    g.pos (3*x+a+1) = 2*f.pos x + a + f.pos (x+1) := by
  constructor
  · have l := ef (x-1)
    rw [show x-1+1=x by omega] at l
    have u := eg (3*(x-1)+a)
    have v := eg (3*(x-1)+a+1)
    have w := eg (3*x+a-1)
    rw [show 3*(x-1)+a+1+1=3*x+a-1 by omega] at v
    rw [show 3*x+a-1+1=3*x+a by omega,scaled] at w
    rw [scaled] at u
    omega
  · have r := ef x
    have u := eg (3*x+a)
    have v := eg (3*x+a+1)
    have w := eg (3*x+a+1+1)
    rw [show 3*x+a+1+1+1=3*(x+1)+a by omega,scaled] at w
    rw [scaled] at u
    omega

structure Same (a : Int) (ts : List Turn) : Prop where
  scaled : ∀ z, (phase (ts.map (move a))).pos (3*z+a) = 3*(phase ts).pos z+a
  source : ∀ x y, (phase (ts.map (move a))).pos x = 3*y+a → ∃ z, x = 3*z+a
  signs : ∀ z, (phase (ts.map (move a))).ink (3*z+a) = (phase ts).ink z
  support : ∀ x, (phase (ts.map (move a))).ink x ≠ none → ∃ z, x = 3*z+a

private theorem Same.next (h : Same a ts) (t : Turn) : Same a (ts++[t]) := by
  have base : phase (ts++[t]) = turn (phase ts) t := by simp [phase,List.foldl_append]
  have big : phase ((ts++[t]).map (move a)) =
      turn (phase (ts.map (move a))) (move a t) := by simp [phase,List.foldl_append]
  constructor
  · intro z
    rw [base,big]
    simp only [turn, h.scaled, move, bend]
    split <;> split <;> split <;> omega
  · intro x y eq
    rw [big] at eq
    simp only [turn, bend, move] at eq
    split at eq <;> split at eq <;>
      first | exact h.source x y eq | exact h.source x (2*t.h-y) (by omega)
  · intro z
    have ⟨l,r⟩ := parallel (unit_edges ts) (unit_edges _) h.scaled z
    rw [base,big]
    simp only [turn, crosses, move, h.scaled, l, r, h.signs]
    simp only [show 3*(phase ts).pos z+a = 3*t.h+a ↔ (phase ts).pos z=t.h by omega,
      Int.add_lt_add_iff_left, ne_eq, Int.add_right_inj]
  · intro x ink
    rw [big] at ink
    by_cases hit : crosses (phase (ts.map (move a))) (move a t) x
    · exact h.source x t.h (of_decide_eq_true hit).1
    · exact h.support x (by simpa [turn,hit] using ink)

theorem same (a : Int) (ts : List Turn) : Same a ts := by
  suffices ∀ pre, Same a pre → Same a (pre++ts) from
    this [] ⟨fun _ => rfl, fun _ y h => ⟨y,h⟩, fun _ => rfl, fun _ h => (h rfl).elim⟩
  induction ts with
  | nil => simp
  | cons t ts ih =>
    intro pre h
    simpa using ih (pre++[t]) (h.next t)


theorem strict (a : Int) (free : ContactFree ts) : ContactFree (ts.map (move a)) := by
  intro pre t rest eq
  obtain ⟨xs,ys,step,rfl,tail⟩ := List.map_eq_append_iff.mp eq
  obtain ⟨u,us,rfl,rfl,_⟩ := List.map_eq_cons_iff.mp tail
  obtain ⟨⟨x,hit⟩,guard⟩ := free xs u us step
  have h := same a xs
  constructor
  · exact ⟨3*x+a,by rw [h.scaled,hit]; rfl⟩
  · intro y hy
    obtain ⟨z,rfl⟩ := h.source y u.h hy
    rw [h.scaled] at hy
    change 3*(phase xs).pos z+a=3*u.h+a at hy
    have hz := guard z (by omega)
    have ⟨l,r⟩ := parallel (unit_edges xs) (unit_edges _) h.scaled z
    rw [l,r]
    omega

theorem certify (ok : Certified m p) (left : 1 ≤ 3+a) (right : 3*(m:Int)+a ≤ (n:Int)) :
    Certified n (plan a p) := by
  constructor
  · intro vs hv x ink
    obtain ⟨ts,mem,rfl⟩ := List.mem_map.mp hv
    obtain ⟨z,rfl⟩ := (same a ts).support x ink
    rw [(same a ts).signs] at ink
    have := ok.1 ts mem z ink
    omega
  · intro vs hv
    obtain ⟨ts,mem,rfl⟩ := List.mem_map.mp hv
    exact strict a (ok.2 ts mem)

theorem price (a : Int) (p : Program) : cost (plan a p) = cost p := by
  unfold plan
  induction p with
  | nil => rfl
  | cons ts ps ih => simp [cost, ih]

theorem write (a : Int) (p : Program) (u : Memory) (z : Int) :
    play (plan a p) u (3*z+a) = play p (fun i => u (3*i+a)) z := by
  unfold plan
  induction p generalizing u with
  | nil => rfl
  | cons ts ps ih =>
    rw [List.map_cons,play,play,ih]
    simp only [overlay,(same a ts).signs]
    rfl

theorem preserve (ok : Legal m p) (u : Memory) (x : Int)
    (off : ¬ ∃ z : Int, 1 ≤ z ∧ z ≤ (m:Int) ∧ x = 3*z+a) :
    play (plan a p) u x = u x := by
  unfold plan
  induction p generalizing u with
  | nil => rfl
  | cons ts ps ih =>
    have miss : (phase (ts.map (move a))).ink x = none := by
      apply Classical.byContradiction
      intro ink
      obtain ⟨z,rfl⟩ := (same a ts).support x ink
      rw [(same a ts).signs] at ink
      obtain ⟨lo,hi⟩ := ok ts (by simp) z ink
      exact off ⟨z,lo,hi,rfl⟩
    rw [List.map_cons,play,ih (fun vs h => ok vs (List.mem_cons_of_mem _ h))]
    simp [overlay,miss]

end Lift

theorem lift {m n : Nat} {p : Program} {target : Int → Bool} {a : Int}
    (ok : Certified m p) (done : Complete m p (fun z => target (3*z+a)))
    (left : 1 ≤ 3+a) (right : 3*(m:Int)+a ≤ (n:Int)) :
    ∃ q, Certified n q ∧ cost q = cost p ∧
      (∀ (u : Memory) (z : Int), 1 ≤ z → z ≤ (m:Int) →
        play q u (3*z+a) = some (target (3*z+a))) ∧
      (∀ (u : Memory) (x : Int), (¬ ∃ z : Int, 1 ≤ z ∧ z ≤ (m:Int) ∧ x = 3*z+a) →
        play q u x = u x) := by
  refine ⟨Lift.plan a p, Lift.certify ok left right, Lift.price a p, ?_, Lift.preserve ok.1⟩
  intro u z lo hi
  rw [Lift.write]
  exact done _ z lo hi

#print axioms Lift.same
#print axioms Lift.strict
#print axioms Lift.write
#print axioms Lift.preserve
#print axioms lift

end Crease.Credits
