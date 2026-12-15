import GateArchive

/-! The readout gates all toggle the same separate target. Grouping
by the first control leaves only the second control to be specified.
We prove soundness even for repeated gates by counting fired gates. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
open scoped Classical
variable {W : Type}

def pins : Ctrl W → Option W × Option W
  | .top => (none,none)
  | .test i => (some i,none)
  | .pair i j _ => (some i,some j)

def signal (x : W → Bool) : Option W → Bool
  | none => true
  | some i => x i

theorem fires (x : W → Bool) (c : Ctrl W) :
    (signal x (pins c).1 && signal x (pins c).2) = c.eval x := by
  cases c <;> simp [signal,pins,Ctrl.eval]

theorem parity (x : W → Bool) (l : List (Ctrl W)) :
    toggles x l false = decide (l.countP (fun g => g.eval x) % 2 = 1) := by
  induction l with
  | nil => simp [toggles]
  | cons a l ih =>
    rw [toggles,toggles_xor,ih,List.countP_cons]
    cases h : a.eval x
    · simp
    · apply Bool.eq_iff_iff.mpr
      simp
      omega

variable [Fintype W]

def bucket : List (Ctrl W) → Option W → List (Option W)
  | [],_ => []
  | a::l,w => if w = (pins a).1 then (pins a).2 :: bucket l w else bucket l w

theorem bin_count (l : List (Ctrl W)) (f : Option W → Option W → Bool) :
    ∑ w, (bucket l w).countP (f w) = l.countP (fun c => f (pins c).1 (pins c).2) := by
  induction l with
  | nil => simp [bucket]
  | cons a l ih =>
    have eq (w : Option W) : (bucket (a::l) w).countP (f w) =
        (bucket l w).countP (f w) + if w = (pins a).1 then
          (if f (pins a).1 (pins a).2 then 1 else 0) else 0 := by
      by_cases h : w = (pins a).1
      · subst w; simp [bucket,List.countP_cons]
      · simp [bucket,h]
    simp only [eq,sum_add_distrib,sum_ite_eq',mem_univ,↓reduceIte,ih,List.countP_cons]

theorem bin_total (l : List (Ctrl W)) : ∑ w, (bucket l w).length = l.length := by
  simpa using bin_count l (fun _ _ => true)

abbrev Out (W : Type) [Fintype W] (q : ℕ) := Record (Option W) q (fun _ => Option W)

theorem recast {X : Type} {a b : Fintype X} {n : ℕ} (h : @Fintype.card X a ≤ n) :
    @Fintype.card X b ≤ n :=
  (@Fintype.card_congr X X b a (Equiv.refl X)).le.trans h

theorem out_count (W : Type) [Fintype W] (q : ℕ) :
    Fintype.card (Out W q) ≤ 2^(q + (Fintype.card W + 1)) * (Fintype.card W + 1)^q := by
  rw [← Fintype.card_option]
  exact recast (record_count (fun _ : Quota (Option W) q => Option W) _ (fun _ => rfl))

variable {q : ℕ}

def group (l : List (Ctrl W)) (h : l.length = q) : Out W q :=
  ⟨quota (fun w => (bucket l w).length) ((bin_total l).trans h),fun i =>
    (bucket l i.1).get ⟨i.2.val,i.2.isLt⟩⟩

def expand (c : Out W q) (w : Option W) : List (Option W) :=
  List.ofFn (fun i : Fin (c.1.val w).val => c.2 ⟨w,i⟩)

theorem expand_group (l : List (Ctrl W)) (h : l.length = q) :
    expand (group l h) = bucket l := by
  funext w
  exact List.ofFn_get (bucket l w)

theorem group_sound (l r : List (Ctrl W)) (hl : l.length = q) (hr : r.length = q)
    (same : group l hl = group r hr) (x : W → Bool) :
    toggles x l false = toggles x r false := by
  let f := fun w v => signal x w && signal x v
  have count (p : List (Ctrl W)) : ∑ w, (bucket p w).countP (f w) =
      p.countP (fun c => c.eval x) := by simp only [bin_count,f,fires]
  have bins : bucket l = bucket r := by rw [← expand_group l hl,← expand_group r hr,same]
  rw [parity,parity,← count,← count,bins]

#print axioms group_sound
#print axioms out_count
end
end Crease.Law.Gate.Version
