import AllPacket

/-!
Study 019. Symmetric-peaks geometry on the whole integer line, including
every preimage and its orientation. The original binary packet module
provides the world turn, straight crossings and binary continuation.

The accumulator f stops *before* the most recent radius turn. Appending
a farther radius replaces that provisional turn with a midpoint turn.
This representation avoids an induction over signed paths through peaks.
-/
namespace Crease.Credits.Peaks
open AllPacket

def pair (H R x : Int) : Prop := x = H-R ∨ x = H+R

/-- Outside the modified band, in both directions. -/
def far (H R : Int) (f : AllPacket.Map) : Prop :=
  ∀ x, f x ≤ H ∧ (f x ≤ H-2*R ∨ turn id H x ≤ H-2*R → f x = turn id H x)

def unitSlope (f : AllPacket.Map) : Prop :=
  ∀ x, f (x+1) = f x + 1 ∨ f (x+1) = f x - 1

theorem unit_turn {f : AllPacket.Map} (p : unitSlope f) (h : Int) :
    unitSlope (turn f h) := by
  intro x
  have := p x
  unfold turn
  omega

/-- The preimages at the proposed final radius are already determined,
and folding there would give the required straight arms. -/
structure Band (H R U : Int) (f : AllPacket.Map) (A : Sites) : Prop where
  unit : unitSlope f
  outer : far H R f
  clear : strict f (H-R)
  exactSites : ∀ x, f x = H-R ↔ A x
  arms : profile (turn f (H-R)) A (H-R) U

variable {H R S U M x t : Int} {f : AllPacket.Map} {A : Sites}

theorem remote (p : far H R f) (pos : 0 < S) (gap : 2*R < S) :
    (∀ x, f x = H-S ↔ pair H S x) ∧ strict f (H-S) := by
  have e (x) : f x = H-S ↔ pair H S x := by
    have q := (p x).2
    simp only [pair, turn, id_eq] at *
    omega
  refine ⟨e, ⟨⟨H-S, (e _).mpr (.inl rfl)⟩, ?_⟩⟩
  intro x hx
  have c := (p (x-1)).2
  have d := (p (x+1)).2
  have eq := (e x).mp hx
  simp only [pair, turn, id_eq] at *
  omega

theorem rootBand (pos : 0 < R) (width : U < R) :
    Band H R U (turn id H) (pair H R) := by
  have init (S : Int) : far H S (turn id H) :=
    fun x => ⟨cap id H x, fun _ => rfl⟩
  obtain ⟨e,c⟩ := remote (init 0) pos (by omega)
  refine ⟨unit_turn (fun _ => .inl rfl : unitSlope id) _,init _,c,e,?_⟩
  have eq : pair H R = extend (fun x => x = H) R := by
    funext x
    apply propext
    simp only [extend,pair]
    omega
  rw [eq]
  exact grow (first H (R+U)) width

theorem far_next (p : far H R f) (le : R ≤ S) (lt : M < S) :
    far H S (turn f (H-M)) := by
  intro x
  have q := p x
  unfold turn at *
  constructor <;> omega

/-- A midpoint followed by the new final turn takes the union of two
level sets. The first is what the old final turn would have made. -/
theorem splitLevel (p : far H R f) (pos : 0 ≤ t)
    (gap : 2*R+t ≤ S) (near : R+t ≤ M) (mid : 2*M = R+S) :
    turn (turn f (H-M)) (H-S) x = H-S-t ↔
    turn f (H-R) x = H-R-t ∨ turn (turn id H) (H-S) x = H-S-t := by
  have q := p x
  unfold turn at *
  omega

