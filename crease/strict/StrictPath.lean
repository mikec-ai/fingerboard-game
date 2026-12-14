import FastWindow

/-!
# The geometry of a single path

The hypothesis only rules out three interior marks of the form
x, x−d, x+d where the outer signs are opposite. No sweep, order of
world axes, or chronological order on the material sites is assumed.
-/
namespace Crease.Strict
open Reset Transfer Universal.Window
variable {a b x y z l r : Int} {f : Frame} {t : Turn} {ts : List Turn}
  {m : Memory} {xs : List Int} {valid : Int → Prop}

structure Isolated (valid : Int → Prop) (a b : Int) (m : Memory) : Prop where
  sites : ∀ i, a<i → i<b → m i ≠ none → valid i
  forbid : ∀ i j k, a<i → i<b → m i ≠ none →
    a<j → j<b → a<k → k<b → j+k=2*i → j≠i →
    m k = (m j).map (!·) → m j = none

theorem Isolated.sub (s : Isolated valid a b m) (u : a≤x) (v : y≤b) :
    Isolated valid x y m :=
  ⟨fun i h k => s.sites i (by omega) (by omega),
   fun i j k p q t w e n m => s.forbid i j k (by omega) (by omega) t
     (by omega) (by omega) (by omega) (by omega)⟩

/-- An old tip shields every coincident unmarked site until reset. -/
theorem shield (free : Clear f ts) (old : f.ink z ≠ none) (eq : f.pos z = f.pos y)
    (fresh : f.ink y = none) : (ts.foldl turn f).ink y = none := by
  induction ts generalizing f with
  | nil => exact fresh
  | cons t ts ih =>
    obtain ⟨miss,tail⟩ := free
    have off : f.pos y ≠ t.h := eq ▸ miss z old
    rw [List.foldl_cons]
    exact ih tail (by simp [turn]; split <;> simp [old]) (congrArg (bend t) eq)
      (by simp [turn,crosses,off,fresh])

def credit (d : Int) := if d<0 then 1 else 0

/-- Negative d denotes an unanchored endpoint. Otherwise that endpoint
is an old tip and d is the previous inter-tip distance (zero at first). -/
def Anchor (valid : Int → Prop) (f : Frame) (a d : Int) :=
  0 ≤ d → f.ink a ≠ none ∧ valid a

def next (d step : Int) := if d<0 then 0 else step

theorem Anchor.turn (h : Anchor valid f a l) (t : Turn) :
    Anchor valid (Reset.turn f t) a l := by
  intro p
  obtain ⟨old,v⟩ := h p
  exact ⟨by simp [Reset.turn]; split <;> simp [old],v⟩

structure Room (m : Memory) (a b l r : Int) : Prop where
  gap : ∀ i, a<i → i<b → m i ≠ none → l<i-a ∧ r<b-i

theorem new_room (s : SplitAt a b x f t)
    (free : Clear (turn f t) ts) (iso : Isolated valid a b (ts.foldl turn (turn f t)).ink)
    (old : Anchor valid f a l) (endp : Anchor valid f b r)
    (space : Room (ts.foldl turn (turn f t)).ink a b l r)
    (i : Int) (u : a<i) (v : i<b) (w : i≠x)
    (hit : (ts.foldl turn (turn f t)).ink i ≠ none) :
    (2*x-i < a ∨ b < 2*x-i ∨ (2*x-i=a ∧ l<0) ∨ (2*x-i=b ∧ r<0)) ∧
    l<i-a ∧ r<b-i := by
  refine ⟨?_,space.gap i u v hit⟩
  have p := s.l
  have q := s.r
  have fresh : (turn f t).ink i = none := by
    simp [turn,crosses,s.unique i u v w,s.line.2 i u v]
  have edge (j : Int) (l : a≤j) (r : j≤b) (e : j=2*x-i) (tip : f.ink j ≠ none) : False :=
    hit (shield free (z:=j) (by simp [turn]; split <;> simp [tip])
      (s.coincide j i l r (by omega) (by omega) (by omega)) fresh)
  have e1 : 2*x-i=a → l<0 := by
    intro e
    by_cases h : 0≤l
    · exact (edge a (by omega) (by omega) (by omega) (old h).1).elim
    omega
  have e2 : 2*x-i=b → r<0 := by
    intro e
    by_cases h : 0≤r
    · exact (edge b (by omega) (by omega) (by omega) (endp h).1).elim
    omega
  have mid : a<2*x-i → 2*x-i<b → False := by
    intro A B
    have pair := s.mirror ts u v A B w (by omega)
    exact hit (iso.forbid x i _ p q (s.written ts) u v A B (by omega) w pair)
  have out : ¬ (a<2*x-i ∧ 2*x-i<b) := fun h => mid h.1 h.2
  have left : 2*x-i≠a ∨ l<0 := by by_cases h : 2*x-i=a; exact .inr (e1 h); exact .inl h
  have right : 2*x-i≠b ∨ r<0 := by by_cases h : 2*x-i=b; exact .inr (e2 h); exact .inl h
  omega

def Gap (valid : Int → Prop) (d : Int) :=
  0<d ∧ ∃ i j, valid i ∧ valid j ∧ d=j-i

structure Chain (valid : Int → Prop) (l : Int) (L : List Int) : Prop where
  inc : L.Pairwise (·<·)
  gaps : ∀ d ∈ L, l<d ∧ Gap valid d

def push (l d : Int) (L : List Int) := if l<0 then L else d::L

