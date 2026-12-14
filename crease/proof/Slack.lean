import Ordinal

/-!
# Unused panel capacity

A history records physical hinges, but its sequence of *panel* counts
is what bounds the search. `Shape n ws` records the initial count n
and the count after each turn, ending at one. Neither signs nor physical
widths enter the arithmetic after the reduction from actual histories.
-/
namespace Crease.Slack
open Crease.Mixed Crease.Ordinal Crease.Light

inductive Shape : Nat → List Nat → Prop where
  | done : Shape 1 []
  | turn (shrinks : v < n) (room : n ≤ 2*v) (tail : Shape v ws) : Shape n (v::ws)

-- Keep the connection to the *given* physical moves. In particular we
-- do not replace a nonoptimal history by a shorter one before counting.
inductive Trace (p : Strip) : Nat → Nat → Moves → List Nat → Prop where
  | done : Trace p x (x+1) [] []
  | left (localTest : L (tests p) x h) (room : 2*h ≤ x+y) (tail : Trace p h y ms ws) :
      Trace p x y ((p.P h,true)::ms) ((y-h)::ws)
  | right (localTest : R (tests p) y h) (room : x+y ≤ 2*h) (tail : Trace p x h ms ws) :
      Trace p x y ((p.P h,false)::ms) ((h-x)::ws)

variable {p : Strip} {x y h n v k i j : Nat} {ms : Moves} {ws : List Nat}

theorem before (ij : p.P i < p.P j) : i < j := by
  apply Nat.lt_of_not_ge
  intro ji
  rcases Nat.eq_or_lt_of_le ji with eq | rev
  · exact Nat.lt_irrefl _ (eq ▸ ij)
  · exact Nat.not_le_of_lt ij (Nat.le_of_lt (p.inc rev))

theorem trace_iff (xy : x < y) (yn : y ≤ p.n) :
    History p.m p.s (p.P x) (p.P y) ms ↔ ∃ ws, Trace p x y ms ws := by
  constructor
  · intro run
    induction ms generalizing x y with
    | nil =>
      cases run with
      | done empty =>
        have base : y ≤ x+1 := by
          apply Nat.le_of_not_lt
          intro gap
          exact empty ⟨p.P (x+1), p.inc (by omega), p.inc gap, p.mark (by omega) (by omega)⟩
        rw [show y = x+1 by omega]
        exact ⟨[], .done⟩
    | cons move ms ih =>
      cases run with
      | @turn _ _ u left _ valid legal rest =>
        obtain ⟨h, rfl⟩ := p.indexed valid.1.2.2.1
        have xh := before valid.1.1
        have hy := before valid.1.2.1
        cases left
        · obtain ⟨turn, room⟩ := (right_iff yn).mpr ⟨valid,legal⟩
          obtain ⟨ws, path⟩ := ih xh (by omega) rest
          exact ⟨_, .right turn room path⟩
        · obtain ⟨turn, room⟩ := (left_iff yn).mpr ⟨valid,legal⟩
          obtain ⟨ws, path⟩ := ih hy yn rest
          exact ⟨_, .left turn room path⟩
  · rintro ⟨ws, path⟩
    induction path with
    | @done x =>
      refine .done ?_
      rintro ⟨u, xu, uy, mark⟩
      obtain ⟨i, rfl⟩ := p.indexed mark
      have := before xu
      have := before uy
      omega
    | left turn room _ ih =>
      obtain ⟨valid, legal⟩ := (left_iff yn).mp ⟨turn,room⟩
      exact .turn valid legal (ih (before valid.1.2.1) yn)
    | right turn room _ ih =>
      obtain ⟨valid, legal⟩ := (right_iff yn).mp ⟨turn,room⟩
      have := turn.1
      exact .turn valid legal (ih (before valid.1.1) (by omega))

theorem Trace.shape (trace : Trace p x y ms ws) :
    Shape (y-x) ws ∧ ws.length = ms.length := by
  induction trace with
  | @done x => exact ⟨by rw [show x+1-x = 1 by omega]; exact .done, rfl⟩
  | left turn room _ ih =>
    have := turn.1
    exact ⟨.turn (by omega) (by omega) ih.1, by simp [ih.2]⟩
  | right turn room _ ih =>
    have := turn.1
    exact ⟨.turn (by omega) (by omega) ih.1, by simp [ih.2]⟩

