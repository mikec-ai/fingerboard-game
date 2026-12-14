import Sharp

/-! A finite Hamming converse. The output envelope may include invalid
programs. Covering each output by its Hamming ball remains an upper bound. -/
namespace Crease.Lossy
open Crease.Reset Crease.Credits Crease.Credits.Lower

def distance : List Bool → List Bool → Nat
  | x :: xs, y :: ys => (if x = y then 0 else 1) + distance xs ys
  | _, _ => 0

def volume : Nat → Nat → Nat
  | 0, _ => 1
  | n+1, 0 => volume n 0
  | n+1, r+1 => volume n (r+1) + volume n r

def ball : List Bool → Nat → List (List Bool)
  | [], _ => [[]]
  | y::ys, 0 => (ball ys 0).map (y :: ·)
  | y::ys, r+1 => (ball ys (r+1)).map (y :: ·) ++ (ball ys r).map ((!y) :: ·)

theorem ball_size (ys : List Bool) (r : Nat) :
    (ball ys r).length = volume ys.length r := by
  induction ys generalizing r with
  | nil => rfl
  | cons y ys ih => cases r <;> simp [ball,volume,ih]

theorem inside {xs ys : List Bool} {r : Nat}
    (len : xs.length = ys.length) (h : distance xs ys ≤ r) : xs ∈ ball ys r := by
  induction xs generalizing ys r with
  | nil =>
    cases ys <;> simp_all [ball]
  | cons x xs ih =>
    cases ys with
    | nil => simp at len
    | cons y ys =>
      simp only [List.length_cons,Nat.succ.injEq] at len
      by_cases e : x=y
      · subst x
        simp [distance] at h
        cases r with
        | zero => exact List.mem_map.mpr ⟨xs,ih len h,rfl⟩
        | succ r => exact List.mem_append_left _ (List.mem_map.mpr ⟨xs,ih len h,rfl⟩)
      · simp [distance,e] at h
        cases r with
        | zero => omega
        | succ r =>
          have flip : x = !y := by cases x <;> cases y <;> simp_all
          subst x
          exact List.mem_append_right _ (List.mem_map.mpr ⟨xs,ih len (by omega),rfl⟩)

def grow (n r : Nat) (ys : List Bool) :=
  if ys.length = n then ball ys r else []

theorem cover_size (os : List (List Bool)) (n r : Nat) :
    (os.flatMap (grow n r)).length ≤ os.length * volume n r := by
  induction os with
  | nil => simp
  | cons y ys ih =>
    simp only [List.flatMap_cons,List.length_append,List.length_cons,Nat.succ_mul]
    by_cases e : y.length = n <;> simp [grow,e,ball_size] at * <;> omega

def Achievable (n k r : Nat) (x : List Bool) : Prop :=
  ∃ y : List Bool, y.length = n ∧ distance x y ≤ r ∧ Printed n k y

theorem finite_converse {n k r : Nat} {xs : List (List Bool)}
    (nd : xs.Nodup) (ok : ∀ x ∈ xs, x.length = n ∧ Achievable n k r x) :
    xs.length ≤ count n k * volume n r := by
  rw [← outputs_length (machine n) n k (flat,blank)]
  refine Nat.le_trans (size nd ?_) (cover_size _ n r)
  intro x hx
  obtain ⟨lx,y,ly,near,printed⟩ := ok x hx
  refine List.mem_flatMap.mpr ⟨y,covered printed,?_⟩
  rw [grow,if_pos ly]
  exact inside (lx.trans ly.symm) near

theorem strict_obstruction {n k r : Nat} (gap : count n k * volume n r < 2^n) :
    ∃ x : List Bool, x.length = n ∧
      ∀ y : List Bool, y.length = n → distance x y ≤ r →
      ∀ p : Program, Certified n p → Complete n p (decode y) → k < cost p := by
  have bad : ∃ x ∈ words n, ¬ Achievable n k r x := by
    apply Classical.byContradiction
    intro h
    have all : ∀ x ∈ words n, x.length = n ∧ Achievable n k r x := by
      intro x hx
      exact ⟨binary_length hx, Classical.byContradiction fun no => h ⟨x,hx,no⟩⟩
    have := finite_converse (words_distinct n) all
    rw [words_size] at this
    omega
  obtain ⟨x,hx,no⟩ := bad
  refine ⟨x,binary_length hx,?_⟩
  intro y ly near p ok done
  exact Nat.lt_of_not_ge fun cheap => no ⟨y,ly,near,printed_of_complete ly ok done cheap⟩

#print axioms finite_converse
#print axioms strict_obstruction
end Crease.Lossy
