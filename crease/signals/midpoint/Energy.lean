import Mathlib.Combinatorics.Additive.Energy
import Mathlib.Data.Int.Interval
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.GCongr

open Finset
namespace Midpoint

/-! Equal sums on finite subsets of the integers. -/
abbrev Pair := ℤ × ℤ
abbrev Quad := Pair × Pair
abbrev Bag := Finset ℤ

def win (n : ℕ) : Bag := Ico 0 (n : ℤ)
@[simp] theorem mem_win {n : ℕ} {x : ℤ} :
    x ∈ win n ↔ 0 ≤ x ∧ x < n := mem_Ico
@[simp] theorem card_win (n : ℕ) : #(win n) = n := by simp [win, Int.card_Ico]

def collide (f : Pair → ℤ) (P Q : Finset Pair) : Finset Quad :=
  (P ×ˢ Q).filter (fun x => f x.1 = f x.2)

def fiber (f : Pair → ℤ) (P : Finset Pair) (v : ℤ) :=
  P.filter fun p => f p = v

theorem count_by {α β : Type} [DecidableEq β] {s : Finset α} {t : Finset β}
    {g : α → β} (h : ∀ i ∈ s, g i ∈ t) :
    #s = ∑ j ∈ t, #{i ∈ s | g i = j} := by
  rw [sum_card_fiberwise_eq_card_filter, filter_eq_self.2 h]

theorem histogram (f : Pair → ℤ) (P Q : Finset Pair) {t : Bag}
    (h : ∀ i ∈ P, f i ∈ t) :
    #(collide f P Q) = ∑ v ∈ t, #(fiber f P v) * #(fiber f Q v) := by
  rw [count_by (s := collide f P Q) (g := fun x => f x.1) (t := t)
    (fun i hi => h _ (mem_product.mp (mem_filter.mp hi).1).1)]
  refine sum_congr rfl fun v _ => ?_
  rw [← card_product]
  congr 1
  ext x
  simp only [collide, mem_filter, mem_product, fiber]
  grind

theorem collide_bound (f : Pair → ℤ) (P Q : Finset Pair) :
    2 * #(collide f P Q) ≤ #(collide f P P) + #(collide f Q Q) := by
  let t := P.image f ∪ Q.image f
  have hp : ∀ i ∈ P, f i ∈ t := fun i hi => mem_union_left _ (mem_image_of_mem f hi)
  have hq : ∀ i ∈ Q, f i ∈ t := fun i hi => mem_union_right _ (mem_image_of_mem f hi)
  rw [histogram f P Q hp, histogram f P P hp, histogram f Q Q hq, mul_sum, ← sum_add_distrib]
  exact sum_le_sum fun v _ => by simpa only [sq, mul_assoc] using two_mul_le_add_sq (#(fiber f P v)) (#(fiber f Q v))

def total (x : Pair) := x.1 + x.2
def diff (x : Pair) := x.1 - x.2
def rect (A B C D : Bag) := collide total (A ×ˢ B) (C ×ˢ D)
def boxQ (A : Bag) := rect A A A A
def E (A : Bag) := #(boxQ A)
def D (n : ℕ) := E (win n)

@[simp] theorem mem_rect {A B C D' : Bag} {x : Quad} :
    x ∈ rect A B C D' ↔
    x.1.1 ∈ A ∧ x.1.2 ∈ B ∧ x.2.1 ∈ C ∧ x.2.2 ∈ D' ∧
    x.1.1 + x.1.2 = x.2.1 + x.2.2 := by
  simp only [rect, collide, total, mem_filter, mem_product, and_assoc]

theorem energy_eq (A : Bag) : E A = addEnergy A A := (addEnergy_eq_card_filter A A).symm

theorem rearrange (A B : Bag) :
    #(rect A B A B) = #(collide diff (A ×ˢ A) (B ×ˢ B)) := by
  refine card_bij (fun x _ => ((x.1.1,x.2.1),(x.2.2,x.1.2))) ?_ ?_ ?_
  · rintro ⟨⟨a,b⟩,c,d⟩ h
    replace h := mem_rect.mp h
    simp only [collide, mem_filter, mem_product, diff]
    have he : a + b = c + d := h.2.2.2.2
    exact ⟨⟨⟨h.1,h.2.2.1⟩,h.2.2.2.1,h.2.1⟩,by omega⟩
  · rintro ⟨⟨a,b⟩,c,d⟩ _ ⟨⟨e,f⟩,g,h⟩ _ he
    simp only [Prod.mk.injEq] at *
    tauto
  · rintro ⟨⟨a,c⟩,d,b⟩ h
    refine ⟨((a,b),(c,d)),?_,rfl⟩
    simp only [mem_rect, collide, mem_filter, mem_product, diff] at *
    exact ⟨h.1.1.1,h.1.2.2,h.1.1.2,h.1.2.1,by omega⟩

theorem double_bound (A B : Bag) : 2 * #(rect A B A B) ≤ E A + E B := by
  unfold E boxQ
  rw [rearrange, rearrange, rearrange]
  exact collide_bound ..

theorem mixed_bound (A B C F : Bag) :
    4 * #(rect A B C F) ≤ E A + E B + E C + E F := by
  have h : 2 * #(rect A B C F) ≤ #(rect A B A B) + #(rect C F C F) :=
    collide_bound ..
  have := double_bound A B
  have := double_bound C F
  omega

theorem basic (A : Bag) {n : ℕ} (h : A ⊆ win n) :
    #A ^ 4 ≤ 2*n * E A := by
  have h' : ∀ x ∈ A ×ˢ A, x.1 + x.2 ∈ win (2*n) := by
    intro x hx
    obtain ⟨ha,hb⟩ := mem_product.mp hx
    have := mem_win.mp (h ha)
    have := mem_win.mp (h hb)
    rw [mem_win]
    omega
  have u := card_sq_le_card_mul_addEnergy A A (win (2*n))
  rw [filter_eq_self.2 h', card_product, card_win, ← energy_eq] at u
  convert u using 1
  ring

theorem dlow (n : ℕ) (hn : 0 < n) : n^3 ≤ 2 * D n := by
  have h := basic (win n) (n := n) Subset.rfl
  rw [card_win] at h
  apply Nat.le_of_mul_le_mul_left _ hn
  unfold D
  convert h using 1 <;> ring

theorem dpos {n : ℕ} (hn : 0 < n) : 0 < D n := by
  have h := dlow n hn
  have : 0 < n^3 := by positivity
  omega

theorem three_free (A B C F : Bag) : #(rect A B C F) ≤ #A * #B * #C := by
  rw [← card_product, ← card_product]
  refine card_le_card_of_injOn (fun x => (x.1,x.2.1)) ?_ ?_
  · intro x hx
    obtain ⟨ha,hb,hc,_⟩ := mem_rect.mp hx
    exact mem_product.mpr ⟨mem_product.mpr ⟨ha,hb⟩,hc⟩
  · rintro ⟨⟨a,b⟩,c,d⟩ hx ⟨⟨e,f⟩,g,h⟩ hy he
    simp only [mem_coe, mem_rect, Prod.mk.injEq] at *
    exact ⟨he.1,he.2,by omega⟩

theorem dhigh (n : ℕ) : D n ≤ n^3 := by
  simpa only [D, E, boxQ, card_win, pow_succ, pow_zero, one_mul] using
    three_free (win n) (win n) (win n) (win n)

end Midpoint
