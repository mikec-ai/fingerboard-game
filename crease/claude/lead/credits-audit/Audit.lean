import Sharp
/-! Lead reviewer's audit file: not Codex's. Restates the headline in the reviewer's own
    words from the primitive definitions and asks the kernel to accept Codex's theorem as a
    proof of it, then prints the axioms. -/
open Crease.Reset Crease.Credits

-- The reviewer's own spelling-out of "certified" and "complete", from Geometry/Full only.
def MyLegal (n : Nat) (p : Program) : Prop :=
  ∀ ts ∈ p, ∀ x : Int, (phase ts).ink x ≠ none → 1 ≤ x ∧ x ≤ (n : Int)
def MyStrict (p : Program) : Prop :=
  ∀ ts ∈ p, ∀ pre t rest, ts = pre ++ t :: rest →
    (∃ x, (phase pre).pos x = t.h) ∧
    ∀ x, (phase pre).pos x = t.h → (phase pre).pos (x-1) ≠ (phase pre).pos (x+1)
def MyWrites (n : Nat) (p : Program) (g : Int → Bool) : Prop :=
  ∀ z : Int, 1 ≤ z → z ≤ (n:Int) → play p (fun _ => none) z = some (g z)

theorem audit_upper (d : Nat) (hd : 2 ≤ d) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n → ∀ g : Int → Bool,
      ∃ p : Program, MyLegal n p ∧ MyStrict p ∧ MyWrites n p g ∧
        d * n.log2 * cost p ≤ (d+1) * n := by
  obtain ⟨n₀, h⟩ := sharp_blank d hd
  refine ⟨n₀, fun n hn g => ?_⟩
  obtain ⟨p, ok, done, fee⟩ := (h n hn).1 g
  exact ⟨p, ok.1, ok.2, done, fee⟩

theorem audit_lower (d : Nat) (hd : 2 ≤ d) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n → ∃ g : Int → Bool, ∀ p : Program,
      MyLegal n p → MyStrict p → MyWrites n p g → (d-1) * n ≤ d * n.log2 * cost p := by
  obtain ⟨n₀, h⟩ := sharp_blank d hd
  refine ⟨n₀, fun n hn => ?_⟩
  obtain ⟨g, lo⟩ := (h n hn).2
  exact ⟨g, fun p a b c => lo p ⟨a, b⟩ c⟩

#print axioms audit_upper
#print axioms audit_lower
-- sanity: cost counts turns, and the empty program writes nothing
example : cost [[⟨3, true, true⟩, ⟨5, true, false⟩], [⟨2, false, true⟩]] = 3 := rfl
example : play [] (fun _ => none) 1 = none := rfl
