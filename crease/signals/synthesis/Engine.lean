import Code

/-! Abstract synthesis. Separate the engine writing bits from the fixed
block decoder. The count applies to *any* fixed postprocessing map. -/
namespace Crease.Engine
open Crease.Credits Crease.Reset Crease.Lossy Crease.Code

/-- A device which can store a length-m bit string for a price.
No machine instructions or geometry are assumed in the two laws. -/
abbrev Device := Word → Nat → Prop

def Universal (W : Device) :=
  ∀ e : Nat, 2 ≤ e → ∃ M : Nat, ∀ z : Word, M ≤ z.length →
    ∃ t, W z t ∧ e*z.length.log2*t ≤ (e+1)*z.length

def Small (W : Device) :=
  ∀ m t : Nat, ∃ os : List Word, os.length ≤ Lower.count m t ∧
    ∀ z : Word, z.length = m → ∀ j, W z j → j ≤ t → z ∈ os

def strict : Device := fun z t => ∃ p : Program, Certified z.length p ∧
    Complete z.length p (Lower.decode z) ∧ cost p = t

theorem strict_universal : Universal strict := by
  intro e he
  refine ⟨sufficient e,?_⟩
  intro z big
  obtain ⟨p,ok,done,fee⟩ := (sharp e he _ big).1 (Lower.decode z)
  exact ⟨_,⟨p,ok,done,rfl⟩,fee⟩

theorem strict_small : Small strict := by
  intro m t
  refine ⟨Lower.outputs (Lower.machine m) m t (flat,blank),?_,?_⟩
  · rw [Lower.outputs_length]; exact Nat.le_refl _
  intro z eq j ok bound
  obtain ⟨p,good,done,rfl⟩ := ok
  subst m
  exact Lower.covered (Lower.printed_of_complete rfl good done bound)

variable {m t n r g v u d k e a b : Nat} {W : Device}

def available (W : Device) (m : Nat) (f : Word → Word) (x : Word) (r t : Nat) :=
  ∃ z : Word, z.length=m ∧ (f z).length=x.length ∧ distance x (f z) ≤ r ∧ W z t

/-- Same decoder for every x. It can be computationally unbounded. -/
theorem finite_bound (small : Small W) (f : Word → Word)
    {xs : List Word} (nd : xs.Nodup)
    (ok : ∀ x ∈ xs, x.length=n ∧ ∃ j, available W m f x r j ∧ j ≤ t) :
    xs.length ≤ Lower.count m t * volume n r := by
  obtain ⟨os,sz,inc⟩ := small m t
  refine Nat.le_trans (Lower.size nd ?_) (Nat.le_trans
    (cover_size (os.map f) n r) (Nat.mul_le_mul_right _ (by simpa using sz)))
  intro x hx
  obtain ⟨lx,j,⟨z,lz,ly,h,can⟩,price⟩ := ok x hx
  refine List.mem_flatMap.mpr ⟨f z,List.mem_map.mpr ⟨z,inc z lz j can price,rfl⟩,?_⟩
  rw [grow,if_pos (ly.trans lx)]
  exact inside ly.symm h

theorem log_gap (pos : 0 < m) (bound : n ≤ k*m) :
    n.log2 ≤ m.log2+k := by
  by_cases h : n=0
  · simp [h]
  have hm : m < 2^(m.log2+1) := (Nat.log2_lt (by omega)).mp (by omega)
  have lt : n < 2^(m.log2+k+1) := by
    rw [show m.log2+k+1 = k+(m.log2+1) by omega,Nat.pow_add]
    exact Nat.lt_of_le_of_lt bound (Nat.mul_lt_mul_of_lt_of_lt Nat.lt_two_pow_self hm)
  exact Nat.le_of_lt_succ ((Nat.log2_lt h).mpr lt)

theorem compare_cost (he : 0 < e) (hu : u ≤ v)
    (hn : (4*e+2)*k ≤ n)
    (big : (4*e+1)*k ≤ m.log2)
    (bits : v*m ≤ u*n + v*k) (size : n ≤ k*m)
    (pos : 0 < m)
    (fee : 4*e*m.log2*t ≤ (4*e+1)*m) :
    e*v*n.log2*t ≤ (e*u+v)*n := by
  have extra : 4*e*k*t ≤ m := by
    apply Nat.le_of_mul_le_mul_left _ (show 0 < 4*e+1 by omega)
    calc
      _ = 4*e*((4*e+1)*k)*t := by ac_rfl
      _ ≤ 4*e*m.log2*t := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ big)
      _ ≤ _ := fee
  have lift : 4*e*n.log2*t ≤ (4*e+2)*m := by
    have h := Nat.mul_le_mul_right t (Nat.mul_le_mul_left (4*e) (log_gap pos size))
    rw [Nat.mul_add,Nat.add_mul] at h
    rw [Nat.add_mul] at fee ⊢
    omega
  have budget := Nat.mul_le_mul_left v hn
  have bn : (4*e+2)*(v*k) ≤ v*n := by simpa only [Nat.mul_left_comm (4*e+2) v] using budget
  apply Nat.le_of_mul_le_mul_left _ (show 0 < 4 by decide)
  calc
    _ = v*(4*e*n.log2*t) := by ac_rfl
    _ ≤ v*((4*e+2)*m) := Nat.mul_le_mul_left _ lift
    _ = (4*e+2)*(v*m) := by ac_rfl
    _ ≤ (4*e+2)*(u*n + v*k) := Nat.mul_le_mul_left _ bits
    _ ≤ _ := by
      rw [Nat.mul_add (4*e+2),Nat.add_mul (4*e),Nat.add_mul (e*u),Nat.mul_add 4,
          Nat.mul_assoc 4 e (u*n),← Nat.mul_assoc e u n]
      have := Nat.mul_le_mul_right n hu
      omega

