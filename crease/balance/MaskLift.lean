import Circular
import Doubling

/-! Close a line of digits to a circle with a gap large enough
to protect every triple after rotation. -/
namespace Crease.Balance

theorem wrap {K d : ℕ} (hk : 1 < K) (f : Fin K ↪ ℕ) (h : lineRule f d) :
    ∃ m : Mask, m.K = K ∧ m.M = d + bridgeWidth d ∧ rating m 7 := by
  have hb := (bridge_space d).1
  let digit : Fin K ↪ Fin (d + bridgeWidth d) :=
    ⟨fun i => ⟨f i, by have := h.1 i; omega⟩,
      fun i j e => f.injective (congrArg Fin.val e)⟩
  let m : Mask := ⟨d + bridgeWidth d,K,by omega,by omega,digit⟩
  exact ⟨m,rfl,rfl,circular_seven m d rfl h.1 h.2.1 h.2.2⟩

theorem copies (n : ℕ) (hn : 0 < n) :
    ∃ m : Mask, m.K = 2^n ∧ m.M = spanSize n + bridgeWidth (spanSize n) ∧ rating m 7 := by
  obtain ⟨f,h⟩ := doubling n
  exact wrap (one_lt_pow₀ (by decide) hn.ne') f h

theorem crossing : ∃ m : Mask, m.K = 64 ∧ m.M = 4073 ∧ rating m 7 := by
  obtain ⟨f,h⟩ := doubling 6
  have d : spanSize 6 = 1746 := by decide
  let digit : Fin (2^6) ↪ Fin 4073 :=
    ⟨fun i => ⟨f i, by have := h.1 i; omega⟩,
      fun i j e => f.injective (congrArg Fin.val e)⟩
  let m : Mask := ⟨4073,2^6,by decide,by decide,digit⟩
  exact ⟨m,rfl,rfl,closure_improved m (spanSize 6) (by change _ ≤ (4073:ℕ); decide) h.1 h.2.1 h.2.2⟩

#print axioms crossing
end Crease.Balance
