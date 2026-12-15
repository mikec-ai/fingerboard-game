import JoinCut

/-!
A postfix description of actual outputs. True flags fetch one reference
from the history, false flags join the two top stack values. Only references
need addresses. A dictionary gate that has already been visited is free of
further expansion even if the source program contained duplicate entries.
-/
namespace Crease.Law.Join
noncomputable section

def eval : List Bool → List Nat → Pool → Pool → Word
  | [],_,_,stack => stack.headD []
  | true::flags,i::is,hist,stack =>
      eval flags is hist (hist.getD i [] :: stack)
  | false::flags,is,hist,y::x::stack =>
      eval flags is ((x++y)::hist) ((x++y)::stack)
  | _,_,_,_ => []

def Trace (s t : Pool) (x : Word) (n : Nat) : Prop :=
  s ⊆ t ∧ x ∈ t ∧ t.length = s.length + n ∧
  ∃ flags : List Bool, ∃ refs : List Nat,
    flags.length = 2*n+1 ∧ refs.length = n+1 ∧
    (∀ i ∈ refs, i < t.length) ∧
    ∀ a b st, eval (flags++a) (refs++b) s st = eval a b t (x::st)

variable {B g n k : Nat} {p s t u z : Pool} {x y : Word}

theorem reference (h : x ∈ s) : Trace s s x 0 := by
  obtain ⟨i,len,e⟩ := List.mem_iff_getElem.mp h
  refine ⟨List.Subset.refl _,h,rfl,[true],[i],rfl,rfl,by simpa,?_⟩
  intro a b st
  simp [eval,List.getD_eq_getElem?_getD,len,e]

theorem combine (left : Trace s t x k) (right : Trace t u y n) :
    Trace s ((x++y)::u) (x++y) (k+n+1) := by
  obtain ⟨st,_,le,la,lb,la',lb',mem,L⟩ := left
  obtain ⟨tu,_,le',ra,rb,ra',rb',mem',R⟩ := right
  refine ⟨List.subset_cons_of_subset _ (List.Subset.trans st tu),by simp,by simp; omega,
    (la++ra++[false]),lb++rb,by simp; omega,by simp; omega,?_,?_⟩
  · intro i h
    rw [List.length_cons]
    rcases List.mem_append.mp h with a|b
    · have := mem _ a; omega
    · have := mem' _ b; omega
  · intro a b w
    simp only [List.append_assoc, L, R, List.cons_append,List.nil_append,eval]

def unpaid (p s : Pool) : Nat := (p.filter (fun x => decide (x ∉ s))).length

theorem unpaid_mono (le : s ⊆ t) (p : Pool) : unpaid p t ≤ unpaid p s := by
  induction p with
  | nil => exact le_rfl
  | cons w p ih =>
    have : unpaid (w::p) t = unpaid p t + (if w ∈ t then 0 else 1) := by
      by_cases h : w ∈ t <;> simp [unpaid,h]
    have that : unpaid (w::p) s = unpaid p s + (if w ∈ s then 0 else 1) := by
      by_cases h : w ∈ s <;> simp [unpaid,h]
    rw [this,that]
    by_cases h : w ∈ s
    · simp [h,le h,ih]
    · split <;> simp [h] <;> omega

theorem Library.encode (l : Library B n p) (base : letters ⊆ s) (mem : x ∈ p) :
    ∃ t k, Trace s t x k ∧ k + unpaid p t ≤ unpaid p s := by
  induction l generalizing s x with
  | start => exact ⟨_,_,reference (base mem),by simp⟩
  | @step n p a b _ la lb _ ih =>
    by_cases old : x ∈ s
    · exact ⟨_,_,reference old,by simp⟩
    rcases List.mem_cons.mp mem with rfl|m
    · obtain ⟨v,f,F,h⟩ := ih base la
      obtain ⟨w,d,D,r⟩ := ih (List.Subset.trans base F.1) lb
      refine ⟨_,_,combine F D,?_⟩
      have lt := unpaid_mono (List.subset_cons_of_subset (a++b) (List.Subset.refl w)) p
      have : unpaid ((a++b)::p) ((a++b)::w) = unpaid p ((a++b)::w) := by
        simp [unpaid]
      have that : unpaid ((a++b)::p) s = unpaid p s + 1 := by simp [unpaid,old]
      rw [this,that]
      omega
    · obtain ⟨v,f,F,h⟩ := ih base m
      refine ⟨v,f,F,?_⟩
      by_cases c : a++b ∈ s
      · simpa [unpaid,c,F.1 c] using h
      · have that : unpaid ((a++b)::p) s = unpaid p s + 1 := by simp [unpaid,c]
        rw [that]
        have : unpaid ((a++b)::p) v ≤ unpaid p v + 1 := by
          by_cases j : a++b ∈ v <;> simp [unpaid,j]
        omega

theorem encode_list (l : Library B n p) (base : letters ⊆ s)
    (m : z ⊆ p) (ne : z ≠ []) :
    ∃ t k, Trace s t z.flatten k ∧ k + unpaid p t + 1 ≤ unpaid p s + z.length := by
  induction z generalizing s with
  | nil => contradiction
  | cons w z ih =>
    have mw : w ∈ p := m (List.mem_cons_self)
    obtain ⟨v,f,F,h⟩ := l.encode base mw
    by_cases hz : z = []
    · subst z
      exact ⟨v,f,by simpa using F,by simp; omega⟩
    have sub : z ⊆ p := List.Subset.trans (List.subset_cons_of_subset _ (List.Subset.refl _)) m
    obtain ⟨u,d,D,r⟩ := ih (List.Subset.trans base F.1) sub hz
    have lt := unpaid_mono (List.subset_cons_of_subset (w++z.flatten) (List.Subset.refl u)) p
    rw [List.flatten_cons,List.length_cons]
    exact ⟨_,_,combine F D,by omega⟩

theorem Library.debt (l : Library B n p) : unpaid p letters ≤ n := by
  induction l with
  | start => simp [unpaid, letters]
  | @step n p a b _ _ _ _ ih =>
    by_cases h : a++b ∈ letters <;> simp [unpaid,h] at ih ⊢ <;> omega

theorem transcript (w : Prints B g x) :
    ∃ k ≤ g, ∃ flags : List Bool, ∃ refs : List Nat,
      flags.length = 2*k+1 ∧ refs.length = k+1 ∧
      (∀ i ∈ refs, i < g+2) ∧ eval flags refs letters [] = x := by
  obtain ⟨n,p,z,l,m,ne,rfl,le⟩ := normal w
  obtain ⟨t,k,⟨_,_,len,f,r,fl,rl,h,e⟩,cost⟩ := encode_list l (List.Subset.refl _) m ne
  have := l.debt
  have size : letters.length = 2 := rfl
  exact ⟨k,by omega,f,r,fl,rl,fun i hi => by have := h i hi; omega,
    by simpa [eval] using e [] [] []⟩

end
end Crease.Law.Join
