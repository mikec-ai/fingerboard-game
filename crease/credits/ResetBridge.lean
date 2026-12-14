import Script
import PeaksLane

/-!
Compile a guarded packet to actual Reset turns. Both setup and tail
use one sign. On either parallel lane every crossing must be a forward
tail crossing. In particular no previous ink is lost on a missed label.
-/
namespace Crease.Credits
open Crease.Reset Peaks

namespace Packet
variable {up b : Bool} {ps ts : List Int} {f : AllPacket.Map}
  {lo hi h z : Int} {g : Frame} {P : Guard}

def emit (up b : Bool) (as : List Int) : List Turn := as.map fun a => ⟨a,up,b⟩

private def move (up : Bool) (f : AllPacket.Map) (h : Int) :=
  if up then left f h else AllPacket.turn f h

private theorem same_move (g : Frame) :
    (turn g ⟨h,up,b⟩).pos = move up g.pos h := by
  funext x
  cases up <;> simp [move,left,AllPacket.turn,turn,bend] <;> split <;> omega

private theorem run_cons :
    runSide up f (h::ps) = runSide up (move up f h) ps := by
  cases up <;> rfl

private theorem legal_cons :
    legalSide up P f (h::ps) ↔ AllPacket.strict f h ∧
      (∀ x, f x = h → P f h x) ∧ legalSide up P (move up f h) ps := by
  cases up <;> rfl

private def guard (lo hi : Int) : Guard := fun f h x =>
  lo ≤ x ∧ x ≤ hi ∧ (x%3=2 → AllPacket.cross f x h 1)

private theorem tail_guard (tail : legalSide up (assigned lo hi 2) f ts) :
    legalSide up (guard lo hi) f ts := by
  induction ts generalizing f with
  | nil => cases up <;> trivial
  | cons h ts ih =>
    obtain ⟨s,g,t⟩ := legal_cons.mp tail
    refine legal_cons.mpr ⟨s,?_,ih t⟩
    intro x hx
    obtain ⟨l,r,c⟩ := g x hx
    refine ⟨l,r,?_⟩
    intro x2
    rcases c with ⟨a,_⟩|⟨_,a⟩
    · exact a
    · omega

private theorem join (prep : legalSide up (deferred lo hi) f ps)
    (tail : legalSide up (assigned lo hi 2) (runSide up f ps) ts) :
    legalSide up (guard lo hi) f (ps++ts) ∧
    ∀ z, z%3=2 → (hits up f (ps++ts) z ↔ hits up (runSide up f ps) ts z) := by
  induction ps generalizing f with
  | nil =>
    have e : runSide up f [] = f := by cases up <;> rfl
    rw [e] at tail ⊢
    exact ⟨tail_guard tail,fun _ _ => Iff.rfl⟩
  | cons h ps ih =>
    obtain ⟨s,g,t⟩ := legal_cons.mp prep
    rw [run_cons] at tail ⊢
    obtain ⟨ok,e⟩ := ih t tail
    rw [List.cons_append]
    refine ⟨legal_cons.mpr ⟨s,?_,ok⟩,?_⟩
    · intro x hx
      obtain ⟨l,r,c⟩ := g x hx
      exact ⟨l,r,by intro; omega⟩
    · intro x x2
      have ne : ¬ forward f h x := by
        intro q
        have := (g x q.1).2.2
        omega
      rw [hits,or_iff_right ne]
      exact e x x2

private theorem clear (b : Bool) (ok : legalSide up (guard lo hi) g.pos ts) :
    ∀ pre t rest, emit up b ts = pre ++ t::rest →
      AllPacket.strict (pre.foldl turn g).pos t.h := by
  induction ts generalizing g with
  | nil =>
    intro pre t rest eq
    cases pre <;> simp [emit] at eq
  | cons h ts ih =>
    obtain ⟨s,_,tail⟩ := legal_cons.mp ok
    intro pre t rest eq
    cases pre with
    | nil =>
      have e : (⟨h,up,b⟩ : Turn) = t := (List.cons.inj eq).1
      subst t
      exact s
    | cons t' pre =>
      obtain ⟨e,restEq⟩ := List.cons.inj eq
      subst t'
      apply ih (g:=turn g ⟨h,up,b⟩) _ pre t rest restEq
      rw [same_move]
      exact tail

private theorem exterior (b : Bool) (ok : legalSide up (guard lo hi) g.pos ts)
    (out : z < lo ∨ hi < z) : ((emit up b ts).foldl turn g).ink z = g.ink z := by
  induction ts generalizing g with
  | nil => rfl
  | cons h ts ih =>
    obtain ⟨_,a,tail⟩ := legal_cons.mp ok
    have ne : g.pos z ≠ h := by
      intro q
      have := a z q
      unfold guard at *
      omega
    have next : legalSide up (guard lo hi) (turn g ⟨h,up,b⟩).pos ts := by
      rw [same_move]
      exact tail
    rw [show emit up b (h::ts) = ⟨h,up,b⟩::emit up b ts by rfl,List.foldl_cons,ih next]
    simp [turn,crosses,ne]

