---
type: Project Plan
title: String algorithms and the limits of greedy folding
generated:
  by: openai/codex
  at: '2026-12-14T01:05:45.206Z'
superbee_updated_by: openai/codex
---
# String algorithms and the limits of greedy folding

[Research atlas](../atlas.md) · Full-text review of the sections cited below. No abstract-only claims.

In A1 the active crease word has n signs on n + 1 unit panels. A left move of size h ≤ (n + 1)/2 requires a prefix of the form reverse-complement(u), one free center sign, u, with |u| = h − 1. Delete the first h signs. The right move reverses this rule. The objective is minimum cost to the empty word. The center still determines the physical bend.

## Prior art

- [Arkin et al., When Can You Fold a Map?, conclusion p. 22](https://erikdemaine.org/papers/MapFolding/paper.pdf#page=22) credits Jeff Erickson with minimizing the number of all-layer folds via dynamic programming over O(n²) substrings per one-dimensional subproblem. This is direct precedent. The state count alone does not bound transition time. Separate the cost of preprocessing and choosing successors in benchmarks.
- [Dumitran, Algorithmical Aspects of Some Bio Inspired Operations, doctoral thesis, pp. 15–16 and 53–54](https://arxiv.org/pdf/2501.06949), Lemma 3.3.4 and Theorem 3.3.2, gives a close precedent for the proposed pruning. Prefix square completion adds x to yxyw to obtain xyxyw, with a symmetric suffix rule. The thesis uses nested-factor distances to a fixed larger target to justify two maximal outgoing moves, one per end, with longest common prefix queries and O(n²) time. The thesis describes this part as unpublished material. A1 deletes a signed hinge and a reversed, complemented arm. Its monotonicity needs its own argument. Compare the two-successor recurrence to exhaustive search, and credit the strategy even if the A1 proof works.
- [Boneh, Fried, Golan and Kraus, Hairpin Completion Distance Lower Bound, Theorem 2 and Definitions 3–5, pp. 1–3](https://arxiv.org/pdf/2404.11673v1) studies distance between two given words. Modified deletion matches a prefix to the reverse complement of the **opposite end** and removes either arm. The original version imposes a further boundary test. Both have a conditional barrier to truly subquadratic time under SETH. A1 compares neighbors of a single hinge and always permits an end fold. For example MM has no modified hairpin deletion and needs two A1 moves. This rules out direct reuse of the deletion graph or lower bound.
- [Rubinchik and Shur, Palindromic k-Factorization in Pure Linear Time, Theorem 1 and §2, Lemma 4](https://arxiv.org/pdf/2002.03965v3) decides membership in a concatenation of k nonempty palindromes in O(n) time. Suffix palindromes group into logarithmically many series by least period. A1 retains one arm, uses opposite signs, and can change ends. Ordinary palindrome factorization gives MMMMM one factor, but A1 requires five moves. Counting legal hinge distances directly gives a related sparsity test below.
- [Zabokritskiy, Coding for Multiple Reverse-Complement and Palindromic Duplications, §4, Theorem 4.1](https://arxiv.org/pdf/2609.00779v4) maps adjacent reverse-complement insertions of even lengths to reversed-copy insertions by complementing odd coordinates. In A1 the two compared indices h − d and h + d always have the same parity. The proposed change of coordinates preserves their disagreement, so it cannot turn this comparison into ordinary palindrome matching.

## A1 deductions to review

**Restriction.** Restrict a complete physical trace to any contiguous run of original panels. They remain a connected unit-step walk. A hinge strictly inside its projected interval crosses a straight internal vertex, since the walk must pass from one side to the other. Keep that move. A hinge at or beyond its boundary either leaves it fixed or reflects the entire run. Omit that move, tracking a changed coordinate frame in the latter case. Under reflection, mirror each later hinge and invert both moving side and world bend. The restriction finishes at width one with all internal signs satisfied. Therefore a substrip costs at most its parent. Among viable folds from one end, the furthest leaves a substrip of every nearer successor. Retain the furthest on **each** side. This does not select between the two sides.

**Fibonacci bound.** For any three viable left sizes a < b < c, we have c ≥ a + b. Suppose y = c − b < a and let x = b − a. Reflect index a + y across a, then b, then c. The visited indices are a − y, c + x and a + y. The distances y, x + y, x are positive and strictly smaller than the corresponding hinge indices. All three reflections must flip the sign. This is impossible on a closed walk. Hence only logarithmically many choices per side can admit completion.

The bound is tight. Begin with MMV at sizes 1, 2 and extend to MMVVV at 3. For successive Fibonacci sizes a, b set c = a + b. Extend from length 2b − 1 to 2c − 1 by enforcing opposite signs about c. Previously fixed pairs at c ± d have 1 ≤ d < b − a. Reflection about b sends them to (b − a) ∓ d, already opposite because b − a is a previous Fibonacci hinge. The extension therefore works. Example MMVVVMMVVVMMMVV has sizes 1, 2, 3, 5, 8.

A direct enumeration of every M/V word of lengths 1–16 checked all triples of viable left sizes using pairwise sign tests. Across 131,070 words, 44,952 triples passed and 23,496 attained equality. Use this family to stress candidate generation alongside uniform strips. These are working deductions, with prior-art and independent proof review still required before any novelty claim.
