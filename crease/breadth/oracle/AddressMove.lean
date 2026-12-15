import GateWidth

/-! A wire renaming preserves a missing-readout guarantee only if we
track the action of each individual toggle. Total functional equivalence
alone does not imply such a guarantee. -/
namespace Crease.Law.Oracle.Address
open Crease.Law.Gate Gate.Version Finset
noncomputable section
open scoped Classical

variable {W U A D : Type} [DecidableEq W] [Fintype W]

theorem same_weight [Fintype A] [Fintype D] (e : A ≃ D)
    (f : A → Bool) (g : D → Bool) (eq : ∀ x, f x = g (e x)) :
    weight f = weight g := by
  unfold weight
  exact card_equiv e (fun x => by simp [eq x])

private theorem move_readout (m : W → U) (inj : Function.Injective m)
    (p : List (Ctrl W)) :
    ∃ r : List (Ctrl U), r.length = p.length ∧
      (∀ x y, Link univ m x y → ∀ z, toggles x p z = toggles y r z) ∧
      ∀ c ∈ r, ∃ a ∈ p, ∀ x y, Link univ m x y → a.eval x = c.eval y := by
  induction p with
  | nil => exact ⟨[],rfl,fun _ _ _ _ => rfl,by simp⟩
  | cons a p ih =>
    obtain ⟨r,len,eq,all⟩ := ih
    obtain ⟨d,action,_⟩ := move_control (s := univ) inj.injOn a (subset_univ _)
    refine ⟨d::r,by simp [len],?_,?_⟩
    · intro x y link z
      simp only [toggles,eq x y link,action x y link]
    · intro c mem
      rcases List.mem_cons.mp mem with h|h
      · subst c; exact ⟨a,List.mem_cons_self,action⟩
      · obtain ⟨b,bp,ok⟩ := all c h
        exact ⟨b,List.mem_cons_of_mem _ bp,ok⟩

variable [DecidableEq U] [Fintype A] [Fintype D]

theorem relocate (m : W → U) (inj : Function.Injective m) (e : A ≃ D)
    (x : A → W → Bool) (y : D → U → Bool) (eq : ∀ a i, x a i = y (e a) (m i))
    (g : Circuit W) (B : ℕ) (cap : Capped g x B) :
    ∃ r : Circuit U, r.cost = g.cost ∧ Capped r y B ∧ ∀ a, table r y (e a) = table g x a := by
  obtain ⟨p,len,prep⟩ := move_prep (s := univ) inj.injOn g.prep (subset_univ _)
  obtain ⟨q,num,reads,action⟩ := move_readout m inj g.readout
  have same (a : A) : Link univ m (run g.prep (x a)) (run p (y (e a))) :=
    prep _ _ (fun i _ => eq a i)
  refine ⟨⟨p,q⟩,by simp [Circuit.cost,len,num],?_,fun a => (reads _ _ (same a) false).symm⟩
  rw [omission_iff] at cap ⊢
  intro c mem
  obtain ⟨b,hb,hit⟩ := action c mem
  exact (same_weight e (fun a => b.eval (run g.prep (x a)))
    (fun a => c.eval (run p (y a))) (fun a => hit _ _ (same a))).ge.trans (cap b hb)

#print axioms relocate
end
end Crease.Law.Oracle.Address
