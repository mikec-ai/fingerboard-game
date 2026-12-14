import StrictPath

/-!
# A linear inequality for pooling gap costs

A common pair of integer weights A,B lets us sum the estimates over
residue classes, ends and intervals, then optimize just once. No roots,
division or per-window rounding are needed.
-/
namespace Crease.Strict
open Reset Lattice Transfer Universal.Window

variable {a b x y r s d S A B : Int} {L D : List Int}

private theorem twice (i : Int) : i*2 = i+i := by omega

theorem sq (i : Int) : 0≤i*i := by
  by_cases h : 0≤i
  · exact Int.mul_nonneg h h
  have := Int.mul_nonneg (show 0≤ -i by omega) (show 0≤ -i by omega)
  simpa [Int.neg_mul_neg] using this

theorem spacing (p : 0<S) (h : Grid r S x) (k : Grid r S y) (lt : x<y) :
    x+S ≤ y := by
  obtain ⟨u,rfl⟩ := h
  obtain ⟨v,rfl⟩ := k
  have step : u+1≤v := by
    by_cases e : v≤u
    · have := Int.mul_le_mul_of_nonneg_left e (Int.le_of_lt p)
      omega
    omega
  have := Int.mul_le_mul_of_nonneg_left step (Int.le_of_lt p)
  rw [Int.mul_add,Int.mul_one] at this; omega

theorem triangle (p : 0<S) (inc : L.Pairwise (·<·))
    (fixed : ∀ d∈L, a≤d ∧ Grid r S d) :
    S*L.length*(L.length-1:Int)+2*a*L.length ≤ 2*L.sum := by
  induction L generalizing a with
  | nil => simp
  | cons x L ih =>
    obtain ⟨lt,tail⟩ := List.pairwise_cons.mp inc
    obtain ⟨u,h⟩ := fixed x (by simp)
    have bound := ih tail (a:=x+S) (fun y m => by
      have g := (fixed y (by simp [m])).2
      exact ⟨spacing p h g (lt y m),g⟩)
    have extra := Int.mul_le_mul_of_nonneg_right u (Int.ofNat_nonneg L.length)
    simp only [List.length_cons,List.sum_cons,Int.natCast_add,Int.natCast_one,
      Int.add_sub_cancel,Int.mul_add,Int.add_mul,Int.mul_sub,Int.mul_one,Int.mul_assoc,
      Int.mul_left_comm,Int.mul_comm,twice] at bound extra ⊢
    omega

def rate (S A B : Int) := 2*S*A*B
def overhead (S A B : Int) := S*A*A + rate S A B

theorem linear (p : 0<S) (ha : 0≤A) (hb : 0≤B)
    (inc : L.Pairwise (·<·)) (fixed : ∀ d∈L, 0≤d ∧ Grid r S d) :
    rate S A B * L.length ≤ overhead S A B + 2*B*B*L.sum := by
  have cost := Int.mul_le_mul_of_nonneg_left (triangle p inc fixed) (sq B)
  by_cases empty : L.length=0
  · have nil := List.length_eq_zero_iff.mp empty
    subst L
    have u := Int.mul_nonneg (Int.le_of_lt p) (sq A)
    have v := Int.mul_nonneg (Int.le_of_lt p) (Int.mul_nonneg ha hb)
    simp [rate,overhead,Int.mul_assoc]
    omega
  have t := Int.mul_nonneg (Int.le_of_lt p) (sq (A-B*((L.length:Int)-1)))
  have spare := Int.mul_nonneg (Int.le_of_lt p) (Int.mul_nonneg (sq B)
     (show 0≤(L.length:Int)-1 by omega))
  unfold overhead rate
  simp only [Int.mul_add,Int.add_mul,Int.mul_sub,Int.sub_mul,Int.mul_zero,
    Int.zero_mul,Int.mul_one,Int.one_mul,Int.mul_assoc,Int.mul_left_comm,
    Int.mul_comm,twice] at t spare cost ⊢
  omega

private theorem both (p : Int → Bool) (L : List Int) :
    (L.filter p).sum + (L.filter (!p ·)).sum = L.sum ∧
    (L.filter p).length + (L.filter (!p ·)).length = L.length := by
  induction L with
  | nil => simp
  | cons d L ih =>
    cases h : p d <;> simp [h] <;> omega

