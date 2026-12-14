import PeaksGuard

/-!
Conjugate the completed packet by simultaneous reflection of world
and material about H. A left-side turn moves the left side to the right.
Both faces give forward crossings in class 2 and reverse in class 0.
-/
namespace Crease.Credits.Peaks
open AllPacket

def flip (H : Int) (f : AllPacket.Map) (x : Int) := 2*H-f (2*H-x)
def reflectSite (H x : Int) := 2*H-x
def left (f : AllPacket.Map) (a x : Int) := max (f x) (2*a-f x)
def applyLeft (f : AllPacket.Map) : List Int → AllPacket.Map
  | [] => f
  | p::ps => applyLeft (left f p) ps

def legalLeft (P : Guard) (f : AllPacket.Map) : List Int → Prop
  | [] => True
  | h::hs => strict f h ∧ (∀ x, f x = h → P f h x) ∧ legalLeft P (left f h) hs

/-- At every absolute tail offset, a level has exactly the displayed
preimages and a determined orientation, now with the plus sites forward. -/
def deliveredLeft (f : AllPacket.Map) (C : Sites) (h : Int) : List Int → Prop
  | [] => True
  | t::ts =>
     strict f (h+t) ∧
     (∀ x, (f x = h+t ↔ C (x-t) ∨ C (x+t)) ∧
       (C (x-t) → cross f x (h+t) 1) ∧
       (C (x+t) → cross f x (h+t) (-1))) ∧
     deliveredLeft (left f (h+t)) C h ts

variable {H R h a m x s T : Int} {f : AllPacket.Map}
  {rs ds ts : List Int} {A : Sites}

theorem flip_turn (f : AllPacket.Map) (H a : Int) :
    left (flip H f) (2*H-a) = flip H (turn f a) := by
  funext y
  unfold left flip turn
  omega

theorem flip_id (H : Int) : flip H id = id := by
  funext y
  simp [flip]
  omega

theorem flip_run (f : AllPacket.Map) (H : Int) (axes : List Int) :
    applyLeft (flip H f) (axes.map (reflectSite H)) = flip H (applyAxes f axes) := by
  induction axes generalizing f with
  | nil => rfl
  | cons a axes ih =>
    simp only [List.map_cons,applyLeft,reflectSite,applyAxes,flip_turn]
    exact ih _

theorem flip_clear (H : Int) (p : strict f h) : strict (flip H f) (2*H-h) := by
  obtain ⟨⟨y,hy⟩,clear⟩ := p
  refine ⟨⟨2*H-y,?_⟩,?_⟩
  · unfold flip
    rw [show 2*H-(2*H-y) = y by omega,hy]
  intro x eq
  unfold flip at eq ⊢
  have c := clear (2*H-x) (by omega)
  rw [show 2*H-(x-1) = 2*H-x+1 by omega, show 2*H-(x+1) = 2*H-x-1 by omega]
  omega

theorem flip_cross (p : cross f (2*H-x) h s) : cross (flip H f) x (2*H-h) s := by
  intro i lo hi
  unfold flip
  rw [show 2*H-(x+i) = 2*H-x+(-i) by omega,
    p (-i) (by omega) (by omega), Int.mul_neg]
  omega

theorem flip_legal {P Q : Guard}
    (q : ∀ f h x, P f h (2*H-x) → Q (flip H f) (2*H-h) x)
    (p : legal P f ts) :
    legalLeft Q (flip H f) (ts.map (reflectSite H)) := by
  induction ts generalizing f with
  | nil => trivial
  | cons t ts ih =>
    simp only [List.map_cons,legalLeft,reflectSite,flip_turn]
    refine ⟨flip_clear H p.1,?_,ih p.2.2⟩
    intro x eq
    unfold flip at eq
    exact q f t x (p.2.1 _ (by omega))

theorem symmetric {C : Sites} (sym : ∀ y, C (2*H-y) ↔ C y)
    (y : Int) (gaps : List Int) : centers C gaps (2*H-y) ↔ centers C gaps y := by
  induction gaps generalizing C with
  | nil => exact sym y
  | cons d ds ih =>
    apply ih (C:=extend C d)
    intro x
    unfold extend
    rw [show 2*H-x+d = 2*H-(x-d) by omega, show 2*H-x-d = 2*H-(x+d) by omega,
      sym,sym,or_comm]

theorem refined_sym (H : Int) (rs ds : List Int) (y : Int) :
    refined H rs ds (2*H-y) ↔ refined H rs ds y := by
  rw [← refined_eq]
  apply symmetric
  intro z
  constructor <;> rintro ⟨r,hr,mem⟩ <;> exact ⟨r,hr,by unfold pair at *; omega⟩

theorem flip_delivered (sym : ∀ z, A (2*H-z) ↔ A z)
    (p : delivered f A h ts) :
    deliveredLeft (flip H f) A (2*H-h) ts := by
  induction ts generalizing f with
  | nil => trivial
  | cons t ts ih =>
    simp only [deliveredLeft,show 2*H-h+t = 2*H-(h-t) by omega,flip_turn]
    refine ⟨flip_clear H p.1,?_,ih p.2.2⟩
    intro x
    obtain ⟨e,b,c⟩ := p.2.1 (2*H-x)
    have p₁ : A (2*H-x+t) ↔ A (x-t) := by
      rw [show 2*H-x+t = 2*H-(x-t) by omega,sym]
    have p₂ : A (2*H-x-t) ↔ A (x+t) := by
      rw [show 2*H-x-t = 2*H-(x+t) by omega,sym]
    refine ⟨?_,fun q => flip_cross (b (p₁.mpr q)),fun q => flip_cross (c (p₂.mpr q))⟩
    rw [← p₁,← p₂,← e]
    unfold flip
    omega

