import Blank

/-! Returning the layout test to the original infinite-strip model.
Two straight crossings need opposite signs at sites of the same parity.
The lower bound allows overwrites and arbitrarily many resets. -/
namespace Crease.Law.Strip
open Crease.Reset Crease.Credits

def alternating (x : Int) := decide (x % 2 = 0)

def AtMostTwo (f : Frame) (t : Turn) : Prop :=
  ∀ x y z, crosses f t x → crosses f t y → crosses f t z → x = y ∨ x = z ∨ y = z

def Two (ts : List Turn) : Prop :=
  ∀ pre t rest, ts = pre ++ t::rest → AtMostTwo (phase pre) t

def capped (n : Nat) (p : Program) :=
  Certified n p ∧ ∀ ts ∈ p, Two ts

def Reflects (ref : Int → Bool) := ∀ c x, ref (twin c x) = ref x

theorem alternating_reflects : Reflects alternating := by
  intro c x; unfold alternating twin; simp; omega

section

def agrees (ref : Int → Bool) (u : Memory) (x : Int) := decide (u x = some (ref x))

def credit (ref : Int → Bool) (pre : List Turn) (t : Turn) (x : Int) :=
  crosses (phase pre) t x && agrees ref (turn (phase pre) t).ink x

variable {ref : Int → Bool} (symmetry : Reflects ref)
include symmetry

theorem credit_unique {pre : List Turn} {t : Turn} (k : AtMostTwo (phase pre) t)
    {x y : Int} (a : credit ref pre t x) (b : credit ref pre t y) : x = y := by
  obtain ⟨cx,ex⟩ := Bool.and_eq_true _ _ |>.mp a
  obtain ⟨cy,ey⟩ := Bool.and_eq_true _ _ |>.mp b
  cases pre with
  | nil =>
    simp [crosses,phase,flat] at cx cy
    omega
  | cons h ts =>
    have sym := (paired h ts).1
    have l : twin h.h x - 1 = twin h.h (x+1) := by unfold twin; omega
    have r : twin h.h x + 1 = twin h.h (x-1) := by unfold twin; omega
    have ct : crosses (phase (h::ts)) t (twin h.h x) := by
      simp only [crosses, decide_eq_true_eq, l, r, sym]
      simp only [crosses, decide_eq_true_eq] at cx
      exact ⟨cx.1, Ne.symm cx.2⟩
    rcases k x y (twin h.h x) cx cy ct with e|e|e
    · exact e
    · have bad : (phase (h::ts)).pos (x-1) = (phase (h::ts)).pos (x+1) := by
        rw [← sym (x+1), ← l, ← e]
      simp [crosses,bad] at cx
    · subst y
      have alt : ref (twin h.h x) = ref x := symmetry _ _
      simp only [agrees, decide_eq_true_eq, turn, cx, cy, if_true, Option.some.inj, l,r,sym,alt] at ex ey
      have ne : (phase (h::ts)).pos (x-1) ≠ (phase (h::ts)).pos (x+1) := by
        simp [crosses] at cx; exact cx.2
      have op : decide ((phase (h::ts)).pos (x+1) < (phase (h::ts)).pos (x-1)) =
          !decide ((phase (h::ts)).pos (x-1) < (phase (h::ts)).pos (x+1)) := by
        apply Bool.eq_iff_iff.mpr; simp; omega
      rw [op] at ey
      have e := ex.trans ey.symm
      have bad (v w : Bool) : (v == w) ≠ ((!v) == w) := by cases v <;> cases w <;> decide
      exact False.elim (bad _ _ (Option.some.inj e))

theorem one_credit (xs : List Int) (nd : xs.Nodup) (pre : List Turn) (t : Turn)
    (cap : AtMostTwo (phase pre) t) : xs.countP (credit ref pre t) ≤ 1 := by
  by_cases yes : ∃ x ∈ xs, credit ref pre t x
  · obtain ⟨x,hx,h⟩ := yes
    refine Nat.le_trans ?_ (one_site nd x)
    apply inject_count id (by intro a b e; exact e) nd
    intro y hy h'
    exact ⟨hy, decide_eq_true (credit_unique symmetry cap h' h)⟩
  · rw [List.countP_eq_zero.mpr (by intro a ha ca; exact yes ⟨a,ha,ca⟩)]
    omega

theorem phase_credit (xs : List Int) (nd : xs.Nodup) (ts : List Turn) (h : Two ts) :
    xs.countP (agrees ref (phase ts).ink) ≤ ts.length := by
  revert h
  rw [← List.reverse_reverse ts]
  induction ts.reverse with
  | nil => simp [agrees,phase,flat]
  | cons t rev ih =>
    rw [List.reverse_cons]
    intro h
    let pre := rev.reverse
    have p : Two pre := by
      intro u v tail e
      apply h u v (tail ++ [t]); change pre ++ [t] = _; simp [e]
    have b := one_credit symmetry xs nd pre t (h pre t [] rfl)
    have eq : phase (pre ++ [t]) = turn (phase pre) t := by simp [phase]
    rw [eq, List.length_append, List.length_singleton]
    refine Nat.le_trans (union_bound xs (q:=agrees ref (phase pre).ink) (r:=credit ref pre t) ?_) (Nat.add_le_add (ih p) b)
    intro x hx
    by_cases hit : crosses (phase pre) t x
    · exact Or.inr (by simp [credit,hit,hx])
    · left; simpa [agrees,turn,hit] using hx

theorem playing (xs : List Int) (nd : xs.Nodup) (p : Program)
    (h : ∀ ts ∈ p, Two ts) (u : Memory) :
    xs.countP (agrees ref (play p u)) ≤ cost p + xs.countP (agrees ref u) := by
  induction p generalizing u with
  | nil => simp [play,cost]
  | cons ts ps ih =>
    rw [play,cost]
    have add := union_bound xs (p:=agrees ref (overlay (phase ts).ink u))
      (q:=agrees ref (phase ts).ink) (r:=agrees ref u) (by
        intro x; unfold agrees overlay; cases (phase ts).ink x <;> simp [Option.or] <;> exact Or.inl)
    have prev := ih (fun t ht => h t (by simp [ht])) (overlay (phase ts).ink u)
    have step := phase_credit symmetry xs nd ts (h ts (by simp))
    omega

end

theorem prefix_lower {n b : Nat} (hb : b ≤ n) {p : Program} {target : Int → Bool}
    (cap : capped n p) (out : Complete n p target)
    (start : ∀ x : Int, 1 ≤ x → x ≤ b → target x = alternating x) :
    b ≤ cost p := by
  have h := playing alternating_reflects _ (sites_unique b) p cap.2 blank
  have all : (sites b).countP (agrees alternating (play p blank)) = (sites b).length := by
    apply List.countP_eq_length.mpr
    intro x hx
    obtain ⟨l,r⟩ := mem_sites.mp hx
    simp [agrees,out blank x l (by omega),start x l r]
  rw [all] at h
  rw [List.countP_eq_zero.mpr (by intro x _; simp [agrees,blank])] at h
  simpa [sites] using h

end Crease.Law.Strip
