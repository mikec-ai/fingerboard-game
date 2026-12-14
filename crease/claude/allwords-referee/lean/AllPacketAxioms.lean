import Std

/-!
Local geometry for the right-moving-side packet in allfold.py.
Check with lean +leanprover/lean4:v4.19.0 AllPacket.lean.

The map f sends each original integer vertex to its world position. A move
acts uniformly on all its preimages. Neighbors certify the direction of a
straight crossing. A tip has equal neighbors, an equality preserved by
every subsequent map. This file concerns a single phase on the whole line.
It does not formalize selection of packets, clipping, interactions between
phases, asymptotic cost, or equivalence to the Python implementation.
-/
namespace AllPacket

abbrev Map := Int → Int
abbrev Sites := Int → Prop

def turn (f : Map) (a x : Int) : Int := min (f x) (2*a - f x)

def cross (f : Map) (x a s : Int) : Prop :=
  ∀ i : Int, -1 ≤ i → i ≤ 1 → f (x+i) = a + s*i

def strict (f : Map) (a : Int) : Prop :=
  (∃ x, f x = a) ∧ ∀ x, f x = a → f (x-1) ≠ f (x+1)

def profile (f : Map) (C : Sites) (h r : Int) : Prop :=
  ∀ x t : Int, 0 < t → t ≤ r →
    (f x = h-t ↔ C (x+t) ∨ C (x-t)) ∧
    (C (x+t) → cross f x (h-t) 1) ∧
    (C (x-t) → cross f x (h-t) (-1))

def extend (C : Sites) (d x : Int) : Prop := C (x+d) ∨ C (x-d)

variable {f g : Map} {h r d t a b : Int} {C : Sites}

theorem tip_stays {x : Int} (p : f (x-1) = f (x+1)) (a : Int) :
    turn f a (x-1) = turn f a (x+1) := by
  unfold turn
  rw [p]

theorem cap (f : Map) (a x : Int) : turn f a x ≤ a := by
  unfold turn
  omega

def slice (f : Map) (C : Sites) (h t : Int) : Prop :=
  ∀ x, (f x = h-t ↔ C (x+t) ∨ C (x-t)) ∧
    (C (x+t) → cross f x (h-t) 1) ∧
    (C (x-t) → cross f x (h-t) (-1))

theorem atSlice (p : slice f C h t) (ne : ∃ c, C c) :
    strict f (h-t) := by
  constructor
  · obtain ⟨c,hc⟩ := ne
    refine ⟨c-t, (p _).1.mpr (.inl ?_)⟩
    rwa [show c-t+t = c by omega]
  intro x hx
  obtain ⟨e,l,u⟩ := p x
  rw [show x-1=x+(-1) by omega]
  rcases e.mp hx with q | q
  · rw [l q (-1) (by decide) (by decide), l q 1 (by decide) (by decide)]
    omega
  · rw [u q (-1) (by decide) (by decide), u q 1 (by decide) (by decide)]
    omega

theorem atHeight (p : profile f C h r) (ne : ∃ c, C c) (pos : 0 < t) (le : t ≤ r) :
    strict f (h-t) := by
  exact atSlice (fun x => p x t pos le) ne

theorem first (h r : Int) : profile (turn id h) (fun x => x=h) h r := by
  intro x t pos _
  simp only [turn, id_eq, cross]
  refine ⟨by omega, ?_, ?_⟩ <;> intro hx i lo hi <;> omega

theorem grow (p : profile f C h (d+r)) (sep : r < d) :
    profile (turn f (h-d)) (extend C d) (h-d) r := by
  intro x t pos le
  obtain ⟨e₁,l₁,u₁⟩ := p x (d+t) (by omega) (by omega)
  obtain ⟨e₂,l₂,u₂⟩ := p x (d-t) (by omega) (by omega)
  simp only [extend,
    show x+t+d = x+(d+t) by omega, show x+t-d = x-(d-t) by omega,
    show x-t+d = x+(d-t) by omega, show x-t-d = x-(d+t) by omega]
  refine ⟨?_, ?_, ?_⟩
  · have q : turn f (h-d) x = h-d-t ↔ f x = h-(d+t) ∨ f x = h-(d-t) := by
      unfold turn
      omega
    rw [q,e₁,e₂]
    exact ⟨fun q => q.elim (fun z => z.elim
      (fun y => .inl (.inl y)) (fun y => .inr (.inr y)))
      (fun z => z.elim (fun y => .inr (.inl y)) (fun y => .inl (.inr y))),
      fun q => q.elim
      (fun z => z.elim (fun y => .inl (.inl y)) (fun y => .inr (.inr y)))
      (fun z => z.elim (fun y => .inr (.inl y)) (fun y => .inl (.inr y)))⟩
  · intro z i lo hi
    unfold turn
    rcases z with z|z
    · rw [l₁ z i lo hi]
      omega
    · rw [u₂ z i lo hi]
      omega
  · intro z i lo hi
    unfold turn
    rcases z with z|z
    · rw [l₂ z i lo hi]
      omega
    · rw [u₁ z i lo hi]
      omega