theorem pushed {d : Int} {L : List Int} (h : Chain valid (next l d) L)
    (pos : 0<d) (gt : l<d) (ok : 0≤l → Gap valid d) :
    Chain valid l (push l d L) ∧
    (push l d L).sum ≤ d+L.sum ∧
    L.length+1 = (push l d L).length + credit l := by
  unfold push next credit at *
  by_cases neg : l<0
  · simp only [neg,↓reduceIte] at h ⊢
    exact ⟨⟨h.inc,fun i e => ⟨by have := (h.gaps i e).1; omega,(h.gaps i e).2⟩⟩,
      by omega,trivial⟩
  · simp only [neg,↓reduceIte] at h ⊢
    refine ⟨⟨List.pairwise_cons.mpr ⟨fun i m => (h.gaps i m).1,h.inc⟩,?_⟩,by simp,by simp⟩
    intro i e
    rcases List.mem_cons.mp e with rfl|e
    · exact ⟨gt,ok (by omega)⟩
    · exact ⟨by have := (h.gaps i e).1; omega,(h.gaps i e).2⟩

private theorem empty (xs : List Int) (miss : ∀ i, a<i → i<b → m i = none) :
    count xs a b (marked m) = 0 := by
  apply List.countP_eq_zero.mpr
  intro i _ e
  simp only [inside,Bool.and_eq_true,decide_eq_true_eq] at e
  have h := e.2
  simp [marked,miss i e.1.1 e.1.2] at h

theorem path (nd : xs.Nodup) (ab : a≤b) (line : Straight a b f)
    (free : Clear f ts) (iso : Isolated valid a b (ts.foldl turn f).ink)
    (old : Anchor valid f a l) (endp : Anchor valid f b r)
    (space : Room (ts.foldl turn f).ink a b l r) :
    ∃ L R, Chain valid l L ∧ Chain valid r R ∧ L.sum + R.sum ≤ b-a ∧
      count xs a b (marked (ts.foldl turn f).ink) ≤ L.length+R.length+credit l+credit r := by
  induction ts generalizing a b f l r with
  | nil =>
    refine ⟨[],[],⟨.nil,by simp⟩,⟨.nil,by simp⟩,by simp; omega,?_⟩
    rw [List.foldl_nil,empty xs line.2]; omega
  | cons t ts ih =>
    simp only [List.foldl_cons] at iso space ⊢
    obtain ⟨_,tail⟩ := free
    by_cases hit : ∃ x, a<x ∧ x<b ∧ f.pos x=t.h
    · obtain ⟨x,u,v,e⟩ := hit
      have s : SplitAt a b x f t := ⟨line,u,v,e⟩
      have dist := space.gap x u v (s.written ts)
      have vx := iso.sites x u v (s.written ts)
      have tip : (turn f t).ink x ≠ none := s.written []
      have split := divide_le nd (marked (ts.foldl turn (turn f t)).ink) u v
      have test := new_room s tail iso old endp space
      by_cases short : x-a ≤ b-x
      · have no : count xs a x (marked (ts.foldl turn (turn f t)).ink) = 0 := by
          apply empty
          intro i p q
          apply Classical.byContradiction; intro ink
          have := test i p (by omega) (by omega) ink
          omega
        have room : Room (ts.foldl turn (turn f t)).ink x b (next l (x-a)) r := by
          constructor
          intro i p q ink
          have := test i (by omega) q (by omega) ink
          unfold next; split <;> omega
        obtain ⟨L,R,hl,hr,sum,cnt⟩ := ih (by omega : x≤b) s.children.2 tail
          (iso.sub (by omega) (by omega)) (fun _ => ⟨tip,vx⟩) (endp.turn t) room
        obtain ⟨inc,cost,len⟩ := pushed hl (by omega) dist.1
          (fun ge => ⟨by omega,a,x,(old ge).2,vx,rfl⟩)
        have zero : credit (next l (x-a)) = 0 := by unfold credit next; split <;> split <;> omega
        exact ⟨_,_,inc,hr,by omega,by omega⟩
      · have no : count xs x b (marked (ts.foldl turn (turn f t)).ink) = 0 := by
          apply empty
          intro i p q
          apply Classical.byContradiction; intro ink
          have := test i (by omega) q (by omega) ink
          omega
        have room : Room (ts.foldl turn (turn f t)).ink a x l (next r (b-x)) := by
          constructor
          intro i p q ink
          have := test i p (by omega) (by omega) ink
          unfold next; split <;> omega
        obtain ⟨L,R,hl,hr,sum,cnt⟩ := ih (by omega : a≤x) s.children.1 tail
          (iso.sub (by omega) (by omega)) (old.turn t) (fun _ => ⟨tip,vx⟩) room
        obtain ⟨inc,cost,len⟩ := pushed hr (by omega) dist.2
          (fun ge => ⟨by omega,x,b,vx,(endp ge).2,rfl⟩)
        have zero : credit (next r (b-x)) = 0 := by unfold credit next; split <;> split <;> omega
        exact ⟨_,_,hl,inc,by omega,by omega⟩
    · exact ih ab (line.skip t (fun i u v eq => hit ⟨i,u,v,eq⟩)) tail iso
        (old.turn t) (endp.turn t) space

theorem two_chains (nd : xs.Nodup) (ab : a≤b) (free : Clear flat ts)
    (iso : Isolated valid a b (phase ts).ink) :
    ∃ L R, Chain valid (-1) L ∧ Chain valid (-1) R ∧ L.sum + R.sum ≤ b-a ∧
      count xs a b (marked (phase ts).ink) ≤ L.length+R.length+2 := by
  have line : Straight a b flat := ⟨⟨0,.inl (by intros; simp [flat])⟩,fun _ _ _ => rfl⟩
  exact path nd ab line free iso (l:=-1) (r:=-1) (by intro h; omega) (by intro h; omega)
    ⟨fun _ _ _ _ => by omega⟩

#print axioms shield
#print axioms new_room
#print axioms path
#print axioms two_chains
end Crease.Strict
