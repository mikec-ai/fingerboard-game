import Decision

/-!
# Mixed sections with fixed geometry and pins

A candidate belongs to one cut. Its symmetric window either fits inside
the query or it does not. Geometric coverage is checked on all contained
sections. Sign constraints need only the two families of nearest windows,
using a single extension of the pins. The last part gives an executable
reference for the monotone boundary of feasible sections.
-/

namespace Crease.Mixed

variable {m s cut : Nat → Bool} {p : Marks} {l r a b h : Nat}

private theorem subgood (ok : Good m s l r) (la : l ≤ a) (br : b ≤ r) :
    Good m s a b := by
  intro x y ax yb
  exact ok x y (by omega) (by omega)

-- The same extension of the pins works throughout. Marks on either
-- new edge become boundary points, so their pins are no longer tested.
theorem feasible_sub (ok : Feasible m p l r) (la : l ≤ a) (br : b ≤ r) :
    Feasible m p a b := by
  obtain ⟨signs, pins, route⟩ := ok
  refine ⟨signs, ?_, ofGood (subgood (hereditary route) la br)⟩
  intro i ai ib
  exact pins i (by omega) (by omega)

-- No opposite edge occurs in the definition of either candidate.
def FromLeft (m : Nat → Bool) (a h : Nat) := Plausible m a (2*h-a) h
def FromRight (m : Nat → Bool) (b h : Nat) := b ≤ 2*h ∧ Plausible m (2*h-b) b h

def FirstLeft (m : Nat → Bool) (a h : Nat) :=
  FromLeft m a h ∧ ∀ q, FromLeft m a q → h ≤ q

def FirstRight (m : Nat → Bool) (b h : Nat) :=
  FromRight m b h ∧ ∀ q, FromRight m b q → q ≤ h

def Active (m : Nat → Bool) (a b h : Nat) :=
  (2*h ≤ a+b ∧ FirstLeft m a h) ∨ (a+b ≤ 2*h ∧ FirstRight m b h)

private theorem left_local (fits : 2*h ≤ a+b) :
    Plausible m a b h ↔ FromLeft m a h := by
  constructor
  · rintro ⟨ah, _, mark, pairs⟩
    refine ⟨ah, by omega, mark, ?_⟩
    intro x y ax xh _ sum
    exact pairs x y ax xh (by omega) sum
  · rintro ⟨ah, _, mark, pairs⟩
    refine ⟨ah, by omega, mark, ?_⟩
    intro x y ax xh _ sum
    exact pairs x y ax xh (by omega) sum

private theorem right_local (fits : a+b ≤ 2*h) :
    Plausible m a b h ↔ FromRight m b h := by
  constructor
  · rintro ⟨_, hb, mark, pairs⟩
    refine ⟨by omega, by omega, hb, mark, ?_⟩
    intro x y _ xh yb sum
    exact pairs x y (by omega) xh yb sum
  · rintro ⟨_, _, hb, mark, pairs⟩
    refine ⟨by omega, hb, mark, ?_⟩
    intro x y _ xh yb sum
    exact pairs x y (by omega) xh yb sum

-- Any challenger nearer the same end has a shorter window and therefore
-- also fits. The winners do not have to be recomputed on a new section.
theorem active_iff : Active m a b h ↔ Extreme m a b h := by
  constructor
  · rintro (⟨fits, candidate, first⟩ | ⟨fits, candidate, last⟩)
    · refine ⟨(left_local fits).mpr candidate, Or.inl ⟨fits, ?_⟩⟩
      intro q plausible
      by_cases before : q < h
      · exact first q ((left_local (by omega)).mp plausible)
      · omega
    · refine ⟨(right_local fits).mpr candidate, Or.inr ⟨fits, ?_⟩⟩
      intro q plausible
      by_cases after : h < q
      · exact last q ((right_local (by omega)).mp plausible)
      · omega
  · rintro ⟨plausible, ⟨fits, first⟩ | ⟨fits, last⟩⟩
    · refine Or.inl ⟨fits, (left_local fits).mp plausible, ?_⟩
      intro q candidate
      by_cases before : q < h
      · exact first q ((left_local (by omega)).mpr candidate)
      · omega
    · refine Or.inr ⟨fits, (right_local fits).mp plausible, ?_⟩
      intro q candidate
      by_cases after : h < q
      · exact last q ((right_local (by omega)).mpr candidate)
      · omega

