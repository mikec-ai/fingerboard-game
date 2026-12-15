import GateVersions

/-! Encode actual preparation histories using two references per pulse.
There is no factor recording the interleaving of different targets. -/
namespace Crease.Law.Gate.Version
noncomputable section
open Finset
open scoped Classical

variable {W : Type} [Fintype W] {p : ℕ}

abbrev Pin (m : Quota W p) := Option ((w : W) × Fin ((m.val w).val + 1))
abbrev Prep (W : Type) [Fintype W] (p : ℕ) :=
  Record W p (fun m => Pin m × Pin m)

theorem pin_count (m : Quota W p) : Fintype.card (Pin m) = Fintype.card W + p + 1 := by
  simp only [Pin,Fintype.card_option,Fintype.card_sigma,Fintype.card_fin,
    sum_add_distrib,m.property,sum_const,card_univ,nsmul_eq_mul,mul_one,Nat.cast_id]
  omega

theorem prep_count (W : Type) [Fintype W] (p : ℕ) :
    Fintype.card (Prep W p) ≤ 2^(p + Fintype.card W) * (Fintype.card W + p + 1)^(2*p) := by
  rw [pow_mul]
  exact record_count (fun m : Quota W p => Pin m × Pin m) _ (by
    intro m; simp only [Fintype.card_prod,pin_count,sq])

def encodePin (m : Quota W p) : (v : Ref W) →
    active (fun i => (m.val i).val) v → Pin m
  | none,_ => none
  | some (i,j),h => some ⟨i,j,Nat.lt_succ_of_le h⟩

def decodePin (m : Quota W p) : Pin m → Ref W
  | none => none
  | some ⟨i,j⟩ => some (i,j.val)

theorem decode_encode (m : Quota W p) (v : Ref W) (h) :
    decodePin m (encodePin m v h) = v := by cases v <;> rfl

variable [DecidableEq W]

def pack (l : List (Pulse W)) (h : l.length = p) : Prep W p :=
  let m := quota (book l).n ((total l).trans h)
  ⟨m,fun i =>
    let r := (book l).op i.1 i.2.val
    let ok := safe l i.1 i.2.val i.2.isLt
    (encodePin m r.1 ok.1,encodePin m r.2 ok.2)⟩

omit [DecidableEq W] in
def unpack (c : Prep W p) : Book W where
  n w := (c.1.val w).val
  op w i :=
    if h : i < (c.1.val w).val then
      let r := c.2 ⟨w,i,h⟩
      (decodePin c.1 r.1,decodePin c.1 r.2)
    else (none,none)

theorem unpack_op (l : List (Pulse W)) (h : l.length = p) (w : W) (i : ℕ)
    (hi : i < (book l).n w) :
    (unpack (pack l h)).op w i = (book l).op w i := by
  simp only [unpack,pack]
  rw [dif_pos (show i < ((quota (book l).n ((total l).trans h)).val w).val from hi)]
  simp only [decode_encode]

theorem unpack_holds (l : List (Pulse W)) (h : l.length = p) (x : W → Bool) (f : Hist W) :
    (unpack (pack l h)).Holds x f ↔ (book l).Holds x f := by
  have same : (unpack (pack l h)).n = (book l).n := rfl
  unfold Book.Holds
  rw [same]
  constructor <;> rintro ⟨base,step⟩ <;> refine ⟨base,fun w i hi => ?_⟩
  · simpa only [unpack_op l h w i hi] using step w i hi
  · rw [unpack_op l h w i hi]; exact step w i hi

theorem pack_sound (l r : List (Pulse W)) (hl : l.length = p) (hr : r.length = p)
    (same : pack l hl = pack r hr) : run l = run r := by
  funext x
  obtain ⟨f,ok⟩ := witness l x
  have ok' := (unpack_holds l hl x f).mpr ok
  rw [same,unpack_holds] at ok'
  have counts : (book l).n = (book r).n := congrArg (fun z => (unpack z).n) same
  rw [← unique l x f ok,← unique r x f ok',counts]

#print axioms prep_count
#print axioms pack_sound
end
end Crease.Law.Gate.Version
