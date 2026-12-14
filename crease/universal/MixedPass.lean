import MixedBlock
import Progressions

/-!
# Last-write calculus

A pass has a set of possible defects. Touching a site is monotone under
concatenation. Once a suffix touches every possible defect of a prefix,
only defects of the suffix need to be passed on.
-/
namespace Crease.Universal
open Reset Lattice Transfer

abbrev Goal := Int → Bool
abbrev Region := Int → Prop

def Hit (plan : Program) (i : Int) := play plan blank i ≠ none

structure Pass (n : Nat) (goal : Goal) (bad : Region) (plan : Program) : Prop where
  legal : Legal n plan
  clear : ContactFree plan
  safe : ∀ i s, play plan blank i = some s → bad i ∨ s = goal i

def clean : Region := fun _ => False

variable {n m : Nat} {goal : Goal} {bad err : Region} {p q : Program} {i : Int}

theorem joined (p q : Program) (u : Memory) (i : Int) :
    play (p++q) u i = (play q blank i).or (play p u i) := by
  induction p generalizing u with
  | nil => exact last_write q u _
  | cons ts p ih => exact ih _

theorem hit_append : Hit (p++q) i ↔ Hit p i ∨ Hit q i := by
  unfold Hit
  rw [joined]
  cases play q blank i <;> simp

theorem joined_cost (p q : Program) : cost (p++q) = cost p + cost q := by
  induction p with
  | nil => simp [cost]
  | cons ts p ih => simp [cost, ih, Nat.add_assoc]

theorem Pass.result (ok : Pass n goal clean p) (hit : Hit p i) (u : Memory) :
    play p u i = some (goal i) := by
  rw [last_write]
  cases h : play p blank i with
  | none => exact (hit h).elim
  | some s =>
    have hs := (ok.safe _ _ h).resolve_left id
    rw [hs]; rfl

theorem Pass.append (a : Pass n goal bad p) (b : Pass n goal err q)
    (covers : ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → bad i → err i ∨ Hit q i) :
    Pass n goal err (p++q) := by
  constructor
  · intro ts mem
    exact (List.mem_append.mp mem).elim (a.legal _) (b.legal _)
  · intro ts mem
    exact (List.mem_append.mp mem).elim (a.clear _) (b.clear _)
  · intro i s h
    rw [joined] at h
    cases eq : play q blank i with
    | some t => rw [eq] at h; exact b.safe _ _ (eq.trans h)
    | none =>
      rw [eq] at h
      change play p blank i = some s at h
      refine Or.imp_left (fun hb => ?_) (a.safe i s h)
      have inside : 1 ≤ i ∧ i ≤ (n:Int) := by
        by_cases H : 1 ≤ i ∧ i ≤ (n:Int)
        · exact H
        rw [outside_unchanged a.legal _ i (by omega)] at h
        contradiction
      exact (covers i inside.1 inside.2 hb).resolve_right (fun e => e eq)

theorem Pass.one {ts : List Turn} (leg : Allowed n ts) (clr : Clear flat ts)
    (safe : ∀ i s, (phase ts).ink i = some s → bad i ∨ s = goal i) :
    Pass n goal bad [ts] := by
  refine ⟨by simpa [Legal] using leg, by simpa [ContactFree] using clr, ?_⟩
  intro i s h
  apply safe
  simpa [play, overlay, blank] using h

theorem Pass.empty : Pass n goal bad [] := by
  simp [Pass.mk, Legal, ContactFree, play, blank] <;> done

variable {α : Type} {f : α → Program} {xs : List α}

theorem Pass.collect (each : ∀ x ∈ xs, Pass n goal bad (f x)) :
    Pass n goal bad (xs.flatMap f) := by
  induction xs with
  | nil => exact Pass.empty
  | cons x xs ih =>
    exact (each x (by simp)).append (ih (fun y m => each y (List.mem_cons_of_mem _ m)))
      (fun _ _ _ h => .inl h)

theorem hit_collect {x : α} (mem : x ∈ xs) (hit : Hit (f x) i) :
    Hit (xs.flatMap f) i := by
  induction xs with
  | nil => simp at mem
  | cons y xs ih =>
    rw [List.flatMap_cons,hit_append]
    rcases List.mem_cons.mp mem with rfl|m
    · exact .inl hit
    · exact .inr (ih m)

theorem collect_cost (each : ∀ x ∈ xs, cost (f x) ≤ m) :
    cost (xs.flatMap f) ≤ xs.length*m := by
  induction xs with
  | nil => simp [cost]
  | cons x xs ih =>
    have := each x (by simp)
    have := ih (fun y m => each y (List.mem_cons_of_mem _ m))
    rw [List.flatMap_cons, joined_cost, List.length_cons,Nat.add_mul,Nat.one_mul]
    omega

def single (n : Nat) (goal : Goal) (i : Int) : Program :=
  if 1 ≤ i ∧ i ≤ (n:Int) then [[mark i (goal i)]] else []

private theorem single_ink (goal : Goal) (i j : Int) :
    (phase [mark i (goal i)]).ink j = if j = i then some (goal j) else none := by
  have ne : j-1 ≠ j+1 := by omega
  have lt : j-1 < j+1 := by omega
  split
  · subst i; simp [phase,turn,flat,crosses,mark,ne,lt]
  · rename_i hi; simp [phase,turn,flat,crosses,mark,hi]

theorem single_pass (n : Nat) (goal : Goal) (bad : Region) (i : Int) :
    Pass n goal bad (single n goal i) := by
  unfold single
  split
  · rename_i bound
    apply Pass.one
    · intro j h
      rw [single_ink] at h
      split at h
      · simp_all
      · contradiction
    · simp [Clear,flat]
    · intro j s h
      rw [single_ink] at h
      split at h
      · exact .inr (Option.some.inj h).symm
      · contradiction
  · exact Pass.empty

theorem single_hit (l : 1 ≤ i) (r : i ≤ (n:Int)) : Hit (single n goal i) i := by
  rw [single,if_pos ⟨l,r⟩]
  simp [Hit,play,overlay,single_ink]

theorem single_cost (n : Nat) (goal : Goal) (i : Int) :
    cost (single n goal i) ≤ 1 := by
  unfold single
  split <;> simp [cost]

#print axioms hit_append
#print axioms Pass.append
#print axioms Pass.collect
#print axioms collect_cost
#print axioms single_pass

end Crease.Universal
