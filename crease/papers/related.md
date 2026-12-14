---
type: Project Plan
title: Shortest sequences for a unit strip
generated:
  by: openai/codex
  at: '2026-12-14T03:54:53.278Z'
superbee_updated_by: openai/codex
---
# Shortest sequences for a unit strip

[Research atlas](../atlas.md)

Research snapshot, 14 December 2026. **Substring dynamic programming for this objective is already in the literature.** The useful question is how to implement it, certify it and reduce its cost. Even the reduction to two candidate hinges has a direct precedent in fold-and-cut. We adapt the argument to assigned mountain and valley signs. No novelty claim is warranted.

## What the papers establish

| Primary source | Bearing on A1 |
|---|---|
| [Arkin et al., When Can You Fold a Map? (2004)](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=22), §4, Lemma 4.1 and §8, p. 22 | Foldability requires complementary marks across a hinge and compatible lengths. A permitted fold discards the shorter side. Section 8 credits Jeff Erickson with minimizing the number of all-layer simple folds by dynamic programming over quadratically many substrings. The number of states alone leaves the cost of finding the best successor unspecified. |
| [Demaine and Lynch, MIT 6.849, Fall 2012, Problem Set 1 solutions, Problem 3, p. 2](https://courses.csail.mit.edu/6.849/fall12/psets/ps1_solutions.pdf#page=2) | For an already foldable assigned map the solution splits the problem into one-dimensional sections. It describes a minimizing interval DP with O(n²) subproblems and an O(n⁴) operation bound. It explicitly leaves room for faster processing. |
| [Hu, Nakano, Uehara and Uno, Simple Fold and Cut Problem for Line Segments (CCCG 2019)](https://sites.ualberta.ca/~cccg2019/cccg2019_proceedings.pdf#page=165), §3, pp. 155–157, Lemmas 4–5, Observation 2, Theorem 3 | Lemma 4 gives dominance on the same end by fold substitution. General restriction to any subinterval is our separate argument below. In their nearly equal spacing case, they keep the best legal fold from each end, update the candidate indices as an interval grows and compute shortest sequences in O(n²) time and space. They match palindromes of distances to align cut lines and explicitly ignore fold direction. A1 matches reverse complements around an assigned hinge. |
| [Akitaya et al., Infinite All-Layers Simple Foldability (2020)](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf), Algorithm A, Lemma 1, Theorem 1 | The authors adapt Manacher's palindrome algorithm to find a legal hinge and give deterministic linear-time decision for fully assigned or wholly free 1D strips. Figure 1 leaves partial assignment open. Section 6 conjectures the extension. Feasibility alone is automatic on A1 because either end panel can fold. A linear decision procedure does not establish a linear shortest-program algorithm. |
| [Akitaya et al., Complexity of Simple Folding of Mixed Orthogonal Crease Patterns (2023)](https://erikdemaine.org/papers/MixedSimpleFolds_TJM/paper.pdf), §3, Fig. 3, Lemma 3.1, Theorem 3.2 | In the fully assigned case an allowable fold preserves feasibility. With a mixture of pinned and free marks, folding can change assignments and an arbitrary first choice may strand a solvable instance. Theorem 3.2 gives polynomial time, with a cubic proof and a quadratic refinement in the footnote on p. 1036. Mixed optimization must preserve induced requests. |
| [Cardinal et al., Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf), §§1–3, Theorems 1, 2 and 4 | Precreasing permits free unfolding. Theorem 1 allows complete unfolding and Theorem 4 permits some-layer folds and reverse unfolding. The proof of Theorem 2 uses a related monotonicity argument for the uniform string using virtual paper. A1 requires the assigned marks to be achieved in one sequence without unfolding. |

A useful sanity check concerns the illustrative alternating pattern in Arkin et al. §8. Under §4's test with **any positive panel lengths**, any overlap of two or more would require opposite signs at positions immediately to the left and right of the hinge. On an alternating strip these signs agree. Every surviving substring still alternates. Every feasible alternating strip therefore takes exactly one move per mark. Equal panels guarantee feasibility. Some unequal strips are impossible. Do not use a logarithmic cost for this fixture.

## Adapting two-candidate search to A1

Let the strip have `n` unit panels, endpoints `0` and `n`, and signs at the interior integers. Write `F(l,r)` for the minimum moves on the panels between boundaries `l` and `r`. A move at `h` has overlap `k = min(h-l, r-h)`. It can lead to completion iff each pair of signs at `h-d` and `h+d` is opposite for `1 ≤ d < k`. Its child keeps the longer side. An exact half can retain either side. Their sign strings are reverse complements by the test itself. Mirroring a strip or exchanging all mountains and valleys maps witnesses bijectively at the same cost, so these children have equal cost.

### Trimming cannot raise the unrestricted optimum

Use induction on width. At width two, removing an end panel leaves a single panel with cost zero. Take an optimal first hinge of a wider strip, naming the folded side A and the retained side B, with lengths `a ≤ b`.

1. Trim the outer panel of A. If `a = 1`, skip this move and use B directly. Otherwise the same hinge passes a subset of its previous tests and keeps B.
2. Trim the outer panel of B when `a < b`. The same hinge remains legal, and we may keep B shortened by one panel, even if it now ties A. By induction its optimum is no greater than the original cost for B.
3. Trim the outer panel of B when `a = b`. The shorter side has switched. Fold the shortened B onto A. The hinge still passes, and the original equal split gave A and B reverse-complement interiors. Their costs agree.

Each construction costs at most the original optimum. Repeated trimming gives monotonicity for any contiguous substrip. This proof uses freely chosen future hinges, perfect equal panels, assigned signs and no costs tied to side, stack thickness or layer order.

### Two candidate hinges suffice

Among allowable left-end folds, the largest overlap leaves a suffix contained in every other such suffix. Monotonicity makes that choice at least as good as all smaller left overlaps. Apply the same argument on the right. **Compare both children.** A larger overlap on the opposite end generally leaves a different, non-nested substring. A globally largest-overlap rule lacks this guarantee.

For a quadratic implementation, precompute each hinge's maximum compatible overlap by expanding symmetrically. Then fill intervals by increasing width. Left candidates for `[l,r]` are inherited from `[l,r-1]`, and right candidates from `[l+1,r]`. The only possible addition is the midpoint when the new width is even. A valid midpoint becomes the largest overlap on both ends. Initialize width one with no candidate. Store one cost and a chosen successor per interval. This costs O(n²) time including the simple radius scan and O(n²) space. Reconstruct a witness by following pointers once. Enumerating every possible opening for a user is still possible by looking up each unrestricted child cost separately.

This pruning concerns the unrestricted optimum. It may discard alternative equally good witnesses and does not certify multiplicities, forced choices, or an optimum under additional strategy restrictions.

### Differential check

A separate exploratory enumeration covered all 524,286 binary strings of 1–18 marks. For every subinterval it checked both trimming inequalities and that the largest legal overlap **per side** matched the best cost from that side. No mismatches. This check shared the interval model and mirror test. It provides regression evidence for pruning, while the vertex-chain verifier and breadth-first oracle test different assumptions.

To repeat this calculation, enumerate each sign word, initialize all width-one costs to zero and process wider intervals in order. For every allowed overlap from 1 through half the width append the corresponding child cost to the list for that end, including the midpoint on both lists when allowed. Assert the last element equals the minimum separately on each list. Set the interval's cost to one plus the lower minimum. Assert both one-panel trims have cost no larger. This procedure computes full unrestricted costs before checking each larger interval.

## Adjacent problems and limits of the search

- [Doan, Gibney and Huffstutler, Inverse String Folding with Minimum Crease Complexity](https://doi.org/10.1007/978-3-032-42866-0_7), publisher abstract. Their source string must project to compatible target stacks. The typed case minimizes final cross-section creases in O(|source|·|target|). In A1 all assigned bends must ultimately exist and a move can make several.
- [Uehara, Optimal Simple Fold-and-Cut of a Polygonal Line](https://doi.org/10.1007/978-981-96-6561-7_26), publisher abstract. The shortest sequence aligns given segments for a single cut under geometric restrictions. Full algorithmic overlap requires checking the chapter beyond the abstract.
- [Hairpin Completion Distance Lower Bound](https://arxiv.org/abs/2404.11673), initial abstract screen, followed by a [fuller string review](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/papers/strings.md). String completions copy reverse complements from the opposite end. A1 compares around a local hinge. There is no established reduction here that transfers the conditional quadratic lower bound.
- [Efficient Segment Folding is Hard](https://arxiv.org/abs/2012.11062), abstract. The planar problem permits segments to split. Its hardness gives no hardness claim for A1.

The search included the full papers in the table, [Uehara's proceedings list](https://www.jaist.ac.jp/~uehara/pub/conf.html), OpenAlex forward citations of the [conference](https://api.openalex.org/works?filter=cites:W1498164696) and [journal](https://api.openalex.org/works?filter=cites:W2783369107) versions of Algorithmic Folding Complexity, Semantic Scholar's journal citation list, and arXiv phrase searches including “all-layers simple”, “minimum number of folds” and “hairpin completion”. Some OpenAlex keyword queries failed, and the search does not exhaust theses, proceedings, later citations or non-English sources.

Follow citations of Hu et al. §3 and Arkin et al. §8 to identify any faster successors or implementations specifically for assigned strips. For an algorithmic next step, measure how many distinct intervals remain reachable after dominance pruning across long random, alternating and recursively folded strips. Compare output-equivalent solvers with equal resource limits. A subquadratic claim would require a separate worst-case argument.

## Study 012 review of neighboring string problems

The [separate literature dossier](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/claude/literature.md) prompted this cross-check. The [MIT solution](https://courses.csail.mit.edu/6.849/fall12/psets/ps1_solutions.pdf#page=2) is a direct algorithmic precedent alongside the earlier attribution to Erickson. Arkin's matching radii in §4 support feasibility. They do not minimize turns.

[Boneh, Fried, Miclăuş and Popa, CPM 2023](https://doi.org/10.4230/LIPIcs.CPM.2023.5) give a quadratic hairpin distance algorithm. [Boneh, Fried, Golan and Kraus, CPM 2024, Theorem 2 and Definitions 3–5](https://doi.org/10.4230/LIPIcs.CPM.2024.11) give a conditional barrier to genuinely subquadratic distance under SETH. An inverse hairpin operation compares a prefix with the reverse complement of a suffix. A fold tests adjacent arms around one hinge. In `MMVMM` a left two-panel turn leaves `VMM`, while equal outer letters preclude even the unguarded hairpin deletion. In `MVMVMV` the unguarded deletion of two symbols at the right is legal, while every two-panel fold fails.

The two transition relations thus differ in both directions. A transfer would require a separate reduction from hard instances, preserving distances despite the different legal moves and terminal conditions. The [detailed comparison](https://github.com/mikec-ai/fingerboard-game/blob/board/crease/012/hairpin.md) also tests a family and an obstruction to using our same-end exchange in that model. This leaves indirect reductions open.
