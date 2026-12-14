import FibMachine

/-!
# Safe interruption at every prefix

Write a=i−2. With m pairs the top Fibonacci index is a+2m.
After any k gap turns, including half a pair, the gap d to a terminal
turn may be any positive integer less than F(a).
-/
namespace Crease.Strict.Fib
open Reset Transfer

def F : Nat → Int
  | 0 => 0
  | 1 => 1
  | i+2 => F i + F (i+1)

def gaps (a : Nat) : Nat → List Int
  | 0 => []
  | m+1 => 2*F (a+2*(m+1)) :: F (a+2*(m+1)+1) :: gaps a m

def climb (v : Int → Bool) (h : Int) : List Int → List Turn
  | [] => []
  | d::ds => left (h+d) (v (h+d)) :: climb v (h+d) ds

def prep (v : Int → Bool) (H : Int) (ds : List Int) :=
  left H (v H) :: climb v H ds

def stage (v : Int → Bool) (H : Int) (ds : List Int) (d : Int) (w : Bool) :=
  prep v H ds ++ [left (H+ds.sum+d) w]

variable {a m k : Nat} {d h H : Int} {ts : List Turn} {v : Int → Bool} {ds : List Int}

theorem monotone (a : Nat) : 0 ≤ F a ∧ F a ≤ F (a+1) := by
  induction a with
  | zero => decide
  | succ a ih =>
    rw [show a.succ+1=a+2 by omega, F]
    omega

theorem strict (a : Nat) (n : 2≤a) : 0<F a ∧ F a < F (a+1) := by
  induction a with
  | zero => omega
  | succ a ih =>
    by_cases e : a=1
    · subst a; decide
    obtain ⟨p,q⟩ := ih (by omega)
    rw [show a.succ+1=a+2 by omega, F]
    omega

theorem raised (a m : Nat) : F a ≤ F (a+2*m) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [show a+2*m.succ=a+2*m+2 by omega, F]
    have := (monotone (a+2*m+1)).1
    omega

theorem length_gaps (a m : Nat) : (gaps a m).length = 2*m := by
  induction m with
  | zero => rfl
  | succ m ih => simp only [gaps,List.length_cons,ih]; omega

theorem interrupt (base : 2≤a) (small : d<F a) (k : Nat)
    (s : State ts h (heights (F (a+2*m)) (F (a+2*m+1)))) (v : Int → Bool) :
    Ready (ts ++ climb v h ((gaps a m).take k)) (h+((gaps a m).take k).sum) d := by
  induction m generalizing k ts h with
  | zero =>
    have g := (monotone a).2
    simp only [gaps,List.take_nil,climb,List.append_nil,List.sum_nil,Int.add_zero]
    simp at s
    exact s.ready (by unfold heights; have := (monotone a).1; intros; omega)
  | succ m ih =>
    let j := a+2*m
    let f := F (j+2)
    let g := F (j+2+1)
    have init := strict j (by unfold j; omega)
    have low : d < F j := Int.lt_of_lt_of_le small (raised a m)
    have ef : f = F j + F (j+1) := by unfold f; rw [F]
    have eg : g = F (j+1) + f := by unfold g; exact F.eq_3 (j+1)
    have lo : f < g := by omega
    have hi : g < 2*f := by omega
    have index : a+2*m.succ=j+2 := by unfold j; omega
    rw [index] at s
    rw [gaps,index]
    change Ready (ts ++ climb v h ((2*f :: g :: gaps a m).take k))
      (h+((2*f :: g :: gaps a m).take k).sum) d
    cases k with
    | zero =>
      simp only [List.take_zero,climb,List.append_nil,List.sum_nil,Int.add_zero]
      exact s.ready (by unfold heights; unfold f g at *; intros; omega)
    | succ k =>
      have one := first s lo hi (v (h+2*f))
      cases k with
      | zero =>
        simp only [List.take_succ_cons,List.take_zero,climb,List.append_nil,
          List.sum_nil,List.sum_cons,Int.add_zero]
        exact one.ready (by unfold middle; intros; omega)
      | succ k =>
        have two := second one lo hi (v (h+2*f+g))
        rw [show 2*f-g=F j by omega,show g-f=F (j+1) by omega] at two
        have u := ih k two
        simp only [List.take_succ_cons,climb,List.sum_cons,List.append_assoc,
          List.singleton_append,Int.add_assoc] at u ⊢
        exact u

theorem prefix_ready (base : 2≤a) (small : d<F a) (pre : ds <+: gaps a m)
    (v : Int → Bool) (H : Int) : Ready (prep v H ds) (H+ds.sum) d := by
  have bound := interrupt (m:=m) base small ds.length
    (start H (F (a+2*m)) (F (a+2*m+1)) (v H)) v
  rw [← List.prefix_iff_eq_take.mp pre] at bound
  exact bound

theorem no_contact (base : 2≤a) (pos : 0<d) (small : d<F a)
    (pre : ds <+: gaps a m) (v : Int → Bool) (H : Int) (w : Bool) :
    Clear flat (stage v H ds d w) := (prefix_ready base small pre v H).terminal pos w

#print axioms interrupt
#print axioms prefix_ready
#print axioms no_contact
end Crease.Strict.Fib
