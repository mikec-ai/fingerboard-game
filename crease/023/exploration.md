---
type: Research Note
title: Study 023 · Search by forbidden digit triples
generated:
  by: openai/codex
  at: '2026-12-14T22:31:53.023Z'
superbee_updated_by: openai/codex
---
# Study 023 · Search by forbidden digit triples

14 December 2026 · [Study goal](../study-023.md) · [Independent review](review.md) · [Earlier delayed safety proof](../022/nesting.md)

**The base-57 result depends on allowing a witness to disappear at the next split.** At this base the largest one-level mask has six digits. The delayed condition permits eight, and all optimal eight-digit masks are translates of {0, 2, 7, 9, 26, 28, 38, 40}. Thus the fixed-mask construction has dimension log(8)/log(57) ≈ 0.514325. The first two digits already violate the one-level condition. At base 54 a different eight-digit mask {0, 3, 9, 12, 27, 30, 36, 39} passes both tests, with dimension ≈ 0.521296. The gain at 57 is a comparison **at fixed base**. It does not establish a record dimension among all constructions.

## Convert shifts to constraints

This experiment borrows forward checking from constraint satisfaction. The variables are whether individual digits are kept. The objective is to keep as many as possible. A pair at circular distance less than two is forbidden. For the one-level test even distance two is forbidden. With those pair checks in place, a mixed triple with repeated labels can cause no other failure. For three distinct digits in circular order write their forward gaps as p, q, r summing to M.

- Place the cut just before the first digit. The middle label has signed error q−p. The two other cuts give r−q and p−r. All three cuts are attainable by cyclic shifts. Other cuts only translate the triple on the line.
- A different ordering on the line with the midpoint target at a strict extreme cannot have absolute error at most two, since the two distances already sum to more than two.
- Consequently forbid exactly the triples with **any** two gaps differing by at most two. Keeping only the first gap comparison would admit {0, 2, 7} at M = 12, where the gaps 2, 5, 5 reveal an exact midpoint after rotation.

By translation fix 0 in any nonempty mask. To search only delayed successes that fail the one-level test, fix 0 and 2. This is exhaustive because under the delayed condition, only such a pair can cause one-level failure. The program stores a bitset of forbidden third digits for relative positions (0,h). Whenever a second vertex j is included, translate every applicable forbidden bitset by the first vertex i with h = j−i. Remove their union from future choices. Skipping j is a separate branch. A branch closes if even taking every remaining candidate cannot improve the incumbent. Increasing order gives the lexicographically first maximum. The method still has exponential worst-case search cost.

## Evidence

Run `python3 -B crease/survival/search.py --through 64 --table --audit` at the root. The source SHA-256 is `39f0608bccde5ee552fb6fd7167454ca9299d8cd28aac550cdb56ed292176826`. Assertions must be enabled. Runtime here was about three seconds. No optimizer or numerical package is needed.

| Base | One-level max | Delayed max | Delayed but failing one-level max | Delayed optima containing 0 | Delayed optimum rotation classes |
| --- | ---: | ---: | ---: | ---: | ---: |
| 4 | 1 | 2 | 2 | 1 | 1 |
| 53 | 6 | 7 | 7 | 14 | 2 |
| 54 | 8 | 8 | 7 | 12 | 3 |
| 57 | 6 | 8 | 8 | 8 | 1 |
| 59 | 6 | 8 | 8 | 8 | 1 |
| 61 | 7 | 8 | 8 | 24 | 3 |
| 64 | 8 | 8 | 8 | 68 | 12 |

Across M = 2 through 64 the maximum increases at 19 bases. The first K² > M is at 54 under either test. Requiring the mask itself to fail the one-level test gives the first K² > M at 57. The three searches visited 62,089, 110,124 and 16,760 nodes respectively.

A separate enumeration in the same script uses explicit rotations and increasing extensions without the cardinality cutoff. Including all feasible prefixes containing 0, the audit counted 372,434 delayed successes, of which 172,405 pass the stronger test. All 189 lexicographic maxima agreed. A third check directly enumerated all 2,035 nonempty masks at bases 2 through 10, without anchoring 0. These are finite computational optima. They are separate from the Lean proof of an example's properties.

## A two-digit cluster construction

Let A ⊂ ℤ/L be nonempty with a+c = 2b modulo L forcing a=b=c. Use the digits 7A + {0,2} modulo 7L. No circular adjacency can occur because differences are 0 or ±2 modulo 7. A near progression in any translate gives

    |7(a+c−2b−qL)| ≤ 2 + 4 = 6

for some integer q. The center term vanishes, so all labels belong to the same two-digit cluster. They can differ by 2 or 7L−2, and the only allowed nonconstant near case repeats the middle label at distance two. The delayed test passes while the unshifted two-digit cluster always fails the stronger one-level test. Dropping the multiplier to six already fails for A = {0,1} modulo 3, with labels 0, 2, 6. The script checks all 366 admissible center sets for L ≤ 10. The [reviewer](review.md) tested a larger range independently.

Taking the eight length-three ternary words with digits 0 and 1 as centers modulo 27 gives K = 16 and M = 189, with dimension ≈ 0.528944. There are no carries, so modular equality forces coordinatewise equality. More generally take one squared-norm shell of vectors in {0,…,q−1}ⁿ with at least qⁿ/(1+n(q−1)²) elements. Encode in base 2q−1 and put L=(2q−1)ⁿ. Sums of two encoded vectors are below L with no carries. Midpoint equality on a common Euclidean sphere forces equality. The resulting delayed-only family has dimension approaching one, for example along n=q tending to infinity. At q=128, n=128 the count already implies dimension at least 0.85375. The large examples are cardinality calculations, not enumerations. This hand argument concerns a family of exponents and gives no assertion of attainment at one by a single fixed mask.

## Context and next test

[Haralick and Elliott, 1980](https://doi.org/10.1016/0004-3702(80)90051-X) is the source for the constraint-search analogy. [Behrend, 1946](https://doi.org/10.1073/pnas.32.12.331) is the classical sphere construction. I checked bibliographic metadata at Crossref. The transfers above are derived here from their mathematical ingredients. No literature-priority claim is made. [Claude's alternative transfer](../claude/transfer-unify.md) permits clipping, whereas the exact search keeps every digit under cyclic shifts and fixes child counts.

The next search objective should constrain the actual approximation tolerance in addition to cardinality. A cardinality gain alone need not improve the dimension achievable at a prescribed positive tolerance. Use the reviewer's proposed endpoint ratios as a separate hypothesis until validated for the desired model.
