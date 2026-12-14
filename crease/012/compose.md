---
type: Project Plan
title: Study 012 · Layered composition source
generated:
  by: openai/codex
  at: '2026-12-14T03:54:48.856Z'
superbee_updated_by: openai/codex
---
# Layered minimum from the two independent branches

[Compatibility and scope](compatibility.md) · [Review](../claude/lean.md) · [Study 012 proof](proof.md)

Reproduction appendix for the local Lean supplement. The two inputs are pinned. The four review modules stay on their owner's branch. Save the last fenced block as Compose.lean. Run the commands below in a fresh directory with Lean 4.19.0. The downloadable supplement includes both sets of selected source inputs and a one-command check. Rerunning from its extracted archive passed all 124 dependency checks.

This companion links the Study 012 mixed budget decision to a model tracking every original integer point through all-layer reflections. It also extends a bound on the two sign walks from unit panels to unequal widths.

## Inputs

Use Lean **4.19.0** with its standard library. No package download is required. The Study 012 source revision is 51ac0aba03e3d24a7c5a5c874bdc0ecb9967c0f1. Supply the following two source roots.

* `STUDY` points at the directory containing `crease/proof/` in the extracted Study 012 source. The 19 shared modules were checked at `836be7d032011d99bb89b96d7086fc2b5f69b53d`. The five Study 012 additions are named below.
* `REVIEW` points at the directory containing `crease/claude/proof/` in the extracted review source. The four additions are from `crease/claude-review` at **52f3351934abaf4bc96d18da8a49581ba98d953e**. Given a local Git repository containing this commit, the four files can instead be extracted without checking out another branch.

```sh
REVIEW=$(mktemp -d)
mkdir -p "$REVIEW/crease/claude/proof"
for m in Bridge Bounds Transfer GapBridge; do
  git -C /absolute/path/to/repository show \
    "52f3351934abaf4bc96d18da8a49581ba98d953e:crease/claude/proof/$m.lean" \
    > "$REVIEW/crease/claude/proof/$m.lean" || exit 1
done
```

## Clean build

Start in the directory containing this README and Compose.lean. Set `STUDY` and `REVIEW` to absolute paths as described above. Set `LEAN` to the absolute path of the Lean 4.19.0 executable. The following commands copy source files only into a fresh temporary directory. No script from either source tree is run.

```sh
(
  set -eu
  : "${STUDY:?set STUDY}" "${REVIEW:?set REVIEW}" "${LEAN:?set LEAN}"
  "$LEAN" --version
  dir=$(mktemp -d)
  printf 'Build directory %s\n' "$dir"
  cp Compose.lean "$dir/"
  cp "$STUDY"/crease/proof/*.lean "$dir/"
  for m in Bridge Bounds Transfer GapBridge; do
    cp "$REVIEW/crease/claude/proof/$m.lean" "$dir/"
  done
  cd "$dir"
  export LEAN_PATH="$PWD"
  sha256sum Compose.lean Slack*.lean Bridge.lean Bounds.lean GapBridge.lean Transfer.lean
  for m in Model Hereditary Extreme Pick Reduction Decision Schedule Coarsening \
           Peak Trim Bridge Bounds Transfer Light Ordinal Gap Index GapBridge \
           Directed Frontier Visibility Scan Strip Slack SlackBinary SlackSearch \
           SlackMixed SlackFixtures Compose; do
    "$LEAN" -o "$m.olean" "$m.lean" >>build.log 2>&1 || { cat build.log; exit 1; }
  done
  cat build.log
  test "$(grep -c "^'Crease" build.log)" -eq 124
  test "$(grep -c "^'Crease.Compatibility." build.log)" -eq 10
  if grep -Ev "^'Crease.* (does not depend on any axioms|depends on axioms: \\[propext, (Classical.choice, )?Quot.sound\\])$" build.log; then
    exit 1
  fi
)
```

Expected output includes 114 dependency reports for 28 input modules, then ten for `Crease.Compatibility`. The check accepts only standard proof dependencies and fails on warnings. It compiles the fixture module without running its driver.

## Results and limits

* `layered_budget` characterizes acceptance by existence of one compatible assignment and a complete layered execution within the budget.
* `minimum_exact` and `minimum_none` verify an executable reference returning the minimum number of turns or impossibility. It checks all budgets below the initial panel count. Every successful turn strictly reduces that count in the corresponding reduced history.
* `erase_widths` preserves the length of a successful history on replacing all gaps by one. `layered_ordinal_walk` then bounds the sum of the two walk ranges by the turn count for any positive integer widths. Use the parity of **mark indices** even when physical positions have different parity.
* `direct_geometry`, `indexed_left` and `indexed_right` justify replacing a direct geometry test by a cached gap query when its room and boundary conditions hold. `project_left` and `project_right` show equality of allowed-sign updates at each surviving mark of a plausible opening.