/-- Deeper turns have an alternative inverse branch at the previously
proposed radius. Both branches are strictly away from the new midpoint. -/
theorem advance (p : Band H R U f A) (pos : 0 < R)
    (width : U < R) (gap : 8*R ≤ S) (mid : 2*M = R+S) :
    strict f (H-M) ∧ (∀ x, f x = H-M ↔ pair H M x) ∧
    Band H S U (turn f (H-M)) (fun x => A x ∨ pair H S x) := by
  obtain ⟨eq,ok⟩ := remote p.outer (S:=M) (by omega) (by omega)
  obtain ⟨e,c⟩ := remote p.outer (S:=S) (by omega) (by omega)
  have level (x) :
      turn f (H-M) x = H-S ↔ f x = H-R ∨ f x = H-S := by
    unfold turn
    omega
  refine ⟨ok,eq,unit_turn p.unit _,far_next p.outer (by omega) (by omega),?_,?_,?_⟩
  · obtain ⟨y,hy⟩ := p.clear.1
    refine ⟨⟨y,(level y).mpr (.inl hy)⟩,?_⟩
    intro y hy
    have lower := p.unit (y-1)
    rw [show y-1+1=y by omega] at lower
    have upper := p.unit y
    rcases (level y).mp hy with h|h
    · have z := p.clear.2 y h
      -- A straight crossing at H-R is above the midpoint. Its immediate
      -- neighbors also have to map to that same side before the fold.
      unfold turn at *
      omega
    · have z := c.2 y h
      unfold turn at *
      omega
  · intro y
    rw [level,p.exactSites,e]
  · intro y v lo hi
    obtain ⟨a,l,r⟩ := p.arms y v lo hi
    obtain ⟨b,m,n⟩ := (rootBand (H:=H) (R:=S) (U:=U) (by omega) (by omega)).arms y v lo hi
    have spl (z t' : Int) (h : 0 ≤ t') (u : t' ≤ U + 1) :=
      splitLevel (M:=M) (S:=S) (x:=z) p.outer h (by omega) (by omega) mid
    refine ⟨?_,?_,?_⟩
    · rw [spl y v (by omega) (by omega),a,b]
      simp only [or_assoc,or_comm,or_left_comm]
    · intro h i v₁ v₂
      rw [show H-S-v+1*i = H-S-(v-i) by omega, spl _ (v-i) (by omega) (by omega)]
      rcases h with h|h
      · left; have := l h i v₁ v₂; omega
      · right; have := m h i v₁ v₂; omega
    · intro h i v₁ v₂
      rw [show H-S-v+(-1)*i = H-S-(v+i) by omega, spl _ (v+i) (by omega) (by omega)]
      rcases h with h|h
      · left; have := r h i v₁ v₂; omega
      · right; have := n h i v₁ v₂; omega

/-- Radii are physical units. The factor of six handles the half-turn
parity requirement, as well as the invariant residue modulo three. -/
def spaced (R : Int) : List Int → Prop
  | [] => True
  | s::ss => 8*R ≤ s ∧ s % 6 = 0 ∧ spaced s ss

def lastRadius (R : Int) : List Int → Int
  | [] => R
  | s::ss => lastRadius s ss

def points (H : Int) (rs : List Int) (x : Int) : Prop :=
  ∃ r ∈ rs, pair H r x

def midAxes (H R : Int) : List Int → List Int
  | [] => []
  | s::ss => (H-(R+s)/2) :: midAxes H s ss

def applyAxes (f : AllPacket.Map) : List Int → AllPacket.Map
  | [] => f
  | p::ps => applyAxes (turn f p) ps

/-- Each setup axis has exactly the two original outer rays as preimages. -/
def clearMids (H : Int) (f : AllPacket.Map) : List Int → Prop
  | [] => True
  | p::ps => strict f p ∧ (∀ x, f x = p ↔ pair H (H-p) x) ∧ clearMids H (turn f p) ps

/-- Generalization to an arbitrary earlier set of peaks, with each new
radius adjoining its two fresh centers. -/
theorem mid_chain (p : Band H R U f A) (pos : 0 < R)
    (width : U < R) (six : R % 6 = 0)
    {rs : List Int} (space : spaced R rs) :
    clearMids H f (midAxes H R rs) ∧
    Band H (lastRadius R rs) U (applyAxes f (midAxes H R rs))
      (fun x => A x ∨ points H rs x) := by
  induction rs generalizing R f A with
  | nil =>
    have e : (fun x => A x ∨ points H [] x) = A := by
      funext x
      simp [points]
    rw [e]
    exact ⟨trivial,p⟩
  | cons s ss ih =>
    obtain ⟨gap,div,next⟩ := space
    obtain ⟨c,e,v⟩ := advance (M:=(R+s)/2) p pos width gap (by omega)
    obtain ⟨a,b⟩ := ih v (by omega) (by omega) div next
    have eq : (fun x => A x ∨ points H (s::ss) x) =
             (fun x => (A x ∨ pair H s x) ∨ points H ss x) := by
      funext x
      simp [points,or_assoc]
    rw [eq]
    simp only [midAxes, clearMids, applyAxes, lastRadius,
      show H-(H-(R+s)/2) = (R+s)/2 by omega]
    exact ⟨⟨c,e,a⟩,b⟩

/-- Original apex plus the full list of midpoint turns followed by
the final radius turn. -/
def apex (H R : Int) (rs : List Int) : AllPacket.Map :=
  turn (applyAxes (turn id H) (midAxes H R rs)) (H-lastRadius R rs)

theorem create (range : 0 ≤ U) (width : U < R) (six : R % 6 = 0)
    {rs : List Int} (space : spaced R rs) :
    strict id H ∧ clearMids H (turn id H) (midAxes H R rs) ∧
    strict (applyAxes (turn id H) (midAxes H R rs)) (H-lastRadius R rs) ∧
    (∀ x, applyAxes (turn id H) (midAxes H R rs) x = H-lastRadius R rs ↔
      points H (R::rs) x) ∧
    profile (apex H R rs) (points H (R::rs)) (H-lastRadius R rs) U := by
  obtain ⟨a,b⟩ := mid_chain (H:=H) (rootBand (by omega) width) (by omega) width six space
  have e : points H (R::rs) = (fun x => pair H R x ∨ points H rs x) := by
    funext x
    simp [points]
  rw [e]
  refine ⟨⟨⟨H,rfl⟩,?_⟩,a,b.clear,b.exactSites,b.arms⟩
  intro x _
  simp only [id_eq]
  omega

/-- Explicit material labels, as translates of binary subset sums. -/
def refined (H : Int) (rs ds : List Int) (x : Int) : Prop :=
  ∃ r ∈ rs, cube (H-r-ds.sum) ds x ∨ cube (H+r-ds.sum) ds x

theorem refined_eq (H : Int) (rs ds : List Int) :
    centers (points H rs) ds = refined H rs ds := by
  induction rs with
  | nil =>
    have empty (A : Sites) (v : ∀ x, ¬A x) (l : List Int) (x : Int) : ¬centers A l x := by
      induction l generalizing A with
      | nil => exact v x
      | cons d ds ih =>
        apply ih (extend A d)
        intro y
        simp only [extend]
        exact fun w => w.elim (v _) (v _)
    funext x
    apply propext
    have ne := empty (points H []) (by simp [points]) ds x
    simp [ne, refined]
  | cons r rs ih =>
    have e : points H (r::rs) =
        (fun x => (x = H-r ∨ x = H+r) ∨ points H rs x) := by
      funext x
      simp [points,pair]
    rw [e]
    funext x
    apply propext
    simp only [centers_union, cube_eq, ih]
    simp [refined]

/-- Nonempty radii. The k=0 case is exactly AllPacket.packet. -/
theorem radial_packet (H : Int) (rs ds ts : List Int)
    (radius : 0 ≤ t) (sep : separated t ds)
    (inc : increasing t 0 0 ts) (width : ds.sum + t < R)
    (six : R % 6 = 0) (space : spaced R rs) :
    strict id H ∧ clearMids H (turn id H) (midAxes H R rs) ∧
    strict (applyAxes (turn id H) (midAxes H R rs)) (H-lastRadius R rs) ∧
    (∀ x, applyAxes (turn id H) (midAxes H R rs) x = H-lastRadius R rs ↔ points H (R::rs) x) ∧
    setupStrict (apex H R rs) (H-lastRadius R rs) ds ∧
    delivered (setup (apex H R rs) (H-lastRadius R rs) ds)
      (refined H (R::rs) ds) (H-lastRadius R rs-ds.sum) ts := by
  have := sum_nonneg radius sep
  obtain ⟨s,m,c,e,p⟩ := create (H:=H) (by omega) width six space
  have live : ∃ x, points H (R::rs) x := ⟨H-R,R,by simp, .inl rfl⟩
  obtain ⟨ok,profile',ne,top⟩ := build radius sep p live (cap _ _)
  rw [refined_eq] at profile' ne
  refine ⟨s,m,c,e,ok,tail profile' ne ?_ (by decide) (by decide) inc⟩
  intro x
  simp only [Int.sub_zero]
  exact ⟨top x,fun _ => trivial,fun _ => trivial⟩

#print axioms advance
#print axioms create
#print axioms refined_eq
#print axioms radial_packet
end Crease.Credits.Peaks
