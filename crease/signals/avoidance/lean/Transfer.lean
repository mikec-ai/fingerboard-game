import Packing
import Cyclic
import Address

/-!
A single selection works simultaneously for every separated target with
the stated constants that the input avoids. All shifts, all choices of
subsets of the shifted digits, and all closed-endpoint addresses are allowed.
-/

namespace Avoidance
open Mask
variable {I : Type} {P : I → ℝ} {e g δ : ℝ} {R M : ℤ} {B K Q : ℕ}

/-- Separated targets, including three well-spaced positions in a larger pattern. -/
structure Target (P : I → ℝ) (e g : ℝ) : Prop where
  span : ∀ i k, P i - P k ≤ 1
  long : ∃ i k, 2*(e+g) ≤ P i - P k
  two : ∀ u v : ℝ, ∃ i, e+g ≤ |P i-u| ∧ e+g ≤ |P i-v|

/-- This specification depends on the input and grid, never on the pattern. -/
structure Selection (E S : Finset ℝ) (δ e g : ℝ) (B K : ℕ) (R M : ℤ) : Prop where
  sub : S ⊆ E
  size : E.card ≤ 2*K*B*S.card
  he : 0 < e
  hg : 0 < g
  hδ : 0 < δ
  hb : δ ≤ B*δ
  hR : 1 ≤ (R : ℝ)
  grid : 4 ≤ (R : ℝ)*δ
  base : 2*(R : ℝ) ≤ (M : ℝ)
  arc : 4*(R : ℝ)*(1+2*e+g) ≤ g*((M : ℝ) - 2*R)
  unit : ∀ z ∈ S, 0 ≤ z ∧ z ≤ 1
  bracket : ∀ z ∈ S, Bracket E δ (B*δ) z
  sep : ∀ z ∈ S, ∀ w ∈ S, z ≠ w → (1+2*e+g)*(B*δ) ≤ e*(|z-w| - B*δ)

/-- Produce a selection from a packing bound at one coarser scale.
In the paper take δ=B^(-n), R=4B^n, M=A R. -/
theorem select (E : Finset ℝ) (hd : 0 < δ) (hB : 1 ≤ B) (hK : 1 ≤ K)
    (hu : ∀ x ∈ E, 0 ≤ x ∧ x ≤ 1)
    (hs : ∀ x ∈ E, ∀ y ∈ E, x ≠ y → δ ≤ |x-y|)
    (hQ : ∀ F : Finset ℝ, F ⊆ E →
      (∀ z ∈ F, ∀ w ∈ F, z ≠ w → B * δ ≤ |z-w|) → F.card ≤ Q)
    (hrich : 4 * Q ≤ E.card)
    (he : 0 < e) (hg : 0 < g)
    (hk : 1+2*e+g ≤ e*((K : ℝ)-2))
    (hR : 1 ≤ (R : ℝ)) (grid : 4 ≤ (R : ℝ)*δ)
    (base : 2*(R : ℝ) ≤ (M : ℝ))
    (arc : 4*(R : ℝ)*(1+2*e+g) ≤ g*((M : ℝ) - 2*R)) :
    ∃ S, Selection E S δ e g B K R M := by
  have hb : δ ≤ B * δ := le_mul_of_one_le_left hd.le (by exact_mod_cast hB)
  obtain ⟨S,sub,size,hbr,sep⟩ := richPacking E hd hB hK (fun z hz => (hu z hz).1) hs hQ hrich
  refine ⟨S,sub,size,he,hg,hd,hb,hR,grid,base,arc,fun z hz => hu z (sub hz),hbr,?_⟩
  intro z hz w hw hne
  linarith only [mul_le_mul_of_nonneg_right hk (hd.trans_le hb).le,
    mul_le_mul_of_nonneg_left (sep z hz w hw hne) he.le]

variable {E S : Finset ℝ}

theorem Selection.guard (h : Selection E S δ e g B K R M)
    (avoid : Avoids P E e) : Guard P E S 1 e g δ (B * δ) R M :=
  ⟨avoid,h.he,h.hg,zero_le_one,h.hδ,h.hb,h.hR,h.grid,h.base,h.arc,
    h.unit,h.bracket,h.sep⟩

theorem Selection.safe (h : Selection E S δ e g B K R M)
    (avoid : Avoids P E e) (ht : Target P e g) (j : ℤ) :
    Safe P e (↑(S.image (digit R M j))) := by
  intro b y hmem hy diff a l hl
  have rep : ∀ i, ∃ z ∈ S, digit R M j z = b i :=
    fun i => Finset.mem_image.mp (hmem i)
  choose z hz hzb using rep
  have fit (i : I) : (digit R M j (z i) : ℝ) ≤ y i ∧
      y i ≤ (digit R M j (z i) : ℝ) + 1 := by rw [hzb]; exact hy i
  by_contra! bad
  obtain ⟨i,k,hik⟩ := diff
  have eq := cyclicUnique (h.guard avoid) j ht.span ht.long ht.two
    (z := z) (fun t => hz t) fit hl bad i k
  exact hik (by rw [← hzb i, ← hzb k, eq])

/-- The cardinality and full avoidance conclusions for *the same* selected digits.
Every node may use a different shift and discard arbitrary children. -/
theorem Selection.transfer (h : Selection E S δ e g B K R M)
    (avoid : Avoids P E e) (ht : Target P e g) :
    (∀ j : ℤ, E.card ≤ 2*K*B*(S.image (digit R M j)).card ∧
      ∀ b ∈ S.image (digit R M j), 0 ≤ b ∧ b < M) ∧
    ∀ (shift : ℕ → ℤ → ℤ) (A : ℕ → ℤ → Set ℤ),
      (∀ n k, A n k ⊆ ↑(S.image (digit R M (shift n k)))) →
      ∀ x : I → ℝ, (∀ i, x i ∈ paths (fun _ => M) A) →
      ∀ a l : ℝ, 0 < l → ∃ i, e*l < |x i - (a+l*P i)| := by
  constructor
  · intro j
    rw [cyclicCard (h.guard avoid) j]
    refine ⟨h.size,?_⟩
    intro b hb
    obtain ⟨z,_,rfl⟩ := Finset.mem_image.mp hb
    exact digitBounds (h.guard avoid) _ _
  intro shift A ha
  have hM : (2 : ℝ) ≤ M := by linarith only [h.hR,h.base]
  have hm : 2 ≤ M := by exact_mod_cast hM
  obtain ⟨i,k,hlong⟩ := ht.long
  apply nested (fun _ => hm) _ ⟨i,k,by linarith only [hlong,h.hg]⟩
  intro n t b y hb
  exact h.safe avoid ht (shift n t) b y (fun u => ha n t (hb u))

#print axioms select
#print axioms Selection.transfer
end Avoidance