theorem palette (p : 0<S) (ha : 0≤A) (hb : 0≤B)
    (inc : L.Pairwise (·<·)) (tags : ∀ d∈L, 0≤d ∧ ∃ t∈D, Grid t S d) :
    rate S A B * L.length ≤ overhead S A B * D.length + 2*B*B*L.sum := by
  classical
  induction D generalizing L with
  | nil =>
    cases L with
    | nil => simp
    | cons i xs => have := tags i (by simp); simp at this
  | cons x D ih =>
    let test (i : Int) := decide (Grid x S i)
    have U := linear (r:=x) p ha hb (List.Pairwise.filter test inc) (by
      intro d m
      obtain ⟨mem,h⟩ := List.mem_filter.mp m
      exact ⟨(tags d mem).1,of_decide_eq_true h⟩)
    have V := ih (List.Pairwise.filter (!test ·) inc) (by
      intro d m
      obtain ⟨mem,h⟩ := List.mem_filter.mp m
      obtain ⟨pos,t,mt,eq⟩ := tags d mem
      rcases List.mem_cons.mp mt with rfl|e
      · simp [test,eq] at h
      exact ⟨pos,t,e,eq⟩)
    obtain ⟨sum,len⟩ := both test L
    rw [← len,← sum,List.length_cons,Int.natCast_add,Int.natCast_add,Int.natCast_one,
        Int.mul_add,Int.mul_add,Int.mul_add,Int.mul_one]
    omega

def pair (r s S i : Int) := Grid r S i ∨ Grid s S i

private theorem diff (u : Grid r S x) (v : Grid s S y) : Grid (s-r) S (y-x) := by
  obtain ⟨i,rfl⟩ := u
  obtain ⟨j,rfl⟩ := v
  exact ⟨j-i,by rw [Int.mul_sub]; omega⟩

theorem tags (h : Chain (pair r s S) (-1) L) :
    ∀ d∈L, 0≤d ∧ ∃ t∈[0,s-r,r-s], Grid t S d := by
  intro d m
  obtain ⟨_,pos,i,j,e,f,rfl⟩ := h.gaps d m
  refine ⟨by omega,?_⟩
  rcases e with e|e <;> rcases f with f|f
  · exact ⟨0,by simp,by simpa using diff e f⟩
  · exact ⟨s-r,by simp,diff e f⟩
  · exact ⟨r-s,by simp,diff e f⟩
  · exact ⟨0,by simp,by simpa using diff e f⟩

theorem nonneg (p : 0<S) (ha : 0≤A) (hb : 0≤B) : 0≤rate S A B :=
  Int.mul_nonneg (Int.mul_nonneg (by omega) ha) hb

def charge (S A B : Int) := 6*(S*A*A)+8*rate S A B

theorem cost_window {xs : List Int} {ts : List Turn}
    (p : 0<S) (ha : 0≤A) (hb : 0≤B) (nd : xs.Nodup)
    (ab : a≤b) (free : Clear flat ts) (iso : Isolated (pair r s S) a b (phase ts).ink) :
    rate S A B * count xs a b (marked (phase ts).ink) ≤ charge S A B + 2*B*B*(b-a) := by
  obtain ⟨L,R,u,v,w,k⟩ := two_chains nd ab free iso
  have l := palette p ha hb u.inc (tags u)
  have m := palette p ha hb v.inc (tags v)
  have sum := Int.mul_le_mul_of_nonneg_left w (show 0 ≤ 2*B*B from
    by rw [Int.mul_assoc]; have := sq B; omega)
  have cnt := Int.mul_le_mul_of_nonneg_left (Int.ofNat_le.mpr k) (nonneg p ha hb)
  rw [Int.mul_add] at sum
  simp only [Int.natCast_add,Int.mul_add] at cnt
  simp only [List.length_cons,List.length_nil,Int.natCast_add,Int.natCast_one,Int.natCast_zero,
    overhead,Int.mul_add,Int.mul_one,Int.mul_zero] at l m
  unfold charge
  omega

#print axioms triangle
#print axioms linear
#print axioms palette
#print axioms cost_window
end Crease.Strict
