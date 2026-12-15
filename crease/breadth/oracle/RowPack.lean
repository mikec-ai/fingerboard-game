import RowMargin

/-! One common low-address library across independent high-address
rows. Only the list of actual row and mask pairs pays per occurrence. -/
namespace Crease.Law.Oracle
open Finset
noncomputable section
variable {m k R S B W : ℕ}

private theorem stamp (V : Finset (Relay.Tile m)) (i : Fin R)
    (l : List (Relay.Tile m)) (ok : ∀ u ∈ l, u ∈ V) :
    ∃ q : List (Fin R × V), q.length = l.length ∧
      ∀ j a, (q.filter (fun z => decide (z.1 = j) && Relay.word z.2.val a)).length =
        if i = j then hits a l else 0 := by
  induction l with
  | nil => exact ⟨[],rfl,by simp [hits]⟩
  | cons u l ih =>
    obtain ⟨hu,hl⟩ := List.forall_mem_cons.mp ok
    obtain ⟨q,len,g⟩ := ih hl
    refine ⟨(i,⟨u,hu⟩)::q,by simp [len],?_⟩
    intro j a
    by_cases h : i = j
    · by_cases b : a ∈ u <;> simp [List.filter_cons,h,show Relay.word u a = decide (a∈u) from rfl,b,g,hits]
    simp [List.filter_cons,h,g]

private theorem collect (V : Finset (Relay.Tile m))
    (rows : Fin R → List (Relay.Tile m)) (ok : ∀ i, ∀ u ∈ rows i, u ∈ V)
    (s : Finset (Fin R)) :
    ∃ q : List (Fin R × V), q.length = ∑ i ∈ s, (rows i).length ∧
      ∀ j a, (q.filter (fun z => decide (z.1 = j) && Relay.word z.2.val a)).length =
        if j ∈ s then hits a (rows j) else 0 := by
  induction s using Finset.induction_on with
  | empty => exact ⟨[],by simp,by simp⟩
  | @insert i s hi ih =>
    obtain ⟨q,len,g⟩ := ih
    obtain ⟨p,n,pg⟩ := stamp V i (rows i) (ok i)
    refine ⟨p++q,by rw [List.length_append,len,n,sum_insert hi],?_⟩
    intro j a
    rw [List.filter_append,List.length_append,pg,g]
    by_cases eq : i = j
    · subst j; simp [hi]
    simp [eq,Ne.symm eq]

/-- For arbitrary row count R and width m, store every possible bounded
phrase at every start plus m unit masks. Actual toggles are charged the
amortized full-tile price plus one final phrase and two partial margins
per row. Every requested bit fires exactly once. -/
theorem packed (Y : Fin R → Pool.Word m) (off : Fin R → Fin m)
    (hk : 0 < k) (small : ∀ i, (off i).val < k)
    (f : Pool.Word k → ℕ) (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : ∑ x, 2^(W - f x) ≤ 2^W)
    (budget : ∀ x, S*Join.wt (List.ofFn x) ≤ B*f x)
    (hs : 0 < S) (hb : 0 < B) (ws : W ≤ S) :
    Packed Y B (m*(2^(S+1)-1)+m) (charge f Y off/(S-W+1)+R+R*(2*k)) := by
  have K : (∑ v : Relay.Tile k, 2^(W - (f ∘ Relay.word) v)) ≤ (2:ℕ)^W := by
    apply le_trans _ kraft
    exact le_of_eq (Fintype.sum_equiv Relay.word _ _ (fun _ => rfl))
  obtain ⟨D,size,weight,dict⟩ := vocabulary (m:=m) (f ∘ Relay.word)
    (fun v => hf _) (fun v => bound _) K
    (fun v => by rw [Relay.tile_card]; exact budget _) hs hb
  let V := masks (m:=m) D
  choose l ok len hit using fun i =>
    one_row D (Y i) (off i) hk (small i) f bound ws dict
  obtain ⟨q,ql,lit⟩ := collect V l ok univ
  refine ⟨↥V,inferInstance,fun z => Relay.word z.val,q,?_,?_,?_,?_⟩
  · rw [Fintype.card_coe]
    exact size
  · rw [ql]
    apply (sum_le_sum (fun i _ => len i)).trans
    rw [sum_add_distrib,sum_add_distrib,sum_const,sum_const,card_univ,Fintype.card_fin]
    simp only [nsmul_eq_mul,Nat.cast_id,mul_one]
    apply Nat.add_le_add_right
    apply Nat.add_le_add_right
    rw [Nat.le_div_iff_mul_le (by omega),sum_mul]
    exact sum_le_sum fun _ _ => Nat.div_mul_le_self _ _
  · intro z
    rw [← Relay.tile_card]
    exact weight z.val z.property
  · intro i a
    rw [lit,if_pos (mem_univ i),hit]

#print axioms packed
end
end Crease.Law.Oracle
