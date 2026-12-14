import AffineLift
import FiniteGain

/-!
# Composition over a cover by arithmetic progressions

A local plan may write any word on its own interval. Only the final
values must agree with the common target. The progressions can overlap
and their strides need not divide one another.
-/
namespace Crease.Transfer
open Reset Lattice

/-- The first local site is 1, so the first global site is offset+step. -/
structure Progression where
  offset : Int
  step : Int
  size : Nat
  plan : Program

def Progression.index (s : Progression) := embed s.offset s.step
def Progression.realize (s : Progression) := liftPlan s.offset s.step s.plan
def Progression.contains (s : Progression) (i : Int) : Prop :=
  ∃ j : Int, 1 ≤ j ∧ j ≤ (s.size:Int) ∧ i = s.index j

structure Ready (N : Nat) (goal : Int → Bool) (s : Progression) : Prop where
  positive : 0 < s.step
  first : 1 ≤ s.index 1
  last : s.index s.size ≤ (N:Int)
  legal : Legal s.size s.plan
  clear : ContactFree s.plan
  done : ∀ j : Int, 1 ≤ j → j ≤ (s.size:Int) →
    play s.plan blank j = some (goal (s.index j))

def combine (ss : List Progression) := ss.flatMap Progression.realize

def Covered (ss : List Progression) (i : Int) := ∃ s ∈ ss, s.contains i

variable {n N : Nat} {plan : Program} {s : Progression} {goal : Int → Bool}

theorem outside_unchanged (ok : Legal n plan) (u : Memory) (i : Int)
    (outside : i < 1 ∨ (n:Int) < i) : play plan u i = u i := by
  induction plan generalizing u with
  | nil => rfl
  | cons ts plan ih =>
    have tail : Legal n plan := fun r h => ok r (List.mem_cons_of_mem _ h)
    have miss : (phase ts).ink i = none := by
      apply Classical.byContradiction
      intro hit
      have := ok ts (by simp) i hit
      omega
    rw [play, ih tail]
    simp [overlay, miss]

theorem Ready.effect (r : Ready N goal s) (u : Memory) (i : Int) :
    (s.contains i → play s.realize u i = some (goal i)) ∧
    (¬s.contains i → play s.realize u i = u i) := by
  have eq := lift_play s.offset r.positive s.plan u
  constructor
  · rintro ⟨j,l,h,rfl⟩
    unfold Progression.realize Progression.index
    rw [eq.1, last_write, r.done j l h]
    rfl
  · intro absent
    by_cases g : Grid s.offset s.step i
    · obtain ⟨j,rfl⟩ := g
      have out : j < 1 ∨ (s.size:Int) < j := by
        by_cases b : 1 ≤ j ∧ j ≤ (s.size:Int)
        · exact (absent ⟨j,b.1,b.2,rfl⟩).elim
        omega
      exact (eq.1 j).trans (outside_unchanged r.legal _ j out)
    · exact eq.2 i g

theorem combine_effect {ss : List Progression} (ready : ∀ s ∈ ss, Ready N goal s)
    (u : Memory) (i : Int) :
    (Covered ss i → play (combine ss) u i = some (goal i)) ∧
    (¬Covered ss i → play (combine ss) u i = u i) := by
  have append (xs ys : Program) (v : Memory) : play (xs++ys) v = play ys (play xs v) := by
    induction xs generalizing v with
    | nil => rfl
    | cons t xs ih => simp [play, ih]
  induction ss generalizing u with
  | nil => simp [Covered, combine, play]
  | cons s ss ih =>
    have eq : Covered (s::ss) i ↔ s.contains i ∨ Covered ss i := by
      simp [Covered, or_and_right, exists_or]
    have pack : combine (s::ss) = s.realize ++ combine ss := by simp [combine]
    have tail := ih (fun x m => ready x (List.mem_cons_of_mem _ m)) (play s.realize u)
    have first := (ready s (by simp)).effect u i
    rw [eq, pack, append]
    constructor
    · intro hits
      by_cases later : Covered ss i
      · exact tail.1 later
      · exact (tail.2 later).trans (first.1 (hits.resolve_right later))
    · intro absent
      exact (tail.2 (fun h => absent (.inr h))).trans (first.2 (fun h => absent (.inl h)))

theorem combine_cost (ss : List Progression) :
    cost (combine ss) = (ss.map (fun s => cost s.plan)).sum := by
  have append (xs ys : Program) : cost (xs++ys) = cost xs + cost ys := by
    induction xs with
    | nil => simp [cost]
    | cons t xs ih => simp [cost, ih, Nat.add_assoc]
  induction ss with
  | nil => rfl
  | cons s ss ih =>
    simp only [combine, List.flatMap_cons, List.map_cons, List.sum_cons] at *
    rw [append, ih]
    simp [Progression.realize, lift_cost]

theorem combine_safe {ss : List Progression} (ready : ∀ s ∈ ss, Ready N goal s) :
    Legal N (combine ss) ∧ ContactFree (combine ss) := by
  constructor
  · intro ts mem
    obtain ⟨s,h,m⟩ := List.mem_flatMap.mp mem
    have r := ready s h
    exact lift_legal r.positive r.first r.last r.legal ts m
  · intro ts mem
    obtain ⟨s,h,m⟩ := List.mem_flatMap.mp mem
    have r := ready s h
    exact (lift_contact s.offset r.positive s.plan).mpr r.clear ts m

/-- The covering theorem only needs coverage, not uniqueness. -/
theorem assemble {ss : List Progression} (ready : ∀ s ∈ ss, Ready N goal s)
    (cover : ∀ i : Int, 1 ≤ i → i ≤ (N:Int) → Covered ss i) :
    Legal N (combine ss) ∧ ContactFree (combine ss) ∧
    cost (combine ss) = (ss.map (fun s => cost s.plan)).sum ∧
    ∀ u i, 1 ≤ i → i ≤ (N:Int) → play (combine ss) u i = some (goal i) := by
  obtain ⟨ok,clear⟩ := combine_safe ready
  exact ⟨ok,clear,combine_cost ss,
         fun u i l h => (combine_effect ready u i).1 (cover i l h)⟩

#print axioms Ready.effect
#print axioms combine_effect
#print axioms combine_safe
#print axioms combine_cost
#print axioms assemble

end Crease.Transfer
