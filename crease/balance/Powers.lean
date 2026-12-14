import Doubling

/-! Lexicographic products of linear masks. Each lower block contributes
an error bounded by L−1. In the three-block case the reserve 7L pays
for all seven copies of this error and leaves the required seven. -/
namespace Crease.Balance

theorem line_product {K M N L : ℕ} (hm : 0 < M) (hl : 0 < L)
    {f : Fin K ↪ ℕ} (hf : lineRule f (M-1)) {g : Fin N ↪ ℕ} (hg : lineRule g (L-1)) :
    ∃ h : Fin (K*N) ↪ ℕ, lineRule h (M*L-1) := by
  let value (i : Fin K × Fin N) := f i.1 * L + g i.2
  have high (i j : Fin K × Fin N) (lt : f i.1 < f j.1) :
      f i.1 * L + 3*L ≤ f j.1 * L := by
    rw [← Nat.add_mul]
    exact Nat.mul_le_mul_right L (hf.2.1 _ _ lt)
  have ordered (i j : Fin K × Fin N) (h : value i ≤ value j) : f i.1 ≤ f j.1 := by
    by_contra! lt
    have push := high j i lt
    have small := hg.1 j.2
    unfold value at h
    omega
  have inj : Function.Injective value := by
    intro i j h
    have top := le_antisymm (ordered i j h.le) (ordered j i h.ge)
    unfold value at h
    rw [top] at h
    exact Prod.ext (f.injective top) (g.injective (Nat.add_left_cancel h))
  let h : Fin (K*N) ↪ ℕ :=
    ⟨value ∘ finProdFinEquiv.symm, inj.comp finProdFinEquiv.symm.injective⟩
  have span (i : Fin K × Fin N) : value i ≤ M*L-1 := by
    have upper : (f i.1 + 1) * L ≤ M*L :=
      Nat.mul_le_mul_right L (by have := hf.1 i.1; omega)
    rw [Nat.succ_mul] at upper
    have small := hg.1 i.2
    unfold value
    omega
  have pair (i j : Fin K × Fin N) (lt : value i < value j) :
      value i + 3 ≤ value j := by
    have h := ordered i j lt.le
    unfold value at *
    rcases lt_or_eq_of_le h with h|h
    · have push := high i j h
      have small := hg.1 i.2
      omega
    · rw [h] at lt ⊢
      have low := hg.2.1 i.2 j.2 (by omega)
      omega
  have triple (i j k : Fin K × Fin N) (ij : value i < value j) (jk : value j < value k) :
      4*(value j - value i)+7 ≤ 3*(value k - value j) ∨
      4*(value k - value j)+7 ≤ 3*(value j - value i) := by
    have h₁ := ordered i j ij.le
    have h₂ := ordered j k jk.le
    have bi := hg.1 i.2
    have bj := hg.1 j.2
    have bk := hg.1 k.2
    unfold value at ij jk ⊢
    rcases lt_or_eq_of_le h₁ with h₁ | h₁ <;> rcases lt_or_eq_of_le h₂ with h₂ | h₂
    · rcases hf.2.2 _ _ _ h₁ h₂ with big|big
      · left
        have cost := Nat.mul_le_mul_right L big
        rw [Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc 3, Nat.sub_mul, Nat.sub_mul] at cost
        omega
      · right
        have cost := Nat.mul_le_mul_right L big
        rw [Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc 3, Nat.sub_mul, Nat.sub_mul] at cost
        omega
    · right
      rw [h₂] at ij jk ⊢
      have push := high i j h₁
      rw [h₂] at push
      omega
    · left
      rw [h₁] at ij ⊢
      have push := high j k h₂
      omega
    · rw [h₁,h₂] at ij ⊢
      rw [h₂] at jk
      have low := hg.2.2 i.2 j.2 k.2 (by omega) (by omega)
      simpa only [Nat.add_sub_add_left] using low
  exact ⟨h,fun i => span (finProdFinEquiv.symm i),
    fun i j => pair (finProdFinEquiv.symm i) (finProdFinEquiv.symm j),
    fun i j k => triple (finProdFinEquiv.symm i) (finProdFinEquiv.symm j)
      (finProdFinEquiv.symm k)⟩

theorem line_power {K M : ℕ} (hm : 2 ≤ M) {f : Fin K ↪ ℕ}
    (h : lineRule f (M-1)) (n : ℕ) :
    ∃ g : Fin (K^n) ↪ ℕ, lineRule g (M^n-1) := by
  have hp : 0 < M := by omega
  induction n with
  | zero =>
    rw [pow_zero,pow_zero]
    let g : Fin 1 ↪ ℕ := ⟨fun _ => 0, fun _ _ _ => Subsingleton.elim _ _⟩
    exact ⟨g,fun _ => le_rfl, fun _ _ h => False.elim ((lt_irrefl _) h),
      fun _ _ _ h => False.elim ((lt_irrefl _) h)⟩
  | succ n ih =>
    obtain ⟨g,hg⟩ := ih
    rw [pow_succ',pow_succ']
    exact line_product hp (pow_pos hp n) h hg

#print axioms line_product
#print axioms line_power
end Crease.Balance