/-- d is a half-gap. h is the most recent hinge. -/
def separated (r : Int) : List Int → Prop
  | [] => True
  | d::ds => ds.sum + r < d ∧ separated r ds

def setup (f : Map) (h : Int) : List Int → Map
  | [] => f
  | d::ds => setup (turn f (h-d)) (h-d) ds

def setupStrict (f : Map) (h : Int) : List Int → Prop
  | [] => True
  | d::ds => strict f (h-d) ∧ setupStrict (turn f (h-d)) (h-d) ds

def centers (C : Sites) : List Int → Sites
  | [] => C
  | d::ds => centers (extend C d) ds

theorem sum_nonneg {ds : List Int} (radius : 0 ≤ r) (sep : separated r ds) :
    0 ≤ ds.sum := by
  induction ds with
  | nil => simp
  | cons d ds ih =>
    simp only [separated] at sep
    have := ih sep.2
    rw [List.sum_cons]
    omega

theorem build {ds : List Int} (radius : 0 ≤ r) (sep : separated r ds)
    (p : profile f C h (ds.sum+r)) (ne : ∃ c, C c) (top : ∀ x, f x ≤ h) :
    setupStrict f h ds ∧
    profile (setup f h ds) (centers C ds) (h-ds.sum) r ∧
    (∃ c, centers C ds c) ∧ (∀ x, setup f h ds x ≤ h-ds.sum) := by
  induction ds generalizing f C h with
  | nil =>
    simp only [setupStrict, setup, centers, List.sum_nil, Int.sub_zero, Int.zero_add] at *
    exact ⟨trivial,p,ne,top⟩
  | cons d ds ih =>
    simp only [separated] at sep
    have := sum_nonneg radius sep.2
    rw [List.sum_cons, Int.add_assoc] at p
    have legal := atHeight p ne (show 0 < d by omega) (by omega)
    have ne' : ∃ c, extend C d c := by
      obtain ⟨c,hc⟩ := ne
      exact ⟨c-d,.inl (by rwa [show c-d+d = c by omega])⟩
    have next := ih sep.2 (grow p sep.1) ne' (cap f (h-d))
    simp only [setupStrict, setup, centers, List.sum_cons,
      show h-(d+ds.sum)=h-d-ds.sum by omega]
    exact ⟨⟨legal,next.1⟩,next.2⟩

/-- Values strictly below b have the original profile. Equality at b
only needs one direction, to preserve the neighbor on the boundary. -/
def safe (f g : Map) (top b : Int) : Prop :=
  ∀ x, g x ≤ top ∧ (f x ≤ b → g x = f x) ∧ (g x < b → g x = f x)

theorem lower (p : safe f g h b) (below : a < b) (top : a ≤ h) :
    safe f (turn g a) a (2*a-h) := by
  intro x
  obtain ⟨u,l,k⟩ := p x
  refine ⟨cap g a x,?_,?_⟩ <;> unfold turn <;> intro z <;> omega

theorem keep {m : Int} (p : profile f C h r) (s : safe f g m b)
    (pos : 0 < t) (le : t ≤ r) (below : h-t < b) :
    slice g C h t := by
  intro x
  obtain ⟨e,l,u⟩ := p x t pos le
  refine ⟨?_,?_,?_⟩
  · rw [← e]
    obtain ⟨_,l',r'⟩ := s x
    omega
  · intro z i lo hi
    have q := l z i lo hi
    have k := (s (x+i)).2.1
    omega
  · intro z i lo hi
    have q := u z i lo hi
    have k := (s (x+i)).2.1
    omega

/-- The latest jump is step, measured down from the preceding hinge.
The input list contains absolute offsets from the last setup hinge. -/
def increasing (r prev step : Int) : List Int → Prop
  | [] => True
  | t::ts => prev+step < t ∧ t ≤ r ∧ increasing r t (t-prev) ts

def delivered (g : Map) (C : Sites) (h : Int) : List Int → Prop
  | [] => True
  | t::ts => strict g (h-t) ∧ slice g C h t ∧ delivered (turn g (h-t)) C h ts

