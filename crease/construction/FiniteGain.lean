import FiniteSweep

/-!
# Reflecting a residue in one dyadic block

Take r=2^k centers c+(a+2j)p for 0≤j<r. A final turn with arms
of length |c-x| assigns M on the 2c-x arm, V on the x arm.
Only the arms must fit. The larger cells may protrude past the ends.
-/
namespace Crease.Lattice
open Reset

def arm (c x : Int) := if x < c then c-x else x-c

def middle (c p a : Int) (k : Nat) := c+p*a + (width p k-p)

def lastCenter (c p a : Int) (k : Nat) := c+p*a + 2*(width p k-p)

def tip (c x p a : Int) (k : Nat) : Turn :=
  ⟨lastCenter c p a k + arm c x, true, decide (x < c)⟩

def gain (c x p a : Int) (k : Nat) :=
  swept (middle c p a k) p 0 k [tip c x p a k]

variable {c x p a i : Int} {k n : Nat}

private theorem offset_cancel (a b : Int) : a+b-a = b := by omega

private theorem end_eq (c p a : Int) (k : Nat) :
    base (middle c p a k) p 0 k = lastCenter c p a k := by
  simp [base, middle, radius, lastCenter]; omega

private theorem ok_gain (lo : 0 < arm c x) (hi : arm c x < p) :
    Admissible (middle c p a k) p 0 k [tip c x p a k] := by
  simp only [Admissible, Sweep, tip, end_eq]
  exact ⟨trivial, by omega, by omega, by omega, trivial⟩

private theorem dyadic_nonneg (k : Nat) : (0:Int) ≤ 2^k := by
  have := width_pos 1 k (by decide)
  simp [width] at this
  omega

private theorem left_grid : Grid (lastCenter c p a k) p i → Grid c p i := by
  rintro ⟨z,eq⟩
  refine ⟨a+(2^k-1)+(2^k-1)+z, ?_⟩
  unfold lastCenter width at eq
  simp only [Int.mul_add, Int.mul_sub, Int.mul_one]; omega

private theorem wrong_grid (cls : Class (lastCenter c p a k) p (x-c) i) : Grid x p i := by
  obtain ⟨z,eq⟩ := cls
  refine ⟨a+(2^k-1)+(2^k-1)+z+z, ?_⟩
  unfold lastCenter width at eq
  simp only [Int.mul_add, Int.mul_sub, Int.mul_one]; omega

theorem gain_wrong (lo : 0 < arm c x) (hi : arm c x < p)
    (bad : (phase (gain c x p a k)).ink i = some false) :
    Grid c p i ∨ Grid x p i := by
  have ok := ok_gain (a:=a) (k:=k) lo hi
  rcases sweep_support ok (i:=i) (by rw [← gain, bad]; simp) with grid|⟨t,mem,cls⟩
  · rw [end_eq] at grid
    exact .inl (left_grid grid)
  · obtain rfl := List.mem_singleton.mp mem
    rw [← gain, bad, end_eq] at cls
    simp only [Option.some.injEq, tip, offset_cancel] at cls
    right
    apply wrong_grid (c:=c) (a:=a) (k:=k)
    by_cases lt : x < c
    · simpa [arm, lt, show -(c-x) = x-c by omega] using cls
    · simpa [arm, lt] using cls

