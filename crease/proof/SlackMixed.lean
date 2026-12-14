import SlackSearch

/-!
# Exact mixed-sign projection

A live mark has two possible senses. Project a flap by intersecting
the allowed set on each stationary mark with the complement of that on
its partner. An empty intersection is a conflict. The solver below is
a pure reference, independent of any in-place rollback strategy.
-/
namespace Crease.Slack
open Crease.Mixed Crease.Ordinal

abbrev Allowed := Nat → Bool → Bool

def Honors (A : Allowed) (s : Nat → Bool) (x y : Nat) : Prop :=
  ∀ i, x < i → i < y → A i (s i) = true

def live (A : Allowed) (x y : Nat) : Bool :=
  (List.range y).all fun i => decide (i ≤ x) || A i false || A i true

def project (A : Allowed) (h d : Nat) : Allowed := fun i b =>
  A i b && (decide (i ≤ h-d ∨ h+d ≤ i) || A (2*h-i) (!b))

def geometry (g : Nat → Nat) (h d : Nat) (left : Bool) : Bool :=
  ((List.range d).all fun j => decide (j=0 ∨ g (h-j) = g (h+j-1))) &&
  decide (if left then g (h-d) ≤ g (h+d-1) else g (h+d-1) ≤ g (h-d))

def Opp (s : Nat → Bool) (h d : Nat) : Prop :=
  ∀ j, 0 < j → j < d → s (h-j) ≠ s (h+j)

variable {s t : Nat → Bool} {w : Nat → Nat} {A : Allowed}
  {x y h v k d n i : Nat} {left : Bool}

private theorem allowed (ok : live A x y = true) (xi : x < i) (iy : i < y) :
    ∃ b, A i b = true := by
  have one := List.all_eq_true.mp ok i (List.mem_range.mpr iy)
  simp only [Bool.or_eq_true, decide_eq_true_eq] at one
  rcases one with (bad | no) | yes
  · omega
  · exact ⟨false, no⟩
  · exact ⟨true, yes⟩

private theorem Honors.live (ok : Honors A s x y) : live A x y = true := by
  apply List.all_eq_true.mpr
  intro i mem
  simp only [Bool.or_eq_true, decide_eq_true_eq]
  by_cases ix : i ≤ x
  · exact Or.inl (Or.inl ix)
  have mark := ok i (by omega) (List.mem_range.mp mem)
  cases e : s i <;> rw [e] at mark
  · exact Or.inl (Or.inr mark)
  · exact Or.inr mark

