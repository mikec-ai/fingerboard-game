import Reset

/-!
# Infinite line, every layer at the hinge, REVERSE-unfold

In the reverse-unfold model any number of the most recent folds may be rewound
for free, and folding continues from the state reached.  A run of folds and
single rewinds that starts and ends flat is a balanced bracket sequence, so it
is a forest.  We encode it as a binary tree:

    step t inner next  =  fold t;  do `inner` on top of that fold;  rewind t;  do `next`.

(A run that stops while still folded is completed by free rewinds.  Rewinding
several folds at once is several single rewinds.)  The cost is the number of
`step` nodes, that is, the number of folds; rewinds are free.  A complete
unfold is the special case in which every `inner` is a chain (`chain` below).

The pairing lemma survives: while the first fold of a top-level step is in
place, material points `c - a` and `c + a` coincide, so every later write, at
whatever depth and after whatever rewinds, hits twins together with opposite
signs, and the last write at a site is also the last write at its twin.  A
site may now be written many times, so the proof tracks the set `W` of sites
written since the first fold instead of the "bent stays bent" argument.
-/

namespace Crease.Reverse
open Crease.Reset

inductive Plan where
  | done : Plan
  | step (t : Turn) (inner next : Plan) : Plan

def costP : Plan → Nat
  | .done => 0
  | .step _ inner next => 1 + costP inner + costP next

/-- Signs after executing a plan from shape `p` (the shape is restored). -/
def exec : Shape → Signs → Plan → Signs
  | _, σ, .done => σ
  | p, σ, .step t inner next => exec p (exec (fold p t) (write p t σ) inner) next

def LegalP (n : Nat) : Shape → Plan → Prop
  | _, .done => True
  | p, .step t inner next => Legal n p t ∧ LegalP n (fold p t) inner ∧ LegalP n p next

/-- Sites writable by a plan started where at most `2^i` sites share a position. -/
def capP : Nat → Plan → Nat
  | _, .done => 0
  | i, .step _ inner next => 2^i + capP (i+1) inner + capP i next

theorem capP_le : ∀ (pl : Plan) (i : Nat), capP i pl + 2^i ≤ 2^(i + costP pl) := by
  intro pl
  induction pl with
  | done => intro i; simp [capP, costP]
  | step t inner next ih1 ih2 =>
    intro i
    have h1 := ih1 (i+1)
    have h2 := ih2 i
    simp only [capP, costP]
    have e0 : 2^(i+1) = 2 * 2^i := by rw [Nat.pow_succ]; omega
    have e1 : i + 1 + costP inner = i + costP inner + 1 := by omega
    have e2 : 2^(i + costP inner + 1) = 2 * 2^(i + costP inner) := by rw [Nat.pow_succ]; omega
    rw [e1, e2] at h1
    by_cases z : costP next = 0
    · have e3 : i + (1 + costP inner + costP next) = i + costP inner + 1 := by omega
      rw [z] at h2
      rw [e3, e2]
      simp only [Nat.add_zero] at h2
      omega
    · have m1 : 2^(i + costP inner) ≤ 2^(i + costP inner + (costP next - 1)) :=
        Nat.pow_le_pow_right (by decide) (by omega)
      have m2 : 2^(i + costP next) ≤ 2^(i + costP inner + (costP next - 1) + 1) :=
        Nat.pow_le_pow_right (by decide) (by omega)
      have e3 : i + (1 + costP inner + costP next) = i + costP inner + (costP next - 1) + 1 + 1 := by omega
      have e4 : 2^(i + costP inner + (costP next - 1) + 1 + 1) = 2 * 2^(i + costP inner + (costP next - 1) + 1) := by
        rw [Nat.pow_succ]; omega
      have e5 : 2^(i + costP inner + (costP next - 1) + 1) = 2 * 2^(i + costP inner + (costP next - 1)) := by
        rw [Nat.pow_succ]; omega
      rw [e3, e4]
      omega

section
variable (τ : Int → Bool)

/-- `W` is the set of sites written since the first fold of the phase; `σ0`
are the signs just after that first fold. -/
structure Inv (n : Nat) (s : Int) (σ0 σ : Signs) (W : Int → Bool) : Prop where
  keep : ∀ j, W j = false → σ j = σ0 j
  range : ∀ j, W j = true → 1 ≤ j ∧ j ≤ (n : Int)
  sym : ∀ j, W j = true → W (s - j) = true
  pair : ∀ j, W j = true → ok τ σ j = anti τ σ (s - j) ∧ ok τ σ j + anti τ σ j = 1

