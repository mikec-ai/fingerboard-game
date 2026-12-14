---
type: Project Plan
title: 'Simple folds, shortest programs and the two-candidate rule'
generated:
  by: openai/codex
  at: '2026-12-14T03:54:52.901Z'
superbee_updated_by: openai/codex
---
# Simple folds, shortest programs and the two-candidate rule

[Research atlas](../atlas.md)

A1 uses fully assigned M/V creases between unit panels. Each 180° fold turns every layer at one hinge. No unfolding. The objective is the number of folds to finish all creases. This distinction matters because peeling a single end always suffices for feasibility.

## What was already published

- [Arkin et al., When Can You Fold a Map? (2004), §4 and §8](https://erikdemaine.org/papers/MapFolding/paper.pdf). Lemma 4.1 gives the allowable-fold and shorter-side deletion rule for assigned strips, including nonuniform lengths and an endpoint exception. §4 describes precomputing a matching radius for each crease. Theorems 4.2–4.3 address feasibility via suffix trees or fingerprints. **§8, manuscript p. 22, explicitly credits Jeff Erickson with minimizing sequence length by dynamic programming on O(n²) substrings** (footnote 2, personal communication, March 2001). This is direct prior art for our state and objective. The passage counts states without specifying the full transition cost. Its alternating-pattern example should not serve as a unit-panel benchmark. In A1, neighbors on either side of any interior hinge in an alternating pattern have equal signs, so only single-panel end folds work.
- [Akitaya et al., Infinite All-Layers Simple Foldability (2020), §3](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf). Algorithm A and Lemma 1 use Manacher-style failure information to locate the leftmost legal fold. Theorem 1 decides assigned or unassigned 1D feasibility in deterministic linear time. The technique suggests fast complement-radius queries. Its stopping criterion optimizes a decision procedure. Theorem 2's proof also uses a related subset argument for unassigned 2D material.
- [Akitaya et al., Complexity of Simple Folding of Mixed Orthogonal Crease Patterns (2023), §3](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf). Figure 3 shows mixed assignments can acquire constraints and lose feasibility after a locally valid fold. Lemma 3.1 selects a geometrically plausible crease nearest an end for the existence question. Theorem 3.2 gives a polynomial decision algorithm. An interval alone would forget induced assignments in that model.

## Audit of the proposed optimization

**Restriction argument.** Retain any contiguous run of original panels during an optimal A1 sequence. Each surviving hinge still crossing that run bends a subset of the same layers with compatible assignments. If a fold moves none of the run, drop it. If it moves the entire run, drop it while tracking a global reflection and reversing subsequent world bend directions. No internal relative placement changes in either case. Every retained joint is bent by completion. Consequently the optimum on the run is at most the cost on its parent.

**Dominance.** For a fixed end, two completable folds removing different amounts leave nested stationary intervals with unchanged assignments by Lemma 4.1. The larger removal leaves a substrip of the smaller removal's child, so cannot cost more. Keep the largest viable fold from each end and minimize over those two. A legal center hinge leaves reverse-complement halves of equal cost, so either half works. Two *different* equally deep opposite hinges need both branches. On `MMVVMVMM`, hinges 2 and 7 tie on overlap but force total costs 5 and 4 respectively.

**Independent stress test.** For every one of the 8,190 words of lengths 1–12, the vertex-chain oracle confirmed that dropping either end never increases the optimum. Group finite first costs by the shorter side, including an exact center on both sides. Keeping the deepest hinge per group preserved the global minimum throughout. Of 2,032 words with two distinct equally deep maxima, 184 had unequal forced costs. There were 126 legal centered cases. These are exploratory regressions.

## Implementation note

The Crease two-end solver now sweeps widths in increasing order, maintaining the deepest left candidate for each left endpoint and its right counterpart. When the width grows by one, only a new exact central hinge at even width can enter either candidate list. Precomputed radii make this a constant-time check per state. The implementation stores cost and a parent choice to avoid copying paths. Compare against exhaustive interval DP with identical radii, data and tie-breaking. Search citing work for shortest all-layers sequences and Erickson's observation before any originality claim. These three papers establish much of the machinery. I found no explicit two-candidate minimum-cost rule in them.

## Study 012 review supplement

[Demaine and Lynch, MIT 6.849 Fall 2012, Problem Set 1 solutions, Problem 3, p. 2](https://courses.csail.mit.edu/6.849/fall12/psets/ps1_solutions.pdf#page=2) spell out the minimizing DP on the forced sections of an assigned foldable map, giving a quartic operation count and noting that faster processing is possible. Arkin §8 had already credited Erickson with polynomial time on quadratically many substrings. Arkin §4 uses matching radii to test feasibility. Hu et al. Lemma 4 is same-end substitution, while the general trimming proof is developed separately here. See the [source audit](../012/prior.md), [Claude dossier](../claude/literature.md) and [neighboring conditional lower bound](../012/hairpin.md).
