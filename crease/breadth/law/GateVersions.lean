import GateCodes

/-! Record each preparation gate in its target wire's sequence. Only
the two control versions need naming. The target's previous version is
implicit. We prove uniqueness of the resulting values from the original
execution order, which need not be recorded. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
open scoped Classical
variable {W : Type} [DecidableEq W]

abbrev Ref (W : Type) := Option (W × ℕ)
abbrev Pair (W : Type) := Ref W × Ref W
abbrev Hist (W : Type) := W → ℕ → Bool

def lookup (f : Hist W) : Ref W → Bool
  | none => true
  | some (w,i) => f w i

def read (f : Hist W) (r : Pair W) := lookup f r.1 && lookup f r.2

def active (n : W → ℕ) : Ref W → Prop
  | none => True
  | some (w,i) => i ≤ n w

def known (n : W → ℕ) (r : Pair W) := active n r.1 ∧ active n r.2

def pair (n : W → ℕ) : Ctrl W → Pair W
  | .top => (none,none)
  | .test i => (some (i,n i),none)
  | .pair i j _ => (some (i,n i),some (j,n j))

omit [DecidableEq W] in
theorem today (f : Hist W) (n : W → ℕ) (c : Ctrl W) :
    read f (pair n c) = c.eval (fun w => f w (n w)) := by
  cases c <;> simp [read,pair,lookup,Ctrl.eval]

omit [DecidableEq W] in
theorem avail (n : W → ℕ) (c : Ctrl W) : known n (pair n c) := by
  cases c <;> simp [known,pair,active]

omit [DecidableEq W] in
theorem agree {n : W → ℕ} {f g : Hist W} (h : ∀ w i, i ≤ n w → f w i = g w i)
    (r : Pair W) (ok : known n r) : read f r = read g r := by
  have one (v : Ref W) (a : active n v) : lookup f v = lookup g v := by
    cases v with
    | none => rfl
    | some x => exact h _ _ a
  exact congrArg₂ Bool.and (one _ ok.1) (one _ ok.2)

structure Book (W : Type) where
  n : W → ℕ
  op : W → ℕ → Pair W

namespace Book

def add (b : Book W) (a : Pulse W) : Book W where
  n w := b.n w + if w = a.wire then 1 else 0
  op w i := if w = a.wire ∧ i = b.n w then pair b.n a.ctrl else b.op w i

theorem inc (b : Book W) (a : Pulse W) (w : W) : b.n w ≤ (b.add a).n w :=
  Nat.le_add_right _ _

theorem old (b : Book W) (a : Pulse W) {w : W} {i : ℕ} (hi : i < b.n w) :
    (b.add a).op w i = b.op w i := by simp [add,hi.ne]

theorem latest (b : Book W) (a : Pulse W) {w : W} {i : ℕ}
    (hi : i < (b.add a).n w) (no : ¬ i < b.n w) : w = a.wire ∧ i = b.n w := by
  simp only [add] at hi
  split at hi
  · exact ⟨by assumption,by omega⟩
  · omega

def Safe (b : Book W) := ∀ w i, i < b.n w → known b.n (b.op w i)

theorem safe_step (b : Book W) (a : Pulse W) (ok : b.Safe) : (b.add a).Safe := by
  have lift (u : Ref W) (h : active b.n u) : active (b.add a).n u := by
    cases u with
    | none => trivial
    | some v => exact Nat.le_trans h (inc _ _ _)
  intro w i hi
  have h : known b.n ((b.add a).op w i) := by
    by_cases small : i < b.n w
    · rw [old b a small]; exact ok w i small
    · obtain ⟨eq,rfl⟩ := latest b a hi small
      simp only [add,eq,true_and,↓reduceIte]
      exact avail _ _
  exact ⟨lift _ h.1,lift _ h.2⟩

def Holds (b : Book W) (x : W → Bool) (f : Hist W) :=
  (∀ w, f w 0 = x w) ∧ ∀ w i, i < b.n w →
    f w (i+1) = (f w i ^^ read f (b.op w i))

theorem restrict (b : Book W) (a : Pulse W) {x} {f} (h : (b.add a).Holds x f) :
    b.Holds x f := by
  refine ⟨h.1,fun w i hi => ?_⟩
  simpa only [old b a hi] using h.2 w i (hi.trans_le (inc b a w))

theorem extend (b : Book W) (a : Pulse W) {x} {f} (ok : b.Safe) (h : b.Holds x f) :
    ∃ g, (b.add a).Holds x g := by
  let g : Hist W := fun w i =>
    if i ≤ b.n w then f w i else f w (b.n w) ^^ read f (pair b.n a.ctrl)
  have first (w i) (hi : i ≤ b.n w) : g w i = f w i := if_pos hi
  refine ⟨g,fun w => (first w 0 (Nat.zero_le _)).trans (h.1 w), fun w i hi => ?_⟩
  by_cases small : i < b.n w
  · rw [old b a small,first w (i+1) small,first w i small.le,agree first _ (ok w i small)]
    exact h.2 w i small
  · obtain ⟨eq,rfl⟩ := latest b a hi small
    have op : (b.add a).op w (b.n w) = pair b.n a.ctrl := by simp [add,eq]
    rw [op,agree first _ (avail _ _),first w _ le_rfl]
    simp [g]

theorem last (b : Book W) (a : Pulse W) {x} {f} (h : (b.add a).Holds x f) :
    (fun w => f w ((b.add a).n w)) = step a (fun w => f w (b.n w)) := by
  funext w
  by_cases same : w = a.wire
  · subst w
    have e := h.2 a.wire (b.n a.wire) (by simp [add])
    simpa [step,add,today] using e
  · simp [step,add,same]

end Book

def book (p : List (Pulse W)) : Book W :=
  p.foldl Book.add ⟨fun _ => 0,fun _ _ => (none,none)⟩

theorem snoc (p : List (Pulse W)) (a : Pulse W) :
    book (p ++ [a]) = (book p).add a := by simp [book]

theorem safe (p : List (Pulse W)) : (book p).Safe := by
  induction p using List.reverseRecOn with
  | nil => simp [Book.Safe,book]
  | append_singleton p a ih => rw [snoc]; exact Book.safe_step _ _ ih

theorem witness (p : List (Pulse W)) (x : W → Bool) :
    ∃ f, (book p).Holds x f := by
  induction p using List.reverseRecOn with
  | nil => exact ⟨fun w _ => x w,fun _ => rfl,fun _ _ h => False.elim (Nat.not_lt_zero _ h)⟩
  | append_singleton p a ih =>
    rw [snoc]
    obtain ⟨f,h⟩ := ih
    exact Book.extend _ _ (safe p) h

theorem unique (p : List (Pulse W)) (x : W → Bool) (f : Hist W) (h : (book p).Holds x f) :
    (fun w => f w ((book p).n w)) = run p x := by
  induction p using List.reverseRecOn with
  | nil => exact funext h.1
  | append_singleton p a ih =>
    rw [snoc] at h ⊢
    rw [Book.last _ _ h,ih (Book.restrict _ _ h),run_append]
    rfl

theorem total [Fintype W] (p : List (Pulse W)) : ∑ w, (book p).n w = p.length := by
  induction p using List.reverseRecOn with
  | nil => simp [book]
  | append_singleton p a ih => simp [snoc,Book.add,sum_add_distrib,ih]

#print axioms unique
#print axioms witness
end
end Crease.Law.Gate.Version
