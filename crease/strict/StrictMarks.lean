import StrictWindows

/-!
# Count every off-grid mark of the actual suffix

A noncut new site must be the correct member of a mirror pair. Its
opposite-signed partner lies on the lattice and is also a noncut mark.
Thus at most half the whole clean-window allowance contributes to growth.
-/
namespace Crease.Strict
open Reset Lattice Transfer Universal Universal.Window
variable {h i r S : Int} {t : Turn} {ts : List Turn} {n : Nat}
  {goal : Goal} {ps : Program} {m old : Memory}

def off (r S i : Int) := decide ((i-r)%S ≠ 0)
def outside (r S : Int) (ps : Program) (i : Int) := off r S i && marked (play ps blank) i
def cuts (h r S : Int) (ps : Program) (i : Int) :=
  decide (i=h) || outside r S ps i || outside r S ps (twin h i)
def fresh (h r S : Int) (ps : Program) (m : Memory) (i : Int) :=
  kept m (cuts h r S ps) i && off r S i

theorem on_grid : ¬off r S i ↔ Grid r S i := by
  simp [off]
  constructor
  · intro e
    obtain ⟨z,p⟩ := Int.dvd_of_emod_eq_zero e
    exact ⟨z,by omega⟩
  · rintro ⟨z,rfl⟩
    rw [show r+S*z-r=S*z by omega,Int.mul_emod_right]

theorem cut_free (u : ¬cuts h r S ps i) :
    i ≠ h ∧ ¬ outside r S ps i ∧ ¬cuts h r S ps (twin h i) := by
  have e : twin h i ≠ h ↔ i ≠ h := by unfold twin; omega
  simp [cuts] at u
  simp [cuts,u,involution,e]

/-- The older memory may be arbitrary. Only final requests on the strip matter. -/
def Correct (n : Nat) (goal : Goal) (ps : Program) (m old : Memory) :=
  ∀ i : Int, 1 ≤ i → i ≤ (n:Int) → play ps (overlay m old) i = some (goal i)

theorem wrong_grid (safe : ∀ i, m i ≠ none → 1≤i ∧ i≤(n:Int))
    (done : Correct n goal ps m old) (clean : ¬cuts h r S ps i)
    {v : Bool} (ink : m i = some v) (wrong : v≠goal i) : Grid r S i := by
  obtain ⟨a,b⟩ := safe i (by simp [ink])
  have final := done i a b
  rw [last_write] at final
  apply on_grid.mp
  intro e
  have miss := (cut_free clean).2.1
  cases mark : play ps blank i with
  | none => simp [mark,overlay,ink,Option.or,wrong] at final
  | some c => exact miss (by simp [outside,e,marked,mark])

theorem reflect_grid (g : Grid r S (twin h i)) : Grid (2*h-r) S i := by
  obtain ⟨d,e⟩ := g
  unfold twin at e
  exact ⟨-d,by rw [Int.mul_neg]; omega⟩

theorem paint_of_suffix (align : Parity goal) (safe : Allowed n (t::ts))
    (done : Correct n goal ps (phase (t::ts)).ink old) (r S : Int) :
    Paint r (2*t.h-r) S goal (cuts t.h r S ps) (phase (t::ts)).ink := by
  intro i v clean ink
  split
  · rename_i eq
    obtain ⟨ne,_,mirror⟩ := cut_free clean
    have pair := (paired t ts).2 i ne
    rw [ink] at pair
    have same := align (twin t.h i) i (by unfold twin; omega)
    exact reflect_grid (wrong_grid safe done mirror (v:=!v) pair
      (by rw [same,← eq]; cases v <;> decide))
  · exact wrong_grid safe done clean ink (by assumption)

theorem cut_count (h r S : Int) (safeE : ∀ i, outside r S ps i → 1≤i ∧ i≤(n:Int)) :
    (sites n).countP (cuts h r S ps) ≤ 2*(sites n).countP (outside r S ps)+1 := by
  let E := outside r S ps
  let F := fun i => E (twin h i)
  have outer := union_bound (sites n) (p:=cuts h r S ps)
    (q:=fun i => decide (i=h) || E i) (r:=F) (by intro i; simp [cuts,E,F])
  have inner := union_bound (sites n) (p:=fun i => decide (i=h) || E i)
    (q:=fun i => decide (i=h)) (r:=E) (by intro i; simp)
  have axis := one_site (sites_unique n) h
  -- The mirror of an arbitrary sample point can be outside the strip.
  -- Here the cut set will be restricted to in-range exterior marks.
  have bound : (sites n).countP F ≤ (sites n).countP E := by
    apply inject_count (twin h) (by unfold twin; intros; omega) (sites_unique n)
    intro i mem e
    exact ⟨by apply mem_sites.mpr; exact safeE _ e,e⟩
  change _ ≤ 2*(sites n).countP E + 1
  omega

