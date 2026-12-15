import RelaySlots

/-! Deterministic row compiler for arbitrary alphabet and column geometry.
The externally visible output is a matrix. Every dictionary occurrence
pays a client pin, and every record pin of the dictionary is charged. -/
namespace Crease.Law.Relay
open Finset
noncomputable section
variable {α : Type} {m B W S : ℕ}

/-- A tile at start j lights the columns in cols j x and advances the
pointer to step j. Only the number of starts is used in the proof. -/
def lights (step : Fin m → Fin m) (cols : Fin m → α → Finset (Fin m)) :
    Fin m → List α → Finset (Fin m)
  | _,[] => ∅
  | j,x::xs => cols j x ∪ lights step cols (step j) xs

def startAfter (step : Fin m → Fin m) : Fin m → List α → Fin m
  | j,[] => j
  | j,_::xs => startAfter step (step j) xs

def names (step : Fin m → Fin m) : Fin m → List (List α) → List (Fin m × List α)
  | _,[] => []
  | j,w::ws => (j,w)::names step (startAfter step j w) ws

private theorem app (step : Fin m → Fin m) (cols : Fin m → α → Finset (Fin m))
    (j : Fin m) (l r : List α) :
    lights step cols j (l++r) = lights step cols j l ∪
      lights step cols (startAfter step j l) r := by
  induction l generalizing j with
  | nil => simp [lights,startAfter]
  | cons x xs ih => simp [lights, ih,startAfter,union_assoc]

private theorem inventory (step : Fin m → Fin m) (cols : Fin m → α → Finset (Fin m))
    (w : α → ℕ) (hw : ∀ j x, (cols j x).card ≤ w x)
    (j : Fin m) (l : List α) :
    (lights step cols j l).card ≤ mass w l := by
  induction l generalizing j with
  | nil => simp [lights, mass]
  | cons x xs ih =>
    rw [lights,mass_cons]
    exact (card_union_le _ _).trans (Nat.add_le_add (hw _ _) (ih _))

private theorem bound_weight {w f : α → ℕ} (budget : ∀ x, S*w x ≤ B*f x)
    (l : List α) : S * mass w l ≤ B * mass f l := by
  induction l with
  | nil => simp [mass]
  | cons x xs ih =>
    rw [mass_cons,mass_cons,Nat.mul_add,Nat.mul_add]
    exact Nat.add_le_add (budget _) ih

private theorem indexed (step : Fin m → Fin m) (cols : Fin m → α → Finset (Fin m))
    (w : α → ℕ) (hw : ∀ j x, (cols j x).card ≤ w x)
    (D : Finset (List α)) (j : Fin m) (l : List (List α))
    [DecidableEq α] (h : ∀ x ∈ l, x ∈ D) :
    let r := (names step j l).toFinset
    let pick := fun e : Fin m × List α => lights step cols e.1 e.2
    r ⊆ univ ×ˢ D ∧ r.card ≤ l.length ∧
      r.biUnion pick = lights step cols j l.flatten ∧
      (∑ i ∈ r, (pick i).card) ≤ mass w l.flatten := by
  dsimp
  induction l generalizing j with
  | nil => simp [names,mass,lights]
  | cons x xs ih =>
    obtain ⟨sub,num,lit,load⟩ :=
      ih (startAfter step j x) (List.forall_mem_cons.mp h).2
    rw [names,List.toFinset_cons,List.length_cons,List.flatten_cons,biUnion_insert,
      lit,app step cols j x,mass_append]
    refine ⟨insert_subset (mem_product.mpr ⟨mem_univ _,(List.forall_mem_cons.mp h).1⟩) sub,
      (card_insert_le _ _).trans (Nat.succ_le_succ num),rfl,?_⟩
    by_cases inside : (j,x) ∈ (names step (startAfter step j x) xs).toFinset
    · rw [insert_eq_of_mem inside]
      exact load.trans (Nat.le_add_left ..)
    rw [sum_insert inside]
    exact Nat.add_le_add (inventory step cols w hw _ _) load

