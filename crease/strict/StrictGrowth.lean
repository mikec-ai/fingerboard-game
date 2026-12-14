import StrictMarks

/-!
# Growth of a correct suffix off one shifted grid

Let H be one plus the count of all off-grid sites touched by the suffix.
One additional strict phase yields S·max(0,H'−10H)² ≤ 6H(n+1).
The theorem covers uniform signs and both pleats.
-/
namespace Crease.Strict
open Reset Lattice Transfer Universal Universal.Window
variable {r s S A B D H J F K : Int} {t : Turn} {ts : List Turn} {n : Nat}
  {goal : Goal} {ps pre : Program} {old : Memory}

theorem bound (p : 0<S) (ha : 0≤A) (hb : 0≤B)
    (free : Clear flat (t::ts)) (safe : Allowed n (t::ts)) (legal : Legal n ps)
    (align : Parity goal) (done : Correct n goal ps (phase (t::ts)).ink old)
    (r : Int) :
    rate S A B * (2*((sites n).countP (fresh t.h r S ps (phase (t::ts)).ink):Int)) ≤
    charge S A B * (2*(((sites n).countP (outside r S ps):Int)+1)) +
    2*B*B*((n:Int)+1) := by
  have cpos : 0≤charge S A B := by
    have := nonneg p ha hb
    have extra := Int.mul_nonneg (Int.le_of_lt p) (sq A)
    unfold charge
    rw [Int.mul_assoc S A A]; omega
  have paint := paint_of_suffix align safe done r S
  by_cases same : Grid r S (2*t.h-r)
  · have zero : (sites n).countP (fresh t.h r S ps (phase (t::ts)).ink) = 0 := by
      apply List.countP_eq_zero.mpr
      intro i _ new
      simp only [fresh,kept,marked,Bool.and_eq_true,Bool.not_eq_true',Option.isSome_iff_ne_none] at new
      obtain ⟨⟨ink,clean⟩,offGrid⟩ := new
      apply (on_grid.mpr ?_) offGrid
      cases e : (phase (t::ts)).ink i with
      | none => contradiction
      | some v =>
        have g := paint i v (by simp [clean]) e
        split at g
        · obtain ⟨x,hx⟩ := same
          obtain ⟨y,hy⟩ := g
          exact ⟨x+y,by rw [Int.mul_add]; omega⟩
        · exact g
    rw [zero,Int.natCast_zero,Int.mul_zero,Int.mul_zero]
    exact Int.add_nonneg (Int.mul_nonneg cpos (by omega))
      (Int.mul_nonneg (by rw [Int.mul_assoc]; have := sq B; omega) (by omega))
  · have pooled := pool (a:=0) (b:=(n:Int)+1) p ha hb (sites_unique n) (by omega) free
      (fun i u v => mem_sites.mpr (by omega)) align same paint
    rw [entire,entire,Int.sub_zero] at pooled
    have left := half align safe done r S
    have right := cut_count t.h r S (safe_outside legal r S)
    refine Int.le_trans (Int.mul_le_mul_of_nonneg_left ?_ (nonneg p ha hb))
      (Int.le_trans pooled (Int.add_le_add_right (Int.mul_le_mul_of_nonneg_left ?_ cpos) _))
    · omega
    · omega

/-- Optimize the common weights at the end. The scale 6H keeps the
choice integral and prevents any rounding losses at small sizes. -/
theorem optimize (p : 0<S) (h : 0<H) (d : 0≤D) (grow : J≤2*H+F)
    (all : ∀ A B : Int, 0≤A → 0≤B →
      rate S A B * (2*F) ≤ charge S A B * (2*H) + 2*B*B*D) :
    S * max 0 (J-10*H) * max 0 (J-10*H) ≤ 6*H*D := by
  by_cases small : J≤10*H
  · rw [show max 0 (J-10*H)=0 by omega, Int.mul_zero]
    exact Int.mul_nonneg (by omega) d
  let a := J-10*H
  have pos : 0≤a := by unfold a; omega
  rw [show max 0 (J-10*H)=a by unfold a; omega]
  have u := all a (6*H) pos (by omega)
  let R := rate S a (6*H)
  let P := S*a*a
  have split : R*(2*(a+8*H)) ≤ charge S a (6*H) * (2*H) + 2*(6*H)*(6*H)*D :=
    Int.le_trans (Int.mul_le_mul_of_nonneg_left (by unfold a; omega) (nonneg p pos (by omega))) u
  have cancel : charge S a (6*H)*(2*H) = 12*(H*P)+16*(R*H) := by
    change (6*P+8*R)*(2*H) = _
    rw [Int.add_mul,show (12:Int)=6*2 by decide,show (16:Int)=8*2 by decide]
    congr 1 <;> ac_rfl
  have first : R*(2*a) = 24*(H*P) := by
    unfold R rate P
    rw [show (24:Int)=2*6*2 by decide]
    ac_rfl
  have second : R*(2*(8*H)) = 16*(R*H) := by
    rw [show (16:Int)=2*8 by decide]; ac_rfl
  have width : 2*(6*H)*(6*H)*D = 12*(H*(6*H*D)) := by
    rw [show (12:Int)=2*6 by decide]; ac_rfl
  rw [Int.mul_add 2,Int.mul_add R,first,second,cancel,width] at split
  change P ≤ 6*H*D
  apply Int.le_of_mul_le_mul_left _ h
  omega

def support (n : Nat) (r S : Int) (ps : Program) : Int :=
  ((sites n).countP (outside r S ps):Int)+1

theorem phase_growth (p : 0<S) (r : Int) (free : Clear flat ts)
    (safe : Allowed n ts) (legal : Legal n ps)
    (align : Parity goal) (done : Correct n goal ps (phase ts).ink old) :
    let H := support n r S ps
    let J := support n r S (ts::ps)
    S * max 0 (J-10*H) * max 0 (J-10*H) ≤ 6*H*((n:Int)+1) := by
  cases ts with
  | nil =>
    have same : support n r S ([]::ps) = support n r S ps := rfl
    have pos : 0 < support n r S ps := by unfold support; omega
    dsimp only
    rw [same,show max 0 (support n r S ps-10*support n r S ps)=0 by omega]
    rw [Int.mul_zero]
    exact Int.mul_nonneg (by omega) (by omega)
  | cons t ts =>
    refine optimize (F:=((sites n).countP (fresh t.h r S ps (phase (t::ts)).ink):Int))
      p (by unfold support; omega) (by omega) ?_
      (fun _ _ ha hb => bound p ha hb free safe legal align done r)
    have u := growth legal t ts r S
    unfold support; omega

/-- The suffix and the preceding phase are selected from the actual
program. No externally supplied certificate of previous support occurs. -/
theorem strict_growth (p : 0<S) (r : Int)
    (legal : Legal n (pre++ts::ps)) (clear : ContactFree (pre++ts::ps))
    (align : Parity goal)
    (done : ∀ i : Int, 1≤i → i≤(n:Int) → play (pre++ts::ps) old i = some (goal i)) :
    let H := support n r S ps
    let J := support n r S (ts::ps)
    S * max 0 (J-10*H) * max 0 (J-10*H) ≤ 6*H*((n:Int)+1) := by
  have app (a b : Program) (u : Memory) : play (a++b) u = play b (play a u) := by
    induction a generalizing u with
    | nil => rfl
    | cons x a ih => exact ih _
  rw [app,play] at done
  exact phase_growth p r (clear _ (by simp)) (legal _ (by simp))
    (fun v h => legal v (by simp [h])) align (old:=play pre old) done

#print axioms bound
#print axioms optimize
#print axioms phase_growth
#print axioms strict_growth
end Crease.Strict
