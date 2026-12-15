import GateCompiler

/-! A finite pooling construction. Each low address belongs to a slot.
Inside a slot mark one segment as data and the rest as constant ones.
A shared readout gate serves both whenever its joint load fits. All
overflows are split, with one extra charged readout per such slot.
The generator tables contain every s-bit word, independently of the
target. Arbitrarily many high rows may use the same tables. -/
namespace Crease.Law.Gate
noncomputable section
open Finset
open scoped Classical
variable {J I : Type} {n k s : ℕ}

theorem render_append (F : J → Bits k → Bool) (x : Addr n k)
    (l r : List (Piece n J)) :
    render F x (l++r) = (render F x l ^^ render F x r) := by
  induction l with
  | nil => simp [render]
  | cons p l ih => simp only [List.cons_append,render,ih,Bool.xor_assoc]

theorem render_unique (F : J → Bits k → Bool) (x : Addr n k)
    (rows : I → List (Piece n J)) (l : List I) (key : I) (out : Bool)
    (hit : render F x (rows key) = out)
    (miss : ∀ i, key ≠ i → render F x (rows i) = false)
    (nd : l.Nodup) :
    render F x (l.flatMap rows) = if key ∈ l then out else false := by
  induction l with
  | nil => simp [render]
  | cons i l ih =>
    obtain ⟨absent,unique⟩ := List.nodup_cons.mp nd
    rw [List.flatMap_cons,render_append,ih unique]
    by_cases eq : key = i
    · subst i; simp [hit,absent]
    · simp [miss _ eq,eq]

theorem weight_le {A : Type} [Fintype A] {u v : A → Bool}
    (sub : ∀ a, u a = true → v a = true) : weight u ≤ weight v :=
  card_le_card fun _ ha => mem_filter.mpr ⟨mem_univ _,sub _ (mem_filter.mp ha).2⟩

/-- A column is fixed when it has no data index. No assumption about
the order of columns within a row or slots within a column is made. -/
structure Layout (J : Type) (k s : ℕ) where
  slot : Bits k → J
  source : Bits k → Option (Fin s)

namespace Layout

abbrev Label (J : Type) (s : ℕ) := J × Bits s × Option Bool

def value (L : Layout J k s) (u : Bits s) (y : Bits k) : Bool :=
  match L.source y with
  | none => true
  | some i => u i

def output (L : Layout J k s) (u : Piece n J → Bits s) (x : Addr n k) : Bool :=
  L.value (u (x.1,L.slot x.2)) x.2

/-- none uses both segments, true data only, false fixed positions only. -/
def eligible (L : Layout J k s) (mode : Option Bool) (y : Bits k) : Bool :=
  match mode with
  | none => true
  | some b => decide ((L.source y).isSome = b)

def library (L : Layout J k s) (r : Label J s) (y : Bits k) : Bool :=
  decide (L.slot y = r.1) && L.eligible r.2.2 y && L.value r.2.1 y

def SeparateFits (L : Layout J k s) (B : ℕ) : Prop :=
  ∀ j b, weight (fun y => decide (L.slot y = j) && L.eligible (some b) y) ≤ B

def load (L : Layout J k s) (j : J) (v : Bits s) := weight (L.library (j,v,none))

def ticket (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s) (a : Piece n J) :
    List (Piece n (Label J s)) :=
  if L.load a.2 (u a) ≤ B then [(a.1,a.2,u a,none)]
  else [(a.1,a.2,u a,some true),(a.1,a.2,u a,some false)]

theorem paid (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s) (a : Piece n J)
    (fit : L.SeparateFits B) :
    ∀ r ∈ L.ticket B u a, weight (L.library r.2) ≤ B := by
  intro r hr
  have sub (b : Bool) : weight (L.library (a.2,u a,some b)) ≤ B := by
    refine (weight_le ?_).trans (fit a.2 b)
    intro y hy
    exact (Bool.and_eq_true _ _ |>.mp hy).1
  unfold ticket at hr
  split at hr
  · rename_i ok
    simp only [List.mem_singleton] at hr
    subst r
    exact ok
  · simp only [List.mem_cons,List.mem_singleton,List.not_mem_nil,or_false] at hr
    rcases hr with rfl|rfl
    · exact sub true
    · exact sub false

