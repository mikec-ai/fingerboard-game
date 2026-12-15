import Script
import Mathlib.Data.Finset.Card

/-!
Unit edge height on the infinite material strip, in the existing strict
world-coordinate semantics. Any two turns fit height four, and a third
strict turn forces at least six layers over some world unit interval.
-/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits Finset
open scoped Classical
noncomputable section

/-- Material edge [i,i+1] covers exactly the unit interval beginning at
this world coordinate, by unit_edges. Both orientations count. -/
def edgeAt (ts : List Turn) (i : ℤ) : ℤ :=
  min ((phase ts).pos i) ((phase ts).pos (i+1))

/-- Every finite collection of material edges covering a common world
unit interval at any prefix has at most four members. There is no cutoff
on the material indices. -/
def HeightFour (ts : List Turn) : Prop :=
  ∀ pre rest, ts = pre ++ rest → ∀ z : ℤ, ∀ s : Finset ℤ,
    (∀ i ∈ s, edgeAt pre i = z) → s.card ≤ 4

private def onRay (t : Turn) (z : ℤ) : Prop :=
  if t.moveLeft then t.h ≤ z else z < t.h

private def reflect (t : Turn) (z : ℤ) : ℤ := 2*t.h - 1 - z

private def edgeBend (t : Turn) (z : ℤ) : ℤ :=
  if onRay t z then z else reflect t z

private theorem reflected (t : Turn) (z : ℤ) :
    edgeBend t (reflect t z) = edgeBend t z := by
  unfold edgeBend onRay reflect
  cases h : t.moveLeft <;> simp [h] <;> split <;> split <;> omega

private theorem diff (t : Turn) (z : ℤ) : z ≠ reflect t z := by
  unfold reflect
  omega

private theorem bend_unit (t : Turn) (z : ℤ) :
    min (bend t z) (bend t (z+1)) = edgeBend t z := by
  unfold bend edgeBend onRay reflect
  cases h : t.moveLeft <;> simp [h] <;> split <;> split <;> split <;> omega

private theorem last_pos (ts : List Turn) (t : Turn) (x : ℤ) :
    (phase (ts++[t])).pos x = bend t ((phase ts).pos x) := by
  simp [phase,turn]

private theorem edge_step (ts : List Turn) (t : Turn) (i : ℤ) :
    edgeAt (ts++[t]) i = edgeBend t (edgeAt ts i) := by
  unfold edgeAt
  rw [last_pos,last_pos]
  rcases unit_edges ts i with h|h
  · rw [h,min_eq_left (show (phase ts).pos i ≤ (phase ts).pos i + 1 by omega)]
    exact bend_unit _ _
  · have eq : (phase ts).pos i = (phase ts).pos (i+1)+1 := by omega
    rw [min_comm,eq,min_eq_right (show (phase ts).pos (i+1) ≤ (phase ts).pos (i+1)+1 by omega)]
    exact bend_unit _ _

private theorem flat_edge (i : ℤ) : edgeAt [] i = i := by
  change min i (i+1) = i
  omega

