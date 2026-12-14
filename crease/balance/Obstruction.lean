import Adjacent

/-! Every failed delayed-safety test yields a compatible endpoint witness.
For three distinct parent cells the three shifts can be chosen independently.
For a repeated parent, adjacency must be handled before choosing shifts. -/
namespace Crease.Balance

/-- The three endpoint bits realize all five possible near defects. -/
private theorem repair {u v w : ℕ} (near : labelNear u v w) :
    ∃ b c d : ℕ, b ≤ 1 ∧ c ≤ 1 ∧ d ≤ 1 ∧ (u+b) + (w+d) = 2*(v+c) := by
  unfold labelNear at near
  rcases lt_trichotomy (u+w) (2*v) with h | h | h
  · by_cases h₁ : u+w+1 = 2*v
    · exact ⟨1,0,0,by omega⟩
    · exact ⟨1,0,1,by omega⟩
  · exact ⟨0,0,0,by omega⟩
  · by_cases h₁ : u+w = 2*v+1
    · exact ⟨1,1,0,by omega⟩
    · exact ⟨0,1,0,by omega⟩

theorem obstruction_of_not_safe (m : Mask) (h : ¬delayedSafe m) : obstructed m := by
  by_contra bad
  apply h
  intro s
  change (∀ i j, residue m s i + 2 ≤ residue m s j + m.M) ∧
    ∀ i j k, labelNear (residue m s i) (residue m s j) (residue m s k) →
      endpointPattern (residue m s i) (residue m s j) (residue m s k)
  constructor
  · intro i j
    have hi := residue_lt m s i
    by_contra fail
    exact bad (wrap_obstruction m s i j (by omega) (by omega))
  intro i j k near
  by_contra fail
  have far (p q : Fin m.K) : residue m s p + 1 ≠ residue m s q ∧
      residue m s q + 1 ≠ residue m s p :=
    ⟨fun e => bad (adjacent_obstruction m s p q e),
     fun e => bad (adjacent_obstruction m s q p e)⟩
  obtain ⟨b,c,d,hb,hc,hd,eq⟩ := repair near
  -- If two labels coincided, the third would have to be adjacent,
  -- or the triple would satisfy the boundary exception.
  have distinct : residue m s i ≠ residue m s j ∧ residue m s j ≠ residue m s k ∧
      residue m s i + b ≠ residue m s k + d ∧ residue m s i ≠ residue m s k := by
    have ij := far i j
    have jk := far j k
    have ik := far i k
    unfold labelNear at near
    unfold endpointPattern at fail
    omega
  obtain ⟨hij,hjk,ne,hik⟩ := distinct
  have ji : j ≠ i := fun e => hij (congrArg (residue m s) e.symm)
  have ki : k ≠ i := fun e => hik (congrArg (residue m s) e.symm)
  have kj : k ≠ j := fun e => hjk (congrArg (residue m s) e.symm)
  obtain ⟨u,hu⟩ := allows_shift m b hb
  obtain ⟨v,hv⟩ := allows_shift m c hc
  obtain ⟨w,hw⟩ := allows_shift m d hd
  let g (p : Fin m.K) := if p = i then u else if p = j then v else w
  exact bad ⟨s,g,i,j,k,b,c,d,by simpa [g] using hu,by simpa [g,ji] using hv,
    by simpa [g,ki,kj] using hw,eq,ne⟩

#print axioms obstruction_of_not_safe
end Crease.Balance
