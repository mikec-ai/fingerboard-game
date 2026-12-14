import Script
import PriceReset

/-!
Unit rolls on an infinite strip. The bounds here apply to an actual reset
phase with arbitrary incoming positions and signs, even when earlier tips
land on the next hinge. Depths are one-based, measured down from H.
-/

namespace Crease.Entropy.Roll
open Crease.Reset Crease.Credits Crease.Credits.Lower

variable {ts : List Turn} {t : Turn} {H x c : Int} {C : AllPacket.Sites}
  {n k i : Nat} {b : Nat → Bool}

theorem productive_snoc (live : Productive ts) (hit : ∃ x, crosses (phase ts) t x) :
    Productive (ts ++ [t]) := by
  intro pre a rest eq
  rcases List.append_eq_append_iff.mp eq with ⟨l,he,h⟩ | ⟨l,he,h⟩
  · cases l with
    | nil =>
      rw [List.append_nil] at he
      rw [List.nil_append] at h
      rw [he, ← (List.cons.inj h).1]
      exact hit
    | cons u l =>
      have len := congrArg List.length h
      simp at len
  · cases l with
    | nil =>
      rw [List.append_nil] at he
      rw [List.nil_append] at h
      rw [← he, (List.cons.inj h).1]
      exact hit
    | cons u l =>
      rw [List.cons_append] at h
      rw [(List.cons.inj h).1]
      exact live pre u l he

theorem phase_snoc (ts : List Turn) (t : Turn) :
    phase (ts ++ [t]) = turn (phase ts) t := by simp [phase,List.foldl_append]

theorem top_after (ts : List Turn) (H : Int) (s : Bool) (x : Int) :
    (phase (ts ++ [⟨H,false,s⟩])).pos x ≤ H := by
  rw [phase_snoc]
  simp [turn,bend]
  split <;> omega

/-- The right arm runs backwards, so its desired sign is inverted at the hinge. -/
def step (H : Int) (b : Nat → Bool) (j : Nat) : Turn := ⟨H-j,false,!(b j)⟩

def turns (H : Int) (b : Nat → Bool) : Nat → List Turn
  | 0 => []
  | j+1 => turns H b j ++ [step H b (j+1)]

@[simp] theorem length_turns (H : Int) (b : Nat → Bool) (k : Nat) :
    (turns H b k).length = k := by
  induction k with
  | zero => rfl
  | succ k ih => simp [turns,ih]

private theorem cap_tip (cap : ∀ y, (phase ts).pos y ≤ H)
    (eq : (phase ts).pos x = H) :
    (phase ts).pos (x-1) = (phase ts).pos (x+1) := by
  have l := unit_edges ts (x-1)
  rw [show x-1+1=x by omega] at l
  have r := unit_edges ts x
  have := cap (x-1)
  have := cap (x+1)
  omega

/-- Inclusive frontier. No motion below it, and every original site on
    the processed side has become a permanent tip. -/
private structure Inv (ts : List Turn) (H : Int) (b : Nat → Bool) (k : Nat) : Prop where
  same : ∀ x, (phase ts).pos x ≤ H-k →
    (phase (ts ++ turns H b k)).pos x = (phase ts).pos x
  tip : ∀ x, H-k ≤ (phase ts).pos x →
    (phase (ts ++ turns H b k)).pos (x-1) = (phase (ts ++ turns H b k)).pos (x+1)

private theorem inv (top : ∀ x, (phase ts).pos x ≤ H) (b : Nat → Bool) (k : Nat) :
    Inv ts H b k := by
  induction k with
  | zero =>
    constructor
    · intro x _
      simp [turns]
    · intro x h
      simp only [turns,List.append_nil]
      have := top x
      exact cap_tip top (by omega)
  | succ k ih =>
    have same (x : Int) (hx : (phase ts).pos x ≤ H-↑(k+1:Nat)) :
        (phase (ts ++ turns H b (k+1))).pos x = (phase ts).pos x := by
      rw [turns, ← List.append_assoc, phase_snoc]
      change bend _ ((phase (ts ++ turns H b k)).pos x) = _
      rw [ih.same x (by omega)]
      simp only [step,bend,Bool.false_eq_true,↓reduceIte]
      split <;> omega
    refine ⟨same, ?_⟩
    intro x hx
    by_cases old : H-k ≤ (phase ts).pos x
    · rw [turns, ← List.append_assoc, phase_snoc]
      exact congrArg (bend _) (ih.tip x old)
    · have eq := same x (by omega)
      apply cap_tip (H:=H-↑(k+1:Nat)) _ (by omega)
      rw [turns, ← List.append_assoc]
      exact top_after _ _ _