The layered model allows either side to move. Length equivalence is existential and does not identify the chosen sides or world senses with an emitted JavaScript plan. No complexity guarantee, JavaScript verification, time measurement, layer order, thickness or continuous collision result is implied. The fast implementation remains separately tested.

## SHA-256 of the checked inputs and composition

```text
9ee9349b7cc42641456d53f3ee98cb639df8103bd14d1dade3e8f872750795b5  Compose.lean
3cd2a9ac1eec5c17c7b46e4cac56da4b0b8bfd813ad42e323ab3d8f32f4f4a8a  Slack.lean
2bb13b43787b2edb1d046a20d44d1dffc432f9da9a5bb9f0db99a75498eaaf65  SlackBinary.lean
6c012c23753ba96e212cdd80d0bd17b83951d8702b93679726e7580ef489f473  SlackFixtures.lean
ea2967b3840f80990e37e7d8c71cfd0c0d555bd61e679c2d8aa14bdcb0b42179  SlackMixed.lean
488f048fbc355e8a14c476d8dc70e250721df2125b192926e4484ef0fe53814e  SlackSearch.lean
b7ca38813f69923a47656a230114fb8e09926b8c6a1a2a8454b11f977a2f4638  Bridge.lean
3b873b5a6e11d8fd8fce6059a86a3e5bbba1fd9d3c0120616bb4547323446a85  Bounds.lean
201521ab3f3d4722cb49618010249283ba2d83e127bec29ebed3d60432c85030  GapBridge.lean
ee2edaf1027d63d5bd9f92f4177b611b38ae8bf497609129e9e33492b26752ed  Transfer.lean
```

## Composition source

