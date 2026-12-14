import LawSupport
import Common

/-!
One-dimensional evaluation of the all-pairs law.
The zero radius occurs exactly w times. At each strictly positive radius
there are w-r pairs in each of the two possible orders.
-/

namespace Crease.Credits.Law

def triangle (w r : Nat) : Nat := if r = 0 then w else 2*(w-r)

private theorem tappend {α : Type} (xs ys : List α) (f : α → Nat) :
    total (xs ++ ys) f = total xs f + total ys f := by
  induction xs with
  | nil => simp
  | cons _ _ ih => simp [ih, Nat.add_assoc]

private theorem tflat {α β : Type} (xs : List α) (f : α → List β) (g : β → Nat) :
    total (xs.flatMap f) g = total xs (fun x => total (f x) g) := by
  induction xs with
  | nil => simp
  | cons _ _ ih => simp [tappend,ih]

private theorem tmap {α β : Type} (xs : List α) (f : α → β) (g : β → Nat) :
    total (xs.map f) g = total xs (fun x => g (f x)) := by
  simp [total, List.map_map, Function.comp_def]

private theorem pairs (w : Nat) (F : Nat → Nat) :
    total (radii w) F =
    total (List.range w) (fun a => total (List.range w) (fun b => F ((a-b)+(b-a)))) := by
  simp only [radii,tflat,tmap]

private theorem border (w : Nat) (F : Nat → Nat) :
    total (radii (w+1)) F =
    F 0 + 2 * total (List.range w) (fun i => F (i+1)) + total (radii w) F := by
  rw [pairs,pairs,List.range_succ_eq_map]
  simp only [tc,tmap,Nat.zero_sub,Nat.sub_zero,Nat.zero_add,Nat.add_zero,Nat.succ_sub_succ_eq_sub]
  rw [tplus]
  simp only [Nat.succ_eq_add_one]
  omega

private theorem added (w : Nat) (F : Nat → Nat) :
    total (List.range (w+1)) (fun r => triangle (w+1) r * F r) =
    F 0 + 2 * total (List.range w) (fun i => F (i+1)) +
    total (List.range w) (fun r => triangle w r * F r) := by
  let inc := fun r : Nat => if r = 0 then F 0 else 2 * F r
  have add : total (List.range (w+1)) inc =
      F 0 + 2 * total (List.range w) (fun i => F (i+1)) := by
    rw [List.range_succ_eq_map,tc,tmap]
    simp [inc,tmul]
  have prev : total (List.range (w+1)) (fun r => triangle w r * F r) =
      total (List.range w) (fun r => triangle w r * F r) := by
    rw [List.range_succ,tappend,tc,tn]
    by_cases e : w = 0 <;> simp [triangle,e]
  rw [← add, ← prev, ← tplus]
  apply tcongr
  intro r hr
  have lt := List.mem_range.mp hr
  by_cases h : r = 0
  · simp [triangle,h,inc,Nat.succ_mul,Nat.add_comm]
  simp only [triangle,inc,if_neg h]
  rw [show 2*(w+1-r) = 2 + 2*(w-r) by omega,Nat.add_mul]

theorem triangular (w : Nat) (F : Nat → Nat) :
    ((radii w).map F).sum = ((List.range w).map (fun r => triangle w r * F r)).sum := by
  change total (radii w) F = total (List.range w) (fun r => triangle w r * F r)
  induction w with
  | zero => rfl
  | succ w ih => rw [border,added,ih]

theorem triangular_sample (ws : List Nat) (copies : Nat → Nat) (F : Nat → Nat) :
    total (sample copies ws) (fun x => F x.2) =
    total ws (fun w => copies w * total (List.range w) (fun r => triangle w r * F r)) := by
  rw [sample,tflat]
  apply tcongr
  intro w _
  rw [total,block_sum,triangular]
  rfl

/-- Least common denominator of all per-width distributions. -/
def denominator : List Nat → Nat
  | [] => 1
  | w::ws => Nat.lcm (w*w) (denominator ws)

private theorem divides (ws : List Nat) :
    denominator ws ∣ mass ws ∧ ∀ w ∈ ws, w*w ∣ denominator ws := by
  induction ws with
  | nil => simp [mass,denominator]
  | cons w ws ih =>
    rw [mass,denominator]
    refine ⟨Nat.lcm_dvd (Nat.dvd_mul_right _ _) (Nat.dvd_mul_left_of_dvd ih.1 _),?_⟩
    intro v hv
    rcases List.mem_cons.mp hv with rfl | mem
    · exact Nat.dvd_lcm_left _ _
    exact Nat.dvd_trans (ih.2 v mem) (Nat.dvd_lcm_right _ _)

def triangularScore (ws : List Nat) (m : Nat) (F : Nat → Nat) : Nat :=
  total ws (fun w => (m / (w*w)) * total (List.range w) (fun r => triangle w r * F r))

/-- Replacing the product by the lcm preserves the exact eligibility test,
    even at ties. No comparison of rounded probabilities is required. -/
theorem lcm_threshold (ws : List Nat) (F : Nat → Nat) (J d : Nat) :
    ((J+1)*(ws.length*mass ws)*d^2 ≤ J * triangularScore ws (mass ws) F) ↔
    ((J+1)*(ws.length*denominator ws)*d^2 ≤ J * triangularScore ws (denominator ws) F) := by
  obtain ⟨mul,all⟩ := divides ws
  obtain ⟨k,eq⟩ := mul
  by_cases hp : 0 < mass ws
  · have pos : 0 < k := by
      by_cases e : k = 0
      · simp [e] at eq
        omega
      omega
    have scaled : triangularScore ws (mass ws) F = k * triangularScore ws (denominator ws) F := by
      rw [triangularScore, triangularScore, ← tmul]
      apply tcongr
      intro w hw
      rw [eq,Nat.mul_comm (denominator ws),Nat.mul_div_assoc k (all w hw),Nat.mul_assoc]
    rw [scaled,eq,show (J+1)*(ws.length*(denominator ws*k))*d^2 =
        k*((J+1)*(ws.length*denominator ws)*d^2) by ac_rfl,
        Nat.mul_left_comm J k,Nat.mul_le_mul_left_iff pos]
  have zero : mass ws = 0 := by omega
  have den : denominator ws = 0 := by
    clear eq hp
    induction ws with
    | nil => simp [mass] at zero
    | cons w ws ih =>
      rw [mass,Nat.mul_eq_zero] at zero
      rw [denominator]
      rcases zero with z | z
      · simp [z]
      simp [ih (divides ws).2 z]
  simp [zero, den]

#print axioms triangular
#print axioms triangular_sample
#print axioms lcm_threshold

end Crease.Credits.Law
