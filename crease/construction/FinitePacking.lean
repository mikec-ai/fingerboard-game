import FiniteLattice

/-!
# An arbitrary number of equal cells

Let q≥1 and choose the power of two r immediately below q if q>1.
Start at c. Advance to c+(q−r)p, then repeatedly advance by half the
remaining dyadic width until there is just one cell of width p. Each
world hinge reflects its left side to the right. The last preparation
hinge is B=c+(q−1)p. One final turn at B+j, 0<j<p, addresses exactly
the two classes B±j modulo 2p within distance qp of c.
-/

namespace Crease.Lattice
open Reset

variable {c p j i : Int} {f : Frame} {t : Turn}

private theorem small_multiple {x y : Int} (h : 0 < p) (lo : -(2*p) < x)
    (hi : x < 2*p) (eq : x = 2*(p*y)) : x = 0 := by
  by_cases pos : 1 ≤ y
  · have := Int.mul_le_mul_of_nonneg_left (c:=p) pos (by omega)
    rw [Int.mul_one] at this
    omega
  by_cases neg : y ≤ -1
  · have := Int.mul_le_mul_of_nonneg_left (c:=p) neg (by omega)
    rw [Int.mul_neg, Int.mul_one] at this
    omega
  rw [eq, show y = 0 by omega, Int.mul_zero, Int.mul_zero]

theorem small_grid (lo : -p < j) (hi : j < p) (nz : j ≠ 0)
    (orig : Class c p j i) : ¬Grid c p i := by
  obtain ⟨z,e⟩ := orig
  rintro ⟨w,d⟩
  have := small_multiple (p:=p) (y:=w-z-z) (x:=2*j)
    (by omega) (by omega) (by omega) (by simp only [Int.mul_sub]; omega)
  omega

theorem class_hit (tr : Track c p f i) (lo : 0 < j) (hi : j < p)
    (inside : c ≤ f.pos i ∧ f.pos i ≤ c+p)
    (orig : Class c p j i ∨ Class c p (-j) i) :
    f.pos i = c+j ∧ f.pos (i-1) ≠ f.pos (i+1) := by
  rcases tr with ⟨old,_⟩ | ⟨⟨l,r⟩, z, e⟩ | ⟨⟨l,r⟩, z, e⟩
  · rcases orig with u|u <;>
      exact (small_grid (j:=_) (by omega) (by omega) (by omega) u old).elim
  · rcases orig with ⟨q,eq⟩ | ⟨q,eq⟩
    · have := small_multiple (p:=p) (y:=q-z) (x:=f.pos i-(c+j))
        (by omega) (by omega) (by omega) (by rw [Int.mul_sub]; omega)
      omega
    · have := small_multiple (p:=p) (y:=q-z) (x:=f.pos i-(c-j))
        (by omega) (by omega) (by omega) (by rw [Int.mul_sub]; omega)
      omega
  · rcases orig with ⟨q,eq⟩ | ⟨q,eq⟩
    · have := small_multiple (p:=p) (y:=z-q) (x:=f.pos i-(c-j))
        (by omega) (by omega) (by omega) (by rw [Int.mul_sub]; omega)
      omega
    · have := small_multiple (p:=p) (y:=z-q) (x:=f.pos i-(c+j))
        (by omega) (by omega) (by omega) (by rw [Int.mul_sub]; omega)
      omega

theorem exclusive (lo : 0 < j) (hi : j < p) (plus : Class c p j i)
    (minus : Class c p (-j) i) : False := by
  obtain ⟨z,e⟩ := plus
  obtain ⟨w,d⟩ := minus
  have := small_multiple (p:=p) (y:=w-z) (x:=2*j)
    (by omega) (by omega) (by omega) (by rw [Int.mul_sub]; omega)
  omega

def up (h : Int) : Turn := ⟨h, true, true⟩

/-- Use D=p·2^k as a width, expressed in world units. -/
def width (p : Int) (k : Nat) : Int := p * 2^k

def halve (x p : Int) : Nat → List Turn
  | 0 => []
  | k+1 => up (x + width p k) :: halve (x + width p k) p k

theorem width_next (p : Int) (k : Nat) : width p (k+1) = 2*width p k := by
  unfold width
  rw [Int.pow_succ, ← Int.mul_assoc]
  omega

theorem width_pos (p : Int) (k : Nat) (pos : 0 < p) : 0 < width p k := by
  induction k with
  | zero => simpa [width]
  | succ k ih => rw [width_next]; omega

theorem halve_lands {x : Int} (k : Nat) (pos : 0 < p)
    (within : x ≤ f.pos i ∧ f.pos i ≤ x + width p k) :
    let y := ((halve x p k).foldl turn f).pos i
    x + width p k - p ≤ y ∧ y ≤ x + width p k := by
  induction k generalizing x f with
  | zero => simpa [width] using within
  | succ k ih =>
    have s := width_pos p k pos
    rw [width_next] at within
    simp only [halve, List.foldl_cons]
    have good : x + width p k ≤ (turn f (up (x+width p k))).pos i ∧
        (turn f (up (x+width p k))).pos i ≤ x + width p k + width p k := by
      simp [turn, up, bend]; split <;> omega
    have small := ih good
    rw [width_next]
    dsimp at *
    omega

