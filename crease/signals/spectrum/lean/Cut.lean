import Count
import Parameters

/-! A genuine collision if level 1 learns level 0 too early.  Both second
tables use the same radix, with disjoint pairs from {12,14,15,16} * S.
The symbols differ in both coordinates, so each new label can be chosen
from its own path alone. A common interior continuation may be appended. -/
namespace Spectral.Cut

private def first : Level :=
  ⟨36028934458179585,17592253153409,131072,524288,262144,393216,
   by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
private def left : Level :=
  ⟨31457280000000000000000000000000000001,7680000000000000000000000000000001,262144,4194304,3145728,3670016,
   by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
private def right : Level :=
  ⟨31457280000000000000000000000000000001,7680000000000000000000000000000001,262144,4194304,3932160,4194304,
   by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

private def x₀ : Pair := (7205786891635917, 7205786891635917)
private def y₀ : Pair := (7205512012680392, 7206061770591441)
private def x₁ : Pair := (19396058798022062001704801034568978778, 7518222390817679254113398765712034414)
private def y₁ : Pair := (29706119973723606515046001669624486466, 28665441215116134740772198130651808135)
private def z₀ : ℤ := 519233647281442490958627358874010
private def z₁ : ℤ := 846650079356064615811824740213472517413068484669841704335451615822446304200

/-- The rule can consult the previous symbol in each coordinate separately. -/
def Wall (A B C : Level) (x y x' y' : Pair) (z w : ℤ) : Prop :=
  B.q = C.q ∧ B.B = C.B ∧ B.S = C.S ∧ B.A = C.A ∧
  B.a ≠ C.a ∧ B.b ≠ C.b ∧ x.1 ≠ y.1 ∧ x.2 ≠ y.2 ∧
  A.code.inside x ∧ A.code.inside y ∧ B.code.inside x' ∧ C.code.inside y' ∧
  A.code.digit z ∧ B.code.digit w ∧ C.code.digit w ∧
  A.code.emits x 0 z 0 ∧ A.code.emits y 1 z 0 ∧
  B.code.emits x' 0 w 0 ∧ C.code.emits y' 0 w 1

/-- Equal outside carries and output digits, distinct interior first symbols.
This is a counterexample for the relaxed schedule, not the delayed plan. -/
theorem collision : ∃ A B C x y x' y' z w, Wall A B C x y x' y' z w := by
  refine ⟨first,left,right,x₀,y₀,x₁,y₁,z₀,z₁,?_⟩
  unfold Wall Code.inside Code.digit Code.emits Code.raw
  decide

end Spectral.Cut
