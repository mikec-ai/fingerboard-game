import Std

namespace Crease.Credits

variable {A B : Type}

def total (xs : List A) (f : A → Nat) := (xs.map f).sum

@[simp] theorem tn (f : A → Nat) : total [] f = 0 := rfl
@[simp] theorem tc (a : A) (xs : List A) (f : A → Nat) :
    total (a::xs) f = f a + total xs f := by simp [total]

theorem tplus (xs : List A) (f g : A → Nat) :
    total xs (fun x => f x + g x) = total xs f + total xs g := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp only [tc, ih]; omega

theorem tmul (xs : List A) (k : Nat) (f : A → Nat) :
    total xs (fun x => k * f x) = k * total xs f := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.left_distrib]

theorem tconst (xs : List A) (k : Nat) :
    total xs (fun _ => k) = xs.length * k := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.succ_mul, Nat.add_comm]

theorem tmono {xs : List A} {f g : A → Nat} (h : ∀ x ∈ xs, f x ≤ g x) :
    total xs f ≤ total xs g := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    exact Nat.add_le_add (h x (by simp)) (ih (fun y hy => h y (by simp [hy])))

theorem tcongr {xs : List A} {f g : A → Nat} (h : ∀ x ∈ xs, f x = g x) :
    total xs f = total xs g :=
  Nat.le_antisymm (tmono fun x hx => Nat.le_of_eq (h x hx))
    (tmono fun x hx => Nat.le_of_eq (h x hx).symm)

theorem tswap (xs : List A) (ys : List B) (f : A → B → Nat) :
    total xs (fun x => total ys (f x)) = total ys (fun y => total xs (fun x => f x y)) := by
  induction xs with
  | nil => simp [tconst]
  | cons x xs ih =>
    rw [tc, ih]
    simp only [tc]
    exact (tplus ys (f x) _).symm

theorem tfilt (xs : List A) (p : A → Bool) (f : A → Nat) :
    total (xs.filter p) f = total xs (fun x => if p x then f x else 0) := by
  induction xs with
  | nil => simp
  | cons x xs ih => cases h : p x <;> simp [List.filter_cons,h,ih]

theorem keepDistinct {xs : List A} (h : xs.Nodup) (p : A → Bool) :
    (xs.filter p).Nodup := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    obtain ⟨hn,nd⟩ := List.nodup_cons.mp h
    cases hk : p x <;> simp [List.filter_cons,hk,ih nd,hn]

/-- A stable arg max. Keep the first value on ties, including at zero. -/
def pick (f : A → Nat) : List A → Option A
  | [] => none
  | x::xs =>
    match pick f xs with
    | none => some x
    | some y => if f y ≤ f x then some x else some y

theorem picked (f : A → Nat) (xs : List A) :
    match pick f xs with
    | none => xs = []
    | some r => r ∈ xs ∧ ∀ x ∈ xs, f x ≤ f r := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [pick]
    cases he : pick f xs with
    | none => rw [he] at ih; change xs = [] at ih; simp [ih]
    | some y =>
      rw [he] at ih
      change y ∈ xs ∧ ∀ z ∈ xs, f z ≤ f y at ih
      by_cases hp : f y ≤ f x
      · simp only [if_pos hp, List.mem_cons]
        exact ⟨Or.inl trivial, fun z hz => hz.elim (fun e => by subst z; exact Nat.le_refl _)
          (fun h => Nat.le_trans (ih.2 z h) (by assumption))⟩
      · simp only [if_neg hp, List.mem_cons]
        exact ⟨Or.inr ih.1, fun z hz => hz.elim (fun e => by subst z; omega) (ih.2 z)⟩

theorem card_le {a b : List Nat} (ha : a.Nodup)
    (inside : ∀ x ∈ a, x ∈ b) : a.length ≤ b.length := by
  induction a generalizing b with
  | nil => simp
  | cons x xs ih =>
    obtain ⟨hx,nd⟩ := List.nodup_cons.mp ha
    have xb := inside x (by simp)
    have rest := ih (b := b.erase x) nd (by
      intro y hy
      have ne : y ≠ x := by rintro rfl; exact hx hy
      exact (List.mem_erase_of_ne ne).mpr (inside y (by simp [hy])))
    rw [List.length_erase_of_mem xb] at rest
    cases b with
    | nil => simp at xb
    | cons => simp only [List.length_cons] at *; omega

#print axioms card_le
end Crease.Credits
