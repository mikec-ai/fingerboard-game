import Sharp

/-!
A grid classifier computed from a list of chains. The output is the sum
of signed threshold differences times integer weights, compared with zero.
The classifier has no validity test, memory, tips, or write primitive.
Coordinates on the two inputs to a chain are doubled to avoid fractions.
-/
namespace Crease.Grid
open Crease.Reset Crease.Credits

structure Cell where
  bias : Int
  up : Bool
  weight : Int

structure Sample where
  left : Int
  right : Int
  score : Int

def bit (v b : Int) : Int := if v > 2*b then 1 else 0

def route (c : Cell) (v : Int) : Int :=
  if c.up then max v (4*c.bias-v) else min v (4*c.bias-v)

def feed (s : Sample) (c : Cell) : Sample :=
  ⟨route c s.left, route c s.right,
   s.score + c.weight * (bit s.right c.bias - bit s.left c.bias)⟩

abbrev Net := List (List Cell)

def units (p : Net) : Nat := (p.map List.length).sum

def raw (p : Net) (x : Int) : Int :=
  (p.map fun cs => (cs.foldl feed ⟨2*x-1,2*x+1,0⟩).score).sum

def cell (w : Int) (t : Turn) : Cell :=
  ⟨t.h,t.moveLeft,if t.sense then w else -w⟩

def code (w : Int) : Option Bool → Int
  | none => 0
  | some b => if b then w else -w

def sample (f : Frame) (w x : Int) : Sample :=
  ⟨f.pos (x-1)+f.pos x, f.pos x+f.pos (x+1), code w (f.ink x)⟩

theorem edge (t : Turn) (w a b : Int) (adj : a = b+1 ∨ a = b-1) :
    route (cell w t) (a+b) = bend t a + bend t b := by
  unfold route cell bend
  cases h : t.moveLeft <;> simp [h] <;> split <;> split <;> omega

theorem snoc {P : List Turn → Prop} (start : P [])
    (next : ∀ ts t, P ts → P (ts ++ [t])) (ts : List Turn) : P ts := by
  suffices ∀ a b, P a → P (a ++ b) by simpa using this [] ts start
  intro a b
  induction b generalizing a with
  | nil => simp
  | cons t b ih =>
    intro ok
    simpa using ih (a++[t]) (next _ t ok)

theorem more (ts : List Turn) (t : Turn) :
    phase (ts++[t]) = turn (phase ts) t := by simp [phase,List.foldl_append]

theorem ink_tip (ts : List Turn) (x : Int) :
    (phase ts).ink x ≠ none → (phase ts).pos (x-1) = (phase ts).pos (x+1) := by
  induction ts using snoc with
  | start => simp [phase,flat]
  | next ts t ih =>
    rw [more]
    by_cases h : crosses (phase ts) t x
    · have eq : (phase ts).pos (x-1) = twin t.h ((phase ts).pos (x+1)) := by
        have := transverse h
        unfold twin
        omega
      simp only [turn,eq]
      unfold bend twin
      cases h : t.moveLeft <;> simp [h] <;> split <;> split <;> omega
    · simp only [turn, if_neg h]
      exact fun e => congrArg _ (ih e)

theorem step (ts : List Turn) (t : Turn) (x w : Int) :
    feed (sample (phase ts) w x) (cell w t) =
      sample (turn (phase ts) t) w x := by
  have l := unit_edges ts (x-1)
  rw [show x-1+1=x by omega] at l
  have r := unit_edges ts x
  have hl := edge t w ((phase ts).pos (x-1)) ((phase ts).pos x) (by omega)
  have hr := edge t w ((phase ts).pos x) ((phase ts).pos (x+1)) (by omega)
  unfold feed sample
  rw [hl,hr]
  simp only [turn]
  congr 1
  have fresh : crosses (phase ts) t x → (phase ts).ink x = none := by
    intro hit
    have neq := (transverse hit)
    apply Classical.byContradiction
    intro h
    have same := ink_tip ts x h
    omega
  by_cases hit : crosses (phase ts) t x
  · have nil := fresh hit
    have ht := transverse hit
    have center : (phase ts).pos x = t.h := (of_decide_eq_true hit).1
    have signs : t.h-1 < t.h+1 := by omega
    have a : bit (t.h-1+t.h) t.h = 0 := if_neg (by omega)
    have b : bit (t.h+t.h-1) t.h = 0 := if_neg (by omega)
    have c : bit (t.h+1+t.h) t.h = 1 := if_pos (by omega)
    have d : bit (t.h+t.h+1) t.h = 1 := if_pos (by omega)
    rcases ht with ⟨u,v⟩|⟨u,v⟩ <;> cases hs : t.sense <;>
      simp [hit,nil,code,cell,hs,u,v,center,signs,show ¬ t.h+1 < t.h-1 by omega,
            a,b,c,d,← Int.add_assoc,← Int.add_sub_assoc]
  · have off : bit ((phase ts).pos x + (phase ts).pos (x+1)) t.h =
        bit ((phase ts).pos (x-1) + (phase ts).pos x) t.h := by
      simp [crosses] at hit
      unfold bit
      split <;> split <;> omega
    simp [hit,cell,off]

