---
type: Project Plan
title: Study 008 · Why either extreme works
generated:
  by: openai/codex
  at: '2026-12-14T01:32:26.010Z'
superbee_updated_by: openai/codex
---
# Why either extreme works · Study 008 review

[Study](../study-008.md) · [Earlier results](../study-007.md) · [Grooming](../grooming.md)

## Adversarial reading

The [Akitaya et al. published paper](https://thaijmath.com/index.php/thaijmath/article/download/1563/1523#page=10), §3 pp. 1034–1036, Lemma 3.1 and Theorem 3.2, justifies choosing a plausible crease nearest either end in physical distance. Its proof uses only the absence of an earlier plausible crease on the chosen side. This suggests a comparison-only variant. Credit the published argument and [Arkin et al. §4](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=11), including their earlier observation about preserving the order of lengths. The variant below is a deduction under those ideal all-layer rules. See [priority screen](priority.md) for antecedents and uncertainty.

**Restriction.** Fix a complete assignment realized by a successful sequence. Retain any contiguous portion of the original sheet. Every turn at a hinge strictly inside its current projection still bends the retained crossing layers at marked joints. A turn outside or at the boundary moves either all or none of the portion. Omit such a turn and track the reflected coordinate frame if needed, reversing later moving sides and world senses under reflection. Positive rigid panels ensure that no unbent retained joint is lost. Restriction also works when cutting an endpoint inside a panel. This is why the first internal fold can be studied in the original frame even if earlier folds carried the entire portion.

**Extreme rule.** Let P=d be the leftmost geometrically plausible left turn, measured from 0 in the current strip, so 2d is within the strip. Plausibility means that interior marks strictly between 0 and 2d reflect in pairs about P, excluding P itself. Restrict a successful full assignment to [0,2d]. Its first internal turn Q must be plausible there. Otherwise a still-straight mark would be trapped inside a rigid panel. The reflected position 2d−Q is also plausible there by the symmetry of the marks about P. If Q differs from P, one of this pair is strictly between 0 and d. Its tested overlap sits entirely inside [0,2d], so it also supplies an earlier plausible left turn on the whole strip, a contradiction.

Thus every feasible full assignment pairs opposite signs about P. Conversely we can take P first and continue with the restriction of the original successful sequence to the stationary remainder. All overlaid straight marks agree in world orientation, and the moving endpoint adds no crossing layer at its exact contact. The rightmost right turn has the symmetric argument. This justifies either extreme without comparing the two distances. An arbitrary plausible hinge need not work. Four equal panels admit all eight complete sign words, but imposing the center first admits only four.

## Consequence for the implementation

Study 007 merges streams by distance. Cursors can cross. A rejection stays rejected in that direction while its own end is fixed, since the opposite end can only remove room. A changed own end retires every earlier position through the consuming hinge. The directed midpoint belongs to the left on ties. The right candidate can then be discarded even at equality because the left stream already considered that position or would win the tie. Strict interior gap matches are essential. Widths [1,2] allow one bend even though the terminal gaps differ.

The new `crease/mixed/ordinal.ts` reuses the even radii and directional predicate. Sweep left hinges once in increasing order, immediately taking each plausible turn or rejecting a sign conflict. After exhaustion no surviving left turn is plausible. Shrinking from the right cannot create one. Sweep right hinges in decreasing order. A failure to reach a single remaining panel rejects. The right sweep cannot be the first to take an exact midpoint since a successful center would also pass the left test. All marked positions must bend, including every unknown sign.

Neither sweep adds widths. Their geometry depends solely on the weak ordering of individual gaps, including ties. Widths [3,1,1,5,5] and [4,2,2,5,5] have the same ordering. On four unknowns the physical policy chooses 2,3,4 and 4,2,3 respectively. Both admit the same ordinal witness 2,3,4. Use homogeneous positive safe-integer widths, positive BigInts, or externally supplied positive ranks preserving all equalities and comparisons. The total may exceed the safe-integer range. The number of comparisons is linear. Ranking external data and the bit cost of BigInt comparisons are separate. The original vertex checker takes safe integer totals, so check an order-equivalent ranked instance for very large inputs.

## Attempts to break the argument

- Ran `node --test crease/mixed/ordinal.test.ts` and the Crease typecheck. Four tests cover both sign directions, 81 labeling pairs, endpoint cases, invalid representations, overflowing totals and exact widths differing by one beyond 2^4096.
- Repeated the frozen ternary census in Study 007 order. For each input compare ordinal feasibility with unrestricted vertex search and replay the result. All 292,602 agreed, 99,603 feasible. Compared with the physical planner, 89,811 complete answer objects differed, including different failure prefixes. Output SHA-256 over JSON.stringify([strip,ordinal(strip)]) plus LF was `d20fc80fccca34bb208f7079045eec716d7780e129023b299fddfe58be5730d5`.
- Independent Python scratch search, using vertex-chain coordinates and bitsets of full assignments. All 9,837 gap tuples with one through seven marks and gaps in {1,2,3} cover 1,007,766 full labelings. Of those, 120,118 succeeded. For each geometry, test each directed extreme when present, including ties. All 14,456 directed checks preserved the entire feasible set, including geometries with zero feasible labels. Opposite extremes had different distances on 3,488 geometries. Some arbitrary plausible hinge lost at least one labeling on 1,433 geometries. Both TypeScript planners reproduced the resulting full-label masks.

**Bitset reproduction.** For each chain recursively enumerate coordinates of straight joints. Reject any move splitting an open panel. Intersect the labeling constraints at all newly bending joints after orientation correction for each possible world sense. Union the two sense masks, intersect with the child solutions after mapping x to |x−h| and union over hinges. A finished chain admits every assignment to the already bent marks, with those past constraints accounted for by its ancestors. Cache by vertex tuple per length. To test the extremes, compute geometric symmetry directly from original coordinates, omitting both endpoints. Compare each selected first branch mask with the union over all branches.

For the digest enumerate increasing n, then gap tuples in lexicographic order. A full assignment encodes M as one, V as zero, first mark least significant. Bit i of the result means assignment i succeeds. Concatenate raw gap bytes, a zero byte and the mask in little-endian bytes padded to max(1,2^n/8) for each tuple. SHA-256 was `e1092c25c51f199757413ae0f7e559dd9c281ec484a309541e9d1e5b7f6ac2ac`. These are finite checks. The argument for every positive ordered gap sequence is distinct from a formal proof about the executable.

## Integration · What the formal result covers

Rebuilt with Lean 4.19.0 using `node crease/proof/check-decision.mjs` on 14 December 2026. All eight reported results passed the axiom checks. The 292,602 decisions matched unrestricted vertex search. The 1,220 all-free schedules, including failure results, matched the ordinal planner by hinge index. Successful ordinal schedules for partially specified labels matched those same indices.

- `Crease.Mixed.Route` in Model.lean permits any geometrically and sign-compatible hinge. It retains the longer side, allowing either half on ties. It describes reduced intervals in natural coordinates. Passing from a full layered execution to this model uses the all-layers reduction argument.
- `Crease.Mixed.hereditary` establishes a valid first hinge for every marked subinterval of a successful full assignment. The forced extreme, sign transfer, and restoration lemmas yield `decision_iff`, equivalence of the executable Boolean decision to existence of a compatible full route. The reference enumerates positions directly. Its cost is separate from the [indexed algorithm](radii.md).
- `Crease.Mixed.universal` proves one geometry-only script serves every feasible labeling of that geometry. World senses still depend on the labels. The formal procedure can carry an empty sign set until its representative bends. TypeScript may stop earlier. Failure prefixes can differ.
- The gap-to-coordinate reduction, TypeScript refinement and large-width extension remain manual arguments plus tests. Preserve the weak order of individual **gaps** when mapping arbitrary widths to ranks. Compressing vertex positions instead would turn the impossible [2,1,2] geometry into a feasible unit strip.

## Challenge to longest routes and forcing

The [counting deduction](exploration.md) survived independent review. Count only turns that bend at least one new mark. For a feasible geometry with all signs initially free, each turn in a fixed successful route selects one independent bit. No mark contributes twice. Thus a t-turn route realizes 2^t labeling words. The common script realizes every feasible word, so it has maximum length. A maximum-length route must cover the same full set. Its groups are recovered by looking for constant pairwise XOR across that whole set.

**Qualification.** Do this recovery before fixing signs. With two creases on unit panels and both signs pinned, the remaining completion is unique, yet each crease is in a separate group. For a feasible target and compatible existing pins, only the unpinned groups still need a representative. Minimum additional forcing size is their number and the number of minimum additional sets is the product of their sizes. This is a manual corollary, beyond the Lean schedule statement.

Reproduced `node crease/mixed/longest.mjs` and its 1,756,068 forcing checks. A separate Python scratch challenge extended the bitset search above. On all 9,837 geometries, compute longest histories by reflecting **right** and normalizing by translation. Memoize the maximum remaining turns and the set of unordered partitions attaining it. On each of the 2,084 feasible geometries there was just one such partition. It matched the constant-XOR classes from the left-reflection bitsets.

For the lowest encoded feasible target per geometry, test every subset of its pins, 186,338 cases. Compute the matching words directly. A subset with a unique completion needs zero further pins and has one empty continuation. For each other subset, try revealing every remaining mark, minimize steps, sum counts over minimizing choices and divide the ordered continuation count by the factorial of the minimum length. All completion counts, minimum lengths and numbers of minimum sets agreed with the unpinned-group formulas.

For reproduction use the bitset ordering above. Iterate feasible geometries in the same order and masks from 2^n−1 down to zero with mark 1 in the low bit. Hash the bytes n, gaps, mask, minimum additional length followed by the **ordered** continuation count as four little-endian bytes. SHA-256 was `2bbef7ea9c99ffcb3cea4e0fdd822e7d1e0f6c5a9181143e1ade1132f7f06454`. The scratch challenges supplement the archived tests. They do not establish priority.
