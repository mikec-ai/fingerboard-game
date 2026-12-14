---
type: Project Plan
title: When the same strip needs a different next move
generated:
  by: openai/codex
  at: '2026-12-14T01:05:44.489Z'
superbee_updated_by: openai/codex
---
# When the same strip needs a different next move

[Research atlas](../atlas.md) · Full-paper review, 14 December 2026. Page references follow the linked PDFs. None of the three results below establishes a shortest A1 program under a tool limit.

## A proposed tool model and a counterexample

A1 folds every crossing layer at one hinge, on equal unit panels, with no unfolding. Add just one rule. A tool may bend at most K previously straight original creases at once. This counts layers passing straight through the hinge. It excludes already bent edges that happen to touch the hinge. It is an idealized capacity constraint. We have no measurements connecting K to force, accuracy or paper thickness.

For `MMMVVM` with K = 2, fold the shorter side, left on ties. Coordinates run from 0 to 7. These two histories both leave the interval [5,7] after three moves.

| Hinges | New bend counts | Original vertices in current coordinates | Only remaining hinge 6 |
| --- | --- | --- | --- |
| 1, 3, 5 | 1, 1, 1 | 6, 5, 6, 7, 6, 5, 6, 7 | Would bend originals 2, 4, 6. Over capacity. |
| 3, 4, 5 | 1, 2, 2 | 6, 5, 6, 5, 6, 5, 6, 7 | Bends original 6. Complete. |

Reproduce with pencil or a vertex replay. At each hinge reflect moving coordinates by `x → 2h − x`. Count each interior original vertex at h whose two neighbors have distinct coordinates. Every bend in these prefixes agrees with its required assignment after accounting for orientation. This example was found by enumerating hinge histories and cross-checked using vertex coordinates. It disproves caching only by interval and depth in this variant.

**Smaller candidate state.** Start with one unit of load at each interior mark. Remove the chosen hinge's load. Reflect the shorter side and add each moving interior load to its stationary partner, preserving A1's opposite-sign check. Endpoints carry no new bends. These updates follow because every still-straight original hinge either stays or reflects as a unit. Coincident hinges cannot separate under all-layer folds. A load over K anywhere is therefore a dead end. Compare this reduced state against an independent vertex search before adopting it. A history of stack order may still be necessary for other constraints.

## Three different meanings of thickness

### Tool capacity

Cardinal et al., [Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf), 2011, §1 pp. 2–4 and §2 Theorem 1 p. 4. They study precreasing a zero-thickness strip at integer marks. Repeated bends are allowed and the last direction wins. With all-layer folds and free complete unfolding, uniform and alternating strings admit O(log² n) folds. On p. 4 the authors flag creep, note that their construction uses Θ(n) simultaneous layers and suggest studying a cap. Their some-layers operation can choose a subset of layers, whereas our cap rejects an overloaded all-layer move.

**Test.** For every M/V input through 10 bends and K from 1 to n, compare shortest capped costs from the load vector and raw vertex search. Reject the reduction at the first discrepancy. Check that K = 1 costs n, K = n matches A1 and costs never increase as K grows. Show the smallest input where doubling K saves a move.

### Final stack order

Demaine et al., [Folding a Paper Strip to Minimize Thickness](https://erikdemaine.org/papers/Thickness_JDA/paper.pdf), 2016, §2 pp. 4–5, §3 Theorems 2 and 4 pp. 6 and 8, §4 Theorems 5–6 pp. 9–12. A leveled folded state assigns horizontal segments to integer levels with prescribed bend signs and noncrossing order. Crease width counts intervening levels. For arbitrary spacings, the decision problems for height and total width are NP-complete. A sweep over level assignments gives a bound of O(2^(O(h log h)) n + n log n) for height feasibility and either width objective under height h. Equal spacing fixes the final height at n + 1. These results concern folded states. A legal sequence realizing the chosen state is a separate question.

**Test.** Through seven bends, enumerate all final stack permutations passing the sign and nesting tests. Separately replay all A1 histories with explicit panel order, reversing each moved stack and putting it above or below its partner. Compare minimum total crease width over all valid permutations against the minimum reachable by shortest A1 programs. Save the first strict gap or report the tested bound. The interval alone discards the order needed to score the final stack.

### Material clearance

Ku and Demaine, [Folding Flat Crease Patterns With Thick Materials](https://erikdemaine.org/papers/ThickFolding_JMR/paper.pdf), 2016, Definitions and Step 1 pp. 2–3, Theorem 1 p. 4, Adding Thickness and Conclusion pp. 5–6. The input has convex faces, an acyclic layer order and a nonwrapping flat state. Their construction widens creases and modifies facets. With consistent positive path weights, some positive scale avoids strict face intersections in the constructed 3D folded state. The paper separately discusses local trimming for added material. Its numerical motion examples do not establish a continuous collision-free path in general.

**Test.** For a separate rigid-panel model, prescribe one hinge rotation and rectangular cross sections with explicit offsets. Compare endpoint clearance against a sweep at one-degree increments using separating-axis tests. Save a positive-area intermediate overlap with clear endpoints as a counterexample, if found. A clean sample sweep leaves continuous clearance unknown. Keep this evidence distinct from verified A1 replay.
