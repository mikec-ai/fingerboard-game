import Slack

/-!
# Binary overpartitions of the unused capacity

A digit (d,a) records d unmatched panels. Put a = 1 when the right
side moves, 0 otherwise. At d = 0 the two balanced choices count once.
The list of ordinary multiplicities starts with the number of ones.
Both lists include trailing zeros up to the deadline.
-/
namespace Crease.Slack

abbrev Digits := List (Nat × Nat)

def Canonical : Digits → Prop
  | [] => True
  | (d,a)::ds => a ≤ 1 ∧ a ≤ d ∧ Canonical ds

def ordinary (ds : Digits) : List Nat :=
  (2 * weighted (ds.map Prod.snd)) :: ds.map (fun e => e.1 - e.2)

def recover : Nat → List Nat → Digits
  | _, [] => []
  | mask, m::ms => (m + mask%2, mask%2) :: recover (mask/2) ms

variable {ds : Digits} {ones mask : Nat} {ms : List Nat}

private theorem balance (ok : Canonical ds) :
    weighted (ds.map Prod.snd) + weighted (ds.map (fun e => e.1-e.2)) =
    weighted (ds.map Prod.fst) := by
  induction ds with
  | nil => rfl
  | cons pair tail ih =>
    obtain ⟨d,a⟩ := pair
    obtain ⟨_, _, rest⟩ := ok
    have := ih rest
    simp only [List.map_cons, weighted]
    omega

theorem ordinary_weight (ok : Canonical ds) :
    weighted (ordinary ds) = 2 * weighted (ds.map Prod.fst) := by
  have := balance ok
  rw [ordinary, weighted]
  omega

theorem recover_ordinary (ok : Canonical ds) :
    recover ((ordinary ds).headD 0 / 2) (ordinary ds).tail = ds := by
  induction ds with
  | nil => rfl
  | cons pair tail ih =>
    obtain ⟨d,a⟩ := pair
    obtain ⟨_, _, rest⟩ := ok
    have prev := ih rest
    simp only [ordinary, List.headD_cons, List.tail_cons, Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
      at prev ⊢
    rw [List.map_cons, List.map_cons, weighted, recover]
    simp only [show (a + 2*weighted (tail.map Prod.snd))%2 = a by omega,
      show (a + 2*weighted (tail.map Prod.snd))/2 = weighted (tail.map Prod.snd) by omega,
      prev, show d-a+a = d by omega]

private theorem unpack (small : mask < 2^ms.length) :
    Canonical (recover mask ms) ∧
    weighted ((recover mask ms).map Prod.snd) = mask ∧
    (recover mask ms).map (fun e => e.1-e.2) = ms := by
  induction ms generalizing mask with
  | nil =>
    simp only [List.length_nil, Nat.pow_zero] at small
    exact ⟨True.intro, by simp [recover,weighted]; omega, rfl⟩
  | cons m ms ih =>
    rw [List.length_cons, Nat.pow_succ] at small
    obtain ⟨ok, val, rem⟩ := ih (mask:=mask/2) (by omega)
    simp only [recover, Canonical, List.map_cons, weighted, val, rem]
    exact ⟨⟨by omega, by omega, ok⟩, by omega, by simp⟩

-- At a tight deadline 2D < 2^k. Thus the multiplicities of powers
-- above 2^k are zero and a k-digit mask is enough to recover the flags.
theorem ordinary_recover {D : Nat} (total : weighted (ones::ms) = 2*D)
    (small : 2*D < 2^ms.length) :
    Canonical (recover (ones/2) ms) ∧ ordinary (recover (ones/2) ms) = ones::ms ∧
    weighted ((recover (ones/2) ms).map Prod.fst) = D := by
  rw [weighted] at total
  obtain ⟨ok, value, rem⟩ := unpack (ms:=ms) (mask:=ones/2) (by omega)
  have := balance ok
  rw [rem, value] at this
  refine ⟨ok, ?_, by omega⟩
  rw [ordinary, value, rem, show 2*(ones/2) = ones by omega]

private theorem recovered_length (ms : List Nat) (mask : Nat) :
    (recover mask ms).length = ms.length := by
  induction ms generalizing mask with
  | nil => rfl
  | cons m ms ih => simp [recover,ih]

-- Every ordinary partition at the tight deadline determines oriented
-- digits with a realizable count trajectory. Width and sign restrictions
-- may still eliminate that trajectory on a particular strip.
theorem partition_shape {n D : Nat} (total : weighted (ones::ms) = 2*D)
    (budget : n+D = 2^ms.length) (tight : 2^ms.length < 2*n) :
    ∃ ds ws, Canonical ds ∧ ordinary ds = ones::ms ∧
      Shape n ws ∧ deficits n ws = ds.map Prod.fst := by
  obtain ⟨ok, enc, weight⟩ := ordinary_recover total (by omega)
  have len : ((recover (ones/2) ms).map Prod.fst).length = ms.length := by
    rw [List.length_map, recovered_length]
  obtain ⟨shape, eq⟩ := tight_inverse (n:=n) (ds:=(recover (ones/2) ms).map Prod.fst)
    (by rw [len, weight]; exact budget) (by rw [len]; exact tight)
  exact ⟨_, _, ok, enc, shape, eq⟩

#print axioms ordinary_weight
#print axioms recover_ordinary
#print axioms ordinary_recover
#print axioms partition_shape
end Crease.Slack