/-- No strictness requirement for this upper bound. -/
theorem edge_count (ts : List Turn) (z : ℤ) :
    ∃ s : Finset ℤ, s.card ≤ 2^ts.length ∧ ∀ i, edgeAt ts i = z → i ∈ s := by
  induction ts using List.reverseRecOn generalizing z with
  | nil => exact ⟨{z},by simp,fun i h => by simpa [flat_edge] using h⟩
  | append_singleton ts t ih =>
    obtain ⟨s,small,keep⟩ := ih z
    obtain ⟨r,small',keep'⟩ := ih (reflect t z)
    refine ⟨s ∪ r, ?_,?_⟩
    · simp only [List.length_append,List.length_singleton,Nat.pow_succ]
      have := card_union_le s r
      omega
    · intro i e
      rw [edge_step,edgeBend] at e
      apply mem_union.mpr
      split at e
      · exact .inl (keep i e)
      · exact .inr (keep' i (by unfold reflect at e ⊢; omega))

theorem short_height {ts : List Turn} (short : ts.length ≤ 2) : HeightFour ts := by
  intro pre rest eq z s many
  rw [eq,List.length_append] at short
  obtain ⟨all,small,keep⟩ := edge_count pre z
  have sub : s ⊆ all := fun i hi => keep i (many i hi)
  have h := Nat.pow_le_pow_right (by decide : 0 < 2) (show pre.length ≤ 2 by omega)
  exact (card_le_card sub).trans (small.trans h)

private def Stack (ts : List Turn) (z : ℤ) (n : ℕ) : Prop :=
  ∃ s : Finset ℤ, s.card = n ∧ ∀ i ∈ s, edgeAt ts i = z

/-- Add multiplicities of two distinct intervals identified by a bend. -/
private theorem merge {ts : List Turn} {x y : ℤ} {a b : ℕ} (t : Turn)
    (left : Stack ts x a) (right : Stack ts y b) (dif : x ≠ y)
    (eq : edgeBend t y = edgeBend t x) :
    Stack (ts++[t]) (edgeBend t x) (a+b) := by
  obtain ⟨s,num,edge⟩ := left
  obtain ⟨r,num',edge'⟩ := right
  have sep : Disjoint s r := disjoint_left.mpr fun {i} hs hr =>
    dif ((edge i hs).symm.trans (edge' i hr))
  refine ⟨s ∪ r, by rw [card_union_of_disjoint sep,num,num'],?_⟩
  intro i hi
  rw [edge_step]
  rcases mem_union.mp hi with hs|hr
  · rw [edge i hs]
  · rw [edge' i hr,eq]

private theorem carry {ts : List Turn} {x : ℤ} {a : ℕ} (t : Turn)
    (h : Stack ts x a) : Stack (ts++[t]) (edgeBend t x) a := by
  obtain ⟨s,num,edge⟩ := h
  exact ⟨s,num,fun i hi => by rw [edge_step,edge i hi]⟩

private theorem interior (ts : List Turn) (t : Turn) (v : ℤ)
    (ok : AllPacket.strict (phase (ts++[t])).pos v) :
    if t.moveLeft then t.h < v else v < t.h := by
  obtain ⟨⟨x,atv⟩,straight⟩ := ok
  have line := straight x atv
  have l := unit_edges (ts++[t]) (x-1)
  have r := unit_edges (ts++[t]) x
  rw [show x-1+1=x by omega] at l
  have side (i : ℤ) : if t.moveLeft then t.h ≤ (phase (ts++[t])).pos i
      else (phase (ts++[t])).pos i ≤ t.h := by
    rw [last_pos]
    unfold bend
    cases h : t.moveLeft <;> simp [h] <;> split <;> omega
  have ll := side (x-1)
  have rr := side (x+1)
  cases h : t.moveLeft <;> simp [h] at ll rr ⊢ <;> omega

private theorem first_stack (a : Turn) (z : ℤ) (ok : onRay a z) : Stack [a] z 2 := by
  have base (x : ℤ) : Stack [] x 1 :=
    ⟨{x},by simp,fun i hi => by simpa [flat_edge] using hi⟩
  have doubled := merge a (base z) (base (reflect a z)) (diff a z) (reflected a z)
  rwa [edgeBend,if_pos ok] at doubled

private theorem second_ray (a b : Turn)
    (ok : AllPacket.strict (phase [a]).pos b.h)
    (z : ℤ) (ray : onRay b z) : Stack [a,b] z 2 := by
  have v := interior [] a b.h ok
  have stay : edgeBend b z = z := if_pos ray
  by_cases h : onRay a z
  · have done := carry b (first_stack a z h)
    rw [stay] at done
    exact done
  · have h' : onRay a (reflect b z) := by
      unfold onRay reflect at *
      cases ha : a.moveLeft <;> simp [ha] at v h ⊢ <;> omega
    have done := carry b (first_stack a _ h')
    rw [reflected,stay] at done
    exact done

private theorem second_peak (a b : Turn)
    (ok : AllPacket.strict (phase [a]).pos b.h) :
    Stack [a,b] (edgeBend b b.h) 4 := by
  have v := interior [] a b.h ok
  have left : onRay a b.h := by
    unfold onRay; cases ha : a.moveLeft <;> simp [ha] at v ⊢ <;> omega
  have right : onRay a (reflect b b.h) := by
    unfold onRay reflect; cases ha : a.moveLeft <;> simp [ha] at v ⊢ <;> omega
  exact merge b (first_stack a _ left) (first_stack a _ right) (diff b _) (reflected b _)

/-- The first strict pair concentrates four edges at the second hinge.
A third permissible hinge identifies this edge with a distinct edge
farther along the second ray. That edge already has at least two layers. -/
theorem third_six (a b c : Turn)
    (ok : AllPacket.strict (phase [a]).pos b.h)
    (ok' : AllPacket.strict (phase [a,b]).pos c.h) :
    ∃ z : ℤ, ∃ s : Finset ℤ, s.card = 6 ∧ ∀ i ∈ s, edgeAt [a,b,c] i = z := by
  let peak := edgeBend b b.h
  have v := interior [a] b c.h ok'
  have ray : onRay b (reflect c peak) := by
    unfold peak edgeBend onRay reflect
    cases hb : b.moveLeft <;> simp [hb] at v ⊢ <;> omega
  exact ⟨edgeBend c peak, merge c (second_peak a b ok)
    (second_ray a b ok _ ray) (diff c peak) (reflected c peak)⟩

theorem height_iff {ts : List Turn} (ok : ContactFree ts) :
    HeightFour ts ↔ ts.length ≤ 2 := by
  refine ⟨fun thin => ?_,short_height⟩
  match ts with
  | [] | [_] | [_,_] => simp
  | a::b::c::rest =>
    obtain ⟨z,s,num,edge⟩ := third_six a b c (ok [a] b (c::rest) rfl)
      (ok [a,b] c rest rfl)
    have h := thin [a,b,c] rest rfl z s edge
    omega

#print axioms height_iff
#print axioms third_six

end
end Crease.Law.Strip
