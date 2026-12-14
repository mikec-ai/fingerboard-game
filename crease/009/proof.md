---
type: Project Plan
title: Study 009 · A universal minimum for peak load
generated:
  by: openai/codex
  at: '2026-12-14T01:59:16.403Z'
superbee_updated_by: openai/codex
---
# A universal minimum for peak load

[Study](../study-009.md) · [Independent challenge](review.md) · [Common schedule](../study-008.md) · 14 December 2026

**Claim tested.** Does one successful history minimize the heaviest simultaneous group of new bends for every nonnegative integer weight profile? A single pair split by another successful history would falsify this. Put unit weight on each member and zero everywhere else. The common script would cost two while the competitor costs one. That two-mark experiment also explains why testing only unit weights on *all* marks could miss a problem.

## Geometry-free theorem

In `crease/proof/Coarsening.lean` each mark observes one root bit XOR its individual parity. Root bits can vary independently. Crease.Block.included_iff establishes that A's possible sign words are contained in B's exactly when every pair sharing a root in B shares one in A and its relative XOR agrees. Use the constant zero root assignment to determine relative parity, then change just one root in A to disprove a purported split. Conversely, choose the one consistent value on each used root of B. The argument does not require a finite mark type.

Crease.Block.peak_le deduces peak monotonicity. For any choice of representative marks, the union of their B groups lies inside the union of their A groups. Summation uses natural weights and counts a mark once even when several picks hit the same group. The maximum over individual representatives gives peak load, with zero for an empty list. One should supply each original mark once. A list containing duplicates counts that input multiplicity.

## Bridge to arbitrary histories

In `crease/proof/Peak.lean`, History records both hinge and moving side. The history_iff lemma connects its existence to the unrestricted reduced Route. Either side may move on a midpoint tie. The follow function maps an original mark to its eventual hinge. A point on the moving side reflects through the hinge and toggles its polarity. The stationary side keeps its coordinate. The model uses integer positions, irrespective of intervening unmarked coordinates.

Two induction lemmas supply the connection. Realize allows any independent choices of hinge signs on a successful history while retaining the hinge list and moving sides. Recover reconstructs every original mark's sign from the selected hinge label and reflection parity. The chosen script from Study 008 works with every feasible complete labeling. Hence Crease.Mixed.script_included embeds all observations of each successful competitor into those of the chosen script. No reachability of arbitrary coarsenings is assumed.

Crease.Mixed.minimum_peak proves that whenever pins admit a solution the chosen script has a pin-compatible labeling and attains minimum peak simultaneously for every list of marked positions and every natural weighting. The comparison includes competitors feasible under other labelings. **Apply the inclusion argument before imposing pins.** Two unrelated roots fixed to M would otherwise seem linked.

Crease.Mixed.covered_le gives the stronger pointwise bound for every selection of representatives. A direct corollary is monotonicity of each sum of the largest k loads, padding with zeroes. Pick one representative per chosen top group. The same choices hit at most k competitor groups and cover at least the same weight. Lean proves the pointwise bound. The passage to sorted sums is this separate argument.

## Checks and limitations

- Lean 4.19.0, source based on 2686b6f. From `crease/proof` use a new empty directory for LEAN_PATH. Run `lean -o "$LEAN_PATH/$m.olean" "$m.lean"` successively for Model, Hereditary, Extreme, Pick, Reduction, Decision, Schedule, Coarsening and Peak. The two new modules have SHA-256 prefixes 93870d68 and f4a27478. All five printed theorems depend only on propext and Quot.sound, plus Classical.choice except for Block.peak_le.
- Evaluated with Lean on the open span 0–4, marked at 1,2,3, weights 7,2,5. The selected script has peak seven. Choosing the midpoint first gives peak twelve with either side moving. Selecting marks 1 and 3 together covers twelve on all three histories, including when they hit a single shared group. The [independent search](review.md) challenges the link to original vertices.
- This proof covers the mathematical reduced model. The optimized implementation, the translation from coordinates to gap ranks, run time and actual material load require separate evidence. The objective counts newly bent marks. It ignores thickness, collision forces and any signed cancellation. The theorem does not optimize length among schedules satisfying a cap, nor imply that minimizing peak determines a unique schedule.

## Follow-up · Shortest histories on unequal panels

[Comparator](baseline.md) · [Prior work](../papers/related.md). A separate extension to the proof concerns length. A fixed history on a fully assigned strip restricts to any closed subinterval at no greater length. Boundaries are free paper edges, including cuts landing exactly on marks or strictly inside a gap. The surviving interior marks retain their original signs. This statement is independent of the peak objective.

- Crease.Mixed.reflect_history transports a history across two intervals related by reflection and inversion of the signs at marks. Each hinge is reflected, every moving side is reversed, and the move count stays equal.
- Crease.Mixed.trim uses induction on the history. If the old hinge lies outside the new open interval, the subproblem can skip that move. It either sits inside the original survivor or reflects into the survivor. If the hinge sits inside the new interval, keep the turn and recompute which side should move. Its retained subinterval is covered by the preceding argument even when the shorter side switches. Either choice at an exact tie is allowed.
- Crease.Mixed.deeper lets any deeper valid hinge on the same legal moving side replace the first move at no greater cost. Its new survivor is nested within the original survivor, so trim applies to the tail. Applying this argument to an optimum at each successive shorter interval justifies keeping the deepest valid hinge from each side for fixed labels. The recursive pruning argument is a corollary. Lean verifies the substitution itself. No ordering between opposite-side alternatives follows, and the theorem does not choose the best completion of unknown labels.

**Switching fixture.** Start with gaps [2,1,1,2,3] and signs MMVV at coordinates [2,3,4,6]. Fold left at 3, 4 and 6 with senses M,V,V. Restrict to [0,5], which cuts through a panel. Gaps become [2,1,1,1] and signs MMV. The same first hinge at 3 now turns the right side. Finish by turning right at 2, both senses M. On [0,3] only the last turn is needed. Node 24's independent vertex oracle allowed and replayed all three histories. A proof keeping the original moving side fixed would fail on the middle example.

For the additional theorem checks compile Trim after Peak as above. The SHA-256 prefix is a56dd70e. Reflection reports propext and Quot.sound. Restriction and substitution additionally report Classical.choice. These results concern the exact reduced geometry and do not verify the optimized source, its asymptotic bound or originality.
