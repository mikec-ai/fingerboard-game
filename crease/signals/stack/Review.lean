import Std

/-!
Stack capacity for strict branching folds on a ray.

The height at i is the number of layers over the open unit interval (i,i+1)
measured from the current endpoint into the occupied ray. Tip locations are
integer vertices. Distances in a program are increments from that endpoint.
The file proves facts about this recurrence, including each intermediate
height, forbidden contacts and crossing counts. It does not formalize a
translation from signed words or the full-line reset semantics.
-/

namespace Crease.Stack

structure Profile where
  h : Nat → Nat
  tip : Nat → Prop

def flat (B : Nat) : Profile := ⟨fun _ => B, fun i => i = 0⟩

def jump (f : Profile) (a : Nat) : Profile :=
  ⟨fun i => f.h (a+i) + if i < a then f.h (a-1-i) else 0,
   fun i => i = 0 ∨ f.tip (a+i) ∨ (i ≤ a ∧ f.tip (a-i))⟩

def Fits (f : Profile) (R : Nat) : Prop := ∀ i, f.h i ≤ R

def Tail (f : Profile) (B L : Nat) : Prop :=
  (∀ i, L ≤ i → f.h i = B) ∧ (∀ i, L < i → ¬ f.tip i)

def Same (f g : Profile) (w : Nat) : Prop :=
  ∀ i, i < w → f.h i = g.h i ∧ (f.tip i ↔ g.tip i)

def Legal (f : Profile) (a : Nat) : Prop :=
  0 < a ∧ ¬ f.tip a ∧ 0 < f.h a ∧ f.h (a-1) = f.h a

def run (f : Profile) : List Nat → Profile
  | [] => f
  | a :: xs => run (jump f a) xs

def strict (f : Profile) : List Nat → Prop
  | [] => True
  | a :: xs => Legal f a ∧ strict (jump f a) xs

def loads (f : Profile) : List Nat → List Nat
  | [] => []
  | a :: xs => f.h a :: loads (jump f a) xs

theorem run_append (f : Profile) (p q : List Nat) :
    run f (p ++ q) = run (run f p) q := by
  induction p generalizing f with
  | nil => rfl
  | cons a xs ih => exact ih (jump f a)

theorem strict_append (f : Profile) (p q : List Nat) :
    strict f (p ++ q) ↔ strict f p ∧ strict (run f p) q := by
  induction p generalizing f with
  | nil => simp [strict,run]
  | cons a xs ih => simp only [List.cons_append, strict, run, ih, and_assoc]

theorem loads_append (f : Profile) (p q : List Nat) :
    loads f (p ++ q) = loads f p ++ loads (run f p) q := by
  induction p generalizing f with
  | nil => simp [loads,run]
  | cons a xs ih => simp only [List.cons_append, loads, run, ih, Nat.add_assoc]

/-- Every old layer ends up in a destination column. A bound on the final
profile therefore controls all earlier profiles, even on the parked region. -/
theorem fits_before_jump {f : Profile} {a R : Nat} (h : Fits (jump f a) R) :
    Fits f R := by
  intro i
  by_cases hi : i < a
  · have H := h (a-1-i)
    have ht : a-1-i < a := by omega
    have eq : a-1-(a-1-i) = i := by omega
    simp only [jump, if_pos ht, eq] at H
    omega
  · have H := h (i-a)
    have eq : a+(i-a) = i := by omega
    simp only [jump, eq] at H
    omega

theorem fits_before {f : Profile} {p : List Nat} {R : Nat}
    (h : Fits (run f p) R) : Fits f R := by
  induction p generalizing f with
  | nil => exact h
  | cons a xs ih => exact fits_before_jump (ih (f := jump f a) h)

theorem fits_prefix {f : Profile} {p q : List Nat} {R : Nat}
    (h : Fits (run f (p ++ q)) R) : Fits (run f p) R := by
  rw [run_append] at h
  exact fits_before h

