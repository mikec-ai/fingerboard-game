import PeaksGuard

/-!
A midpoint descent inside an arbitrary band. A provisional radius R is
replaced by a midpoint and a new provisional radius S. The untouched
depth below the midpoint is R+S. Keeping this sharper bound allows the
same fan as Study 019, with growth just above two instead of eight.
-/
namespace Crease.Entropy.Block
open AllPacket Crease.Credits.Peaks

def both (C : Sites) (rs : List Int) (x : Int) : Prop :=
  ∃ r ∈ rs, extend C r x

def intervals (U R : Int) : List Int → Prop
  | [] => True
  | S::ss => 2*R+U < S ∧ (R+S)%2 = 0 ∧ intervals U S ss

def joinAxes (H R : Int) (rs : List Int) :=
  midAxes H R rs ++ [H-lastRadius R rs]

def check (P : Sites) : Guard := fun _ _ x => P x

variable {H R S U M B W x t : Int} {f g : AllPacket.Map} {C A P : Sites} {rs : List Int}

theorem order (u : 0 ≤ U) (r : U < R) (iv : intervals U R rs) :
    R ≤ lastRadius R rs := by
  induction rs generalizing R with
  | nil => exact Int.le_refl _
  | cons s ss ih =>
    obtain ⟨gap,_,tail⟩ := iv
    exact Int.le_trans (show R ≤ s by omega) (ih (by omega) tail)

private theorem splitHeight (sg : safe f g H (H-B)) (pos : 0 ≤ t)
    (gap : 2*R+t ≤ S) (near : R+t ≤ M) (mid : 2*M = R+S) (old : B < M) :
    turn (turn g (H-M)) (H-S) x = H-S-t ↔
    turn g (H-R) x = H-R-t ∨ turn f (H-S) x = H-S-t := by
  have := sg x
  unfold turn
  omega

private structure Stage (f g : AllPacket.Map) (H R U : Int) (A : Sites) : Prop where
  unit : unitSlope g
  prev : ∃ B, 2*B ≤ 3*R ∧ safe f g H (H-B)
  clear : strict g (H-R)
  exactSites : ∀ x, g x = H-R ↔ A x
  arms : profile (turn g (H-R)) A (H-R) U