theorem mirrored_packet (hc : H % 3 = 1) (radius : 0 ≤ T) (sep : separated T ds)
    (inc : increasing T 0 0 ts) (width : ds.sum + T < R)
    (six : R % 6 = 0) (space : spaced R rs)
    (step : ∀ d ∈ ds, d % 3 = 0) (terms : ∀ t ∈ ts, t % 3 = 1) :
    let lo := H-lastRadius R rs-ds.sum-T
    let hi := H+lastRadius R rs+ds.sum+T
    let ps := (prepAxes H R rs ds).map (reflectSite H)
    let ls := (tailAxes H R rs ds ts).map (reflectSite H)
    legalLeft (deferred lo hi) id ps ∧
    legalLeft (assigned lo hi 2) (applyLeft id ps) ls ∧
    deliveredLeft (applyLeft id ps) (refined H (R::rs) ds)
      (H + lastRadius R rs + ds.sum) ts := by
  intro lo hi ps ls
  obtain ⟨a,b⟩ := guarded hc radius sep inc width six space step terms
  have run : applyLeft id ps = flip H (applyAxes id (prepAxes H R rs ds)) := by
    have q := flip_run id H (prepAxes H R rs ds)
    rw [flip_id] at q
    exact q
  rw [run]
  refine ⟨?_,?_,?_⟩
  · have guard : ∀ f h x, deferred lo hi f h (2*H-x) →
        deferred lo hi (flip H f) (2*H-h) x := by
      unfold deferred lo hi
      intro f h x z
      omega
    have q := flip_legal guard a
    rw [flip_id] at q
    exact q
  · apply flip_legal _ b
    intro f h x q
    unfold assigned lo hi at *
    refine ⟨by omega,by omega,?_⟩
    rcases q.2.2 with ⟨u,v⟩|⟨u,v⟩
    · exact .inl ⟨flip_cross u,by omega⟩
    · exact .inr ⟨flip_cross u,by omega⟩
  · obtain ⟨_,_,_,_,_,p⟩ := radial_packet H rs ds ts radius sep inc width six space
    rw [prep_run,show H + lastRadius R rs + ds.sum = 2*H-(H-lastRadius R rs-ds.sum) by omega]
    exact flip_delivered (refined_sym _ _ _) p


/-- Forward labels of one actual turning axis. -/
def forward (f : AllPacket.Map) (h x : Int) : Prop :=
  f x = h ∧ cross f x h 1

theorem forward_iff {P Q : Prop} (p : (f x = h ↔ P ∨ Q) ∧
    (P → cross f x h 1) ∧ (Q → cross f x h (-1))) : forward f h x ↔ P := by
  obtain ⟨e,l,r⟩ := p
  constructor
  · rintro ⟨eq,c⟩
    rcases e.mp eq with y|y
    · exact y
    · have := c 1 (by decide) (by decide)
      have := r y 1 (by decide) (by decide)
      omega
  · exact fun q => ⟨e.mpr (.inl q),l q⟩

theorem in_row {t : Int} (p : deliveredLeft f A h (t::ts)) (x : Int) :
    forward f (h+t) x ↔ A (x-t) := forward_iff (p.2.1 x)

private theorem demo_space : spaced 24 [216,1944] := by
  exact ⟨by decide,by decide,by decide,by decide,trivial⟩

private theorem demo_inc : increasing 19 0 0 [1,7,19] := by
  simp [increasing]

/-- Study 018 page 1. Every valley in the three rows follows from the
general statement. These labels include the three replayed old valleys. -/
theorem worked :
    let prep := [4993,5113,6073,6937]
    let f := applyLeft id prep
    let g := left f 6938
    let q := left g 6944
    legalLeft (deferred 3030 6956) id prep ∧
    legalLeft (assigned 3030 6956 2) f [6938,6944,6956] ∧
    ∀ x, (forward f 6938 x ↔ x ∈ ([3050,4778,4970,5018,5210,6938] : List Int)) ∧
         (forward g 6944 x ↔ x ∈ ([3056,4784,4976,5024,5216,6944] : List Int)) ∧
         (forward q 6956 x ↔ x ∈ ([3068,4796,4988,5036,5228,6956] : List Int)) := by
  intro prep f g q
  obtain ⟨a,b,p⟩ := mirrored_packet (H:=4993) (ds:=[]) (by decide) (by decide)
    (by trivial) demo_inc (by decide) (by decide) demo_space (by simp) (by simp)
  refine ⟨a,b,?_⟩
  intro x
  have e : forward f 6938 x ↔ refined 4993 [24,216,1944] [] (x-1) := in_row p x
  have d : forward g 6944 x ↔ refined 4993 [24,216,1944] [] (x-7) := in_row p.2.2 x
  have z : forward q 6956 x ↔ refined 4993 [24,216,1944] [] (x-19) := in_row p.2.2.2.2 x
  rw [e,d,z]
  simp [refined,cube]
  exact ⟨by omega, by omega, by omega⟩

/-- Repeating the jump of six would put an already folded tip on the axis. -/
theorem collision :
    let f := applyLeft id [4993,5113,6073,6937,6938,6944]
    f 6938 = 6950 ∧ f 6937 = f 6939 ∧ ¬strict f 6950 := by
  intro f
  have tip : f 6938 = 6950 := by decide
  have same : f (6938-1) = f (6938+1) := by decide
  exact ⟨tip,same,fun p => (p.2 _ tip) same⟩

#print axioms flip_delivered
#print axioms mirrored_packet
#print axioms worked
#print axioms collision
end Crease.Credits.Peaks