theorem tail {prev step : Int} {ts : List Int} (p : profile f C h r)
    (ne : ∃ c, C c) (s : safe f g (h-prev) (h-prev-step))
    (prev0 : 0 ≤ prev) (step0 : 0 ≤ step) (inc : increasing r prev step ts) :
    delivered g C h ts := by
  induction ts generalizing prev step g with
  | nil => trivial
  | cons t ts ih =>
    simp only [increasing] at inc
    have pos : 0 < t := by omega
    have lt : h-t < h-prev-step := by omega
    have current := keep p s pos inc.2.1 lt
    have legal := atSlice current ne
    have next := lower s lt (by omega)
    rw [show 2*(h-t)-(h-prev)=h-t-(t-prev) by omega] at next
    exact ⟨legal,current,ih next (by omega) (by omega) inc.2.2⟩


/-- Reachable material centers are the subset sums of actual gaps
2*d added to the leftmost center h-ds.sum. -/
def cube (c : Int) : List Int → Sites
  | [], x => x = c
  | d::ds, x => cube c ds x ∨ cube (c+2*d) ds x

theorem centers_union (C D : Sites) (ds : List Int) (x : Int) :
    centers (fun y => C y ∨ D y) ds x ↔ centers C ds x ∨ centers D ds x := by
  induction ds generalizing C D with
  | nil => exact Iff.rfl
  | cons d ds ih =>
    have e : extend (fun y => C y ∨ D y) d = fun y => extend C d y ∨ extend D d y := by
      funext y
      simp only [extend, or_assoc, or_comm, or_left_comm]
    simp only [centers,e,ih]

theorem cube_eq (h : Int) (ds : List Int) :
    centers (fun x => x=h) ds = cube (h-ds.sum) ds := by
  induction ds generalizing h with
  | nil => simp [centers, Int.sub_zero]; rfl
  | cons d ds ih =>
    have e : extend (fun x => x=h) d = fun x => x=h-d ∨ x=h+d := by
      funext x
      apply propext
      unfold extend
      omega
    funext x
    apply propext
    simp only [centers, e, centers_union, ih, cube, List.sum_cons,
      show h-d-ds.sum=h-(d+ds.sum) by omega,
      show h+d-ds.sum=h-(d+ds.sum)+2*d by omega]

theorem packet (h : Int) (ds ts : List Int) (radius : 0 ≤ r)
    (sep : separated r ds) (inc : increasing r 0 0 ts) :
    strict id h ∧ setupStrict (turn id h) h ds ∧
    delivered (setup (turn id h) h ds) (cube (h-ds.sum) ds) (h-ds.sum) ts := by
  obtain ⟨ok,p,ne,top⟩ := build radius sep (first h (ds.sum+r)) ⟨h,rfl⟩ (cap id h)
  rw [cube_eq] at p ne
  refine ⟨⟨⟨h,rfl⟩,?_⟩,ok,tail p ne ?_ (by decide) (by decide) inc⟩
  · intro x _
    simp only [id_eq]
    omega
  · intro x
    simp only [Int.sub_zero]
    exact ⟨top x,fun _ => trivial,fun _ => trivial⟩

/-- Negate both material and world coordinates for the left-moving side.
The local direction of a crossing survives this pair of negations. -/
def mirror (f : Map) (x : Int) := -f (-x)

theorem mirror_turn (f : Map) (a x : Int) :
    mirror (turn f a) x = max (mirror f x) (2*(-a) - mirror f x) := by
  unfold mirror turn
  omega

theorem mirror_strict (p : strict f a) : strict (mirror f) (-a) := by
  obtain ⟨⟨x,hx⟩,avoid⟩ := p
  refine ⟨⟨-x,?_⟩,?_⟩
  · simp [mirror,hx]
  · intro y eq
    unfold mirror at *
    have q := avoid (-y) (by omega)
    rw [show -(y-1) = -y+1 by omega,show -(y+1) = -y-1 by omega]
    omega

theorem mirror_cross {x s : Int} (p : cross f x a s) :
    cross (mirror f) (-x) (-a) s := by
  intro i lo hi
  unfold mirror
  rw [show -(-x+i)=x+(-i) by omega, p (-i) (by omega) (by omega), Int.mul_neg]
  omega

end AllPacket

-- referee additions (file otherwise byte-identical to Codex's AllPacket.lean at e74ee76)
#print axioms AllPacket.packet
#print axioms AllPacket.build
#print axioms AllPacket.tail
#print axioms AllPacket.grow
#print axioms AllPacket.cube_eq
#print axioms AllPacket.mirror_turn
#print axioms AllPacket.mirror_strict
#print axioms AllPacket.mirror_cross
#check @AllPacket.packet
