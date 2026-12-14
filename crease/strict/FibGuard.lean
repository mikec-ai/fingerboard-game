import FibSigns

/-!
# Exact exterior legality and terminal placement

The initial fold is centered at H. The largest distance touched is
exactly the sum of the selected gaps plus the terminal gap. This proves
both directions of the exterior test, including partial pairs.
-/
namespace Crease.Strict.Fib
open Reset Transfer

variable {H h U d : Int} {f : Frame} {a m n : Nat} {ds : List Int}

def Bounded (H U : Int) (f : Frame) :=
  ∀ i, (2*H-i ≤ f.pos i ∧ i ≤ f.pos i) ∧
    (f.ink i ≠ none → 2*H-i ≤ U ∧ i ≤ U)

theorem Bounded.step (s : Bounded H U f) (le : h≤U) (w : Bool) :
    Bounded H U (turn f (left h w)) := by
  intro i
  obtain ⟨bounds,limit⟩ := s i
  constructor
  · simp [turn,left,bend]; split <;> omega
  · by_cases e : f.pos i=h
    · intro _; omega
    · simpa [turn,left,crosses,e] using limit

private theorem sum_nonneg (pos : ∀ d∈ds, 0≤d) : 0≤ds.sum := by
  induction ds with
  | nil => simp
  | cons i ds ih => exact Int.add_nonneg (pos i (by simp)) (ih (fun j h => pos j (by simp [h])))

theorem Bounded.climb (s : Bounded H U f) (ds : List Int)
    (pos : ∀ d∈ds, 0≤d) (cap : h+ds.sum≤U) (v : Int → Bool) :
    Bounded H U ((Fib.climb v h ds).foldl turn f) := by
  induction ds generalizing h f with
  | nil => exact s
  | cons d ds ih =>
    have rest : ∀ z∈ds, 0≤z := fun z m => pos z (by simp [m])
    have nz := sum_nonneg rest
    rw [List.sum_cons] at cap
    exact ih (s.step (show h+d≤U by omega) (v (h+d))) rest (by omega)

theorem stage_bounded (pos : ∀ d∈ds, 0≤d) (p : 0<d) (v : Int → Bool) (H : Int) (w : Bool) :
    Bounded H (H+ds.sum+d) (phase (stage v H ds d w)) := by
  have nz := sum_nonneg pos
  have initial : Bounded H (H+ds.sum+d) (turn flat (left H (v H))) := by
    intro i
    constructor
    · simp [turn,left,flat,bend]; split <;> omega
    · by_cases e : i=H
      · intro _; omega
      · simp [turn,left,flat,crosses,e]
  rw [stage,phase_last]
  exact (initial.climb ds pos (show H+ds.sum≤H+ds.sum+d by omega) v).step (Int.le_refl _) w

theorem nonnegative (a m : Nat) : ∀ d∈gaps a m, 0≤d := by
  induction m with
  | zero => simp [gaps]
  | succ m ih =>
    intro d mem
    rw [gaps] at mem
    have := (monotone (a+2*(m+1))).1
    have := (monotone (a+2*(m+1)+1)).1
    rcases List.mem_cons.mp mem with rfl|mem
    · omega
    rcases List.mem_cons.mp mem with rfl|mem
    · omega
    exact ih _ mem

theorem edge (pos : ∀ d∈ds, 0≤d) (v : Int → Bool) (H : Int) :
    (phase (prep v H ds)).pos (H+ds.sum)=H+ds.sum := by
  have ray (f : Frame) (h : Int) (e : ∀ x, h≤x → f.pos x=x) (l : List Int)
      (p : ∀ d∈l, 0≤d) :
      ((climb v h l).foldl turn f).pos (h+l.sum)=h+l.sum := by
    induction l generalizing f h with
    | nil => exact e _ (by simp)
    | cons d l ih =>
      have step := p d (by simp)
      rw [climb,List.foldl_cons,List.sum_cons,← Int.add_assoc]
      apply ih _ _ _ (fun j m => p j (by simp [m]))
      intro x a
      simp [turn,bend,left,e x (by omega),show ¬x<h+d by omega]
  apply ray (turn flat (left H (v H))) H _ ds pos
  intro x a
  simp [turn,flat,left,bend,show ¬ x<H by omega]

theorem exterior (base : 2≤a) (pos : 0<d) (small : d<F a)
    (pre : ds <+: gaps a m) (v : Int → Bool) (H : Int) (w : Bool) :
    Allowed n (stage v H ds d w) ↔ 1≤H-ds.sum-d ∧ H+ds.sum+d≤(n:Int) := by
  have nz : ∀ t∈ds, 0≤t := fun t h => nonnegative _ _ _ (pre.subset h)
  constructor
  · intro valid
    have tip : fresh (prep v H ds) (H+ds.sum) :=
      ((prefix_ready base small pre v H).fresh_iff _).mpr (edge nz v H)
    have last := (terminal_signs base pos small pre v H w (H+ds.sum+d) w).mpr
      (.inl ⟨by rw [Int.add_sub_cancel]; exact tip,rfl⟩)
    have hi := valid (H+ds.sum+d) (by rw [last.2]; simp)
    have pair := (paired (left H (v H)) (climb v H ds ++ [left (H+ds.sum+d) w])).2
      (H+ds.sum+d) (by have := sum_nonneg nz; simp only [left]; omega)
    change (phase (stage v H ds d w)).ink (twin H (H+ds.sum+d)) =
      ((phase (stage v H ds d w)).ink (H+ds.sum+d)).map (!·) at pair
    have lo := valid _ (by rw [pair,last.2]; simp)
    unfold twin at lo
    omega
  · intro bounds i hit
    have := (stage_bounded nz pos v H w i).2 hit
    omega

#print axioms stage_bounded
#print axioms edge
#print axioms exterior
end Crease.Strict.Fib
