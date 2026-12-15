import CoverScale

/-! A separate allowance for list entries and marked sites accommodates
the bounded cost of spacers and the integer rounding in both tests. -/
namespace Crease.Entropy.Breadth.Cover
open Filter
noncomputable section

theorem room {s c i r : ℝ} {k : ℕ} (hk : 0 < k) (ps : 0 < s) (pc : 0 < c)
    (si : s < i) (cr : c*s < r) :
    ∀ᶠ t : ℕ in atTop, let K := (t*k+1)*k
      let n := ⌈(↑(k*t) : ℝ)*s⌉₊
      n+k ≤ ⌈i*K/k⌉₊ ∧ c*n+k ≤ r*K/k := by
  have grow : Tendsto (fun t : ℕ => ((k*t:ℕ):ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp (tendsto_atTop_mono
      (fun t => Nat.le_mul_of_pos_left t hk) tendsto_id)
  have pi := ps.trans si
  have pr := (mul_pos pc ps).trans cr
  filter_upwards [grow.eventually_ge_atTop ((k+1)/(i-s)),
    grow.eventually_ge_atTop ((k+c)/(r-c*s))] with t a b
  have hk' : (k:ℝ) ≠ 0 := by positivity
  have ca := (div_le_iff₀ (sub_pos.mpr si)).mp a
  have cb := (div_le_iff₀ (sub_pos.mpr cr)).mp b
  have ceil := (Nat.ceil_lt_add_one (by positivity : 0 ≤ (↑(k*t) : ℝ)*s)).le
  have eq (p : ℝ) : p * (↑((t*k+1)*k) : ℝ)/k = p * ((↑(k*t):ℝ)+1) := by
    rw [Nat.cast_mul,← mul_assoc,mul_div_cancel_right₀ _ hk',Nat.mul_comm t k,Nat.cast_add,Nat.cast_one]
  dsimp only
  rw [eq,eq]
  constructor
  · apply Nat.cast_le (α:=ℝ) |>.mp
    rw [Nat.cast_add]
    exact le_trans (by linarith only [ceil,ca,pi]) (Nat.le_ceil _)
  · linarith only [mul_le_mul_of_nonneg_left ceil pc.le,cb,pr]

end
end Crease.Entropy.Breadth.Cover
