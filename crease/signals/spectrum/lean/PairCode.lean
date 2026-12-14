import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
A level of the symmetric-square construction, with two distinct labels.
Integers avoid rounding at the ends of the expanded alphabet. B is the
margin, q² the radix. Carries flow from higher indices to lower indices.
-/
namespace Spectral

abbrev Pair := ℤ × ℤ

def Carry (t : ℤ) : Prop := -1 ≤ t ∧ t ≤ 2

def Short (B t : ℤ) : Prop := -B ≤ 8*t ∧ 8*t ≤ B

structure Code where
  q : ℤ
  p : ℤ
  r : ℤ
  B : ℤ
  h : ℤ
  c : ℤ
  d : ℤ
  margin : 0 < B ∧ 8*B < q
  left : q ≤ p ∧ 8*(p-q) ≤ B
  right : q ≤ r ∧ 8*(r-q) ≤ B
  sh : Short B h
  sw : Short B (1-h)
  sc : Short B c
  sd : Short B d
  step : p*h + r*(1-h) = 1
  lift : p*c + r*(q+d) = q*q

namespace Code

variable (C : Code)

def raw (x : Pair) : ℤ := C.p*x.1 + C.r*x.2

def allowed (x : Pair) : Prop :=
  (-C.B ≤ x.1 ∧ x.1 ≤ C.q+C.B) ∧ (-C.B ≤ x.2 ∧ x.2 ≤ C.q+C.B)

def inside (x : Pair) : Prop :=
  (4*C.B ≤ x.1 ∧ x.1 ≤ C.q-4*C.B) ∧ (4*C.B ≤ x.2 ∧ x.2 ≤ C.q-4*C.B)

def digit (z : ℤ) : Prop := 0 ≤ z ∧ z < C.q*C.q

def emits (x : Pair) (incoming z outgoing : ℤ) : Prop :=
  C.raw x + incoming = z + C.q*C.q*outgoing

/-- A modular inverse fixes the first coordinate. The second may be negative. -/
def base (z : ℤ) : Pair :=
  (z*C.h % C.r, z*(1-C.h) + C.p*(z*C.h / C.r))

theorem base_eq (z : ℤ) : C.raw (C.base z) = z := by
  unfold raw base
  dsimp
  linear_combination C.p * Int.emod_add_ediv (z*C.h) C.r + z * C.step

theorem base_box (z : ℤ) (hz : C.digit z) :
    (0 ≤ (C.base z).1 ∧ (C.base z).1 < C.r) ∧
    (-C.p < (C.base z).2 ∧ (C.base z).2 < C.q) := by
  have hm := C.margin
  have hp := C.left
  have hr := C.right
  have pos : 0 < C.r := by omega
  have box : 0 ≤ (C.base z).1 ∧ (C.base z).1 < C.r :=
    ⟨Int.emod_nonneg _ pos.ne', Int.emod_lt_of_pos _ pos⟩
  have eq := C.base_eq z
  unfold raw at eq
  unfold digit at hz
  have pp : 0 < C.p := by omega
  have pq : 0 < C.q := by omega
  refine ⟨box, ?_, ?_⟩
  · apply Int.lt_of_mul_lt_mul_left (a := C.r) _ pos.le
    nlinarith only [eq, hz.1, mul_lt_mul_of_pos_left box.2 pp]
  · apply Int.lt_of_mul_lt_mul_left (a := C.r) _ pos.le
    nlinarith only [eq, hz.2, Int.mul_nonneg pp.le box.1,
      mul_le_mul_of_nonneg_right hr.1 pq.le]

/-- Apply at most one lift, then offset by the incoming carry. -/
def out (z : ℤ) : ℤ := if (C.base z).2 < 0 then 1 else 0

def encode (z t : ℤ) : Pair :=
  ((C.base z).1 + C.out z*C.c - t*C.h,
   (C.base z).2 + C.out z*(C.q+C.d) - t*(1-C.h))

theorem out_bit (z : ℤ) : C.out z = 0 ∨ C.out z = 1 := by
  unfold out
  split <;> simp

theorem encode_eq (z t : ℤ) : C.emits (C.encode z t) t z (C.out z) := by
  have key := C.base_eq z
  unfold raw at key
  unfold emits raw encode
  dsimp
  linear_combination key + C.out z * C.lift - t * C.step

private theorem shift_bound {B x t : ℤ} (h : Short B x) (ht : Carry t) :
    -B ≤ 4*(t*x) ∧ 4*(t*x) ≤ B := by
  unfold Carry at ht
  unfold Short at h
  have : t = -1 ∨ t = 0 ∨ t = 1 ∨ t = 2 := by omega
  rcases this with rfl|rfl|rfl|rfl <;> omega

theorem encode_allowed (z t : ℤ) (hz : C.digit z) (ht : Carry t) :
    C.allowed (C.encode z t) := by
  have box := C.base_box z hz
  have ha := shift_bound C.sh ht
  have hb := shift_bound C.sw ht
  have hm := C.margin
  have hp := C.left
  have hr := C.right
  have hc := C.sc
  have hd := C.sd
  unfold Short at hc hd
  unfold allowed encode out
  dsimp
  split <;> simp only [one_mul, zero_mul] <;> omega

/-- The outgoing carry is fixed *before* seeing any of the four incoming carries. -/
theorem common_carry (z : ℤ) (hz : C.digit z) :
    ∃ a : ℤ, (a = 0 ∨ a = 1) ∧ ∀ t : ℤ, Carry t →
      ∃ x, C.allowed x ∧ C.emits x t z a :=
  ⟨C.out z, C.out_bit z, fun t ht => ⟨C.encode z t, C.encode_allowed z t hz ht,
    C.encode_eq z t⟩⟩

end Code
end Spectral
