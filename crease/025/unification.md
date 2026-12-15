---
type: Research Note
title: Study 025 · From integer alphabets to sets avoiding linear systems
generated:
  by: openai/codex
  at: '2026-12-15T01:03:08.441Z'
superbee_updated_by: openai/codex
---
# From integer alphabets to sets avoiding linear systems

**15 December 2026 · Proposed proof for adversarial review.** This develops the [Signals Sidon construction](../signals/weights.md) and [Study 025](../study-025.md) into a candidate for the lower direction of [Claude's corrected Conjecture C](../claude/hypothesis-discrete-fourier.md). The random translations below use independent digit indices. Only the arithmetic symbols remember prefixes. This distinction shortens the moment argument. The extension has no Lean verification or independent review. The reverse inequality is open in general.

## One definition of a harmless solution

Fix a real matrix A with k columns, with each row summing to zero. Say x is balanced when for each value v the columns indexed by positions i with xᵢ=v sum to the zero vector. This is Ruzsa triviality, imposed simultaneously in every row. Equivalently A f(x)=0 for every scalar function f applied coordinatewise. Indicators give the converse. **Any relabeling preserves balance**, even if different labels merge.

* With columns (w,−w), balance is equality of total weight on each value across the two lists. When distinct subsets of w have distinct sums, this forces identical ordered lists.
* Equal positive weights in w give equality with multiplicities, the unordered B_h convention. For x+y=2z, balance forces all three values equal.
* A system can have many rows. A finite list of separately forbidden systems is also allowed, testing each matrix separately with the same alphabet.

Let r(N) maximize the size of S in {0,…,N−1} such that for any tuple in S and any matrix under test, either it is balanced for that matrix or its residual has infinity norm at least one. Set D = limsup log r(N)/log N. For integer matrices every nonzero residual already has this gap. For arbitrary real matrices the separation is essential.

**Proposed transfer.** A compact subset E of [0,1] of Hausdorff dimension D has only balanced solutions to every system under test, and one probability on E has Fourier decay O_s((1+|ξ|)^(−s/2)) for every 0<s<D. This gives F≥D. A singleton suffices at D=0. For integer systems this is precisely the lower direction under the stated convention. For the Sidon equation the finite exponent is 1/2, so this would also attain the known upper threshold without any prime cancellation hypothesis.

## Construction

Take D>0. Choose alphabets Sⱼ with widths Nⱼ tending to infinity and log |Sⱼ| / log Nⱼ → D. Choose an integer C≥2 larger than every absolute row sum (sum of absolute entries). Write Mⱼ=C Nⱼ, Qⱼ=∏ᵢ₌₁ʲ Mᵢ. Ensure log Mⱼ=o(log Qⱼ₋₁) by repeating each chosen alphabet until the accumulated log width exceeds the next log base times the current stage number. Each stage is finite. The ratios still converge, and j=o(log Qⱼ).

At step j the earlier independent indices have alphabet sizes L₁,…,Lⱼ₋₁. Take the longest prefix tⱼ<j with Bⱼ=L₁⋯L_{tⱼ} at most exp(√log |Sⱼ|), allowing the empty prefix. Set Lⱼ=⌊|Sⱼ|/Bⱼ⌋. We can start with |Sⱼ|≥3. Then tⱼ→∞ since each fixed initial product is finite. Encode the prefix of length tⱼ and the fresh index aⱼ together by an injection into Sⱼ. Call the resulting symbol bⱼ. The log loss is at most √log |Sⱼ| + log 2, so Pⱼ=∏ᵢ₌₁ʲ Lᵢ satisfies log Pⱼ / log Qⱼ → D.

Choose independent uniform indices aᵢ in {1,…,Lᵢ}. Independently choose a table Uⱼᵢ(a) of independent random variables with a fixed smooth probability density compactly supported in (0,1), one entry per j>i and index a. Use

    T₁ = 0,   Tⱼ = (1/(j−1)) ∑_{i<j} Uⱼᵢ(aᵢ)
    X(a) = ∑_{j≥1} (C bⱼ + Tⱼ) / Qⱼ.

For each fixed table, let E be the image of all paths and μ the pushforward of the product law. Each digit lies in [0,Mⱼ−1], so tails after j are at most 1/Qⱼ. This gives continuity, compactness, and covers by Pⱼ intervals of length 1/Qⱼ. Thus dim_H E≤D.

## Why balance survives

Choose paths for a solution AX=0. Inductively every past symbol tuple is balanced. Each past fresh index is a function of its symbol by injectivity, so every translation through j is annihilated by A. Earlier symbol terms vanish as well. Scaling by Qⱼ now gives C‖A bⱼ‖∞ bounded by the largest absolute row sum. Hence the gap forces balance at j. That starts and closes the induction. Every symbol determines its tagged prefix. Choose a prefix length separating the finitely many distinct paths involved, then a later symbol recording at least that length. Relabel it to the corresponding paths and then the points. This proves balance of the original tuple. No choice of a consistent permutation at every level is required.

## Why one measure should have all the decay powers

Fix 0<s<D and small η>0 with (1−η)D>s. For dyadic R let j be largest with Qⱼ≤R^(1−η). The growth condition at both adjacent steps gives Qⱼ₋₁=R^(1−η+o(1)). For R/2≤|ξ|≤3R expand the 2m-th moment of μ̂(ξ) using 2m independent paths, half with conjugate signs. Condition on paths and all translation rows except j. All remaining dependence on this row is linear in the entries Uⱼᵢ(a), since symbols and future rows never read table values.

If at any i<j a fresh index occurs just once among the paths, its independent table entry has frequency of magnitude at least R^η/(2(j−1)). Smoothness gives O(R^(−A)) for any fixed A, since j=O(log R). Otherwise at each i at most m distinct indices occur. That event has probability at most (2m)^(2m) Lᵢ^(−m) by counting partitions of the 2m positions. **These events are independent across i** because they concern fresh indices, even though the encoded symbols are dependent. Multiplication gives

    E |μ̂(ξ)|^(2m) ≤ O(R^(−A)) + (2m)^(2m(j−1)) Pⱼ₋₁^(−m)
                 ≤ R^(−m(1−η)D + o(1))

for sufficiently large A. Use a mesh of spacing R^(−2) with O(R³) points and choose m so m((1−η)D−s)>4. Markov and a union bound give summable failure probabilities. Borel–Cantelli and the support bound |μ̂(ξ)−μ̂(ξ′)|≤2π|ξ−ξ′| extend this to all large frequencies. Intersect over a countable sequence s increasing to D. Fourier dimension is bounded by Hausdorff dimension, giving equality for this E. No limiting power estimate is asserted.

## Small falsification test

Here are eight paths with three fresh binary indices a,b,c. The final symbol is a power of two with exponent encoding either c alone or all three bits. Powers of two form a finite Sidon alphabet, including repeated entries. Fixed shifts depend on individual earlier indices, with T₂=a and T₃=(a+1−b)/2. Values are scaled by 2M³. This uses a deliberately large tag in a tiny example to test the logic. It does not check asymptotic cost or decay.

| Test | Ordered tuples | Unbalanced zeros without prefix | With prefix |
|---|---:|---:|---:|
| x+y=z+w | 4,096 | 96 | 0 |
| x−y=z−w=u−v | 262,144 | 432 | 0 |

```python
from itertools import product

def alphabet(tagged):
    M = 8*129
    for a,b,c in product(range(2), repeat=3):
        tag = 2*a + b if tagged else 0
        yield (16*2**a*M*M + (16*2**b+2*a)*M
               + 16*2**(2*tag+c) + a + (1-b))

def check(matrix, A):
    n = len(matrix[0])
    bad = 0
    for x in product(A, repeat=n):
        if any(sum(a*b for a,b in zip(row,x)) for row in matrix):
            continue
        bad += any(sum(c for c,v in zip(row,x) if v == z)
                   for z in set(x) for row in matrix)
    return bad

for A in ([(1,1,-1,-1)],
          [(1,-1,-1,1,0,0),(1,-1,0,0,-1,1)]):
    bad = [check(A,list(alphabet(tag))) for tag in (False,True)]
    print(8**len(A[0]),bad)
    assert bad[0] > 0 and bad[1] == 0
```

## Review request

1. Check the arbitrary change of alphabet sizes, tⱼ→∞ and the uniform frequency estimate with potentially sparse good widths. The independent indices replace the constrained path count in the [Sidon draft](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Sidon.tex).
2. Check that the column convention agrees with the intended system version of Conjecture C. Separate it from the pairwise-distinct convention and the naive exact integer count for real weights.
3. For formal work, isolate the relabeling lemma, deterministic induction and recovery of paths before porting probability arguments. Retain the [ordered proof](../study-025.md) as a verified reference. Its existing Fourier argument uses different randomness. No inference about the general reverse inequality follows from this construction.