theorem together (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s)
    (x : Addr n k) (a : Piece n J) :
    render L.library x (L.ticket B u a) =
      (decide (x.1 = a.1) && decide (L.slot x.2 = a.2) && L.value (u a) x.2) := by
  unfold ticket
  split
  · simp [render,fires,library,eligible,Bool.and_assoc]
  · simp only [render,fires,library,eligible,Bool.xor_false]
    cases decide (x.1 = a.1) <;> cases decide (L.slot x.2 = a.2) <;>
      cases L.value (u a) x.2 <;> cases (L.source x.2).isSome <;> rfl

variable [Fintype J]

def issue (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s) :=
  (univ : Finset (Piece n J)).toList.flatMap (L.ticket B u)

def overflows (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s) :=
  (univ.filter fun a => B < L.load a.2 (u a)).card

theorem wrote (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s)
    (x : Addr n k) :
    render L.library x (L.issue B u) = L.output u x := by
  let key : Piece n J := (x.1,L.slot x.2)
  have hit : render L.library x (L.ticket B u key) = L.output u x := by
    simp [together,key,output]
  have miss (i : Piece n J) (ne : key ≠ i) :
      render L.library x (L.ticket B u i) = false := by
    rw [together]
    by_cases eq : x.1 = i.1
    · have diff : L.slot x.2 ≠ i.2 := fun h => ne (Prod.ext eq h)
      simp [diff]
    · simp [eq]
  rw [issue,render_unique _ _ _ _ key _ hit miss (nodup_toList _)]
  simp

theorem ticket_count (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s) :
    (L.issue B u).length = 2^n * Fintype.card J + L.overflows B u := by
  let over := fun a : Piece n J => decide (B < L.load a.2 (u a))
  have size (xs : List (Piece n J)) :
      (xs.flatMap (L.ticket B u)).length = xs.length + (xs.filter over).length := by
    induction xs with
    | nil => simp
    | cons i xs ih =>
      rw [List.flatMap_cons,List.length_append,ih]
      by_cases h : L.load i.2 (u i) ≤ B
      · simp [ticket,h,over,Nat.not_lt.mpr h]; omega
      · simp [ticket,h,over,Nat.lt_of_not_ge h]; omega
  have nod := (nodup_toList (univ : Finset (Piece n J))).filter over
  rw [issue,size,← List.toFinset_card_of_nodup nod,List.toFinset_filter,toList_toFinset]
  simp [over,overflows,Piece,Bits,Fintype.card_fun]

/-- No layout-dependent routing oracle is assumed. Each low mask uses paid
CNOTs from its column indicators. Each overweight slot pays one extra toggle.
The only initial bits are input data, zero work bits and the target. -/
theorem pooled_oracle (L : Layout J k s) (B : ℕ) (u : Piece n J → Bits s)
    (fit : L.SeparateFits B) :
    ∃ g : Circuit (Wire n k (Label J s)),
      g.cost ≤ 2 * budget n k (Fintype.card J * (2^s * 3)) +
        (2^n * Fintype.card J + L.overflows B u) ∧
      Capped g (initial (Label J s)) B ∧
      ∀ x : Addr n k, ∀ z : Bool,
        execute g.prep g.readout (initial (Label J s) x) z =
          (initial (Label J s) x, z ^^ L.output u x) := by
  have cap : ∀ r ∈ L.issue B u, weight (L.library r.2) ≤ B := by
    intro r hr
    obtain ⟨i,_,mem⟩ := List.mem_flatMap.mp hr
    exact L.paid _ _ i fit r mem
  obtain ⟨g,price,ok,write⟩ := native_compiler L.library (L.issue B u) B cap
  have card : Fintype.card (Label J s) = Fintype.card J * (2^s * 3) := by
    simp [Label,Bits,Fintype.card_fun,Fintype.card_option]
  rw [card,ticket_count] at price
  exact ⟨g,price,ok,fun x z => by rw [write,wrote]⟩

end Layout
#print axioms Layout.pooled_oracle

end
end Crease.Law.Gate
