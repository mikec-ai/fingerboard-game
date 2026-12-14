import FinitePacking

/-!
# Multiple addresses after one packing

Write offsets in ascending order, with nondecreasing gaps measured
from the left endpoint. A reflected point can at most graze the next
hinge. Equality of gaps is safe because such a point is tangent.
-/
namespace Crease.Lattice
open Reset

def Sweep (b d u : Int) : List Turn → Prop
  | [] => True
  | t :: ts => t.moveLeft = true ∧ b < t.h ∧ t.h < u ∧ d ≤ t.h-b ∧
                Sweep t.h (t.h-b) u ts

variable {b d u i c p s : Int} {k : Nat} {t : Turn} {ts : List Turn} {f : Frame}

theorem sweep_bounds (good : Sweep b d u ts) :
    ∀ t ∈ ts, t.moveLeft = true ∧ b < t.h ∧ t.h < u := by
  induction ts generalizing b d with
  | nil => simp
  | cons a ts ih =>
    obtain ⟨side, lo, hi, _, tail⟩ := good
    intro t mem
    rcases List.mem_cons.mp mem with rfl | mem
    · exact ⟨side,lo,hi⟩
    · obtain ⟨w,l,h⟩ := ih tail t mem
      exact ⟨w, by omega, h⟩

def Above (b : Int) (f : Frame) (i : Int) :=
  b ≤ f.pos (i-1) ∧ b ≤ f.pos i ∧ b ≤ f.pos (i+1)

private theorem step_above (side : t.moveLeft = true) (f : Frame) (i : Int) :
    Above t.h (turn f t) i := by
  have h (x : Int) : t.h ≤ (turn f t).pos x := by
    simp [turn, bend, side]; split <;> omega
  exact ⟨h _,h _,h _⟩

private theorem missed (off : ¬crosses f t i) : (turn f t).ink i = f.ink i := by
  simp [turn, off]

private theorem identical {g : Frame}
    (l : f.pos (i-1) = g.pos (i-1)) (x : f.pos i = g.pos i)
    (r : f.pos (i+1) = g.pos (i+1)) (w : f.ink i = g.ink i) :
    (turn f t).ink i = (turn g t).ink i := by
  simp [turn, crosses, l, x, r, w]

private theorem still {ys : List Turn} (side : t.moveLeft = true)
    (base : Above b (phase ys) i) (le : (phase ys).pos i ≤ t.h)
    (rest : Sweep t.h (t.h-b) u ts) :
    (ts.foldl turn (turn (phase ys) t)).ink i = (turn (phase ys) t).ink i := by
  induction ts generalizing t b ys with
  | nil => rfl
  | cons a ts ih =>
    obtain ⟨left, lo, _, gap, tail⟩ := rest
    have adv : phase (ys ++ [t]) = turn (phase ys) t := by
      simp [phase, List.foldl_append]
    have atMost : (turn (phase ys) t).pos i ≤ a.h := by
      have := base.2.1
      simp [turn, bend, side]; split <;> omega
    have off : ¬crosses (turn (phase ys) t) a i := by
      intro hit
      obtain ⟨eq,ne⟩ := of_decide_eq_true hit
      have boundary : (phase ys).pos i = b := by
        have := base.2.1
        simp [turn, bend, side] at eq
        split at eq <;> omega
      have l := unit_edges ys (i-1)
      rw [show i-1+1=i by omega] at l
      have r := unit_edges ys i
      unfold Above at base
      exact ne (congrArg (bend t) (show (phase ys).pos (i-1) = (phase ys).pos (i+1) by omega))
    have done := ih (ys:=ys ++ [t]) left (by rw [adv]; exact step_above side _ _)
      (by rw [adv]; exact atMost) tail
    rw [adv] at done
    rw [List.foldl_cons, done]
    exact missed off

