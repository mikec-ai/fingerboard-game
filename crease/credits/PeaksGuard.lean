import Peaks

/-!
Strict geometry and label guards for an entire symmetric packet.
`run` and `legal` use actual world axes. The depth bound on every
axis protects both exterior rays, without scanning any site interval.
-/
namespace Crease.Credits.Peaks
open AllPacket

abbrev Guard := AllPacket.Map → Int → Int → Prop

def legal (P : Guard) (f : AllPacket.Map) : List Int → Prop
  | [] => True
  | h::hs => strict f h ∧ (∀ x, f x = h → P f h x) ∧ legal P (turn f h) hs

def plain : Guard := fun _ _ _ => True

/-- All sites of a setup touch the deferred residue, independently of sense. -/
def deferred (lo hi : Int) : Guard :=
  fun _ _ x => lo ≤ x ∧ x ≤ hi ∧ x % 3 = 1

/-- Before optional mirroring, m is the offset residue, 2 or 1. -/
def assigned (lo hi m : Int) : Guard :=
  fun f h x => lo ≤ x ∧ x ≤ hi ∧
    ((cross f x h 1 ∧ (x+m)%3=1) ∨ (cross f x h (-1) ∧ (x-m)%3=1))

def binaryAxes (h : Int) : List Int → List Int
  | [] => []
  | d::ds => (h-d) :: binaryAxes (h-d) ds

def prepAxes (H R : Int) (rs ds : List Int) :=
  [H] ++ midAxes H R rs ++ [H-lastRadius R rs] ++ binaryAxes (H-lastRadius R rs) ds

def tailAxes (H R : Int) (rs ds ts : List Int) :=
  ts.map fun t => H-lastRadius R rs-ds.sum-t

theorem run_append (f : AllPacket.Map) (as bs : List Int) :
    applyAxes f (as++bs) = applyAxes (applyAxes f as) bs := by
  induction as generalizing f with
  | nil => rfl
  | cons a as ih => exact ih (turn f a)

theorem legal_append (P : Guard) (f : AllPacket.Map) (as bs : List Int) :
    legal P f (as++bs) ↔ legal P f as ∧ legal P (applyAxes f as) bs := by
  induction as generalizing f with
  | nil => simp [legal,applyAxes]
  | cons a as ih =>
    simp only [List.cons_append,legal,ih,applyAxes,and_assoc]

theorem axes_run (f : AllPacket.Map) (h : Int) (ds : List Int) :
    applyAxes f (binaryAxes h ds) = setup f h ds := by
  induction ds generalizing f h with
  | nil => rfl
  | cons d ds ih => exact ih (turn f (h-d)) (h-d)

theorem prep_run (H R : Int) (rs ds : List Int) :
    applyAxes id (prepAxes H R rs ds) = setup (apex H R rs) (H-lastRadius R rs) ds := by
  simp only [prepAxes,run_append,applyAxes,axes_run,apex]

theorem binary_ok {f : AllPacket.Map} {h : Int} {ds : List Int}
    (p : setupStrict f h ds) : legal plain f (binaryAxes h ds) := by
  induction ds generalizing f h with
  | nil => trivial
  | cons d ds ih => exact ⟨p.1, fun _ _ => trivial, ih p.2⟩

private theorem mid_ok {H : Int} {f : AllPacket.Map} {ps : List Int}
    (p : clearMids H f ps) : legal plain f ps := by
  induction ps generalizing f with
  | nil => trivial
  | cons d ds ih => exact ⟨p.1, fun _ _ => trivial, ih p.2.2⟩

def exterior (H lo : Int) (f : AllPacket.Map) : Prop :=
  ∀ x, x < lo ∨ 2*H-lo < x → f x < lo

private theorem exterior_turn {H lo h : Int} {f : AllPacket.Map}
    (e : exterior H lo f) : exterior H lo (turn f h) := by
  intro x edge
  have := e x edge
  unfold turn
  omega

theorem start_exterior {H lo : Int} : exterior H lo (turn id H) := by
  intro x edge
  simp only [turn,id_eq]
  omega

theorem outside_setup {H lo : Int} {f : AllPacket.Map} {hs : List Int}
    (e : exterior H lo f) (c : ∀ x, f x % 3 = 1 → x % 3 = 1)
    (p : legal plain f hs) (g : ∀ h ∈ hs, lo ≤ h ∧ h % 3 = 1) :
    legal (deferred lo (2*H-lo)) f hs ∧ exterior H lo (applyAxes f hs) := by
  induction hs generalizing f with
  | nil => exact ⟨trivial,e⟩
  | cons h hs ih =>
    have a := g h (by simp)
    have c' : ∀ x, turn f h x % 3 = 1 → x % 3 = 1 := by
      intro x z
      apply c
      unfold turn at z
      omega
    obtain ⟨valid,edge⟩ := ih (exterior_turn e) c' p.2.2 (fun b hb => g b (by simp [hb]))
    refine ⟨⟨p.1,?_,valid⟩,edge⟩
    intro x eq
    have ext := e x
    exact ⟨by omega,by omega,c x (by omega)⟩

