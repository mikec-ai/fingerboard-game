import Geometry

/-!
Counting without a finite universe of material points. Sites are a finite
sample of the line. The occupancy bound also holds if individual points
are free to stay behind on every turn.
-/

namespace Crease.Reset

def sites (n : Nat) := (List.range n).map (fun i : Nat => (i : Int) + 1)

theorem mem_sites {n : Nat} {x : Int} :
    x ∈ sites n ↔ 1 ≤ x ∧ x ≤ (n : Int) := by
  simp [sites]
  constructor
  · rintro ⟨i, hi, rfl⟩; omega
  · intro h; exact ⟨(x-1).toNat, by omega, by omega⟩

theorem sites_unique (n : Nat) : (sites n).Nodup :=
  List.Pairwise.map _ (by intro a b ne; dsimp; omega) List.nodup_range

-- Injection into a target list. No distinctness required of the target.
private theorem embeds {xs ys : List Int} (nd : xs.Nodup)
    (inside : ∀ x ∈ xs, x ∈ ys) : xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => simp
  | cons a xs ih =>
    obtain ⟨fresh, tail⟩ := List.nodup_cons.mp nd
    have mem := inside a (by simp)
    have bound := ih (ys := ys.erase a) tail (by
      intro x m
      have ne : x ≠ a := by rintro rfl; contradiction
      exact (List.mem_erase_of_ne ne).mpr (inside _ (by simp [m])))
    rw [List.length_erase_of_mem mem] at bound
    have pos : ys ≠ [] := by rintro rfl; simp at mem
    simp only [List.length_cons]
    have : 0 < ys.length := List.length_pos_iff.mpr pos
    omega

theorem inject_count {xs ys : List Int} {p q : Int → Bool} (f : Int → Int)
    (inj : ∀ x y, x ≠ y → f x ≠ f y) (nd : xs.Nodup)
    (hit : ∀ x ∈ xs, p x → f x ∈ ys ∧ q (f x)) :
    xs.countP p ≤ ys.countP q := by
  rw [List.countP_eq_length_filter, List.countP_eq_length_filter,
      ← List.length_map (f := f)]
  apply embeds (List.Pairwise.map _ inj (List.Pairwise.filter p nd))
  intro z m
  obtain ⟨x, xm, rfl⟩ := List.mem_map.mp m
  exact List.mem_filter.mpr (hit x (List.mem_filter.mp xm).1 (List.mem_filter.mp xm).2)

theorem one_site {xs : List Int} (nd : xs.Nodup) (y : Int) :
    xs.countP (fun x => decide (x = y)) ≤ 1 := by
  rw [List.countP_eq_length_filter]
  apply embeds (ys := [y]) (List.Pairwise.filter _ nd)
  intro x m; simpa using (List.mem_filter.mp m).2

theorem union_bound (xs : List Int) {p q r : Int → Bool}
    (sub : ∀ x, p x → q x ∨ r x) :
    xs.countP p ≤ xs.countP q + xs.countP r := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.countP_cons]
    have := sub x
    split <;> split <;> split <;> first | omega | simp_all

theorem partition (xs : List Int) {p q r : Int → Bool}
    (cover : ∀ x, p x = (q x || r x)) (disjoint : ∀ x, q x → ¬r x) :
    xs.countP p = xs.countP q + xs.countP r := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have := disjoint x
    simp only [List.countP_cons, cover x, Bool.or_eq_true]
    split <;> split <;> split <;> first | omega | simp_all

def Load (xs : List Int) (pos : Int → Int) (b : Nat) :=
  ∀ h, xs.countP (fun x => decide (pos x = h)) ≤ b

theorem load_step {xs : List Int} {p q : Int → Int} {b : Nat} (h : Int)
    (old : Load xs p b) (move : ∀ x, q x = p x ∨ q x = 2*h-p x) :
    Load xs q (2*b) := by
  intro y
  have le := union_bound xs (p := fun x => decide (q x = y))
    (q := fun x => decide (p x = y)) (r := fun x => decide (p x = 2*h-y))
    (by intro x; simp only [decide_eq_true_eq]; have := move x; omega)
  have := old y
  have := old (2*h-y)
  omega

def Bounded (xs : List Int) (f : Frame) (k : Nat) : Prop :=
  Load xs f.pos (2^k) ∧ xs.countP (fun x => (f.ink x).isSome) + 1 ≤ 2^k

theorem bounded_step {xs : List Int} {f : Frame} {k : Nat}
    (ok : Bounded xs f k) (t : Turn) : Bounded xs (turn f t) (k+1) := by
  rw [Bounded, Nat.pow_succ']
  constructor
  · apply load_step t.h ok.1
    intro x
    change bend t (f.pos x) = _ ∨ bend t (f.pos x) = _
    unfold bend; split <;> split <;> simp
  · have le := union_bound xs (p := fun x => ((turn f t).ink x).isSome)
      (q := fun x => (f.ink x).isSome) (r := fun x => decide (f.pos x = t.h)) (by
        intro x; simp only [turn, crosses, decide_eq_true_eq]
        split <;> simp_all)
    have := ok.1 t.h
    have := ok.2
    omega

theorem capacity {xs : List Int} (nd : xs.Nodup) (ts : List Turn) :
    xs.countP (fun x => ((phase ts).ink x).isSome) + 1 ≤ 2^ts.length := by
  have aux : ∀ (f : Frame) (k : Nat), Bounded xs f k →
      Bounded xs (ts.foldl turn f) (k+ts.length) := by
    induction ts with
    | nil => exact fun _ _ h => h
    | cons t ts ih =>
      intro f k h
      rw [List.foldl_cons, List.length_cons, show k+(ts.length+1) = k+1+ts.length by omega]
      exact ih _ _ (bounded_step h t)
  have base : Bounded xs flat 0 := by
    constructor
    · exact one_site nd
    · simp [flat]
  simpa [phase] using (aux _ _ base).2

#print axioms load_step
#print axioms capacity

end Crease.Reset