theorem sweep_value {ys : List Turn} (good : Sweep b d u ts)
    (base : Above b (phase ys) i) :
    let f := phase ys
    let out := (ts.foldl turn f).ink i
    (∀ t ∈ ts, f.pos i = t.h → out = (turn f t).ink i) ∧
    ((∀ t ∈ ts, f.pos i ≠ t.h) → out = f.ink i) := by
  induction ts generalizing b d ys with
  | nil => simp
  | cons a ts ih =>
    obtain ⟨side, lo, hi, gap, tail⟩ := good
    simp only [List.foldl_cons]
    by_cases le : (phase ys).pos i ≤ a.h
    · rw [still side base le tail]
      constructor
      · intro t mem eq
        rcases List.mem_cons.mp mem with rfl|mem
        · rfl
        · have h := sweep_bounds tail t mem
          omega
      · intro miss
        have off := miss a (by simp)
        simp [turn, crosses, off]
    · have adv : phase (ys ++ [a]) = turn (phase ys) a := by
        simp [phase, List.foldl_append]
      have next := ih (ys:=ys ++ [a]) tail (by rw [adv]; exact step_above side _ _)
      rw [adv] at next
      have stays (x : Int) (h : a.h ≤ (phase ys).pos x) :
          (turn (phase ys) a).pos x = (phase ys).pos x := by
        simp [turn, bend, side, Int.not_lt.mpr h]
      have l := unit_edges ys (i-1)
      rw [show i-1+1=i by omega] at l
      have r := unit_edges ys i
      have li := stays (i-1) (by omega)
      have xi := stays i (by omega)
      have ri := stays (i+1) (by omega)
      have prev : (turn (phase ys) a).ink i = (phase ys).ink i := by
        simp [turn, crosses, show (phase ys).pos i ≠ a.h by omega]
      constructor
      · intro t mem eq
        rcases List.mem_cons.mp mem with rfl|mem
        · omega
        rw [next.1 t mem (xi.trans eq)]
        exact identical li xi ri prev
      · intro miss
        exact (next.2 (by rw [xi]; exact fun t h => miss t (List.mem_cons_of_mem _ h))).trans prev

private theorem halve_above (x : Int) (r : Nat) (low : x ≤ f.pos i) :
    x + width p r - p ≤ ((halve x p r).foldl turn f).pos i := by
  induction r generalizing x f with
  | zero => simpa [halve, width] using low
  | succ r ih =>
    have h := ih (x+width p r) (step_above (t:=up (x+width p r)) rfl f i).2.1
    simp only [halve, List.foldl_cons, width_next]
    omega

theorem pile_above (c p s : Int) (k : Nat) (i : Int) :
    Above (base c p s k) (phase (pile c p s k)) i := by
  have low (x : Int) : base c p s k ≤ (phase (pile c p s k)).pos x := by
    have after : c+p*s ≤ ((shift c p s).foldl turn (turn flat (up c))).pos x := by
      by_cases z : s=0
      · subst s
        simp only [shift, ↓reduceIte, Int.mul_zero, Int.add_zero, List.foldl_nil]
        exact (step_above (t:=up c) rfl flat x).2.1
      · simp only [shift, if_neg z, List.foldl_cons, List.foldl_nil]
        exact (step_above (t:=up (c+p*s)) rfl _ x).2.1
    have bound := halve_above (p:=p) _ k after
    simp only [phase, pile, List.foldl_cons, List.foldl_append, base, radius]
    omega
  exact ⟨low _, low _, low _⟩

def swept (c p s : Int) (k : Nat) (ts : List Turn) := pile c p s k ++ ts

def Admissible (c p s : Int) (k : Nat) (ts : List Turn) :=
  Sweep (base c p s k) 0 (base c p s k+p) ts

theorem swept_phase (c p s : Int) (k : Nat) (ts : List Turn) :
    phase (swept c p s k ts) = ts.foldl turn (phase (pile c p s k)) := by
  simp only [phase, swept, List.foldl_append]

theorem sweep_covers (good : Admissible c p s k ts)
    (nonneg : 0 ≤ s) (le : s ≤ 2^k)
    (inside : c-radius p s k ≤ i ∧ i ≤ c+radius p s k)
    (mem : t ∈ ts) :
    let B := base c p s k
    let out := (phase (swept c p s k ts)).ink i
    (Class B p (t.h-B) i → out = some t.sense) ∧
    (Class B p (-(t.h-B)) i → out = some (!t.sense)) := by
  have h := sweep_bounds good t mem
  have lo : 0 < t.h-base c p s k := by omega
  have hi : t.h-base c p s k < p := by omega
  have g := pile_grid c p s k
  have lands := pile_lands (by omega : 0 < p) nonneg le inside
  have addr := class_hit (prepare g i).1 lo hi lands
  rw [show base c p s k+(t.h-base c p s k) = t.h by omega] at addr
  have result := @purity (base c p s k) p i _ t _ g lo hi (by omega)
  have eq := (sweep_value good (pile_above c p s k i)).1 t mem
  simp only [swept_phase]
  constructor
  · intro plus
    have cross := addr (.inl plus)
    rw [eq cross.1]
    rcases result (decide_eq_true cross) with ⟨_,e⟩|⟨minus,_⟩
    · exact e
    · exact (exclusive lo hi plus minus).elim
  · intro minus
    have cross := addr (.inr minus)
    rw [eq cross.1]
    rcases result (decide_eq_true cross) with ⟨plus,_⟩|⟨_,e⟩
    · exact (exclusive lo hi plus minus).elim
    · exact e

