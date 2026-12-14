import Price

/-!
Choose the binary depth, then the number of hits. Keep the rational tilt
as a numerator and denominator. The same bounded maximum lemma works for
a sparse lane without a tilt.
-/
namespace Crease.Credits.Depth

variable {P J N a m d j s : Nat}

def Fits (P J N a m d j : Nat) : Prop :=
  (256*J^6*(J*(a+m)+N)^j)^(2^d) ≤ 2^P*((J*m)^j)^(2^d)

instance : Decidable (Fits P J N a m d j) := by unfold Fits; infer_instance

private theorem last (p : Nat → Prop) [DecidablePred p] {lo hi : Nat}
    (hl : lo ≤ hi) (init : p lo) :
    ∃ e, lo ≤ e ∧ e ≤ hi ∧ p e ∧ ∀ f, e < f → f ≤ hi → ¬ p f := by
  induction hi with
  | zero => exact ⟨lo,Nat.le_refl _,hl,init,fun _ _ _ => by omega⟩
  | succ hi ih =>
    by_cases ok : p (hi+1)
    · exact ⟨hi+1,hl,Nat.le_refl _,ok,fun _ _ _ => by omega⟩
    have ne : lo ≠ hi+1 := fun eq => ok (eq ▸ init)
    obtain ⟨e,l,h,yes,no⟩ := ih (by omega)
    refine ⟨e,l,by omega,yes,?_⟩
    intro f low high
    by_cases top : f = hi+1
    · exact top ▸ ok
    · exact no f low (by omega)

private theorem depth {x y : Nat} (hy : 0 < y) (twice : 2*y ≤ x)
    (ceiling : P ≤ 2^s) (start : x ≤ 2^P*y) :
    ∃ d, d ≤ s ∧ x^(2^d) ≤ 2^P*y^(2^d) ∧ 2^P*y^(2^(d+1)) < x^(2^(d+1)) := by
  have cost : 2^P < 2^(2^(s+1)) := by
    have strict : P+1 ≤ 2^(s+1) := by
      have := Nat.two_pow_pos s
      rw [Nat.pow_succ]
      omega
    have step : 2^P < 2^(P+1) := by
      have := Nat.two_pow_pos P
      rw [Nat.pow_succ]
      omega
    exact Nat.lt_of_lt_of_le step (Nat.pow_le_pow_right (by decide) strict)
  have cap : 2^P*y^(2^(s+1)) < x^(2^(s+1)) := by
    calc
      _ < 2^(2^(s+1))*y^(2^(s+1)) := Nat.mul_lt_mul_of_pos_right cost (Nat.pow_pos hy)
      _ = (2*y)^(2^(s+1)) := (Nat.mul_pow _ _ _).symm
      _ ≤ _ := Nat.pow_le_pow_left twice _
  obtain ⟨d,_,bound,fit,no⟩ :=
    last (fun d => x^(2^d) ≤ 2^P*y^(2^d)) (Nat.zero_le s) (by simpa using start)
  refine ⟨d,bound,fit,?_⟩
  by_cases top : d = s
  · exact top ▸ cap
  · exact Nat.not_le.mp (no (d+1) (by omega) (by omega))

theorem initial (bound : a+m ≤ N) (many : N ≤ J*m)
    (room : 8 + 6*J + (J+1)*J ≤ P) : Fits P J N a m 0 J := by
  have j2 : J ≤ 2^J := Nat.le_of_lt Nat.lt_two_pow_self
  have fee : 256*J^6 ≤ 2^(8+6*J) := by
    rw [Nat.pow_add, Nat.mul_comm 6 J,Nat.pow_mul]
    exact Nat.mul_le_mul_left (2^8) (Nat.pow_le_pow_left j2 6)
  have ratio : J*(a+m)+N ≤ 2^(J+1)*(J*m) := by
    have one := Nat.two_pow_pos J
    calc
      _ ≤ J*N+N := Nat.add_le_add (Nat.mul_le_mul_left _ bound) (Nat.le_refl _)
      _ = (J+1)*N := (Nat.succ_mul _ _).symm
      _ ≤ _ := Nat.mul_le_mul (by rw [Nat.pow_succ]; omega) many
  unfold Fits
  rw [Nat.pow_zero,Nat.pow_one,Nat.pow_one]
  calc
    _ ≤ 2^(8+6*J)*(2^(J+1)*(J*m))^J := Nat.mul_le_mul fee (Nat.pow_le_pow_left ratio _)
    _ = 2^(8+6*J+(J+1)*J)*(J*m)^J := by rw [Nat.mul_pow,←Nat.mul_assoc,←Nat.pow_mul,←Nat.pow_add]
    _ ≤ _ := Nat.mul_le_mul_right _ (Nat.pow_le_pow_right (by decide) room)

