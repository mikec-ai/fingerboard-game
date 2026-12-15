import GateBank
import Mathlib.Data.Fintype.Sum

/-!
A native clean implementation of rectangular readout. Each occurrence
is one Toffoli. Its address support is exactly that occurrence's mask,
with a fixed high address. No disjointness between occurrences is needed:
coincidences cancel in the output but do not weaken the omission test.
-/
namespace Crease.Law.Gate
noncomputable section
open Finset
open scoped Classical
variable {J : Type} {n k : ℕ}

abbrev Addr (n k : ℕ) := Bits n × Bits k

/-- All data and work wires. The target is separate. -/
abbrev Wire (n k : ℕ) (J : Type) :=
  (Fin n ⊕ Fin k) ⊕ (((Bits n × Fin (n+1)) ⊕ (Bits k × Fin (k+1))) ⊕ J)

def high (n k : ℕ) (J : Type) : Bank (Wire n k J) n where
  data i := .inl (.inl i)
  aux p i := .inr (.inl (.inl (p,i)))
  inj := by simp
  sep := by simp

def low (n k : ℕ) (J : Type) : Bank (Wire n k J) k where
  data i := .inl (.inr i)
  aux p i := .inr (.inl (.inr (p,i)))
  inj := by simp
  sep := by simp

def masks (n k : ℕ) (J : Type) : Decoder (Wire n k J) J k where
  indicator p := (low n k J).aux p (Fin.last k)
  out j := .inr (.inr j)
  inj := by intro a b h; simpa using h
  sep := by simp [low]

/-- Copying a data wire is not assumed. Each input gives one wire. -/
def initial (J : Type) (x : Addr n k) : Wire n k J → Bool
  | .inl (.inl i) => x.1 i
  | .inl (.inr i) => x.2 i
  | .inr _ => false

abbrev Piece (n : ℕ) (J : Type) := Bits n × J

def read (k : ℕ) (p : Piece n J) : Ctrl (Wire n k J) :=
  .pair ((high n k J).aux p.1 (Fin.last n)) ((masks n k J).out p.2) (by simp [high,masks])

def fires (F : J → Bits k → Bool) (p : Piece n J) (x : Addr n k) : Bool :=
  decide (x.1 = p.1) && F p.2 x.2

def render (F : J → Bits k → Bool) (x : Addr n k) : List (Piece n J) → Bool
  | [] => false
  | p::l => fires F p x ^^ render F x l

theorem fires_weight (F : J → Bits k → Bool) (p : Piece n J) :
    weight (fires F p) = weight (F p.2) := by
  let S := univ.filter (fun i => F p.2 i = true)
  have same : (univ.filter fun x => fires F p x = true) = S.image (Prod.mk p.1) := by
    ext ⟨a,b⟩
    simp [S,fires]
    rw [and_comm, eq_comm (a := a)]
  unfold weight
  rw [same]
  exact card_image_of_injective _ (fun _ _ e => congrArg Prod.snd e)

variable [Fintype J] [DecidableEq (Wire n k J)]

def prepare (n : ℕ) (F : J → Bits k → Bool) :=
  (high n k J).circuit ++ (low n k J).circuit ++ (masks n k J).circuit F

def compile (F : J → Bits k → Bool) (l : List (Piece n J)) : Circuit (Wire n k J) :=
  ⟨prepare n F, l.map (read k)⟩