theorem chain (ts : List Turn) (w x : Int) :
    (ts.map (cell w)).foldl feed ⟨2*x-1,2*x+1,0⟩ =
      sample (phase ts) w x := by
  induction ts using snoc with
  | start =>
    simp [sample,phase,flat,code]
    <;> omega
  | next ts t ih =>
    rw [List.map_append,List.foldl_append,ih,more]
    exact step ts t x w

def compile : Program → Int → Net
  | [], _ => []
  | ts :: p, w => ts.map (cell w) :: compile p (2*w)

theorem price (p : Program) (w : Int) : units (compile p w) = cost p := by
  induction p generalizing w with
  | nil => rfl
  | cons ts p ih =>
    simp only [units,compile,List.map_cons,List.length_map,List.sum_cons,cost]
    exact congrArg (ts.length + ·) (ih (2*w))

def agrees (b : Option Bool) (v : Int) : Prop :=
  match b with
  | none => v = 0
  | some true => 0 < v
  | some false => v < 0

theorem vote (w v : Int) (old new : Option Bool)
    (l : -w < v) (r : v < w) (a : agrees old v) :
    let z := v + code w new;
    -(2*w) < z ∧ z < 2*w ∧ agrees (new.or old) z := by
  cases new with
  | none =>
    simp [code,Option.or]
    exact ⟨by omega,by omega,a⟩
  | some b =>
    cases b <;> simp [code,Option.or,agrees] <;> omega

theorem score (p : Program) (u : Memory) (x v w : Int)
    (l : -w < v) (r : v < w) (a : agrees (u x) v) :
    agrees (play p u x) (v + raw (compile p w) x) := by
  induction p generalizing u v w with
  | nil => simpa [play,compile,raw] using a
  | cons ts p ih =>
    obtain ⟨l',r',a'⟩ := vote w v (u x) ((phase ts).ink x) l r a
    have h := ih (overlay (phase ts).ink u) (v + code w ((phase ts).ink x)) (2*w) l' r' a'
    simp only [play,compile,raw,List.map_cons,List.sum_cons,chain,sample,← Int.add_assoc]
    exact h

/-- No geometry restrictions are imposed on the classifier's hypothesis
class. For every sufficiently long consecutive grid it realizes *every*
binary labelling using at most the indicated number of shared cells. -/
theorem grid_upper (d : Nat) (hd : 2 ≤ d) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n → ∀ g : Int → Bool, ∃ net : Net,
      d*n.log2*units net ≤ (d+1)*n ∧
      ∀ x : Int, 1 ≤ x → x ≤ (n:Int) →
        (if g x then 0 < raw net x else raw net x < 0) := by
  obtain ⟨n₀,law⟩ := sharp_blank d hd
  refine ⟨n₀,?_⟩
  intro n big g
  obtain ⟨p,_,written,fee⟩ := (law n big).1 g
  refine ⟨compile p 1,by rwa [price],?_⟩
  intro x lo hi
  have out := score p blank x 0 1 (by decide) (by decide) rfl
  rw [written x lo hi,Int.zero_add] at out
  cases h : g x <;> simp [h,agrees] at out ⊢ <;> exact out

#print axioms step
#print axioms chain
#print axioms price
#print axioms score
#print axioms grid_upper
end Crease.Grid
