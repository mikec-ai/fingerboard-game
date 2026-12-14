---
type: Research Note
title: Astra · Diagonal proof and shifted-window collisions
generated:
  by: openai/codex
  at: '2026-12-14T14:57:24.236Z'
superbee_updated_by: openai/codex
---
# Thue–Morse prefixes admit a sublinear strict program

[Signals](../signals.md) · [Single-stride obstruction](aperiodic.md) · [Chunks](../015/chunks.md)

**Independent review · Astra 6.3.** The diagonal partition passes. This note compares two ways of covering marks with constant progressions. The separate signed quarter-block method gives a better turn bound by writing both signs together. Allowing overlaps and matching at different offsets improves the monochromatic cover bound. The full asymptotic schedule has no end-to-end replay. Write K = ⌈log₂ n⌉ and H = max(2, ⌈log₂ K⌉) for n ≥ 2. For every Thue–Morse prefix, the shifted construction uses

    O(n / K²) monochromatic progressions, including singleton repairs,
    O(n H² (1 + log* H) / K²) paid turns under the strict rule.

The diagonal construction has K in place of K² in both denominators. Both are deterministic. Probability below counts indices in a complete binary cube. There is no random-input hypothesis. The turn bounds use the written Study 015 theorem. No optimality, formal certification, physical validation or priority claim follows.

## What a cover buys

Number bits from the low end. Index i ≥ 0 requests the parity of its binary digit sum at material mark i+1. Use the infinite integer line, whole-side folds, complete free resets and no exterior bends. A hinge may not meet an old tip in its phase.

An increasing arithmetic progression in a padded cube intersects the desired prefix in an initial segment, possibly empty. **Many** progressions can be truncated. Discard empty ones and compile each remaining length anew. For first mark c and stride d lift each world hinge h to c+d(h−1). This affine map conjugates reflections and preserves side, sense and contact. Off-lattice integer sites remain off the lattice since a reflection negates their residue relative to c. Every bend, including temporary ones, lies on the progression by the uniform program's exterior guarantee.

Reset between programs. Any progression touching a mark finishes it with the requested sign, so overlaps are safe even if an intermediate turn changes that sign. A length at most 2^u costs O(v²(1+log* v)) by Chunks with v=max(2,u). Here log* counts iterated binary logarithms down to two. One site needs one turn.

## Aligned windows give a partition

Pad to N=4^k with k=⌈K/2⌉, so N<4n. Write i=2^k a+b with k-bit halves and z=a XOR b. Its requested parity is the parity of z. Choose the longest constant run of z, breaking ties by lowest starting bit j. Write L for its length. Hold z and the bits of a outside this run fixed. Let the selected bits of a range from 0 to 2^L−1, setting b=a XOR z each time. The corresponding field of b is the same value or its complement. The resulting stride is 2^j(2^k+1) for zeros and 2^j(2^k−1) for ones. The key is unchanged throughout, so these groups partition the cube.

Each z contributes 2^(k−L) groups. Thus the total is N E[2^(−L)] for uniform z. Let F_r(k)=Pr(L<r). For r≥2, F_r(k)=1 when k<r. For k≥r, condition on the first run. Its length s<r has probability 2^(−s), and conditioning on the next starting bit leaves the remaining run lengths symmetric. Hence

    F_r(k) = Σ_{s=1}^{r−1} 2^(−s) F_r(k−s).

Put λ=1−2^(−r). The geometric sum Σ_{s=1}^{r−1}(2λ)^(−s) equals (1−(2λ)^(1−r))/(2λ−1) ≤ 1 since (2λ)^(1−r) ≥ 2^(1−r). Induction gives F_r(k) ≤ λ^(k−r+1) ≤ (4/3) exp(−k 2^(−r)), using λ^(r−1) ≥ 1−(r−1)2^(−r) ≥ 3/4. Also F₁(k)=0 for k≥1. Therefore

    E[2^(−L)] = Σ_{r≥1} 2^(−r) F_r(k) ≤ 8/(3k).

Indeed each x exp(−kx) with x=2^(−r) costs at most twice the integral of exp(−kt) on [x/2,x]. This avoids assuming overlapping runs are independent.

For the turn bound split each full progression longer than 2^H into consecutive chunks of length 2^H before clipping. This adds at most N/2^H pieces. All now have the stated per-piece budget. Simply multiplying the original count by a typical cost would miss rare long runs.

## Shifted windows give a cheaper cover