theorem ready (F : J → Bits k → Bool) (p : Piece n J) (x : Addr n k) :
    (read k p).eval (run (prepare n F) (initial J x)) = fires F p x := by
  let H := high n k J
  let L := low n k J
  let M := masks n k J
  let u := run H.circuit (initial J x)
  let v := run L.circuit u
  let w := run (M.circuit F) v
  have hh : u (H.aux p.1 (Fin.last n)) = decide (x.1 = p.1) := by
    rw [show u = run H.circuit (initial J x) from rfl,
      H.reads _ _ (fun _ => rfl)]
    rfl
  have hh' : w (H.aux p.1 (Fin.last n)) = decide (x.1 = p.1) :=
    (M.keep F v _ (by simp [H,high,M,masks])).trans
      ((L.keep u _ (by simp [H,high,L,low])).trans hh)
  have ld (j : Fin k) : u (L.data j) = x.2 j :=
    H.keep _ _ (by simp [H,high,L,low])
  have lc (q : Bits k) (i : Fin (k+1)) : u (L.aux q i) = false :=
    H.keep _ _ (by simp [H,high,L,low])
  have ll (q : Bits k) : v (M.indicator q) = decide (x.2 = q) := by
    change run L.circuit u (L.aux q (Fin.last k)) = _
    rw [L.reads _ _ (lc q),show (fun j => u (L.data j)) = x.2 from funext ld]
  have mc : v (M.out p.2) = false :=
    (L.keep u _ (by simp [M,masks,L,low])).trans (H.keep _ _ (by simp [M,masks,H,high]))
  have mm : w (M.out p.2) = F p.2 x.2 := M.reads F v p.2 x.2 ll mc
  rw [prepare, run_append, run_append]
  exact congrArg₂ Bool.and hh' mm

theorem low_to_high (F : J → Bits k → Bool) (l : List (Piece n J)) (x : Addr n k) :
    table (compile F l) (initial J) x = render F x l := by
  change toggles (run (prepare n F) (initial J x)) (l.map (read k)) false = _
  induction l with
  | nil => rfl
  | cons p l ih =>
    rw [render, List.map_cons, toggles, Bool.false_xor, toggles_xor, ih, ready]

theorem compiler_cap (F : J → Bits k → Bool) (l : List (Piece n J)) (B : ℕ) :
    Capped (compile F l) (initial J) B ↔ ∀ p ∈ l, weight (F p.2) ≤ B := by
  rw [omission_iff]
  change (∀ h ∈ l.map (read k), weight (fun a => h.eval (run (prepare n F) (initial J a))) ≤ B) ↔ _
  simp only [List.mem_map]
  constructor
  · intro cond p mem
    have eq := cond _ ⟨p,mem,rfl⟩
    simp only [ready, fires_weight] at eq
    exact eq
  · rintro hcap h ⟨p,mem,rfl⟩
    simp only [ready]
    exact (fires_weight F p).le.trans (hcap _ mem)

/-- Total one-way setup bill, charging all patterns including unused ones. -/
def budget (n k m : ℕ) := 2^n * (2*n+1) + 2^k * (2*k+1) + m * 2^k

omit [DecidableEq (Wire n k J)] in
theorem compiler_price (F : J → Bits k → Bool) (l : List (Piece n J)) :
    (compile F l).cost ≤ 2 * budget n k (Fintype.card J) + l.length := by
  have setup : (prepare n F).length ≤ budget n k (Fintype.card J) := by
    rw [prepare,List.length_append,List.length_append]
    exact Nat.add_le_add (Nat.add_le_add (high _ _ _).price (low _ _ _).price)
      ((masks _ _ _).price F)
  simp only [Circuit.cost,compile,List.length_reverse,List.length_map]
  omega

/-- Any shared library of low masks and a list of high-address
occurrences. All widths are finite. Readout order can include arbitrary
cancellations. The final circuit charges cleanup on every data path. -/
theorem native_compiler (F : J → Bits k → Bool) (l : List (Piece n J)) (B : ℕ)
    (support : ∀ p ∈ l, weight (F p.2) ≤ B) :
    ∃ g : Circuit (Wire n k J),
      g.cost ≤ 2 * budget n k (Fintype.card J) + l.length ∧
      Capped g (initial J) B ∧
      ∀ x : Addr n k, ∀ z : Bool,
        execute g.prep g.readout (initial J x) z =
          (initial J x, z ^^ render F x l) :=
  ⟨compile F l, compiler_price F l, (compiler_cap F l B).mpr support,
    fun x z => by rw [native,low_to_high]⟩

#print axioms ready
#print axioms compiler_cap
#print axioms native_compiler

end
end Crease.Law.Gate