private theorem mark (b : Bool) (p : forward g.pos h z) :
    (turn g ⟨h,up,b⟩).ink z = some b := by
  have le := p.2 (-1) (by decide) (by decide)
  have ri := p.2 1 (by decide) (by decide)
  have lt : g.pos (z-1) < g.pos (z+1) := by
    rw [Int.sub_eq_add_neg]
    omega
  cases b <;> simp [turn,crosses,lt,Int.ne_of_lt lt,p.1]

private theorem ink (b : Bool) (ok : legalSide up (guard lo hi) g.pos ts) (z2 : z%3=2) :
    (hits up g.pos ts z → ((emit up b ts).foldl turn g).ink z = some b) ∧
    (¬ hits up g.pos ts z → ((emit up b ts).foldl turn g).ink z = g.ink z) := by
  induction ts generalizing g with
  | nil => simp [emit,hits]
  | cons h ts ih =>
    obtain ⟨_,a,tail⟩ := legal_cons.mp ok
    have next : legalSide up (guard lo hi) (turn g ⟨h,up,b⟩).pos ts := by
      rw [same_move]
      exact tail
    obtain ⟨onHit,onMiss⟩ := ih next
    rw [show emit up b (h::ts) = ⟨h,up,b⟩::emit up b ts by rfl,List.foldl_cons,hits]
    change (forward g.pos h z ∨ hits up (move up g.pos h) ts z → _) ∧
      (¬ (forward g.pos h z ∨ hits up (move up g.pos h) ts z) → _)
    rw [← same_move (b:=b)]
    constructor
    · intro hit
      by_cases rest : hits up (turn g ⟨h,up,b⟩).pos ts z
      · exact onHit rest
      · exact (onMiss rest).trans (mark b (hit.resolve_right rest))
    · intro miss
      have ne : g.pos z ≠ h := fun e => miss (.inl ⟨e,(a z e).2.2 z2⟩)
      rw [onMiss (fun r => miss (.inr r))]
      simp [turn,crosses,ne]

end Packet

/-- One guarded packet, one physical phase. The final ink is specified
for any incoming memory and either sign, including previously correct ink. -/
theorem paint_phase {n : Nat} {a : Int} {ys : List Nat} (b : Bool)
    {up : Bool} {ps ts : List Int} {lo hi : Int}
    (lower : 1 ≤ lo) (upper : hi ≤ (n:Int))
    (prep : legalSide up (deferred lo hi) id ps)
    (tail : legalSide up (assigned lo hi 2) (runSide up id ps) ts)
    (labels : ∀ z, hits up (runSide up id ps) ts z ↔ ∃ y ∈ ys, z = a+6*y)
    (fc : a%3=2) :
    ∃ p : Program, Certified n p ∧ cost p = (ps++ts).length ∧ Paints p a ys b := by
  let moves := Packet.emit up b (ps++ts)
  obtain ⟨ok,e⟩ := Packet.join prep tail
  have allow : Allowed n moves := by
    intro z written
    by_cases inside : 1 ≤ z ∧ z ≤ (n:Int)
    · exact inside
    · exact absurd (Packet.exterior (g:=flat) (z:=z) b ok (by omega)) written
  have safe : ContactFree moves := Packet.clear (g:=flat) b ok
  refine ⟨[moves],⟨?_,?_⟩,?_,?_⟩
  · intro t ht
    rw [List.mem_singleton.mp ht]
    exact allow
  · intro t ht
    rw [List.mem_singleton.mp ht]
    exact safe
  · simp [moves, Packet.emit, cost]
  · have writes (z : Int) (hit : ∃ i ∈ ys, z = a+6*i) :
        (phase moves).ink z = some b := by
      have res : z%3=2 := by obtain ⟨_,_,_⟩ := hit; omega
      exact (Packet.ink (g:=flat) b ok res).1 ((e z res).mpr ((labels z).mpr hit))
    intro u z z2
    have eq := (e z z2).trans (labels z)
    change (((∃ i ∈ ys, z = a+6*i) → ((phase moves).ink z).or (u z) = some b) ∧
      (¬ (∃ i ∈ ys, z = a+6*i) → ((phase moves).ink z).or (u z) = u z))
    constructor
    · intro hit
      rw [writes z hit]
      rfl
    · intro miss
      have p : (phase moves).ink z = none :=
        (Packet.ink (g:=flat) b ok z2).2 (fun h => miss (eq.mp h))
      rw [p]
      rfl

/-- The eighteen labels of the worked example lifted to actual Reset ink.
A previous assignment can be overwritten, retained or absent at each site. -/
theorem worked_program (b : Bool) :
    ∃ p : Program, Certified 12288 p ∧ cost p = 7 ∧
      Paints p 2 [508,796,828,836,868,1156,509,797,829,837,869,1157,511,799,831,839,871,1159] b := by
  obtain ⟨prep,tail,rows⟩ := worked
  refine paint_phase (up:=true) (lo:=3030) (hi:=6956)
    (ps:=[4993,5113,6073,6937]) (ts:=[6938,6944,6956])
    b (by decide) (by decide) prep tail ?_ (by decide)
  intro z
  obtain ⟨first,second,third⟩ := rows z
  change hits true (applyLeft id [4993,5113,6073,6937]) [6938,6944,6956] z ↔ _
  simp only [hits,if_true,first,second,third]
  simp [or_assoc]

#print axioms paint_phase
#print axioms worked_program
end Crease.Credits
