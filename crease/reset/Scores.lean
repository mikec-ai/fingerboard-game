import Counts
import Potential

/-!
Project the score onto either or both parity classes. A missing target
means "free", while a missing mark in the memory means "unwritten".
-/
namespace Crease.Reset

def target (odd even : Option Bool) : Memory :=
  fun x => if x % 2 = 1 then odd else even

def Aligned (g : Memory) := ∀ x y, x % 2 = y % 2 → g x = g y

theorem aligned_target (odd even : Option Bool) : Aligned (target odd even) := by
  intro x y eq; simp [target, eq]

def good (g u : Memory) (x : Int) := (g x).isSome && (g x == u x)
def bad (g u : Memory) (x : Int) := (g x).isSome && (u x).isSome && !(g x == u x)
def missing (g u : Memory) (x : Int) := (g x).isSome && !(g x == u x)
def overlay (new old : Memory) : Memory := fun x => (new x).or (old x)
def errors (n : Nat) (g u : Memory) := (sites n).countP (missing g u)
def blank : Memory := fun _ => none

theorem split_score (xs : List Int) (g u : Memory) :
    xs.countP (good g u) + xs.countP (bad g u) =
    xs.countP (fun x => (g x).isSome && (u x).isSome) := by
  symm
  apply partition
  · intro x
    unfold good bad
    cases g x <;> cases u x <;> simp
  · intro x
    simp [good, bad]
    intros
    simp_all

theorem changes (n : Nat) (g u old : Memory) :
    errors n g old - errors n g (overlay u old) ≤ (sites n).countP (good g u) ∧
    (sites n).countP (bad g u) ≤ errors n g (overlay u old) := by
  have a := union_bound (sites n) (p := missing g old) (q := missing g (overlay u old))
      (r := good g u) (by
        intro x
        unfold missing overlay good
        cases u x with
        | none => intro h; exact Or.inl h
        | some b =>
          simp [Option.or]
          intro on _
          by_cases eq : g x = some b <;> simp [on, eq])
  have b := inject_count (xs := sites n) (ys := sites n) (p := bad g u)
    (q := missing g (overlay u old)) id (fun _ _ h => h) (sites_unique n) (by
      intro x inx hx
      refine ⟨inx, ?_⟩
      simp only [id_eq, missing, overlay]
      unfold bad at hx
      cases h : u x <;> simp [h, Option.or] at hx ⊢
      exact hx)
  unfold errors; omega

theorem imbalance {n : Nat} {g : Memory} {c : Int} {f : Frame} (ag : Aligned g)
    (mirror : Paired c f) (ok : ∀ x, f.ink x ≠ none → 1 ≤ x ∧ x ≤ (n : Int)) :
    (sites n).countP (good g f.ink) ≤ (sites n).countP (bad g f.ink) + 1 := by
  have le := union_bound (sites n) (p := good g f.ink)
    (q := fun x => good g f.ink x && decide (x ≠ c))
    (r := fun x => decide (x = c))
    (by intro x h; by_cases e : x = c <;> simp [h, e])
  have center := one_site (sites_unique n) c
  have inj := inject_count (xs := sites n) (ys := sites n)
    (p := fun x => good g f.ink x && decide (x ≠ c)) (q := bad g f.ink)
    (twin c) (by unfold twin; intros; omega) (sites_unique n) (by
      intro x _ hx
      simp only [good, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hx
      obtain ⟨⟨has, eq⟩, ne⟩ := hx
      have same := ag (twin c x) x (by unfold twin; omega)
      have other := mirror.2 x ne
      rw [← eq] at other
      refine ⟨mem_sites.mpr (ok _ ?_), ?_⟩
      · rw [other]
        cases h : g x <;> simp [h] at has ⊢
      · unfold bad
        rw [same, other]
        cases h : g x with
        | none => simp [h] at has
        | some b => cases b <;> rfl)
  omega

theorem derive_phase {n : Nat} {g : Memory} {t : Turn} {ts : List Turn}
    (ag : Aligned g) (ok : Allowed n (t::ts)) (old : Memory) :
    Potential.Phase (errors n g old)
      (errors n g (overlay (phase (t::ts)).ink old)) (t::ts).length := by
  let u := (phase (t::ts)).ink
  have balance := imbalance ag (paired t ts) ok
  have both := split_score (sites n) g u
  have subset := inject_count (xs := sites n) (ys := sites n)
    (p := fun x => (g x).isSome && (u x).isSome)
    (q := fun x => (u x).isSome) id (fun _ _ h => h) (sites_unique n)
    (by intro x hx h; simp only [Bool.and_eq_true] at h; exact ⟨hx, h.2⟩)
  have limit := capacity (sites_unique n) (t::ts)
  rw [List.length_cons, Nat.pow_succ] at limit
  have ⟨gain, loss⟩ := changes n g u old
  unfold u at *
  rw [List.length_cons]
  constructor
  · omega
  · rw [Nat.add_sub_cancel]; omega
  · omega

#print axioms changes
#print axioms imbalance
#print axioms derive_phase

end Crease.Reset