```lean
import Bounds
import GapBridge
import Transfer
import SlackBinary
import SlackFixtures

namespace Crease.Compatibility
open Crease.Mixed Crease.Ordinal Crease.Slack Crease.Layered Crease.Bounds

variable {p : Strip} {pins : Marks} {x y k n : Nat} {ms : Moves} {ws : List Nat}

def LayeredCost (p : Strip) (pins : Marks) (x y k : Nat) : Prop :=
  ∃ s, Agrees p.m pins s (p.P x) (p.P y) ∧ Folds p.m s (p.P x) (p.P y) flat k

theorem layered_budget (xy : x < y) (yn : y ≤ p.n) :
    mixed (gap p) x y (demands p pins) k = true ↔
    ∃ j, j ≤ k ∧ LayeredCost p pins x y j := by
  rw [mixed_budget_iff xy yn]
  constructor
  · rintro ⟨s, moves, ok, run, size⟩
    exact ⟨moves.length, size, s, ok, bridge.mpr ⟨moves,run,rfl⟩⟩
  · rintro ⟨j, le, s, ok, run⟩
    obtain ⟨moves, hist, len⟩ := bridge.mp run
    exact ⟨s, moves, ok, hist, by omega⟩

theorem erase_widths (path : Trace p x y ms ws) :
    ∃ moves, History (fun _ => true) (p.s ∘ p.P) x y moves ∧ moves.length = ms.length := by
  induction path with
  | done =>
    refine ⟨[], .done ?_, rfl⟩
    rintro ⟨i, _, _, _⟩
    omega
  | left turn room _ ih =>
    obtain ⟨tail, run, size⟩ := ih
    obtain ⟨xh,c,eq,_,_,mirror⟩ := turn
    refine ⟨(_,true)::tail, .turn ⟨⟨xh,by omega,rfl,fun _ _ _ _ _ _ => rfl⟩,?_⟩ room run, by simp [size]⟩
    intro i j xi ih _ sum _
    exact (mirror i j xi ih sum).2
  | right turn room _ ih =>
    obtain ⟨tail, run, size⟩ := ih
    obtain ⟨hy,a,eq,_,_,mirror⟩ := turn
    refine ⟨(_,false)::tail, .turn ⟨⟨by omega,hy,rfl,fun _ _ _ _ _ _ => rfl⟩,?_⟩ room run, by simp [size]⟩
    intro i j _ ih jy sum _
    exact (mirror i j (by omega) ih sum).2

theorem layered_ordinal_walk (xy : x < y) (yn : y ≤ p.n)
    (run : Folds p.m p.s (p.P x) (p.P y) flat k) :
    ∃ d e, Within (p.s ∘ p.P) 0 x y d ∧ Within (p.s ∘ p.P) 1 x y e ∧ d+e ≤ k := by
  obtain ⟨ms, hist, len⟩ := bridge.mp run
  obtain ⟨ws, trace⟩ := (trace_iff xy yn).mp hist
  obtain ⟨moves, unit, size⟩ := erase_widths trace
  rw [← len, ← size]
  exact walk_bound (fun _ _ _ => rfl) unit

theorem shape_bound (shape : Shape n ws) : ws.length < n := by
  induction shape with
  | done => decide
  | turn _ _ _ ih => simp only [List.length_cons]; omega

theorem length_bound (xy : x < y) (yn : y ≤ p.n)
    (run : LayeredCost p pins x y k) : k < y-x := by
  obtain ⟨s, _, folds⟩ := run
  obtain ⟨moves, hist, len⟩ := bridge.mp folds
  obtain ⟨ws, trace⟩ := (trace_iff (p:={p with s:=s}) xy yn).mp hist
  rw [← len, ← trace.shape.2]
  exact shape_bound trace.shape.1

-- An executable cost decoder over the already verified budget decision.
def minimum (g : Nat → Nat) (x y : Nat) (allowed : Crease.Slack.Allowed) : Option Nat :=
  ((List.range (y-x)).filter (mixed g x y allowed)).min?

theorem minimum_exact (xy : x < y) (yn : y ≤ p.n) :
    minimum (gap p) x y (demands p pins) = some k ↔
    LayeredCost p pins x y k ∧ ∀ j, LayeredCost p pins x y j → k ≤ j := by
  rw [minimum, List.min?_eq_some_iff']
  simp only [List.mem_filter, List.mem_range, layered_budget xy yn]
  constructor
  · rintro ⟨⟨_, j, le, run⟩, least⟩
    have all : ∀ i, LayeredCost p pins x y i → k ≤ i :=
      fun i hist => least i ⟨length_bound xy yn hist, i, Nat.le_refl _, hist⟩
    have := all j run
    exact ⟨(show j=k by omega) ▸ run, all⟩
  · rintro ⟨run, least⟩
    refine ⟨⟨length_bound xy yn run, k, Nat.le_refl _, run⟩, ?_⟩
    rintro i ⟨_, j, le, hist⟩
    exact Nat.le_trans (least j hist) le

theorem minimum_none (xy : x < y) (yn : y ≤ p.n) :
    minimum (gap p) x y (demands p pins) = none ↔ ¬ ∃ j, LayeredCost p pins x y j := by
  rw [minimum, List.min?_eq_none_iff]
  constructor
  · rintro empty ⟨j, run⟩
    have mem : j ∈ (List.range (y-x)).filter (mixed (gap p) x y (demands p pins)) := List.mem_filter.mpr ⟨List.mem_range.mpr (length_bound xy yn run),
      (layered_budget xy yn).mpr ⟨j,Nat.le_refl _,run⟩⟩
    rw [empty] at mem
    contradiction
  · intro fail
    apply List.eq_nil_iff_forall_not_mem.mpr
    intro j mem
    obtain ⟨i, _, run⟩ := (layered_budget xy yn).mp (List.mem_filter.mp mem).2
    exact fail ⟨i,run⟩

#print axioms layered_budget
#print axioms erase_widths
#print axioms layered_ordinal_walk
#print axioms minimum_exact
#print axioms minimum_none
end Crease.Compatibility

namespace Crease.Compatibility
open Crease.Mixed Crease.Ordinal Crease.Slack Crease.GapBridge

variable {p : Strip} {x y h i k r : Nat} {g : Nat → Nat} {left : Bool}

-- Under the runtime room guard, the indexed lookup can replace a
-- direct geometry scan. No sign facts enter this equivalence.
theorem direct_geometry (pos : 0 < k) (room : k ≤ r) :
    geometry g h k left = true ↔ Gap.Direct g h k r left := by
  simp only [geometry, Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq,
    Gap.Direct, Gap.Pair, Gap.outer, room, true_and, show h+k-1 = h+(k-1) by omega]
  apply and_congr
  · constructor
    · intro all d small
      have := (all (d+1) (by omega)).resolve_left (by omega)
      rwa [show h-(d+1) = h-1-d by omega, show h+(d+1)-1 = h+d by omega] at this
    · intro all d small
      by_cases zero : d = 0
      · exact Or.inl zero
      have := all (d-1) (by omega)
      rw [show h-1-(d-1) = h-d by omega, show h+(d-1) = h+d-1 by omega] at this
      exact Or.inr this
  · cases left <;> simp

theorem indexed_left (yn : y ≤ p.n) (xh : x < h) (room : 2*h ≤ x+y) :
    geometry (gap p) h (h-x) true = Gap.query (gap p) h (h-x) (y-h) (Gap.index (gap p) p.n h) true := by
  apply Bool.eq_iff_iff.mpr
  rw [query_left p yn xh (by omega), left_direct p yn, direct_geometry (r:=y-h) (by omega) (by omega)]
  simp [xh]

theorem indexed_right (yn : y ≤ p.n) (hy : h < y) (room : x+y ≤ 2*h) :
    geometry (gap p) h (y-h) false = Gap.query (gap p) h (y-h) (h-x) (Gap.index (gap p) p.n h) false := by
  apply Bool.eq_iff_iff.mpr
  rw [query_right p yn hy (by omega) (by omega), right_direct p yn, direct_geometry (r:=h-x) (by omega) (by omega)]
  simp [hy]

-- The allowed-set update agrees at every surviving mark. For an
-- unpaired mark, the terminal inequality puts its reflection at or
-- beyond the opposite edge, so it keeps its old allowed set.
private theorem monotone (p : Strip) {i j : Nat} (ij : i ≤ j) : p.P i ≤ p.P j := by
  rcases Nat.eq_or_lt_of_le ij with e | lt
  · exact e ▸ Nat.le_refl _
  · exact Nat.le_of_lt (p.inc lt)

theorem project_left (yn : y ≤ p.n) (hi : h < i) (iy : i < y)
    (geo : Plausible p.m (p.P x) (p.P y) (p.P h))
    (dir : 2*p.P h ≤ p.P x + p.P y) (f : Crease.Mixed.Allowed) (b : Bool) :
    project (fun j => f (p.P j)) h (h-x) i b =
    push f (p.P x) (p.P y) (p.P h) (p.P i) b := by
  let probe : Strip := {p with s := fun u => decide (u < p.P h)}
  have valid : Valid probe.m probe.s (p.P x) (p.P y) (p.P h) := plausible_iff_valid.mp geo
  obtain ⟨⟨xh, c, eq, _, edge, pairs⟩, room⟩ := (left_iff (p:=probe) (x:=x) (h:=h) yn).mpr ⟨valid,dir⟩
  change 2*p.P h ≤ p.P x + p.P c at edge
  by_cases inside : i < c
  · have pair : p.P (2*h-i) + p.P i = 2*p.P h :=
      (pairs (2*h-i) i (by omega) (by omega) (by omega)).1
    have := p.inc (show x < 2*h-i by omega)
    have := p.inc (show 2*h-i < y by omega)
    simp [project,push,show ¬ (i ≤ h-(h-x) ∨ h+(h-x) ≤ i) by omega,
      show 2*p.P h-p.P i = p.P (2*h-i) by omega, show p.P x < p.P (2*h-i) by omega,
      show p.P (2*h-i) < p.P y by omega]
  · have := monotone p (show c ≤ i by omega)
    simp [project,push,show h+(h-x) ≤ i by omega,show ¬ p.P x < 2*p.P h-p.P i by omega]

theorem project_right (yn : y ≤ p.n) (xi : x < i) (ih : i < h)
    (geo : Plausible p.m (p.P x) (p.P y) (p.P h))
    (dir : p.P x + p.P y ≤ 2*p.P h) (f : Crease.Mixed.Allowed) (b : Bool) :
    project (fun j => f (p.P j)) h (y-h) i b =
    push f (p.P x) (p.P y) (p.P h) (p.P i) b := by
  let probe : Strip := {p with s := fun u => decide (u < p.P h)}
  have valid : Valid probe.m probe.s (p.P x) (p.P y) (p.P h) := plausible_iff_valid.mp geo
  obtain ⟨⟨hy, a, eq, _, edge, pairs⟩, room⟩ := (right_iff (p:=probe) (x:=x) (h:=h) yn).mpr ⟨valid,dir⟩
  change p.P a + p.P y ≤ 2*p.P h at edge
  by_cases inside : a < i
  · have pair : p.P i + p.P (2*h-i) = 2*p.P h :=
      (pairs i (2*h-i) inside ih (by omega)).1
    have := p.inc (show x < 2*h-i by omega)
    have := p.inc (show 2*h-i < y by omega)
    simp [project,push,show ¬ (i ≤ h-(y-h) ∨ h+(y-h) ≤ i) by omega,
      show 2*p.P h-p.P i = p.P (2*h-i) by omega, show p.P x < p.P (2*h-i) by omega,
      show p.P (2*h-i) < p.P y by omega]
  · have := monotone p (show i ≤ a by omega)
    simp [project,push,show i ≤ h-(y-h) by omega,show ¬ 2*p.P h-p.P i < p.P y by omega]

#print axioms direct_geometry
#print axioms indexed_left
#print axioms indexed_right
#print axioms project_left
#print axioms project_right
end Crease.Compatibility

```
