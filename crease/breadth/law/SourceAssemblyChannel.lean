import SourceAssemblyLossy
import SourceRelayBook

/-! Strictly feasible finite channels yield actual joins, for every
stationary ergodic binary source. No independence of adjacent blocks
or prescribed empirical composition is required. -/
namespace Crease.Entropy.Breadth
open Crease.Law MeasureTheory Filter Real
noncomputable section

theorem assembly_channel_upper (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hμ : Ergodic shift μ) {k : ℕ} (hk : 0 < k) (J : Pool.Joint (prefixLaw μ k))
    {c b r D : ℝ} (hc : 0 < c) (hi : Pool.info J < r) (hw : Pool.load J.out < c*r)
    (he : Pool.distortion J < D*k) (rb : r < k*b) :
    ∀ᵐ x ∂μ, ∀ᶠ n : ℕ in atTop, ∃ y : Word n, ∃ g : ℕ,
      Pool.hamming (pref n x) y ≤ D*n ∧
      Join.Prints (assemblyCap c n) g (List.ofFn y) ∧ (g:ℝ)*log n < b*n*log 2 := by
  have hd : 0 ≤ D := by
    apply le_of_not_gt
    intro neg
    exact (mul_neg_of_neg_of_pos neg (Nat.cast_pos.mpr hk)).not_le ((Pool.distortion_nn J).trans he.le)
  obtain ⟨u,m,W,hu,wu,bound,wm,C,size,load,cost⟩ :=
    Cover.good_book μ hμ hk J hc hd hi hw he rb
  exact assembly_cover_upper μ hμ hu wu hc bound wm hd C size load cost

#print axioms assembly_channel_upper

end
end Crease.Entropy.Breadth
