import Transfer

/-!
Patterns of different lengths and with unequal individual tolerances may
use the same selection. Width 2e and two successive gaps 2g are uniform.
No program here presupposes the first level at which the pattern splits.
-/
namespace Avoidance
open Mask
variable {I : Type} {L U P : I → ℝ} {e g δ : ℝ} {R M : ℤ} {B K Q : ℕ}
variable {E S : Finset ℝ}

/-- The ordered triple is a subset of the windows. Others may overlap. -/
structure Windows (L U : I → ℝ) (e g : ℝ) : Prop where
  unit : ∀ i, 0 ≤ L i ∧ U i ≤ 1
  width : ∀ i, 2*e ≤ U i - L i
  triple : ∃ i j k, 2*g ≤ L j - U i ∧ 2*g ≤ L k - U j

def misses (L U : I → ℝ) (F : Set ℝ) : Prop :=
  ∀ a l : ℝ, 0 < l → ∀ x : I → ℝ, (∀ i, x i ∈ F) →
    ¬ ∀ i, a+l*L i < x i ∧ x i < a+l*U i

def strictMiss (L U : I → ℝ) (F : Set ℝ) : Prop :=
  ∀ a l : ℝ, 0 < l → ∀ x : I → ℝ, (∀ i, x i ∈ F) →
    ¬ ∀ i, a+l*L i ≤ x i ∧ x i ≤ a+l*U i

