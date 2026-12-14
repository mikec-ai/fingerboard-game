import TipContact

/-!
# Reusing a program on an arithmetic progression

For integers a and b>0, replace every hinge h by a+bh. This takes
place on the whole strip. No splitting into physically separate
pieces is assumed. During each phase, grid vertices follow the same
motions at larger scale. Their immediate neighbors record the same
orientations, even though the neighbors themselves need not be grid
vertices. Fresh marks stay on the grid.
-/
namespace Crease.Transfer
open Reset Lattice

def embed (a b i : Int) := a+b*i
def liftTurn (a b : Int) (t : Turn) : Turn := { t with h := embed a b t.h }
def liftPhase (a b : Int) (ts : List Turn) := ts.map (liftTurn a b)
def liftPlan (a b : Int) (plan : Program) := plan.map (liftPhase a b)

variable {a b i : Int} {f g : Frame}

theorem embed_lt (a : Int) (pos : 0 < b) (x y : Int) :
    embed a b x < embed a b y ↔ x < y := by
  unfold embed
  constructor
  · intro lt
    by_cases ge : y ≤ x
    · have := Int.mul_le_mul_of_nonneg_left ge (show 0 ≤ b by omega)
      omega
    omega
  · intro lt
    have := Int.mul_lt_mul_of_pos_left lt pos
    omega

theorem embed_eq (a : Int) (pos : 0 < b) (x y : Int) :
    embed a b x = embed a b y ↔ x = y := by
  have := embed_lt a pos x y
  have := embed_lt a pos y x
  omega

theorem bend_embed (a : Int) (pos : 0 < b) (t : Turn) (x : Int) :
    bend (liftTurn a b t) (embed a b x) = embed a b (bend t x) := by
  have reflect : embed a b (2*t.h-x) = 2*embed a b t.h-embed a b x := by
    unfold embed
    rw [Int.mul_sub, Int.mul_left_comm b 2]
    omega
  cases s : t.moveLeft <;>
    simp only [liftTurn, bend, s, Bool.false_eq_true, ↓reduceIte, embed_lt a pos] <;>
    split <;> first | exact reflect.symm | rfl

private theorem relative (a : Int) (pos : 0 < b) (t : Turn) (x y : Int)
    (near : y = x-1 ∨ y = x+1) :
    bend (liftTurn a b t) (embed a b x + (y-x)) =
    embed a b (bend t x) + (bend t y-bend t x) := by
  rw [← bend_embed a pos]
  have below := embed_lt a pos x t.h
  have above := embed_lt a pos t.h x
  cases s : t.moveLeft <;>
    simp only [liftTurn, bend, s, Bool.false_eq_true, ↓reduceIte] <;>
    split <;> split <;> split <;> split <;> omega

/-- Track both immediate neighbors, since the sign at a crossing
depends on their order, even when the hinge lies on a sparse grid. -/
structure Linked (a b : Int) (f g : Frame) : Prop where
  edges : UnitEdges f
  center : ∀ i, g.pos (embed a b i) = embed a b (f.pos i)
  before : ∀ i, g.pos (embed a b i-1) = embed a b (f.pos i) + (f.pos (i-1)-f.pos i)
  after : ∀ i, g.pos (embed a b i+1) = embed a b (f.pos i) + (f.pos (i+1)-f.pos i)
  marks : ∀ i, g.ink (embed a b i) = f.ink i
  track : ∀ i, Track a b g i
  support : ∀ i, g.ink i ≠ none → Grid a b i

private theorem linked_flat (a b : Int) : Linked a b flat flat := by
  constructor
  · exact unit_edges []
  · intro i; rfl
  · intro i; simp [flat]; omega
  · intro i; simp [flat]; omega
  · intro i; rfl
  · intro i; exact (prepare (ts:=[]) (by simp [Coarse]) i).1
  · intro i h; exact (h rfl).elim

theorem Linked.cross (eq : Linked a b f g) (pos : 0 < b) (t : Turn) (i : Int) :
    crosses g (liftTurn a b t) (embed a b i) = crosses f t i := by
  apply Bool.eq_iff_iff.mpr
  simp only [crosses, liftTurn, eq.center, eq.before, eq.after, decide_eq_true_eq, embed_eq a pos]
  omega

theorem Linked.step (eq : Linked a b f g) (pos : 0 < b) (t : Turn) :
    Linked a b (turn f t) (turn g (liftTurn a b t)) := by
  have grid : Grid a b (liftTurn a b t).h := ⟨t.h,rfl⟩
  constructor
  · intro i
    have := eq.edges i
    change bend t _ = bend t _ + 1 ∨ bend t _ = bend t _ - 1
    cases h : t.moveLeft <;> simp [bend, h] <;> split <;> split <;> omega
  · intro i
    simp only [turn, eq.center, bend_embed a pos]
  · intro i
    have l := eq.edges (i-1)
    rw [show i-1+1=i by omega] at l
    simp only [turn, eq.before]
    exact relative a pos t _ _ (by omega)
  · intro i
    simp only [turn, eq.after]
    exact relative a pos t _ _ (eq.edges i).symm
  · intro i
    have order : g.pos (embed a b i-1) < g.pos (embed a b i+1) ↔
        f.pos (i-1) < f.pos (i+1) := by rw [eq.before,eq.after]; omega
    simp only [turn, eq.cross pos, order, eq.marks]
    rfl
  · intro i
    exact keep_track (eq.track i) grid
  · intro i h
    by_cases hit : crosses g (liftTurn a b t) i
    · have whereAt := (of_decide_eq_true hit).1
      exact original_grid (eq.track i) (whereAt.symm ▸ grid)
    · exact eq.support i (by simpa [turn, hit] using h)

