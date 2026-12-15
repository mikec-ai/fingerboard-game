import GateCount

/-! Transport the native semantics along a map injective on touched wires.
No order changes are made. The running circuit need not use finitely
many possible wire names, only finitely many actual names. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
variable {W U : Type} [DecidableEq W] [DecidableEq U]

def controls : Ctrl W → Finset W
  | .top => ∅
  | .test i => {i}
  | .pair i j _ => {i,j}

theorem at_most_two (c : Ctrl W) : (controls c).card ≤ 2 := by
  cases c with
  | pair i j h => simp [controls,h]
  | _ => simp [controls]

def prepSet : List (Pulse W) → Finset W
  | [] => ∅
  | a::l => insert a.wire (controls a.ctrl ∪ prepSet l)

def outSet : List (Ctrl W) → Finset W
  | [] => ∅
  | c::l => controls c ∪ outSet l

def touched (g : Circuit W) := prepSet g.prep ∪ outSet g.readout

theorem few (g : Circuit W) : (touched g).card ≤ 3*g.cost := by
  have l (p : List (Pulse W)) : (prepSet p).card ≤ 3*p.length := by
    induction p with
    | nil => simp [prepSet]
    | cons a p ih =>
      rw [prepSet,List.length_cons]
      have u := card_union_le (controls a.ctrl) (prepSet p)
      have b := at_most_two a.ctrl
      have v := card_insert_le a.wire (controls a.ctrl ∪ prepSet p)
      omega
  have r (q : List (Ctrl W)) : (outSet q).card ≤ 2*q.length := by
    induction q with
    | nil => simp [outSet]
    | cons c q ih =>
      rw [outSet,List.length_cons]
      have u := card_union_le (controls c) (outSet q)
      have b := at_most_two c
      omega
  unfold touched Circuit.cost
  have a := card_union_le (prepSet g.prep) (outSet g.readout)
  have b := l g.prep
  have c := r g.readout
  omega

def Link (s : Finset W) (m : W → U) (x : W → Bool) (y : U → Bool) :=
  ∀ w ∈ s, x w = y (m w)

variable {s : Finset W} {m : W → U}

omit [DecidableEq U] in
theorem move_control (inj : Set.InjOn m s) (c : Ctrl W) (inside : controls c ⊆ s) :
    ∃ d : Ctrl U, (∀ x y, Link s m x y → c.eval x = d.eval y) ∧
       ∀ w ∈ s, c.away w → d.away (m w) := by
  have ne (i j : W) (a : i ∈ s) (b : j ∈ s) (h : i ≠ j) :
      m i ≠ m j := fun eq => h (inj a b eq)
  cases c with
  | top => exact ⟨.top,fun _ _ _ => rfl,fun _ _ _ => trivial⟩
  | test i =>
    have hi := inside (show i ∈ controls (.test i) by simp [controls])
    exact ⟨.test (m i),fun _ _ r => r i hi,fun w hw h => ne w i hw hi h⟩
  | pair i j h =>
    have hi := inside (show i ∈ controls (.pair i j h) by simp [controls])
    have hj := inside (show j ∈ controls (.pair i j h) by simp [controls])
    refine ⟨.pair (m i) (m j) (ne i j hi hj h),fun x y r => ?_,fun w hw a => ?_⟩
    · simp only [Ctrl.eval,r i hi,r j hj]
    · exact ⟨ne w i hw hi a.1,ne w j hw hj a.2⟩

theorem move_prep (inj : Set.InjOn m s) (p : List (Pulse W)) (inside : prepSet p ⊆ s) :
    ∃ r : List (Pulse U), r.length = p.length ∧
      ∀ x y, Link s m x y → Link s m (run p x) (run r y) := by
  induction p with
  | nil => exact ⟨[],rfl,fun _ _ h => h⟩
  | cons a p ih =>
    have wt : a.wire ∈ s := inside (by simp [prepSet])
    have sub : controls a.ctrl ∪ prepSet p ⊆ s := fun w hw => inside (mem_insert_of_mem hw)
    obtain ⟨d,eval,aw⟩ := move_control inj a.ctrl (subset_union_left.trans sub)
    obtain ⟨r,len,ok⟩ := ih (subset_union_right.trans sub)
    let b : Pulse U := ⟨m a.wire,d,aw a.wire wt a.valid⟩
    refine ⟨b::r,by simp [len],fun x y h => ok _ _ ?_⟩
    intro w hw
    by_cases hit : w = a.wire
    · subst w
      simp [step,b,h _ wt,eval x y h]
    · have miss : m w ≠ m a.wire := fun eq => hit (inj hw wt eq)
      simp [step,b,miss,hit,h _ hw]

omit [DecidableEq U] in
theorem move_out (inj : Set.InjOn m s) (p : List (Ctrl W)) (inside : outSet p ⊆ s) :
    ∃ r : List (Ctrl U), r.length = p.length ∧
      ∀ x y, Link s m x y → ∀ z, toggles x p z = toggles y r z := by
  induction p with
  | nil => exact ⟨[],rfl,fun _ _ _ _ => rfl⟩
  | cons c p ih =>
    rw [outSet] at inside
    obtain ⟨d,eval,_⟩ := move_control inj c (subset_union_left.trans inside)
    obtain ⟨r,len,ok⟩ := ih (subset_union_right.trans inside)
    exact ⟨d::r,by simp [len],fun x y h z => by simp only [toggles,ok x y h,eval x y h]⟩

theorem transport (g : Circuit W) (inj : Set.InjOn m (touched g)) :
    ∃ r : Circuit U, r.cost = g.cost ∧ ∀ x y, Link (touched g) m x y →
      toggles (run g.prep x) g.readout false = toggles (run r.prep y) r.readout false := by
  obtain ⟨p,hp,eq⟩ := move_prep inj g.prep subset_union_left
  obtain ⟨q,hq,ok⟩ := move_out inj g.readout subset_union_right
  exact ⟨⟨p,q⟩,by simp [Circuit.cost,hp,hq],fun x y h => ok _ _ (eq x y h) false⟩

#print axioms transport

end
end Crease.Law.Gate.Version
