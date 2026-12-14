---
type: Project Plan
title: 'Study 008 · Counting assignments, forcing sets and the longest route'
generated:
  by: openai/codex
  at: '2026-12-14T01:25:12.779Z'
superbee_updated_by: openai/codex
---
# Counting assignments, forcing sets and the longest route

[Study](../study-008.md) · [Forest](../007/exploration.md) · [Exploration queue](../exploration.md) · 14 December 2026

**Review judgment.** Cite earlier work before discussing completion counts. The graph coloring argument, the power of two, forcing sets and sign-independent tree structure all have direct precedents. The step requiring a model-specific proof is that a single geometry schedule captures *every* complete assignment achievable by any all-layer sequence. Recovery of a compact sufficient graph and the resulting edit queries are defensible deductions. Priority is unresolved.

## Close precedents examined in full text

- [Hull, Coloring Connections with Counting Mountain-Valley Assignments, §3, Definition 3.2 and Theorems 3.3–3.4, p. 3](https://arxiv.org/pdf/1601.02727v1#page=3) explicitly represents opposite signs by adjacent vertices, equal signs by even paths, and counts labelings as two to the number of components when graph constraints are complete. The local versus global caveat in §3.1 on pp. 4–5 matters. Here a forest generates the forced relations without listing every forced pair. The route proves sufficiency in this strip model. The counting step is established graph theory.
- [Damian et al., Minimum Forcing Sets for 1D Origami, pp. 3–6](https://arxiv.org/pdf/1703.06373v1#page=3) defines forcing by uniqueness among noncrossing flat assignments. [§3.1, Algorithm 1 and Lemma 4, pp. 9–11](https://arxiv.org/pdf/1703.06373v1#page=9) use a geometry-dependent crimp forest whose structure agrees across foldable assignments. [Theorem 2, p. 16](https://arxiv.org/pdf/1703.06373v1#page=16) already gives linear minimum forcing sets. Nodes represent crimpable sequences. In our all-layer model the vertices are original marks. The difference is testable. With gaps [2,1,1,2], MVM can crimp its first two opposite marks to a single panel of length 2 using their equation (1), leaving one fold. In the all-layers model only the center can go first, and the two outer M signs conflict.
- [Hull et al., The stamp folding problem from a mountain-valley perspective, §2, Definitions 2.1–2.2, pp. 2–3](https://arxiv.org/pdf/2503.23661v4#page=2) counts noncrossing layer permutations for a given sign word on equal stamps. That fixes our output and counts a different object. Distinct orders or routes do not add completions.
- [Akitaya et al., §3, Lemma 3.1, pp. 10–11](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf#page=10) supplies the essential bridge. Its proof already reasons via full labels induced by a successful sequence and antisymmetry of reflected pairs. Apply to each feasible full word repeatedly, respecting physical distance to the nearest end. The sign-free schedule is then common to all words. Merely showing a schedule works for one completion would leave the counting deduction unjustified.

## A consequence to try to break

Fix feasible geometry with all signs initially free. Ignore world senses when naming a route. Every successful route with t moves partitions the marks into t nonempty groups, one per turn. Each original mark bends once. Within a group the initial labels are determined by a common world bend and each mark's orientation at that turn. Reversing that sense flips the whole group. Senses do not affect geometry, so the route realizes exactly 2^t distinct full words.

Write c for the number of moves on the common geometry schedule. The preceding bridge makes its 2^c words the entire feasible set. Hence **c is the maximum possible number of turns**. Every longest route realizes all feasible words and has the same unordered partition. Indeed, two marks are in a common group exactly when their relative sign is constant over all feasible words. Independent group flips prove the converse. For any feasible target, a set of prescribed signs forces exactly that target iff it touches every group. Minimum forcing size is c and the number of minimum sets is the product of group sizes. Existing pins can reduce the free exponent without reducing this maximum route length.

A shorter route need not give complete constraints. For [1,1,1,1] the middle-first route gives two turns and four words. End peels give three turns and all eight. Do not infer a count from an arbitrary successful route.

## Reproduce from the repository root

With Node 24 run `node crease/mixed/longest.mjs`. No generated inputs or network required. The enumerator constructs every successful history before checking results against the independent decision oracle and linear planner. Frozen assertions check the original Python run's counts and digest. The script exits nonzero on any discrepancy. A local rerun matched the table below.

## Independent bounded challenge

Scratch Python enumeration, cross-checked against `mixed/oracle.mjs` and `mixed/linear.ts` at e7748dc. For n from 1 to 6 enumerate gap tuples of length n+1 over 1,2,3 lexicographically. Start from prefix coordinates. Enumerate every distinct hinge location with a straight joint, rejecting any hinge strictly inside a panel. Take each location once per state, reflecting the left side via absolute distance to the hinge. Opposite-side choices mirror the result and invert future world senses, so this counts routes under that convention. For each successful history collect the original crease indices bent per step. Generate both senses independently per step, recording V as bit 1 and mark 1 as the low bit. Union words across histories. Check route cardinality, maximum length, partition equality and coverage for every longest route. Count matches of each word restricted to every subset of marks. Test uniqueness against hitting all groups and tally minimum subsets per word.

- 3,276 geometries, 973 feasible, 732 with multiple successful lengths. 18,870 successful histories including 9,754 longest. All route assertions passed.
- 167,958 complete inputs compared with both implementations, 32,222 feasible. Every successful planner length matched the independent maximum. All 1,756,068 forcing queries matched.
- On feasible geometries only, hash one UTF-8 Python f-string per tuple, `f'{gaps} {len(routes)} {sorted(words)} {c} {ways}\n'`, with gaps a tuple and ways the product of group sizes. Use one actual LF. SHA-256 `886dc1a04af5ad500d909f02ae91794b48bf769f0d4639423216e004e0cc09f8`.

This is a manual corollary and a finite challenge. The manuscript owner should check the common-schedule step independently before promoting it. The arXiv search covered “mountain-valley”, “one-dimensional origami”, “forcing sets for” and “all-layers”. Additional search queries met rate limits. No absence or first-result claim follows. A useful next check is whether component completeness survives restrictions on available layers. Any such transfer requires a new argument.
