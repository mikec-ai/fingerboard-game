---
type: Project Plan
title: 'Study 010 · Horizontal visibility, reflected classes and linear work'
generated:
  by: openai/codex
  at: '2026-12-14T02:29:17.063Z'
superbee_updated_by: openai/codex
---
# Horizontal visibility turns overlapping cuts into a forest

[Study](../study-010.md) · [Cross-domain queue](../exploration.md) · [Exchange and restriction](../008/review.md) · [Earlier obstruction test](../009/cuts.md)

## Transfer and assumptions

[Gutin, Mansour and Severini, A characterization of horizontal visibility graphs and combinatorics on words, arXiv:1010.1850v1, p. 1, §I and §II Lemma 1](https://arxiv.org/pdf/1010.1850v1#page=1) define visibility in a sequence by both endpoints strictly exceeding every intermediate value. They prove noncrossing in the original order. This is the geometric graph used below. Their paper concerns visibility graphs and time series. The connections to mandatory folds, signed classes and query counts require separate arguments.

Write [s,t] for a substrip of panels with gaps g_s,…,g_{t−1} and interior marks s+1,…,t−1. Every original mark must bend. M and V are pins and ? is an unknown sign. Work in the zero-thickness all-layer model without unfolding. A legal reduction means the gap and sign tests admitting a continuation on the retained portion. Test all *visible* pairs of panels s and t−1, including ties between the endpoints. A pair of adjacent panels contributes just a single unconstrained mark.

## Why these are enough

**Necessity.** If the interval is visible, an opening cannot end short of the opposite terminal panel. A moving terminal must fit against a panel at least as wide. Hence only an exact half by panel count can open. The interior gaps must be palindromic. If either test fails the interval is blocked. Otherwise the smaller terminal can move, with either direction on equality, and the opposed signs of all mirrored interior marks except the center are compulsory. By restriction these conditions also hold in any containing solution.

**Sufficiency.** Take a full word satisfying the contained tests. In any remaining interval of at least two panels, put its smaller terminal on the left by reflection if needed. Let p be the first subsequent panel at least as wide. The prefix ending with p is visible. The contained tests make its midpoint a compatible left opening. The same opening is available on the whole interval. The retained portion is shorter and inherits every contained test. Induction gives completion. For partial signs take any consistent full extension. This proof bypasses searches for the nearest fold and the need to prefilter impossible geometries.

Find all visible pairs by joining each position to the nearest panel of greater **or equal** height in either direction. Delete duplicates. Ordinary monotone stacks suffice. Equal-height interior panels block visibility. Weakening the visibility predicate to allow interior ties would wrongly reject three equal panels as an odd obstruction. Use the even palindrome radii of the gap word for constant-time interior checks.

By noncrossing, mark spans [s+1,t−1] are laminar. Crossing s<u<t−1<v−1 would force both g_u<g_{t−1} and its converse. Sharing one terminal panel leaves disjoint mark sets. Process from small to large, skipping ancestors of a failed child when only feasible counts and smallest blockers are needed.

## Linear basis instead of all reflected pairs

In a good visible interval, reflection around the midpoint preserves the family of proper visible descendants, including their palindrome tests. The two extreme gaps may differ, but both exceed all interior gaps. Replacing one by the other cannot change any proper subtest. The maximal proper children off center therefore occur in mirror pairs. A child covering the center is self-reflecting by laminarity. It already supplies every required equation on its own span. Uncovered marks act as singleton classes.

Keep one record per class with its extreme marks and the possible pin state at each extreme. Use two splicable lists of these records, ordered by increasing minimum and by increasing maximum. To combine children, concatenate lists in mark order. Leave the child containing the center, or its singleton, unchanged. Match left classes by increasing minimum to right classes by decreasing maximum. This is a bijection since **before pinning** the child equivalences reflect exactly. The two matched extrema are mirror marks. One opposite-sign equation between them enforces all the corresponding pairs because the internal relative polarities also reflect.

For each join keep the left minimum and right maximum as new extrema, with opposite signs. Incompatible pins block the interval. Otherwise the join loses one free bit if at least one participating class was free. Keep minimum order from the left then the center, and maximum order from the center then the right. The center lists splice intact. Every pair processed lowers the global class count by one. This bounds the total work by O(N) with O(1) work per child and per emitted equation. The two orderings avoid repeatedly searching for reflected records.

**Sampling.** Every join retires the minimum of its right class forever. Store the equation and its trigger in a slot at that mark. For query [l,r], scan only slots l+1,…,r−1 and accept equations with contained triggers. Build the local adjacency lists and propagate signed components and pins. Each unpinned component contributes one independent fair bit for a uniform sample, or one binary digit when enumerating completions. The setup and each full word take O(r−l) work. An invalid query has no sample.

## Constant-time count

At trigger [s,t] record loss w equal to the number of free-bit reductions made there. Let E[r] sum losses with t≤r, and S[l] losses with s<l. For a feasible query the total contained loss is

```
E[r] − S[l] + min over l≤i<r of (S[i] − E[i+1]).
```

The first difference subtracts spans containing both boundary marks once too often. The correction at i is the sum over spans covering i and i+1. All spans covering both l and r contribute to every candidate. Ignore those common spans. If no remaining span covers l, the first gap receives no extra weight. Otherwise take the largest remaining span containing l, with end e<r. Any remaining span covering e and e+1 would intersect and extend past that maximal span, contradicting laminarity. Thus at e the correction is exact, and nonnegative losses make this the minimum. Use a static range-minimum index. Subtract the contained loss from the number of ? marks strictly inside [l,r] to obtain the base-two exponent. Feasibility and the canonical blocker follow the earlier prefix maximum of failed starts, retaining the first end on ties.

**Signed changes.** Joining two independently free classes each preferring M can create two equally cheap ways to satisfy an opposition. A tie count can increase even as the number of free bits decreases. Do not minimize signed tie changes. Reuse a gap minimizing the free-bit loss. Every price or tie update occurs on a positive rank-loss span, so any minimizer excludes all partial contributions of either kind. A compatible pair of pinned classes has no effect on the optimum or on ties.

## Why materializing every pair was a poor target

- Decreasing widths m,…,1 followed by 1,…,m give one central hinge selected at nested radii. Repeated enumeration alone costs quadratic work.
- Distinct reflected pairs can still cost Θ(N log N). Start F₀=[1,1]. Enclose two adjacent copies of F_{j−1} by terminal gaps j+1. Each F_j is palindromic, its outer pair visible, and its two recursive copies have distinct centers. With N_j=2N_{j−1}+2, raw distinct equations obey Q_j≥2Q_{j−1}+N_j/2−1. Redundancy from child equivalences is essential.
- For the matching upper bound, consider two selected nearest left centers i<j reached from starts s,t with radii k=i−s and m=j−t. If δ=j−i<min(k,m), then t<s, since otherwise i would beat j at t. Reflect j through i to h=i−δ>s. The interior of the candidate at h from s reflects under i into the symmetric interior about j. The terminal inequality transfers as g_s≤g_{2i−s−1}=g_{s+2δ}=g_{2h−s−1}. Thus h would beat i at s. Keeping the largest radius per center, radii ≥d therefore have spacing at least d. Dyadic bins give O(N log N) distinct raw pairs over both directions.
- A weighted dynamic spanning forest would handle arbitrary trigger intersections. Its path minimum and XOR can detect a new conflicting cycle. For visible triggers, direct laminar merging eliminates this machinery.

## Independent challenge

A scratch JavaScript experiment tested the theorem separately from the optimized index. Enumerate all 9,840 gap tuples over {1,2,3} with 1–8 panels. Check visible pairs by scanning interiors directly. Check noncrossing, ordered-extrema matching, unique retirement keys and the induced full sign languages. For an independent oracle, enumerate projected vertex chains, forbid splitting a panel and intersect the full-word masks at fresh bends after correcting orientation. Reflect to absolute distance from the hinge, then union over possible hinges. The reduced equations matched 3,937,584 full-word membership tests on 317,388 substrip occurrences.

For 1–7 panels test every ternary pin assignment. Count matching words directly from each substring’s mask. Compare with the compressed count, checking the gap-minimum correction against the sum of all common ancestor losses. All 48,679,788 interval queries on 1,793,613 pinned inputs agreed, with 37,931,724 feasible. For reproduction, iterate increasing panel count and lexicographic gap tuples. Encode ?=0, M=1, V=2 with the first mark least significant and increment the ternary integer. Visit l increasing from zero, then r increasing from l+1. Hash one raw completion-count byte per query. SHA-256 `9298e5049481b291417761275c02fcb67d5ac8b2cc71e7cfcd66a0966a9219a1`.

A negative control uses gaps [3,2,1,1,2,2,1,1,2,3]. Direct fixed-pair checks miss the conflict in `?M???V???`. Mark 2 opposes 4, and 4 opposes 6. Hence 2 and 6 must agree. The separate vertex checker rejects that input and accepts `?M???M???`. These are bounded checks and a manual proof. The next challenge is to validate generated samples independently.

**Implementation stress.** Node 24 with Git blobs de271b5696 for mixed.mjs, 2440188a02 for rank.mjs and b50a5d6a78 for rmq.mjs. Run `mixedIndex` with counts enabled and every sign unknown. For F₁ through F₁₅ the observed pair total was (j−1)·2^(j+1)+2, joins N_j−2j−2 and exponent 2j+1. At 131,070 panels, 917,506 implicit pairs reduced to 131,038 joins. On the descending then ascending family for m in 32,128,512,2048,8192,32768,65536 the totals matched m(m−1)/2 pairs, m−1 joins and exponent m. At m=65,536 this is 2,147,450,880 implicit comparisons represented by 65,535 joins. These count operations, without measuring elapsed speed.
