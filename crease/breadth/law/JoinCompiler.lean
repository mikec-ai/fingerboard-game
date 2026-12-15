import JoinVocabulary

/-!
Greedy packing with all preprocessing charged, including dictionary joins.
Neither stationarity nor any probabilistic assumption is needed.
-/
namespace Crease.Law.Join
noncomputable section

variable {A : Finset Word} {price : Word → Nat}
variable {B W L k n : Nat} {p z : Pool} {x : Word}

private theorem fill (z : Pool) (bound : ∀ w ∈ A, price w ≤ W)
    (size : W ≤ L) (valid : ∀ w ∈ z, w ∈ A)
    (avail : ∀ u : Pool, u ≠ [] → (∀ w ∈ u, w ∈ A) → fee price u ≤ L → u.flatten ∈ p) :
    ∃ u t : Pool, (∀ w ∈ u, w ∈ A) ∧ fee price u ≤ L ∧
      t ⊆ p ∧ u.flatten ++ t.flatten = z.flatten ∧
      fee price u + t.length * (L-W) ≤ fee price z ∧
      (u = [] → z = []) := by
  induction z with
  | nil => exact ⟨[],[],by simp,by simp,by simp,rfl,by simp,id⟩
  | cons w z ih =>
    obtain ⟨u,t,h1,h2,h3,h4,h5,_⟩ := ih (fun v hv => valid v (List.mem_cons_of_mem _ hv))
    have hw := valid w (by simp)
    have pbound := bound w hw
    by_cases ok : price w + fee price u ≤ L
    · refine ⟨w::u,t,?_,by simpa using ok,h3,?_,?_,by simp⟩
      · intro v a
        rcases List.mem_cons.mp a with rfl|b
        · exact hw
        · exact h1 v b
      · simp only [List.flatten_cons,List.append_assoc,h4]
      · simp only [fee_cons]; omega
    · have un : u ≠ [] := by rintro rfl; rw [fee_nil] at ok; omega
      have chosen := avail u un h1 h2
      refine ⟨[w],u.flatten::t,by simpa,by simp; omega,?_,by simp [h4],?_,by simp⟩
      · intro v a
        rcases List.mem_cons.mp a with rfl|b
        · exact chosen
        · exact h3 b
      · simp only [fee_cons,fee_nil,List.length_cons,Nat.succ_mul]; omega

private def singles (u : Word) := u.map fun b => [b]

private theorem atom (lib : Library B n p) (u : Word) : singles u ⊆ p := by
  intro v h
  obtain ⟨b,_,rfl⟩ := List.mem_map.mp h
  exact lib.lit b

private theorem singles_flatten (u : Word) : (singles u).flatten = u := by
  induction u <;> simp_all [singles]

theorem compiler (z : Pool) (a b : Word)
    (valid : ∀ w ∈ z, w ∈ A) (live : z ≠ [])
    (bounded : ∀ w ∈ A, price w ≤ W)
    (kraft : ∑ w ∈ A, 2^(W-price w) ≤ 2^W)
    (rate : ∀ w ∈ A, 1 ≤ price w ∧ 0 < w.length ∧ w.length ≤ k ∧ L*wt w ≤ price w*B)
    (pos : W < L) :
    Prints B (a.length + b.length + (L+1)*2^L*(L*k) + fee price z / (L-W))
      (a ++ z.flatten ++ b) := by
  obtain ⟨n,p,lib,spent,avail⟩ := book bounded kraft rate (by omega)
  obtain ⟨u,t,h1,h2,h3,h4,h5,hu⟩ := fill z bounded pos.le valid avail
  have mem := avail _ (fun e => live (hu e)) h1 h2
  have includes : u.flatten::t ⊆ p := by
    intro w hw
    rcases List.mem_cons.mp hw with rfl|h
    · exact mem
    · exact h3 h
  have pack : t.length ≤ fee price z / (L-W) :=
    (Nat.le_div_iff_mul_le (by omega)).mpr (by omega)
  let r := singles a ++ (u.flatten::t) ++ singles b
  have out : r.flatten = a ++ z.flatten ++ b := by
    simp only [r,List.flatten_append,List.flatten_cons,h4,singles_flatten]
  rw [← out]
  refine compile lib r (List.append_subset.mpr
    ⟨List.append_subset.mpr ⟨atom lib a,includes⟩,atom lib b⟩) ?_ ?_
  · simp [r]
  · simp only [r,List.length_append,List.length_cons,singles,List.length_map]
    omega

#print axioms compiler

end
end Crease.Law.Join