theorem tail_ok {H lo m h prev step T : Int} {C : Sites}
    {f : AllPacket.Map} {ts : List Int}
    (e : exterior H lo f) (c : ∀ x, C x → x % 3 = 1)
    (p : delivered f C h ts) (range : lo ≤ h-T) (inc : increasing T prev step ts)
    (res : ∀ t ∈ ts, t % 3 = m) :
    legal (assigned lo (2*H-lo) m) f (ts.map fun t => h-t) := by
  induction ts generalizing f prev step with
  | nil => trivial
  | cons t ts ih =>
    have g : t ≤ T := inc.2.1
    have q := res t (by simp)
    refine ⟨p.1,?_,ih (exterior_turn e) p.2.2 inc.2.2 (fun y hy => res y (by simp [hy]))⟩
    intro x eq
    change f x = h-t at eq
    have ext := e x
    refine ⟨by omega,by omega,?_⟩
    obtain ⟨z,v,w⟩ := p.2.1 x
    rcases z.mp eq with y | y
    · have := c _ y
      exact .inl ⟨v y,by omega⟩
    · have := c _ y
      exact .inr ⟨w y,by omega⟩

private theorem radius_order {R : Int} {rs : List Int}
    (pos : 0 < R) (space : spaced R rs) : R ≤ lastRadius R rs := by
  induction rs generalizing R with
  | nil => exact Int.le_refl _
  | cons s ss ih =>
    have := space.1
    exact Int.le_trans (show R ≤ s by omega) (ih (by omega) space.2.2)

private theorem mid_guard {H R : Int} {rs : List Int}
    (hc : H % 3 = 1) (pos : 0 < R) (six : R % 6 = 0) (space : spaced R rs) :
    lastRadius R rs % 6 = 0 ∧
    ∀ h ∈ midAxes H R rs, H-lastRadius R rs ≤ h ∧ h % 3 = 1 := by
  induction rs generalizing R with
  | nil => simp [lastRadius,midAxes,six]
  | cons s ss ih =>
    obtain ⟨g,d,more⟩ := space
    have ps : 0 < s := by omega
    have next := ih ps d more
    have arr := radius_order ps more
    refine ⟨next.1,?_⟩
    intro h hh
    simp only [midAxes,List.mem_cons] at hh
    rcases hh with rfl|h'
    · simp only [lastRadius]
      omega
    · exact next.2 h h'

theorem binary_guard {h T : Int} {ds : List Int}
    (hc : h % 3 = 1) (nn : 0 ≤ T) (sep : separated T ds)
    (res : ∀ d ∈ ds, d % 3 = 0) :
    ds.sum % 3 = 0 ∧ ∀ a ∈ binaryAxes h ds, h-ds.sum ≤ a ∧ a % 3 = 1 := by
  induction ds generalizing h with
  | nil => simp [binaryAxes]
  | cons d ds ih =>
    have div := res d (by simp)
    have next := ih (h:=h-d) (by omega) sep.2 (fun a ha => res a (by simp [ha]))
    have := next.1
    have nz := sum_nonneg nn sep.2
    rw [List.sum_cons]
    refine ⟨by omega,?_⟩
    intro a ha
    simp only [binaryAxes,List.mem_cons] at ha
    rcases ha with rfl|ha
    · omega
    · have := next.2 a ha
      omega


theorem sum_div {ds : List Int}
    (res : ∀ d ∈ ds, d % 3 = 0) : ds.sum % 3 = 0 := by
  induction ds with
  | nil => simp
  | cons d ds ih =>
    have := res d (by simp)
    have := ih (fun a ha => res a (by simp [ha]))
    rw [List.sum_cons]
    omega

theorem cube_div {h x : Int} {ds : List Int}
    (hc : h % 3 = 1) (res : ∀ d ∈ ds, d % 3 = 0) (p : cube h ds x) :
    x % 3 = 1 := by
  induction ds generalizing h with
  | nil => exact (show x=h from p) ▸ hc
  | cons d ds ih =>
    have := res d (by simp)
    have rs : ∀ a ∈ ds, a % 3 = 0 := fun a ha => res a (by simp [ha])
    rcases p with p|p
    · exact ih hc rs p
    · exact ih (h:=h+2*d) (by omega) rs p

