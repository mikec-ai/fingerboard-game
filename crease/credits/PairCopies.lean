import Pairing

/-!
Enumerating the translated centers. Take the earlier gap as the high bit,
so the two halves have the same order and the upper half is a translation.
-/
namespace Crease.Credits.Pairs

variable {ys hs zs : List Nat}

theorem Separated.restrict (h : Separated ys hs) (subset : ∀ z ∈ zs, z ∈ ys) :
    Separated zs hs := by
  induction h with
  | nil => exact .nil
  | step pos gap span _ ih =>
    exact .step pos gap (fun x hx y hy => span x (subset x hx) y (subset y hy)) ih

def copies (ys : List Nat) : List Nat → List Nat
  | [] => ys
  | h :: hs =>
    let l := copies ys hs
    l ++ l.map (fun x => x+h)

theorem mem_copies (c : Nat) : c ∈ copies ys hs ↔
    ∃ y ∈ ys, ∃ u : List Nat, u.Sublist hs ∧ c = y + u.sum := by
  induction hs generalizing c with
  | nil =>
    constructor
    · intro hc
      exact ⟨c,hc,[],.slnil,by simp⟩
    · rintro ⟨y,hy,u,sub,rfl⟩
      cases sub
      simpa [copies] using hy
  | cons h hs ih =>
    rw [copies,List.mem_append,List.mem_map]
    constructor
    · rintro (mem | ⟨z,hz,rfl⟩)
      · obtain ⟨y,hy,u,sub,rfl⟩ := (ih _).mp mem
        exact ⟨y,hy,u,.cons _ sub,rfl⟩
      · obtain ⟨y,hy,u,sub,rfl⟩ := (ih _).mp hz
        exact ⟨y,hy,h::u,.cons₂ _ sub,by rw [List.sum_cons]; omega⟩
    · rintro ⟨y,hy,u,sub,rfl⟩
      cases sub with
      | cons _ sub => exact .inl ((ih _).mpr ⟨y,hy,_,sub,rfl⟩)
      | cons₂ _ sub =>
        exact .inr ⟨_,(ih _).mpr ⟨y,hy,_,sub,rfl⟩,by rw [List.sum_cons]; omega⟩

theorem size_copies (ys hs : List Nat) :
    (copies ys hs).length = 2^hs.length * ys.length := by
  induction hs with
  | nil => simp [copies]
  | cons h hs ih =>
    simp only [copies,List.length_append,List.length_map,List.length_cons,ih]
    rw [Nat.pow_succ, Nat.mul_comm _ 2, Nat.mul_assoc, Nat.two_mul]

theorem copies_spec (h : Separated ys hs) (nd : ys.Nodup) :
    (copies ys hs).Nodup ∧ (copies ys hs).length = 2^hs.length * ys.length ∧
    (∀ c, c ∈ copies ys hs ↔ ∃ y ∈ ys, ∃ u : List Nat, u.Sublist hs ∧ c = y + u.sum) := by
  refine ⟨?_,size_copies _ _,mem_copies⟩
  induction h with
  | nil => exact nd
  | @step w h hs pos gap span rest ih =>
    rw [copies]
    apply List.pairwise_append.mpr
    refine ⟨ih,List.pairwise_map.mpr (List.Pairwise.imp ?_ ih),?_⟩
    · intro x y neq eq
      exact neq (Nat.add_right_cancel eq)
    · intro x hx y hy eq
      obtain ⟨z,hz,rfl⟩ := List.mem_map.mp hy
      obtain ⟨a,ha,u,su,rfl⟩ := (mem_copies _).mp hx
      obtain ⟨b,hb,v,sv,rfl⟩ := (mem_copies _).mp hz
      have := sublist_sum su
      have := span a ha b hb
      omega

#print axioms copies_spec
#print axioms Separated.restrict

end Crease.Credits.Pairs