/-- The entire desired arm, including its two extreme sites. -/
theorem gain_covers (lo : 0 < arm c x) (hi : arm c x < p)
    (j : Int) (start : 0 ≤ j) (stop : j < 2^k) :
    (phase (gain c x p a k)).ink (2*c-x+p*(a+2*j)) = some true := by
  let i := 2*c-x+p*(a+2*j)
  have e : i = c+p*a+(c-x)+2*(p*j) := by
    unfold i; rw [Int.mul_add, Int.mul_left_comm p 2]; omega
  have pos : 0 ≤ p := by omega
  have z := Int.mul_nonneg pos start
  have high := Int.mul_le_mul_of_nonneg_left (show j ≤ (2:Int)^k-1 by omega) pos
  rw [Int.mul_sub, Int.mul_one] at high
  have shift : -p < c-x ∧ c-x < p := by
    unfold arm at hi; split at hi <;> omega
  have inside : middle c p a k-radius p 0 k ≤ i ∧ i ≤ middle c p a k+radius p 0 k := by
    simp [middle, radius, width]; omega
  have ok := ok_gain (a:=a) (k:=k) lo hi
  have out := sweep_covers ok (by decide) (dyadic_nonneg k) inside
    (List.mem_singleton_self (tip c x p a k))
  have touched : Class (lastCenter c p a k) p (c-x) i := by
    refine ⟨j-(2^k-1), ?_⟩
    unfold lastCenter width
    simp only [Int.mul_sub, Int.mul_one]; omega
  change (phase (gain c x p a k)).ink i = _
  by_cases lt : x < c
  · simpa [gain, tip, lt] using out.1 (by simpa [end_eq, tip, arm, offset_cancel, lt] using touched)
  · simpa [gain, tip, lt] using out.2 (by
      simpa [end_eq, tip, arm, offset_cancel, lt, show -(x-c) = c-x by omega] using touched)

private theorem no_gap {z : Int} (pos : 0 < p) (gt : -p < p*z) : 0 ≤ p*z := by
  by_cases nonneg : 0 ≤ z
  · exact Int.mul_nonneg (by omega) nonneg
  have := Int.mul_le_mul_of_nonneg_left (show z ≤ -1 by omega) (show 0 ≤ p by omega)
  rw [Int.mul_neg, Int.mul_one] at this
  omega

private theorem trim_grid (pos : 0 < p)
    (inside : c+p*a-p < i ∧ i < lastCenter c p a k+p)
    (g : Grid (lastCenter c p a k) p i) :
    c+p*a ≤ i ∧ i ≤ lastCenter c p a k := by
  obtain ⟨z,eq⟩ := g
  have R : 0 ≤ p*(-z) := no_gap pos (by rw [Int.mul_neg]; omega)
  have L : 0 ≤ p*(2^k-1 + (2^k-1) + z) := by
    apply no_gap pos
    unfold lastCenter width at eq
    simp only [Int.mul_add, Int.mul_sub, Int.mul_one]; omega
  unfold lastCenter width at *
  simp only [Int.mul_neg, Int.mul_add, Int.mul_sub, Int.mul_one] at R L
  omega

private theorem trim_class {e : Int} (bound : -p < e ∧ e < p)
    (inside : c+p*a-p < i ∧ i < lastCenter c p a k+p)
    (g : Class (lastCenter c p a k) p e i) :
    c+p*a+e ≤ i ∧ i ≤ lastCenter c p a k+e := by
  obtain ⟨z,eq⟩ := g
  have pos : 0 < p := by omega
  have R : 0 ≤ p*(-z) := no_gap pos (by rw [Int.mul_neg]; omega)
  have L : 0 ≤ p*(2^k-1 + z) := by
    apply no_gap pos
    unfold lastCenter width at eq
    simp only [Int.mul_add, Int.mul_sub, Int.mul_one]; omega
  unfold lastCenter width at *
  simp only [Int.mul_neg, Int.mul_add, Int.mul_sub, Int.mul_one] at R L
  omega

