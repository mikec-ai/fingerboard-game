import FastPair

/-!
# The periodic window bound

At the first interior split give the shorter child the current palette
minus the hinge residue. Its sibling keeps the full palette. Thus a clean
window with k turns remaining and r colors has at most the first r
nonconstant entries of row k of Pascal's triangle, summed.
-/
namespace Crease.Universal.Window
open Reset Transfer

variable {a b x y : Int} {f : Frame} {t : Turn} {xs : List Int} {goal : Goal}
         {r : Nat} {m : Memory} {cs : List Nat}

def inside (a b : Int) (p : Int → Bool) (i : Int) :=
  decide (a<i ∧ i<b) && p i

def count (xs : List Int) (a b : Int) (p : Int → Bool) :=
  xs.countP (inside a b p)

def center (p : Int → Bool) (x i : Int) := decide (i=x) && p i

theorem divide (xs : List Int) (p : Int → Bool) (l : a<x) (h : x<b) :
    count xs a b p = count xs a x p + count xs x b p + xs.countP (center p x) := by
  induction xs with
  | nil => rfl
  | cons i xs ih =>
    simp only [count,List.countP_cons] at ih ⊢
    by_cases e : i=x
    · subst i; simp [inside,center,l,h]; omega
    by_cases u : i<x
    · simp [inside,center,e,u,show ¬ x<i by omega, show i<b by omega]; omega
    · simp [inside,center,e,u,show x<i by omega, show a<i by omega]; omega

theorem divide_le (nd : xs.Nodup) (p : Int → Bool) (l : a<x) (h : x<b) :
    count xs a b p ≤ count xs a x p + count xs x b p + 1 := by
  rw [divide xs p l h]
  refine Nat.add_le_add_left ?_ _
  exact Nat.le_trans (inject_count id (fun _ _ h => h) nd
    fun i m e => ⟨m,by simp only [center,Bool.and_eq_true] at e; exact e.1⟩) (one_site nd x)

/-- Partial row sum including the constant term. -/
def bins : Nat → Nat → Nat
  | 0, _ => 1
  | _+1, 0 => 1
  | k+1, s+1 => bins k s + bins k (s+1)

theorem bins_skip (k s : Nat) : bins k s ≤ bins (k+1) s := by
  cases s with
  | zero => cases k <;> simp [bins]
  | succ s => rw [bins]; omega

theorem bins_le (k s : Nat) : bins k s ≤ (k+1)^s := by
  induction k generalizing s with
  | zero => simp [bins]
  | succ k ih =>
    cases s with
    | zero => simp [bins]
    | succ s =>
      rw [bins,Nat.pow_succ,Nat.mul_succ]
      have a := Nat.mul_le_mul_right (k+1) (Nat.pow_le_pow_left (show k+1≤k+1+1 by omega) s)
      have b := ih (s+1)
      rw [Nat.pow_succ] at b
      have := ih s
      have := Nat.pow_le_pow_left (show k+1≤k+1+1 by omega) s
      omega

def marked (m : Memory) (i : Int) := (m i).isSome
def clean (goal : Goal) (m : Memory) (a b : Int) :=
  ∀ i, a<i → i<b → ∀ v, m i = some v → v = goal i

def color (r : Nat) (i : Int) := (i%r).toNat

def palette (r : Nat) (cs : List Nat) (m : Memory) (a b : Int) :=
  ∀ i, a<i → i<b → m i ≠ none → color r i ∈ cs