private theorem radii_div {R : Int} {rs : List Int}
    (six : R % 6 = 0) (space : spaced R rs) : ∀ s ∈ R::rs, s % 6 = 0 := by
  induction rs generalizing R with
  | nil => simpa using six
  | cons s ss ih =>
    intro x hx
    rcases List.mem_cons.mp hx with rfl | q
    · exact six
    · exact ih space.2.1 space.2.2 x q

private theorem refined_div {H R : Int} {rs ds : List Int}
    (hc : H % 3 = 1) (six : R % 6 = 0) (space : spaced R rs)
    (res : ∀ d ∈ ds, d % 3 = 0) : ∀ x, refined H (R::rs) ds x → x % 3 = 1 := by
  intro x p
  obtain ⟨r,hr,q⟩ := p
  have := radii_div six space r hr
  have := sum_div res
  rcases q with q|q
  · exact cube_div (h:=H-r-ds.sum) (by omega) res q
  · exact cube_div (h:=H+r-ds.sum) (by omega) res q

private theorem mid_length (H R : Int) (rs : List Int) :
    (midAxes H R rs).length = rs.length := by
  induction rs generalizing R with
  | nil => rfl
  | cons s ss ih => simp [midAxes,ih]

theorem binary_length (h : Int) (ds : List Int) :
    (binaryAxes h ds).length = ds.length := by
  induction ds generalizing h with
  | nil => rfl
  | cons d ds ih => simp [binaryAxes,ih]

theorem phase_length (H R : Int) (rs ds ts : List Int) :
    (prepAxes H R rs ds ++ tailAxes H R rs ds ts).length =
      1 + (R::rs).length + ds.length + ts.length := by
  simp only [prepAxes,tailAxes,List.length_append,List.length_cons,
    List.length_nil,List.length_map,mid_length,binary_length]
  omega

/-- Any material site outside the symmetric guard is untouched. Every
crossing before the tail is confined to the deferred residue. -/
theorem guarded {H R T m : Int} {rs ds ts : List Int}
    (hc : H % 3 = 1) (radius : 0 ≤ T) (sep : separated T ds)
    (inc : increasing T 0 0 ts) (width : ds.sum + T < R)
    (six : R % 6 = 0) (space : spaced R rs)
    (step : ∀ d ∈ ds, d % 3 = 0) (terms : ∀ t ∈ ts, t % 3 = m) :
    let lo := H-lastRadius R rs-ds.sum-T
    let hi := H+lastRadius R rs+ds.sum+T
    legal (deferred lo hi) id (prepAxes H R rs ds) ∧
    legal (assigned lo hi m) (applyAxes id (prepAxes H R rs ds)) (tailAxes H R rs ds ts) := by
  intro lo hi
  obtain ⟨ap,mids,fin,_,binary,tail⟩ := radial_packet H rs ds ts radius sep inc width six space
  have d0 := sum_nonneg radius sep
  have pos : 0 < R := by omega
  have ge := radius_order pos space
  obtain ⟨last,middle⟩ := mid_guard hc pos six space
  have lastc : (H-lastRadius R rs)%3 = 1 := by omega
  obtain ⟨_,binaryRange⟩ := binary_guard lastc radius sep step
  let axes := midAxes H R rs ++ [H-lastRadius R rs] ++ binaryAxes (H-lastRadius R rs) ds
  have all : legal plain (turn id H) axes := by
    simp only [axes, legal_append,run_append,applyAxes,legal]
    exact ⟨⟨mid_ok mids,fin,fun _ _ => trivial,trivial⟩,binary_ok binary⟩
  have ranges : ∀ h ∈ axes, lo ≤ h ∧ h % 3 = 1 := by
    intro h hh
    simp only [axes,List.mem_append,List.mem_singleton] at hh
    rcases hh with (a|a)|a
    · have := middle h a
      unfold lo
      omega
    · unfold lo
      omega
    · have := binaryRange h a
      unfold lo
      omega
  have residue : ∀ x, turn id H x % 3 = 1 → x % 3 = 1 := by
    intro x
    simp only [turn,id_eq]
    omega
  obtain ⟨good,e⟩ := outside_setup (H:=H) start_exterior residue all ranges
  rw [show hi = 2*H-lo by unfold hi lo; omega]
  have prep : prepAxes H R rs ds = H :: axes := by simp [prepAxes,axes]
  constructor
  · rw [prep]
    refine ⟨ap,?_,good⟩
    intro x eq
    simp only [id_eq] at eq
    unfold deferred lo
    omega
  · have e' : exterior H lo (applyAxes id (prepAxes H R rs ds)) := by
      rw [prep]
      exact e
    rw [prep_run] at e' ⊢
    exact tail_ok e' (refined_div hc six space step) tail (Int.le_refl _) inc terms

#print axioms phase_length
#print axioms guarded
end Crease.Credits.Peaks