theorem gain_bounds (lo : 0 < arm c x) (hi : arm c x < p)
    (hit : (phase (gain c x p a k)).ink i ≠ none) :
    c+p*a-arm c x ≤ i ∧ i ≤ lastCenter c p a k+arm c x := by
  have ok := ok_gain (a:=a) (k:=k) lo hi
  have inner : c+p*a-p < i ∧ i < lastCenter c p a k+p := by
    by_cases close : c+p*a-p < i ∧ i < lastCenter c p a k+p
    · exact close
    apply False.elim
    apply hit
    apply pile_exterior (by omega) (by decide)
    · intro t mem
      have h := sweep_bounds ok t mem
      exact ⟨h.1,h.2.2⟩
    · unfold lastCenter at close
      simp [radius, middle]; omega
  rcases sweep_support ok (i:=i) hit with grid|⟨t,mem,cls⟩
  · rw [end_eq] at grid
    have := trim_grid (by omega) inner grid
    omega
  · obtain rfl := List.mem_singleton.mp mem
    rw [end_eq] at cls
    simp only [tip, offset_cancel] at cls
    rcases cls with ⟨h,_⟩|⟨h,_⟩ <;>
      have := trim_class (by omega) inner h <;> omega

theorem gain_allowed (lo : 0 < arm c x) (hi : arm c x < p)
    (left : 1 ≤ c+p*a-arm c x) (right : lastCenter c p a k+arm c x ≤ (n:Int)) :
    Allowed n (gain c x p a k) := by
  intro i hit
  have := gain_bounds lo hi hit
  omega

theorem gain_length (c x p a : Int) (k : Nat) :
    (gain c x p a k).length = k+2 := by
  simp [gain, sweep_length]

/-- Correcting suffixes can be prepended to. Everywhere they act they
leave M, and they act at least on the requested material sites. -/
structure Repairs (n : Nat) (plan : Program) (wanted : Int → Prop) : Prop where
  legal : Legal n plan
  clean : ∀ i, play plan blank i ≠ some false
  writes : ∀ i, 1 ≤ i → i ≤ (n:Int) → wanted i → play plan blank i = some true

theorem last_write (plan : Program) (u : Memory) (i : Int) :
    play plan u i = (play plan blank i).or (u i) := by
  induction plan generalizing u with
  | nil => rfl
  | cons ts plan ih =>
    rw [play, play, ih, ih (overlay (phase ts).ink blank)]
    simp only [overlay, blank]
    cases play plan blank i <;> cases (phase ts).ink i <;> rfl

variable {plan : Program} {wanted : Int → Prop}

/-- A reusable suffix rule. Only negative writes need help from the suffix. -/
theorem Repairs.prepend (ok : Repairs n plan wanted) {ts : List Turn}
    (legal : Allowed n ts) (bad : ∀ i, (phase ts).ink i = some false → wanted i)
    {extra : Int → Prop} (good : ∀ i, extra i → (phase ts).ink i = some true) :
    Repairs n (ts::plan) (fun i => wanted i ∨ extra i) := by
  have eq (i : Int) :
      play (ts::plan) blank i = (play plan blank i).or ((phase ts).ink i) := by
    rw [play, last_write]
    simp [overlay, blank]
  constructor
  · intro h mem
    rcases List.mem_cons.mp mem with rfl|mem
    · exact legal
    · exact ok.legal _ mem
  · intro i
    rw [eq]
    cases old : play plan blank i with
    | some val =>
      intro wrong
      apply ok.clean i
      rw [old]
      exact wrong
    | none =>
      intro wrong
      change (phase ts).ink i = some false at wrong
      have bound := legal i (by simp [wrong])
      have := ok.writes i bound.1 bound.2 (bad i wrong)
      simp [old] at this
  · intro i lo hi hits
    rw [eq]
    rcases hits with old|new
    · rw [ok.writes i lo hi old]; rfl
    · rw [good i new]
      cases h : play plan blank i with
      | none => rfl
      | some val =>
        cases val with
        | false => exact (ok.clean i h).elim
        | true => rfl

def BlockSites (c x p a : Int) (k : Nat) (i : Int) :=
  ∃ j : Int, 0 ≤ j ∧ j < 2^k ∧ i = 2*c-x+p*(a+2*j)