theorem halve_grid {x : Int} (k : Nat) (grid : Grid c p x) :
    Coarse c p (halve x p k) := by
  induction k generalizing x with
  | zero => simp [Coarse, halve]
  | succ k ih =>
    have next : Grid c p (x + width p k) := by
      obtain ⟨z,eq⟩ := grid
      exact ⟨z+2^k, by rw [Int.mul_add]; unfold width; omega⟩
    intro t mem
    rw [halve, List.mem_cons] at mem
    rcases mem with rfl | tail
    · exact next
    · exact ih next t tail

theorem halve_before (x : Int) (k : Nat) (pos : 0 < p) :
    ∀ t ∈ halve x p k, t.moveLeft = true ∧ t.h < x + width p k := by
  induction k generalizing x with
  | zero => simp [halve]
  | succ k ih =>
    intro t mem
    rw [halve, List.mem_cons] at mem
    rw [width_next]
    rcases mem with rfl | tail
    · have := width_pos p k pos
      simp [up]; omega
    · have := ih _ _ tail
      exact ⟨this.1, by omega⟩

private theorem beyond {ts : List Turn} (safe : ∀ t ∈ ts, t.moveLeft = true ∧ t.h < f.pos i) :
    (ts.foldl turn f).ink i = f.ink i := by
  induction ts generalizing f with
  | nil => rfl
  | cons t ts ih =>
    have h := safe t (by simp)
    have e : (turn f t).pos i = f.pos i := by
      simp [turn, bend, h.1, show ¬ f.pos i < t.h by omega]
    have off : ¬crosses f t i := by simp [crosses]; omega
    rw [List.foldl_cons, ih (by rw [e]; exact fun _ mem => safe _ (List.mem_cons_of_mem _ mem))]
    simp [turn, off]

-- Write q=2^k+s. Taking 1≤s≤2^k for q>1 and s=k=0 for q=1
-- gives the loop in centers. The proofs allow s=0 at any k.
def radius (p s : Int) (k : Nat) := p*s + width p k
def base (c p s : Int) (k : Nat) := c + radius p s k - p
def shift (c p s : Int) := if s = 0 then [] else [up (c+p*s)]
def pile (c p s : Int) (k : Nat) :=
  up c :: (shift c p s ++ halve (c+p*s) p k)
def ray (c p s : Int) (k : Nat) (j : Int) :=
  pile c p s k ++ [up (base c p s k + j)]

variable {s : Int} {k : Nat}

theorem pile_grid (c p s : Int) (k : Nat) :
    Coarse (base c p s k) p (pile c p s k) := by
  have start : Grid (base c p s k) p c := by
    refine ⟨1-2^k-s, ?_⟩
    unfold base radius width
    simp only [Int.mul_sub, Int.mul_one]; omega
  have step : Grid (base c p s k) p (c+p*s) := by
    refine ⟨1-2^k, ?_⟩
    unfold base radius width
    simp only [Int.mul_sub, Int.mul_one]; omega
  intro t mem
  simp only [pile, List.mem_cons, List.mem_append] at mem
  rcases mem with rfl | mem | mem
  · exact start
  · by_cases eq : s = 0
    · simp [shift, eq] at mem
    · simp [shift, eq] at mem
      subst t; exact step
  · exact halve_grid k step _ mem

theorem pile_lands (pos : 0 < p) (nonneg : 0 ≤ s) (le : s ≤ 2^k)
    (inside : c-radius p s k ≤ i ∧ i ≤ c+radius p s k) :
    base c p s k ≤ (phase (pile c p s k)).pos i ∧
    (phase (pile c p s k)).pos i ≤ base c p s k + p := by
  unfold radius at inside
  have step : c+p*s ≤ ((shift c p s).foldl turn (turn flat (up c))).pos i ∧
      ((shift c p s).foldl turn (turn flat (up c))).pos i ≤ c+p*s + width p k := by
    have n := Int.mul_nonneg (show 0 ≤ p by omega) nonneg
    have h : p*s ≤ width p k := Int.mul_le_mul_of_nonneg_left le (by omega)
    by_cases eq : s = 0
    · subst s
      simp [shift, turn, bend, up, flat] at *
      split <;> omega
    · simp [shift, eq, turn, bend, up, flat]
      split <;> split <;> omega
  have result := halve_lands k pos step
  simp only [phase, pile, List.foldl_cons, List.foldl_append, base, radius]
  dsimp at result
  omega

