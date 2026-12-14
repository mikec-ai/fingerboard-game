import Decision

/-!
# Horizontal visibility of panel widths

For the left and right end panels [a,u] and [v,b], visibility means
that every intervening panel is strictly shorter than both. Coordinates
are physical, so the forced axis is the midpoint of the inner marks u,v.
This proof uses only restriction and the local reflection rule.
-/

namespace Crease.Mixed

variable {m s cut : Nat → Bool} {p : Marks} {l r a u v b h : Nat}

structure Visible (m : Nat → Bool) (a u v b : Nat) : Prop where
  au : a < u
  uv : u ≤ v
  vb : v < b
  mu : m u = true
  mv : m v = true
  first : ¬ Has m a u
  last : ¬ Has m v b
  shorter : ∀ x y, u ≤ x → x < y → y ≤ v → m x = true → m y = true →
    ¬ Has m x y → y-x < u-a ∧ y-x < b-v

-- Choose the first or last witness from a bounded set of coordinates.
private theorem bounds {P : Nat → Prop} {n : Nat} (ex : ∃ i, i ≤ n ∧ P i) :
    (∃ i, P i ∧ ∀ j, j ≤ n → P j → i ≤ j) ∧
    (∃ i, P i ∧ ∀ j, j ≤ n → P j → j ≤ i) := by
  classical
  let xs := (List.range (n+1)).filter (fun i => decide (P i))
  have mem (i) : i ∈ xs ↔ i ≤ n ∧ P i := by simp [xs, Nat.lt_succ_iff]
  obtain ⟨w, ok⟩ := ex
  have yes := (mem w).mpr ok
  constructor
  · cases e : xs.min? with
    | none =>
      rw [List.min?_eq_none_iff.mp e] at yes
      contradiction
    | some i =>
      obtain ⟨here, first⟩ := List.min?_eq_some_iff'.mp e
      exact ⟨i, ((mem i).mp here).2, fun j jn pj => first j ((mem j).mpr ⟨jn,pj⟩)⟩
  · cases e : xs.max? with
    | none =>
      rw [List.max?_eq_none_iff.mp e] at yes
      contradiction
    | some i =>
      obtain ⟨here, last⟩ := List.max?_eq_some_iff'.mp e
      exact ⟨i, ((mem i).mp here).2, fun j jn pj => last j ((mem j).mpr ⟨jn,pj⟩)⟩

private theorem ends (marks : Has m a b) :
    (∃ u, a < u ∧ u < b ∧ m u = true ∧ ¬ Has m a u) ∧
    (∃ v, a < v ∧ v < b ∧ m v = true ∧ ¬ Has m v b) := by
  obtain ⟨w, aw, wb, mw⟩ := marks
  obtain ⟨⟨u, ⟨au, ub, mu⟩, first⟩, ⟨v, ⟨av, vb, mv⟩, last⟩⟩ :=
    bounds (n:=b) (P:=fun i => a < i ∧ i < b ∧ m i = true) ⟨w, by omega, aw, wb, mw⟩
  refine ⟨⟨u, au, ub, mu, ?_⟩, ⟨v, av, vb, mv, ?_⟩⟩
  · rintro ⟨i, ai, iu, mi⟩
    exact Nat.not_le_of_lt iu (first i (by omega) ⟨ai, by omega, mi⟩)
  · rintro ⟨i, vi, ib, mi⟩
    exact Nat.not_le_of_lt vi (last i (by omega) ⟨by omega, ib, mi⟩)

-- An off-centre opening would reflect an interior panel shorter than
-- the moving end into the empty interior of that end panel.
theorem visible_center (vis : Visible m a u v b) (openAt : Plausible m a b h) :
    2*h = u+v := by
  obtain ⟨au, uv, vb, mu, mv, first, last, shorter⟩ := vis
  obtain ⟨ah, hb, mh, reflect⟩ := openAt
  have uh : u ≤ h := Nat.le_of_not_lt (fun hu => first ⟨h, ah, hu, mh⟩)
  have hv : h ≤ v := Nat.le_of_not_lt (fun vh => last ⟨h, vh, hb, mh⟩)
  by_cases left : 2*h < u+v
  · let j := 2*h-u
    have mj : m j = true := by
      by_cases eq : u = h
      · exact (show j = h by omega) ▸ mh
      · exact (reflect u j au (by omega) (by omega) (by omega)).symm.trans mu
    obtain ⟨d, jd, db, md, gap⟩ := (ends (m:=m) (a:=j) (b:=b) ⟨v, by omega, vb, mv⟩).1
    have dv : d ≤ v := Nat.le_of_not_lt (fun vd => gap ⟨v, by omega, vd, mv⟩)
    have small := (shorter j d (by omega) jd dv mj md gap).1
    exact False.elim (first ⟨2*h-d, by omega, by omega,
      (reflect _ d (by omega) (by omega) db (by omega)).trans md⟩)
  by_cases right : u+v < 2*h
  · let j := 2*h-v
    have mj : m j = true := by
      by_cases eq : v = h
      · exact (show j = h by omega) ▸ mh
      · exact (reflect j v (by omega) (by omega) vb (by omega)).trans mv
    obtain ⟨d, ad, dj, md, gap⟩ := (ends (m:=m) (a:=a) (b:=j) ⟨u, au, by omega, mu⟩).2
    have ud : u ≤ d := Nat.le_of_not_lt (fun du => first ⟨d, ad, du, md⟩)
    have small := (shorter d j ud dj (by omega) md mj gap).2
    exact False.elim (last ⟨2*h-d, by omega, by omega,
      (reflect d _ ad (by omega) (by omega) (by omega)).symm.trans md⟩)
  omega

