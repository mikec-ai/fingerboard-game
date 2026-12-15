import GateScale

/-!
Matching charged upper and lower cuts on an infinite family of actual
binary tables. Each payload word is balanced, a deterministic restriction
rather than a claim about typical independent draws. The upper witness
operates on finite wire types with all work bits initially and finally zero.
-/
namespace Crease.Law.Gate.Scale
noncomputable section
open Finset
open scoped Classical

abbrev Positions (t δ : ℕ) := Piece (n t δ) (Fin (J t))
abbrev Message (t δ : ℕ) := Positions t δ → Bits (2^t)
abbrev Labels (t : ℕ) := Layout.Label (Fin (J t)) (2^t)
abbrev Wires (t δ : ℕ) := Wire (n t δ) (k t δ) (Labels t)

def columns (t δ : ℕ) :
    Bits (k t δ) ≃ Fin (J t) × (Fin (2^t) ⊕ Fin (f t δ)) :=
  Fintype.equivOfCardEq (by simp [Fintype.card_fun, Bits,low_size])

def pattern (t δ : ℕ) := flat (columns t δ)

def Balanced {t δ : ℕ} (u : Message t δ) : Prop :=
  ∀ i, weight (u i) = 2^t / 2

theorem realizable (t δ : ℕ) : ∃ u : Message t δ, Balanced u := by
  let m := 2^t / 2
  let emb : Fin m → Fin (2^t) := Fin.castLE (Nat.div_le_self _ _)
  let A := univ.image emb
  refine ⟨fun _ i => decide (i ∈ A),fun _ => ?_⟩
  have inj : Function.Injective emb := fun _ _ e => Fin.ext (congrArg (@Fin.val (2^t)) e)
  have card : A.card = m := by rw [show A = _ from rfl,card_image_of_injective _ inj,
    card_univ,Fintype.card_fin]
  simpa [weight] using card

theorem twice (t δ : ℕ) (large : 4 ≤ t) :
    (2^t / 2 + f t δ) * 2 = (2*2^δ - 1)*2^t := by
  have base : 2^t / 2 * 2 = 2^t := by
    obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show t ≠ 0 by omega)
    rw [Nat.pow_succ,Nat.mul_div_cancel _ (by decide : 0 < 2)]
  have eq : 2*2^δ - 1 = 1 + 2*(2^δ-1) := by
    have := Nat.one_le_two_pow (n:=δ)
    omega
  rw [Nat.add_mul,base,eq,f]
  ring

theorem upper (a t δ : ℕ) (pos : 1 ≤ a) (large : 4 ≤ t) (small : δ ≤ t)
    (precise : 163*a ≤ t) (u : Message t δ) (balance : Balanced u) :
    ∃ g : Circuit (Wires t δ),
      a * 2^δ * L t δ * g.cost ≤ (a+1) * N t δ ∧
      Capped g (initial (Labels t)) (B t δ) ∧
      ∀ x : Addr (n t δ) (k t δ), ∀ z : Bool,
        execute g.prep g.readout (initial (Labels t) x) z =
        (initial (Labels t) x, z ^^ (pattern t δ).output u x) := by
  have fits (i : Positions t δ) : (pattern t δ).load i.2 (u i) ≤ B t δ := by
    rw [pattern,flat_load,balance i,B,Nat.le_div_iff_mul_le (by decide : 0 < 2),twice t δ large]
    exact Nat.mul_le_mul_left _ (by unfold L n; omega)
  obtain ⟨bound,_,ok,writes⟩ := (pattern t δ).under_budget u _ fits
  rw [Fintype.card_fin] at bound
  exact ⟨_,total _ _ _ _ pos large small precise bound,ok,writes⟩

theorem lower {W : Type} [DecidableEq W] (t δ : ℕ) (large : 4 ≤ t)
    (u : Message t δ) (balance : Balanced u)
    (g : Circuit W) (init : Addr (n t δ) (k t δ) → W → Bool)
    (cap : Capped g init (B t δ)) (correct : table g init = (pattern t δ).output u) :
    N t δ ≤ 2^δ * L t δ * g.cost := by
  let p := 2*2^δ-1
  have pos : 0 < p := by have := Nat.one_le_two_pow (n:=δ); unfold p; omega
  have full (i : Positions t δ) : (pattern t δ).load i.2 (u i) = 2^t / 2 + f t δ := by
    rw [pattern,flat_load,balance i]
  have count := (pattern t δ).lower_cost u _ g init cap correct
  rw [sum_congr rfl (fun i _ => full i),sum_const,card_univ] at count
  have card : Fintype.card (Positions t δ) = slots t δ := by
    simp [Positions,Piece,Bits,Fintype.card_fun,slots]
  rw [card,nsmul_eq_mul] at count
  have lim : B t δ * 2 ≤ p * L t δ := Nat.div_mul_le_self _ _
  apply Nat.le_of_mul_le_mul_right _ pos
  calc
    _ = slots t δ * ((2^t/2 + f t δ)*2) * 2^δ := by rw [size,twice t δ large]; unfold p; ring
    _ = slots t δ * (2^t/2 + f t δ) * 2 * 2^δ := by ring
    _ ≤ g.cost * B t δ * 2 * 2^δ := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ count)
    _ = g.cost * (B t δ * 2) * 2^δ := by ring
    _ ≤ g.cost * (p * L t δ) * 2^δ := by gcongr
    _ = _ := by ring

#print axioms realizable
#print axioms upper
#print axioms lower

end
end Crease.Law.Gate.Scale
