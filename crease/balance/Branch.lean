import Gaps

/-! Locate a triple at the first split, retaining one extra refinement
to bound the separation of points that still share a cell. -/
namespace Crease.Balance
open Filter Set

/-- A compatible refinement suffices. Two points in the same cell
must respect one shared shift at the following level. -/
private def splitAt (m : Mask) (x y z : ℝ) (b : Level) : Prop :=
  ∃ (f : Fin b.N → Fin m.M) (i j k : Fin b.N),
    below b m f i x ∧ below b m f j y ∧ below b m f k z ∧ (i ≠ j ∨ j ≠ k)

private theorem parent_bounds {a : Level} {m : Mask} {f : Fin a.N → Fin m.M}
    {p : Fin a.N} {x : ℝ} (h : below a m f p x) :
    ((a.labels p).val:ℝ) ≤ x * a.P ∧ x * a.P ≤ (a.labels p).val + 1 := by
  obtain ⟨i,hi⟩ := h
  let r := residue m (f p) i
  have upper : (r:ℝ) + 1 ≤ m.M := by exact_mod_cast residue_lt m (f p) i
  have hm : 0 < (m.M:ℝ) := Nat.cast_pos.mpr (lt_of_lt_of_le (by decide) m.base)
  change ((r + m.M * (a.labels p).val:ℕ):ℝ) ≤ x * ((a.P*m.M:ℕ):ℝ) ∧
    x * ((a.P*m.M:ℕ):ℝ) ≤ ((r + m.M * (a.labels p).val:ℕ):ℝ) + 1 at hi
  push_cast at hi
  constructor <;> apply le_of_mul_le_mul_right _ hm <;> linarith [Nat.cast_nonneg (α:=ℝ) r]

private theorem first_split (m : Mask) (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a) (xz : x < z) :
    ∃ n, splitAt m x y z (a (n+1)) ∧ ¬ splitAt m x y z (a n) := by
  classical
  have ex : ∃ n, splitAt m x y z (a n) := by
    obtain ⟨M,hM⟩ := exists_nat_gt (1 / (z-x))
    obtain ⟨n,hn⟩ := ((grid_tendsto (masks:=fun _ => m) step).eventually
      (eventually_ge_atTop M)).exists
    have large : 1 < ((a n).P:ℝ) * (z-x) :=
      (div_lt_iff₀ (sub_pos.mpr xz)).mp (hM.trans_le (by exact_mod_cast hn))
    obtain ⟨f,hf⟩ := step n
    have fine {u : ℝ} (hu : u ∈ limitSet a) :
        u ∈ ⋃ i, piece (refineLevel (a n) m f) i :=
      by rw [← hf]; exact mem_iInter.mp hu _
    obtain ⟨i,hi,fi⟩ := finer f (fine hx)
    obtain ⟨j,_,fj⟩ := finer f (fine hy)
    obtain ⟨k,hk,fk⟩ := finer f (fine hz)
    refine ⟨n,f,i,j,k,fi,fj,fk,?_⟩
    by_contra! same
    rw [same.1,same.2] at hi
    linarith [(scaled hi).1,(scaled hk).2]
  have first := Nat.find_spec ex
  cases e : Nat.find ex with
  | zero =>
    rw [e,start] at first
    obtain ⟨_,i,j,k,_,_,_,h⟩ := first
    have eq (u v : Fin root.N) : u = v := Subsingleton.elim (α:=Fin 1) u v
    exact False.elim (h.elim (fun h => h (eq i j)) (fun h => h (eq j k)))
  | succ n =>
    rw [e] at first
    exact ⟨n,first,Nat.find_min ex (by omega)⟩

private theorem wrap_bound {m : Mask} {g : ℕ}
    (hg : ∀ i j : Fin m.K, 0 < gap m i j → g ≤ gap m i j) {s : Fin m.M} {i j : Fin m.K}
    (h : residue m s i < residue m s j) :
    residue m s j + g ≤ residue m s i + m.M := by
  have hm := m.base
  letI : NeZero m.M := ⟨by omega⟩
  have b := residue_lt m s j
  have hw : gap m j i = m.M - residue m s j + residue m s i := by
    have sub : gap m j i = (m.digit i + s - (m.digit j + s)).val := by
      rw [add_sub_add_right_eq_sub, Fin.coe_sub]
      rfl
    rw [sub, Fin.coe_sub, ← residue_eq, ← residue_eq, Nat.mod_eq_of_lt (by omega)]
  have e := hg j i (by omega)
  omega

private theorem width {m : Mask} {g : ℕ}
    (hg : ∀ i j : Fin m.K, 0 < gap m i j → g ≤ gap m i j) (bound : g ≤ m.M)
    {a : Level} {f : Fin a.N → Fin m.M} {p : Fin a.N} {x y : ℝ}
    (hx : below a m f p x) (hy : below a m f p y) :
    (y-x) * a.P * m.M ≤ (m.M:ℝ) - g + 1 := by
  obtain ⟨i,hi⟩ := hx
  obtain ⟨j,hj⟩ := hy
  have d : residue m (f p) j + g ≤ residue m (f p) i + m.M := by
    rcases lt_or_ge (residue m (f p) i) (residue m (f p) j) with h|h
    · exact wrap_bound hg h
    · omega
  have l := Nat.cast_le (α:=ℝ) |>.mpr d
  have a₁ := hi.left
  change ((residue m (f p) i + m.M*(a.labels p).val:ℕ):ℝ) ≤
    x * ((a.P*m.M:ℕ):ℝ) at a₁
  have a₂ := hj.right
  change y * ((a.P*m.M:ℕ):ℝ) ≤
    ((residue m (f p) j + m.M*(a.labels p).val:ℕ):ℝ)+1 at a₂
  push_cast at a₁ a₂ l
  linarith

