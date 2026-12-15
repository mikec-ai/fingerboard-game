import JoinMachine

/-!
Arbitrary nonadjacent lanes. Never cut through a shared dictionary entry:
retain both boundary pieces intact and charge their spill. The returned
metadata is exactly one length per original lane.
-/
namespace Crease.Law.Join
noncomputable section

def light (B : Nat) (p : Pool) := ∀ w ∈ p, wt w ≤ B
variable {B g n : Nat} {p z : Pool} {x y : Word}

theorem light.sum (h : light B p) : wt p.flatten ≤ p.length * B := by
  induction p with
  | nil => simp [wt]
  | cons w t ih =>
    have h1 := h w (by simp)
    have h2 := ih (fun u hu => h u (by simp [hu]))
    simp only [List.length_cons, List.flatten_cons, wt_append, Nat.succ_mul]
    omega

theorem light.tail (h : light B (x::p)) : light B p :=
  fun w hw => h w (List.mem_cons_of_mem _ hw)

theorem light.sub (h : light B p) (s : z ⊆ p) : light B z :=
  fun w hw => h w (s hw)

theorem capacity (hb : 1 ≤ B) (h : Prints B g x) : wt x ≤ (g+1)*B := by
  obtain ⟨i,p,z,l,s,_,rfl,e⟩ := normal h
  have a : light B z := fun _ m => l.small hb (s m)
  exact a.sum.trans (Nat.mul_le_mul_right B (by omega))

private theorem front (h : light B p) (eq : p.flatten = x ++ y) :
    ∃ q : Pool, ∃ u : Word, q ⊆ p ∧ q.length ≤ p.length ∧
      q.flatten = u ++ y ∧ u.length ≤ x.length ∧
      wt x + q.length * B ≤ p.length * B + B := by
  induction p generalizing x with
  | nil =>
    simp only [List.flatten_nil, List.nil_eq_append_iff] at eq
    obtain ⟨rfl,rfl⟩ := eq
    exact ⟨[],[],List.Subset.refl _,by simp,by simp,le_rfl,by simp [wt]⟩
  | cons w t ih =>
    have hw := h w (by simp)
    rw [List.flatten_cons] at eq
    rcases List.append_eq_append_iff.mp eq with ⟨r,rfl,e⟩|⟨r,rfl,e⟩
    · obtain ⟨q,u,s,z,e',le,c⟩ := ih h.tail e
      exact ⟨q,u,List.subset_cons_of_subset w s,by simp; omega,e',by simp; omega,by
        rw [wt_append,List.length_cons,Nat.succ_mul]; omega⟩
    · rw [wt_append] at hw
      exact ⟨_,x,List.Subset.refl _,le_rfl,List.flatten_cons.trans eq,le_rfl,by omega⟩

