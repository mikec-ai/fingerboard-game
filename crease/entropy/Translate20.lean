import PriceHard
import ScriptOps
import Blank

/-!
Transport a complete-reset program by an arbitrary integer displacement.
No contact-freedom condition is required. Concatenating translated programs
proves subadditivity for finite words and the one-site extension estimate.
-/

namespace Crease.Entropy
open Crease.Reset Crease.Credits

namespace Translate

def move (a : Int) (t : Turn) : Turn := { t with h := t.h + a }
def plan (a : Int) (p : Program) : Program := p.map (List.map (move a))

variable {a : Int} {ts : List Turn} {m n : Nat} {p : Program}

structure Same (a : Int) (ts : List Turn) : Prop where
  pos : ∀ z, (phase (ts.map (move a))).pos (z+a) = (phase ts).pos z+a
  ink : ∀ z, (phase (ts.map (move a))).ink (z+a) = (phase ts).ink z

private theorem next (h : Same a ts) (t : Turn) : Same a (ts++[t]) := by
  have base : phase (ts++[t]) = turn (phase ts) t := by simp [phase,List.foldl_append]
  have big : phase ((ts++[t]).map (move a)) =
      turn (phase (ts.map (move a))) (move a t) := by simp [phase,List.foldl_append]
  constructor
  · intro z
    rw [base,big]
    simp only [turn,h.pos,move,bend,Int.add_lt_add_iff_right]
    split <;> omega
  · intro z
    rw [base,big]
    simp only [turn,crosses,move,show z+a-1=z-1+a by omega, show z+a+1=z+1+a by omega,
      h.pos,h.ink,Int.add_lt_add_iff_right,ne_eq,Int.add_left_inj]

theorem same (a : Int) (ts : List Turn) : Same a ts := by
  suffices ∀ pre, Same a pre → Same a (pre++ts) from
    this [] ⟨fun _ => rfl, fun _ => rfl⟩
  induction ts with
  | nil => simp
  | cons t ts ih =>
    intro pre h
    simpa using ih (pre++[t]) (next h t)

theorem productive (a : Int) (live : Lower.Productive ts) :
    Lower.Productive (ts.map (move a)) := by
  intro pre t rest eq
  obtain ⟨xs,ys,step,rfl,tail⟩ := List.map_eq_append_iff.mp eq
  obtain ⟨u,us,rfl,rfl,_⟩ := List.map_eq_cons_iff.mp tail
  obtain ⟨x,hx⟩ := live xs u us step
  refine ⟨x+a,?_⟩
  simpa only [crosses,move,show x+a-1=x-1+a by omega, show x+a+1=x+1+a by omega,
    (same a xs).pos,ne_eq,Int.add_left_inj] using hx

theorem live (a : Int) (ok : ∀ ts ∈ p, Lower.Productive ts) :
    ∀ ts ∈ plan a p, Lower.Productive ts := by
  intro ts hts
  obtain ⟨vs,hvs,rfl⟩ := List.mem_map.mp hts
  exact productive a (ok vs hvs)

theorem legal (ok : Legal m p) (left : 0 ≤ a) (right : (m:Int)+a ≤ n) :
    Legal n (plan a p) := by
  intro ts hts x ink
  obtain ⟨vs,hvs,rfl⟩ := List.mem_map.mp hts
  have miss := (same a vs).ink (x-a)
  rw [Int.sub_add_cancel] at miss
  rw [miss] at ink
  have := ok vs hvs _ ink
  omega

theorem price (a : Int) (p : Program) : cost (plan a p) = cost p := by
  unfold plan
  induction p with
  | nil => rfl
  | cons ts ps ih => simp [cost,ih]

theorem write (a : Int) (p : Program) (u : Memory) (z : Int) :
    play (plan a p) u (z+a) = play p (fun i => u (i+a)) z := by
  unfold plan
  induction p generalizing u with
  | nil => rfl
  | cons ts ps ih =>
    rw [List.map_cons,play,play,ih]
    simp only [overlay,(same a ts).ink]
    rfl