-- A visible pair only needs tests on the marks from u to v, inclusive.
-- The central mark is required and exempt from opposition. The reflected
-- partner is required for every noncentral mark in both directions.
def Mirrors (m s : Nat → Bool) (u v : Nat) : Prop :=
  (∃ h, 2*h = u+v ∧ m h = true) ∧
  ∀ x, u ≤ x → x ≤ v → m x = true →
    ∃ y, x+y = u+v ∧ m y = true ∧ (x = y ∨ s x ≠ s y)

theorem visible_local (edge : Visible m a u v b) :
    Mirrors m s u v ↔ ∃ h, 2*h = u+v ∧ Valid m s a b h := by
  obtain ⟨au, uv, vb, _, _, first, last, _⟩ := edge
  constructor
  · rintro ⟨⟨h, center, mh⟩, mirrors⟩
    have partner {x y : Nat} (ax : a < x) (xh : x < h) (sum : x+y = 2*h)
        (mx : m x = true) : m y = true ∧ s x ≠ s y := by
      have ux : u ≤ x := Nat.le_of_not_lt (fun xu => first ⟨x, ax, xu, mx⟩)
      obtain ⟨z, _, mz, neq⟩ := mirrors x ux (by omega) mx
      have yz : y = z := by omega
      exact yz.symm ▸ And.intro mz (neq.resolve_left (by omega))
    refine ⟨h, center, ⟨by omega, by omega, mh, ?_⟩, ?_⟩
    · intro x y ax xh yb sum
      apply Bool.eq_iff_iff.mpr
      refine ⟨fun mx => (partner ax xh sum mx).1, ?_⟩
      intro my
      have yv : y ≤ v := Nat.le_of_not_lt (fun vy => last ⟨y, vy, yb, my⟩)
      obtain ⟨z, _, mz, _⟩ := mirrors y (by omega) yv my
      exact (show x = z by omega).symm ▸ mz
    · intro x y ax xh _ sum mx
      exact (partner ax xh sum mx).2
  · rintro ⟨h, center, ⟨ah, hb, mh, reflect⟩, opp⟩
    refine ⟨⟨h, center, mh⟩, ?_⟩
    intro x ux xv mx
    let y := u+v-x
    refine ⟨y, by omega, ?_⟩
    by_cases lt : x < h
    · have pair := reflect x y (by omega) lt (by omega) (by omega)
      exact ⟨pair.symm.trans mx, Or.inr (opp x y (by omega) lt (by omega) (by omega) mx)⟩
    by_cases gt : h < x
    · have my := (reflect y x (by omega) (by omega) (by omega) (by omega)).trans mx
      exact ⟨my, Or.inr (Ne.symm (opp y x (by omega) (by omega) (by omega) (by omega) my))⟩
    exact ⟨(show x = y by omega) ▸ mx, Or.inl (by omega)⟩

-- On the original cuts, visible spans of marks are nested or disjoint.
-- At a crossing, each of two panels would have to be shorter than the
-- other. The panels themselves may touch or share an endpoint panel.
theorem visible_nested {c w z d : Nat} (one : Visible m a u v b) (two : Visible m c w z d)
    (mc : m c = true) (mb : m b = true) (uw : u < w) (wv : w ≤ v) : z ≤ v := by
  apply Nat.le_of_not_lt
  intro vz
  have uc : u ≤ c := Nat.le_of_not_lt (fun cu => two.first ⟨u, cu, uw, one.mu⟩)
  have bz : b ≤ z := Nat.le_of_not_lt (fun zb => one.last ⟨z, vz, zb, two.mv⟩)
  have less := (one.shorter c w uc two.au wv mc two.mu two.first).2
  have more := (two.shorter v b wv one.vb bz one.mv mb one.last).1
  omega

def VisibleTests (m cut s : Nat → Bool) (l r : Nat) : Prop :=
  ∀ a u v b, l ≤ a → b ≤ r → cut a = true → cut b = true →
    Visible m a u v b → Mirrors m s u v

