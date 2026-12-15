import GateExact
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.GCongr

/-! Explicit finite parameters. No real limit calculation is needed. For
relative error 1/a take t ≥ max(4,δ,163a), s=2^t, d=2^δ, J=s³, T=s⁴d,
k=log₂ T, n=s+2k. Hence T is the number of low addresses, N=2^(n+k).
Each of the J slots in each row has s data bits and (d−1)s fixed ones. -/
namespace Crease.Law.Gate
noncomputable section
namespace Scale

def k (t δ : ℕ) := 4*t + δ
def n (t δ : ℕ) := 2^t + 2*k t δ
def f (t δ : ℕ) := (2^δ-1)*2^t
def L (t δ : ℕ) := n t δ + k t δ
def N (t δ : ℕ) := 2 ^ L t δ
def B (t δ : ℕ) := ((2*2^δ-1)*L t δ)/2
def J (t : ℕ) := (2^t)^3
def slots (t δ : ℕ) := 2^n t δ * J t

theorem power_square (t : ℕ) (large : 4 ≤ t) : t^2 ≤ 2^t := by
  induction t, large using Nat.le_induction with
  | base => decide
  | succ t h ih =>
    rw [Nat.pow_succ 2]
    nlinarith [Nat.mul_le_mul_right t h]

theorem low_size (t δ : ℕ) : 2^k t δ = J t * (2^t + f t δ) := by
  have p : 2^δ = (2^δ - 1) + 1 := by have h := Nat.one_le_two_pow (n:=δ); omega
  rw [k, Nat.pow_add, Nat.mul_comm 4 t, Nat.pow_mul, J, f]
  calc
    _ = (2^t)^4 * ((2^δ-1)+1) := by rw [← p]
    _ = _ := by ring

theorem size (t δ : ℕ) : N t δ = (slots t δ * 2^t) * 2^δ := by
  unfold N L k slots J
  rw [Nat.pow_add, Nat.pow_add 2 (4*t), Nat.mul_comm 4 t, Nat.pow_mul]
  ring

/-- Two-way detector and mask overhead is at most 74/s gates per slot.
The constant is deliberately loose. -/
theorem setup (t δ : ℕ) (small : δ ≤ t) :
    2^t * (2 * budget (n t δ) (k t δ) (J t * (2^(2^t) * 3))) ≤
      74 * slots t δ := by
  let s := 2^t
  let T := 2^k t δ
  let H := 2^n t δ
  have ps : 1 ≤ s := Nat.one_le_two_pow
  have ks : k t δ ≤ 5*s := by
    have tsmall : t < s := Nat.lt_two_pow_self
    unfold k; omega
  have ns : n t δ ≤ 11*s := by
    change s+2*k t δ ≤ 11*s
    omega
  have st : s ≤ T := Nat.pow_le_pow_right (by decide) (by unfold k; omega)
  have th : T ≤ H := Nat.pow_le_pow_right (by decide) (by unfold n; omega)
  have sh : H = 2^s * T * T := by
    unfold H T s n
    rw [two_mul,Nat.pow_add 2 (2^t),Nat.pow_add, Nat.mul_assoc]
  have hs : s^2 ≤ s^3 := Nat.pow_le_pow_right ps (by decide)
  have hi : s * (H * (2*n t δ+1)) ≤ 23 * (H * J t) := by
    calc
      _ ≤ s * (H * (23*s)) := by gcongr; omega
      _ = 23*(H*s^2) := by ring
      _ ≤ _ := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left H hs)
  have lo : s * (T * (2*k t δ+1)) ≤ 11 * (H * J t) := by
    calc
      _ ≤ s * (H * (11*s)) := by gcongr; omega
      _ = 11*(H*s^2) := by ring
      _ ≤ _ := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left H hs)
  have ms : s * (J t * (2^s * 3) * T) ≤ 3 * (H * J t) := by
    calc
      _ ≤ T * (J t * (2^s * 3) * T) := Nat.mul_le_mul_right _ st
      _ = _ := by rw [sh]; ring
  change s * (2 * (H * (2*n t δ+1) + T * (2*k t δ+1) + J t * (2^s * 3) * T)) ≤
    74 * (H * J t)
  rw [← Nat.mul_assoc, Nat.mul_comm s 2, Nat.mul_assoc, Nat.mul_add s, Nat.mul_add s]
  omega

theorem small_linear (a t δ : ℕ) (large : 4 ≤ t) (small : δ ≤ t)
    (precise : 163*a ≤ t) : a * (3*k t δ + 148) ≤ 2^t := by
  have : 3*k t δ + 148 ≤ 163*t := by unfold k; omega
  calc
    _ ≤ a * (163*t) := Nat.mul_le_mul_left a this
    _ = (163*a)*t := by ring
    _ ≤ t*t := Nat.mul_le_mul_right _ precise
    _ ≤ 2^t := by simpa only [pow_two] using power_square t large

theorem overhead (a t δ : ℕ) (pos : 1 ≤ a) (large : 4 ≤ t) (small : δ ≤ t)
    (precise : 163*a ≤ t) :
    a * L t δ * (2^t + 74) ≤ (a+1) * (2^t * 2^t) := by
  let s := 2^t
  let b := 3*k t δ
  have eps : a*(b+148) ≤ s := small_linear a t δ large small precise
  have bs : b ≤ s := by have := Nat.mul_le_mul_right (b+148) pos; omega
  have ls : L t δ = s+b := by unfold L n s b; omega
  rw [ls]
  change a*(s+b)*(s+74) ≤ (a+1)*(s*s)
  calc
    _ = a*(s*s) + (a*b)*s + 74*a*(s+b) := by ring
    _ ≤ a*(s*s) + (a*b)*s + 74*a*(s+s) := by gcongr
    _ = a*(s*s) + (a*(b+148))*s := by ring
    _ ≤ a*(s*s) + s*s := by gcongr
    _ = _ := by ring

theorem total (a t δ cost : ℕ) (pos : 1 ≤ a) (large : 4 ≤ t) (small : δ ≤ t)
    (precise : 163*a ≤ t)
    (upper : cost ≤ 2 * budget (n t δ) (k t δ) (J t * (2^(2^t) * 3)) + slots t δ) :
    a * 2^δ * L t δ * cost ≤ (a+1) * N t δ := by
  have setup₀ := setup t δ small
  have scaled : 2^t * cost ≤ (2^t+74) * slots t δ := by
    have := Nat.mul_le_mul_left (2^t) upper
    rw [Nat.mul_add] at this
    rw [Nat.add_mul]
    omega
  have over := overhead a t δ pos large small precise
  apply Nat.le_of_mul_le_mul_left _ (Nat.one_le_two_pow (n:=t))
  calc
    _ = 2^δ * (a*L t δ) * (2^t*cost) := by ring
    _ ≤ 2^δ * (a*L t δ) * ((2^t+74)*slots t δ) := Nat.mul_le_mul_left _ scaled
    _ = 2^δ * (a*L t δ * (2^t+74)) * slots t δ := by ring
    _ ≤ 2^δ * ((a+1)*(2^t*2^t)) * slots t δ := by gcongr
    _ = _ := by rw [size]; ring

#print axioms total
end Scale
end
end Crease.Law.Gate