/-- End-to-end, arbitrary tile order, no loss per class or decoding
table. If the lights are nonoverlapping, the area bound forces a
partition. We charge m·(2^(S+1)−1)·B for every possible record array. -/
theorem compile [Fintype α] (step : Fin m → Fin m) (cols : Fin m → α → Finset (Fin m))
    (w f : α → ℕ) (hw : ∀ j x, (cols j x).card ≤ w x)
    (budget : ∀ x, S*w x ≤ B*f x) (hs : 0 < S) (ws : W ≤ S)
    (hf : ∀ x, 0 < f x) (bound : ∀ x, f x ≤ W)
    (kraft : (∑ x, 2^(W - f x)) ≤ (2:ℕ)^W) (start : Fin m → Fin m)
    (data : Fin m → List α) :
    ∃ p : Plan m, legal B p ∧
      (∀ i a, (i,a) ∈ output p ↔ a ∈ lights step cols (start i) (data i)) ∧
      price p ≤ (∑ i, mass f (data i))/(S-W+1) + m + m*(2^(S+1)-1)*B ∧
      area p ≤ ∑ i, mass w (data i) := by
  classical
  obtain ⟨D,num,dict⟩ := dictionary hf bound kraft S
  let A := D.filter (fun x => mass f x ≤ S)
  let labels : Finset (Fin m × List α) := univ ×ˢ A
  let pick := fun e : Fin m × List α => lights step cols e.1 e.2
  have cap : ∀ j ∈ labels, (pick j).card ≤ B := by
    intro j hj
    have fee := (mem_filter.mp (mem_product.mp hj).2).2
    refine (inventory step cols w hw _ _).trans (Nat.le_of_mul_le_mul_right ?_ hs)
    rw [Nat.mul_comm (mass w _)]
    exact (bound_weight budget _).trans (Nat.mul_le_mul_left _ fee)
  choose chunks dataeq all few using fun i => pack bound ws (data i)
  let rows := fun i => (names step (start i) (chunks i)).toFinset
  have support (i : Fin m) : rows i ⊆ labels ∧ (rows i).card ≤ (chunks i).length ∧
      (rows i).biUnion pick = lights step cols (start i) (data i) ∧
      (∑ j ∈ rows i, (pick j).card) ≤ mass w (data i) := by
    have tmp := indexed step cols w hw A (start i) (chunks i)
      (fun x hx => mem_filter.mpr ⟨dict _ (all _ _ hx),all _ _ hx⟩)
    rw [dataeq i] at tmp
    exact tmp
  obtain ⟨p,ok,hit,fee,load⟩ := slots labels pick rows (fun i => (support i).1) cap
  refine ⟨p,ok,fun i a => (hit i a).trans (by rw [(support i).2.2.1]),?_,?_⟩
  · rw [fee]
    apply Nat.add_le_add
    · calc
        _ ≤ ∑ i, ((chunks i).length - 1 + 1) := by
          apply sum_le_sum
          intro i _
          have := (support i).2.1
          omega
        _ ≤ _ := by
          rw [sum_add_distrib, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul,
            Nat.cast_id,mul_one]
          apply Nat.add_le_add_right
          rw [Nat.le_div_iff_mul_le (by omega),Finset.sum_mul]
          exact sum_le_sum (fun i _ => few i)
    · apply (sum_le_card_nsmul _ _ B cap).trans
      have sz : A.card ≤ 2^(S+1)-1 := (card_filter_le _ _).trans (by omega)
      rw [nsmul_eq_mul,Nat.cast_id]
      apply Nat.mul_le_mul_right
      dsimp [labels]
      rw [card_product,card_univ,Fintype.card_fin]
      exact Nat.mul_le_mul_left _ sz
  · rw [load]
    exact sum_le_sum (fun i _ => (support i).2.2.2)

end
end Crease.Law.Relay
