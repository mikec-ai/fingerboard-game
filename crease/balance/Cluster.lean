import Avoid

/-! A modular progression-free seed may be replaced by a pair of digits
two units apart at each seed position. The factor seven absorbs the two
digits' residuals and the closed-cell tolerance. -/
namespace Crease.Balance

def modularFree (m : Mask) : Prop :=
  ∀ i j k : Fin m.K, (m.digit i).val + (m.digit k).val ≡
    (m.digit j).val + (m.digit j).val [MOD m.M] → i = j ∧ j = k

def cluster (m : Mask) : Mask where
  M := 7*m.M
  K := m.K*2
  base := by have := m.base; omega
  nonempty := Nat.mul_pos m.nonempty (by decide)
  digit := by
    let d : Fin m.K × Fin 2 → Fin (7*m.M) :=
      fun t => ⟨7 * (m.digit t.1).val + 2*t.2.val, by omega⟩
    have inj : Function.Injective d := by
      intro a b h
      have eq := congrArg Fin.val h
      dsimp only [d] at eq
      exact Prod.ext (m.digit.injective (Fin.ext (by omega))) (Fin.ext (by omega))
    exact ⟨d ∘ finProdFinEquiv.symm,inj.comp finProdFinEquiv.symm.injective⟩

/-- The first cluster already gives a mixed triple of closed-cell
endpoints. A test requiring single-level separation would reject it. -/
theorem clustered_pair (m : Mask) :
    ∃ i j : Fin (cluster m).K, ((cluster m).digit i).val + 2 = ((cluster m).digit j).val := by
  let i : Fin m.K := ⟨0,m.nonempty⟩
  refine ⟨finProdFinEquiv (i, (0:Fin 2)), finProdFinEquiv (i, (1:Fin 2)), ?_⟩
  simp [cluster]

/-- The low bits contribute at most four to the defect. Together with the
allowed error two this cannot hide a nonzero multiple of seven. -/
private theorem equal_high {a b c i j k x y z s p q r : ℕ}
    (hi : i < 2) (hj : j < 2) (hk : k < 2)
    (ex : x + 7*p = 7*a + 2*i + s)
    (ey : y + 7*q = 7*b + 2*j + s)
    (ez : z + 7*r = 7*c + 2*k + s)
    (h : labelNear x y z) :
    a + c + (q + q) = b + b + (p + r) := by
  unfold labelNear at h
  omega

private theorem separated_pair {a b i j x y s p q n : ℕ}
    (hi : i < 2) (hj : j < 2)
    (hx : x < 7*n)
    (ex : x + 7*p = 7*a + 2*i + s)
    (ey : y + 7*q = 7*b + 2*j + s) :
    x + 2 ≤ y + 7*n ∧ x + 1 ≠ y := by
  omega

private theorem collapsed {x y z : ℕ}
    (hxy : x + 1 ≠ y) (hyx : y + 1 ≠ x)
    (hyz : y + 1 ≠ z) (hzy : z + 1 ≠ y)
    (h : labelNear x y z) (pair : x = y ∨ y = z ∨ x = z) :
    endpointPattern x y z := by
  unfold labelNear at h
  unfold endpointPattern
  omega

/-- For every shift the only mixed near triples repeat the middle cell
and use up the closed-cell error budget. -/
theorem cluster_safe (m : Mask) (h : modularFree m) : delayedSafe (cluster m) := by
  intro s
  change Fin (7*m.M) at s
  let seed (i : Fin (m.K*2)) := (m.digit i.divNat).val
  let bit (i : Fin (m.K*2)) := i.modNat.val
  let raw (i : Fin (m.K*2)) := 7 * seed i + 2 * bit i + s.val
  let r (i : Fin (m.K*2)) := raw i % (7*m.M)
  let q (i : Fin (m.K*2)) := raw i / (7*m.M)
  have b (i : Fin (m.K*2)) : bit i < 2 := i.modNat.isLt
  have hm : 0 < 7*m.M := Nat.mul_pos (by decide) (lt_of_lt_of_le (by decide) m.base)
  have lift (i) : r i + 7*(m.M * q i) = 7 * seed i + 2 * bit i + s.val := by
    rw [← Nat.mul_assoc]
    exact Nat.mod_add_div _ _
  have sep (i j) : r i + 2 ≤ r j + 7*m.M ∧ r i + 1 ≠ r j :=
    separated_pair (b i) (b j) (Nat.mod_lt _ hm) (lift i) (lift j)
  change (∀ i j, r i + 2 ≤ r j + 7*m.M) ∧
    ∀ i j k, labelNear (r i) (r j) (r k) → endpointPattern (r i) (r j) (r k)
  refine ⟨fun i j => (sep i j).1, ?_⟩
  intro i j k near
  -- Reducing the lifted relation kills the three whole-period carries.
  have eq := equal_high (b i) (b j) (b k) (lift i) (lift j) (lift k) near
  rw [← Nat.mul_add, ← Nat.mul_add] at eq
  have he := congrArg (· % m.M) eq
  simp only [Nat.add_mul_mod_self_left] at he
  obtain ⟨e₁,e₂⟩ := h i.divNat j.divNat k.divNat he
  have same₁ : seed i = seed j := congrArg (fun t => (m.digit t).val) e₁
  have same₂ : seed j = seed k := congrArg (fun t => (m.digit t).val) e₂
  refine collapsed (sep i j).2 (sep j i).2 (sep j k).2 (sep k j).2 near ?_
  -- Three digits in the same two-point cluster force a repeated digit.
  have pigeon : bit i = bit j ∨ bit j = bit k ∨ bit i = bit k := by
    have := b i
    have := b j
    have := b k
    omega
  rcases pigeon with he|he|he
  · left
    simp only [r,raw,same₁,he]
  · right
    left
    simp only [r,raw,same₂,he]
  · right
    right
    simp only [r,raw,same₁,same₂,he]

#print axioms clustered_pair
#print axioms cluster_safe
end Crease.Balance