theorem safe_outside (legal : Legal n ps) (r S : Int) :
    ∀ i, outside r S ps i → 1≤i ∧ i≤(n:Int) := by
  intro i e
  have hit : Hit ps i := by
    simpa [outside,marked,Option.isSome_iff_ne_none,Hit] using
      (show marked (play ps blank) i from by simp [outside] at e; exact e.2)
  clear e
  induction ps with
  | nil => exact (hit rfl).elim
  | cons ts ps ih =>
    rcases (hit_append (p:=[ts]) (q:=ps) (i:=i)).mp hit with u|v
    · apply legal ts (by simp) i
      intro eq
      exact u (by simp [play,overlay,blank,eq,Option.or])
    · exact ih (fun t e => legal t (by simp [e])) v

theorem fresh_pair (align : Parity goal) (safe : Allowed n (t::ts))
    (done : Correct n goal ps (phase (t::ts)).ink old)
    (new : fresh t.h r S ps (phase (t::ts)).ink i) :
    kept (phase (t::ts)).ink (cuts t.h r S ps) (twin t.h i) ∧ ¬off r S (twin t.h i) := by
  simp only [fresh,kept,marked,Bool.and_eq_true,Bool.not_eq_true',Option.isSome_iff_ne_none] at new
  obtain ⟨⟨ink,clean⟩,u⟩ := new
  have no : ¬ cuts t.h r S ps i := by simp [clean]
  obtain ⟨ne,_,mirror⟩ := cut_free no
  have pair := (paired t ts).2 i ne
  have same := align (twin t.h i) i (by unfold twin; omega)
  cases e : (phase (t::ts)).ink i with
  | none => contradiction
  | some v =>
    have correct : v=goal i := by
      apply Classical.byContradiction
      intro wrong
      exact (on_grid.mpr (wrong_grid safe done no e wrong)) u
    rw [e] at pair
    refine ⟨by simp [kept,marked,pair,mirror],?_⟩
    exact on_grid.mpr (wrong_grid safe done mirror (v:=!v) pair
      (by rw [same,← correct]; cases v <;> decide))

theorem half (align : Parity goal) (safe : Allowed n (t::ts))
    (done : Correct n goal ps (phase (t::ts)).ink old) (r S : Int) :
    2*(sites n).countP (fresh t.h r S ps (phase (t::ts)).ink) ≤
    (sites n).countP (kept (phase (t::ts)).ink (cuts t.h r S ps)) := by
  let F := fresh t.h r S ps (phase (t::ts)).ink
  let K := kept (phase (t::ts)).ink (cuts t.h r S ps)
  let G := fun i => K i && !off r S i
  have split : (sites n).countP K = (sites n).countP F + (sites n).countP G := by
    apply Reset.partition
    · intro i; unfold G F fresh K; cases off r S i <;> simp
    · intro i; simp [F,fresh,G]; intros; simp_all
  have inject : (sites n).countP F ≤ (sites n).countP G := by
    apply inject_count (twin t.h) (by unfold twin; intros; omega) (sites_unique _)
    intro i _ m
    have h := fresh_pair align safe done m
    have hit := h.1
    simp [kept,marked,Option.isSome_iff_ne_none] at hit
    exact ⟨mem_sites.mpr (safe _ hit.1),by simp [G,K,h.1,h.2]⟩
  change 2*(sites n).countP F ≤ (sites n).countP K
  omega

theorem growth (legal : Legal n ps) (t : Turn) (ts : List Turn) (r S : Int) :
    (sites n).countP (outside r S ((t::ts)::ps)) ≤
    2*(sites n).countP (outside r S ps)+1+
       (sites n).countP (fresh t.h r S ps (phase (t::ts)).ink) := by
  let E := outside r S ps
  let F := fresh t.h r S ps (phase (t::ts)).ink
  let K := cuts t.h r S ps
  let P := outside r S ((t::ts)::ps)
  have a := union_bound (sites n) (p:=P) (q:=K) (r:=F) (by
    intro i h
    by_cases cut : K i
    · exact Or.inl cut
    right
    have miss := (cut_free cut).2.1
    have e : off r S i := by simp [P,outside] at h; exact h.1
    have blankOld : play ps blank i = none := by
      cases o : play ps blank i with
      | none => rfl
      | some v => exact (miss (by simp [outside,e,marked,o])).elim
    have write : (phase (t::ts)).ink i ≠ none := by
      intro eq
      unfold P outside marked at h
      rw [play,last_write ps,blankOld,overlay,eq] at h
      simp [blank,Option.or] at h
    simp [F,fresh,kept,e,marked,Option.isSome_iff_ne_none,write]
    exact Bool.eq_false_iff.mpr cut)
  have b : (sites n).countP K ≤ 2*(sites n).countP E + 1 :=
    cut_count t.h r S (safe_outside legal r S)
  exact Nat.le_trans a (Nat.add_le_add_right b _)

#print axioms paint_of_suffix
#print axioms cut_count
#print axioms fresh_pair
#print axioms half
#print axioms growth
end Crease.Strict