-- Each term is nonnegative by Shape.turn.room. Horner evaluation
-- weights the first term by 1, the next by 2, and term i by 2^i.
def deficits : Nat → List Nat → List Nat
  | _, [] => []
  | n, v::ws => (2*v-n)::deficits v ws

def weighted : List Nat → Nat
  | [] => 0
  | d::ds => d + 2 * weighted ds

def slack (n k : Nat) := 2^k - n

theorem Shape.identity (shape : Shape n ws) : n + weighted (deficits n ws) = 2^ws.length := by
  induction shape with
  | done => rfl
  | turn shrinks room _ ih =>
    simp only [deficits, weighted, List.length_cons, Nat.pow_succ]
    omega

theorem weighted_deficit (trace : Trace p x y ms ws) :
    y-x + weighted (deficits (y-x) ws) = 2^ms.length := by
  rw [← trace.shape.2]
  exact trace.shape.1.identity

theorem Shape.capacity (shape : Shape n ws) (budget : ws.length ≤ k) : n ≤ 2^k := by
  have := shape.identity
  have := Nat.pow_le_pow_right (n:=2) (by decide) budget
  omega

theorem capacity (xy : x < y) (yn : y ≤ p.n) (plan : Plan (tests p) x y k) :
    y-x ≤ 2^k := by
  obtain ⟨ms, run, cost⟩ := (plan_iff yn).mp plan
  obtain ⟨ws, trace⟩ := (trace_iff xy yn).mp run
  exact trace.shape.1.capacity (by rw [trace.shape.2]; exact cost)

-- For a budget (possibly larger than the number of actual turns),
-- slack decomposes into the local deficit and twice the child's slack.
theorem split_slack (room : n ≤ 2*v) (cap : v ≤ 2^k) :
    slack n (k+1) = 2*v-n + 2*slack v k := by
  unfold slack
  rw [Nat.pow_succ]
  omega

theorem floor_half (room : n ≤ 2*v) (cap : v ≤ 2^k) :
    slack v k ≤ slack n (k+1) / 2 := by
  rw [split_slack room cap]
  omega

-- The remaining count after i moves. Values beyond the last move are
-- immaterial. The theorems below quantify only over actual prefixes.
def after : Nat → List Nat → Nat → Nat
  | n, _, 0 => n
  | n, [], _ => n
  | _, v::ws, i+1 => after v ws i