private theorem fit_iff (pos : 0 < d) (dh : d ≤ h) (bound : h+d ≤ n) :
    d ≤ extent w s n h left ↔ geometry w h d left = true ∧ Opp s h d := by
  rw [extent_iff pos]
  simp only [passes, inside, geometry, Opp, Bool.and_eq_true, List.all_eq_true,
    List.mem_range, Bool.or_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨⟨_, all⟩, edge⟩
    refine ⟨⟨?_, edge⟩, ?_⟩
    · intro j jd
      exact (all j jd).imp_right And.left
    · intro j jp jd
      exact ((all j jd).resolve_left (by omega)).2
  · rintro ⟨⟨eq, edge⟩, opp⟩
    refine ⟨⟨⟨pos,dh,bound⟩, ?_⟩,edge⟩
    intro j jd
    by_cases base : j = 0
    · exact Or.inl base
    exact Or.inr ⟨(eq j jd).resolve_left base, opp j (by omega) jd⟩

private theorem fit_congr (pos : 0 < d) (start : x+d ≤ h) (stop : h+d ≤ y)
    (yn : y ≤ n) (same : ∀ i, x < i → i < y → s i = t i) :
    (d ≤ extent w s n h left) ↔ (d ≤ extent w t n h left) := by
  rw [fit_iff pos (by omega) (by omega), fit_iff pos (by omega) (by omega)]
  refine and_congr_right fun _ => ?_
  unfold Opp
  apply forall_congr'
  intro j
  refine imp_congr_right fun jp => imp_congr_right fun jd => ?_
  rw [same (h-j) (by omega) (by omega), same (h+j) (by omega) (by omega)]

-- Although the extents were computed for the full label word, a local
-- budget query only depends on signs strictly between its two cuts.
theorem search_congr (xy : x < y) (yn : y ≤ n) (same : ∀ i, x < i → i < y → s i = t i)
    (ok : search w s n x y k = true) : search w t n x y k = true := by
  induction k generalizing x y with
  | zero => exact ok
  | succ k ih =>
    simp only [search, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      List.any_eq_true, mem_band] at ok ⊢
    rcases ok with done | ⟨v, band, choice⟩
    · exact Or.inl done
    refine Or.inr ⟨v, band, ?_⟩
    obtain ⟨_, _, _⟩ := band
    rcases choice with ⟨⟨pref, fits⟩, tail⟩ | ⟨⟨pref, fits⟩, tail⟩
    · refine Or.inl ⟨⟨pref, ?_⟩, ih (by omega) yn ?_ tail⟩
      · exact (fit_congr (by omega) (by omega) (by omega) yn same).mp fits
      · intro i _ _
        exact same i (by omega) (by omega)
    · refine Or.inr ⟨⟨pref, ?_⟩, ih (by omega) (by omega) ?_ tail⟩
      · exact (fit_congr (by omega) (by omega) (by omega) yn same).mp fits
      · intro i _ _
        exact same i (by omega) (by omega)

private theorem Honors.forward (ok : Honors A s x y) (opp : Opp s h d)
    (start : x+d ≤ h) (stop : h+d ≤ y) {a c : Nat}
    (xa : x ≤ a) (cy : c ≤ y) (edge : h = a ∨ h = c) :
    Honors (project A h d) s a c := by
  intro i ai ic
  simp only [project, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  refine ⟨ok i (by omega) (by omega), ?_⟩
  by_cases outside : i ≤ h-d ∨ h+d ≤ i
  · exact Or.inl outside
  have mate : s (2*h-i) ≠ s i := by
    rcases edge with eq | eq
    · have pair := opp (i-h) (by omega) (by omega)
      rwa [show h-(i-h) = 2*h-i by omega, show h+(i-h) = i by omega] at pair
    · have pair := Ne.symm (opp (h-i) (by omega) (by omega))
      rwa [show h-(h-i) = i by omega, show h+(h-i) = 2*h-i by omega] at pair
  rw [← Bool.eq_not_of_ne mate]
  exact Or.inr (ok _ (by omega) (by omega))

-- A child solution fixes the partner of each lost mark. Restore that
-- mark with the opposite sign and choose any allowed sign at the hinge.
private theorem restoreL (xh : x < h) (room : 2*h ≤ x+y) (possible : live A x y = true)
    (child : Honors (project A h (h-x)) t h y) :
    ∃ s, Honors A s x y ∧ Opp s h (h-x) ∧ ∀ i, h < i → i < y → t i = s i := by
  obtain ⟨b, allowedH⟩ := allowed possible xh (by omega)
  let s := fun i => if i < h then !t (2*h-i) else if i = h then b else t i
  refine ⟨s, ?_, ?_, ?_⟩
  · intro i xi iy
    by_cases ih : i < h
    · have pair := child (2*h-i) (by omega) (by omega)
      simp only [project, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at pair
      have partner := pair.2.resolve_left (by omega)
      rw [show 2*h-(2*h-i) = i by omega] at partner
      simpa [s,ih] using partner
    by_cases eq : i = h
    · subst i
      simpa [s] using allowedH
    · have pair := child i (by omega) iy
      simpa [s,ih,eq] using (Bool.and_eq_true_iff.mp pair).1
  · intro j pos jd
    simp [s, show h-j < h by omega, show ¬ h+j < h by omega, show h+j ≠ h by omega,
      show 2*h-(h-j) = h+j by omega]
  · intro i hi iy
    simp [s,show ¬ i < h by omega, show i ≠ h by omega]

private theorem restoreR (hy : h < y) (room : x+y ≤ 2*h) (possible : live A x y = true)
    (child : Honors (project A h (y-h)) t x h) :
    ∃ s, Honors A s x y ∧ Opp s h (y-h) ∧ ∀ i, x < i → i < h → t i = s i := by
  obtain ⟨b, allowedH⟩ := allowed possible (show x < h by omega) hy
  let s := fun i => if h < i then !t (2*h-i) else if i = h then b else t i
  refine ⟨s, ?_, ?_, ?_⟩
  · intro i xi iy
    by_cases hi : h < i
    · have pair := child (2*h-i) (by omega) (by omega)
      simp only [project, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at pair
      have partner := pair.2.resolve_left (by omega)
      rw [show 2*h-(2*h-i) = i by omega] at partner
      simpa [s,hi] using partner
    by_cases eq : i = h
    · subst i
      simpa [s] using allowedH
    · have pair := child i xi (by omega)
      simpa [s,hi,eq] using (Bool.and_eq_true_iff.mp pair).1
  · intro j pos jd
    simp [s,show h < h+j by omega, show ¬ h < h-j by omega, show h-j ≠ h by omega,
      show 2*h-(h+j) = h-j by omega]
  · intro i xi ih
    simp [s,show ¬ h < i by omega, show i ≠ h by omega]

-- Live tests reject an empty intersection before considering the next
-- hinge. The pure projection functions create no mutable state.
def mixed (g : Nat → Nat) (x y : Nat) (A : Allowed) : Nat → Bool
  | 0 => decide (y = x+1)
  | k+1 => live A x y && (decide (y = x+1) || (band (y-x) k).any fun v =>
    (decide (y-v ≠ x+v ∨ g x ≤ g (y-1)) &&
      geometry g (y-v) (y-v-x) true &&
      mixed g (y-v) y (project A (y-v) (y-v-x)) k) ||
    (decide (y-v ≠ x+v ∨ g (y-1) < g x) &&
      geometry g (x+v) (y-(x+v)) false &&
      mixed g x (x+v) (project A (x+v) (y-(x+v))) k))

-- An extension witnesses the entire recursive search, rather than
-- allowing a different choice for the same mark at different depths.
theorem projection_iff (xy : x < y) (yn : y ≤ n) :
    mixed w x y A k = true ↔ ∃ s, Honors A s x y ∧ search w s n x y k = true := by
  induction k generalizing x y A with
  | zero =>
    simp only [mixed, search, decide_eq_true_eq]
    exact ⟨fun eq => ⟨fun _ => false, fun i xi iy => by omega, eq⟩, fun ⟨_, _, eq⟩ => eq⟩
  | succ k ih =>
    simp only [mixed, search, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      List.any_eq_true, mem_band]
    constructor
    · rintro ⟨alive, done | ⟨v, fits, choice⟩⟩
      · exact ⟨fun _ => false, fun i xi iy => by omega, Or.inl done⟩
      obtain ⟨shrink, room, cap⟩ := fits
      rcases choice with ⟨⟨pref, geo⟩, tail⟩ | ⟨⟨pref, geo⟩, tail⟩
      · obtain ⟨t, child, run⟩ := (ih (by omega) yn).mp tail
        obtain ⟨s, ok, opp, same⟩ := restoreL (by omega) (by omega) alive child
        refine ⟨s, ok, Or.inr ⟨v, ⟨shrink, room, cap⟩, Or.inl ⟨⟨pref, ?_⟩, ?_⟩⟩⟩
        · exact (fit_iff (by omega) (by omega) (by omega)).mpr ⟨geo, opp⟩
        · exact search_congr (by omega) yn same run
      · obtain ⟨t, child, run⟩ := (ih (by omega) (by omega)).mp tail
        obtain ⟨s, ok, opp, same⟩ := restoreR (by omega) (by omega) alive child
        refine ⟨s, ok, Or.inr ⟨v, ⟨shrink, room, cap⟩, Or.inr ⟨⟨pref, ?_⟩, ?_⟩⟩⟩
        · exact (fit_iff (by omega) (by omega) (by omega)).mpr ⟨geo, opp⟩
        · exact search_congr (by omega) (by omega) same run
    · rintro ⟨s, ok, answer⟩
      refine ⟨ok.live, ?_⟩
      rcases answer with done | ⟨v, fits, choice⟩
      · exact Or.inl done
      refine Or.inr ⟨v, fits, ?_⟩
      obtain ⟨shrink, room, cap⟩ := fits
      rcases choice with ⟨⟨pref, limit⟩, run⟩ | ⟨⟨pref, limit⟩, run⟩
      · obtain ⟨geo, opp⟩ := (fit_iff (by omega) (by omega) (by omega)).mp limit
        refine Or.inl ⟨⟨pref, geo⟩, (ih (by omega) yn).mpr ⟨s, ?_, run⟩⟩
        exact ok.forward opp (by omega) (by omega) (by omega) (by omega) (Or.inl rfl)
      · obtain ⟨geo, opp⟩ := (fit_iff (by omega) (by omega) (by omega)).mp limit
        refine Or.inr ⟨⟨pref, geo⟩, (ih (by omega) (by omega)).mpr ⟨s, ?_, run⟩⟩
        exact ok.forward opp (by omega) (by omega) (by omega) (by omega) (Or.inr rfl)

-- Convert between signs indexed by panel boundaries in the executable
-- solver and signs on physical coordinates in the reduced history.
variable {p : Strip} {pins : Marks}

def demands (p : Strip) (pins : Marks) : Allowed := fun i b =>
  decide ((pins (p.P i)).getD b = b)

private theorem lift_signs (p : Strip) (s : Nat → Bool) : ∃ f, f ∘ p.P = s := by
  classical
  let f := fun u => if ex : ∃ i, p.P i = u then s (Classical.choose ex) else false
  refine ⟨f, ?_⟩
  funext i
  have yes : ∃ j, p.P j = p.P i := ⟨i,rfl⟩
  have eq := Classical.choose_spec yes
  have lt : ¬ Classical.choose yes < i := fun lt => Nat.ne_of_lt (p.inc lt) eq
  have gt : ¬ i < Classical.choose yes := fun gt => Nat.ne_of_lt (p.inc gt) eq.symm
  simp [f, yes, show Classical.choose yes = i by omega]

private theorem honors_iff (yn : y ≤ p.n) :
    Honors (demands p pins) (s ∘ p.P) x y ↔ Agrees p.m pins s (p.P x) (p.P y) := by
  constructor
  · intro ok u xu uy mark b fixed
    obtain ⟨i, rfl⟩ := p.indexed mark
    have := ok i (before xu) (before uy)
    symm
    simpa [demands, fixed] using this
  · intro ok i xi iy
    have forced := ok (p.P i) (p.inc xi) (p.inc iy) (p.mark (by omega) (by omega))
    cases e : pins (p.P i) with
    | none => simp [demands,e]
    | some b => simp [demands,e,forced b e]

theorem mixed_budget_iff (xy : x < y) (yn : y ≤ p.n) :
    mixed (gap p) x y (demands p pins) k = true ↔
    ∃ s ms, Agrees p.m pins s (p.P x) (p.P y) ∧ History p.m s (p.P x) (p.P y) ms ∧
      ms.length ≤ k := by
  rw [projection_iff xy yn]
  constructor
  · rintro ⟨word, ok, answer⟩
    obtain ⟨s, rfl⟩ := lift_signs p word
    obtain ⟨ms, run, size⟩ := (budget_iff (p:={p with s:=s}) xy yn).mp answer
    exact ⟨s, ms, (honors_iff yn).mp ok, run, size⟩
  · rintro ⟨s, ms, pins, run, size⟩
    exact ⟨s ∘ p.P, (honors_iff yn).mpr pins,
      (budget_iff (p:={p with s:=s}) xy yn).mpr ⟨ms,run,size⟩⟩

#print axioms search_congr
#print axioms projection_iff
#print axioms mixed_budget_iff
end Crease.Slack