theorem Windows.target (h : Windows L U e g) (he : 0 < e)
    (hp : ∀ i, L i+e ≤ P i ∧ P i ≤ U i-e) : Target P e g := by
  obtain ⟨i,j,k,hij,hjk⟩ := h.triple
  have s : 2*(e+g) ≤ P j - P i := by linarith [(hp i).2, (hp j).1]
  have t : 2*(e+g) ≤ P k - P j := by linarith [(hp j).2, (hp k).1]
  refine ⟨?_, ⟨j,i,s⟩, ?_⟩
  · intro a b
    linarith [(h.unit a).2,(h.unit b).1,(hp a).2,(hp b).1]
  · intro u v
    have one : ∀ w : ℝ, |P j-w| < e+g →
        e+g ≤ w - P i ∧ e+g ≤ P k - w := by
      intro w hw
      obtain ⟨p,q⟩ := abs_lt.mp hw
      constructor <;> linarith
    by_cases mid : e+g ≤ |P j-u| ∧ e+g ≤ |P j-v|
    · exact ⟨j,mid⟩
    push_neg at mid
    have near : (e+g ≤ u-P i ∧ e+g ≤ P k-u) ∨
        (e+g ≤ v-P i ∧ e+g ≤ P k-v) := by
      rcases lt_or_ge |P j-u| (e+g) with hu | hu
      · exact Or.inl (one u hu)
      · exact Or.inr (one v (mid hu))
    by_cases left : e+g ≤ u-P i ∧ e+g ≤ v-P i
    · exact ⟨i, by linarith [left.1,neg_le_abs (P i-u)],
        by linarith [left.2,neg_le_abs (P i-v)]⟩
    push_neg at left
    refine ⟨k,?_,?_⟩
    · rcases near with hu|hv
      · exact hu.2.trans (le_abs_self _)
      · have h' : u-P i < e+g := by
          by_contra! h'
          exact not_lt_of_ge hv.1 (left h')
        linarith [le_abs_self (P k-u)]
    · rcases near with hu|hv
      · linarith [left hu.1,le_abs_self (P k-v)]
      · exact hv.2.trans (le_abs_self _)

/-- A closed hit can be covered by a closed subinterval of prescribed radius. -/
theorem recenter {u v a l x : ℝ} (he : 0 < e) (hl : 0 < l)
    (hw : 2*e ≤ v-u) (hx : a+l*u ≤ x ∧ x ≤ a+l*v) :
    ∃ p, (u+e ≤ p ∧ p ≤ v-e) ∧ |x-(a+l*p)| ≤ e*l := by
  by_cases h : x ≤ a+l*(u+e)
  · refine ⟨u+e,⟨le_rfl,by linarith⟩,abs_le.mpr ⟨?_,?_⟩⟩
    · linarith [hx.1]
    · linarith [mul_pos he hl]
  by_cases hv : a+l*(v-e) ≤ x
  · refine ⟨v-e,⟨by linarith,le_rfl⟩,abs_le.mpr ⟨?_,?_⟩⟩
    · linarith [mul_pos he hl]
    · linarith [hx.2]
  refine ⟨(x-a)/l, ⟨(le_div_iff₀ hl).mpr (by linarith),
    (div_le_iff₀ hl).mpr (by linarith)⟩,?_⟩
  rw [mul_div_cancel₀ _ hl.ne', show x-(a+(x-a)) = 0 by ring,abs_zero]
  exact (mul_pos he hl).le

theorem restrictMiss {F : Set ℝ} (hm : misses L U F)
    (hp : ∀ i, L i+e ≤ P i ∧ P i ≤ U i-e) : Avoids P F e := by
  intro a l hl x hx hits
  apply hm a l hl x hx
  intro i
  obtain ⟨u,v⟩ := abs_lt.mp (hits i)
  constructor
  · linarith only [u, mul_le_mul_of_nonneg_left (hp i).1 hl.le]
  · linarith only [v, mul_le_mul_of_nonneg_left (hp i).2 hl.le]

/-- A single selection works for every allowed tuple of windows and node shifts. -/
theorem Selection.windows (h : Selection E S δ e g B K R M)
    (w : Windows L U e g) (hm : misses L U E)
    (shift : ℕ → ℤ → ℤ) (A : ℕ → ℤ → Set ℤ)
    (ha : ∀ n k, A n k ⊆ ↑(S.image (digit R M (shift n k)))) :
    strictMiss L U (paths (fun _ => M) A) := by
  intro a l hl x hx hh
  choose p hp hw using fun i => recenter h.he hl (w.width i) (hh i)
  obtain ⟨i,hi⟩ := (h.transfer (restrictMiss hm hp) (w.target h.he hp)).2
    shift A ha x hx a l hl
  exact not_lt_of_ge (hw i) hi

#print axioms Windows.target
#print axioms recenter
#print axioms restrictMiss
#print axioms Selection.windows
end Avoidance

namespace Avoidance
open Mask
variable {e g δ : ℝ} {R M : ℤ} {B K Q : ℕ}

/-- End-to-end deterministic theorem. A *single* finite subpacking is
chosen before all tests, including the arity and the family of windows.
The output includes size, nonemptiness for the full tree, and exclusion
for any subtree. No Fourier or dimension theorem is a premise. -/
theorem finite_transfer (E : Finset ℝ) (npos : 0 < E.card)
    (hd : 0 < δ) (hB : 1 ≤ B) (hK : 1 ≤ K)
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
    ∃ S : Finset ℝ, S ⊆ E ∧
      ∀ (I : Type) (L U : I → ℝ), Windows L U e g → misses L U E →
      (∀ j : ℤ, E.card ≤ 2*K*B*(S.image (digit R M j)).card ∧
        ∀ b ∈ S.image (digit R M j), 0 ≤ b ∧ b < M) ∧
      ∀ shift : ℕ → ℤ → ℤ,
        (paths (fun _ => M) (fun n k => ↑(S.image (digit R M (shift n k))))).Nonempty ∧
        ∀ A : ℕ → ℤ → Set ℤ, (∀ n k, A n k ⊆ ↑(S.image (digit R M (shift n k)))) →
          strictMiss L U (paths (fun _ => M) A) := by
  obtain ⟨S,h⟩ := select E hd hB hK hu hs hQ hrich he hg hk hR grid base arc
  refine ⟨S,h.sub,?_⟩
  intro I L U w hm
  let P : I → ℝ := fun i => L i + e
  have hp : ∀ i, L i+e ≤ P i ∧ P i ≤ U i-e :=
    fun i => ⟨le_rfl, by dsimp [P]; linarith [w.width i]⟩
  have ok := restrictMiss hm hp
  refine ⟨(h.transfer ok (w.target he hp)).1,?_⟩
  intro shift
  refine ⟨?_,fun A => h.windows w hm shift A⟩
  have sn : S.Nonempty := by
    by_contra hn
    have sz := h.size
    rw [Finset.not_nonempty_iff_eq_empty.mp hn, Finset.card_empty, Nat.mul_zero] at sz
    omega
  obtain ⟨z,hz⟩ := sn
  have hM : (2 : ℝ) ≤ M := by linarith only [hR,base]
  have hm' : 2 ≤ M := by exact_mod_cast hM
  obtain ⟨x, hx, _⟩ := realize (M := fun _ => M)
    (A := fun n k => ↑(S.image (digit R M (shift n k))))
    (fun _ => hm') (fun n k => digit R M (shift n k) z)
    (fun n k => Finset.mem_image_of_mem _ hz)
    (fun n k => digitBounds (h.guard ok) (shift n k) z)
  exact ⟨x,hx⟩

#print axioms finite_transfer
end Avoidance