theorem opening_iff : (∃ h, Plausible m a b h) ↔ ∃ h, Active m a b h := by
  constructor
  · intro opens
    cases e : pick m a b with
    | none => exact False.elim (absent e opens)
    | some h => exact ⟨h, active_iff.mpr (picked e)⟩
  · rintro ⟨h, active⟩
    exact ⟨h, (active_iff.mp active).1⟩

-- Only the open interior of a window contributes opposition constraints.
def Opposes (m s : Nat → Bool) (a b h : Nat) : Prop :=
  ∀ x y, a < x → x < h → y < b → x+y = 2*h → m x = true → s x ≠ s y

def Geometry (m cut : Nat → Bool) (l r : Nat) : Prop :=
  ∀ a b, l ≤ a → b ≤ r → cut a = true → cut b = true →
    Has m a b → ∃ h, Active m a b h

-- Each left cut is tested against r alone and each right cut against l
-- alone. Uniqueness of a least or greatest element gives one window per
-- direction per cut. Each window may contain many mirrored pairs.
def Constraints (m cut s : Nat → Bool) (l r : Nat) : Prop :=
  (∀ a h, l ≤ a → cut a = true → 2*h ≤ a+r → FirstLeft m a h →
    Opposes m s a (2*h-a) h) ∧
  (∀ b h, b ≤ r → cut b = true → l+b ≤ 2*h → FirstRight m b h →
    Opposes m s (2*h-b) b h)

private theorem necessary (ok : Good m s l r) :
    Geometry m cut l r ∧ Constraints m cut s l r := by
  refine ⟨?_, ?_, ?_⟩
  · intro a b la br _ _ marks
    obtain ⟨h, valid⟩ := ok a b la br marks
    exact opening_iff.mp ⟨h, valid.1⟩
  · intro a h la _ fits first
    have ex : Extreme m a r h := active_iff.mp (Or.inl ⟨fits, first⟩)
    have test := (forced (subgood ok la (Nat.le_refl _)) ex).2
    intro x y ax xh _ sum
    exact test x y ax xh (by omega) sum
  · intro b h br _ fits last
    have ex : Extreme m l b h := active_iff.mp (Or.inr ⟨fits, last⟩)
    have test := (forced (subgood ok (Nat.le_refl _) br) ex).2
    intro x y _ xh yb sum
    exact test x y (by omega) xh yb sum

private theorem sufficient {a b : Nat} (marked : ∀ i, m i = true → cut i = true)
    (geo : Geometry m cut l r) (pairs : Constraints m cut s l r)
    (la : l ≤ a) (br : b ≤ r) (ca : cut a = true) (cb : cut b = true) :
    Route m s a b := by
  by_cases nonempty : Has m a b
  · obtain ⟨q, active⟩ := geo a b la br ca cb nonempty
    have plausible := (active_iff.mp active).1
    have aq := plausible.1
    have qb := plausible.2.1
    have cq := marked q plausible.2.2.1
    rcases active with ⟨fits, first⟩ | ⟨fits, last⟩
    · refine .left ⟨plausible, ?_⟩ fits
        (sufficient (a:=q) (b:=b) marked geo pairs (by omega) br cq cb)
      intro x y ax xq _ sum
      exact pairs.1 a q la ca (by omega) first x y ax xq (by omega) sum
    · refine .right ⟨plausible, ?_⟩ fits
        (sufficient (a:=a) (b:=q) marked geo pairs la (by omega) ca cq)
      intro x y _ xq yb sum
      exact pairs.2 b q br cb (by omega) last x y (by omega) xq yb sum
  · exact .done nonempty
termination_by b-a
decreasing_by all_goals omega

