import Parameters

/-! Arbitrarily many labels can share the same radix and margins. -/
namespace Spectral

private theorem multiple {d A : ℤ} (h : d ≠ 0) (lo : -A ≤ d) (hi : d ≤ A) :
    d ∣ (A.toNat.factorial : ℤ) :=
  Int.natAbs_dvd.mp (Int.natCast_dvd_natCast.mpr (Nat.dvd_factorial (by omega) (by omega)))

/-- Add a common multiple to the old labels, then adjoin that multiple. -/
theorem offsets (n : ℕ) : ∃ (A : ℤ) (f : ℕ → ℤ), 1 ≤ A ∧
    (∀ i, i < n → 1 ≤ f i ∧ f i ≤ A) ∧
    ∀ i j, i < n → j < n → i ≠ j → f i ≠ f j ∧ (f i - f j) ∣ f j := by
  induction n with
  | zero => exact ⟨1,fun _ => 1,by decide,by intros; omega,by intros; omega⟩
  | succ n ih =>
    obtain ⟨A,f,hA,hf,h⟩ := ih
    let H := (A.toNat.factorial : ℤ)
    have hp : 1 ≤ H := by have := Nat.factorial_pos A.toNat; unfold H; omega
    let g : ℕ → ℤ := fun i => Nat.casesOn i H (fun j => H + f j)
    refine ⟨H+A, g, by omega, ?_, ?_⟩
    · intro i hi
      cases i with
      | zero => change 1 ≤ H ∧ H ≤ H+A; omega
      | succ i => change 1 ≤ H+f i ∧ H+f i ≤ H+A; have := hf i (by omega); omega
    intro i j hi hj hij
    cases i <;> cases j
    · contradiction
    · rename_i j
      have := hf j (by omega)
      change H ≠ H+f j ∧ (H-(H+f j)) ∣ H+f j
      rw [show H-(H+f j) = -(f j) by omega]
      exact ⟨by omega, Int.neg_dvd.mpr (Int.dvd_add (multiple (by omega) (by omega)
        (by omega)) (dvd_refl _))⟩
    · rename_i i
      have := hf i (by omega)
      change H+f i ≠ H ∧ (H+f i-H) ∣ H
      exact ⟨by omega, multiple (by omega) (by omega) (by omega)⟩
    · rename_i i j
      have := hf i (by omega)
      have := hf j (by omega)
      obtain ⟨hne, hd⟩ := h i j (by omega) (by omega) (by omega)
      change H+f i ≠ H+f j ∧ (H+f i-(H+f j)) ∣ H+f j
      rw [add_sub_add_left_eq_sub]
      exact ⟨by omega, Int.dvd_add (multiple (by omega) (by omega) (by omega)) hd⟩

/-- Every distinct ordered pair drawn from this one alphabet is admissible.
The lower bound R on the radix root q is arbitrary. -/
theorem alphabet (n : ℕ) (S R : ℤ) (hs : 1024 ≤ S) :
    ∃ (q B A : ℤ) (f : ℕ → ℤ), R < q ∧
    ∀ i j, i < n → j < n → i ≠ j →
      ∃ L : Level, L.q = q ∧ L.B = B ∧ L.A = A ∧ L.S = S ∧ L.a = f i ∧ L.b = f j := by
  obtain ⟨U,g,hU,hg,h⟩ := offsets n
  let A := S*U
  let f := fun i => S*g i
  let H := (A.toNat.factorial : ℤ)
  let L := S*((A+1)*(A+1))
  let T := max (max L R) 1
  let q := H*T+1
  let B := (64*q+S-1)/S
  have hp : 1 ≤ H := by have := Nat.factorial_pos A.toNat; unfold H; omega
  have ht : L ≤ T ∧ R ≤ T ∧ 1 ≤ T := by unfold T; omega
  have hq : T < q := by unfold q; nlinarith
  have bounds (i) (hi : i < n) : 1 ≤ f i ∧ f i ≤ A := by
    have := hg i hi
    unfold f A
    constructor <;> nlinarith
  have guard : 64*q ≤ S*B ∧ S*B < 64*q + S := by
    have := Int.ediv_add_emod (64*q+S-1) S
    have := Int.emod_lt_of_pos (64*q+S-1) (by omega : 0 < S)
    have := Int.emod_nonneg (64*q+S-1) (by omega : S ≠ 0)
    unfold B
    omega
  refine ⟨q,B,A,f,by omega,?_⟩
  intro i j hi hj hij
  obtain ⟨hne,hd⟩ := h i j hi hj hij
  have sep : f i-f j ≤ -S ∨ S ≤ f i-f j := by
    unfold f
    rcases lt_or_gt_of_ne hne with hlt|hgt
    · left; have : g i + 1 ≤ g j := (by omega); nlinarith
    · right; have : g j + 1 ≤ g i := (by omega); nlinarith
  have off : (f i-f j) ∣ f j := by
    unfold f
    rw [← mul_sub]
    exact Int.mul_dvd_mul (dvd_refl _) hd
  have cong : (f i-f j) ∣ q-1 := by
    have := bounds i hi
    have := bounds j hj
    have div : (f i-f j) ∣ H := multiple (by omega) (by omega) (by omega)
    rw [show q-1 = H*T by unfold q; omega]
    exact dvd_mul_of_dvd_left div T
  exact ⟨⟨q,B,S,A,f i,f j,hs,ht.1.trans_lt hq,guard,bounds i hi,bounds j hj,sep,
    off,cong⟩,rfl,rfl,rfl,rfl,rfl,rfl⟩

end Spectral
