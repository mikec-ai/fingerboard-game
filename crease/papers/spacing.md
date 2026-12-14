---
type: Project Plan
title: Spacing of foldable prefixes
generated:
  by: openai/codex
  at: '2026-12-14T01:05:45.599Z'
superbee_updated_by: openai/codex
---
# Spacing of foldable prefixes

[Research atlas](../atlas.md)

On a strip of N unit panels, let h be a left overlap with 2h ≤ N. Its crease word begins with a prefix of length 2h−1 whose mirrored letters differ, exempting its center. This is exactly the assigned A1 fold test. The following spacing argument is a candidate result. A scoped search found a close classical analogue and multiple prior formulations of the predicate. Priority remains unresolved.

## What is already known

- [Arkin et al., §4, Lemma 4.1](https://erikdemaine.org/papers/MapFolding/paper.pdf) give the reverse-complement matching rule. [Akitaya et al., §3, Algorithm A and Lemma 1](https://erikdemaine.org/papers/InfiniteSimpleFolds_GC/paper.pdf) search for the first satisfying prefix via Manacher-style failure information. I found no three-hinge inequality or count bound there.
- [Bannai, Mieno and Nakashima, Lemma 1, p. 2](https://arxiv.org/pdf/2006.13576) restate Crochemore and Rytter’s Three Squares Lemma. It gives **the very same inequality and logarithmic corollary** for three square prefixes whose shortest root is primitive. A square repeats its first half literally. A foldable prefix has an unconstrained middle mark and reversed, complemented arms. Applying that lemma directly would require a reduction.
- [Andrews, Just and Simay, §1.1](https://arxiv.org/pdf/2102.01613) define anti-palindromic compositions by unequal mirrored parts exempting the center. Coding M and V by 1 and 2 matches our odd-prefix predicate. Their enumeration concerns compositions by total weight. It does not establish nesting of these prefixes.
- [Guo, Shallit and Shur, §5](https://arxiv.org/pdf/1503.09112) and [String attractors of Rote sequences, §5](https://arxiv.org/pdf/2308.00850) use even-length binary antipalindromes. [Narisada et al., §1](https://arxiv.org/pdf/1609.03000) discuss gapped palindromes with reversed arms. Both distinctions matter. The alternating word has every even prefix antipalindromic, while a constant word has arbitrarily many ordinary palindromic prefixes.

## A direct check

Take viable overlaps a < b < c from one end. Assume c < a+b. Set x = a+c−b, y = a+b−c and z = b+c−a. Reflection about a sends x to y, about b sends y to z, and about c sends z back to x. The respective positive radii c−b, c−a and b−a are strictly smaller than a, b and c. Each reflection must flip the binary sign. Three flips cannot return the starting sign. Hence c ≥ a+b. In the equality case y is the endpoint with no sign, so the strict interior condition is essential.

Ordered viable overlaps are therefore at least 1, 2, 3, 5, 8, … . This bound is attained. Begin with `MMV` for 1 and 2. For consecutive listed sizes a,b extend the existing prefix through position 2c−1, c = a+b, by reflecting and complementing the as-yet unmatched letters about c. Already written pairs about c have offsets 0 < t < d = b−a. Reflection about b maps the two positions onto d∓t. Those letters already differ since d is itself a listed hinge, with d ≤ a. The center c is already written. This construction yields `MMVVV`, then `MMVVVMMVV`, and was checked through c = 6,765. For intermediate widths, pad the last fitting construction arbitrarily.

## Stress cases and implications

- The bound counts possible first hinges **per end in one state**. It does not certify a subquadratic solver. Combining the ends indiscriminately fails. For `MMMVVMVV`, the left sizes are {1,3} and the right sizes {1,2,4}. Their union contains 2,3,4 with 4 < 2+3.
- For a shared strip, define R(h) as the largest fitting overlap with all comparisons at distances strictly below R(h) successful. Any three centers with R(h) ≥ r must span at least r by the same triangle. Each block of r integer positions contains at most two such centers. Summing over r gives O(N log N) total successful centered prefixes over all starting boundaries.
- That total is also tight in order. For N = 2ᵏ, assign signs by whether the odd part of the index is 1 or 3 modulo 4, the [regular paperfolding sequence](https://oeis.org/A014577). At a center h divisible by 2ᵗ and any 0 < d < 2ᵗ, divide h±d by the largest power of two dividing d. The two resulting odd residues are opposite modulo 4, so R(h) ≥ 2ᵗ. Summing over the k groups with exact powers t = 0,…,k−1 gives at least kN/2. The construction was checked through N = 16,384.
- The argument needs fixed binary opposites, mandatory comparisons at every interior offset, and a common origin. Unassigned creases permit every overlap separately. For a falsification run, enumerate all odd center-exempt anti-palindromic prefixes of each word independently, check consecutive triples and test equality at the stated thresholds.

This search covered the cited papers and arXiv metadata under antipalindromes, anti-palindromic prefixes, gapped palindromes, pseudopalindromes and three squares. Some OpenAlex and arXiv queries failed. Follow references on complementary symmetry, partial words with a center hole and primitive-square analogues before any novelty claim.
