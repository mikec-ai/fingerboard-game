import Gate
import Mathlib.Data.Fintype.BigOperators

/-!
Each detector is built exclusively of NCT primitives. At a zero test,
invert the role of the positive control using two toggles into the same
fresh scratch bit. Keeping the whole prefix chain permits literal reversal.
-/
namespace Crease.Law.Gate
noncomputable section
variable {W I : Type} {n : ℕ}

abbrev Bits (n : ℕ) := Fin n → Bool

structure Pins (W : Type) (n : ℕ) where
  data : Fin n → W
  scratch : Fin (n+1) → W
  inj : Function.Injective scratch
  sep : ∀ i j, scratch i ≠ data j

namespace Pins

def first (t : Pins W n) : Pulse W := ⟨t.scratch 0, .top, trivial⟩

def extend (t : Pins W n) (b : Bool) (i : Fin n) : List (Pulse W) :=
  let old := t.scratch i.castSucc
  let out := t.scratch i.succ
  have different : out ≠ old := by
    intro eq
    have v := congrArg Fin.val (t.inj eq)
    simp [Nat.succ_ne_self] at v
  let fire : Pulse W :=
    ⟨out, .pair old (t.data i) (t.sep _ _), different, t.sep _ _⟩
  if b then [fire] else [fire, ⟨out, .test old, different⟩]

def chain (t : Pins W n) (pattern : Bits n) : (m : ℕ) → m ≤ n → List (Pulse W)
  | 0, _ => [t.first]
  | m+1, h =>
    let i : Fin n := ⟨m,h⟩
    t.chain pattern m (Nat.le_of_succ_le h) ++ t.extend (pattern i) i

def detect (t : Pins W n) (pattern : Bits n) := t.chain pattern n le_rfl

theorem prefix_len (t : Pins W n) (pattern : Bits n) (m : ℕ) (h : m ≤ n) :
    (t.chain pattern m h).length ≤ 2*m+1 := by
  induction m with
  | zero => simp [chain]
  | succ m ih =>
    specialize ih (Nat.le_of_succ_le h)
    rw [chain, List.length_append]
    simp only [extend]
    split <;> simp only [List.length_cons, List.length_nil] <;> omega

theorem detect_len (t : Pins W n) (pattern : Bits n) :
    (t.detect pattern).length ≤ 2*n+1 := t.prefix_len _ _ _

variable [DecidableEq W]

theorem extend_keeps (t : Pins W n) (b : Bool) (i : Fin n) (x : W → Bool) (w : W)
    (ne : w ≠ t.scratch i.succ) : run (t.extend b i) x w = x w := by
  cases b <;> simp [extend, run, step, ne]

theorem extend_reads (t : Pins W n) (b : Bool) (i : Fin n) (x : W → Bool)
    (fresh : x (t.scratch i.succ) = false) :
    run (t.extend b i) x (t.scratch i.succ) =
      (x (t.scratch i.castSucc) && decide (x (t.data i) = b)) := by
  have ne : t.scratch i.castSucc ≠ t.scratch i.succ := by
    intro eq
    have v := congrArg Fin.val (t.inj eq)
    simp at v
  cases b <;> simp [extend, run, step, fresh, Ctrl.eval, ne]
  cases x (t.scratch i.castSucc) <;> cases x (t.data i) <;> rfl

theorem prefix_keeps (t : Pins W n) (p : Bits n) (m : ℕ) (h : m ≤ n)
    (x : W → Bool) (w : W)
    (ne : ∀ j : Fin (n+1), j.val ≤ m → w ≠ t.scratch j) :
    run (t.chain p m h) x w = x w := by
  induction m with
  | zero => simp [chain, run, step, first, ne 0 le_rfl]
  | succ m ih =>
    rw [chain, run_append, extend_keeps _ _ _ _ _ (ne _ le_rfl)]
    exact ih _ (fun j hj => ne j (Nat.le_succ_of_le hj))

theorem detect_keeps (t : Pins W n) (p : Bits n) (x : W → Bool) (w : W)
    (ne : ∀ j, w ≠ t.scratch j) : run (t.detect p) x w = x w :=
  t.prefix_keeps _ _ _ _ _ (fun j _ => ne j)