/-- The only new bends are the original straight crossings at this depth.
    Old contacts survive but have equal adjacent positions. -/
theorem crossing (top : ∀ x, (phase ts).pos x ≤ H) :
    crosses (phase (ts ++ turns H b k)) (step H b (k+1)) x ↔
    (phase ts).pos x = H-↑(k+1:Nat) ∧ (phase ts).pos (x-1) ≠ (phase ts).pos (x+1) := by
  have inv₀ := inv top b k
  by_cases old : H-k ≤ (phase ts).pos x
  · simp [crosses,inv₀.tip x old]; omega
  · have l := unit_edges ts (x-1)
    rw [show x-1+1=x by omega] at l
    have r := unit_edges ts x
    simp only [crosses, decide_eq_true_eq, step, inv₀.same x (by omega),
      inv₀.same (x-1) (by omega), inv₀.same (x+1) (by omega)]

private theorem split_step (lo : 0 < i) (hi : i ≤ k) :
    ∃ rest, turns H b k = turns H b (i-1) ++ step H b i :: rest := by
  induction k with
  | zero => omega
  | succ j ih =>
    rw [turns]
    rcases Nat.eq_or_lt_of_le hi with e|l
    · subst i
      exact ⟨[],rfl⟩
    · obtain ⟨rs,e⟩ := ih (by omega)
      exact ⟨rs ++ [step H b (j+1)],by rw [e,List.append_assoc,List.cons_append]⟩