theorem gain_suffix (ok : Repairs n plan wanted)
    (known : ∀ i, Grid c p i ∨ Grid x p i → wanted i)
    (lo : 0 < arm c x) (hi : arm c x < p)
    (left : 1 ≤ c+p*a-arm c x) (right : lastCenter c p a k+arm c x ≤ (n:Int)) :
    Repairs n (gain c x p a k :: plan) (fun i => wanted i ∨ BlockSites c x p a k i) := by
  apply ok.prepend (gain_allowed lo hi left right) (fun i h => known i (gain_wrong lo hi h))
  rintro i ⟨j,start,stop,rfl⟩
  exact gain_covers lo hi j start stop

abbrev Block := Int × Nat

def Fits (n : Nat) (c x p : Int) (b : Block) :=
  1 ≤ c+p*b.1-arm c x ∧ lastCenter c p b.1 b.2+arm c x ≤ (n:Int)

/-- The order of dyadic blocks and overlaps between them are arbitrary.
In particular the two parity classes may be processed independently. -/
theorem gain_blocks (ok : Repairs n plan wanted)
    (known : ∀ i, Grid c p i ∨ Grid x p i → wanted i)
    (lo : 0 < arm c x) (hi : arm c x < p)
    (blocks : List Block) (safe : ∀ b ∈ blocks, Fits n c x p b) :
    Repairs n (blocks.map (fun b => gain c x p b.1 b.2) ++ plan)
      (fun i => wanted i ∨ ∃ b ∈ blocks, BlockSites c x p b.1 b.2 i) := by
  induction blocks with
  | nil => simpa using ok
  | cons b blocks ih =>
    obtain ⟨left,right⟩ := safe b (by simp)
    have old := ih (fun t h => safe t (List.mem_cons_of_mem _ h))
    have new := gain_suffix old (fun i h => Or.inl (known i h)) lo hi left right
    refine ⟨new.legal, new.clean, ?_⟩
    intro i l r want
    apply new.writes i l r
    rcases want with want|⟨t,mem,hit⟩
    · exact .inl (.inl want)
    rcases List.mem_cons.mp mem with rfl|mem
    · exact .inr hit
    · exact .inl (.inr ⟨t,mem,hit⟩)

/-- A dyadic preparation is exactly the general centers construction. -/
theorem dyadic_pile (m p : Int) (k : Nat) : centers m p (2^k) = pile m p 0 k := by
  cases k with
  | zero => simp [centers, excess, depth, Nat.log2_zero]
  | succ k =>
    have pos := Nat.two_pow_pos k
    have nz : 2^(k+1)-1 ≠ (0:Nat) := by rw [Nat.pow_succ]; omega
    have d : depth (2^(k+1)) = k := by
      have h := (Nat.le_log2 nz (k:=k)).mpr (by rw [Nat.pow_succ]; omega)
      have l := (Nat.log2_lt nz (k:=k+1)).mpr (by rw [Nat.pow_succ]; omega)
      unfold depth
      omega
    have e : excess (2^(k+1)) = 2^k := by
      rw [excess, d, Int.natCast_pow]
      change (2:Int)^(k+1) - 2^k = 2^k
      rw [Int.pow_succ]
      omega
    have n : (2:Int)^k ≠ 0 := by
      have := width_pos 1 k (by decide)
      simp [width] at this; omega
    simp [centers, e, d, pile, shift, n, halve, width]

theorem gain_eq (c x p a : Int) (k : Nat) :
    gain c x p a k =
      centers (c+p*(a+2^k-1)) p (2^k) ++ [tip c x p a k] := by
  rw [dyadic_pile]
  have eq : c+p*(a+2^k-1) = middle c p a k := by
    rw [Int.mul_sub, Int.mul_one, Int.mul_add]
    unfold middle width
    omega
  rw [eq]; rfl

/-- Take the largest dyadic block at either end of one parity class.
When it fits exactly, emit only one block. -/
def bookends (a q : Int) (k : Nat) : List Block :=
  if q = 2^k then [(a,k)] else [(a,k), (a+2*(q-2^k),k)]