theorem SplitAt.forbidden (s : SplitAt a b x f t) {rest : List Turn}
    (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (ok : clean goal (rest.foldl turn (turn f t)).ink a b)
    (ly : a<y) (ry : y<b) (ne : y≠x) (lz : a<2*x-y) (rz : 2*x-y<b)
    (ink : (rest.foldl turn (turn f t)).ink y ≠ none) : color r y ≠ color r x := by
  intro eq
  have mod : x%r = y%r := by
    unfold color at eq
    have := Int.emod_nonneg x (b:=(r:Int)) (by omega)
    have := Int.emod_nonneg y (b:=(r:Int)) (by omega)
    omega
  obtain ⟨d,ed⟩ := Int.dvd_of_emod_eq_zero
    (Int.emod_eq_emod_iff_emod_sub_eq_zero.mp mod)
  have same : goal (2*x-y) = goal y := by
    rw [show 2*x-y = y+2*(r:Int)*d by rw [Int.mul_assoc]; omega,rep]
  have pair := s.mirror rest ly ry lz rz ne (by omega)
  cases e : (rest.foldl turn (turn f t)).ink y with
  | none => contradiction
  | some v =>
    rw [e] at pair
    have hz := ok _ lz rz (!v) pair
    rw [same,← ok _ ly ry v e] at hz
    cases v <;> contradiction

/-- The induction invariant is stated with the colors of the *final*
interior marks, so no chronological assumptions on other turns enter. -/
theorem tree (nd : xs.Nodup) (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    (ts : List Turn) (start : Straight a b f)
    (ok : clean goal (ts.foldl turn f).ink a b)
    (avail : palette r cs (ts.foldl turn f).ink a b) :
    count xs a b (marked (ts.foldl turn f).ink) + 1 ≤ bins ts.length cs.length := by
  induction ts generalizing a b f cs with
  | nil =>
    have e : count xs a b (marked f.ink) = 0 := by
      apply List.countP_eq_zero.mpr
      intro i _ v
      simp only [inside,Bool.and_eq_true,decide_eq_true_eq] at v
      have h := v.2
      simp [marked,start.2 i v.1.1 v.1.2] at h
    simp [e,bins]
  | cons t rest ih =>
    simp only [List.foldl_cons,List.length_cons] at avail ok ⊢
    by_cases hit : ∃ x, a<x ∧ x<b ∧ f.pos x=t.h
    · obtain ⟨x,l,h,e⟩ := hit
      have s : SplitAt a b x f t := ⟨start,l,h,e⟩
      have hx := avail x l h (s.written rest)
      have len : cs.length = (cs.erase (color r x)).length + 1 := by
        have := List.length_pos_of_mem hx
        rw [List.length_erase_of_mem hx]; omega
      rw [len,bins]
      have split := divide_le nd (marked (rest.foldl turn (turn f t)).ink) l h
      have left (cs : List Nat) := ih (cs:=cs) s.children.1 (fun i u v => ok i u (by omega))
      have right (cs : List Nat) := ih (cs:=cs) s.children.2 (fun i u v => ok i (by omega) v)
      by_cases short : x-a ≤ b-x
      · have A := left (cs:=cs.erase (color r x)) (by
          intro i u v m
          exact (List.mem_erase_of_ne (s.forbidden rep hr ok u (by omega)
            (by omega) (by omega) (by omega) m)).mpr (avail i u (by omega) m))
        have B := right (cs:=cs) (fun i u v => avail i (by omega) v)
        rw [len] at B
        omega
      · have A := left (cs:=cs) (fun i u v => avail i u (by omega))
        have B := right (cs:=cs.erase (color r x)) (by
          intro i u v m
          exact (List.mem_erase_of_ne (s.forbidden rep hr ok (by omega) v
            (by omega) (by omega) (by omega) m)).mpr (avail i (by omega) v m))
        rw [len] at A
        omega
    · exact Nat.le_trans (ih (start.skip t (fun i u v m => hit ⟨i,u,v,m⟩)) ok avail)
        (bins_skip _ _)

theorem clean_window (nd : xs.Nodup) (rep : Periodic (2*(r:Int)) goal) (hr : 0<r)
    {ts : List Turn} (ok : clean goal (phase ts).ink a b) :
    count xs a b (marked (phase ts).ink) + 1 ≤ bins ts.length r := by
  have line : Straight a b flat := ⟨⟨0,.inl (by intros; simp [flat])⟩,fun _ _ _ => rfl⟩
  have avail : palette r (List.range r) (phase ts).ink a b := by
    intro i _ _ _
    have := Int.emod_lt_of_pos i (b:=(r:Int)) (by omega)
    exact List.mem_range.mpr (by unfold color; omega)
  simpa only [List.length_range] using tree nd rep hr ts line ok avail

#print axioms divide_le
#print axioms bins_le
#print axioms SplitAt.forbidden
#print axioms tree
#print axioms clean_window

end Crease.Universal.Window
