import StrictPrice

/-!
# Cut the material for counting only

All costs are charged to the original world-turn sequence. Each cut
removes its own site and pays for one extra window.
-/
namespace Crease.Strict
open Reset Lattice Transfer Universal Universal.Window
variable {a b x y r s S A B : Int} {ts : List Turn} {m : Memory}
  {xs : List Int} {goal : Goal} {cut : Int → Bool}

def Parity (goal : Goal) := ∀ i j, i%2=j%2 → goal i = goal j
def Paint (r s S : Int) (goal : Goal) (cut : Int → Bool) (m : Memory) :=
  ∀ i v, ¬cut i → m i = some v → Grid (if v=goal i then s else r) S i

private theorem incompatible (distinct : ¬Grid r S s) (mid : pair r s S x)
    (left : Grid r S a) (right : Grid s S b) (eq : a+b=2*x) : False := by
  obtain ⟨i,ei⟩ := left
  obtain ⟨j,ej⟩ := right
  apply distinct
  rcases mid with ⟨k,ek⟩|⟨k,ek⟩
  · exact ⟨k+k-i-j, by simp only [Int.mul_sub,Int.mul_add]; omega⟩
  · exact ⟨i+j-k-k, by simp only [Int.mul_sub,Int.mul_add]; omega⟩

theorem isolated (align : Parity goal) (distinct : ¬Grid r S s)
    (paint : Paint r s S goal cut m) (no : ∀ i, a<i → i<b → ¬cut i) :
    Isolated (pair r s S) a b m := by
  have valid (i : Int) (u : a<i) (v : i<b) (hit : m i ≠ none) : pair r s S i := by
    cases e : m i with
    | none => contradiction
    | some w =>
      have h := paint i w (no i u v) e
      split at h
      · exact .inr h
      · exact .inl h
  refine ⟨valid,?_⟩
  intro i j k u v hit p q w z eq _ mir
  have mid := valid _ u v hit
  have same := align k j (by omega)
  cases e : m j with
  | none => rfl
  | some c =>
    rw [e] at mir
    have left := paint j c (no j p q) e
    have right := paint k (!c) (no k w z) mir
    rw [same] at right
    split at left <;> split at right
    · rename_i f g; cases c <;> cases goal j <;> simp_all
    · exact (incompatible distinct mid right left (by omega)).elim
    · exact (incompatible distinct mid left right eq).elim
    · rename_i f g; cases c <;> cases goal j <;> simp_all

def kept (m : Memory) (cut : Int → Bool) (i : Int) := marked m i && !cut i

private theorem no_mid (xs : List Int) (h : cut x) :
    xs.countP (center (kept m cut) x) = 0 := by
  apply List.countP_eq_zero.mpr
  intro i _ e
  simp only [center,Bool.and_eq_true,decide_eq_true_eq] at e
  have := e.2
  simp [kept,e.1,h] at this

theorem pool (p : 0<S) (ha : 0≤A) (hb : 0≤B) (nd : xs.Nodup)
    (ab : a≤b) (free : Clear flat ts) (all : ∀ i, a<i → i<b → i∈xs)
    (align : Parity goal) (distinct : ¬Grid r S s)
    (paint : Paint r s S goal cut (phase ts).ink) :
    rate S A B * count xs a b (kept (phase ts).ink cut) ≤
      charge S A B * (count xs a b cut + 1:Int) + 2*B*B*(b-a) := by
  let q := kept (phase ts).ink cut
  let W := rate S A B
  let C := charge S A B
  have cpos : 0≤C := by
    have := nonneg p ha hb
    have extra := Int.mul_nonneg (Int.le_of_lt p) (sq A)
    unfold C charge
    rw [Int.mul_assoc S A A]; omega
  suffices ∀ k : Nat, count xs a b cut = k →
      W * count xs a b q ≤ C * (k+1:Int) + 2*B*B*(b-a) from this _ rfl
  intro k
  induction k using Nat.strongRecOn generalizing a b with
  | ind k ih =>
    intro eq
    by_cases pos : 0<k
    · have someCut : 0<xs.countP (inside a b cut) := by rw [← eq] at pos; exact pos
      obtain ⟨x,hx,e⟩ := List.countP_pos_iff.mp someCut
      simp only [inside,Bool.and_eq_true,decide_eq_true_eq] at e
      obtain ⟨⟨l,h⟩,px⟩ := e
      have one : 0 < xs.countP (center cut x) :=
        List.countP_pos_iff.mpr ⟨x,hx,by simp [center,px]⟩
      rw [divide xs cut l h] at eq
      have L := ih (count xs a x cut) (by omega) (a:=a) (b:=x) (by omega)
        (fun i u v => all i u (by omega)) rfl
      have R := ih (count xs x b cut) (by omega) (a:=x) (b:=b) (by omega)
        (fun i u v => all i (by omega) v) rfl
      have sum := Int.mul_le_mul_of_nonneg_left
        (show (count xs a x cut + 1:Int) + (count xs x b cut + 1:Int) ≤ k+1 by omega) cpos
      rw [Int.mul_add C] at sum
      rw [divide xs q l h,no_mid xs px,Nat.add_zero,Int.natCast_add,Int.mul_add W]
      rw [show b-a=x-a+(b-x) by omega,Int.mul_add (2*B*B)]
      omega
    · have zero : xs.countP (inside a b cut) = 0 := eq.trans (by omega)
      have no (i : Int) (u : a<i) (v : i<b) : ¬cut i := by
        have hi := List.countP_eq_zero.mp zero i (all i u v)
        simpa [inside,u,v] using hi
      have same : count xs a b q = count xs a b (marked (phase ts).ink) := by
        apply List.countP_congr
        intro i _
        by_cases h : a<i ∧ i<b
        · simp [inside,q,kept,h,no i h.1 h.2]
        · simp [inside,h]
      rw [same,show k=0 by omega]
      simpa only [Int.natCast_zero,Int.zero_add,Int.mul_one] using
        cost_window p ha hb nd ab free (isolated align distinct paint no)

theorem entire (n : Nat) (p : Int → Bool) :
    count (sites n) 0 ((n:Int)+1) p = (sites n).countP p := by
  apply List.countP_congr
  intro i m
  have := mem_sites.mp m
  simp [inside,show 0<i by omega,show i<(n:Int)+1 by omega]

#print axioms isolated
#print axioms pool
end Crease.Strict