theorem bookends_cover {q : Int} (large : q ≤ 2*2^k)
    (c x p a j : Int) (lo : 0 ≤ j) (hi : j < q) :
    ∃ b ∈ bookends a q k, BlockSites c x p b.1 b.2 (2*c-x+p*(a+2*j)) := by
  by_cases before : j < 2^k
  · exact ⟨(a,k), by unfold bookends; split <;> simp, j,lo,before,rfl⟩
  · have ne : q ≠ 2^k := by omega
    refine ⟨(a+2*(q-2^k),k), by simp [bookends,ne], j-(q-2^k), by omega, show j-(q-2^k) < 2^k by omega, ?_⟩
    change _ = 2*c-x+p*(a+2*(q-2^k)+2*(j-(q-2^k)))
    rw [show a+2*(q-2^k)+2*(j-(q-2^k)) = a+2*j by omega]

theorem bookends_fit {q : Int} (fits : 2^k ≤ q) (pos : 0 < p)
    (left : 1 ≤ c+p*a-arm c x) (right : c+p*(a+2*(q-1))+arm c x ≤ (n:Int)) :
    ∀ b ∈ bookends a q k, Fits n c x p b := by
  have mono := Int.mul_le_mul_of_nonneg_left fits (show 0 ≤ p by omega)
  have common : 1 ≤ c+p*a-arm c x ∧ c+p*a+2*(p*q-p)+arm c x ≤ (n:Int) := by
    rw [Int.mul_add, Int.mul_left_comm p 2, Int.mul_sub, Int.mul_one] at right
    exact ⟨left, by omega⟩
  intro b mem
  have h : b = (a,k) ∨ b = (a+2*(q-2^k),k) := by
    unfold bookends at mem; split at mem <;> simp_all
  rcases h with rfl|rfl
  · simp only [Fits, lastCenter, width]; omega
  · simp only [Fits, lastCenter, width, Int.mul_add, Int.mul_left_comm p 2, Int.mul_sub]
    omega

def runSize (a b : Int) := (b-a)/2+1
def runPower (a b : Int) := (runSize a b).toNat.log2
def parityBlocks (a b : Int) :=
  if a ≤ b then bookends a (runSize a b) (runPower a b) else []
def gainBlocks (a b : Int) := parityBlocks a b ++ parityBlocks (a+1) b

private theorem run_power {b : Int} (le : a ≤ b) :
    (2:Int)^runPower a b ≤ runSize a b ∧ runSize a b ≤ 2*2^runPower a b := by
  have pos : 0 < runSize a b := by unfold runSize; omega
  have lo := Nat.log2_self_le (n:=(runSize a b).toNat) (by omega)
  have hi := Nat.lt_log2_self (n:=(runSize a b).toNat)
  rw [Nat.pow_succ] at hi
  have cast : (2:Int)^runPower a b = ((2^(runSize a b).toNat.log2 : Nat) : Int) := by
    rw [Int.natCast_pow]; rfl
  rw [cast]; omega

private theorem parity_length (a b : Int) : (parityBlocks a b).length ≤ 2 := by
  unfold parityBlocks bookends
  split
  · split <;> simp
  · simp

theorem gain_cost (a b : Int) : (gainBlocks a b).length ≤ 4 := by
  have := parity_length a b
  have := parity_length (a+1) b
  rw [gainBlocks, List.length_append]
  omega

private theorem parity_fits {b : Int} (pos : 0 < p)
    (fit : ∀ j, a ≤ j → j ≤ b → 1 ≤ c+p*j-arm c x ∧ c+p*j+arm c x ≤ (n:Int)) :
    ∀ z ∈ parityBlocks a b, Fits n c x p z := by
  unfold parityBlocks
  split
  · rename_i le
    apply bookends_fit (run_power le).1 pos (fit a (by omega) le).1
    exact (fit _ (by unfold runSize; omega) (by unfold runSize; omega)).2
  · simp

