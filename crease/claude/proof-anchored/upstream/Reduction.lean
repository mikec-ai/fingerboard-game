import Hereditary
import Extreme

/- A partial assignment becomes a set of allowed signs at each position.
   It may be empty. Delay reporting an empty set until its group bends.
   This avoids a separate conflict search and preserves the decision. -/
namespace Crease.Mixed

abbrev Allowed := Nat → Bool → Bool

def permits (p : Marks) : Allowed := fun i b =>
  match p i with
  | none => true
  | some a => a == b

def Fits (m : Nat → Bool) (f : Allowed) (s : Nat → Bool) (l r : Nat) : Prop :=
  ∀ i, l < i → i < r → m i = true → f i (s i) = true

def Wins (m : Nat → Bool) (f : Allowed) (l r : Nat) : Prop :=
  ∃ s, Fits m f s l r ∧ Route m s l r

variable {m s t : Nat → Bool} {l r h : Nat} {f : Allowed}

theorem encode (p : Marks) : Wins m (permits p) l r ↔ Feasible m p l r := by
  have eq (s : Nat → Bool) : Fits m (permits p) s l r ↔ Agrees m p s l r := by
    constructor
    · intro a i li ir mi b e
      have := a i li ir mi
      simp [permits,e] at this
      exact this.symm
    · intro a i li ir mi
      cases e : p i with
      | none => simp [permits,e]
      | some b => simp [permits,e,a i li ir mi b e]
  simp only [Wins,Feasible,eq]

-- Hereditary local solvability suffices by induction on span.
theorem ofGood {l r : Nat} (ok : Good m s l r) : Route m s l r := by
  by_cases marked : Has m l r
  · obtain ⟨q, valid⟩ := ok l r (by omega) (by omega) marked
    have := valid.1.1
    have := valid.1.2.1
    by_cases dir : 2*q ≤ l+r
    · exact .left valid dir (ofGood (l:=q) (r:=r) (fun a b qa br => ok a b (by omega) br))
    · exact .right valid (by omega) (ofGood (l:=l) (r:=q) (fun a b la bq => ok a b la (by omega)))
  · exact .done marked
termination_by r-l
decreasing_by all_goals omega

def lower (l r h : Nat) := if 2*h ≤ l+r then h else l
def upper (l r h : Nat) := if 2*h ≤ l+r then r else h

theorem remainder (ok : Good m s l r) (geo : Plausible m l r h) :
    Route m s (lower l r h) (upper l r h) := by
  have := geo.1
  have := geo.2.1
  apply ofGood
  intro a b ha bh
  exact ok a b (by unfold lower at ha; split at ha <;> omega)
    (by unfold upper at bh; split at bh <;> omega)

theorem changeOutside (route : Route m s l r)
    (eq : ∀ i, l < i → i < r → t i = s i) : Route m t l r := by
  apply ofGood
  intro a b la br marked
  obtain ⟨q,geo,signs⟩ := hereditary route a b la br marked
  refine ⟨q,geo,?_⟩
  intro x y ax xq yb sum mx
  rw [eq x (by omega) (by omega), eq y (by omega) (by omega)]
  exact signs x y ax xq yb sum mx

def push (f : Allowed) (l r h : Nat) : Allowed := fun i b =>
  f i b && (if l < 2*h-i ∧ 2*h-i < r then f (2*h-i) (!b) else true)

def free (f : Allowed) (h : Nat) : Bool := f h true || f h false

private theorem opposite : ∀ a b : Bool, a ≠ b → b = !a := by decide

private theorem transfer (valid : Valid m s l r h) (fits : Fits m f s l r) :
    Fits m (push f l r h) s (lower l r h) (upper l r h) := by
  intro i lo hi mark
  unfold lower at lo
  unfold upper at hi
  have li : l < i := by split at lo <;> have := valid.1.1 <;> omega
  have ir : i < r := by split at hi <;> have := valid.1.2.1 <;> omega
  simp only [push, Bool.and_eq_true]
  refine ⟨fits i li ir mark,?_⟩
  split
  · rename_i inside
    have pair : m (2*h-i) = true ∧ s i ≠ s (2*h-i) := by
      by_cases ih : i < h
      · exact ⟨(valid.1.2.2.2 i _ li ih (by omega) (by omega)).symm.trans mark,
               valid.2 i _ li ih (by omega) (by omega) mark⟩
      · have big : h < i := by split at lo <;> split at hi <;> omega
        have mj := (valid.1.2.2.2 (2*h-i) i inside.1 (by omega) ir (by omega)).trans mark
        exact ⟨mj, (valid.2 (2*h-i) i inside.1 (by omega) ir (by omega) mj).symm⟩
    rw [← opposite _ _ pair.2]
    exact fits _ inside.1 inside.2 pair.1
  · rfl