/-- A fixed code on k bits with radius r, header width d, and any exact
synthesis engine lift to an all-length rate bound. No adjustable per-word
readout is permitted. -/
theorem fixed_upper (all : Universal W) (he : 0 < e) (hu : u ≤ v)
    (hk : 0 < k) (hd : 0 < d) (small : d ≤ k)
    (price : v*d ≤ u*k) (err : b*r ≤ a*k)
    {C : List Word} (short : C.length ≤ 2^d) (lens : ∀ y ∈ C, y.length=k)
    (cov : ∀ x : Word, x.length=k → ∃ y ∈ C, distance x y ≤ r) :
    ∃ n₀ : Nat, ∀ n : Nat, n₀ ≤ n →
      let M := (n/k)*d + n%k
      0 < M ∧ M ≤ n ∧
      ∀ x : Word, x.length=n → ∃ t : Nat, ∃ z : Word,
        z.length=M ∧ W z t ∧ e*v*n.log2*t ≤ (e*u+v)*n ∧
        (unpack C d (n/k) z).length=n ∧
        b*distance x (unpack C d (n/k) z) ≤ a*n := by
  obtain ⟨cut,hcut⟩ := all (4*e) (by omega)
  let B := cut+2^((4*e+1)*k)
  refine ⟨B*k+(4*e+2)*k, ?_⟩
  intro n hn
  let j := n/k
  let s := n%k
  let M := j*d+s
  have split : n=j*k+s := by unfold j s; rw [Nat.mul_comm]; exact (Nat.div_add_mod n k).symm
  have hs : s < k := Nat.mod_lt _ hk
  have jm : j ≤ M := Nat.le_trans (Nat.le_mul_of_pos_right _ hd) (Nat.le_add_right _ _)
  have large : B ≤ M := Nat.le_trans ((Nat.le_div_iff_mul_le hk).mpr (by omega)) jm
  have room : cut ≤ M := Nat.le_trans (Nat.le_add_right _ _) large
  have pow : 2^((4*e+1)*k) ≤ M := Nat.le_trans (Nat.le_add_left _ _) large
  have pos : 0 < M := Nat.lt_of_lt_of_le (Nat.two_pow_pos _) pow
  have mx : M ≤ n := by rw [split]; exact Nat.add_le_add_right (Nat.mul_le_mul_left _ small) _
  have span : n ≤ k*M := by
    rw [split,Nat.mul_comm j k,show M=j*d+s by rfl,Nat.mul_add]
    exact Nat.add_le_add (Nat.mul_le_mul_left _ (Nat.le_mul_of_pos_right _ hd))
      (Nat.le_mul_of_pos_left _ hk)
  have bits : v*M ≤ u*n+v*k := by
    rw [split,show M=j*d+s by rfl,Nat.mul_add]
    apply Nat.add_le_add _ (Nat.mul_le_mul_left _ (Nat.le_of_lt hs))
    rw [Nat.mul_left_comm v j]
    exact Nat.le_trans (Nat.mul_le_mul_left _ price)
      (by rw [Nat.mul_left_comm j u]; exact Nat.mul_le_mul_left _ (Nat.le_add_right _ _))
  refine ⟨pos,mx,?_⟩
  intro x len
  obtain ⟨z,sz,out,near⟩ := Code.reduce (straight k j s) short lens cov (len.trans split)
  obtain ⟨t,can,fee⟩ := hcut z (by rw [sz]; exact room)
  rw [sz] at fee
  refine ⟨t,z,sz,can,compare_cost he hu (by omega)
    ((Nat.le_log2 (by omega : M ≠ 0)).mpr pow) bits span pos fee,out.trans split.symm,?_⟩
  apply Nat.le_trans (Nat.mul_le_mul_left b near)
  rw [Nat.mul_left_comm b j]
  exact Nat.le_trans (Nat.mul_le_mul_left _ err)
    (by rw [Nat.mul_left_comm j a]; exact Nat.mul_le_mul_left _ (by omega))

#print axioms strict_universal
#print axioms strict_small
#print axioms finite_bound
#print axioms fixed_upper
end Crease.Engine