/-- A prefix of width a+w at input controls width w at output. -/
theorem same_jump {f g : Profile} {a w : Nat} (H : Same f g (a+w)) :
    Same (jump f a) (jump g a) w := by
  intro i hi
  have h := H (a+i) (by omega)
  have h' := H (a-1-i) (by omega)
  have h'' := H (a-i) (by omega)
  simp only [jump, h.1, h.2, h'.1, h''.2, iff_self, and_self]

theorem same_run {f g : Profile} {p : List Nat} {w : Nat}
    (hw : 0 < w) (H : Same f g (p.sum + w)) :
    Same (run f p) (run g p) w ∧ (strict f p ↔ strict g p) ∧
      loads f p = loads g p := by
  induction p generalizing f g with
  | nil => simp only [List.sum_nil, Nat.zero_add] at H; exact ⟨H, Iff.rfl, rfl⟩
  | cons a xs ih =>
    rw [List.sum_cons, Nat.add_assoc] at H
    have ha := H a (by omega)
    have hb := H (a-1) (by omega)
    obtain ⟨p1,p2,p3⟩ := ih (same_jump H)
    refine ⟨p1, ?_, ?_⟩
    · simp only [strict, Legal, ha.2, ha.1, hb.1, p2]
    · simp only [loads, ha.1, p3]

/-- Material far beyond the child translates rigidly throughout its run. -/
theorem far_run {f : Profile} {p : List Nat} {i : Nat} (hi : p.sum ≤ i) :
    (run f p).h i = f.h (p.sum+i) ∧
      (p.sum < i → ((run f p).tip i ↔ f.tip (p.sum+i))) := by
  induction p generalizing f with
  | nil => simp [run]
  | cons a xs ih =>
    rw [List.sum_cons] at hi
    obtain ⟨hh, ht⟩ := ih (f := jump f a) (by omega)
    have hle : ¬ xs.sum+i < a := by omega
    refine ⟨?_, ?_⟩
    · rw [run, hh]
      simp only [jump, if_neg hle, Nat.add_zero, List.sum_cons, Nat.add_assoc]
    · intro hp
      rw [List.sum_cons] at hp
      have hlt : ¬ xs.sum+i ≤ a := by omega
      have hn : xs.sum+i ≠ 0 := by omega
      rw [run, ht (by omega)]
      simp only [jump, hn, hlt, false_and, or_false, false_or,
        List.sum_cons, Nat.add_assoc]

theorem open_branch {B L a R : Nat} {f : Profile} {p : List Nat}
    (hb : 0 < B) (tail : Tail f B L) (bound : Fits f R)
    (space : 2*p.sum+L < a) :
    (strict f (a::p) ↔ strict (flat (2*B)) p) ∧
    loads f (a::p) = B :: loads (flat (2*B)) p ∧
    Tail (run f (a::p)) B (a-p.sum) ∧
    (∀ T, Fits (run (flat (2*B)) p) T → Fits (run f (a::p)) (max T (B+R))) := by
  have base := tail.1 a (by omega)
  have left := tail.1 (a-1) (by omega)
  have legal : Legal f a :=
    ⟨by omega, tail.2 a (by omega), by omega, by omega⟩
  have near : Same (jump f a) (flat (2*B)) (p.sum + (p.sum + 1)) := by
    intro i hi
    have ha := tail.1 (a+i) (by omega)
    have hb' := tail.1 (a-1-i) (by omega)
    have hc := tail.2 (a+i) (by omega)
    have hd := tail.2 (a-i) (by omega)
    have hlt : i < a := by omega
    simp only [jump, flat, ha, hb', if_pos hlt, hc, hd, and_false, or_false]
    simp [Nat.two_mul]
  obtain ⟨same, good, cost⟩ := same_run (by omega) near
  refine ⟨?_, ?_, ⟨?_, ?_⟩, ?_⟩
  · simp only [strict, legal, true_and, good]
  · rw [loads, cost, base]
  · intro i hi
    have hr := far_run (f := jump f a) (p := p) (i := i) (by omega)
    have lie : ¬ p.sum+i < a := by omega
    rw [run,hr.1]
    simp only [jump, if_neg lie, Nat.add_zero, tail.1 (a+(p.sum+i)) (by omega)]
  · intro i hi
    have hr := far_run (f := jump f a) (p := p) (i := i) (by omega)
    have lie : ¬ p.sum+i ≤ a := by omega
    have hn : p.sum+i ≠ 0 := by omega
    rw [run,hr.2 (by omega)]
    simp only [jump, hn, lie, false_and, or_false, false_or]
    exact tail.2 _ (by omega)
  · intro T H i
    rw [run]
    by_cases low : i < p.sum+1
    · rw [(same i low).1]
      exact Nat.le_trans (H i) (Nat.le_max_left ..)
    · have hr := far_run (f := jump f a) (p := p) (i := i) (by omega)
      rw [hr.1]
      have cap := bound (a-1-(p.sum+i))
      simp only [jump, tail.1 (a+(p.sum+i)) (by omega)]
      split <;> omega

/-- The jumps are relative to the current top. For the right branch b is
    its absolute start minus the sum of a and the left span, measured in the
    node's input ray coordinates. See fork_absolute for the exact formula. -/
inductive Block : Nat → List Nat → Prop
  | leaf {a : Nat} (pos : 0 < a) : Block 0 [a]
  | fork {d a b : Nat} {p q : List Nat}
      (l : Block d p) (r : Block d q)
      (room : 2*p.sum < a) (sep : 2*q.sum+a < b) :
      Block (d+1) ((a::p) ++ (b::q))

theorem span_append (p q : List Nat) : (p ++ q).sum = p.sum + q.sum := by
  induction p with
  | nil => simp
  | cons a xs ih => simp only [List.cons_append, List.sum_cons, ih, Nat.add_assoc]

theorem fork_absolute {d g₁ g₂ : Nat} {p q : List Nat}
    (l : Block d p) (r : Block d q)
    (h₁ : 0 < g₁) (lm : 8*p.sum ≤ g₁)
    (h₂ : 4*g₁ ≤ g₂) (rm : 8*q.sum ≤ g₂) :
    Block (d+1) ((g₁::p) ++ ((g₂-(g₁+p.sum))::q)) ∧
      ((g₁::p) ++ ((g₂-(g₁+p.sum))::q)).sum = g₂+q.sum := by
  refine ⟨.fork l r (by omega) (by omega), ?_⟩
  rw [span_append, List.sum_cons,List.sum_cons]
  omega

def skeleton : Nat → Nat → List Nat
  | 0, B => [B]
  | d+1, B => (B :: skeleton d (2*B)) ++ (B :: skeleton d (2*B))

def peak : Nat → Nat
  | 0 => 2
  | d+1 => 2*peak d + 1

theorem peak_exact (d : Nat) : peak d + 1 = 3*2^d := by
  induction d with
  | zero => rfl
  | succ d ih =>
    rw [peak, Nat.pow_succ]
    omega

theorem peak_min (d : Nat) : 2 ≤ peak d := by
  induction d with
  | zero => exact Nat.le_refl _
  | succ d ih => rw [peak]; omega

theorem block_correct {d B : Nat} {p : List Nat} (tree : Block d p)
    (hb : 0 < B) :
    strict (flat B) p ∧ loads (flat B) p = skeleton d B ∧
    Fits (run (flat B) p) (peak d * B) ∧ p.length + 2 = 3*2^d := by
  induction tree generalizing B with
  | @leaf a pos =>
    have h : ¬ (flat B).tip a := Nat.ne_of_gt pos
    refine ⟨⟨⟨pos,h,hb,rfl⟩,trivial⟩,rfl,?_,rfl⟩
    intro i
    simp only [run, jump, flat, peak]
    split <;> omega
  | @fork d a b p q l r room sep ih₁ ih₂ =>
    obtain ⟨s₁,w₁,f₁,l₁⟩ := ih₁ (B := 2*B) (by omega)
    obtain ⟨s₂,w₂,f₂,l₂⟩ := ih₂ (B := 2*B) (by omega)
    have tail : Tail (flat B) B 0 := ⟨fun _ _ => rfl, fun _ h => Nat.ne_of_gt h⟩
    have cap : Fits (flat B) B := fun _ => Nat.le_refl _
    obtain ⟨ok₁, cost₁, tail₁, cap₁⟩ := open_branch (p:=p) (a:=a) hb tail cap (by omega)
    obtain ⟨ok₂, cost₂, _, cap₂⟩ := open_branch (p:=q) (a:=b) hb tail₁ (cap₁ _ f₁) (by omega)
    rw [strict_append, loads_append, run_append]
    refine ⟨⟨ok₁.mpr s₁, ok₂.mpr s₂⟩, ?_, ?_, ?_⟩
    · rw [cost₁, cost₂, w₁, w₂, skeleton]
    · have cmp : B+B ≤ peak d * (2*B) :=
        Nat.le_trans (by omega : B+B ≤ 1*(2*B))
          (Nat.mul_le_mul_right _ (by have := peak_min d; omega))
      intro i
      have hi := cap₂ _ f₂ i
      rw [peak, Nat.add_mul, Nat.one_mul, Nat.mul_assoc, Nat.mul_left_comm]
      omega
    · rw [List.length_append, List.length_cons, List.length_cons, Nat.pow_succ]
      omega

theorem terminal_count {B : Nat} (hb : 0 < B) (d : Nat) :
    (skeleton d B).count (2^d*B) = 2^d := by
  induction d generalizing B with
  | zero => simp [skeleton]
  | succ d ih =>
    have inc : 1 < 2^(d+1) := by
      rw [Nat.pow_succ]
      have := Nat.two_pow_pos d
      omega
    have h : B ≠ 2^(d+1)*B := by
      have := Nat.mul_lt_mul_of_pos_right inc hb
      omega
    rw [skeleton, List.count_append, List.count_cons_of_ne h, Nat.pow_succ,
      Nat.mul_assoc, ih (B := 2*B) (by omega)]
    omega

theorem block_exists (d : Nat) : ∃ p, Block d p := by
  induction d with
  | zero => exact ⟨[1], .leaf (by decide)⟩
  | succ d ih =>
    obtain ⟨p, t⟩ := ih
    let a := 8*p.sum + 1
    exact ⟨_, (fork_absolute (g₁:=a) (g₂:=64*a) t t
      (by unfold a; omega) (by unfold a; omega) (by omega) (by unfold a; omega)).1⟩

/-- A flat slab suffices. Every distant stack outside the slab is preserved
up to translation, regardless of its tips or its height. -/
theorem slab {f : Profile} {p : List Nat} {B T R : Nat}
    (fresh : Same f (flat B) (2*p.sum+1)) (bound : Fits f R)
    (tested : Fits (run (flat B) p) T) :
    (strict f p ↔ strict (flat B) p) ∧ loads f p = loads (flat B) p ∧
      Fits (run f p) (max T R) := by
  have H : Same f (flat B) (p.sum+(p.sum+1)) := by
    rw [show p.sum+(p.sum+1)=2*p.sum+1 by omega]; exact fresh
  obtain ⟨near, ok, cost⟩ := same_run (by omega) H
  refine ⟨ok, cost, ?_⟩
  intro i
  by_cases low : i < p.sum+1
  · rw [(near i low).1]
    exact Nat.le_trans (tested i) (Nat.le_max_left ..)
  · rw [(far_run (p:=p) (i:=i) (by omega)).1]
    exact Nat.le_trans (bound _) (Nat.le_max_right ..)

theorem height_mono {f g : Profile} {p : List Nat}
    (le : ∀ i, f.h i ≤ g.h i) : ∀ i, (run f p).h i ≤ (run g p).h i := by
  induction p generalizing f g with
  | nil => exact le
  | cons a xs ih =>
    apply ih (f:=jump f a) (g:=jump g a)
    intro i
    simp only [jump]
    split
    · exact Nat.add_le_add (le _) (le _)
    · exact Nat.add_le_add (le _) (Nat.le_refl _)

/-- On a globally bounded input, only the width containing the hinges
needs to agree exactly with the flat model. -/
theorem bounded_slab {f : Profile} {p : List Nat} {B T : Nat}
    (fresh : Same f (flat B) (p.sum+1)) (bound : Fits f B)
    (tested : Fits (run (flat B) p) T) :
    (strict f p ↔ strict (flat B) p) ∧ loads f p = loads (flat B) p ∧
      Fits (run f p) T := by
  obtain ⟨_, ok, cost⟩ := same_run (by decide) fresh
  refine ⟨ok, cost, fun i => Nat.le_trans ?_ (tested i)⟩
  exact height_mono (g:=flat B) bound i

/-- Successive child programs run on doubled local slabs. L bounds the
preexisting nonflat region. k counts gates. p records the actual increments,
and w is the predicted list of crossing counts. -/
inductive Bursts (B T : Nat) : Nat → Nat → List Nat → List Nat → Prop
  | done {L : Nat} : Bursts B T L 0 [] []
  | next {L a k : Nat} {p q w : List Nat} (space : 2*p.sum+L < a)
      (ok : strict (flat (2*B)) p) (cap : Fits (run (flat (2*B)) p) T)
      (rest : Bursts B T (a-p.sum) k q w) :
      Bursts B T L (k+1) ((a::p) ++ q) ((B::loads (flat (2*B)) p) ++ w)

theorem bursts_correct {f : Profile} {B T L R k : Nat} {p w : List Nat}
    (bs : Bursts B T L k p w) (hb : 0 < B) (tail : Tail f B L)
    (bound : Fits f R) :
    strict f p ∧ loads f p = w ∧
      Fits (run f p) (max (T+(k-1)*B) (R+k*B)) := by
  induction bs generalizing f R with
  | done =>
    refine ⟨trivial,rfl,?_⟩
    intro i
    simp only [run, Nat.zero_mul, Nat.add_zero]
    exact Nat.le_trans (bound _) (Nat.le_max_right ..)
  | @next L a k p q w space ok cap rest ih =>
    obtain ⟨here, cost, back, limit⟩ := open_branch hb tail bound space
    obtain ⟨there, later, fin⟩ := ih back (limit _ cap)
    rw [strict_append, loads_append, run_append, cost, later]
    refine ⟨⟨here.mpr ok,there⟩,rfl,?_⟩
    intro i
    have h := fin i
    have hmul := Nat.mul_le_mul_right B (show k-1 ≤ k by omega)
    rw [Nat.add_sub_cancel, Nat.succ_mul]
    omega

/-- Increasing increments on a flat input. Each hinge sees just B layers.
The local capacity charge is one more B per turn. -/
theorem increasing {p : List Nat} {B : Nat} (hb : 0 < B)
    (inc : List.Pairwise (· < ·) (0::p)) :
    strict (flat B) p ∧ loads (flat B) p = List.replicate p.length B ∧
      Fits (run (flat B) p) ((1+p.length)*B) := by
  have build : ∀ (q : List Nat) (L : Nat), List.Pairwise (· < ·) (L::q) →
      Bursts B (2*B) L q.length q (List.replicate q.length B) := by
    intro q
    induction q with
    | nil => exact fun _ _ => .done
    | cons a rest ih =>
      intro L h
      rw [List.pairwise_cons] at h
      have ha : L < a := h.1 a (by simp)
      have bound : Fits (run (flat (2*B)) []) (2*B) := fun _ => Nat.le_refl _
      rw [List.length_cons, List.replicate_succ]
      exact Bursts.next (p:=[]) (a:=a) (by simp; exact ha) trivial bound (ih a h.2)
  have tail : Tail (flat B) B 0 := ⟨fun _ _ => rfl, fun _ h => Nat.ne_of_gt h⟩
  have base : Fits (flat B) B := fun _ => Nat.le_refl _
  by_cases empty : p = []
  · subst p
    simp [strict, loads, run, base]
  obtain ⟨h,w,f⟩ := bursts_correct (build p 0 inc) hb tail base
  refine ⟨h,w,?_⟩
  have hp : 0 < p.length := by cases p <;> simp_all
  have hmul : (p.length-1)*B + B = p.length*B := by
    rw [← Nat.succ_mul, show (p.length-1).succ = p.length by omega]
  intro i
  have hi := f i
  rw [Nat.add_mul, Nat.one_mul]
  omega

/-- At a legal hinge the two adjacent columns agree. Both land over the
first interval of the output. This holds for arbitrary incoming profiles. -/
theorem hinge_lower {f : Profile} {a : Nat} (ok : Legal f a) :
    (jump f a).h 0 = 2 * f.h a := by
  simp only [jump, Nat.add_zero, if_pos ok.1, Nat.sub_zero, ok.2.2.2, Nat.two_mul]

theorem load_lower {f : Profile} {p : List Nat} {R : Nat}
    (ok : strict f p) (bound : Fits (run f p) R) :
    2 * (loads f p).sum ≤ R * p.length := by
  induction p generalizing f with
  | nil => simp [loads]
  | cons a xs ih =>
    have ha := fits_before (f:=jump f a) (p:=xs) bound 0
    rw [hinge_lower ok.1] at ha
    have ht := ih ok.2 bound
    rw [loads, List.sum_cons, List.length_cons, Nat.mul_succ]
    omega

/-- A list entry indexes a nonempty phase by the jumps *after* its first
full-line fold. That initial turn has load one and creates a flat two-layer
ray in this model, even if no further folds are taken. -/
def turns : List (List Nat) → Nat
  | [] => 0
  | p :: ps => 1 + p.length + turns ps

def writes : List (List Nat) → Nat
  | [] => 0
  | p :: ps => 1 + (loads (flat 2) p).sum + writes ps

theorem reset_lower {n R : Nat} {ps : List (List Nat)}
    (covered : n ≤ writes ps)
    (safe : ∀ p ∈ ps, strict (flat 2) p ∧ Fits (run (flat 2) p) R) :
    2 * n ≤ R * turns ps := by
  refine Nat.le_trans (Nat.mul_le_mul_left 2 covered) ?_
  clear covered
  induction ps with
  | nil => simp [writes, turns]
  | cons p ps ih =>
    obtain ⟨ok, cap⟩ := safe p (by simp)
    have first : 2 ≤ R := fits_before cap 0
    have hp := load_lower ok cap
    have rest := ih (fun q h => safe q (List.mem_cons_of_mem p h))
    rw [writes, turns, Nat.mul_add R, Nat.mul_add R, Nat.mul_one]
    omega

/-- Merely requiring positive jumps would allow folding at the old tip. -/
theorem old_tip : ¬ strict (flat 2) [1,1] := by
  intro h
  exact h.2.1.2.1 (Or.inr (Or.inr ⟨Nat.le_refl _,rfl⟩))


/-- True marks the selected arm of a branch or terminal. Ordinary openings
shift by multiples of q, so they do not appear in this signed sum. -/
def offset : List Bool → Int
  | [] => 0
  | b::bs => (if b then 1 else -1) + offset bs

theorem offset_bounds (bs : List Bool) :
    -(bs.length : Int) ≤ offset bs ∧ offset bs ≤ bs.length ∧
    (offset bs = bs.length ↔ ∀ b ∈ bs, b = true) := by
  induction bs with
  | nil => simp [offset]
  | cons b bs ih =>
    cases b
    · simp [offset] <;> omega
    · have t := ih.2.2
      simp at t
      simp [offset, ← t] <;> omega

/-- A selected address must have taken all r branch decisions and the
terminal decision, each on its selected arm. The representation hypothesis
encodes the material-coordinate argument for a prefix of that path. -/
theorem chosen_residue {q x₀ x k : Int} {r : Nat} {bs : List Bool}
    (large : 2*((r : Int)+1) < q) (count : bs.length ≤ r+1)
    (repr : x = x₀ - ((r : Int)+1) + offset bs + q*k) :
    x % q = x₀ % q ↔ bs.length = r+1 ∧ ∀ b ∈ bs, b = true := by
  obtain ⟨lo, hi, eq⟩ := offset_bounds bs
  rw [repr, Int.add_mul_emod_self_left, eq_comm, Int.emod_eq_emod_iff_emod_sub_eq_zero,
    Int.emod_eq_of_lt (by omega) (by omega), ← eq]
  omega

/-- At q = 2(r+1), all mirrors can hit the chosen residue. -/
example : ((0 : Int) - (2+1) + offset [false,false,false]) % 6 = 0 := by decide

#print axioms chosen_residue
#print axioms block_correct
#print axioms block_exists
#print axioms terminal_count
#print axioms bursts_correct
#print axioms bounded_slab
#print axioms increasing
#print axioms slab
#print axioms fits_prefix
#print axioms reset_lower

end Crease.Stack
