import Lane

/-!
Count actual site labels covered by a group in a single cell.
Even before a permutation for hinge order, distinct centers and
well-separated radii make this list free of repeated sites.
-/
namespace Crease.Credits.Law

def endpoints (ds : List Draw) (c : Nat) : List Nat :=
  ds.flatMap fun x => [c-x.2,c+x.2]

def sites (ds : List Draw) (cs : List Nat) : List Nat :=
  cs.flatMap (endpoints ds)

variable {M t start N j : Nat} {f : Lane.Color} {ds : List Draw} {cs : List Nat}

private theorem different {x y : Draw} {a b : Nat} (ht : 8 ≤ t)
    (rel : t*x.2 < y.2 ∨ t*y.2 < x.2)
    (left : 9*(M-1)+2 < 6*x.2) (right : 9*(M-1)+2 < 6*y.2)
    (ac : start ≤ a ∧ a < start+M) (bc : start ≤ b ∧ b < start+M)
    (ax : x.2 ≤ a) (by' : y.2 ≤ b) :
    ∀ u ∈ [a-x.2,a+x.2], ∀ v ∈ [b-y.2,b+y.2], u ≠ v := by
  have sep : x.2 + M ≤ y.2 ∨ y.2 + M ≤ x.2 := by
    have hx := Nat.mul_le_mul_right x.2 ht
    have hy := Nat.mul_le_mul_right y.2 ht
    omega
  simp only [List.mem_cons, List.not_mem_nil, or_false]
  omega

theorem distinct (ht : 8 ≤ t)
    (apart : ds.Pairwise (fun x y => t*x.2 < y.2 ∨ t*y.2 < x.2))
    (gap : ∀ x ∈ ds, 9*(M-1)+2 < 6*x.2)
    (nd : cs.Nodup) (cell : ∀ c ∈ cs, start ≤ c ∧ c < start+M)
    (cov : ∀ c ∈ cs, Lane.covers f N c j ds) : (sites ds cs).Nodup := by
  have inside (c : Nat) (hc : c ∈ cs) (x : Draw) (hx : x ∈ ds) :
      x.2 ≤ c := ((cov c hc).1 x hx).1
  apply List.pairwise_flatMap.mpr
  constructor
  · intro c hc
    apply List.pairwise_flatMap.mpr
    constructor
    · intro x hx
      have pos := gap x hx
      have lo := inside c hc x hx
      change [c-x.2,c+x.2].Nodup
      simp [show c-x.2 ≠ c+x.2 by omega]
    apply List.Pairwise.imp_of_mem _ apart
    intro x y hx hy h
    exact different ht h (gap x hx) (gap y hy) (cell c hc) (cell c hc)
      (inside c hc x hx) (inside c hc y hy)
  apply List.Pairwise.imp_of_mem _ nd
  intro a b ha hb ne u hu v hv
  obtain ⟨x,hx,xu⟩ := List.mem_flatMap.mp hu
  obtain ⟨y,hy,yv⟩ := List.mem_flatMap.mp hv
  let R := fun x y : Draw => x = y ∨ t*x.2 < y.2 ∨ t*y.2 < x.2
  have all : R x y := List.Pairwise.forall_of_forall_of_flip (R := R)
    (fun _ _ => Or.inl rfl) (apart.imp (fun h => Or.inr h))
    (apart.imp (fun h => Or.inr h.symm)) hx hy
  rcases all with rfl | sep
  · have ac := cell a ha
    have bc := cell b hb
    have lo := inside a ha x hx
    have hi := inside b hb x hx
    have wide := gap x hx
    simp only [List.mem_cons, List.not_mem_nil, or_false] at xu yv
    omega
  exact different ht sep (gap x hx) (gap y hy) (cell a ha) (cell b hb)
    (inside a ha x hx) (inside b hb y hy) u xu v yv

theorem sites_count (ds : List Draw) (cs : List Nat) :
    (sites ds cs).length = cs.length * (ds.length * 2) := by
  have pair (c : Nat) : (endpoints ds c).length = ds.length * 2 := by
    rw [endpoints,List.length_flatMap]
    exact tconst ds 2
  rw [sites,List.length_flatMap]
  simp only [pair]
  exact tconst cs _

theorem sites_covered (cov : ∀ c ∈ cs, Lane.covers f N c j ds) :
    ∀ y ∈ sites ds cs, y < N ∧ (f y).isSome := by
  intro y hy
  obtain ⟨c,hc,hy⟩ := List.mem_flatMap.mp hy
  obtain ⟨x,hx,hy⟩ := List.mem_flatMap.mp hy
  obtain ⟨_,bd,left,right⟩ := (cov c hc).1 x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hy
  rcases hy with rfl | rfl
  · exact ⟨by omega,left⟩
  exact ⟨bd,right⟩

private theorem count_hits (f : Lane.Color) (ds : List Draw) (c : Nat) :
    ((endpoints ds c).filter fun y => f y == some true).length =
    total ds (fun x => ((f (c-x.2)) == some true).toNat + ((f (c+x.2)) == some true).toNat) := by
  rw [endpoints,List.filter_flatMap,List.length_flatMap]
  apply tcongr
  intro x _
  cases a : (f (c-x.2) == some true) <;> cases b : (f (c+x.2) == some true) <;>
    simp only [List.filter_cons,a,b] <;> rfl

theorem active (cov : ∀ c ∈ cs, Lane.covers f N c j ds) :
    j*cs.length ≤ ((sites ds cs).filter fun y => f y == some true).length := by
  rw [sites,List.filter_flatMap,List.length_flatMap,Nat.mul_comm,←tconst]
  apply tmono
  intro c hc
  rw [count_hits]
  exact (cov c hc).2.1

#print axioms distinct
#print axioms sites_count
#print axioms sites_covered
#print axioms active

end Crease.Credits.Law
