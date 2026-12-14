import Common
import Drift

/-!
The selection algorithm carries only centers which have not reached the target.
Just after a common draw, split the live list into two lists. Successful centers
are remembered under this prefix, never scored against any later draws.
-/
namespace Crease.Credits

structure Game (A : Type) where
  J : Nat
  j : Nat
  K : Nat
  a : Nat
  d : Nat
  moves : List A
  valid : List A → A → Bool
  hits : Nat → A → Option Nat

namespace Game
variable {A : Type} (g : Game A)
abbrev Tally := Nat → Nat

def value (i b : Nat) := pay g.J g.j g.K g.a g.d i b

def good (D : List A) (c : Nat) : Bool :=
  decide ((g.J+1)*D.length*g.d^2 ≤ g.J * total D (fun x => gain g.a g.d (g.hits c x)))

def update (b : Tally) (x : A) : Tally :=
  fun c => b c + (g.hits c x).getD 0

def won (cs : List Nat) (b : Tally) (x : A) :=
  cs.filter fun c => (g.hits c x).isSome && decide (g.j ≤ g.update b x c)

def live (cs : List Nat) (b : Tally) (x : A) :=
  cs.filter fun c => (g.hits c x).isSome && decide (g.update b x c < g.j)

def earned (i : Nat) (b : Tally) (x : A) (c : Nat) : Nat :=
  ((g.hits c x).map (fun h => g.value (i+1) (b c + h))).getD 0

def worth (i : Nat) (b : Tally) (cs : List Nat) (x : A) :=
  total cs (g.earned i b x)

def score (i : Nat) (b : Tally) (cs : List Nat) :=
  total cs fun c => g.value i (b c)

def choose (i : Nat) (hist : List A) (b : Tally) (cs : List Nat) :=
  pick (g.worth i b cs) (g.moves.filter (g.valid hist))

/-- Return a common prefix in chronological order and its first-hit group.
    On a tie, keep the earliest prefix. -/
def run : Nat → List A → Tally → List Nat → List A × List Nat
  | 0, _, _, _ => ([], [])
  | n+1, hist, b, cs =>
    let i := hist.length
    match g.choose i hist b cs with
    | none => ([], [])
    | some x =>
      let wins := g.won cs b x
      let recResult := run n (x :: hist) (g.update b x) (g.live cs b x)
      if recResult.2.length ≤ wins.length then ([x], wins)
      else (x :: recResult.1, recResult.2)

def solve (cs : List Nat) := g.run g.K [] (fun _ => 0) cs

/-- The weighted list D may contain duplicates. Selection can use a smaller
    support list in any order. The last field prices exactly the excluded mass. -/
structure Ready (D : List A) : Prop where
  hJ : 0 < g.J
  hd : 0 < g.d
  low : g.d ≤ g.a
  high : g.a ≤ 2*g.J*g.d
  pos : 0 < D.length
  inc : ∀ x ∈ D, x ∈ g.moves
  two : ∀ c x h, g.hits c x = some h → h ≤ 2
  allowed : ∀ hist, hist.length < g.K →
    g.K*(2*g.J)^2*(D.filter fun x => !g.valid hist x).length ≤ D.length

variable {g} {D : List A}

theorem common (r : g.Ready D) (hist : List A) (b : Tally) (cs : List Nat)
    (time : hist.length < g.K) (ok : ∀ c ∈ cs, b c < g.j ∧ g.good D c = true) :
    ∃ x, g.choose hist.length hist b cs = some x ∧
    g.score hist.length b cs ≤ g.worth hist.length b cs x := by
  let p := g.valid hist
  let i := hist.length
  have budget := r.allowed hist time
  have enough : D.length * g.score i b cs ≤
      total D (fun x => if p x then g.worth i b cs x else 0) := by
    unfold score
    rw [← tmul]
    let f := fun c x => if p x then g.earned i b x c else 0
    apply Nat.le_trans (m := total cs (fun c => total D (f c)))
    · apply tmono
      intro c hc
      obtain ⟨small,good⟩ := ok c hc
      unfold Game.good at good
      exact drift D p (g.hits c) r.hJ r.hd r.low r.high small time
        (fun x _ h => r.two c x h) (of_decide_eq_true good) budget
    · rw [tswap cs D f]
      apply tmono
      intro x _
      cases e : p x <;> simp [f,e,worth,tconst]
  have best := picked (g.worth i b cs) (g.moves.filter p)
  change (match g.choose i hist b cs with
    | none => g.moves.filter p = []
    | some x => x ∈ g.moves.filter p ∧ ∀ y ∈ g.moves.filter p, g.worth i b cs y ≤ g.worth i b cs x) at best
  cases he : g.choose i hist b cs with
  | none =>
    rw [he] at best
    change g.moves.filter p = [] at best
    have bad : (D.filter fun x => !g.valid hist x) = D := by
      apply List.filter_eq_self.mpr
      intro x hx
      have no := List.filter_eq_nil_iff.mp best x (r.inc x hx)
      change (!p x) = true
      cases hp : p x <;> simp_all only [Bool.not_false, Bool.not_true, not_true_eq_false]
    rw [bad] at budget
    have h : 1 < g.K * (2*g.J)^2 := by
      have ge : 1*(2*1)^2 ≤ g.K*(2*g.J)^2 :=
        Nat.mul_le_mul (by omega) (Nat.pow_le_pow_left (Nat.mul_le_mul_left 2 r.hJ) 2)
      omega
    have e := Nat.mul_lt_mul_of_pos_right h r.pos
    rw [Nat.one_mul] at e
    omega
  | some x =>
    refine ⟨x, rfl, ?_⟩
    rw [he] at best
    change _ ∧ ∀ y ∈ g.moves.filter p, g.worth i b cs y ≤ g.worth i b cs x at best
    apply Nat.le_of_mul_le_mul_left _ r.pos
    apply Nat.le_trans enough
    rw [← tconst]
    apply tmono
    intro y hy
    by_cases py : p y = true
    · simpa [py] using best.2 y (List.mem_filter.mpr ⟨r.inc y hy,py⟩)
    · simp [py]

theorem splitWorth (i : Nat) (b : Tally) (cs : List Nat) (x : A) :
    g.worth i b cs x = g.score (i+1) (g.update b x) (g.won cs b x) +
      g.score (i+1) (g.update b x) (g.live cs b x) := by
  unfold score worth won live
  rw [tfilt, tfilt, ← tplus]
  apply tcongr
  intro c _
  cases he : g.hits c x with
  | none => simp [earned,he]
  | some h =>
    by_cases hit : g.j ≤ b c + h
    · simp [earned,update,he,hit,Nat.not_lt.mpr hit]
    · simp [earned,update,he,hit,Nat.lt_of_not_ge hit]

end Game
end Crease.Credits