-- Reconstruct the discarded flap from its reflected partner.
def extend (s : Nat → Bool) (z : Bool) (l r h : Nat) (i : Nat) : Bool :=
  if i = h then z else
  if lower l r h < i ∧ i < upper l r h then s i else !(s (2*h-i))

private theorem restore (geo : Plausible m l r h) (fits :
    Fits m (push f l r h) s (lower l r h) (upper l r h)) (hz : f h z = true) :
    Fits m f (extend s z l r h) l r := by
  intro i li ir mi
  unfold extend
  split
  · subst i
    exact hz
  · split
    · rename_i inside
      exact (Bool.and_eq_true _ _ |>.mp (fits i inside.1 inside.2 mi)).1
    · rename_i outside
      have help : lower l r h < 2*h-i ∧ 2*h-i < upper l r h ∧ i ≤ 2*h := by
        by_cases dir : 2*h ≤ l+r <;> simp [lower,upper,dir] at outside ⊢ <;> omega
      have mj : m (2*h-i) = true := by
        by_cases ih : i < h
        · exact (geo.2.2.2 i _ li ih (by unfold upper at help; split at help <;> have := geo.2.1 <;> omega)
            (by omega)).symm.trans mi
        · exact (geo.2.2.2 _ i (by unfold lower at help; split at help <;> have := geo.1 <;> omega) (by omega) ir (by omega)).trans mi
      have value := (Bool.and_eq_true _ _ |>.mp (fits _ help.1 help.2.1 mj)).2
      simpa [show 2*h-(2*h-i) = i by omega,li,ir] using value

private theorem lifted (geo : Plausible m l r h) (z : Bool)
    (route : Route m s (lower l r h) (upper l r h)) :
    Route m (extend s z l r h) l r := by
  have valid : Valid m (extend s z l r h) l r h := by
    refine ⟨geo,?_⟩
    intro x y lx xh yr pair _
    have yh : h < y := by omega
    by_cases dir : 2*h ≤ l+r
    · simp [extend, lower, upper, dir, show x ≠ h by omega, show y ≠ h by omega,
        show ¬ h < x by omega, yh, yr, show 2*h-x = y by omega]
    · simp [extend, lower, upper, dir, show x ≠ h by omega, show y ≠ h by omega,
        lx, xh, show ¬ y < h by omega, show 2*h-y = x by omega]
  have tail : Route m (extend s z l r h) (lower l r h) (upper l r h) := by
    apply changeOutside route
    intro i lo hi
    have ne : i ≠ h := by by_cases dir : 2*h ≤ l+r <;> simp [lower,upper,dir] at lo hi <;> omega
    simp [extend, ne, lo, hi]
  by_cases dir : 2*h ≤ l+r
  · exact .left valid dir (by simpa [lower,upper,dir] using tail)
  · exact .right valid (by omega) (by simpa [lower,upper,dir] using tail)

theorem reduce (ex : Extreme m l r h) :
    Wins m f l r ↔ free f h = true ∧
      Wins m (push f l r h) (lower l r h) (upper l r h) := by
  constructor
  · rintro ⟨s,fits,route⟩
    have ok := hereditary route
    have valid := forced ok ex
    have hinge := fits h ex.1.1 ex.1.2.1 ex.1.2.2.1
    refine ⟨?_,s,transfer valid fits,remainder ok ex.1⟩
    · cases e : s h <;> rw [e] at hinge <;> simp [free,hinge]
  · rintro ⟨allowed,s,fits,route⟩
    obtain ⟨z,hz⟩ : ∃ z, f h z = true := by
      rcases Bool.or_eq_true _ _ |>.mp allowed with a | b
      · exact ⟨true,a⟩
      · exact ⟨false,b⟩
    exact ⟨_,restore ex.1 fits hz,lifted ex.1 z route⟩
#print axioms reduce
end Crease.Mixed
