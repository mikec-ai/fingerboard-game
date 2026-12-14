import Correction
import BlockArm

/-!
Combine symmetric selection with both orientations of the fan. The first
radii still represent both requested endpoints. Only the final midpoint
descent needs the extra offset to park uncontrolled copies in earlier
columns. No thinning of the original fan or one-sided sampling is needed.
-/
namespace Crease.Entropy.Block
open AllPacket Crease.Credits Crease.Credits.Peaks

variable {a A R : Int} {k N x b : Nat} {up : Bool} {xs hs ys : List Nat} {rs : List Int}

private theorem exact_sites (xs hs : List Nat) (b : Nat) (rs : List Int)
    (labels : ∀ z, requested 0 rs (Pairs.copies xs hs) z ↔ ∃ i ∈ ys, z = 0+6*i) :
    let ds := hs.map fun g : Nat => (3:Int)*g
    Labels (refined (6*b+ds.sum) rs ds) b xs ys := by
  intro ds z
  have e : (∃ i ∈ ys, z = 6*i) ↔ ∃ i ∈ ys, z = 0+6*i := by simp
  rw [e,← labels]
  constructor
  · rintro ⟨y,hy,r,hr,q|q⟩ <;> obtain ⟨u,hu,eq⟩ := (cube_sublist hs _ _).mp q <;>
      refine ⟨_,(Pairs.mem_copies _).mpr ⟨y,hy,u,hu,rfl⟩,r,hr,?_⟩ <;>
      unfold delta at eq <;> unfold pair <;> omega
  · rintro ⟨c,hc,r,hr,q⟩
    obtain ⟨y,hy,u,hu,rfl⟩ := (Pairs.mem_copies _).mp hc
    refine ⟨y,hy,r,hr,?_⟩
    rcases q with q|q
    · left
      exact (cube_sublist hs _ _).mpr ⟨u,hu,by unfold delta;omega⟩
    · right
      exact (cube_sublist hs _ _).mpr ⟨u,hu,by unfold delta;omega⟩

private theorem setup_step {fee : Nat} {C : Sites} (hk : 0 < k) (hA : 3*(k:Int) ≤ A)
    (inc : Fan.Increasing up (x::xs)) (start : (x::xs).getLast? = some b)
    (sep : separated (Fan.offset up b x) (hs.map fun g : Nat => (3:Int)*g))
    (p : Base a A k N fee C ((hs.map fun g : Nat => (3:Int)*g).sum + Fan.offset up b x))
    (labels : Labels (centers C (hs.map fun g : Nat => (3:Int)*g)) b (x::xs) ys) :
    Writes a A k N ys (fee+hs.length+(x::xs).length) := by
  have ht : 0 ≤ Fan.offset up b x := by cases up <;> simp [Fan.offset] <;> omega
  have q := p.binary (by omega) ht sep (by
    intro d hd
    obtain ⟨z,_,rfl⟩ := List.mem_map.mp hd
    omega)
  rw [List.length_map] at q
  exact q.fan hk hA inc start labels
theorem lane (hk : 0 < k) (hA : 3*(k:Int) ≤ A) (inc : Fan.Increasing up (x::xs))
    (start : (x::xs).getLast? = some b)
    (sep : separated (Fan.offset up b x) (hs.map fun g : Nat => (3:Int)*g))
    (width : (hs.map fun g : Nat => (3:Int)*g).sum + Fan.offset up b x < R)
    (six : R % 6 = 0) (space : spaced R rs)
    (lo : 0 ≤ 6*(b:Int) - lastRadius R rs - Fan.offset up b x)
    (hi : 6*(b:Int) + 6*hs.sum + lastRadius R rs + Fan.offset up b x ≤ 6*((N:Int)-1))
    (labels : ∀ z, requested 0 (R::rs) (Pairs.copies (x::xs) hs) z ↔ ∃ i ∈ ys, z = 0+6*i) :
    Writes a A k N ys (1+(R::rs).length+hs.length+(x::xs).length) := by
  let ds := hs.map fun g : Nat => (3:Int)*g
  have ht : 0 ≤ Fan.offset up b x := by cases up <;> simp [Fan.offset] <;> omega
  have dn := sum_nonneg ht sep
  have h := radial (a:=a) (k:=k) (N:=N) (H:=6*b+ds.sum) (A:=A) (by omega)
    (by omega) width six space (by unfold room ds; rw [Pairs.scaled_sum];omega)
  apply setup_step hk hA inc start sep h
  rw [refined_eq]
  exact exact_sites (x::xs) hs b (R::rs) labels

theorem sparse_lane (hk : 0 < k) (hA : 3*(k:Int) ≤ A) (inc : Fan.Increasing up (x::xs))
    (start : (x::xs).getLast? = some b)
    (sep : separated (Fan.offset up b x) (hs.map fun g : Nat => (3:Int)*g))
    (lo : 0 ≤ 6*(b:Int) - Fan.offset up b x)
    (hi : 6*(b:Int) + 6*hs.sum + Fan.offset up b x ≤ 6*((N:Int)-1)) :
    Writes a A k N (Pairs.copies (x::xs) hs) (1+hs.length+(x::xs).length) := by
  let ds := hs.map fun g : Nat => (3:Int)*g
  have ht : 0 ≤ Fan.offset up b x := by cases up <;> simp [Fan.offset] <;> omega
  have dn := sum_nonneg ht sep
  have h := root (a:=a) (k:=k) (N:=N) (H:=6*b+ds.sum) (A:=A) (T:=ds.sum+Fan.offset up b x)
    (by omega) (by unfold ds;omega) (by unfold room ds;rw [Pairs.scaled_sum];omega)
  apply setup_step hk hA inc start sep h
  rw [cube_eq]
  have labels : ∀ z, requested 0 [0] (Pairs.copies (x::xs) hs) z ↔
      ∃ i ∈ Pairs.copies (x::xs) hs, z = 0+6*i := by simp [requested,pair]
  simpa [Labels,refined,ds] using exact_sites (x::xs) hs b [0] labels

#print axioms lane
#print axioms sparse_lane
end Crease.Entropy.Block
