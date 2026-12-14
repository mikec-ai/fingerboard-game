import Contracts20
import Class20

/-!
Compose the physical offers for a lane. Each class receives the signs
of its own block. Other classes can use the same area for spill. The
outer sweep is responsible for those columns and for the two margins.
-/
namespace Crease.Entropy
open Credits Credits.Colors

theorem offer_lane {n e W k L N C : Nat} {a A : Int} {target : Int → Bool}
    {labels : List (Word k)} {ℓ : Word k → Nat} {w : Nat → Word k}
    (code : Code k W labels ℓ) (reads : Reads a A k N target w)
    (slice : Slice n e W k L N C a A target) :
    Offer n (e*L^2*2^W) (laneFee e W k L N labels.length
      (total (List.range N) (fun i => ℓ (w i)))) target (AtLane a A k N C) (Junk a A k) := by
  obtain ⟨xs,size,valid,cover,price⟩ :=
    classes N C W w ℓ labels code.distinct code.covers code.kraft
  let fee := fun (v : Word k × (Nat → Option Bool)) =>
    L*(e+5)*(count v.2 N true*(ℓ v.1+1)*2^W+N*2^(W-ℓ v.1)) + e*2^W*k*N
  have item : ∀ v ∈ xs, Offer n (e*L^2*2^W) (fee v) target
      (AtClass a A k N v.2) (Junk a A k) := by
    rintro ⟨b,f⟩ h
    obtain ⟨inside,empty,minority,labels⟩ := valid b f h
    let bit := fun j : Nat => if h : j-1 < k then b ⟨j-1,h⟩ else false
    apply slice f bit (ℓ b) (code.width b) inside empty minority
    intro i hi active j lo hj
    rw [reads i hi j lo hj, labels i hi active]
    simp [bit,show j-1 < k by omega]
  have batch := Offer.sum xs fee (fun v => AtClass a A k N v.2) item
  apply batch.trim _ (fun _ => id)
  · unfold fee laneFee
    rw [tplus,tmul,tconst]
    exact Nat.add_le_add (Nat.mul_le_mul_left _ price) (Nat.mul_le_mul_right _ size)
  · rintro z ⟨i,⟨left,right⟩,position⟩
    obtain ⟨b,f,mem,hit⟩ := cover i left right
    exact ⟨(b,f),mem,i,⟨by omega,hit⟩,position⟩

#print axioms offer_lane
end Crease.Entropy