private theorem nextStage (p : Stage f g H R U A)
    (pf : profile f C H W) (ne : ∃ c, C c) (bound : S+U ≤ W)
    (pos : 0 ≤ U) (width : U < R) (gap : 2*R+U < S) (mid : 2*M = R+S) :
    strict g (H-M) ∧ (∀ x, g x = H-M ↔ extend C M x) ∧
    Stage f (turn g (H-M)) H S U (fun x => A x ∨ extend C S x) := by
  obtain ⟨B,small,sg⟩ := p.prev
  have sliceM := keep (t:=M) pf sg (by omega) (by omega) (by omega)
  have sliceS := keep (t:=S) pf sg (by omega) (by omega) (by omega)
  have armS : profile (turn f (H-S)) (extend C S) (H-S) U :=
    grow (fun y i a b => pf y i a (by omega)) (by omega)
  have level (x) :
      turn g (H-M) x = H-S ↔ g x = H-R ∨ g x = H-S := by
    unfold turn
    omega
  refine ⟨atSlice sliceM ne,fun x => (sliceM x).1,unit_turn p.unit _,?_,?_,?_,?_⟩
  · have b := lower (a:=H-M) sg (by omega) (by omega)
    rw [show 2*(H-M)-H=H-(R+S) by omega] at b
    exact ⟨R+S,by omega,fun x => ⟨Int.le_trans (b x).1 (by omega),(b x).2⟩⟩
  · obtain ⟨y,hy⟩ := p.clear.1
    refine ⟨⟨y,(level y).mpr (.inl hy)⟩,?_⟩
    intro z hz
    have l := p.unit (z-1)
    rw [show z-1+1=z by omega] at l
    have r := p.unit z
    rcases (level z).mp hz with h|h
    · have := p.clear.2 z h
      unfold turn at *
      omega
    · have := (atSlice sliceS ne).2 z h
      unfold turn at *
      omega
  · intro z
    rw [level,p.exactSites,(sliceS z).1]
    rfl
  · intro y v lo hi
    obtain ⟨a,l,r⟩ := p.arms y v lo hi
    obtain ⟨b,m,n⟩ := armS y v lo hi
    have spl (z t' : Int) (h : 0 ≤ t') (u : t' ≤ U + 1) :=
      splitHeight (M:=M) (S:=S) (x:=z) sg h (by omega) (by omega) mid (by omega)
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

def midway (R : Int) : List Int → Int → Prop
  | [], _ => False
  | s::ss, t => t=(R+s)/2 ∨ midway s ss t

private theorem chain (p : Stage f g H R U A)
    (pf : profile f C H W) (ne : ∃ c, C c)
    (pos : 0 ≤ U) (width : U < R) (iv : intervals U R rs)
    (bound : lastRadius R rs + U ≤ W)
    (ok : ∀ t, midway R rs t → ∀ x, extend C t x → P x) :
    legal (check P) g (midAxes H R rs) ∧
    Stage f (applyAxes g (midAxes H R rs)) H (lastRadius R rs) U
      (fun x => A x ∨ both C rs x) := by
  induction rs generalizing R g A with
  | nil =>
    have e : (fun x => A x ∨ both C [] x) = A := by funext x; simp [both]
    rw [e]
    exact ⟨trivial,p⟩
  | cons s ss ih =>
    obtain ⟨gap,div,next⟩ := iv
    have le := order pos (show U < s by omega) next
    simp only [lastRadius] at bound
    obtain ⟨c,e,v⟩ := nextStage (M:=(R+s)/2) (S:=s) p pf ne (by omega)
      pos width gap (by omega)
    obtain ⟨a,b⟩ := ih v (by omega) next bound (fun t h => ok t (.inr h))
    have eq : (fun x => A x ∨ both C (s::ss) x) =
             (fun x => (A x ∨ extend C s x) ∨ both C ss x) := by
      funext x
      simp [both,or_assoc]
    rw [eq]
    exact ⟨⟨c,fun z ez => ok _ (.inl rfl) z ((e z).mp ez),a⟩,b⟩

theorem join (unit : unitSlope f) (top : ∀ x, f x ≤ H)
    (pf : profile f C H W) (ne : ∃ c, C c)
    (pos : 0 ≤ U) (width : U < R) (iv : intervals U R rs)
    (bound : lastRadius R rs + U ≤ W)
    (ok : ∀ t, midway R rs t ∨ t ∈ R::rs → ∀ x, extend C t x → P x) :
    legal (check P) f (joinAxes H R rs) ∧
    profile (applyAxes f (joinAxes H R rs)) (both C (R::rs)) (H-lastRadius R rs) U ∧
    (∃ c, both C (R::rs) c) ∧
    (∀ x, applyAxes f (joinAxes H R rs) x ≤ H-lastRadius R rs) := by
  have le := order pos width iv
  have init : Stage f f H R U (extend C R) := by
    refine ⟨unit,⟨0,by omega,fun x => ⟨top x,fun _ => rfl, fun _ => rfl⟩⟩,
      atHeight pf ne (by omega) (by omega),fun x => (pf x R (by omega) (by omega)).1,
      grow (fun y i a b => pf y i a (by omega)) width⟩
  obtain ⟨a,b⟩ := chain init pf ne pos width iv bound (fun t h => ok t (.inl h))
  have e : (fun x => extend C R x ∨ both C rs x) = both C (R::rs) := by
    funext x
    simp [both]
  rw [e] at b
  rw [joinAxes,legal_append,run_append]
  obtain ⟨z,hz⟩ := b.clear.1
  refine ⟨⟨a,b.clear,?_,trivial⟩,b.arms,⟨z,(b.exactSites z).mp hz⟩,cap _ _⟩
  intro x hx
  obtain ⟨r,hr,ext⟩ := (b.exactSites x).mp hx
  exact ok r (.inr hr) x ext

theorem join_length (H R : Int) (rs : List Int) :
    (joinAxes H R rs).length = (R::rs).length := by
  have aux (R : Int) : (midAxes H R rs).length = rs.length := by
    induction rs generalizing R with
    | nil => rfl
    | cons s ss ih => simp [midAxes,ih]
  simp [joinAxes,aux]

#print axioms join
end Crease.Entropy.Block