theorem sweep_support (good : Admissible c p s k ts)
    (hit : (phase (swept c p s k ts)).ink i ≠ none) :
    let B := base c p s k
    let out := (phase (swept c p s k ts)).ink i
    Grid B p i ∨ ∃ t ∈ ts,
      (Class B p (t.h-B) i ∧ out = some t.sense) ∨
      (Class B p (-(t.h-B)) i ∧ out = some (!t.sense)) := by
  have g := pile_grid c p s k
  have eq := sweep_value good (pile_above c p s k i)
  simp only [swept_phase] at hit ⊢
  by_cases mem : ∃ t ∈ ts, (phase (pile c p s k)).pos i = t.h
  · obtain ⟨a,mem,pos⟩ := mem
    have h := sweep_bounds good a mem
    rw [eq.1 a mem pos] at hit
    by_cases live : crosses (phase (pile c p s k)) a i
    · right
      refine ⟨a,mem,?_⟩
      rw [eq.1 a mem pos]
      exact purity g (by omega) (by omega) (by omega) live
    · rw [missed live] at hit
      exact .inl ((prepare g i).2 hit)
  · have off : ∀ t ∈ ts, (phase (pile c p s k)).pos i ≠ t.h :=
      fun t h e => mem ⟨t,h,e⟩
    rw [eq.2 off] at hit
    exact .inl ((prepare g i).2 hit)

theorem sweep_allowed {n : Nat} (good : Admissible c p s k ts)
    (pos : 0 < p) (nonneg : 0 ≤ s) (left : radius p s k ≤ c)
    (right : c+radius p s k ≤ (n:Int)+1) : Allowed n (swept c p s k ts) := by
  intro i hit
  by_cases outside : i ≤ c-radius p s k ∨ c+radius p s k ≤ i
  · apply False.elim
    apply hit
    apply pile_exterior pos nonneg _ outside
    intro t mem
    have h := sweep_bounds good t mem
    exact ⟨h.1, h.2.2⟩
  omega

theorem sweep_length (c p s : Int) (k : Nat) (ts : List Turn) :
    (swept c p s k ts).length = k+1+(if s=0 then 0 else 1)+ts.length := by
  have h := ray_length c p s k 0
  simp only [swept, ray, List.length_append, List.length_cons, List.length_nil] at h ⊢
  omega

#print axioms sweep_value
#print axioms pile_above
#print axioms sweep_covers
#print axioms sweep_support
#print axioms sweep_allowed
#print axioms sweep_length


private theorem sweep_keeps_grid (good : Admissible c p s k ts)
    (grid : Grid (base c p s k) p i) :
    (phase (swept c p s k ts)).ink i = (phase (pile c p s k)).ink i := by
  rw [swept_phase]
  have eq := sweep_value good (pile_above c p s k i)
  by_cases mem : ∃ t ∈ ts, (phase (pile c p s k)).pos i = t.h
  · obtain ⟨a,mem,pos⟩ := mem
    rw [eq.1 a mem pos]
    apply missed
    intro live
    have h := sweep_bounds good a mem
    have lo : 0 < a.h-base c p s k := by omega
    rcases purity (pile_grid c p s k) lo (by omega) (by omega) live with ⟨cls,_⟩|⟨cls,_⟩
    · exact small_grid (by omega) (by omega) (by omega) cls grid
    · exact small_grid (by omega) (by omega) (by omega) cls grid
  · exact eq.2 (fun t h e => mem ⟨t,h,e⟩)

/-- The primitive acts on every integer, with the two exterior tails
left blank. Its preparation signs are retained exactly. -/
def Addressed (B p i : Int) (a : Bool) (ts : List Turn) :=
  ∃ t ∈ ts, (Class B p (t.h-B) i ∧ a = t.sense) ∨
            (Class B p (-(t.h-B)) i ∧ a = !t.sense)

