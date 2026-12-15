import QuadraticAlphabet
import ReceiverPad

/-! Alternating radix positions turn any reduced rational slope other
than 0 or ±1 into a separated alphabet, including composite radices. -/
namespace Crease.Balance
noncomputable section

/-- Insert a zero between each two base-B digits, low digit first. -/
def radixWord (B : ℕ) : ℕ → ℕ → ℕ
  | 0, _ => 0
  | n+1, x => x % B + B^2 * radixWord B n (x/B)

theorem radixWord_lt {B : ℕ} (hB : 0 < B) (n x : ℕ) :
    radixWord B n x < (B^n)^2 := by
  induction n generalizing x with
  | zero => simp [radixWord]
  | succ n ih =>
    rw [radixWord, pow_succ' B n, mul_pow]
    have lower := (Nat.mod_lt x hB).trans_le (show B ≤ B^2 by
      rw [sq]; exact Nat.le_mul_of_pos_left _ hB)
    have step := Nat.mul_le_mul_left (B^2) (Nat.succ_le_of_lt (ih (x/B)))
    rw [Nat.mul_succ] at step
    omega

private theorem radix_step {u v : ℤ} (hv : 0 < v.natAbs)
    (hc : v.natAbs.Coprime u.natAbs) (a b c : ℤ)
    (ha : a.natAbs < v.natAbs) (hb : b.natAbs < v.natAbs)
    (eq : u*a + v*b + v^2*c = 0) : a = 0 ∧ b = 0 ∧ c = 0 := by
  have vn := Int.natAbs_pos.mp hv
  have vd : v ∣ u*a := ⟨-b-v*c, by linarith⟩
  have va := Int.natAbs_dvd_natAbs.mpr vd
  rw [Int.natAbs_mul] at va
  have az := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs
    (Int.natAbs_dvd_natAbs.mp (hc.dvd_of_dvd_mul_left va)) ha
  rw [az,mul_zero,zero_add] at eq
  have vb : v ∣ b := ⟨-c, mul_left_cancel₀ vn (by linarith)⟩
  have bz := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs vb hb
  rw [bz,mul_zero,zero_add] at eq
  exact ⟨az,bz,(mul_eq_zero.mp eq).resolve_left (pow_ne_zero _ vn)⟩

def WordDecode (u v : ℤ) (B : ℕ) : Prop :=
  ∀ (n x y z w : ℕ), x < B^n → y < B^n → z < B^n → w < B^n →
    u * ((radixWord B n x:ℤ) - radixWord B n y) +
    v * ((radixWord B n z:ℤ) - radixWord B n w) = 0 → x = y ∧ z = w

theorem radix_decode (u v : ℤ) (B : ℕ) (hB : 0 < B)
    (hv : v.natAbs = B) (hc : B.Coprime u.natAbs) : WordDecode u v B := by
  have hv' : (B:ℤ)^2 = v^2 := by rw [← hv, Int.natAbs_sq]
  have small (x y : ℕ) : ((↑(x%B):ℤ) - ↑(y%B)).natAbs < v.natAbs := by
    rw [hv]
    have := Nat.mod_lt x hB
    have := Nat.mod_lt y hB
    omega
  have recombine {x y : ℕ} (e : (↑(x%B):ℤ) - ↑(y%B) = 0) (d : x/B = y/B) : x = y := by
    have md : x%B = y%B := by exact_mod_cast sub_eq_zero.mp e
    have := Nat.mod_add_div x B
    rw [md,d,Nat.mod_add_div] at this
    exact this.symm
  intro n
  induction n with
  | zero =>
    intro x y z w hx hy hz hw _
    simp only [pow_zero] at *
    omega
  | succ n ih =>
    intro x y z w hx hy hz hw eq
    rw [pow_succ] at hx hy hz hw
    have smaller := ih (x/B) (y/B) (z/B) (w/B)
      ((Nat.div_lt_iff_lt_mul hB).mpr hx) ((Nat.div_lt_iff_lt_mul hB).mpr hy)
      ((Nat.div_lt_iff_lt_mul hB).mpr hz) ((Nat.div_lt_iff_lt_mul hB).mpr hw)
    have h := radix_step (u:=u) (v:=v) (hv.symm ▸ hB) (hv.symm ▸ hc) _ _
      (u*((radixWord B n (x/B):ℤ)-radixWord B n (y/B)) +
       v*((radixWord B n (z/B):ℤ)-radixWord B n (w/B))) (small x y) (small z w)
    simp only [radixWord, Nat.cast_add, Nat.cast_mul, Nat.cast_pow, hv'] at eq
    obtain ⟨e,f,tail⟩ := h (by linarith only [eq])
    exact ⟨recombine e (smaller tail).1, recombine f (smaller tail).2⟩

theorem reduced_radix (p : ℤ) (q : ℕ) (hp : p ≠ 0) (hq : 0 < q)
    (hdiff : p.natAbs ≠ q) (hc : Nat.Coprime p.natAbs q) :
    ∃ B : ℕ, 2 ≤ B ∧ WordDecode q p B := by
  have hp' := Int.natAbs_pos.mpr hp
  by_cases big : 2 ≤ p.natAbs
  · exact ⟨p.natAbs,big,radix_decode q p p.natAbs hp' rfl (by simpa)⟩
  refine ⟨q, by omega, ?_⟩
  intro n x y z w hx hy hz hw eq
  exact (radix_decode p q q hq (Int.natAbs_natCast q) hc.symm n z w x y hz hw hx hy
    (by rwa [add_comm])).symm

/-- Multiply each integer symbol by the denominator once. Since the readouts
are integers after this multiplication, injectivity gives unit separation. -/
theorem radix_alphabet (p : ℤ) (q B n : ℕ) (hq : 0 < q) (hB : 0 < B)
    (decode : WordDecode q p B) :
    ∃ b : Fin (B^n) ↪ Fin (4*q*(B^n)^2), UnitSeparated ![(1:ℝ),(p:ℝ)/q] b := by
  have size (i : ℕ) : q * radixWord B n i < 4*q*(B^n)^2 := by
    exact (Nat.mul_lt_mul_of_pos_left (radixWord_lt hB n i) hq).trans_le
      (Nat.mul_le_mul_right _ (Nat.le_mul_of_pos_left q (by decide)))
  let b : Fin (B^n) ↪ Fin (4*q*(B^n)^2) :=
    ⟨fun i => ⟨q * radixWord B n i.val,size _⟩, by
      intro i j eq
      have e : radixWord B n i.val = radixWord B n j.val :=
        Nat.mul_left_cancel hq (congrArg Fin.val eq)
      exact Fin.ext (decode n i.val j.val i.val i.val i.isLt j.isLt i.isLt i.isLt
        (by simp [e])).1⟩
  refine ⟨b, ?_⟩
  intro x y ne
  let a (i : Fin 2) : ℤ := (radixWord B n (x i).val:ℤ) - radixWord B n (y i).val
  have hn : (q:ℤ)*a 0 + p*a 1 ≠ 0 := by
    intro eq
    have pairs := decode n _ _ _ _ (x 0).isLt (y 0).isLt (x 1).isLt (y 1).isLt eq
    apply ne
    funext i
    fin_cases i
    · exact Fin.ext pairs.1
    · exact Fin.ext pairs.2
  have bound : (1:ℝ) ≤ |(q:ℝ)*(a 0:ℝ) + (p:ℝ)*a 1| := by exact_mod_cast Int.one_le_abs hn
  refine bound.trans_eq ?_
  congr 1
  simp [Fin.sum_univ_two, a, b]
  have qr : (q:ℝ) ≠ 0 := by positivity
  field_simp
  ring

theorem rational_alphabet (p : ℤ) (q : ℕ) (hp : p ≠ 0) (hq : 0 < q)
    (hdiff : p.natAbs ≠ q) (hc : Nat.Coprime p.natAbs q)
    (d : ℝ) (_hd : 0 < d) (hd' : d < 1/2) (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated ![(1:ℝ),(p:ℝ)/q] b) ∧
      ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^((1:ℝ)/2) := by
  obtain ⟨B,hB,decode⟩ := reduced_radix p q hp hq hdiff hc
  have pos : 0 < B := by omega
  obtain ⟨n,_,growth⟩ := sqrt_growth d hd' (R*q) (Nat.mul_pos hR hq)
  have sufficient := Nat.lt_two_pow_self.le.trans (Nat.pow_le_pow_left hB n)
  refine ⟨4*q*(B^n)^2,B^n,by positivity,by positivity,
    radix_alphabet p q B n hq pos decode,?_,?_⟩
  · rw [show R*(4*q*(B^n)^2) = R*q*(4*(B^n)^2) by ring]
    exact growth _ sufficient
  · rw [← Real.sqrt_eq_rpow]
    apply Real.le_sqrt_of_sq_le
    exact_mod_cast (Nat.le_mul_of_pos_left ((B^n)^2) (by positivity : 0 < 4*q)).trans
      (Nat.le_mul_of_pos_left _ hR)

theorem rat_alphabet (t : ℚ) (ht : t ≠ 0) (hp : t ≠ 1) (hm : t ≠ -1)
    (d : ℝ) (hd : 0 < d) (hd' : d < 1/2) (R : ℕ) (hR : 0 < R) :
    ∃ N K : ℕ, 0 < N ∧ 0 < K ∧ (∃ b : Fin K ↪ Fin N, UnitSeparated ![(1:ℝ),(t:ℝ)] b) ∧
      ((R*N:ℕ):ℝ)^d < K ∧ (K:ℝ) ≤ ((R*N:ℕ):ℝ)^((1:ℝ)/2) := by
  have ne : t.num.natAbs ≠ t.den := by
    intro eq
    have ha : |t.num| = (t.den:ℤ) := by rw [Int.abs_eq_natAbs, eq]
    have hden : (t.den:ℚ) ≠ 0 := by exact_mod_cast t.den_nz
    have red := t.num_div_den
    rcases (abs_eq (Int.natCast_nonneg _)).mp ha with e|e
    · rw [e, Int.cast_natCast, div_self hden] at red
      exact hp red.symm
    · rw [e, Int.cast_neg, Int.cast_natCast, neg_div, div_self hden] at red
      exact hm red.symm
  rw [Rat.cast_def]
  exact rational_alphabet t.num t.den (mt Rat.num_eq_zero.mp ht) t.den_pos ne t.reduced d hd hd' R hR

/-- Exact integer decoding at a rational slope cannot beat square-root
growth. Signs change only the starting point of the output interval. -/
theorem rational_count (p : ℤ) (q : ℕ) (hq : 0 < q)
    {N K : ℕ} (b : Fin K ↪ Fin N)
    (inj : Function.Injective (fun x : Fin 2 → Fin K =>
      ((b (x 0)).val:ℝ) + (p:ℝ)/q * (b (x 1)).val)) :
    K^2 ≤ 1 + (q+p.natAbs)*(N-1) := by
  let width := N-1
  let start := min p 0 * (width:ℤ)
  let out (x : Fin 2 → Fin K) := (q:ℤ)*(b (x 0)).val + p*(b (x 1)).val - start
  have bounds (x : Fin 2 → Fin K) :
      0 ≤ out x ∧ out x ≤ ((q:ℤ)+p.natAbs)*width := by
    have entry (i : Fin 2) : ((b (x i)).val:ℤ) ≤ width := by
      have := (b (x i)).isLt
      unfold width
      omega
    have lo (i : Fin 2) : (0:ℤ) ≤ (b (x i)).val := by positivity
    have qu := mul_le_mul_of_nonneg_left (entry 0) (Int.natCast_nonneg q)
    have ql := mul_nonneg (Int.natCast_nonneg q) (lo 0)
    unfold out start
    rw [Int.natCast_natAbs]
    rcases le_total p 0 with hp | hp
    · rw [min_eq_left hp, abs_of_nonpos hp]
      constructor <;> linarith only [qu, ql, mul_nonpos_of_nonpos_of_nonneg hp (lo 1),
        mul_le_mul_of_nonpos_left (entry 1) hp]
    · rw [min_eq_right hp, abs_of_nonneg hp]
      constructor <;> linarith only [qu, ql, mul_nonneg hp (lo 1),
        mul_le_mul_of_nonneg_left (entry 1) hp]
  let f (x : Fin 2 → Fin K) : Fin (1 + (q+p.natAbs)*width) :=
    ⟨(out x).toNat, (Int.toNat_lt (bounds x).1).mpr (by
      have upper := (bounds x).2
      push_cast at upper ⊢
      omega)⟩
  have fi : Function.Injective f := by
    intro x y eq
    have e : (out x).toNat = (out y).toNat := congrArg Fin.val eq
    have z := congrArg (fun n : ℕ => (n:ℤ)) e
    dsimp only at z
    rw [Int.toNat_of_nonneg (bounds x).1, Int.toNat_of_nonneg (bounds y).1] at z
    unfold out at z
    have out_eq : (q:ℝ)*(b (x 0)).val + (p:ℝ)*(b (x 1)).val =
        (q:ℝ)*(b (y 0)).val + (p:ℝ)*(b (y 1)).val := by exact_mod_cast sub_left_inj.mp z
    apply inj
    dsimp
    have qr : (q:ℝ) ≠ 0 := by positivity
    field_simp
    linarith only [out_eq]
  simpa only [Fintype.card_fun, Fintype.card_fin] using Fintype.card_le_of_injective f fi
#print axioms rational_count
#print axioms radix_decode
#print axioms reduced_radix
#print axioms radix_alphabet
#print axioms rational_alphabet
#print axioms rat_alphabet
end
end Crease.Balance
