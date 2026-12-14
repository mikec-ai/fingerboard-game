import BlockSetup
import FanScale

/-!
The final fan uses both sides of each center. The incumbent base has
radius 2k. Every other radius is the absolute displacement to the
selected peak, which changes the residue on the reflected arm. This
also works for a decreasing fan, where the displacement changes sign
between the first two radii.
-/
namespace Crease.Entropy.Block
open AllPacket Crease.Credits.Peaks Crease.Credits.Fan
variable {a A R T t u : Int} {k N x b y : Nat} {up : Bool} {xs : List Nat} {rs : List Int}

def delta (b y : Nat) : Int := 6*((y:Int)-b)
def gap (A : Int) (k b y : Nat) : Int :=
  let D := A*delta b y + 2*k
  if y < b then -D else D

def radii (A : Int) (k b : Nat) (xs : List Nat) := xs.reverse.map (gap A k b)

theorem mem_radii : t ∈ radii A k b xs ↔ ∃ y ∈ xs, t=gap A k b y := by
  simp [radii, eq_comm]

theorem gap_even (A : Int) (k b y : Nat) : gap A k b y % 2 = 0 := by
  simp only [gap,delta]
  rw [mul6,Int.mul_assoc]
  split <;> omega

theorem gap_low (hk : 0 < k) (hA : 3*(k:Int) ≤ A) (b y : Nat) :
    (k:Int) < gap A k b y := by
  simp only [gap,delta]
  rw [mul6,Int.mul_assoc]
  split
  · have l := Int.mul_le_mul_of_nonneg_left (show (y:Int)-b ≤ -1 by omega)
       (show 0 ≤ A by omega)
    simp at l
    omega
  · have l := Int.mul_nonneg (show 0 ≤ A by omega) (show 0 ≤ (y:Int)-b by omega)
    omega

private theorem gap_next (hk : 0 < k) (hA : 3*(k:Int) ≤ A)
    (dy : if up then b ≤ y else y ≤ b) (dx : 2*jump up y b < jump up x b) :
    2*gap A k b y+k < gap A k b x := by
  have q := Int.mul_le_mul_of_nonneg_left
    (show (jump up y b : Int)+jump up y b+1 ≤ jump up x b by omega)
    (show 0 ≤ A by omega)
  rw [Int.mul_add, Int.mul_add, Int.mul_one] at q
  have facts (z : Nat) (side : if up then b ≤ z else z ≤ b) :
      6*(A*(jump up z b : Int))-2*k ≤ gap A k b z ∧
        gap A k b z ≤ 6*(A*(jump up z b : Int))+2*k := by
    simp only [gap,delta]
    rw [mul6, Int.mul_assoc]
    cases up with
    | true =>
      have e : (z:Int)-b = (jump true z b : Int) := by simp [jump] at *; omega
      rw [e]
      simp at side
      simp [Nat.not_lt.mpr side]
      omega
    | false =>
      have e : (z:Int)-b = -(jump false z b : Int) := by simp [jump] at *; omega
      rw [e, Int.mul_neg]
      split
      · omega
      · have h : jump false z b = 0 := by simp [jump]; omega
        simp [h]; omega
  have yb := facts _ dy
  have xb := facts x (by cases up <;> simp [jump] at dx ⊢ <;> omega)
  omega

private theorem gap_order (hk : 0 < k) (hA : 3*(k:Int) ≤ A)
    (inc : Increasing up (x::xs)) (start : (x::xs).getLast? = some b) :
    (x::xs).Pairwise (fun w v => 2*gap A k b v+k < gap A k b w) := by
  induction xs generalizing x with
  | nil => simp
  | cons y ys ih =>
    rw [Increasing] at inc
    rw [List.getLast?_cons_cons] at start
    have p := ih inc.2.2 start
    have side := (Crease.Credits.Fan.scaled inc.2.2 start).2.2.1 y (by simp)
    have bound : 2*jump up y b < jump up x b := by
      have h := inc.1
      cases ys with
      | nil =>
        simp at start
        subst y
        simpa [jump] using h
      | cons z zs =>
        have mem : b ∈ z::zs := by
          rw [List.getLast?_cons_cons] at start
          obtain ⟨us,eq⟩ := List.getLast?_eq_some_iff.mp start
          simp [eq]
        have le := inc.2.1 b mem
        cases up <;> simp [jump] at * <;> omega
    have next := gap_next hk hA side bound
    refine List.pairwise_cons.mpr ⟨?_,p⟩
    intro z hz
    rcases List.mem_cons.mp hz with rfl|hz
    · exact next
    · have := (List.pairwise_cons.mp p).1 z hz
      have := gap_low hk hA b y
      omega

theorem layout (hk : 0 < k) (hA : 3*(k:Int) ≤ A)
    (inc : Increasing up (x::xs)) (start : (x::xs).getLast? = some b) :
    ∃ R rs, radii A k b (x::xs) = R::rs ∧
      (k:Int) < R ∧ intervals k R rs ∧
      ∀ t ∈ R::rs, t+k ≤ A*offset up b x := by
  have dec := gap_order hk hA inc start
  have sorted : (radii A k b (x::xs)).Pairwise (fun u v : Int => 2*u+k < v) := by
    rw [radii,List.pairwise_map,List.pairwise_reverse]
    exact dec
  have lim : gap A k b x+k ≤ A*offset up b x := by
    have s := (Crease.Credits.Fan.scaled inc start).2.2.1 x (by simp)
    simp only [gap,delta,offset]
    rw [Int.mul_add,mul6,mul6,Int.mul_assoc, Int.mul_assoc]
    cases up with
    | true =>
      have e : (x:Int)-b = (jump true x b : Int) := by simp [jump] at *; omega
      rw [e]; simp at s; simp [Nat.not_lt.mpr s]; omega
    | false =>
      have e : (x:Int)-b = -(jump false x b : Int) := by simp [jump] at *; omega
      rw [e,Int.mul_neg]; simp only [Bool.false_eq_true, if_false]
      have t : A*2=A+A := by omega
      split
      · omega
      · have h : jump false x b = 0 := by simp [jump]; omega
        simp [h];omega
  cases eq : radii A k b (x::xs) with
  | nil => simp [radii] at eq
  | cons R rs =>
    rw [eq] at sorted
    have cond : ∀ t ∈ R::rs, (k:Int) < t ∧ t%2=0 ∧ t+k ≤ A*offset up b x := by
      rw [← eq]
      intro t ht
      obtain ⟨z,hz,rfl⟩ := mem_radii.mp ht
      refine ⟨gap_low hk hA _ _,gap_even _ _ _ _,?_⟩
      rcases List.mem_cons.mp hz with rfl | hz
      · exact lim
      · have := (List.pairwise_cons.mp dec).1 _ hz
        have := gap_low hk hA b z
        omega
    refine ⟨R,rs,rfl,(cond R (by simp)).1,?_,fun t ht => (cond t ht).2.2⟩
    clear eq
    induction rs generalizing R with
    | nil => trivial
    | cons d ds ih =>
      have low := cond R (by simp)
      have high := cond d (by simp)
      rw [List.pairwise_cons] at sorted
      exact ⟨sorted.1 d (by simp),by omega,ih d sorted.2
        (fun t ht => cond t (List.mem_cons_of_mem _ ht))⟩

#print axioms layout
end Crease.Entropy.Block