-- The cut set can be just the original marks plus the two paper edges.
-- In particular no condition is required at artificial cuts in gap interiors.
theorem sections_iff (marked : ∀ i, m i = true → cut i = true)
    (cl : cut l = true) (cr : cut r = true) :
    Feasible m p l r ↔ Geometry m cut l r ∧
      ∃ s, Agrees m p s l r ∧ Constraints m cut s l r := by
  constructor
  · rintro ⟨s, pins, route⟩
    obtain ⟨geo, pairs⟩ := necessary (cut:=cut) (hereditary route)
    exact ⟨geo, s, pins, pairs⟩
  · rintro ⟨geo, s, pins, pairs⟩
    exact ⟨s, pins, sufficient marked geo pairs (Nat.le_refl _) (Nat.le_refl _) cl cr⟩

#print axioms feasible_sub
#print axioms active_iff
#print axioms opening_iff
#print axioms sections_iff
end Crease.Mixed

namespace Crease.Mixed

/-!
## Reference frontier

For fixed pins, feasible starts at a given end form a suffix of the
ordered cuts. Use the end itself as sentinel. This executable reference
enumerates coordinates with the verified decision procedure. Its purpose
is to specify what a faster batch construction must return.
-/

variable {m cut : Nat → Bool} {p : Marks} {l r a b : Nat}

private theorem empty_feasible (order : r ≤ l) : Feasible m p l r := by
  refine ⟨fun _ => false, ?_, .done ?_⟩
  · intro i li ir
    omega
  · rintro ⟨i, li, ir, _⟩
    omega

private def starts (m cut : Nat → Bool) (p : Marks) (r : Nat) :=
  (List.range (r+1)).filter (fun a => cut a && decision m p a r)

def frontier (m cut : Nat → Bool) (p : Marks) (r : Nat) :=
  (starts m cut p r).min?.getD r

private theorem mem_starts : a ∈ starts m cut p r ↔
    a ≤ r ∧ cut a = true ∧ Feasible m p a r := by
  simp only [starts, List.mem_filter, List.mem_range, Bool.and_eq_true, decision_iff,
    Nat.lt_succ_iff]

private theorem least (cr : cut r = true) :
    frontier m cut p r ∈ starts m cut p r ∧
    ∀ i, i ∈ starts m cut p r → frontier m cut p r ≤ i := by
  unfold frontier
  cases e : (starts m cut p r).min? with
  | none =>
    have present : r ∈ starts m cut p r :=
      mem_starts.mpr ⟨Nat.le_refl _, cr, empty_feasible (Nat.le_refl _)⟩
    rw [List.min?_eq_none_iff.mp e] at present
    contradiction
  | some a => exact List.min?_eq_some_iff'.mp e

theorem frontier_iff (cl : cut l = true) (cr : cut r = true) (lr : l ≤ r) :
    Feasible m p l r ↔ frontier m cut p r ≤ l := by
  obtain ⟨present, first⟩ := least (m:=m) (p:=p) cr
  exact ⟨fun ok => first l (mem_starts.mpr ⟨lr, cl, ok⟩),
    fun after => feasible_sub (mem_starts.mp present).2.2 after (Nat.le_refl _)⟩

theorem frontier_mono (ca : cut a = true) (cb : cut b = true) (ab : a ≤ b) :
    frontier m cut p a ≤ frontier m cut p b := by
  obtain ⟨up, _, _⟩ := mem_starts.mp (least (m:=m) (p:=p) ca).1
  obtain ⟨_, valid, ok⟩ := mem_starts.mp (least (m:=m) (p:=p) cb).1
  by_cases inside : frontier m cut p b ≤ a
  · exact (frontier_iff valid ca inside).mp (feasible_sub ok (Nat.le_refl _) ab)
  · omega

-- Find the last cut before the feasible suffix. At this start take the
-- first failing end. The witness depends on r only and is shared by all
-- impossible queries ending there.
private def failures (m cut : Nat → Bool) (p : Marks) (a r : Nat) :=
  (List.range (r+1)).filter (fun b => cut b && !decision m p a b)

