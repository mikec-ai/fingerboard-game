import Mathlib.Data.List.Perm.Basic
import Mathlib.Data.List.TakeDrop

/-!
A join costs one. A reusable dictionary is built from the two free letters.
Outputs above weight B live in a multiset of single-use registers, implemented
as a list with deletion at arbitrary positions. Slots count with multiplicity.
Separate gates may compute identical words. Dead gates cost one as usual.
-/
namespace Crease.Law.Join
noncomputable section

abbrev Word := List Bool
abbrev Pool := List Word

def wt (w : Word) : Nat := w.count true

@[simp] theorem wt_append (x y : Word) : wt (x ++ y) = wt x + wt y :=
  List.count_append

def letters : Pool := [[false], [true]]

/-- An input slot either reads a reusable part for free, or consumes one
linear resource, even if another slot of this gate requests the same word. -/
inductive Take (p : Pool) : Pool → Word → Pool → Prop where
  | copy {x h} (mem : x ∈ p) : Take p h x h
  | head {x h} : Take p (x :: h) x h
  | skip {x h t} (w : Word) : Take p h x t → Take p (w :: h) x (w :: t)

/-- A state contains actual binary words. No subtree or cut information is
available to a gate. An under-budget join cannot have any over-budget input. -/
inductive Reach (B : Nat) : Nat → Pool → Pool → Prop where
  | start : Reach B 0 letters []
  | cache {n p h x y} : Reach B n p h →
      x ∈ p → y ∈ p → wt (x ++ y) ≤ B → Reach B (n+1) ((x ++ y)::p) h
  | linear {n p h x t y u} : Reach B n p h →
      Take p h x t → Take p t y u → B < wt (x ++ y) →
      Reach B (n+1) p ((x ++ y)::u)

/-- Output is a named part, with no extra decoding operation. -/
def Prints (B g : Nat) (x : Word) : Prop :=
  ∃ n p h, Reach B n p h ∧ n ≤ g ∧ (x ∈ p ∨ x ∈ h)

/-- A dictionary build charges even duplicate entries. -/
inductive Library (B : Nat) : Nat → Pool → Prop where
  | start : Library B 0 letters
  | step {n p x y} : Library B n p → x ∈ p → y ∈ p → wt (x ++ y) ≤ B →
      Library B (n+1) ((x ++ y)::p)

variable {B g n k : Nat} {p h t : Pool} {x y : Word}

theorem Library.run (l : Library B n p) : Reach B n p [] := by
  induction l with
  | start => exact .start
  | step _ a b c ih => exact .cache ih a b c

theorem Library.small (l : Library B n p) (hb : 1 ≤ B) (a : x ∈ p) :
    wt x ≤ B := by
  induction l with
  | start =>
    simp [letters] at a
    rcases a with rfl|rfl <;> simp [wt, hb]
  | step _ _ _ c ih =>
    rcases List.mem_cons.mp a with rfl|d
    · exact c
    · exact ih d

theorem Library.lit (l : Library B n p) (z : Bool) : [z] ∈ p := by
  induction l with
  | start => cases z <;> simp [letters]
  | step _ _ _ _ ih => exact List.mem_cons_of_mem _ ih

theorem Reach.heavy (r : Reach B n p h) (a : x ∈ h) : B < wt x := by
  have mem : ∀ {p h x t}, Take p h x t → t ⊆ h := by
    intro _ _ _ _ q
    induction q with
    | copy => exact List.Subset.refl _
    | head => exact List.subset_cons_of_subset _ (List.Subset.refl _)
    | skip _ _ ih => exact List.cons_subset_cons _ ih
  induction r with
  | start => contradiction
  | cache _ _ _ _ ih => exact ih a
  | linear _ i j c ih =>
    rcases List.mem_cons.mp a with rfl|d
    · exact c
    · exact ih (mem i (mem j d))

/-- A stack entry admits a nonempty list of dictionary pieces, with its
internal joins charged separately. -/
def Chain (p : Pool) (x : Word) (k : Nat) : Prop :=
  ∃ z : Pool, z ⊆ p ∧ z.flatten = x ∧ z.length = k+1

theorem chain_one (a : x ∈ p) : Chain p x 0 :=
  ⟨[x], by simpa, by simp, rfl⟩

theorem Chain.pair (a : Chain p x k) (b : Chain p y n) :
    Chain p (x ++ y) (k+n+1) := by
  obtain ⟨u,hu,rfl,len⟩ := a
  obtain ⟨v,hv,rfl,len'⟩ := b
  exact ⟨u ++ v, List.append_subset.mpr ⟨hu,hv⟩, List.flatten_append, by simp; omega⟩

inductive Ledger (p : Pool) : Pool → Nat → Prop where
  | nil : Ledger p [] 0
  | cons {x h k l} : Chain p x k → Ledger p h l → Ledger p (x::h) (k+l)

theorem Ledger.add (r : Ledger p h n) (w : Word) : Ledger (w::p) h n := by
  induction r with
  | nil => exact .nil
  | cons z _ ih =>
    obtain ⟨u,a,b,c⟩ := z
    exact .cons ⟨u,List.subset_cons_of_subset w a,b,c⟩ ih

