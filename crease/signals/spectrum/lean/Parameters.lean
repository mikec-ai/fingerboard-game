import PairCode

namespace Spectral

/-- Integer form of η=1/S. B is the ceiling of 64q/S.
The common divisibility assumptions are only imposed on the two labels used. -/
structure Level where
  q : ℤ
  B : ℤ
  S : ℤ
  A : ℤ
  a : ℤ
  b : ℤ
  scale : 1024 ≤ S
  large : S*((A+1)*(A+1)) < q
  guard : 64*q ≤ S*B ∧ S*B < 64*q + S
  first : 1 ≤ a ∧ a ≤ A
  second : 1 ≤ b ∧ b ≤ A
  spaced : a-b ≤ -S ∨ S ≤ a-b
  offset : (a-b) ∣ b
  congruent : (a-b) ∣ (q-1)

namespace Level
variable (L : Level)

def h := (1-L.q-L.b)/(L.a-L.b)
def c := L.b*L.b/(L.a-L.b)
def d := -(L.a*L.b)/(L.a-L.b)

theorem h_eq : (L.a-L.b)*L.h = 1-L.q-L.b := by
  apply Int.mul_ediv_cancel'
  have := Int.dvd_add L.congruent L.offset
  rw [show 1-L.q-L.b = -(L.q-1+L.b) by ring]
  exact Int.dvd_neg.mpr this

theorem c_eq : (L.a-L.b)*L.c = L.b*L.b :=
  Int.mul_ediv_cancel' (dvd_mul_of_dvd_left L.offset L.b)

theorem d_eq : (L.a-L.b)*L.d = -(L.a*L.b) :=
  Int.mul_ediv_cancel' (Int.dvd_neg.mpr (dvd_mul_of_dvd_right L.offset L.a))

theorem bezout : (L.q+L.a)*L.h + (L.q+L.b)*(1-L.h) = 1 := by
  linear_combination L.h_eq

theorem lift : (L.q+L.a)*L.c + (L.q+L.b)*(L.q+L.d) = L.q*L.q := by
  have sep := L.spaced
  have sc := L.scale
  apply Int.eq_of_mul_eq_mul_left (a := L.a-L.b) (by omega)
  linear_combination (L.q+L.a) * L.c_eq + (L.q+L.b) * L.d_eq

theorem sizes : L.A*L.A ≤ L.q ∧ L.A ≤ L.q ∧ L.S ≤ L.q ∧
    8*L.A ≤ L.B ∧ 0 < L.B ∧ 8*L.B < L.q := by
  have ha := L.first
  have hs := L.scale
  have hu := L.large
  have hv := L.guard
  have le : 1 ≤ L.A := by omega
  have h1 : L.A ≤ (L.A+1)*(L.A+1) := by nlinarith
  have h2 : L.S*L.A ≤ L.q :=
    (Int.mul_le_mul_of_nonneg_left h1 (by omega : 0 ≤ L.S)).trans hu.le
  have h3 : L.S ≤ L.S*L.A := by nlinarith
  have h4 : (L.A+1)*(L.A+1) ≤ L.q := by
    have aux := Int.mul_le_mul_of_nonneg_right (show 1 ≤ L.S by omega)
      (show 0 ≤ (L.A+1)*(L.A+1) by omega)
    nlinarith only [aux, hu]
  have h5 : 8*L.A ≤ L.B := by
    apply Int.le_of_mul_le_mul_left (a := L.S) _ (by omega)
    nlinarith only [h2,hv.1,show 0 ≤ L.q by omega]
  have h6 := Int.mul_le_mul_of_nonneg_right hs (show 0 ≤ L.B by omega)
  exact ⟨by nlinarith only [le,h4],by omega,by omega,h5,by omega,by omega⟩

private theorem tiny (x : ℤ) (lo : -(2*L.q) ≤ (L.a-L.b)*x)
    (hi : (L.a-L.b)*x ≤ 2*L.q) : Short L.B x := by
  have hs := L.scale
  have hq := L.sizes
  have hg := L.guard.1
  have sep := L.spaced
  have small : -(2*L.q) ≤ L.S*x ∧ L.S*x ≤ 2*L.q := by
    rcases sep with ha|ha <;> rcases le_total 0 x with hx|hx <;> constructor <;> nlinarith
  unfold Short
  constructor <;> apply Int.le_of_mul_le_mul_left (a := L.S) _ (by omega) <;>
    nlinarith only [small.1,small.2,hg,show 0 ≤ L.q by omega]

theorem h_short : Short L.B L.h := by
  have ha := L.second
  have hs := L.sizes
  have he := L.h_eq
  apply L.tiny <;> omega

theorem w_short : Short L.B (1-L.h) := by
  have ha := L.first
  have hs := L.sizes
  have he : (L.a-L.b)*(1-L.h) = L.q+L.a-1 := by linear_combination -L.h_eq
  apply L.tiny <;> omega

theorem c_short : Short L.B L.c := by
  have hb := L.second
  have hs := L.sizes
  have he := L.c_eq
  have hb' : 0 ≤ L.b := by omega
  have := Int.mul_le_mul_of_nonneg_right hb.2 hb'
  have := Int.mul_le_mul_of_nonneg_left hb.2 (show 0 ≤ L.A by omega)
  apply L.tiny <;> nlinarith

theorem d_short : Short L.B L.d := by
  have ha := L.first
  have hb := L.second
  have hs := L.sizes
  have he := L.d_eq
  have aux := Int.mul_le_mul_of_nonneg_right ha.2 (show 0 ≤ L.b by omega)
  have aux' := Int.mul_le_mul_of_nonneg_left hb.2 (show 0 ≤ L.A by omega)
  apply L.tiny <;> nlinarith

/-- Supply all the arithmetic used by encoding and recognition from the
original separation, divisibility, scale and margin inequalities. -/
def code : Code where
  q := L.q
  p := L.q+L.a
  r := L.q+L.b
  B := L.B
  h := L.h
  c := L.c
  d := L.d
  margin := L.sizes.2.2.2.2
  left := by have := L.first; have := L.sizes; omega
  right := by have := L.second; have := L.sizes; omega
  sh := L.h_short
  sw := L.w_short
  sc := L.c_short
  sd := L.d_short
  step := L.bezout
  lift := L.lift

end Level
end Spectral