theorem prefix_bound (shape : Shape n ws) (budget : ws.length ≤ k) (prefixLen : i ≤ ws.length) :
    after n ws i ≤ 2^(k-i) ∧ slack (after n ws i) (k-i) ≤ slack n k / 2^i := by
  induction i generalizing n ws k with
  | zero => simpa [after] using shape.capacity budget
  | succ i ih =>
    cases shape with
    | done => simp at prefixLen
    | @turn v n ws _ room tail =>
      cases k with
      | zero => simp at budget
      | succ k =>
        simp only [List.length_cons, Nat.succ_le_succ_iff] at budget prefixLen
        obtain ⟨cap, small⟩ := ih tail budget prefixLen
        have one := floor_half room (tail.capacity budget)
        simp only [after, Nat.succ_sub_succ_eq_sub]
        refine ⟨cap, Nat.le_trans small ?_⟩
        rw [Nat.pow_succ', ← Nat.div_div_eq_div_mul]
        exact (Nat.le_div_iff_mul_le (Nat.pow_pos (by decide))).mpr
          (Nat.le_trans (Nat.div_mul_le_self _ _) one)

theorem saturated (shape : Shape n ws) (budget : ws.length ≤ k) (prefixLen : i ≤ ws.length)
    (small : slack n k < 2^i) : after n ws i = 2^(k-i) := by
  obtain ⟨cap, bound⟩ := prefix_bound shape budget prefixLen
  rw [Nat.div_eq_of_lt small] at bound
  unfold slack at bound
  omega

-- Every remaining turn halves. This determines counts, not a choice
-- of sign. A midpoint in panel indices may have unequal physical arms.
theorem forced_suffix (shape : Shape n ws) (budget : ws.length ≤ k) (small : slack n k < 2^i)
    (later : i ≤ j) (step : j < ws.length) :
    after n ws j = 2 * after n ws (j+1) := by
  have tight : slack n k < 2^j := Nat.lt_of_lt_of_le small
    (Nat.pow_le_pow_right (by decide) later)
  rw [saturated shape budget (by omega : j ≤ ws.length) tight,
      saturated shape budget (by omega : j+1 ≤ ws.length)
        (Nat.lt_of_lt_of_le tight (Nat.pow_le_pow_right (by decide) (by omega)))]
  rw [show k-j = (k-(j+1))+1 by omega, Nat.pow_succ']

-- In particular zero current slack forces the unique midpoint index.
theorem forced_hinge (trace : Trace p x y ((p.P h,side)::ms) ws)
    (budget : ms.length ≤ k) (tight : y-x = 2^(k+1)) : x+y = 2*h := by
  have inj {i j} (eq : p.P i = p.P j) : i = j := by
    have notLt : ¬ i < j := fun lt => Nat.ne_of_lt (p.inc lt) eq
    have notGt : ¬ j < i := fun gt => Nat.ne_of_lt (p.inc gt) eq.symm
    omega
  generalize eq : p.P h = u at trace
  cases trace with
  | left turn room tail =>
    have := turn.1
    have := tail.shape.1.capacity (by rw [tail.shape.2]; exact budget)
    rw [Nat.pow_succ] at tight
    have := inj eq
    omega
  | right turn room tail =>
    have := turn.1
    have := tail.shape.1.capacity (by rw [tail.shape.2]; exact budget)
    rw [Nat.pow_succ] at tight
    have := inj eq
    omega

#print axioms trace_iff
#print axioms weighted_deficit
#print axioms capacity
#print axioms split_slack
#print axioms floor_half
#print axioms prefix_bound
#print axioms saturated
#print axioms forced_suffix
#print axioms forced_hinge
end Crease.Slack

namespace Crease.Slack

-- Reading a vector back from the end, the next panel count is the
-- remaining capacity minus the weighted suffix. This inverse does not
-- need the moving directions.
def decode : List Nat → List Nat
  | [] => []
  | _::ds => (2^ds.length - weighted ds) :: decode ds

private theorem deficit_length (n : Nat) (ws : List Nat) :
    (deficits n ws).length = ws.length := by
  induction ws generalizing n with
  | nil => rfl
  | cons v ws ih => simp [deficits, ih]

theorem decode_deficits {n : Nat} {ws : List Nat} (shape : Shape n ws) :
    decode (deficits n ws) = ws := by
  induction shape with
  | done => rfl
  | @turn v n ws _ _ tail ih =>
    rw [deficits, decode, ih, deficit_length, ← tail.identity, Nat.add_sub_cancel]

-- At the tight deadline 2^(k-1) < n ≤ 2^k every deficit vector of the
-- prescribed weight gives a valid, strictly decreasing count trajectory.
-- The strict lower inequality matters: otherwise a zero-length flap
-- could be required. This concerns counts before sign or geometry tests.
theorem tight_inverse {ds : List Nat} {n : Nat}
    (total : n + weighted ds = 2^ds.length) (tight : 2^ds.length < 2*n) :
    Shape n (decode ds) ∧ deficits n (decode ds) = ds := by
  induction ds generalizing n with
  | nil =>
    simp only [List.length_nil, weighted, Nat.pow_zero] at total
    rw [show n = 1 by omega]
    exact ⟨.done,rfl⟩
  | cons d ds ih =>
    simp only [weighted, List.length_cons, Nat.pow_succ] at total tight
    let v := 2^ds.length - weighted ds
    obtain ⟨shape, inv⟩ := ih (n:=v) (by omega) (by omega)
    rw [decode]
    refine ⟨.turn (by omega) (by omega) shape, ?_⟩
    rw [deficits, inv, show 2*(2^ds.length - weighted ds)-n = d by omega]

theorem unique_shape {ds : List Nat} {n : Nat}
    (total : n + weighted ds = 2^ds.length) (tight : 2^ds.length < 2*n) :
    ∃ ws, Shape n ws ∧ deficits n ws = ds ∧
      ∀ other, Shape n other → deficits n other = ds → other = ws := by
  obtain ⟨ok, inv⟩ := tight_inverse total tight
  refine ⟨decode ds, ok, inv, ?_⟩
  intro other valid eq
  rw [← eq, decode_deficits valid]

#print axioms decode_deficits
#print axioms tight_inverse
#print axioms unique_shape
end Crease.Slack
