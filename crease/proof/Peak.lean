import Schedule
import Coarsening

/-!
# A common schedule minimizes peak load

Record each hinge and moving side, including either choice at an exact
midpoint. A discarded mark joins its stationary mirror, reversing sign.
Following those links identifies the eventual hinge and sign parity. Work
over all labelings of each history before imposing any given pins.
-/

namespace Crease.Mixed
open Crease.Block

abbrev Mark (m : Nat → Bool) (l r : Nat) :=
  { i : Nat // l < i ∧ i < r ∧ m i = true }

-- The Boolean is true when the left side moves.
abbrev Moves := List (Nat × Bool)

inductive History (m s : Nat → Bool) : Nat → Nat → Moves → Prop where
  | done (empty : ¬ Has m l r) : History m s l r []
  | turn (valid : Valid m s l r h)
      (legal : if left then 2*h ≤ l+r else l+r ≤ 2*h)
      (tail : History m s (if left then h else l) (if left then r else h) steps) :
      History m s l r ((h, left) :: steps)

variable {m s : Nat → Bool} {l r h i : Nat} {moves : Moves} {chosen : List Nat}

theorem history_iff : Route m s l r ↔ ∃ moves, History m s l r moves := by
  constructor
  · intro route
    induction route with
    | done empty => exact ⟨[], .done empty⟩
    | left v dir _ ih =>
      obtain ⟨steps, run⟩ := ih
      exact ⟨(_, true) :: steps, .turn v dir run⟩
    | right v dir _ ih =>
      obtain ⟨steps, run⟩ := ih
      exact ⟨(_, false) :: steps, .turn v dir run⟩
  · rintro ⟨steps, run⟩
    induction run with
    | done empty => exact .done empty
    | @turn l r h left _ valid legal _ ih =>
      cases left
      · exact .right valid legal ih
      · exact .left valid legal ih

-- Restore the common script's convention of moving left on a tie.
def orient (l r : Nat) : List Nat → Moves
  | [] => []
  | h :: steps =>
    (h, decide (2*h ≤ l+r)) :: orient (lower l r h) (upper l r h) steps

private theorem oriented (run : Follows m s l r chosen) :
    History m s l r (orient l r chosen) := by
  induction run with
  | done empty => exact .done empty
  | @turn l r h tail valid _ ih =>
    rw [orient]
    apply History.turn valid
    · simp only [decide_eq_true_eq]
      split <;> omega
    · simpa only [lower, upper, decide_eq_true_eq] using ih

-- The empty case is immaterial because completed histories have no marks left.
private def follow : Moves → Partition Nat
  | [] => fun i => (i, false)
  | (h, left) :: steps => fun i =>
    if i = h then (h, false)
    else if (if left then i < h else h < i) then
      let parent := follow steps (2*h-i)
      (parent.1, !parent.2)
    else follow steps i

def groups (m : Nat → Bool) (l r : Nat) (moves : Moves) : Partition (Mark m l r) :=
  fun i => follow moves i.val

private theorem stationary {left : Bool}
    (kept : if left then h < i else i < h) :
    follow ((h, left) :: moves) i = follow moves i := by
  cases left <;> simp at kept
  · simp [follow, Nat.ne_of_lt kept, Nat.not_lt.mpr (Nat.le_of_lt kept)]
  · simp [follow, Nat.ne_of_gt kept, Nat.not_lt.mpr (Nat.le_of_lt kept)]

private theorem mirroredSigns (u : Nat → Bool) (left : Bool) (x y : Nat)
    (xh : x < h) (sum : x+y = 2*h) :
    observe (follow ((h,left) :: moves)) u x ≠ observe (follow ((h,left) :: moves)) u y := by
  have hy : h < y := by omega
  cases left <;> simp [observe, follow, xh, hy, Nat.ne_of_lt xh, Nat.ne_of_gt hy,
    Nat.not_lt.mpr (Nat.le_of_lt xh), Nat.not_lt.mpr (Nat.le_of_lt hy),
    show 2*h-x = y by omega, show 2*h-y = x by omega]

-- Any independent hinge bits give another labeling of this history.
private theorem realize (run : History m s l r moves) (u : Nat → Bool)
    (t : Nat → Bool) (assigned : ∀ i, l < i → i < r → t i = observe (follow moves) u i) :
    History m t l r moves := by
  induction run with
  | done empty => exact .done empty
  | @turn l r h left tail valid legal _ ih =>
    refine .turn ⟨valid.1, ?_⟩ legal (ih ?_)
    · intro x y lx xh yr sum _
      rw [assigned x lx (by omega), assigned y (by omega) yr]
      exact mirroredSigns u left x y xh sum
    · intro i lo hi
      have lh := valid.1.1
      have hr := valid.1.2.1
      have kept : if left then h < i else i < h := by
        cases left <;> simp_all
      have li : l < i := by split at lo <;> omega
      have ir : i < r := by split at hi <;> omega
      rw [assigned i li ir]
      unfold observe
      rw [stationary kept]

-- Conversely each original mark's sign is determined by its hinge
-- and the parity of reflections along its path there.
private theorem recover (run : History m s l r moves) :
    ∀ i, l < i → i < r → m i = true → observe (follow moves) s i = s i := by
  induction run with
  | done empty => exact fun i li ir mark => False.elim (empty ⟨i,li,ir,mark⟩)
  | @turn l r h left tail valid legal _ ih =>
    have keep (j : Nat) (lj : l < j) (jr : j < r) (mj : m j = true)
        (kept : if left then h < j else j < h) :
        observe (follow ((h,left) :: tail)) s j = s j := by
      unfold observe
      rw [stationary kept]
      apply ih _ _ _ mj <;> cases left <;> simp_all
    intro i li ir mark
    by_cases center : i = h
    · simp [observe, follow, center]
    by_cases stays : if left then h < i else i < h
    · exact keep i li ir mark stays
    let j := 2*h-i
    have sum : i+j = 2*h := by cases left <;> simp at legal stays <;> omega
    have lj : l < j := by cases left <;> simp at legal stays <;> omega
    have jr : j < r := by cases left <;> simp at legal stays <;> omega
    have opposite : s i ≠ s j ∧ m j = true ∧
        observe (follow ((h,left) :: tail)) s i ≠ observe (follow ((h,left) :: tail)) s j := by
      cases left <;> simp at stays
      · have jh : j < h := by omega
        have mj := (valid.1.2.2.2 j i lj jh ir (by omega)).trans mark
        exact ⟨Ne.symm (valid.2 j i lj jh ir (by omega) mj), mj,
          Ne.symm (mirroredSigns s false j i jh (by omega))⟩
      · have ih' : i < h := by omega
        have mj := (valid.1.2.2.2 i j li ih' jr sum).symm.trans mark
        exact ⟨valid.2 i j li ih' jr sum mark, mj, mirroredSigns s true i j ih' sum⟩
    obtain ⟨actual, mj, reconstructed⟩ := opposite
    have retained : if left then h < j else j < h := by
      cases left <;> simp at stays ⊢ <;> omega
    rw [keep j lj jr mj retained] at reconstructed
    exact (Bool.eq_not_of_ne reconstructed).trans (Bool.eq_not_of_ne actual).symm

theorem script_included (run : History m s l r moves) (built : script m l r = some chosen) :
    Included (groups m l r moves) (groups m l r (orient l r chosen)) := by
  obtain ⟨other, eq, all⟩ := universal ⟨s, history_iff.mpr ⟨_, run⟩⟩
  rw [built] at eq
  cases eq
  intro u
  let t := observe (follow moves) u
  have route : Route m t l r := history_iff.mpr ⟨_, realize run u t (fun _ _ _ => rfl)⟩
  refine ⟨t, ?_⟩
  rintro ⟨i, li, ir, mi⟩
  exact (recover (oriented ((all t).mp route)) i li ir mi).symm

-- Impose pins only for feasibility. The comparison includes any
-- history admitting a complete labeling, even one that violates pins.
theorem minimum_peak (feasible : Feasible m p l r) :
    ∃ chosen, script m l r = some chosen ∧
      (∃ s, Agrees m p s l r ∧ History m s l r (orient l r chosen)) ∧
      ∀ t moves, History m t l r moves →
      ∀ (weight : Mark m l r → Nat) (marks : List (Mark m l r)),
        peak (groups m l r (orient l r chosen)) weight marks ≤ peak (groups m l r moves) weight marks := by
  obtain ⟨s, pins, route⟩ := feasible
  obtain ⟨best, built, all⟩ := universal ⟨s, route⟩
  exact ⟨best, built, ⟨s, pins, oriented ((all s).mp route)⟩,
    fun _ _ run => peak_le (script_included run built)⟩

-- Pick a representative of each of the k heaviest canonical groups.
-- The same picks still hit at most k groups in any competing history.
-- The bound holds for every selection without having to sort the groups.
theorem covered_le (run : History m s l r moves) (built : script m l r = some chosen)
    (weight : Mark m l r → Nat) (picks marks : List (Mark m l r)) :
    covered (groups m l r (orient l r chosen)) weight picks marks ≤
      covered (groups m l r moves) weight picks marks :=
  Block.covered_le (script_included run built) weight picks marks

#print axioms script_included
#print axioms minimum_peak
#print axioms covered_le
end Crease.Mixed