theorem Ledger.pop (q : Take p h x t) (r : Ledger p h n) :
    ∃ k l, Chain p x k ∧ Ledger p t l ∧ n = k+l := by
  induction q generalizing n with
  | copy a => exact ⟨0,n,chain_one a,r,by simp⟩
  | head => cases r with | cons z f => exact ⟨_,_,z,f,rfl⟩
  | skip _ _ ih =>
    cases r with
    | cons z f =>
      obtain ⟨k,l,c,r,e⟩ := ih f
      exact ⟨k,_,c,.cons z r,by omega⟩

theorem ledger (r : Reach B n p h) :
    ∃ i j, Library B i p ∧ Ledger p h j ∧ n = i + j := by
  induction r with
  | start => exact ⟨0,0,.start,.nil,rfl⟩
  | cache _ a b c ih =>
    obtain ⟨i,j,L,M,e⟩ := ih
    exact ⟨i+1,j,.step L a b c,M.add _,by omega⟩
  | linear _ a b _ ih =>
    obtain ⟨i,j,L,M,e⟩ := ih
    obtain ⟨d,f,U,V,ef⟩ := M.pop a
    obtain ⟨s,t,W,Z,eg⟩ := V.pop b
    exact ⟨i,_,L,.cons (U.pair W) Z,by omega⟩

theorem Ledger.get (h : Ledger p t n) (a : x ∈ t) :
    ∃ k, Chain p x k ∧ k ≤ n := by
  induction h with
  | nil => contradiction
  | cons r _ ih =>
    rcases List.mem_cons.mp a with rfl|b
    · exact ⟨_,r,by omega⟩
    · obtain ⟨k,hk,le⟩ := ih b
      exact ⟨k,hk,by omega⟩

theorem normal (h : Prints B g x) :
    ∃ i p z, Library B i p ∧ z ⊆ p ∧ z ≠ [] ∧ z.flatten = x ∧ i + z.length ≤ g+1 := by
  obtain ⟨n,p,h,r,le,m⟩ := h
  obtain ⟨i,j,L,M,e⟩ := ledger r
  have : ∃ k, Chain p x k ∧ k ≤ j := by
    rcases m with a|b
    · exact ⟨0,chain_one a,Nat.zero_le _⟩
    · exact M.get b
  obtain ⟨k,⟨z,s,eq,len⟩,b⟩ := this
  exact ⟨i,p,z,L,s,by rintro rfl; simp at len,eq,by omega⟩

/-- Append dictionary pieces one at a time to the current head. -/
theorem extend (r : Reach B n p h) (a : x ∈ p ∨ x ∈ h) (z : Pool) (s : z ⊆ p) :
    Prints B (n+z.length) (x ++ z.flatten) := by
  induction z generalizing n p h x with
  | nil => exact ⟨n,p,h,r,by simp,by simpa⟩
  | cons y t ih =>
    have hy := s (List.mem_cons_self (a:=y) (l:=t))
    have ht : t ⊆ p := List.Subset.trans (List.subset_cons_of_subset _ (List.Subset.refl _)) s
    have take : ∃ u, Take p h x u := by
      rcases a with c|d
      · exact ⟨_,.copy c⟩
      · clear r
        induction h with
        | nil => contradiction
        | cons w v hi =>
          rcases List.mem_cons.mp d with rfl|m
          · exact ⟨_,.head⟩
          · obtain ⟨u,i⟩ := hi m
            exact ⟨_,.skip _ i⟩
    rw [List.flatten_cons, ← List.append_assoc, List.length_cons, ← Nat.add_assoc,
        Nat.add_right_comm]
    by_cases hi : B < wt (x ++ y)
    · obtain ⟨u,i⟩ := take
      exact ih (.linear r i (.copy hy) hi) (Or.inr (List.mem_cons_self)) ht
    · have m : x ∈ p := a.resolve_right fun j => by
        have := r.heavy j
        rw [wt_append] at hi
        omega
      exact ih (.cache r m hy (Nat.le_of_not_gt hi)) (Or.inl (List.mem_cons_self))
        (List.subset_cons_of_subset _ ht)

theorem compile (l : Library B n p) (z : Pool) (s : z ⊆ p)
    (ne : z ≠ []) (le : n + z.length ≤ g+1) : Prints B g z.flatten := by
  cases z with
  | nil => contradiction
  | cons x t =>
    obtain ⟨k,v,u,r,price,h⟩ :=
      extend l.run (Or.inl (s (List.mem_cons_self))) t
        (List.Subset.trans (List.subset_cons_of_subset _ (List.Subset.refl _)) s)
    exact ⟨k,v,u,r,by simp at le; omega,by simpa using h⟩

theorem normal_iff :
    Prints B g x ↔
    ∃ i p z, Library B i p ∧ z ⊆ p ∧ z ≠ [] ∧ z.flatten = x ∧ i + z.length ≤ g+1 := by
  refine ⟨normal,?_⟩
  rintro ⟨i,p,z,l,s,ne,rfl,le⟩
  exact compile l z s ne le

end
end Crease.Law.Join