theorem pile_exterior {ts : List Turn} (pos : 0 < p) (nonneg : 0 ≤ s)
    (safe : ∀ t ∈ ts, t.moveLeft = true ∧ t.h < base c p s k+p)
    (outside : i ≤ c-radius p s k ∨ c+radius p s k ≤ i) :
    (phase (pile c p s k ++ ts)).ink i = none := by
  have dx := width_pos p k (by omega)
  have n := Int.mul_nonneg (show 0 ≤ p by omega) nonneg
  unfold radius at outside
  have far : c+p*s + width p k ≤ (turn flat (up c)).pos i := by
    simp [turn, bend, up, flat]; split <;> omega
  rw [phase, pile, List.cons_append, List.foldl_cons, beyond]
  · simp [turn, crosses, up, flat, show i ≠ c by omega]
  intro t mem
  simp only [List.mem_append] at mem
  rcases mem with (mem|mem)|mem
  · by_cases eq : s = 0
    · simp [shift, eq] at mem
    · simp [shift, eq] at mem
      subst t; exact ⟨rfl, by simp only [up] at far ⊢; omega⟩
  · have h := halve_before _ _ (by omega) _ mem
    exact ⟨h.1, by omega⟩
  · have h := safe t mem
    exact ⟨h.1, by unfold base radius at h; omega⟩

theorem ray_exterior (lo : 0 < j) (hi : j < p) (nonneg : 0 ≤ s)
    (outside : i ≤ c-radius p s k ∨ c+radius p s k ≤ i) :
    (phase (ray c p s k j)).ink i = none := by
  apply pile_exterior (by omega) nonneg _ outside
  intro t mem
  obtain rfl := List.mem_singleton.mp mem
  exact ⟨rfl, by simp only [up]; omega⟩

theorem ray_allowed {n : Nat} (lo : 0 < j) (hi : j < p) (nonneg : 0 ≤ s)
    (left : radius p s k ≤ c) (right : c+radius p s k ≤ (n:Int)+1) :
    Allowed n (ray c p s k j) := by
  intro i hit
  by_cases outside : i ≤ c-radius p s k ∨ c+radius p s k ≤ i
  · exact (hit (ray_exterior lo hi nonneg outside)).elim
  omega

private theorem ray_result (c p s : Int) (k : Nat) (j : Int) :
    phase (ray c p s k j) =
      turn (phase (pile c p s k)) (up (base c p s k + j)) := by
  simp [ray, phase, List.foldl_append]

/-- In the covered interval every member of either addressed class
is written, with the specified sign. The other possible writes
are at preparation grid sites. -/
theorem ray_covers (lo : 0 < j) (hi : j < p) (nonneg : 0 ≤ s) (le : s ≤ 2^k)
    (inside : c-radius p s k ≤ i ∧ i ≤ c+radius p s k) :
    (Class (base c p s k) p j i → (phase (ray c p s k j)).ink i = some true) ∧
    (Class (base c p s k) p (-j) i → (phase (ray c p s k j)).ink i = some false) := by
  have g := pile_grid c p s k
  have lands := pile_lands (by omega : 0 < p) nonneg le inside
  have addr := class_hit (prepare g i).1 lo hi lands
  have h := @purity (base c p s k) p i j (up (base c p s k + j)) _ g lo hi rfl
  rw [ray_result]
  constructor
  · intro plus
    rcases h (decide_eq_true (addr (.inl plus))) with ⟨_,e⟩|⟨minus,_⟩
    · exact e
    · exact (exclusive lo hi plus minus).elim
  · intro minus
    rcases h (decide_eq_true (addr (.inr minus))) with ⟨plus,_⟩|⟨_,e⟩
    · exact (exclusive lo hi plus minus).elim
    · exact e

theorem ray_support (lo : 0 < j) (hi : j < p)
    (hit : (phase (ray c p s k j)).ink i ≠ none) :
    Grid (base c p s k) p i ∨
    (Class (base c p s k) p j i ∧ (phase (ray c p s k j)).ink i = some true) ∨
    (Class (base c p s k) p (-j) i ∧ (phase (ray c p s k j)).ink i = some false) := by
  have g := pile_grid c p s k
  rw [ray_result] at hit ⊢
  by_cases final : crosses (phase (pile c p s k)) (up (base c p s k + j)) i
  · exact .inr (purity g lo hi rfl final)
  · exact .inl ((prepare g i).2 (by simpa only [turn, if_neg final] using hit))

private theorem halve_length (x p : Int) (k : Nat) : (halve x p k).length = k := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih => simp [halve, ih]

theorem ray_length (c p s : Int) (k : Nat) (j : Int) :
    (ray c p s k j).length = k+2+(if s=0 then 0 else 1) := by
  by_cases eq : s=0 <;> simp [ray, pile, halve_length, shift, eq] <;> omega

#print axioms pile_lands
#print axioms ray_allowed
#print axioms ray_exterior
#print axioms ray_covers
#print axioms ray_support
#print axioms ray_length

end Crease.Lattice
