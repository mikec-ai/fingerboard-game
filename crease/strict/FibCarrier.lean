import FibNet

/-!
# The last-pair carrier contract

There are m complete preparatory pairs before the last pair with
Fibonacci indices i and i+1. Two copies stop at the two possible ends
of that pair. Each then performs its terminal turn.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {i m n : Nat} {d H : Int} {ds : List Int}

def halfGaps (i m : Nat) := gaps i m ++ [2*F i]
def fullGaps (i m : Nat) := halfGaps i m ++ [F (i+1)]
def distance (i m : Nat) := (fullGaps i m).sum

theorem sum_cat (l r : List Int) : (l++r).sum = l.sum+r.sum := by
  induction l with
  | nil => simp
  | cons _ _ ih => simp [ih, Int.add_assoc]

theorem route (i m : Nat) :
    distance i m = (gaps i m).sum + 2*F i + F (i+1) := by
  simp [distance,fullGaps,halfGaps,sum_cat,Int.add_assoc]

theorem cat (v : Int → Bool) (H : Int) (l : List Int) (d : Int) :
    climb v H (l++[d]) = climb v H l ++ [left (H+l.sum+d) (v (H+l.sum+d))] := by
  induction l generalizing H with
  | nil => simp [climb]
  | cons _ _ ih => simp [climb,ih,Int.add_assoc]

theorem route_eq (base : 2≤i) (m : Nat) : gaps (i-2) (m+1) = fullGaps i m := by
  induction m with
  | zero =>
    rw [gaps,show i-2+2*(0+1)=i by omega]
    rfl
  | succ m ih =>
    rw [gaps,ih,show i-2+2*(m.succ+1)=i+2*(m+1) by omega]
    unfold fullGaps halfGaps
    rw [gaps]; rfl

theorem spacing (base : 10≤i) : 0<F (i-8) ∧ F (i-8)<F (i-2) := by
  obtain ⟨p,q⟩ := strict (i-8) (by omega)
  have one := (monotone (i-8+1)).2
  have two := raised (i-8+1+1) 2
  rw [show i-8+1+1+2*2=i-2 by omega] at two
  omega

theorem frequencies (base : 10≤i) : F i<F (i+1) ∧ F (i+1)<2*F i := by
  have a := strict (i-1) (by omega)
  rw [show i-1+1=i by omega] at a
  have b := F.eq_3 (i-1)
  rw [show i-1+1=i by omega,show (i-1).succ.succ=i+1 by omega] at b
  omega

theorem carrier_net (base : 10≤i) (v : Int → Bool) (H : Int) (m : Nat) (x : Int)
    (strip : H-distance i m ≤ x ∧ x ≤ H+distance i m) :
    ∃ y, x-F (i+1)≤y ∧ y≤x+F (i+1) ∧
      (fresh (prep v H (halfGaps i m)) y ∨ fresh (prep v H (fullGaps i m)) y) := by
  have bound : radius H x ≤ H+(gaps i m).sum+2*F i+F (i+1) := by
    rw [route] at strip
    unfold radius; omega
  obtain ⟨lo,hi⟩ := frequencies base
  have result := (entry (a:=i) (by omega) v H m).net lo hi bound
    (v (H+(gaps i m).sum+2*F i)) (v (H+(gaps i m).sum+2*F i+F (i+1)))
  simp only [fullGaps,halfGaps,prep,cat,sum_cat,List.sum_cons,List.sum_nil,
    Int.add_zero,Int.add_assoc,pair,List.cons_append] at result ⊢
  exact result

structure Output (n : Nat) (H : Int) (ds : List Int) (d : Int)
    (v : Int → Bool) (w : Bool) : Prop where
  clear : Clear flat (stage v H ds d w)
  safe : Allowed n (stage v H ds d w)
  price : (stage v H ds d w).length = ds.length + 2
  disjoint : ∀ x, fresh (prep v H ds) (x-d) → ¬fresh (prep v H ds) (x+d)
  signs : ∀ x c, wrote (stage v H ds d w) x c ↔
    (fresh (prep v H ds) (x-d) ∧ c=w) ∨ (fresh (prep v H ds) (x+d) ∧ c=(!w))

theorem output (base : 10≤i) (v : Int → Bool) (w : Bool)
    (lo : 1≤H-ds.sum-F (i-8)) (hi : H+ds.sum+F (i-8)≤(n:Int))
    (pre : ds <+: fullGaps i m) :
    Output n H ds (F (i-8)) v w := by
  rw [← route_eq (by omega : 2≤i)] at pre
  obtain ⟨pos,small⟩ := spacing base
  have b : 2≤i-2 := by omega
  have len (h : Int) (L : List Int) : (climb v h L).length = L.length := by
    induction L generalizing h with
    | nil => rfl
    | cons x L ih => simp [climb,ih]
  exact ⟨no_contact b pos small pre v H w,
    (exterior b pos small pre v H w).mpr ⟨lo,hi⟩,
    by simp [stage,prep,len], (prefix_ready b small pre v H).disjoint pos,
    terminal_signs b pos small pre v H w⟩

theorem carrier (base : 10≤i) (v : Int → Bool) (w : Bool)
    (lo : 1≤H-distance i m-F (i-8)) (hi : H+distance i m+F (i-8)≤(n:Int)) :
    Output n H (halfGaps i m) (F (i-8)) v w ∧
    Output n H (fullGaps i m) (F (i-8)) v w ∧
    ∀ x, H-distance i m ≤ x → x ≤ H+distance i m →
      ∃ y, x-F (i+1)≤y ∧ y≤x+F (i+1) ∧
        (fresh (prep v H (halfGaps i m)) y ∨ fresh (prep v H (fullGaps i m)) y) := by
  have step : (halfGaps i m).sum ≤ distance i m := by
    have := (monotone (i+1)).1
    simp [distance,fullGaps,sum_cat]; omega
  exact ⟨output base v w (by omega) (by omega) (m:=m) ⟨[F (i+1)],rfl⟩,
    output base v w lo hi (m:=m) ⟨[],by simp⟩,
    fun x p q => carrier_net base v H m x ⟨p,q⟩⟩

#print axioms spacing
#print axioms carrier_net
#print axioms output
#print axioms carrier
end Crease.Strict.Fib
