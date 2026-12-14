import Tower

/-! Double a finite alphabet by placing a translated copy far enough
away that every mixed triple has one gap much larger than the other. -/
namespace Crease.Balance

def bridgeWidth (d : ℕ) : ℕ := (4*d+9)/3

def spanSize : ℕ → ℕ
  | 0 => 0
  | n+1 => 2*spanSize n + bridgeWidth (spanSize n)

def lineRule {N : ℕ} (f : Fin N ↪ ℕ) (d : ℕ) : Prop :=
  (∀ i, f i ≤ d) ∧
  (∀ i j, f i < f j → f i + 3 ≤ f j) ∧
  ∀ i j k, f i < f j → f j < f k →
    4*(f j - f i)+7 ≤ 3*(f k - f j) ∨ 4*(f k - f j)+7 ≤ 3*(f j - f i)

theorem bridge_space (d : ℕ) : 3 ≤ bridgeWidth d ∧ 4*d + 7 ≤ 3 * bridgeWidth d := by
  unfold bridgeWidth
  omega

theorem double_line {N d : ℕ} (f : Fin N ↪ ℕ) (h : lineRule f d) :
    ∃ g : Fin (N*2) ↪ ℕ, lineRule g (2*d + bridgeWidth d) := by
  let place (i : Fin N × Fin 2) :=
    if i.2.val = 0 then f i.1 else f i.1 + d + bridgeWidth d
  have space := bridge_space d
  have inj : Function.Injective place := by
    intro i j eq
    have hi := h.1 i.1
    have hj := h.1 j.1
    refine Prod.ext (f.injective ?_) (Fin.ext ?_) <;>
      unfold place at eq <;> split_ifs at eq <;> omega
  let g : Fin (N*2) ↪ ℕ :=
    ⟨place ∘ finProdFinEquiv.symm, inj.comp finProdFinEquiv.symm.injective⟩
  have span (i : Fin N × Fin 2) : place i ≤ 2*d + bridgeWidth d := by
    have hi := h.1 i.1
    unfold place
    split <;> omega
  have pair (i j : Fin N × Fin 2) :
      place i < place j → place i + 3 ≤ place j := by
    have hi := h.1 i.1
    have hj := h.1 j.1
    have step := h.2.1 i.1 j.1
    unfold place
    split_ifs <;> omega
  have triple (i j k : Fin N × Fin 2) :
      place i < place j → place j < place k →
      4*(place j - place i)+7 ≤ 3*(place k - place j) ∨
      4*(place k - place j)+7 ≤ 3*(place j - place i) := by
    have hi := h.1 i.1
    have hj := h.1 j.1
    have hk := h.1 k.1
    have step := h.2.2 i.1 j.1 k.1
    unfold place
    split_ifs <;> omega
  exact ⟨g,fun i => span (finProdFinEquiv.symm i),
    fun i j => pair (finProdFinEquiv.symm i) (finProdFinEquiv.symm j),
    fun i j k => triple (finProdFinEquiv.symm i) (finProdFinEquiv.symm j)
      (finProdFinEquiv.symm k)⟩

theorem doubling (n : ℕ) : ∃ f : Fin (2^n) ↪ ℕ, lineRule f (spanSize n) := by
  induction n with
  | zero =>
    let f : Fin 1 ↪ ℕ := ⟨fun _ => 0, fun _ _ _ => Subsingleton.elim _ _⟩
    exact ⟨f,fun _ => le_rfl, fun _ _ h => False.elim ((lt_irrefl _) h),
      fun _ _ _ h => False.elim ((lt_irrefl _) h)⟩
  | succ n ih =>
    obtain ⟨f,hf⟩ := ih
    rw [pow_succ, spanSize]
    exact double_line f hf

#print axioms doubling
end Crease.Balance