/-- Normalize three ordered limit points on the common parent at
their first split. The shift is shared. If two points also share
their next label, the surviving children constrain their distance. -/
theorem branch (m : Mask) (g : ℕ)
    (hg : ∀ i j : Fin m.K, 0 < gap m i j → g ≤ gap m i j)
    (a : ℕ → Level) (start : a 0 = root)
    (step : ∀ n, ∃ f, a (n+1) = refineLevel (a n) m f) {x y z : ℝ}
    (hx : x ∈ limitSet a) (hy : y ∈ limitSet a) (hz : z ∈ limitSet a)
    (xy : x < y) (yz : y < z) :
    ∃ (s : Fin m.M) (i j k : Fin m.K) (p c : ℝ),
      0 < p ∧ residue m s i < residue m s k ∧
      (x*p-c) ∈ Icc (residue m s i : ℝ) ((residue m s i : ℝ) + 1) ∧
      (y*p-c) ∈ Icc (residue m s j : ℝ) ((residue m s j : ℝ) + 1) ∧
      (z*p-c) ∈ Icc (residue m s k : ℝ) ((residue m s k : ℝ) + 1) ∧
      (residue m s i = residue m s j → (y-x)*p*m.M ≤ (m.M:ℝ)-g+1) ∧
      (residue m s j = residue m s k → (z-y)*p*m.M ≤ (m.M:ℝ)-g+1) := by
  obtain ⟨n,h,prior⟩ := first_split m a start step hx hy hz (xy.trans yz)
  obtain ⟨f,hf⟩ := step n
  rw [hf] at h
  let b := refineLevel (a n) m f
  obtain ⟨t,u,v,w,hu,hv,hw,mixed⟩ := h
  obtain ⟨p,i,ei⟩ := child_label (a n) m f u
  obtain ⟨q,j,ej⟩ := child_label (a n) m f v
  obtain ⟨r,k,ek⟩ := child_label (a n) m f w
  have xu := parent_bounds hu
  have yv := parent_bounds hv
  have zw := parent_bounds hw
  rw [ei] at xu
  rw [ej] at yv
  rw [ek] at zw
  have carry (diff : p ≠ q ∨ q ≠ r) : False :=
    prior ⟨f,p,q,r,⟨i,xu⟩,⟨j,yv⟩,⟨k,zw⟩,diff⟩
  have pq : p = q := by_contradiction (fun ne => carry (.inl ne))
  have rq : q = r := by_contradiction (fun ne => carry (.inr ne))
  subst p r
  let s := f q
  let c := m.M * ((a n).labels q).val
  have loc {x : ℝ} {u : Fin b.N} {i : Fin m.K}
      (h : below b m t u x) (e : (b.labels u).val = residue m s i + c) :
      x * b.P - (c:ℝ) ∈ Icc (residue m s i : ℝ) ((residue m s i : ℝ) + 1) := by
    have h' := parent_bounds h
    rw [e,Nat.cast_add] at h'
    exact ⟨by linarith, by linarith⟩
  have xi := loc (i:=i) hu ei
  have yj := loc (i:=j) hv ej
  have zk := loc (i:=k) hw ek
  have bp : 0 < (b.P:ℝ) := Nat.cast_pos.mpr b.positive
  have ord {x y : ℝ} {i j : ℕ} (xy : x < y)
      (h : x * b.P - (c:ℝ) ∈ Icc (i:ℝ) ((i:ℝ)+1))
      (h' : y * b.P - (c:ℝ) ∈ Icc (j:ℝ) ((j:ℝ)+1)) : i ≤ j := by
    by_contra! lt
    have z : (j:ℝ)+1 ≤ i := by exact_mod_cast lt
    linarith [h.1,h'.2,mul_lt_mul_of_pos_right xy bp]
  have ij := ord xy xi yj
  have jk := ord yz yj zk
  have uv (e : residue m s i = residue m s j) : u = v :=
    b.labels.injective (Fin.ext (ei.trans ((congrArg (· + c) e).trans ej.symm)))
  have vw (e : residue m s j = residue m s k) : v = w :=
    b.labels.injective (Fin.ext (ej.trans ((congrArg (· + c) e).trans ek.symm)))
  have ik : residue m s i < residue m s k := by
    by_contra! bad
    exact mixed.elim (fun ne => ne (uv (by omega))) (fun ne => ne (vw (by omega)))
  have bound : g ≤ m.M := by have := wrap_bound hg ik; omega
  refine ⟨s,i,j,k,b.P,c,bp,ik,xi,yj,zk,fun e => ?_,fun e => ?_⟩
  · exact width hg bound ((uv e) ▸ hu) hv
  · exact width hg bound ((vw e) ▸ hv) hw

#print axioms branch
end Crease.Balance