theorem sweep_iff (good : Admissible c p s k ts)
    (pos : 0 < p) (nonneg : 0 ≤ s) (le : s ≤ 2^k) (i : Int) (a : Bool) :
    (phase (swept c p s k ts)).ink i = some a ↔
    (phase (pile c p s k)).ink i = some a ∨
    (c-radius p s k ≤ i ∧ i ≤ c+radius p s k) ∧ Addressed (base c p s k) p i a ts := by
  constructor
  · intro hit
    have ne : (phase (swept c p s k ts)).ink i ≠ none := by simp [hit]
    rcases sweep_support good ne with grid|⟨t,mem,classes⟩
    · rw [sweep_keeps_grid good grid] at hit
      exact .inl hit
    · right
      constructor
      · by_cases outside : i ≤ c-radius p s k ∨ c+radius p s k ≤ i
        · apply False.elim
          apply ne
          apply pile_exterior pos nonneg _ outside
          intro t mem
          have h := sweep_bounds good t mem
          exact ⟨h.1,h.2.2⟩
        omega
      · exact ⟨t,mem,by simpa only [hit, Option.some.injEq] using classes⟩
  · rintro (old|⟨inside,t,mem,cls⟩)
    · have grid := (prepare (pile_grid c p s k) i).2 (by simp [old])
      rw [sweep_keeps_grid good grid, old]
    · have out := sweep_covers good nonneg le inside mem
      rcases cls with ⟨x,rfl⟩|⟨x,rfl⟩
      · exact out.1 x
      · exact out.2 x

def depth (q : Nat) := (q-1).log2
def excess (q : Nat) : Int := (q:Int) - 2^depth q
def centers (c p : Int) (q : Nat) := pile c p (excess q) (depth q)

private theorem excess_spec {q : Nat} (hq : 0 < q) :
    0 ≤ excess q ∧ excess q ≤ 2^depth q ∧ (excess q = 0 ↔ q = 1) := by
  by_cases one : q = 1
  · subst q
    simp [excess, depth, Nat.log2_zero]
  have lo := Nat.log2_self_le (n:=q-1) (by omega)
  have hi := Nat.lt_log2_self (n:=q-1)
  rw [Nat.pow_succ] at hi
  have cast : (2:Int)^depth q = ((2^(q-1).log2 : Nat) : Int) := by
    rw [Int.natCast_pow]; rfl
  unfold excess
  rw [cast]
  omega

private theorem radius_eq (p : Int) (q : Nat) : radius p (excess q) (depth q) = p*q := by
  unfold radius width excess
  rw [Int.mul_sub]
  omega

/-- A contract for one group of rays. The sweep only adds addressed signs,
and all previous signs are confined to the coarser grid. -/
structure Packed (n q : Nat) (c p : Int) (ts : List Turn) : Prop where
  prepAllowed : Allowed n (centers c p q)
  allowed : Allowed n (centers c p q ++ ts)
  length : (centers c p q ++ ts).length =
    1 + (if q=1 then 0 else (q-1).log2+1) + ts.length
  grid : ∀ i, (phase (centers c p q)).ink i ≠ none → Grid (c+p*q-p) p i
  effect : ∀ i a, (phase (centers c p q ++ ts)).ink i = some a ↔
    (phase (centers c p q)).ink i = some a ∨
    (c-p*q ≤ i ∧ i ≤ c+p*q) ∧ Addressed (c+p*q-p) p i a ts

theorem natural_packing {n q : Nat} (hq : 0 < q) (pos : 0 < p)
    (left : p*q ≤ c) (right : c+p*q ≤ (n:Int)+1)
    (good : Sweep (c+p*q-p) 0 (c+p*q) ts) : Packed n q c p ts := by
  obtain ⟨nonneg,le,one⟩ := excess_spec hq
  have lhs : radius p (excess q) (depth q) ≤ c := by rwa [radius_eq]
  have rhs : c+radius p (excess q) (depth q) ≤ (n:Int)+1 := by rwa [radius_eq]
  have ok : Admissible c p (excess q) (depth q) ts := by
    unfold Admissible base
    rw [radius_eq, Int.sub_add_cancel]
    exact good
  constructor
  · have first := sweep_allowed (ts:=[]) (c:=c) (p:=p) (s:=excess q) (k:=depth q)
      (by exact trivial) pos nonneg lhs rhs
    simpa only [swept, List.append_nil, centers] using first
  · exact sweep_allowed ok pos nonneg lhs rhs
  · have h := sweep_length c p (excess q) (depth q) ts
    simp only [one] at h
    change (swept c p (excess q) (depth q) ts).length = _
    rw [h]
    unfold depth
    split
    · subst q; simp [Nat.log2_zero]
    · omega
  · intro i ink
    have h := (prepare (pile_grid c p (excess q) (depth q)) i).2 ink
    rwa [base, radius_eq] at h
  · intro i a
    have h := sweep_iff ok pos nonneg le i a
    rw [base, radius_eq] at h
    exact h

-- Dropping the gap condition fails already on a single cell.
-- Gaps 3 then 2 reflect site 1 into hinge 5 with the wrong sense.
example :
    (phase [up 0, up 3]).ink 1 = none ∧
    (phase [up 0, up 5]).ink 1 = none ∧
    (phase [up 0, up 3, up 5]).ink 1 = some false := by decide

#print axioms sweep_iff
#print axioms natural_packing

end Crease.Lattice