theorem preserve (ok : Legal m p) (u : Memory) (x : Int)
    (off : x ≤ a ∨ (m:Int)+a < x) :
    play (plan a p) u x = u x := by
  unfold plan
  induction p generalizing u with
  | nil => rfl
  | cons ts ps ih =>
    have miss : (phase (ts.map (move a))).ink x = none := by
      apply Classical.byContradiction
      intro ink
      have eq := (same a ts).ink (x-a)
      rw [Int.sub_add_cancel] at eq
      rw [eq] at ink
      have := ok ts (by simp) (x-a) ink
      omega
    rw [List.map_cons,play,ih (fun vs h => ok vs (List.mem_cons_of_mem _ h))]
    simp [overlay,miss]

theorem writes {w : List Bool} (a : Int) (u : Memory)
    (written : (sites m).map (play p blank) = w.map some) :
    ((sites m).map (fun i => i+a)).map (play (plan a p) u) = w.map some := by
  rw [←written,List.map_map]
  apply List.map_congr_left
  intro i hi
  have mark : play p blank i ∈ w.map some := written ▸ List.mem_map_of_mem (f:=play p blank) hi
  obtain ⟨s,_,e⟩ := List.mem_map.mp mark
  dsimp only [Function.comp_apply]
  rw [write,playback,←e]
  rfl

theorem segments (n m : Nat) :
    sites (n+m) = sites n ++ (sites m).map (fun i => i+(n:Int)) := by
  simp only [sites,List.range_add,List.map_append,List.map_map,Function.comp_def]
  congr 1
  apply List.map_congr_left
  intros
  omega

end Translate

theorem printed_append {n m k l : Nat} {v w : List Bool}
    (h : Lower.Printed n k v) (g : Lower.Printed m l w) :
    Lower.Printed (n+m) (k+l) (v++w) := by
  obtain ⟨p,ok₁,live₁,c₁,w₁⟩ := h
  obtain ⟨q,ok₂,live₂,c₂,w₂⟩ := g
  refine ⟨p ++ Translate.plan n q,?_,?_,?_,?_⟩
  · intro ts hts
    rcases List.mem_append.mp hts with a|a
    · intro i hi
      have := ok₁ ts a _ hi
      omega
    · exact Translate.legal ok₂ (by omega : 0 ≤ (n:Int)) (by omega) ts a
  · intro ts hts
    exact (List.mem_append.mp hts).elim (live₁ ts) (Translate.live n live₂ ts)
  · rw [cost_append,Translate.price]
    omega
  · rw [Translate.segments, List.map_append,List.map_append,play_append,
      Translate.writes n _ w₂, ←w₁]
    congr 1
    apply List.map_congr_left
    intro i hi
    have := mem_sites.mp hi
    exact Translate.preserve ok₂ _ _ (.inl this.2)

theorem printed_bit (b : Bool) : Lower.Printed 1 1 [b] := by
  have cert := direct_certified 1 [1] (fun _ => b) (by simp)
  refine ⟨_,cert.1, Lower.productive cert,?_,?_⟩
  · rw [direct_cost]
    exact Nat.le_refl _
  · change [play (direct [1] (fun _ => b)) blank 1] = [some b]
    rw [direct_play]
    simp

theorem prepend {n k : Nat} {w : List Bool} (h : Lower.Printed n k w) (b : Bool) :
    Lower.Printed (n+1) (k+1) (b::w) := by
  rw [Nat.add_comm n 1,Nat.add_comm k 1]
  exact printed_append (printed_bit b) h

#print axioms Translate.same
#print axioms Translate.write
#print axioms Translate.productive
#print axioms Translate.preserve
#print axioms printed_append
#print axioms prepend

end Crease.Entropy
