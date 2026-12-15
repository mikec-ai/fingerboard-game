import Relay

/-! Each pin records its index, its end, and a delimiter bit.
One padding symbol suffices for variable price, including the empty plan. -/
namespace Crease.Law.Relay
open Finset
noncomputable section
variable {m B t q w : ℕ}

abbrev Pin (m : ℕ) := Option (Bool × Bool × Fin m)
private abbrev State (m : ℕ) := Finset (Fin m) × Finset (Fin m) × Matrix m

private def read : List (Pin m) → State m
  | [] => (∅,∅,∅)
  | none::p => read p
  | some (last,client,i)::p =>
    let (s,t,y) := read p
    let s' := if client then insert i s else s
    let t' := if client then t else insert i t
    if last then (∅,∅,s' ×ˢ t' ∪ y) else (s',t',y)

private def inputs (l : List (Fin m)) := l.map (fun i => some (false,false,i))
private def clients (l : List (Fin m)) := l.map (fun i => some (false,true,i))

private theorem read_inputs {p : List (Pin m)} {y : Matrix m} (h : read p = (∅,∅,y))
    (l : List (Fin m)) : read (inputs l ++ p) = (∅,l.toFinset,y) := by
  induction l with
  | nil => simpa [inputs]
  | cons a l ih =>
    change read (some (false,false,a)::(inputs l ++ p)) = _
    simp [read,ih]

private theorem read_clients {p : List (Pin m)} {y : Matrix m} {s : Finset (Fin m)}
    (h : read p = (∅,s,y)) (l : List (Fin m)) :
    read (clients l ++ p) = (l.toFinset,s,y) := by
  induction l with
  | nil => simpa [clients]
  | cons a l ih =>
    change read (some (false,true,a)::(clients l ++ p)) = _
    simp [read,ih]

private theorem encode (p : Plan m) :
    ∃ l : List (Pin m), l.length ≤ price p ∧ read l = (∅,∅,output p) := by
  induction p with
  | nil => exact ⟨[],le_rfl,rfl⟩
  | cons r p ih =>
    obtain ⟨l,short,ok⟩ := ih
    have eq : r.1.toList.toFinset = r.1 := toList_toFinset _
    have len : r.1.toList.length = r.1.card := length_toList _
    cases e : r.1.toList with
    | nil =>
      simp [e] at eq
      exact ⟨l, short.trans (Nat.le_add_left _ _), by simp [output,← eq,ok]⟩
    | cons a ls =>
      rw [e,List.length_cons] at len
      rw [e,List.toFinset_cons] at eq
      refine ⟨some (true,true,a)::(clients ls ++ (inputs r.2.toList ++ l)),?_,?_⟩
      · simp [clients,inputs,price]; omega
      · rw [read, read_clients (read_inputs ok _)]
        simp [eq, output]

private def codebook (m t : ℕ) : Finset (Matrix m) :=
  Finset.univ.image (fun l : List.Vector (Pin m) t => (read l.val).2.2)

private theorem pad (n : ℕ) (l : List (Pin m)) :
    read (List.replicate n none ++ l) = read l := by
  induction n with
  | zero => simp
  | succ n ih => rw [List.replicate_succ,List.cons_append,read,ih]

private theorem in_book {p : Plan m} (h : price p ≤ t) : output p ∈ codebook m t := by
  obtain ⟨l,s,e⟩ := encode p
  let v : List.Vector (Pin m) t := ⟨List.replicate (t-l.length) none ++ l, by simp; omega⟩
  exact mem_image.mpr ⟨v,mem_univ _,by dsimp [v]; rw [pad,e]⟩

private theorem book_size : (codebook m t).card ≤ (4*m+1)^t := by
  apply card_image_le.trans
  rw [card_univ, Fintype.card_congr (Equiv.vectorEquivFin _ _), Fintype.card_fun]
  simp [Pin,Fintype.card_option,Fintype.card_prod,← Nat.mul_assoc]

/-- Even with duplicate deliveries and dead relays, counting the
admissible reconstructions costs only log₂(4m+1) bits per pin. -/
theorem count (Y : Finset (Matrix m))
    (h : ∀ y ∈ Y, ∃ p : Plan m, price p ≤ t ∧ output p = y) :
    Y.card ≤ (4*m+1)^t := by
  apply le_trans _ book_size
  apply card_le_card
  intro y hy
  obtain ⟨p,fee,rfl⟩ := h y hy
  exact in_book fee

/-- A collection of distinct projections admits a shorter description
when all outputs must supply at least w outside pairs. In particular q
can be ceil(w / B) for positive B. -/
theorem projected_count (Y : Finset (Matrix m)) (g : Finset (Fin m))
    (drop : ∀ n : ℕ, w ≤ n*B → q ≤ n)
    (h : ∀ y ∈ Y, ∃ p : Plan m, legal B p ∧ price p ≤ t ∧
        w ≤ ((output p).filter (fun x => x.1 ∉ g)).card ∧
        (output p).filter (fun x => x.1 ∈ g) = y) :
    Y.card ≤ (4*m+1)^(t-q) := by
  apply count
  intro y hy
  obtain ⟨p,ok,fee,need,rfl⟩ := h y hy
  obtain ⟨_,small,gap⟩ := deletion ok g
  have lost := drop _ (need.trans gap)
  exact ⟨keep g p,by omega,project _ _⟩

end
end Crease.Law.Relay