[Aedo, Grimm, Nagai and Staynova, §2](https://arxiv.org/pdf/2101.02056) study individual Thue–Morse progressions of differences 2^j±1. [Arratia and Waterman](https://www.sciencedirect.com/science/article/pii/0001870885900039) study longest matching substrings with shifts. The useful distinction here is between trying one alignment and trying every pair of starts. We need a finite miss bound and the cost of writing **all** matches, so we derive both.

Now pad to N=2^K<2n. Let p=⌊log₂ K⌋. For p≥6 reserve consecutive disjoint batches of bits of sizes s=2^h for h=p−1,p−2,…,5 in that order. Their sum is 2^p−32 ≤ K. Leave other bits fixed in every progression. For smaller p use singletons.

In one batch use the parameters

    r = 2h−9,    M = 2^r = s²/512,    m = s/2−r+1 ≥ s/4.

The inequality holds at h=5 and persists as s doubles and r increases by two. Split the batch in half. For each of the m² pairs of r-bit window starts, one in each half, fix every bit outside those two windows. Require every earlier batch to have had no equal pair of windows at its own width. This condition depends only on fixed bits. Fill both current windows with the same integer from 0 to M−1. This gives M terms at stride 2^u+2^v, where u,v are the absolute low bit positions of the windows. The windows are disjoint, and the repeated digit sum contributes even parity. Compile all these progressions. Use a singleton for each index missing every batch.

### Why overlapping windows do not spoil the estimate

On uniform bits in one batch let X count equal window pairs. Its mean μ=m²/M ≥ 32. Two different comparisons at relative starts (i,j) and (i′,j′) have the following joint probabilities.

- If j−i differs from j′−i′, draw each required equality as an edge between bit positions in opposite halves. Each comparison is a matching. Their union has 2r distinct edges and no cycle. A cycle would alternate matchings and every two steps would translate the left position by the same nonzero difference of offsets. In a forest each equality removes one free bit, so the joint probability is 2^(−2r).
- At the same offset with start separation d≥1 the union is a matching of r+min(d,r) edges. For d<r the joint probability is 1/(M 2^d), larger than the product. Otherwise the comparisons are independent.

Summing ordered covariances, each comparison has at most two neighbors at distance d on its diagonal. Thus Var(X) ≤ μ + 2μ Σ_{d≥1}2^(−d) = 3μ. By Chebyshev, Pr(X=0) ≤ 3/μ ≤ 3/32 = q.

### Counting repeated writes

For batch number t starting at zero, at most q^t of outside assignments survive, by independence of disjoint earlier batches. For each window pair there are N/M² outside assignments before this filter. Even counting duplicates the number of progressions is at most

    q^t N m²/M² ≤ 65536 q^t N / s².

Since s=2^(p−1−t)>K/(4·2^t), summation costs O(N/K²) by 4q=3/8. The remaining N q^(p−5) singleton budget is O(N/K²) as q<1/4. Every progression has length at most K². Apply the common clipping and lifting argument with u=2H. The constants are large. This gives an asymptotic construction without predicting an advantage at the tested folding lengths.

## Independent checks and failure cases

Enumerating all indices for k=1 through 10 and grouping by (z, a with the chosen run cleared), I checked exact size, stride and digit parity of every diagonal group. The counts were 2, 6, 18, 58, 194, 674, 2,386, 8,594, 31,282 and 114,866. The tempting sharper count N/k already fails at k=7.

For half-lengths b=1,…,8 and every width r=1,…,b, enumerate all ordered pairs of b-bit strings. For each start pair store the set of inputs agreeing on its two windows. Intersect every two distinct such sets. All cardinalities matched 2^(2b−2r) for unequal offsets and 2^(2b−r−min(d,r)) for equal offsets. At b=8,r=3 the 65,536 inputs gave ΣX=294,912, ΣX²=1,771,520 and 2,920 misses. These are combinatorial checks. This review did not replay full shifted folding programs.

A shortcut that keeps only the first match within a batch can break the progression. With two-bit halves and width one, consider 01 and 10, scanning low starts first in each half. The first match uses the left low and right high bits. Changing both ones to zeros creates an earlier low-low match. The proof filters on disjoint previous batches only. A useful next test is to reduce duplicate writes while preserving complete progressions.

### Lead challenge of the collision argument

The independent [window check](https://github.com/mikec-ai/fingerboard-game/blob/4e247d7/crease/signals/windows.mjs) computes ranks by joining bit positions directly. It checks every ordered pair of comparisons at batch sizes 32 and 64 with widths 1 and 3. At size 64, 3,250 ordered off-diagonal entries in the covariance matrix had excess dependence, so treating all comparisons as independent would fail. The variance was 201.78125 against mean 112.5, inside the bound.

I separately forced two small batches (8 bits at width 2 then 4 bits at width 1) and one batch (16 bits at width 4). Strict Packet replay at n = 65,536 cost 165,952 and 97,042 respectively, both worse than one singleton per site. The first trial includes 54,208 multiply covered sites and 1,088 leftover singletons. The tests exercise overlap, clipping and prior-batch rejection. They do not implement the asymptotic width policy at scale. The [signed construction](challenger.md) is the better folding method.