theorem dense (hJ : 2 ≤ J) (hm : 0 < m) (ceiling : P ≤ 2^s)
    (start : Fits P J N a m 0 J) :
    ∃ d j, d ≤ s ∧ J ≤ j ∧ j < 2*J ∧ Fits P J N a m d j ∧
      Price.Maximal P J N a m d j := by
  have jp : 0 < J := by omega
  have yp : 0 < (J*m)^J := Nat.pow_pos (Nat.mul_pos jp hm)
  have twice : 2*(J*m)^J ≤ 256*J^6*(J*(a+m)+N)^J := by
    have := Nat.pow_pos (n:=6) jp
    have large := Nat.mul_le_mul_left J (Nat.le_add_left m a)
    exact Nat.mul_le_mul (by omega) (Nat.pow_le_pow_left (by omega) _)
  unfold Fits at start
  rw [Nat.pow_zero,Nat.pow_one,Nat.pow_one] at start
  obtain ⟨d,bound,fit,no⟩ := depth yp twice ceiling start
  obtain ⟨j,lo,hi,ok,nxt⟩ := last (Fits P J N a m d) (show J ≤ 2*J-1 by omega) fit
  refine ⟨d,j,bound,lo,by omega,ok,?_⟩
  unfold Price.Maximal
  dsimp only
  split
  · exact Nat.not_le.mp (nxt (j+1) (by omega) (by omega))
  · exact no

theorem sparse (hJ : 2 ≤ J) (hm : 0 < m) (ceiling : P ≤ 2^s)
    (few : m*J ≤ N) (start : N ≤ 2^P*m) :
    ∃ d, d ≤ s ∧ N^(2^d) ≤ 2^P*m^(2^d) ∧ 2^P*m^(2^(d+1)) < N^(2^(d+1)) := by
  have := Nat.mul_le_mul_left m hJ
  exact depth hm (by omega) ceiling start

/-- A depth-one fit excludes the zero-depth branch and forces at least
one pairing. This supplies the first-window guard for a sparse lane. -/
theorem sparse_pos (hJ : 2 ≤ J) (hm : 0 < m) (ceiling : P ≤ 2^s)
    (few : m*J ≤ N) (start : N^2 ≤ 2^P*m^2) :
    ∃ d, 0 < d ∧ d ≤ s ∧ N^(2^d) ≤ 2^P*m^(2^d) ∧
      2^P*m^(2^(d+1)) < N^(2^(d+1)) := by
  have room : m ≤ N := Nat.le_trans (Nat.le_mul_of_pos_right _ (by omega)) few
  have first : N ≤ 2^P*m := by
    apply Nat.le_of_mul_le_mul_right _ hm
    rw [Nat.mul_assoc,←Nat.pow_two]
    exact Nat.le_trans (by rw [Nat.pow_two]; exact Nat.mul_le_mul_left _ room) start
  obtain ⟨d,cap,yes,no⟩ := sparse hJ hm ceiling few first
  refine ⟨d,?_,cap,yes,no⟩
  cases d with
  | zero => exact (Nat.not_le.mpr no start).elim
  | succ => exact Nat.succ_pos _

#print axioms initial
#print axioms dense
#print axioms sparse_pos

end Crease.Credits.Depth
