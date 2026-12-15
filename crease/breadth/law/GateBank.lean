import GateDetect

/-!
Compile a one-hot bank for high bits and a second one for low bits.
A separate bank of CNOTs converts the low one-hot signal to any finite
library of masks. Even patterns and masks that are never used are paid.
-/
namespace Crease.Law.Gate
noncomputable section
open Finset
variable {W J : Type} {n k : ℕ}

def allWords (n : ℕ) : List (Bits n) := (univ : Finset (Bits n)).toList

@[simp] theorem mem_words (p : Bits n) : p ∈ allWords n := by simp [allWords]

@[simp] theorem len_words (n : ℕ) : (allWords n).length = 2^n := by
  simp [allWords, Fintype.card_fun, Bits]

structure Bank (W : Type) (n : ℕ) where
  data : Fin n → W
  aux : Bits n → Fin (n+1) → W
  inj : ∀ {p q i j}, aux p i = aux q j → p = q ∧ i = j
  sep : ∀ p i j, aux p i ≠ data j

namespace Bank

def pins (t : Bank W n) (p : Bits n) : Pins W n where
  data := t.data
  scratch := t.aux p
  inj := fun _ _ h => (t.inj h).2
  sep := t.sep p

def part (t : Bank W n) (p : Bits n) := (t.pins p).detect p

def circuit (t : Bank W n) := (allWords n).flatMap t.part

theorem price (t : Bank W n) : t.circuit.length ≤ 2^n * (2*n+1) := by
  have k := bank_len t.part (allWords n) (2*n+1) (fun p => (t.pins p).detect_len p)
  simpa only [len_words] using k

variable [DecidableEq W]

theorem keep (t : Bank W n) (x : W → Bool) (w : W) (ne : ∀ p i, w ≠ t.aux p i) :
    run t.circuit x w = x w :=
  bank_keep _ _ _ _ (fun p _ s => (t.pins p).detect_keeps p s w (ne p))

theorem reads (t : Bank W n) (x : W → Bool) (p : Bits n)
    (fresh : ∀ i, x (t.aux p i) = false) :
    run t.circuit x (t.aux p (Fin.last n)) =
      decide ((fun i => x (t.data i)) = p) := by
  let P := fun s : W → Bool => (∀ i, s (t.data i) = x (t.data i)) ∧
    (∀ i, s (t.aux p i) = false)
  have other (q : Bits n) (ne : p ≠ q) (s : W → Bool) (i : Fin (n+1)) :
      run (t.part q) s (t.aux p i) = s (t.aux p i) :=
    (t.pins q).detect_keeps q _ _ (fun j eq => ne (t.inj (show t.aux p i = t.aux q j from eq)).1)
  apply bank_reads t.part _ _ (Finset.nodup_toList _) (mem_words p) _ P _ _ _ _
    x (And.intro (fun _ => rfl) fresh)
  · intro s hs
    have spec := (t.pins p).detect_correct p s hs.2
    change _ ↔ (fun i => s (t.data i)) = p at spec
    rw [show (fun i => s (t.data i)) = (fun i => x (t.data i)) from funext hs.1] at spec
    exact Bool.eq_iff_iff.mpr (spec.trans decide_eq_true_iff.symm)
  · intro q ne s hs
    constructor
    · intro i
      exact ((t.pins q).detect_keeps q s _ (fun j => Ne.symm (t.sep q j i))).trans (hs.1 i)
    · intro i
      exact (other q ne s i).trans (hs.2 i)
  · exact fun q ne s => other q ne s _

end Bank

/-- Low-mask computation from disjoint singletons. -/
structure Decoder (W J : Type) (k : ℕ) where
  indicator : Bits k → W
  out : J → W
  inj : Function.Injective out
  sep : ∀ i j, out i ≠ indicator j

namespace Decoder

def emit (t : Decoder W J k) (j : J) (u : Bits k) : Pulse W :=
  ⟨t.out j, .test (t.indicator u), t.sep _ _⟩

def make (t : Decoder W J k) (F : J → Bits k → Bool) (j : J) :=
  ((allWords k).filter (F j)).map (t.emit j)

def circuit [Fintype J] (t : Decoder W J k) (F : J → Bits k → Bool) :=
  (univ : Finset J).toList.flatMap (t.make F)

theorem price [Fintype J] (t : Decoder W J k) (F : J → Bits k → Bool) :
    (t.circuit F).length ≤ Fintype.card J * 2^k := by
  have len (i : J) : (t.make F i).length ≤ 2^k := by
    simp only [make,List.length_map]
    simpa only [len_words] using List.length_filter_le (F i) (allWords k)
  simpa only [Finset.length_toList, Finset.card_univ] using
    bank_len (t.make F) univ.toList (2^k) len

variable [DecidableEq W]

theorem outside (t : Decoder W J k) (j : J) (l : List (Bits k)) (x : W → Bool)
    (w : W) (ne : w ≠ t.out j) :
    run (l.map (t.emit j)) x w = x w := by
  induction l generalizing x with
  | nil => rfl
  | cons i l ih =>
    rw [List.map_cons,run,ih]
    exact step_away _ _ (Ne.symm ne)

theorem keep [Fintype J] (t : Decoder W J k) (F : J → Bits k → Bool) (x : W → Bool)
    (w : W) (ne : ∀ i, w ≠ t.out i) : run (t.circuit F) x w = x w :=
  bank_keep _ _ _ _ (fun i _ s => t.outside i _ s w (ne i))

theorem emit_correct (t : Decoder W J k) (j : J) (l : List (Bits k)) (nd : l.Nodup)
    (p : Bits k) (x : W → Bool) (reading : ∀ u, x (t.indicator u) = decide (p = u)) :
    run (l.map (t.emit j)) x (t.out j) = (x (t.out j) ^^ decide (p ∈ l)) := by
  induction l generalizing x with
  | nil => simp [run]
  | cons i l ih =>
    obtain ⟨miss,nodup⟩ := List.nodup_cons.mp nd
    rw [List.map_cons,run,ih nodup _ (fun u => (step_away _ _ (t.sep j u)).trans (reading u))]
    simp only [step,emit,ite_true,Ctrl.eval,reading]
    by_cases eq : p = i
    · subst i; simp [miss]
    · simp [eq]

theorem reads [Fintype J] (t : Decoder W J k) (F : J → Bits k → Bool) (x : W → Bool)
    (j : J) (p : Bits k) (reading : ∀ u, x (t.indicator u) = decide (p = u))
    (fresh : x (t.out j) = false) : run (t.circuit F) x (t.out j) = F j p := by
  let P := fun s : W → Bool => (∀ u, s (t.indicator u) = decide (p = u)) ∧
    s (t.out j) = false
  have other (i : J) (ne : j ≠ i) (s : W → Bool) :
      run (t.make F i) s (t.out j) = s (t.out j) :=
    t.outside i _ _ _ (fun eq => ne (t.inj eq))
  apply bank_reads (t.make F) _ j (Finset.nodup_toList _) (by simp) _ P _ _ _ _
    x (And.intro reading fresh)
  · intro s hs
    have nd : (allWords k).Nodup := Finset.nodup_toList _
    rw [make, t.emit_correct _ _ (nd.filter _) _ _ hs.1, hs.2]
    simp
  · intro i ne s hs
    exact ⟨fun u => (t.outside i _ s _ (Ne.symm (t.sep i u))).trans (hs.1 u),
      (other i ne s).trans hs.2⟩
  · exact other

end Decoder

#print axioms Bank.reads
#print axioms Decoder.reads

end
end Crease.Law.Gate
