import Count

namespace Spectral
namespace Code

theorem canonical (C : Code) (x : Pair) (t z a : ℤ) (hz : C.digit z)
    (hx : C.inside x) (ht : Carry t) (ha : Carry a) (ex : C.emits x t z a) :
    a = C.out z ∧ x = C.encode z t := by
  have hb : Carry (C.out z) := by have := C.out_bit z; unfold Carry; omega
  have h := C.recognize _ _ _ _ _ _ _ hx (C.encode_allowed z t hz ht)
    ht ht ha hb ex (C.encode_eq z t)
  exact ⟨h.1,h.2 rfl⟩

end Code
namespace Plan

/-- After ordering by class, two candidates need only share the first table.
The protected window fixes their seed once that first outgoing carry agrees.
Only the sampled path has to be interior. -/
theorem align {ι : Type} (family : ι → Plan) {i j : ι} {z t u : Digits} {x y : Stream}
    (shared : (family i).table 0 x = (family j).table 0 y)
    (protectedSeed : t 0 = u 0 → i = j)
    (ex : ∀ n, (family i).RecordAt z t x n)
    (ey : ∀ n, (family j).RecordAt z u y n)
    (good : ∀ n, ((family i).table n x).inside (x n)) :
    i = j ∧ x = y ∧ t = u := by
  have aligned : i = j := by
    obtain ⟨ha,ht,_,h⟩ := ex 0
    obtain ⟨hb,hu,hy,k⟩ := ey 0
    rw [← shared] at hy k
    exact protectedSeed (Code.recognize _ _ _ _ _ _ _ _ (good 0) hy ht hu ha hb h k).1
  subst j
  exact ⟨rfl,(family i).unique ex ey good⟩

end Plan
end Spectral
