import Converse

/-! Instantiate the law on certified programs, on productive legal programs,
and on every intermediate pricing rule. All comparisons are rational. -/
namespace Crease.Engine
open Crease.Credits Crease.Lossy Crease.Code

def legal : Device := fun z t => Lower.Printed z.length t z

theorem widen {z t} (h : strict z t) : legal z t := by
  obtain ⟨p,ok,done,rfl⟩ := h
  exact Lower.printed_of_complete rfl ok done (Nat.le_refl _)

theorem sandwich {W : Device} (lo : ∀ z t, strict z t → W z t)
    (hi : ∀ z t, W z t → legal z t) : Universal W ∧ Small W := by
  constructor
  · intro e he
    obtain ⟨M,hm⟩ := strict_universal e he
    refine ⟨M,?_⟩
    intro z hz
    obtain ⟨t,can,b⟩ := hm z hz
    exact ⟨t,lo z t can,b⟩
  · intro m t
    refine ⟨Lower.outputs (Lower.machine m) m t (Crease.Reset.flat,Crease.Reset.blank),?_,?_⟩
    · rw [Lower.outputs_length]; exact Nat.le_refl _
    intro z eq j ok bound
    subst m
    obtain ⟨p,h,g,c,s⟩ := hi z j ok
    exact Lower.covered ⟨p,h,g,Nat.le_trans c bound,s⟩

theorem legal_laws : Universal legal ∧ Small legal :=
  sandwich (fun _ _ h => widen h) (fun _ _ h => h)

set_option exponentiation.threshold 20000 in
theorem tenth_below : Below 1 10 531 1000 := by
  unfold Below weight
  decide

set_option exponentiation.threshold 20000 in
theorem tenth_above : Above 1 10 532 1000 := by
  unfold Above weight
  decide

/-- The decoder is chosen before e, n and x. -/
theorem tenth_write :
    ∃ k d : Nat, ∃ C : List Word, 0 < d ∧ d ≤ k ∧ C.length ≤ 2^d ∧
      (∀ y ∈ C, y.length=k) ∧
      ∀ e : Nat, 0 < e → ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n →
        let M := (n/k)*d + n%k
        0 < M ∧ M ≤ n ∧
        ∀ x : Word, x.length=n → ∃ t : Nat, ∃ z : Word,
          z.length=M ∧ strict z t ∧ e*1000*n.log2*t ≤ (e*532+1000)*n ∧
          (unpack C d (n/k) z).length=n ∧
          10*distance x (unpack C d (n/k) z) ≤ 1*n :=
  above_upper strict_universal (by decide) (by decide) (by decide) (by decide) tenth_above

/-- Exclude cheap lists even with productive legal programs and arbitrary
fixed postprocessing. The identity decoder is allowed. -/
theorem tenth_barrier {e n m : Nat} (he : 0 < e) (bits : 8*e ≤ n.log2)
    (pos : 0 < m) (len : m ≤ n)
    (f : Word → Word) {xs : List Word} (nd : xs.Nodup)
    (ok : ∀ x ∈ xs, x.length=n ∧ ∃ j, available legal m f x (1*n/10) j ∧
      e*1000*n.log2*j + 1000*n ≤ e*531*n) :
    xs.length*2^(n/(4*e)) < 2^n :=
  below_lower legal_laws.2 (by decide) (by decide) tenth_below (by decide) (by decide)
    he bits pos len f nd ok

#print axioms sandwich
#print axioms tenth_write
#print axioms tenth_barrier
end Crease.Engine