theorem erase_interval (h : light B p) {u : Word} (eq : p.flatten = u ++ (x ++ y)) :
    ∃ q : Pool, ∃ v : Word, q ⊆ p ∧ q.length ≤ p.length ∧
      q.flatten = u ++ (v ++ y) ∧ v.length ≤ x.length ∧
      wt x + q.length * B ≤ p.length * B + 2*B := by
  induction p generalizing u with
  | nil =>
    simp only [List.flatten_nil, List.nil_eq_append_iff,List.append_eq_nil_iff] at eq
    obtain ⟨rfl,rfl,rfl⟩ := eq
    exact ⟨[],[],List.Subset.refl _,by simp,by simp,le_rfl,by simp [wt]⟩
  | cons w t ih =>
    have hw := h w (by simp)
    rw [List.flatten_cons] at eq
    rcases List.append_eq_append_iff.mp eq with ⟨r,rfl,e⟩|⟨r,rfl,e⟩
    · obtain ⟨q,v,s,z,e',le,c⟩ := ih h.tail e
      exact ⟨w::q,v,List.cons_subset_cons _ s,by simp [z],by
        rw [List.flatten_cons,e',List.append_assoc],le,by
        simp only [List.length_cons,Nat.succ_mul]; omega⟩
    · rw [wt_append] at hw
      rcases List.append_eq_append_iff.mp e.symm with ⟨a,rfl,b⟩ | ⟨a,rfl,b⟩
      · obtain ⟨q,v,s,z,e',le,c⟩ := front h.tail b
        exact ⟨(u++r)::q,r++v,List.cons_subset_cons _ s,by simp [z],by
          simp only [List.flatten_cons,e',List.append_assoc],by simp [le],by
          rw [wt_append,List.length_cons,List.length_cons,Nat.succ_mul,Nat.succ_mul]; omega⟩
      · rw [wt_append] at hw
        exact ⟨_,x,List.Subset.refl _,le_rfl,List.flatten_cons.trans eq,le_rfl,by omega⟩

abbrev Lanes := List (Bool × Word)

def whole : Lanes → Word
  | [] => []
  | (_,x)::u => x ++ whole u

def view : Lanes → Word
  | [] => []
  | (b,x)::u => (if b then x else []) ++ view u

def skipped : Lanes → Nat
  | [] => 0
  | (b,x)::u => (if b then 0 else wt x) + skipped u

def select : List Bool → List Nat → Word → Word
  | b::mask,n::ns,w =>
      (if b then w.take n else []) ++ select mask ns (w.drop n)
  | _,_,_ => []

private theorem shrink (h : light B p) (u : Lanes) (a : Word)
    (eq : p.flatten = a ++ whole u) :
    ∃ q : Pool, ∃ v : Word, ∃ lengths : List Nat,
      q ⊆ p ∧ q.length ≤ p.length ∧ q.flatten = a ++ v ∧
      lengths.length = u.length ∧ lengths.sum ≤ (whole u).length ∧
      select (u.map Prod.fst) lengths v = view u ∧
      skipped u + q.length * B ≤ p.length * B + u.length*(2*B) := by
  induction u generalizing p a with
  | nil => exact ⟨p,[],[],List.Subset.refl _,le_rfl,eq,rfl,le_rfl,rfl,by simp [skipped]⟩
  | cons s t ih =>
    obtain ⟨b,w⟩ := s
    rw [whole] at eq
    have one : ∃ q : Pool, ∃ v : Word, q ⊆ p ∧ q.length ≤ p.length ∧
        q.flatten = a ++ (v ++ whole t) ∧ v.length ≤ w.length ∧
        (if b then v else []) = (if b then w else []) ∧
        (if b then 0 else wt w) + q.length*B ≤ p.length*B + 2*B := by
      cases b with
      | true => exact ⟨p,w,List.Subset.refl _,le_rfl,eq,le_rfl,rfl,by simp⟩
      | false =>
        obtain ⟨q,v,s,j,ev,len,pay⟩ := erase_interval h eq
        exact ⟨q,v,s,j,ev,len,rfl,pay⟩
    obtain ⟨q,v,s,j,ev,len,chosen,pay⟩ := one
    obtain ⟨r,w',ns,z,zl,e',nl,nl',chosen',pay'⟩ :=
      ih (h.sub s) (a++v) (by rwa [List.append_assoc])
    refine ⟨r,v++w',v.length::ns,List.Subset.trans z s,zl.trans j,
      by rwa [← List.append_assoc],by simp [nl],by simp [whole]; omega,?_,?_⟩
    · simp only [List.map_cons, select, view,List.take_left,List.drop_left,chosen',chosen]
    · rw [skipped,List.length_cons,Nat.succ_mul]
      omega

theorem erase_lanes (hb : 1 ≤ B) (u : Lanes) (h : Prints B g (whole u))
    (live : view u ≠ []) :
    ∃ f : Nat, ∃ v : Word, ∃ lengths : List Nat,
      Prints B f v ∧ f ≤ g ∧ lengths.length = u.length ∧
      lengths.sum ≤ (whole u).length ∧
      select (u.map Prod.fst) lengths v = view u ∧
      skipped u + f*B ≤ g*B + u.length*(2*B) := by
  obtain ⟨i,p,z,l,s,_,e,le⟩ := normal h
  have small : light B z := fun _ m => l.small hb (s m)
  obtain ⟨q,v,ns,sub,ql,eq,a,b,c,d⟩ := shrink small u [] (by simpa)
  rw [List.nil_append] at eq
  subst v
  have ne : q ≠ [] := by
    rintro rfl
    have nil : ∀ mask lengths, select mask lengths [] = [] := by
      intro mask
      induction mask with
      | nil => intro lengths; rfl
      | cons x t ih =>
        intro lengths
        cases lengths <;> simp [select,ih]
    exact live (c.symm.trans (nil _ _))
  have pos : 0 < q.length := List.length_pos_of_ne_nil ne
  let f := i + q.length - 1
  have sum : f+1 = i+q.length := by unfold f; omega
  have room : f+z.length ≤ g+q.length := by omega
  have pay := Nat.mul_le_mul_right B room
  rw [Nat.add_mul,Nat.add_mul] at pay
  exact ⟨f,_,ns,compile l q (List.Subset.trans sub s) ne sum.ge,by omega,a,b,c,by omega⟩

end
end Crease.Law.Join
