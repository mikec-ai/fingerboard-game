import Carried20
import Roll

/-!
A hinge without a straight crossing cannot split the strip. It leaves
the whole frame fixed or reflects it as one unit. Carry such changes of
coordinates forward to the next useful turn and discard them at a reset.
This shows the productive-turn convention costs no generality, even when
old tips are permitted on a later hinge.
-/
namespace Crease.Entropy
open Crease.Reset Crease.Credits.Lower

namespace Idle

variable {f g : Frame} {t : Turn}

/-- Adjacent unit edges stay on the same side of an unused hinge.
    The shared endpoint may lie on the hinge if the path doubles back. -/
private theorem side (unit : UnitEdges f) (miss : ¬ ∃ x, crosses f t x) :
    (∀ x, f.pos x ≤ t.h) ∨ (∀ x, t.h ≤ f.pos x) := by
  let left := fun x => f.pos x < t.h ∨ f.pos (x+1) < t.h
  have step (x : Int) : left x ↔ left (x+1) := by
    have a := unit x
    have c := unit (x+1)
    have hit := fun h => miss ⟨x+1,h⟩
    simp only [crosses, decide_eq_true_eq, show x+1-1=x by omega] at hit
    unfold left
    by_cases eq : f.pos (x+1) = t.h
    · have same : f.pos x = f.pos (x+1+1) :=
        Classical.byContradiction (fun ne => hit ⟨eq,ne⟩)
      rw [same]
      exact or_comm
    by_cases low : f.pos (x+1) < t.h
    · simp [low]
    have front : ¬f.pos x < t.h := by omega
    have back : ¬f.pos (x+1+1) < t.h := by omega
    simp [front,back,low]
  have iterate (x : Int) (m : Nat) : left x ↔ left (x+m) := by
    induction m with
    | zero => simp
    | succ m ih =>
      rw [Int.natCast_succ, ← Int.add_assoc]
      exact ih.trans (step _)
  have fixed (x : Int) : left 0 ↔ left x := by
    by_cases hx : x < 0
    · have h := iterate x (-x).toNat
      rw [show x+↑(-x).toNat=0 by omega] at h
      exact h.symm
    · simpa [Int.toNat_of_nonneg (show 0 ≤ x by omega)] using iterate 0 x.toNat
  by_cases l : left 0
  · left
    intro x
    have h := (fixed x).mp l
    have := unit x
    unfold left at h
    omega
  · right
    intro x
    exact Int.le_of_not_gt (fun h => l ((fixed x).mpr (.inl h)))

private def coord (r : Bool) (b x : Int) := if r then b-x else b+x

/-- Reflecting world coordinates toggles both the chosen side and the
    sense bit. The sign recorded on material is unchanged. -/
private def adjust (r : Bool) (b : Int) (t : Turn) : Turn :=
  ⟨coord r b t.h, if r then !t.moveLeft else t.moveLeft, if r then !t.sense else t.sense⟩

private def aligned (f g : Frame) : Prop :=
  g.ink = f.ink ∧ ∃ (r : Bool) (b : Int), ∀ x, g.pos x = coord r b (f.pos x)

private theorem skip (unit : UnitEdges f) (h : aligned f g)
    (miss : ¬ ∃ x, crosses f t x) : aligned (turn f t) g := by
  obtain ⟨ink,r,b,pos⟩ := h
  have trivialTurn : (∀ x, bend t (f.pos x) = f.pos x) ∨
      (∀ x, bend t (f.pos x) = 2*t.h - f.pos x) := by
    rcases side unit miss with lo | hi
    · cases m : t.moveLeft
      · left; intro x; have := lo x; simp [bend,m]; intro; omega
      · right; intro x; have := lo x; simp [bend,m]; intro; omega
    · cases m : t.moveLeft
      · right; intro x; have := hi x; simp [bend,m]; intro; omega
      · left; intro x; have := hi x; simp [bend,m]; intro; omega
  constructor
  · funext x
    have nh : ¬crosses f t x := fun h => miss ⟨x,h⟩
    simp [turn,nh,ink]
  rcases trivialTurn with same | flip
  · exact ⟨r,b,fun x => by simp only [turn,same,pos]⟩
  refine ⟨!r,coord r b (2*t.h),?_⟩
  intro x
  cases r <;> simp only [pos,turn,flip,coord] <;> simp <;> omega

private theorem bend_adjust (r : Bool) (b : Int) (t : Turn) (v : Int) :
    bend (adjust r b t) (coord r b v) = coord r b (bend t v) := by
  cases r <;> cases h : t.moveLeft <;> simp [bend,adjust,coord,h] <;>
    split <;> omega

