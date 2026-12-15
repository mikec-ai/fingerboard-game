import GateWires

/-! A single family of tables covers every choice of clean scratch width.
All scratch bits are zero. Input coordinates are supplied one wire each.
This agrees exactly with the detector compiler's initialization. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
open scoped Classical
variable {I A S : Type}

def start (data : A → I → Bool) (a : A) : I ⊕ S → Bool
  | .inl i => data a i
  | .inr _ => false

def bits {n k : ℕ} (x : Addr n k) : Fin n ⊕ Fin k → Bool
  | .inl i => x.1 i
  | .inr i => x.2 i

theorem compiler_start {n k : ℕ} (J : Type) :
    (initial J : Addr n k → Wire n k J → Bool) = start bits := by
  funext a w
  rcases w with (i|j)|w <;> rfl

variable [DecidableEq I]

def Implemented (data : A → I → Bool) (T : ℕ) (f : A → Bool) : Prop :=
  ∃ (S : Type) (_ : DecidableEq S) (g : Circuit (I ⊕ S)),
    g.cost ≤ T ∧ table g (start data) = f

abbrev Bounded (I : Type) (T : ℕ) := I ⊕ Fin (3*T+1)

theorem reduce (data : A → I → Bool) (T : ℕ) (f : A → Bool) (h : Implemented data T f) :
    ∃ g : Circuit (Bounded I T), g.cost ≤ T ∧ table g (start data) = f := by
  obtain ⟨S,d,g,cheap,correct⟩ := h
  letI : DecidableEq S := d
  let s := touched g
  have room : Fintype.card s ≤ Fintype.card (Fin (3*T+1)) := by
    rw [Fintype.card_fin,Fintype.card_coe]
    exact (few g).trans (by omega)
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le room
  let idx (w : I ⊕ S) : Fin (3*T+1) := if h : w ∈ s then e ⟨w,h⟩ else 0
  let m : I ⊕ S → Bounded I T := fun w =>
    match w with
    | .inl i => .inl i
    | .inr _ => .inr (idx w)
  have inj : Set.InjOn m s := by
    intro x hx y hy eq
    change x ∈ s at hx
    change y ∈ s at hy
    cases x <;> cases y <;> simp only [m,idx,hx,hy,↓reduceDIte,Sum.inl.injEq,
      Sum.inr.injEq,reduceCtorEq] at eq ⊢
    · exact eq
    · exact Sum.inr.inj (congrArg Subtype.val (e.injective eq))
  obtain ⟨r,price,ok⟩ := transport g inj
  refine ⟨r,price.le.trans cheap,?_⟩
  rw [← correct]
  funext a
  refine (ok _ _ ?_).symm
  intro w _
  cases w <;> rfl

variable [Fintype I] [Fintype A]

def allTables (data : A → I → Bool) (T : ℕ) : Finset (A → Bool) :=
  univ.filter (Implemented data T)

def bound (w T : ℕ) := (T+1)^2 * (2^(T + 2*w + 1) * (w + T + 1)^T)

theorem unrestricted (data : A → I → Bool) (T : ℕ) :
    (allTables data T).card ≤ bound (Fintype.card I + (3*T+1)) T := by
  let init : A → Bounded I T → Bool := start data
  have cover : allTables data T ⊆ tables init T := by
    intro f hf
    exact mem_filter.mpr ⟨mem_univ _,reduce data T f (mem_filter.mp hf).2⟩
  have lim := count init T
  rw [show Fintype.card (Bounded I T) = Fintype.card I + (3*T+1) by simp [Bounded]] at lim
  exact (card_le_card cover).trans lim

#print axioms compiler_start
#print axioms reduce
#print axioms unrestricted
end
end Crease.Law.Gate.Version
