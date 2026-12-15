import SourceHeight
import SourceStrip

/-!
The native height-four restriction controls both the number of sites
written per unit cost and the number of straight crossings at each hinge.
-/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits

def low (n : Nat) (p : Program) := Certified n p ∧ ∀ ts ∈ p, HeightFour ts

theorem low.short {n p} (h : low n p) {ts} (ht : ts ∈ p) : ts.length ≤ 2 :=
  (height_iff (h.1.2 _ ht)).mp (h.2 _ ht)

private theorem one_bend {u t : Turn} {i : Int} (hit : crosses (phase [u]) t i) :
    i = t.h ∨ i = 2*u.h-t.h := by
  have eq : bend u i = t.h := (of_decide_eq_true hit).1
  unfold bend at eq
  split at eq <;> omega

theorem short_two {ts : List Turn} (h : ts.length ≤ 2) : Two ts := by
  intro pre t rest eq x y z cx cy cz
  rw [eq,List.length_append,List.length_cons] at h
  match pre with
  | [] =>
    have a : x = t.h := (of_decide_eq_true cx).1
    have b : y = t.h := (of_decide_eq_true cy).1
    exact .inl (a.trans b.symm)
  | [u] =>
    have a := one_bend cx
    have b := one_bend cy
    have c := one_bend cz
    omega
  | _::_::_ => simp only [List.length_cons] at h; omega

theorem low.capped {n p} (h : low n p) : capped n p :=
  ⟨h.1,fun _ ht => short_two (h.short ht)⟩

private def inked (u : Memory) (x : Int) := (u x).isSome

private theorem phase_bound (xs : List Int) (nd : xs.Nodup) (ts : List Turn)
    (short : ts.length ≤ 2) :
    2 * xs.countP (inked (phase ts).ink) ≤ 3 * ts.length := by
  have lim := capacity nd ts
  unfold inked
  have cases : ts.length = 0 ∨ ts.length = 1 ∨ ts.length = 2 := by omega
  rcases cases with h|h|h <;> rw [h] at lim ⊢ <;> simp only [Nat.pow_zero,Nat.pow_one,show (2:Nat)^2 = 4 by decide] at lim <;> omega

private theorem low.play_bound {n p} (h : low n p) (xs : List Int) (nd : xs.Nodup) (u : Memory) :
    2 * xs.countP (inked (play p u)) ≤ 3 * cost p + 2 * xs.countP (inked u) := by
  induction p generalizing u with
  | nil => simp [cost,play]
  | cons ts ps ih =>
    have tail : low n ps := by
      have mem {t} (ht : t ∈ ps) := List.mem_cons_of_mem ts ht
      exact ⟨⟨fun _ ht => h.1.1 _ (mem ht), fun _ ht => h.1.2 _ (mem ht)⟩,
        fun _ ht => h.2 _ (mem ht)⟩
    have step := phase_bound xs nd ts (h.short (by simp))
    have add := union_bound xs (p := inked (overlay (phase ts).ink u))
      (q := inked (phase ts).ink) (r := inked u) (by
        intro x; unfold inked overlay; cases (phase ts).ink x <;> simp [Option.or])
    have next := ih tail (overlay (phase ts).ink u)
    rw [cost,play]
    omega

theorem low.bound {n p target} (h : low n p) (out : Complete n p target) :
    2*n ≤ 3*cost p := by
  have lim := h.play_bound _ (sites_unique n) blank
  have all : (sites n).countP (inked (play p blank)) = (sites n).length := by
    apply List.countP_eq_length.mpr
    intro x hx
    obtain ⟨l,r⟩ := mem_sites.mp hx
    simp [inked,out blank x l r]
  rw [all,List.countP_eq_zero.mpr (by intro x _; simp [inked,blank])] at lim
  simpa [sites] using lim

#print axioms low.capped
#print axioms low.bound

end Crease.Law.Strip