theorem inv_write {n : Nat} {s : Int} {σ0 σ : Signs} {W : Int → Bool} {p : Shape} {t : Turn}
    (inv : Inv τ n s σ0 σ W) (l : Legal n p t) (sy : Sym s p) (e : ∀ j, τ (s - j) = τ j) :
    Inv τ n s σ0 (write p t σ) (fun j => W j || decide (Crossing p t.c j)) := by
  have cs := fun j => crossing_sym sy t.c j
  refine ⟨fun j h => ?_, fun j h => ?_, fun j h => ?_, fun j h => ?_⟩
  · simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at h
    simp only [write, h.2, if_false]
    exact inv.keep j h.1
  · simp only [Bool.or_eq_true, decide_eq_true_eq] at h
    rcases h with h | h
    · exact inv.range j h
    · exact l.1 j h
  · simp only [Bool.or_eq_true, decide_eq_true_eq] at h ⊢
    rcases h with h | h
    · exact Or.inl (inv.sym j h)
    · exact Or.inr ((cs j).2 h)
  · simp only [Bool.or_eq_true, decide_eq_true_eq] at h
    by_cases cr : Crossing p t.c j
    · have cr' : Crossing p t.c (s - j) := (cs j).2 cr
      have gb := good_bad τ t sy (s - j) (e (s - j))
      rw [show s - (s - j) = j by omega] at gb
      have g1 : ok τ (write p t σ) j = good τ p t j := by
        simp only [ok, write, good, cr, if_true, true_and]
        by_cases x : mark p t j = τ j <;> simp [x]
      have b1 : anti τ (write p t σ) (s - j) = bad τ p t (s - j) := by
        simp only [anti, write, bad, cr', if_true, true_and]
        by_cases x : mark p t (s - j) = !τ (s - j) <;> simp [x]
      refine ⟨by rw [g1, b1, gb], ?_⟩
      simp only [ok, anti, write, cr, if_true]
      cases mark p t j <;> cases τ j <;> simp
    · have cr' : ¬ Crossing p t.c (s - j) := fun x => cr ((cs j).1 x)
      have hw : W j = true := by rcases h with h | h; exact h; exact absurd h cr
      have := inv.pair j hw
      simp only [ok, anti, write, cr, cr', if_false] at this ⊢
      exact this

theorem cross_le_here (p : Shape) (c j : Int) :
    (if Crossing p c j then 1 else 0) ≤ here p (c / 2) j := by
  simp only [here, Crossing]
  by_cases h : 2 * p j = c
  · have : p j = c / 2 := by omega
    simp [this]; split <;> omega
  · simp [h]

/-- Executing a plan under the first fold keeps the pairing invariant and
enlarges the written set by at most the capacity of the plan. -/
theorem exec_inv (n : Nat) (s : Int) (e : ∀ j, τ (s - j) = τ j) (σ0 : Signs) :
    ∀ (pl : Plan) (p : Shape) (σ : Signs) (W : Int → Bool) (i : Nat),
    Unit p → Sym s p → Mult n i p → LegalP n p pl → Inv τ n s σ0 σ W →
    ∃ W', Inv τ n s σ0 (exec p σ pl) W'
      ∧ cnt n (fun j => if W' j = true then 1 else 0)
          ≤ cnt n (fun j => if W j = true then 1 else 0) + capP i pl := by
  intro pl
  induction pl with
  | done => intro p σ W i _ _ _ _ inv; exact ⟨W, inv, by simp [capP]⟩
  | step t inner next ih1 ih2 =>
    intro p σ W i u sy m l inv
    obtain ⟨lt, li, ln⟩ := l
    have inv1 := inv_write τ inv lt sy e
    have c1 : cnt n (fun j => if (W j || decide (Crossing p t.c j)) = true then 1 else 0)
        ≤ cnt n (fun j => (if W j = true then 1 else 0) + here p (t.c / 2) j) :=
      wsum_le fun j _ _ => by
        have := cross_le_here p t.c j
        by_cases a : W j = true <;> by_cases b : Crossing p t.c j <;> simp [a, b] at this ⊢ <;> omega
    simp only [cnt, wsum_add] at c1
    have mm := m (t.c / 2)
    obtain ⟨W2, inv2, c2⟩ := ih1 (fold p t) (write p t σ) _ (i+1) (unit_fold u lt.2)
      (sym_fold t sy) (mult_fold t m) li inv1
    obtain ⟨W3, inv3, c3⟩ := ih2 p _ W2 i u sy m ln inv2
    refine ⟨W3, inv3, ?_⟩
    simp only [cnt, capP] at *
    omega

end

/-- **One reverse-unfold phase** (a first fold from flat, any tree of folds and
rewinds on top of it) satisfies the two inequalities of `Potential.Phase`. -/
theorem phase_rev (n : Nat) (a b : Bool) (σ : Signs) (t : Turn) (inner : Plan)
    (lt : Legal n flat t) (li : LegalP n (fold flat t) inner) :
    Potential.Phase (wrong a b n σ)
      (wrong a b n (exec (fold flat t) (write flat t σ) inner)) (1 + costP inner) := by
  have ev := first_even lt
  have e := target_sym a b ev
  obtain ⟨W, inv, cW⟩ := exec_inv (target a b) n t.c e (write flat t σ) inner (fold flat t)
    (write flat t σ) (fun _ => false) 1 (unit_fold unit_flat lt.2) (sym_first t)
    (mult_fold t (mult_flat n)) li
    ⟨fun _ _ => rfl, fun _ h => by simp at h, fun _ h => by simp at h, fun _ h => by simp at h⟩
  have z : cnt n (fun j => if (fun (_ : Int) => false) j = true then 1 else 0) = 0 :=
    wsum_zero fun j _ _ => by simp
  rw [z] at cW
  have cp := capP_le inner 1
  have e2 : 2^(1 + costP inner) = 2 * 2^(costP inner) := by rw [Nat.add_comm, Nat.pow_succ]; omega
  generalize hσ' : exec (fold flat t) (write flat t σ) inner = σ' at *
  -- correct and incorrect signs on the written set are equinumerous
  have hGD : cnt n (fun j => if W j = true then ok (target a b) σ' j else 0)
      = cnt n (fun j => if W j = true then anti (target a b) σ' j else 0) := by
    refine cnt_reflect t.c (fun j => ?_) (fun j h => ?_) (fun j h => ?_)
    · by_cases w : W j = true
      · have w' := inv.sym j w
        have pr := (inv.pair (t.c - j) w').1
        rw [show t.c - (t.c - j) = j by omega] at pr
        simp [w, w', pr]
      · have w' : ¬ W (t.c - j) = true := fun x => by
          have := inv.sym (t.c - j) x
          rw [show t.c - (t.c - j) = j by omega] at this
          exact w this
        simp [w, w']
    · by_cases w : W j = true
      · exact inv.range j w
      · simp [w] at h
    · by_cases w : W j = true
      · exact inv.range j w
      · simp [w] at h
  have hsum : cnt n (fun j => (if W j = true then ok (target a b) σ' j else 0)
        + (if W j = true then anti (target a b) σ' j else 0))
      = cnt n (fun j => if W j = true then 1 else 0) :=
    wsum_congr fun j _ _ => by
      by_cases w : W j = true
      · have := (inv.pair j w).2; simp [w, this]
      · simp [w]
  have hok : cnt n (ok (target a b) σ')
      ≤ cnt n (fun j => ok (target a b) (write flat t σ) j
          + (if W j = true then ok (target a b) σ' j else 0)) :=
    wsum_le fun j _ _ => by
      by_cases w : W j = true
      · simp [w]
      · have := inv.keep j (by simpa using w)
        simp [w, ok, this]
  have hD : cnt n (fun j => if W j = true then anti (target a b) σ' j else 0)
      ≤ cnt n (anti (target a b) σ') :=
    wsum_le fun j _ _ => by split <;> omega
  have w1 : cnt n (ok (target a b) (write flat t σ))
      ≤ cnt n (fun j => ok (target a b) σ j + good (target a b) flat t j) :=
    wsum_le fun j _ _ => ok_write _ flat t σ j
  have cap := turn_capacity (target a b) t (mult_flat n)
  rw [Nat.pow_zero] at cap
  have c1 := ok_miss (target a b) σ n
  have c2 := ok_miss (target a b) σ' n
  have c3 : cnt n (anti (target a b) σ') ≤ cnt n (miss (target a b) σ') :=
    wsum_le fun j _ _ => anti_le _ _ j
  simp only [cnt, wsum_add] at *
  constructor
  · omega
  · simp only [wrong, cnt, Nat.add_sub_cancel_left]
    omega
  · simp only [wrong, cnt]
    omega

theorem run_chain_rev (n : Nat) (a b : Bool) : ∀ (pl : Plan) (σ : Signs), LegalP n flat pl →
    Potential.Run (wrong a b n σ) (wrong a b n (exec flat σ pl)) (costP pl) := by
  intro pl
  induction pl with
  | done => intro σ _; exact .empty
  | step t inner next _ ih2 =>
    intro σ l
    exact .next (phase_rev n a b σ t inner l.1 l.2.1) (ih2 _ l.2.2)

/-- **Reverse-unfold, end to end.**  On the infinite line with sites `1..n`,
`n ≥ 2^m - 1`, every legal reverse-unfold plan that takes the blank strip to
the requested period-two string makes at least `m(m+1)/2` folds. -/
theorem lower_rev (m n : Nat) (a b : Bool) (pl : Plan) (size : 2^m - 1 ≤ n)
    (legal : LegalP n flat pl)
    (done : ∀ j : Int, 1 ≤ j → j ≤ (n : Int) → exec flat blank pl j = some (target a b j)) :
    m * (m+1) / 2 ≤ costP pl := by
  have chain := run_chain_rev n a b pl blank legal
  rw [wrong_blank, wrong_done a b n _ done] at chain
  exact Potential.at_least size chain

theorem lower_rev_uniform (m : Nat) (pl : Plan) (legal : LegalP (2^m - 1) flat pl)
    (done : ∀ j : Int, 1 ≤ j → j ≤ ((2^m - 1 : Nat) : Int) → exec flat blank pl j = some true) :
    m * (m+1) / 2 ≤ costP pl :=
  lower_rev m (2^m - 1) true true pl (Nat.le_refl _) legal
    (fun j h1 h2 => by rw [done j h1 h2]; simp [target])

/-! ## Complete unfolds are a special case -/

/-- A phase without rewinds. -/
def chain : List Turn → Plan
  | [] => .done
  | t :: ts => .step t (chain ts) .done

/-- An all-unfold program as a plan. -/
def ofProg : List (List Turn) → Plan
  | [] => .done
  | [] :: rest => ofProg rest
  | (t :: ts) :: rest => .step t (chain ts) (ofProg rest)

theorem exec_chain : ∀ (ts : List Turn) (p : Shape) (σ : Signs), exec p σ (chain ts) = signsFrom p σ ts := by
  intro ts
  induction ts with
  | nil => intro p σ; rfl
  | cons t ts ih => intro p σ; simp only [chain, exec, signsFrom, ih]

theorem legal_chain (n : Nat) : ∀ (ts : List Turn) (p : Shape), LegalFrom n p ts → LegalP n p (chain ts) := by
  intro ts
  induction ts with
  | nil => intro p _; trivial
  | cons t ts ih => intro p l; exact ⟨l.1, ih _ l.2, trivial⟩

theorem cost_chain : ∀ ts : List Turn, costP (chain ts) = ts.length := by
  intro ts
  induction ts with
  | nil => rfl
  | cons t ts ih => simp only [chain, costP, ih, List.length_cons]; omega

/-- Every all-unfold program of `Reset.lean` is a reverse-unfold plan with the
same result, the same cost and the same legality. -/
theorem ofProg_spec (n : Nat) : ∀ (prog : List (List Turn)) (σ : Signs),
    exec flat σ (ofProg prog) = run σ prog ∧ costP (ofProg prog) = cost prog
      ∧ ((∀ ph, ph ∈ prog → LegalPhase n ph) → LegalP n flat (ofProg prog)) := by
  intro prog
  induction prog with
  | nil => intro σ; exact ⟨rfl, rfl, fun _ => trivial⟩
  | cons ph rest ih =>
    intro σ
    cases ph with
    | nil =>
      obtain ⟨h1, h2, h3⟩ := ih σ
      refine ⟨by simpa [ofProg, run, phase, signsFrom] using h1, by simpa [ofProg, cost] using h2,
        fun l => h3 fun q hq => l q (List.mem_cons_of_mem _ hq)⟩
    | cons t ts =>
      obtain ⟨h1, h2, h3⟩ := ih (phase σ (t :: ts))
      refine ⟨?_, ?_, fun l => ?_⟩
      · simp only [ofProg, exec, exec_chain, run]
        simpa [phase, signsFrom] using h1
      · simp only [ofProg, costP, cost_chain, cost, List.length_cons, h2]; omega
      · have lp := l _ (List.mem_cons_self ..)
        exact ⟨lp.1, legal_chain n ts _ lp.2, h3 fun q hq => l q (List.mem_cons_of_mem _ hq)⟩

#print axioms capP_le
#print axioms exec_inv
#print axioms phase_rev
#print axioms run_chain_rev
#print axioms lower_rev
#print axioms lower_rev_uniform
#print axioms ofProg_spec

end Crease.Reverse