private theorem keep (h : aligned f g) (hit : ∃ x, crosses f t x) :
    ∃ s, (∃ x, crosses g s x) ∧ aligned (turn f t) (turn g s) := by
  obtain ⟨ink,r,b,pos⟩ := h
  have cross (x : Int) : crosses g (adjust r b t) x ↔ crosses f t x := by
    cases r <;> simp [crosses,pos,adjust,coord] <;> omega
  obtain ⟨x,hx⟩ := hit
  refine ⟨adjust r b t,⟨x,(cross x).mpr hx⟩,?_,r,b,?_⟩
  · funext i
    simp only [turn,cross,ink]
    split
    · rename_i hi
      have ne : f.pos (i-1) ≠ f.pos (i+1) := (of_decide_eq_true hi).2
      have sense : decide (g.pos (i-1) < g.pos (i+1)) =
          (if r then !decide (f.pos (i-1) < f.pos (i+1)) else
            decide (f.pos (i-1) < f.pos (i+1))) := by
        apply Bool.eq_iff_iff.mpr
        cases r <;> simp [pos,coord] <;> omega
      rw [sense]
      cases r <;> cases h : t.sense <;> simp [adjust,h]
    · rfl
  · intro i
    simp only [turn,pos,bend_adjust]

private theorem shorten (ts : List Turn) :
    ∃ us, Productive us ∧ us.length ≤ ts.length ∧ aligned (phase ts) (phase us) := by
  rw [← List.reverse_reverse ts]
  generalize ts.reverse = rs
  induction rs with
  | nil => exact ⟨[],by simp [Productive],Nat.le_refl _,rfl,false,0,by simp [coord]⟩
  | cons t rs ih =>
    rw [List.reverse_cons,Roll.phase_snoc]
    obtain ⟨us,live,len,h⟩ := ih
    by_cases hit : ∃ x, crosses (phase rs.reverse) t x
    · obtain ⟨s,good,sim⟩ := keep h hit
      refine ⟨us++[s],Roll.productive_snoc live good,?_,?_⟩
      · simp only [List.length_append,List.length_cons,List.length_nil]; omega
      · rwa [Roll.phase_snoc]
    exact ⟨us,live,by simp only [List.length_append,List.length_cons,List.length_nil]; omega,skip (unit_edges _) h hit⟩

end Idle

/-- Every complete-reset program has a productive substitute. All signs are
    preserved for any input memory, even on a partially written strip. -/
theorem productive_program (p : Program) :
    ∃ q : Program, (∀ ts ∈ q, Productive ts) ∧ cost q ≤ cost p ∧
      (∀ u, play q u = play p u) ∧ (∀ n, Legal n q ↔ Legal n p) := by
  induction p with
  | nil => exact ⟨[],by simp,Nat.le_refl _,fun _ => rfl,fun _ => Iff.rfl⟩
  | cons ts p ih =>
    obtain ⟨q,live,fee,done,ok⟩ := ih
    obtain ⟨us,good,len,ink,_⟩ := Idle.shorten ts
    refine ⟨us::q,List.forall_mem_cons.mpr ⟨good,live⟩,?_,?_,?_⟩
    · exact Nat.add_le_add len fee
    · intro u; rw [play,play,ink,done]
    · intro n
      unfold Legal at *
      rw [List.forall_mem_cons, List.forall_mem_cons, ok]
      simp only [Allowed,ink]

theorem printed_iff_legal {n k : Nat} {w : List Bool} :
    Printed n k w ↔ ∃ p : Program, Legal n p ∧ cost p ≤ k ∧
      (sites n).map (play p blank) = w.map some := by
  constructor
  · rintro ⟨p,ok,_,fee,writes⟩
    exact ⟨p,ok,fee,writes⟩
  · rintro ⟨p,ok,fee,writes⟩
    obtain ⟨q,live,le,same,good⟩ := productive_program p
    exact ⟨q,(good n).mpr ok,live,Nat.le_trans le fee,by rw [same,writes]⟩

/-- The minimum also holds over all legal programs, without any requirement
    that every paid turn writes ink. -/
theorem turns_le_iff_legal {n k : Nat} (w : Word n) :
    turns n w ≤ k ↔ ∃ p : Program, Legal n p ∧ cost p ≤ k ∧
      (sites n).map (play p blank) = (List.ofFn w).map some :=
  (turns_le_iff w).trans printed_iff_legal

/-- The second turn reflects the entire frame. Deleting it without adjusting
    the final turn loses the mark. Retaining the old sense reverses the sign. -/
theorem reflection_control :
    let first : Turn := ⟨2,true,true⟩
    (phase [first,⟨2,false,true⟩,⟨1,true,true⟩]).ink 3 = some false ∧
    (phase [first,⟨3,false,false⟩]).ink 3 = some false ∧
    (phase [first,⟨1,true,true⟩]).ink 3 = none ∧
    (phase [first,⟨3,false,true⟩]).ink 3 = some true := by decide

#print axioms productive_program
#print axioms printed_iff_legal
#print axioms turns_le_iff_legal
#print axioms reflection_control
end Crease.Entropy