private theorem parity_covers {j b : Int} (c x p : Int)
    (lo : a ≤ j) (hi : j ≤ b) (par : (j-a)%2=0) :
    ∃ z ∈ parityBlocks a b, BlockSites c x p z.1 z.2 (2*c-x+p*j) := by
  have le : a ≤ b := by omega
  rw [parityBlocks, if_pos le]
  have result := bookends_cover (run_power le).2 c x p a ((j-a)/2)
    (by omega) (by unfold runSize; omega)
  rwa [show a+2*((j-a)/2) = j by omega] at result

/-- The full gain can be prepended after both clipped ends have been saved.
Here a..b is the interval after clipping, possibly empty. -/
theorem gain_complete {b : Int} (ok : Repairs n plan wanted)
    (known : ∀ i, Grid c p i ∨ Grid x p i → wanted i)
    (lo : 0 < arm c x) (hi : arm c x < p)
    (fit : ∀ j, a ≤ j → j ≤ b → 1 ≤ c+p*j-arm c x ∧ c+p*j+arm c x ≤ (n:Int))
    (saved : ∀ j, 1 ≤ 2*c-x+p*j → 2*c-x+p*j ≤ (n:Int) →
        j < a ∨ b < j → wanted (2*c-x+p*j)) :
    Repairs n ((gainBlocks a b).reverse.map (fun z => gain c x p z.1 z.2) ++ plan)
      (fun i => wanted i ∨ Grid (2*c-x) p i) := by
  have safe : ∀ z ∈ (gainBlocks a b).reverse, Fits n c x p z := by
    intro z mem
    rw [List.mem_reverse] at mem
    rcases List.mem_append.mp mem with mem|mem
    · exact parity_fits (by omega) fit _ mem
    · exact parity_fits (a:=a+1) (b:=b) (by omega) (fun j l => fit j (by omega)) _ mem
  have result := gain_blocks ok known lo hi _ safe
  refine ⟨result.legal,result.clean,?_⟩
  intro i l r hit
  apply result.writes i l r
  rcases hit with hit|⟨j,rfl⟩
  · exact .inl hit
  by_cases outside : j < a ∨ b < j
  · exact .inl (saved j l r outside)
  right
  by_cases par : (j-a)%2=0
  · obtain ⟨z,m,h⟩ := parity_covers (a:=a) (b:=b) c x p (by omega) (by omega) par
    exact ⟨z, List.mem_reverse.mpr (List.mem_append.mpr (.inl m)), h⟩
  · obtain ⟨z,m,h⟩ := parity_covers (a:=a+1) (b:=b) (j:=j) c x p (by omega) (by omega) (by omega)
    exact ⟨z, List.mem_reverse.mpr (List.mem_append.mpr (.inr m)), h⟩

def Clipped (n : Nat) (c x p j : Int) :=
  1 ≤ 2*c-x+p*j ∧ 2*c-x+p*j ≤ (n:Int) ∧
    (c+p*j-arm c x < 1 ∨ (n:Int) < c+p*j+arm c x)

/-- Any two clipped indices are at most one apart, so the deferred
repair set has at most two sites even before deduplication. -/
theorem clipped_pair {u v : Int} (hi : arm c x < p)
    (left : Clipped n c x p u) (right : Clipped n c x p v) : v ≤ u+1 := by
  have pos : 0 ≤ p := by unfold arm at hi; split at hi <;> omega
  by_cases near : v ≤ u+1
  · exact near
  have gap := Int.mul_le_mul_of_nonneg_left (show u+2 ≤ v by omega) pos
  rw [Int.mul_add] at gap
  unfold Clipped at left right
  unfold arm at hi left right
  by_cases lt : x < c <;> simp only [lt, ↓reduceIte] at hi left right <;> omega

#print axioms clipped_pair
#print axioms gain_eq
#print axioms gain_wrong
#print axioms gain_covers
#print axioms gain_allowed
#print axioms gain_length
#print axioms gain_suffix
#print axioms gain_blocks
#print axioms gain_cost
#print axioms gain_complete

end Crease.Lattice