-- Start at a weakly shorter end and scan to the first panel at least
-- as wide as that end. The opposite end is always a candidate. Choosing
-- the first one makes the pair visible. The opening on their span still
-- works on the larger strip because its overlap ends within that span.
private theorem visible_open (marked : ∀ i, m i = true → cut i = true)
    (tests : VisibleTests m cut s l r)
    (la : l ≤ a) (br : b ≤ r) (ca : cut a = true) (cb : cut b = true)
    (marks : Has m a b) : ∃ h, Valid m s a b h := by
  obtain ⟨⟨u, au, ub, mu, first⟩, ⟨v, av, vb, mv, last⟩⟩ := ends marks
  have uv : u ≤ v := Nat.le_of_not_lt (fun vu => first ⟨v, av, vu, mv⟩)
  by_cases left : u-a ≤ b-v
  · let partner := fun x => u ≤ x ∧ m x = true ∧
      ∃ d, x < d ∧ d ≤ b ∧ cut d = true ∧ ¬ Has m x d ∧ u-a ≤ d-x
    have existsRight : ∃ i, i ≤ b ∧ partner i :=
      ⟨v, by omega, uv, mv, b, vb, Nat.le_refl _, cb, last, left⟩
    obtain ⟨x, ⟨ux, mx, d, xd, db, cd, gap, wide⟩, near⟩ := (bounds existsRight).1
    have edge : Visible m a u x d := by
      refine ⟨au, ux, xd, mu, mx, first, gap, ?_⟩
      intro i j ui ij jx mi mj empty
      by_cases short : j-i < u-a
      · exact ⟨short, by omega⟩
      · have := near i (by omega) ⟨ui, mi, j, ij, by omega, marked j mj, empty, by omega⟩
        omega
    obtain ⟨h, center, ⟨ah, hd, mh, reflect⟩, opp⟩ :=
      (visible_local edge).mp (tests a u x d la (by omega) ca cd edge)
    refine ⟨h, ⟨ah, by omega, mh, ?_⟩, ?_⟩
    · intro i j ai ih _ sum
      exact reflect i j ai ih (by omega) sum
    · intro i j ai ih _ sum
      exact opp i j ai ih (by omega) sum
  · let partner := fun x => x ≤ v ∧ m x = true ∧
      ∃ d, d < x ∧ a ≤ d ∧ cut d = true ∧ ¬ Has m d x ∧ b-v ≤ x-d
    have existsLeft : ∃ i, i ≤ b ∧ partner i :=
      ⟨u, by omega, uv, mu, a, au, Nat.le_refl _, ca, first, by omega⟩
    obtain ⟨x, ⟨xv, mx, d, dx, ad, cd, gap, wide⟩, near⟩ := (bounds existsLeft).2
    have edge : Visible m d x v b := by
      refine ⟨dx, xv, vb, mx, mv, gap, last, ?_⟩
      intro i j xi ij jv mi mj empty
      by_cases short : j-i < b-v
      · exact ⟨by omega, short⟩
      · have := near j (by omega) ⟨jv, mj, i, ij, by omega, marked i mi, empty, by omega⟩
        omega
    obtain ⟨h, center, ⟨dh, hb, mh, reflect⟩, opp⟩ :=
      (visible_local edge).mp (tests d x v b (by omega) br cd cb edge)
    refine ⟨h, ⟨by omega, hb, mh, ?_⟩, ?_⟩
    · intro i j _ ih jb sum
      exact reflect i j (by omega) ih jb sum
    · intro i j _ ih jb sum
      exact opp i j (by omega) ih jb sum

private theorem visible_route {a b : Nat} (marked : ∀ i, m i = true → cut i = true)
    (tests : VisibleTests m cut s l r)
    (la : l ≤ a) (br : b ≤ r) (ca : cut a = true) (cb : cut b = true) :
    Route m s a b := by
  by_cases marks : Has m a b
  · obtain ⟨h, valid⟩ := visible_open marked tests la br ca cb marks
    have ah := valid.1.1
    have hb := valid.1.2.1
    have ch := marked h valid.1.2.2.1
    by_cases left : 2*h ≤ a+b
    · exact .left valid left (visible_route marked tests (by omega) br ch cb)
    · exact .right valid (by omega) (visible_route marked tests la (by omega) ca ch)
  · exact .done marks
termination_by b-a
decreasing_by all_goals omega

-- Visibility is an exact replacement for checking every subinterval.
-- One sign extension must satisfy all visible intervals simultaneously.
theorem visibility_iff (marked : ∀ i, m i = true → cut i = true)
    (cl : cut l = true) (cr : cut r = true) :
    Feasible m p l r ↔ ∃ s, Agrees m p s l r ∧ VisibleTests m cut s l r := by
  constructor
  · rintro ⟨signs, pins, route⟩
    refine ⟨signs, pins, ?_⟩
    intro a u v b la br _ _ edge
    have ub := Nat.lt_of_le_of_lt edge.uv edge.vb
    obtain ⟨h, valid⟩ := hereditary route a b la br ⟨u, edge.au, ub, edge.mu⟩
    exact (visible_local edge).mpr ⟨h, visible_center edge valid.1, valid⟩
  · rintro ⟨signs, pins, tests⟩
    exact ⟨signs, pins, visible_route marked tests (Nat.le_refl _) (Nat.le_refl _) cl cr⟩

#print axioms visible_center
#print axioms visible_local
#print axioms visible_nested
#print axioms visibility_iff

end Crease.Mixed