private theorem mem_failures : b ∈ failures m cut p a r ↔
    b ≤ r ∧ cut b = true ∧ ¬ Feasible m p a b := by
  simp only [failures, List.mem_filter, List.mem_range, Nat.lt_succ_iff, Bool.and_eq_true,
    Bool.not_eq_true', Bool.eq_false_iff, Ne, decision_iff]

def blocker (m cut : Nat → Bool) (p : Marks) (r : Nat) : Option (Nat × Nat) := do
  let a ← ((List.range (frontier m cut p r)).filter cut).max?
  let b ← (failures m cut p a r).min?
  return (a,b)

structure Obstruction (m cut : Nat → Bool) (p : Marks) (l r a b : Nat) : Prop where
  contained : l ≤ a ∧ a < b ∧ b ≤ r
  cuts : cut a = true ∧ cut b = true
  blocked : ¬ Feasible m p a b
  priority : ∀ i j, cut i = true → cut j = true → l ≤ i → j ≤ r →
    ¬ Feasible m p i j → i ≤ a ∧ (i = a → b ≤ j)

-- In particular both one-panel trims are feasible, including when the
-- available cuts have unequal spacings.
theorem proper_trim (w : Obstruction m cut p l r a b)
    (ci : cut i = true) (cj : cut j = true) (ai : a ≤ i) (jb : j ≤ b)
    (strict : a < i ∨ j < b) : Feasible m p i j := by
  apply Classical.byContradiction
  intro failure
  obtain ⟨la, _, br⟩ := w.contained
  obtain ⟨ia, bj⟩ := w.priority i j ci cj (by omega) (by omega) failure
  have := bj (by omega)
  omega

theorem canonical (cl : cut l = true) (cr : cut r = true) (no : ¬ Feasible m p l r) :
    ∃ a b, blocker m cut p r = some (a,b) ∧ Obstruction m cut p l r a b := by
  have fails {i j : Nat} (ci : cut i = true) (jr : j ≤ r) (bad : ¬ Feasible m p i j) :
      i ∈ (List.range (frontier m cut p r)).filter cut := by
    have ir : i ≤ r := Nat.le_of_not_lt (fun lt => bad (empty_feasible (by omega)))
    refine List.mem_filter.mpr ⟨List.mem_range.mpr (Nat.lt_of_not_ge ?_), ci⟩
    intro after
    exact bad (feasible_sub ((frontier_iff ci cr ir).mpr after) (Nat.le_refl _) jr)
  have badLeft := fails cl (Nat.le_refl _) no
  cases ea : ((List.range (frontier m cut p r)).filter cut).max? with
  | none =>
    rw [List.max?_eq_none_iff.mp ea] at badLeft
    contradiction
  | some a =>
    obtain ⟨mem, last⟩ := List.max?_eq_some_iff'.mp ea
    obtain ⟨before, ca⟩ := List.mem_filter.mp mem
    have below := List.mem_range.mp before
    have ar := Nat.le_trans (Nat.le_of_lt below)
      (mem_starts.mp (least (m:=m) (p:=p) cr).1).1
    have badRight : r ∈ failures m cut p a r :=
      mem_failures.mpr ⟨Nat.le_refl _, cr, fun ok =>
        Nat.not_le_of_lt below ((frontier_iff ca cr ar).mp ok)⟩
    cases eb : (failures m cut p a r).min? with
    | none =>
      rw [List.min?_eq_none_iff.mp eb] at badRight
      contradiction
    | some b =>
      obtain ⟨mem, first⟩ := List.min?_eq_some_iff'.mp eb
      obtain ⟨br, cb, bad⟩ := mem_failures.mp mem
      have ab : a < b := Nat.lt_of_not_ge (fun ba => bad (empty_feasible ba))
      refine ⟨a, b, ?_, ⟨last l badLeft, ab, br⟩, ⟨ca, cb⟩, bad, ?_⟩
      · simp [blocker, ea, eb]
      · intro i j ci cj _ jr blocked
        refine ⟨last i (fails ci jr blocked), ?_⟩
        rintro rfl
        exact first j (mem_failures.mpr ⟨jr, cj, blocked⟩)

#print axioms frontier_iff
#print axioms frontier_mono
#print axioms proper_trim
#print axioms canonical
end Crease.Mixed