private theorem Linked.clear (eq : Linked a b f g) (pos : 0 < b) (ts : List Turn) :
    Clear g (liftPhase a b ts) ↔ Clear f ts := by
  induction ts generalizing f g with
  | nil => simp [liftPhase, Clear]
  | cons t ts ih =>
    change Clear g (liftTurn a b t :: liftPhase a b ts) ↔ _
    rw [Clear, Clear, ih (eq.step pos t)]
    apply and_congr_left
    intro _
    constructor
    · intro never i ink contact
      apply never (embed a b i) (by rwa [eq.marks])
      rw [eq.center, contact]; rfl
    · intro never i ink contact
      obtain ⟨j,rfl⟩ := eq.support i ink
      change g.ink (embed a b j) ≠ none at ink
      rw [eq.marks] at ink
      apply never j ink
      change g.pos (embed a b j) = embed a b t.h at contact
      rw [eq.center] at contact
      exact (embed_eq a pos _ _).mp contact

theorem lift_clear (a : Int) (pos : 0 < b) (ts : List Turn) :
    Clear flat (liftPhase a b ts) ↔ Clear flat ts :=
  (linked_flat a b).clear pos ts

theorem lift_linked (a : Int) (pos : 0 < b) (ts : List Turn) :
    Linked a b (phase ts) (phase (liftPhase a b ts)) := by
  suffices ∀ f g, Linked a b f g →
    Linked a b (ts.foldl turn f) ((liftPhase a b ts).foldl turn g)
    from this flat flat (linked_flat a b)
  induction ts with
  | nil => exact fun _ _ h => h
  | cons t ts ih =>
    intro f g eq
    exact ih _ _ (eq.step pos t)

theorem lift_phase (a : Int) (pos : 0 < b) (ts : List Turn) :
    (∀ i, (phase (liftPhase a b ts)).ink (embed a b i) = (phase ts).ink i) ∧
    (∀ i, ¬Grid a b i → (phase (liftPhase a b ts)).ink i = none) := by
  have eq := lift_linked a pos ts
  refine ⟨eq.marks,?_⟩
  intro i off
  exact Classical.byContradiction (fun ne => off (eq.support i ne))

theorem lift_play (a : Int) (pos : 0 < b) (plan : Program) (u : Memory) :
    (∀ i, play (liftPlan a b plan) u (embed a b i) =
      play plan (fun j => u (embed a b j)) i) ∧
    (∀ i, ¬Grid a b i → play (liftPlan a b plan) u i = u i) := by
  induction plan generalizing u with
  | nil => exact ⟨fun _ => rfl, fun _ _ => rfl⟩
  | cons ts plan ih =>
    change (∀ i, play (liftPhase a b ts :: liftPlan a b plan) u _ = _) ∧
      (∀ i, ¬ Grid a b i → play (liftPhase a b ts :: liftPlan a b plan) u _ = _)
    have eq := lift_phase a pos ts
    constructor
    · intro i
      rw [play, play, (ih _).1]
      simp only [overlay, eq.1]
      rfl
    · intro i off
      rw [play, (ih _).2 i off]
      simp [overlay, eq.2 i off]

theorem lift_cost (a b : Int) (plan : Program) :
    cost (liftPlan a b plan) = cost plan := by
  induction plan with
  | nil => rfl
  | cons ts plan ih =>
    change cost (liftPhase a b ts :: liftPlan a b plan) = _
    simp [cost, ih, liftPhase]

def ContactFree (plan : Program) := ∀ ts ∈ plan, Clear flat ts

theorem lift_contact (a : Int) (pos : 0 < b) (plan : Program) :
    ContactFree (liftPlan a b plan) ↔ ContactFree plan := by
  simp [ContactFree, liftPlan, lift_clear a pos]

theorem lift_legal {n N : Nat} {plan : Program} (pos : 0 < b)
    (left : 1 ≤ embed a b 1) (right : embed a b n ≤ (N:Int))
    (ok : Legal n plan) : Legal N (liftPlan a b plan) := by
  intro lifted mem i hit
  obtain ⟨ts,m,rfl⟩ := List.mem_map.mp mem
  have eq := lift_linked a pos ts
  obtain ⟨j,rfl⟩ := eq.support i hit
  change (phase (liftPhase a b ts)).ink (embed a b j) ≠ none at hit
  rw [eq.marks] at hit
  have h := ok ts m j hit
  have := embed_lt a pos j 1
  have := embed_lt a pos (n:Int) j
  change 1 ≤ embed a b j ∧ embed a b j ≤ (N:Int)
  omega

#print axioms Linked.step
#print axioms lift_clear
#print axioms lift_phase
#print axioms lift_play
#print axioms lift_cost
#print axioms lift_contact
#print axioms lift_legal

end Crease.Transfer