private theorem at_step (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (hi : i+1 ≤ k) (b : Nat → Bool) :
    crosses (phase (ts ++ turns H b i)) (step H b (i+1)) x ↔
    C (x+↑(i+1:Nat)) ∨ C (x-↑(i+1:Nat)) := by
  rw [crossing top]
  have slice := band x ↑(i+1:Nat) (by omega) (by omega)
  refine ⟨fun e => slice.1.mp e.1,fun h => ⟨slice.1.mpr h,?_⟩⟩
  rw [show x-1=x+(-1) by omega]
  rcases h with l|r
  · have a := slice.2.1 l
    rw [a (-1) (by decide) (by decide), a 1 (by decide) (by decide)]
    omega
  · have a := slice.2.2 r
    rw [a (-1) (by decide) (by decide), a 1 (by decide) (by decide)]
    omega

theorem productive (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (ne : ∃ c, C c) (live : Productive ts) (b : Nat → Bool) :
    Productive (ts ++ turns H b k) := by
  induction k with
  | zero => simpa [turns]
  | succ k ih =>
    rw [turns, ← List.append_assoc]
    apply productive_snoc (ih (fun x t hp hu => band x t hp (by omega)))
    obtain ⟨c,hc⟩ := ne
    refine ⟨c-↑(k+1:Nat), (at_step top band (Nat.le_refl _) b).mpr (.inl ?_)⟩
    rwa [show c-↑(k+1:Nat)+↑(k+1:Nat) = c by omega]

def Hit (C : AllPacket.Sites) (k : Nat) (x : Int) : Prop :=
  ∃ t : Int, 0 < t ∧ t ≤ k ∧ (C (x+t) ∨ C (x-t))

theorem keep (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (miss : ¬ Hit C k x) (b : Nat → Bool) :
    (phase (ts ++ turns H b k)).ink x = (phase ts).ink x := by
  induction k with
  | zero => simp [turns]
  | succ k ih =>
    have no : ¬ crosses (phase (ts ++ turns H b k)) (step H b (k+1)) x := by
      rw [at_step top band (Nat.le_refl _) b]
      exact fun h => miss ⟨↑(k+1:Nat), by omega, by omega, h⟩
    rw [turns, ← List.append_assoc, phase_snoc]
    simp only [turn,no,↓reduceIte]
    refine ih (fun x t hp hu => band x t hp (by omega)) ?_
    rintro ⟨t,hp,hu,hit⟩
    exact miss ⟨t,hp,by omega,hit⟩

theorem allowed (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (guard : ∀ c, C c → 1 ≤ c-k ∧ c+k ≤ n) (ok : Allowed n ts) (b : Nat → Bool) :
    Allowed n (ts ++ turns H b k) := by
  intro x hx
  by_cases hit : Hit C k x
  · obtain ⟨t,hp,hu,h|h⟩ := hit <;> have := guard _ h <;> omega
  · rw [keep top band hit b] at hx
    exact ok x hx

private theorem signed {s : Int} (top : ∀ x, (phase ts).pos x ≤ H)
    (lo : 0 < i) (hi : i ≤ k) (pm : s = 1 ∨ s = -1)
    (arm : AllPacket.cross (phase ts).pos x (H-i) s) (b : Nat → Bool) :
    (phase (ts ++ turns H b k)).ink x =
      some (decide (0 < s) == !(b i)) := by
  cases i with
  | zero => omega
  | succ i =>
    obtain ⟨rest,eq⟩ := split_step (H:=H) (b:=b) lo hi
    rw [eq, ← List.append_assoc]
    have l := arm (-1) (by decide) (by decide)
    have r := arm 1 (by decide) (by decide)
    have z := arm 0 (by decide) (by decide)
    simp only [Int.mul_neg, Int.mul_one, Int.mul_zero, Int.add_zero,
      show x+(-1)=x-1 by omega] at l r z
    have crossed : crosses (phase (ts ++ turns H b i)) (step H b (i+1)) x := by
      rw [crossing top]
      exact ⟨z,by omega⟩
    rw [show i+1-1=i by omega, stable_write crossed]
    have q := inv top b i
    rw [q.same (x-1) (by omega), q.same (x+1) (by omega)]
    simp only [step, show ((phase ts).pos (x-1) < (phase ts).pos (x+1)) = (0<s) from
      propext (by omega)]

theorem right (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (hc : C c) (lo : 0 < i) (hi : i ≤ k) (b : Nat → Bool) :
    (phase (ts ++ turns H b k)).ink (c+i) = some (b i) := by
  have arm := (band (c+i) i (by omega) (by omega)).2.2 (by rwa [Int.add_sub_cancel])
  rw [signed top lo hi (.inr rfl) arm]
  cases b i <;> rfl

theorem left (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (hc : C c) (lo : 0 < i) (hi : i ≤ k) (b : Nat → Bool) :
    (phase (ts ++ turns H b k)).ink (c-i) = some (!(b i)) := by
  have arm := (band (c-i) i (by omega) (by omega)).2.1 (by rwa [Int.sub_add_cancel])
  rw [signed top lo hi (.inl rfl) arm]
  cases b i <;> rfl

/-- The original peak becomes a contact (without a write) at the second hinge.
    This obstruction holds for every sign assignment, independently of ink. -/
theorem not_strict (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (ne : ∃ c, C c) (long : 2 ≤ k) (b : Nat → Bool) :
    ¬ ContactFree (ts ++ turns H b k) := by
  obtain ⟨c,hc⟩ := ne
  have arm := (band (c-1) 1 (by decide) (by omega)).2.1 (by rwa [Int.sub_add_cancel])
  have eq : (phase ts).pos c = H := by
    have q := arm 1 (by decide) (by decide)
    rw [Int.sub_add_cancel] at q
    omega
  have tip := cap_tip top eq
  obtain ⟨rest,cut⟩ := split_step (H:=H) (b:=b) (by decide : 0 < 2) long
  intro strict
  have p := strict (ts ++ turns H b 1) (step H b 2) rest (by rw [cut,List.append_assoc])
  apply p.2 c
  · rw [show turns H b 1 = [step H b 1] from rfl, phase_snoc]
    simp [step,turn,bend,eq]
    split <;> omega
  · rw [show turns H b 1 = [step H b 1] from rfl, phase_snoc]
    exact congrArg (bend _) tip

/-- Relate the realized phase to the sign arrays on the two arms, including
    an exact preservation guarantee for everything else. -/
structure Block (ts : List Turn) (C : AllPacket.Sites) (n k : Nat) (b : Nat → Bool)
    (ps : List Turn) : Prop where
  length : ps.length = ts.length + k
  safe : Allowed n ps
  live : Productive ps
  plus : ∀ c, C c → ∀ i : Nat, 0 < i → i ≤ k →
    (phase ps).ink (c+i) = some (b i)
  minus : ∀ c, C c → ∀ i : Nat, 0 < i → i ≤ k →
    (phase ps).ink (c-i) = some (!(b i))
  unchanged : ∀ x, ¬ Hit C k x → (phase ps).ink x = (phase ts).ink x
  contact : 2 ≤ k → ¬ ContactFree ps

theorem block (top : ∀ x, (phase ts).pos x ≤ H)
    (band : AllPacket.profile (phase ts).pos C H k)
    (ne : ∃ c, C c) (guard : ∀ c, C c → 1 ≤ c-k ∧ c+k ≤ n)
    (ok : Allowed n ts) (live : Productive ts) (b : Nat → Bool) :
    Block ts C n k b (ts ++ turns H b k) :=
  ⟨by simp, allowed top band guard ok b, productive top band ne live b,
   fun _ hc _ lo hi => right top band hc lo hi b,
   fun _ hc _ lo hi => left top band hc lo hi b,
   fun _ miss => keep top band miss b, fun long => not_strict top band ne long b⟩

/-- A nonempty family of setups satisfying every input hypothesis.
    One central fold puts a k-bit message and its reflected complement
    within exactly 2k+1 positions. The peak's own sign survives. -/
theorem lone_peak (s : Bool) (b : Nat → Bool) (k : Nat) :
    let H : Int := k+1
    let ts : List Turn := [⟨H,false,s⟩]
    let ps := ts ++ turns H b k
    Block ts (fun x => x = H) (2*k+1) k b ps ∧ (phase ps).ink H = some s := by
  intro H ts ps
  have eq : (phase ts).pos = AllPacket.turn id H := by
    funext x
    simp [ts,phase,turn,bend,flat,AllPacket.turn]
    split <;> omega
  have top : ∀ x, (phase ts).pos x ≤ H := by
    rw [eq]
    exact AllPacket.cap _ _
  have band : AllPacket.profile (phase ts).pos (fun x => x=H) H k := by
    rw [eq]
    exact AllPacket.first _ _
  have safe : Allowed (2*k+1) ts := by
    intro x hx
    have e : x=H := by
      apply Classical.byContradiction
      intro ne
      simp [ts,phase,turn,crosses,flat,ne] at hx
    unfold H at e
    omega
  have live : Productive ts := by
    apply productive_snoc (ts:=[]) (t:=⟨H,false,s⟩)
    · simp [Productive]
    · exact ⟨H,decide_eq_true ⟨rfl,show H-1 ≠ H+1 by omega⟩⟩
  have proof := block top band ⟨H,rfl⟩ (by intro c e; change c=H at e; unfold H at e;omega)
      safe live b
  refine ⟨proof,?_⟩
  have miss : ¬ Hit (fun x => x=H) k H := by
    rintro ⟨i,lo,hi,eq⟩
    change H+i=H ∨ H-i=H at eq
    omega
  dsimp only [ps]
  rw [proof.unchanged H miss]
  simp [ts,phase,turn,crosses,flat, show H-1 ≠ H+1 by omega, show H-1 < H+1 by omega]

theorem contact_control (s a b : Bool) :
    let ps := [⟨3,false,s⟩] ++ turns 3 (fun i => if i=1 then a else b) 2
    Allowed 5 ps ∧ Productive ps ∧ ¬ ContactFree ps ∧
    (phase ps).ink 4 = some a ∧ (phase ps).ink 5 = some b ∧ (phase ps).ink 3 = some s := by
  obtain ⟨p,center⟩ := lone_peak s (fun i => if i=1 then a else b) 2
  exact ⟨p.safe,p.live,p.contact (by decide),p.plus 3 rfl 1 (by decide) (by decide),
    p.plus 3 rfl 2 (by decide) (by decide),center⟩

/-- The five-column boundary can suffer a real overwrite.
    Use k=2, stride 48, offset 1 and first retained column 5. A direct fold at
    site 49 leaves false there after reset. A sparse packet for column 5 writes
    false on sites 108 and 109, but its reflected arm flips site 49. -/
theorem guard_control :
    let setup : List Turn := [⟨175,false,false⟩,⟨103,false,false⟩,
      ⟨75,false,false⟩,⟨51,false,false⟩]
    let ps := setup ++ turns 51 (fun _ => false) 2
    let old : List Turn := [⟨49,false,false⟩]
    play [old] blank 49 = some false ∧
    play [old,ps] blank 49 = some true ∧
    play [old,ps] blank 108 = some false ∧
    play [old,ps] blank 109 = some false := by
  exact ⟨rfl,rfl,rfl,rfl⟩

#print axioms guard_control
#print axioms crossing
#print axioms block
#print axioms not_strict
#print axioms lone_peak
#print axioms contact_control

end Crease.Entropy.Roll
