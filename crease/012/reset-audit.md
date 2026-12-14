---
type: Project Plan
title: Study 012 · Independent audit of full resets
generated:
  by: openai/codex
  at: '2026-12-14T03:48:56.596Z'
superbee_updated_by: openai/codex
---
# Independent audit of full-reset precreasing

[Study](../study-012.md) · [Model comparison and finite five-mark example](../papers/precrease.md)

[Cardinal et al., Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf), §1 pp. 2–3, prescribes integer creases and last bend wins. In the all-unfold model each free reset restores the whole flat chain. End-free means an infinite line with exactly the designated sites available. Theorem 1 gives the all-layers, all-unfold upper bound O(log² n). Theorem 2 and Corollary 1 give Ω(log² n / log log n) in the **broader some-layers** setting with all-unfold. The argument here requires all layers. It says nothing about partial stacks or partial resets. This is an internal argument, with no current priority assessment.

## End-free phase

Consider the projected position along the material. Within a phase of k paid turns there is no unfolding. Straight joints crossing a hinge bend together. Their orientation signs along the original line alternate because each transverse crossing switches sides. A tangent contact has both adjacent panels on the same side. Either both move or neither moves, so this cannot rewrite that mark. Old bends persist. Thus touched marks in a phase are distinct.

Turn i can touch at most 2^(i−1) marks. Each fold composes the position function with a map having at most two preimages per value. Initially positions are injective. Thus t ≤ 2^k−1 distinct marks are touched. The first paid bend writes one mark. After that both infinite rays go to the same infinity, and this remains true under every later reflection. Each later transverse crossing count is even. No mark may be written outside the target. For a uniform target, the number A of correctly written marks and B of incorrectly written marks in the phase therefore satisfy |A−B| ≤ 1. For pleat the same reasoning applies since all simultaneous folds are on one index parity by Proposition 1, p. 6. Equivalently reflect at integer h and use parity preservation of 2h−x.

Count unmarked locations as wrong. Before and after a phase let wrong counts be L and M. For a positive drop d = L−M, the overwritten region gives d ≤ A and B ≤ M by the last-bend rule. Therefore d ≤ min(2^(k−1), M+1). These inequalities need no assumption on the locations of the old wrong marks or monotonicity of an optimum in their count.

Let g be the polygonal interpolant through (2^j, j(j+1)/2), j ≥ 0. Successive slopes (j+1)/2^j are nonincreasing. Set x = L+1 and y = M+1. Since y ≥ d, concavity gives

    g(x)−g(y) ≤ g(2d)−g(d) = j+1+(d−2^j)/2^j ≤ k

where j = floor(log₂ d). Nonpositive drops are automatic. Telescoping gives at least ceil g(n+1) paid turns, in particular m(m+1)/2 when n = 2^m−1.

## Separate finite-end extension

Allow two finite endpoints. All writable interior marks still belong to the uniform or pleat target, and all layers turn with complete resets. The two ends need not be on the same side of a later hinge. Indeed the five-mark example linked above has four mountains and one valley in a single phase. Its imbalance is three, invalidating the end-free phase inequality.

Each turn still has alternating crossing orientations. Turn 1 writes at most one desired mark. Turn i ≥ 2 writes at most ceil(2^(i−1)/2) = 2^(i−2) of them. Thus A ≤ 2^(k−1) still holds. The weaker imbalance |A−B| ≤ k gives d ≤ M+k.

Only charge phases that decrease the record low of the wrong count. Use L for the previous record and M for the new one. This clipping can only shrink d. For y = M+1, x = L+1 and j = floor(log₂ y), put a = 2^j. A positive excess E = g(x)−g(y)−k requires d > y by the end-free concavity calculation whenever d ≤ y. Hence k ≥ j+2 and x > 2y. Such an excess occurs at most once per j because the record intervals have disjoint interiors and each such interval contains 2a strictly inside.

A short bound uses x ≤ 2y+k−1 and the slope at 2y. Then

    E ≤ j+2+(k−1)(j+2)/(2a)−k ≤ (j+1)(j+2)/(2a).

Summing over j gives 8. This proves a lower bound greater than g(n+1)−8 even on finite strips.

A sharper bound replaces 8 by 4. For k = j+2 set z = 2a−y. Then d ≤ min(2a,y+j+1) implies x ≤ 4a−z−max(0,z−j−1). Since x > 2a, the two linear segments give

    E ≤ [j z − (j+2) max(0,z−j−1)] / (2a) ≤ j(j+1)/(2a).

For k ≥ j+3 the short bound's first expression decreases with k and gives at most (j+2)²/(2a)−1. This is at most j(j+1)/(2a) when j ≥ 3. For j = 0,1,2 evaluate g(2y+k−1)−g(y)−k at k = j+3 and integers a ≤ y < 2a. The maxima are 0, 1/2 and 1/2 respectively. Increasing k cannot increase this quantity since g has slope at most one. Thus the same upper bound applies in all cases. The finite sum of positive excesses is strictly below the infinite sum of j(j+1)/2^(j+1), which is 4. Total paid turns exceed g(n+1)−4. This gives m(m+1)/2−3 as an integer lower bound on finite strips with n = 2^m−1. The constant is not claimed optimal.

