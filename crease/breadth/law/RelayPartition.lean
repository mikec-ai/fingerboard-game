import RelayTiles

/-! A fully charged disjoint partition of any given target matrix, at
an independent phase in every row. No divisibility assumption on k. -/
namespace Crease.Law.Relay
open Finset
noncomputable section
variable {m B k W S : ℕ}

theorem literal (X : Matrix m) (hb : 0 < B) :
    ∃ p : Plan m, legal B p ∧ output p = X ∧ price p = X.card * 2 ∧ area p = X.card := by
  let r := fun i : Fin m × Fin m => (({i.1} : Finset (Fin m)),({i.2} : Finset (Fin m)))
  obtain ⟨p,law,hp,pp,ap⟩ := realize X r (B:=B) (by simp [r]; omega)
  refine ⟨p,law,?_,?_,?_⟩
  · rw [hp]
    ext ⟨i,j⟩
    simp [r]
  · rw [pp]
    simp [r]
  · rw [ap]
    simp [r]

theorem append (p q : Plan m) : output (p ++ q) = output p ∪ output q ∧
    price (p ++ q) = price p + price q ∧ area (p ++ q) = area p + area q := by
  induction p with
  | nil => simp [price,output,area]
  | cons r p ih => simp [price,output,area,ih,Nat.add_assoc,union_assoc]

/-- The offsets may be chosen separately after seeing X. B bounds the
number of records per relay, S the bit budget per phrase, W the largest
code length. Including both ends and any partially covered last row,
the literal overhead is at most 4m(k-1) pins. -/
theorem partition_on (X : Matrix m) (off : Fin m → Fin m)
    (g : Finset (Fin m)) (active : ∀ i a, (i,a) ∈ X → i ∈ g)
    (hk : 0 < k) (small : ∀ i, (off i).val < k)
    (f : Tile k → ℕ) (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W)
    (budget : ∀ x, S*x.card ≤ B*f x)
    (hs : 0 < S) (hb : 0 < B) (ws : W ≤ S) :
    ∃ p : Plan m, legal B p ∧ (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧
      output p = X ∧ area p = X.card ∧
      price p ≤ (∑ i ∈ g, mass f (aligned k X off i))/(S-W+1) +
        m + m*(2^(S+1)-1)*B + m*(2*(k-1))*2 := by
  let row := fun i => if i ∈ g then aligned k X off i else []
  obtain ⟨p,ok,hp,fee,load⟩ := compile (step k) pattern Finset.card f
    pattern_bound budget hs ws hf bound kraft off row
  obtain ⟨q,law,hq,fees,hits⟩ := literal (margin k off X) hb
  let block := fun i => lights (step k) pattern (off i) (row i)
  have valid (i) : (block i).card = mass Finset.card (row i) ∧
      ∀ a, a ∈ block i ↔ (i,a) ∈ X ∧ (off i).val ≤ a.val ∧ a.val < finish k (off i) := by
    dsimp only [block,row]
    split
    · exact aligned_run X i (off i) _ hk (by
        have := Nat.div_add_mod (m-(off i).val) k
        omega)
    · rename_i h
      simp [lights,mass,fun a => mt (active i a) h]
  have req (i a) := (hp i a).trans ((valid i).2 a)
  have ex : output p ∪ output q = X := by
    rw [hq]
    ext ⟨i,a⟩
    rw [mem_union,req]
    simp only [margin,mem_filter]
    by_cases h : (i,a) ∈ X <;> simp [h]; omega
  have dis : Disjoint (output p) (output q) := by
    rw [hq]
    apply disjoint_left.mpr
    rintro ⟨i,a⟩ hp' hq'
    have := (req i a).mp hp'
    have := (mem_filter.mp hq').2
    dsimp at this
    omega
  have exact_p : area p = (output p).card := by
    refine le_antisymm (load.trans ?_) (serves_le p)
    rw [row_count _ block hp]
    exact sum_le_sum (fun i _ => (valid i).1.ge)
  have okall : legal B (p++q) := by
    intro r hr
    exact (List.mem_append.mp hr).elim (ok r) (law r)
  obtain ⟨r,nz,hlegal,hr,ar,pr⟩ := trim okall
  obtain ⟨hc,pc,ac⟩ := append p q
  refine ⟨r,hlegal,nz,hr.trans (hc.trans ex),?_,?_⟩
  · rw [ar,ac,exact_p,hits,← hq,← card_union_of_disjoint dis,ex]
  · apply pr.trans
    rw [pc,fees]
    have F : ∑ i, mass f (row i) = ∑ i ∈ g, mass f (aligned k X off i) := by
      rw [← sum_subset (subset_univ g) (f:=fun i => mass f (row i))
        (fun i _ hi => by simp [row,hi,mass])]
      exact sum_congr rfl fun i hi => by simp [row,hi]
    rw [F] at fee
    exact Nat.add_le_add fee (Nat.mul_le_mul_right _ (margin_bound X off hk small))

/-- The offsets may be chosen separately after seeing X. B bounds the
number of records per relay, S the bit budget per phrase, W the largest
code length. Including both ends and any partially covered last row,
the literal overhead is at most 4m(k-1) pins. -/
theorem partition (X : Matrix m) (off : Fin m → Fin m)
    (hk : 0 < k) (small : ∀ i, (off i).val < k)
    (f : Tile k → ℕ) (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W)
    (budget : ∀ x, S*x.card ≤ B*f x)
    (hs : 0 < S) (hb : 0 < B) (ws : W ≤ S) :
    ∃ p : Plan m, legal B p ∧ (∀ r ∈ p, r.1.Nonempty ∧ r.2.Nonempty) ∧
      output p = X ∧ area p = X.card ∧
      price p ≤ (∑ i, mass f (aligned k X off i))/(S-W+1) +
        m + m*(2^(S+1)-1)*B + m*(2*(k-1))*2 := by
  exact partition_on X off univ (fun _ _ _ => mem_univ _) hk small f hf bound kraft budget hs hb ws

end
end Crease.Law.Relay