theorem prefix_correct (t : Pins W n) (p : Bits n) (m : ℕ) (h : m ≤ n)
    (x : W → Bool) (fresh : ∀ j, x (t.scratch j) = false) :
    run (t.chain p m h) x (t.scratch ⟨m,Nat.lt_succ_of_le h⟩) = true ↔
      ∀ i : Fin n, i.val < m → x (t.data i) = p i := by
  induction m with
  | zero => simp [chain, run, step, first, Ctrl.eval, fresh]
  | succ m ih =>
    let i : Fin n := ⟨m,h⟩
    have le := Nat.le_of_succ_le h
    have clear : run (t.chain p m le) x (t.scratch i.succ) = false := by
      rw [prefix_keeps, fresh]
      intro j hj eq
      have v := congrArg Fin.val (t.inj eq)
      change m+1 = j.val at v
      omega
    have data : run (t.chain p m le) x (t.data i) = x (t.data i) :=
      t.prefix_keeps _ _ _ _ _ (fun j _ => Ne.symm (t.sep j i))
    rw [chain, run_append]
    change run (t.extend (p i) i) (run (t.chain p m le) x) (t.scratch i.succ) = true ↔ _
    rw [extend_reads _ _ _ _ clear, data, Bool.and_eq_true, decide_eq_true_iff]
    change ((run (t.chain p m le) x (t.scratch ⟨m,Nat.lt_succ_of_le le⟩) = true) ∧ _) ↔ _
    rw [ih le]
    constructor
    · rintro ⟨before,now⟩ j hj
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hj) with lt|eq
      · exact before j lt
      · have eq' : j = i := Fin.ext eq
        exact eq'.symm ▸ now
    · intro all
      exact ⟨fun j hj => all j (Nat.lt_succ_of_lt hj), all i (Nat.lt_succ_self m)⟩

theorem detect_correct (t : Pins W n) (p : Bits n) (x : W → Bool)
    (fresh : ∀ j, x (t.scratch j) = false) :
    run (t.detect p) x (t.scratch (Fin.last n)) = true ↔
      (fun i => x (t.data i)) = p := by
  rw [detect, show Fin.last n = ⟨n,Nat.lt_succ_self n⟩ from rfl, prefix_correct _ _ _ _ _ fresh]
  exact ⟨fun h => funext fun i => h i i.isLt, fun h i _ => congrFun h i⟩

end Pins

theorem bank_len {P : Type} (bank : I → List P) (l : List I) (B : ℕ)
    (bound : ∀ i, (bank i).length ≤ B) : (l.flatMap bank).length ≤ l.length * B := by
  induction l with
  | nil => simp
  | cons i l ih =>
    rw [List.flatMap_cons, List.length_append, List.length_cons, Nat.succ_mul]
    have := bound i
    omega

variable [DecidableEq W]

theorem bank_keep (bank : I → List (Pulse W)) (l : List I) (x : W → Bool) (w : W)
    (miss : ∀ i ∈ l, ∀ s, run (bank i) s w = s w) :
    run (l.flatMap bank) x w = x w := by
  induction l generalizing x with
  | nil => rfl
  | cons i l ih =>
    rw [List.flatMap_cons, run_append, ih _ (fun j hj => miss j (List.mem_cons_of_mem _ hj)),
      miss i List.mem_cons_self]

theorem bank_reads (bank : I → List (Pulse W)) (l : List I) (j : I)
    (unique : l.Nodup) (seen : j ∈ l) (w : W) (P : (W → Bool) → Prop) (b : Bool)
    (hit : ∀ s, P s → run (bank j) s w = b)
    (hold : ∀ i, j ≠ i → ∀ s, P s → P (run (bank i) s))
    (miss : ∀ i, j ≠ i → ∀ s, run (bank i) s w = s w)
    (x : W → Bool) (hx : P x) : run (l.flatMap bank) x w = b := by
  induction l generalizing x with
  | nil => simp at seen
  | cons i l ih =>
    obtain ⟨notin, uniq⟩ := List.nodup_cons.mp unique
    rw [List.flatMap_cons, run_append]
    by_cases eq : j = i
    · subst i
      rw [bank_keep _ _ _ _ (fun a ha => miss a (fun eq => notin (eq.symm ▸ ha)))]
      exact hit x hx
    · exact ih uniq ((List.mem_cons.mp seen).resolve_left eq) _ (hold i eq x hx)

#print axioms Pins.detect_correct
#print axioms bank_reads

end
end Crease.Law.Gate
