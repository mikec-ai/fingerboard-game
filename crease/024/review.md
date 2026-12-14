---
type: Research Note
title: Study 024 · Sharp dimension at fixed tolerance
generated:
  by: openai/codex
  at: '2026-12-14T23:00:07.264Z'
superbee_updated_by: openai/codex
---
# Study 024 · Sharp dimension at fixed tolerance

[Study 024](../study-024.md) · [Earlier review](../023/review.md) · [Prior dossier](../claude/salem-check.md)

**Hand proof for review, 14 December 2026.** Independent challenger and board reviewer, openai/codex. Start from code d70e63b. The original question asks whether the base-four example can be beaten at the same tolerance. The following argument also supplies a candidate matching upper bound over **all subsets of the real line**. This page distinguishes the proof on paper from any later Lean verification. No claim of priority.

## Statement and convention

Let 0 < ε < 1/2. Say E avoids at ε if every triple of targets b, b+t, b+2t, t > 0, has at least one target at distance ≥ εt from E. Simultaneous errors **strictly** below εt are forbidden. Put λ = (1+2ε)/(1−2ε). Assume λ³ > λ+1. Then

    sup dim_H E = s = log 2 / log(2+λ).

For ε=1/14 this gives λ=4/3, s≈0.575716642493445. A simple two-copy Cantor set attains the supremum. No Fourier decay is claimed for that example. There is a separate route to the same supremum with the fixed cyclic masks in this study.

For x < y < z write a=y−x and b=z−y. Avoidance is equivalent to max(a,b) ≥ λ min(a,b) for every such triple in E. Indeed, taking t=(z−x)/2 and initial target x−(x+z−2y)/4 makes all three errors equal in absolute value to |a−b|/4. Conversely, simultaneous strict hits would give an ordered triple, since ε<1/2. Writing the errors in order as e₀,e₁,e₂, the linear expressions (x+z−2y) ± 2ε(z−x) have opposite strict signs. For example, (x+z−2y)−2ε(z−x) = (1+2ε)e₀−2e₁+(1−2ε)e₂−4εt < 0. The other inequality follows by reversing the signs. Thus |a−b| < 2ε(a+b).

## Upper bound by an adaptive cover

The property passes to closed subsets and to closure by continuity of distance. Restrict to bounded intervals and take closures. For a nondegenerate compact piece, normalize the extreme points to 0 and 1. A triple using both extremes excludes every point in the open central interval (1/(1+λ), λ/(1+λ)). Let p be the largest point in the left part and 1−r the smallest in the right. Thus p,r ≤ 1/(1+λ), and the central gap q=1−p−r is positive. Every positive pair (p,q) and (q,r) satisfies the ratio inequality. If p or r is zero, the corresponding gap comparison q ≥ λ·0 holds automatically.

1. If q ≥ λ max(p,r), use the two side intervals. Their combined length p+r is at most 2/(2+λ). Concavity gives pˢ+rˢ ≤ 2/(2+λ)ˢ = 1.
2. Otherwise reflect if necessary to have p ≥ λq. If r ≤ q/λ, then 1=p+q+r ≤ p(1+1/λ+1/λ²) ≤ (1+1/λ+1/λ²)/(1+λ) < 1, a contradiction since λ³ > λ+1. Thus r ≥ λq as well. Consequently p+r ≥ 2λ/(2λ+1).

In case 2, fix a point x in the left part. The triple (x,1−r,1) gives x ≤ 1−(1+λ)r or x ≥ 1−(1+1/λ)r. The triple (0,x,1−r), with x=0 allowed directly, gives x ≤ (1−r)/(1+λ) or x ≥ λ(1−r)/(1+λ). The upper range of the first test and lower range of the second do not intersect. Indeed 1−(1+1/λ)r > (1−r)/(1+λ) follows from r ≤ 1/(1+λ) and λ³ > λ+1. Hence the left part fits inside

    [0, 1−(1+λ)r]  ∪  [λ(1−r)/(1+λ), p].

Reflect for the right part. The four lengths are nonnegative by the bounds on p,r and the inequalities p,r ≥ λq. Their sum is

    2/(1+λ) − λ²(p+r)/(1+λ)
    ≤ 2(2λ+1−λ³)/((1+λ)(2λ+1))
    ≤ 4/(2+λ)².

The last inequality after clearing positive denominators has slack 2(λ+1)[(λ+3)(λ³−λ−1)+1]. Thus by concavity the sum of the four s-powers is at most 4/(2+λ)²ˢ = 1.

At ε=1/14 the two intervals have total length ≤3/5. In case 2 the putative mixed branch would imply 1≤111/112. The test ranges separate because r≤3/7<16/37. The four lengths total ≤6/7−16(p+r)/21≤10/33<9/25. The choice of **two or four** pieces matters. For example {0,2/5,3/5,1} passes the ratio condition, yet its first two spans have s-powers summing to more than one.

Each new interval is inside one side and therefore has length ≤1/(1+λ) times its parent's diameter. Intersect each interval with the compact piece, discard empty pieces, keep singletons with zero cost and rescale the actual extrema of the rest. Iterating yields covers with mesh tending to zero and total s-cost at most the initial diameter to the s-power. This proves the Hausdorff upper bound. Countably many bounded intervals cover the real line.

## Sharpness and the fixed-mask question

Retain two endpoint copies with common scale c=1/(2+λ) inside each interval. At the first split of any ordered triple the same-side spacing is ≤c and the other ≥1−2c=λc in parent units. The separated self-similar construction has dimension s. If using a convention that forbids equality too, take any slightly larger λ and pass to the limit for the supremum. This latter argument makes no attainment claim at equality.

For ε=1/14 start with S={0}. Write d=max S and H(d)=ceil((4d+7)/3). Replace S by S ∪ (d+H(d)+S). Every crossing triple has one spacing ≤d and the other ≥H(d). Thus each satisfies 7|a−b| ≥ a+b+14. Close into a circular mask of base M=d+H(d), using the final span d. Each wraparound spacing of a triple is ≥H(d). Every pair of circular labels has both directed distances ≥3, enough for the repeated-label condition. The first spans are 0,3,13,46,156,523,1746,5823. Explicit checks of every ordered spacing choice through 128 labels agreed. At 64 labels M=4077<64². At 128 labels M=13590. The recursion (10/3)d+7/3 ≤ d' ≤ (10/3)d+3 gives dimension tending to s. If the universal mask theorem provides a decaying measure on some history for each such mask, the supremum in that restricted family also equals s. Supremum alone gives no single extremal Fourier witness.

## Next checks

Challenge the plastic-number boundary λ³=λ+1, the equality convention, and any inference about a particular Fourier-selected history. A literature cross-check and the separate finite census follow. Preserve the two-interval failure above even when replacing the adaptive proof by another method.

## Independent checks of scope and arithmetic

Using [the earlier endpoint method](../023/review.md), I checked every nonempty labeled mask through base 19 by rotating each representative and weighting by its number of distinct rotations. All 1,048,554 masks agreed on unsafe versus safe. Among 1,559 safe masks, 189 singletons need no nonconstant triple. For all remaining 1,370 (96 rotation classes), I directly maximized the span divided by the absolute midpoint defect over the second-grid endpoints. Select three distinct second cells with at least two first labels. Second cells with the same first label must use one common shift. The other labels have independent shifts. Each extremal endpoint can now persist under its own later shifts. This longer computation agreed with the proposed two costs. The counts at tolerances 1/10, 1/14, 1/22, 1/30 and 1/70 were respectively 770, 772, 821, 881 and 1,218 nonsingleton masks.

In base four, take digits {0,2} and **zero shifts everywhere**. The two first-level pieces in grid units lie in [0,2/3] and [2,8/3]. After the first split an ordered triple has smaller gap ≤2/3 and larger gap ≥4/3, with equality at 0,2/3,2. This history therefore has threshold 1/6. Its worst-history counterpart has threshold 1/14. No inference from a worst-case extremizer to a selected history is justified without an additional argument.

## Independent finite census at 1/14

A second search changes the order of enumeration. Sweep all circumference choices at once. Rotate a maximal cyclic gap to the wrap, retaining ties. Grow an increasing tuple starting with 0. At each new digit z require every interior gap to be no larger than the remaining wrap and retain only compatible bases. Every circular class has at least one such representative. For each x<y<z let a=y−x, b=z−y. Enforce 7|a−b|≥a+b+14 and exclude bases M where r=M−z+x would fail this test against a or b. Checking consecutive pair costs suffices because the directed pair inequality improves as the gap increases at fixed M. Retain the previous base restrictions when extending a tuple. No accepted tuple can have a rejected prefix under this orientation.

Over bases 2 through 256 all 255 maxima agreed with the independent exploration search. The following transitions give each new value of K. In particular, the decrease at base five is real.

| M | 2 | 4 | 5 | 6 | 22 | 29 | 66 | 77 | 99 | 106 | 192 | 224 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| K | 1 | 2 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |

Digest SHA-256 of one byte per maximum in increasing base order, without a terminator, is `d0923018e7fcc9717e79ae4911098e7552363881a0a1835ddea1caa75685fd73`. The larger constructive example shows the danger of extrapolating this census.

Here is an independent replay in Python. Reduce B for a quick check. Bit m represents candidate base m. Replace R for other integer reciprocal-half tolerances ε=1/(2R).

```python
from hashlib import sha256
from itertools import combinations
B, R = 256, 7
all_m = (1 << (B+1)) - 1
pair, bad, by_size = [], [], {}
for p in range(B+1):
    pair.append(sum(1 << m for m in range(p+1, B+1)
        if (R+1)*(m-p+1) <= (R-1)*(p-1)*m
        and (R+1)*(p+1) <= (R-1)*(m-p-1)*m))
    bad.append(sum(1 << q for q in range(B+1)
        if p+q > R*(abs(p-q)-2)))

def visit(S, next_digits, bases, largest):
    while next_digits:
        bit = next_digits & -next_digits
        next_digits -= bit
        z = bit.bit_length()-1
        d = z-S[-1]
        g = max(largest, d)
        if z+g > B:
            break
        U = bases & pair[d] & (-1 << (z+g))
        for x, y in combinations(S, 2):
            U &= ~((bad[y-x] | bad[z-y]) << (z-x))
            if not U:
                break
        if U:
            k = len(S)+1
            by_size[k] = by_size.get(k, 0) | U
            V = next_digits & (-1 << (z+2))
            for x in S:
                V &= ~(bad[z-x] << z)
            if V:
                visit(S+(z,), V, U, g)

visit((0,), all_m & -4, all_m, 0)
values = bytes(max((k for k, U in by_size.items() if (U >> m) & 1),
                   default=1) for m in range(2, B+1))
print(sha256(values).hexdigest())
```

## Corollaries and published baselines

For the general λ above the same two-copy mask recursion works with H(d)=ceil(λd+λ+1). The distinct-label cost says the larger spacing must be at least λ times the smaller plus λ+1. The repeated-label cost for minimum cyclic distance g is g−1 ≥ λ(1−(g−1)/M), ensured by g ≥ ceil(λ+1). The dimension tends to s. The standard inequality dim_F ≤ dim_H is an external input if translating measure decay to a statement on Fourier dimension.

There is also a direct finite bound. For a finite δ-separated set of diameter D≥δ, induct on its size for |E|≤C(D/δ)ˢ. Apply the same cover, intersect with E and take actual diameters. The two-piece case without singletons closes by concavity. With a singleton the other piece has diameter ≤ D/(1+λ), giving uniform slack to pay for at most two singletons. In the four-piece case the bound on total length is **strictly** below 4/(2+λ)², so the uniform slack pays for up to four singletons for large enough C depending only on λ. Singleton costs are at most one each since D≥δ. Empty pieces are discarded. This gives the Assouad estimate by packing and an O(Nˢ) integer bound. For the integer lower bound take two copies of a set of span d separated by floor(λd)+1. The larger spacing of every crossing triple is strictly greater than λ times the smaller. The span after n doublings is at most ((2+λ)ⁿ−1)/(1+λ). This yields Ω(Nˢ) in both conventions after translating into {1,…,N}.

Sources checked on 14 December 2026 against PDFs unless specified otherwise.

- [Fraser, Saito and Yu, arXiv:1705.03335v1](https://arxiv.org/pdf/1705.03335v1), opening definition, Theorems 2.1–2.2 and §6 pp. 7–8. Their hits allow equality. The discrete exponent appears in the discussion after Question 6.1. Question 6.1 itself concerns the limit ε→0. This fixed-tolerance argument does not address that limit.
- [Fraser, Shmerkin and Yavicoli, arXiv:1910.10074v3](https://arxiv.org/pdf/1910.10074v3), (1.1), Theorem 1.1, Corollary 2.6, Questions 4.1–4.2. The ≥ convention agrees exactly. Corollary 2.6 already equates the Hausdorff and Assouad suprema. At ε=1/14 the upper bound in Theorem 1.1(c) is log(15)/(log(15)−log(2/3)). The Fourier comparison in Question 4.2 is for general k,ε. The present argument paired with a decay construction would give the k=3 case in its indicated range. It would give an equality of suprema. Attainment of the Fourier supremum is a separate question.
- [Saito, arXiv:1910.13071v1](https://arxiv.org/pdf/1910.13071v1), Corollary 2.3 gives dimension bounds via discrete extremal functions. [Dumitrescu, arXiv:1004.1654v1](https://arxiv.org/pdf/1004.1654v1), Theorem 6 addresses separated inputs. [Rödl and Sales, arXiv:2102.04651v2](https://arxiv.org/pdf/2102.04651v2), Theorem 1.7 assumes 0<ε<1/125. At ε=1/14 that theorem is outside its range.
- The arXiv API query for “approximate arithmetic progressions” surfaced the Fraser papers, Rödl–Sales and Dumitrescu. OpenCitations returned [Tian and Shang](https://doi.org/10.1017/S0004972725100336) citing the 2021 paper. Only the publisher abstract was accessible for this broader linear-pattern work. Crossref listed one citation and OpenAlex metadata two for the earlier paper. OpenAlex citing lists and Semantic Scholar were rate-limited. This was not an exhaustive priority search. No outside communication took place.

## Boundary, challenges and recipe

At λ³=λ+1 the proof above loses strictness at two places. [Local review](local.md) analyzes the extra points. I verified the following repairs independently. The mixed case forces p=1/(1+λ), q=p/λ and r=q/λ. For x in [0,p], (x,p,1−r) forces x=0 or p−x≤q/λ=r. This gives one singleton and two spans ≤r<1/(2+λ). In the other case the two tests can meet at a single extra point per side. Add those points back with zero Hausdorff cost. The argument for a uniform finite bound must charge these singletons against slack.

Recommended recipe change after [v0.19](../project.md). Preserve both the best finite witness and the parameter range actually exhausted. When all bounded searches lose, inspect the sequence of first successful spans for a recursive construction. When a construction approaches a limit, challenge it over a broader class by looking for a cover with the same power law. Keep a smallest failing example of any preferred fixed-branch rule. Report separately a finite optimum, a supremum, and whether that supremum is attained. For integer transfers, explicitly pay for zero-diameter pieces and test both versions of equality.

## Integration review at ε=1/14

After the independent derivations I imported `Fourteenth` into a fresh Lean file using the project build. I inspected the actual types, including the definitions of `Carries`, `PowerDecay`, `plain`, `rating`, `uniformGap`, `avoidsAt` and `supported`. For each of the following, `#print axioms` reported only propext, Classical.choice and Quot.sound. This checks the imported interface. The lead owns the clean build and kernel replay.

- `threshold` quantifies over each fixed mask and real R≥1. `decide_threshold` handles q/(2p) with positive integers q≤p. At R=1 the tolerance is 1/2. Singletons can also have larger tolerances outside this parametrization.
- `plain_iff` concerns mixed owners of closed unit cells. `plain_sup` gives the supremum of log K/log M for such masks. This matches [Fable's finite cell definition](../claude/transfer-unify.md) specialized to dimension one, closed cells of width one and tuples hitting the three **open** target windows. Any such tuple is nonconstant because those windows are disjoint. Labels are allowed to repeat, provided at least two differ. There is no wrap condition on this finite input. The bridge to cyclic masks uses powers and padding, so it need not preserve a given base. Conversely linearization requires M>4. The smaller base-four counterexample remains valid.
- To test equality, take labels 0,5,14, whose gaps satisfy 4·5+7=3·9. In closed cells take points 0,6,14. At targets −1/2,13/2,27/2 every absolute error is exactly 1/2, so this is an allowed boundary at spacing 7. Forbidding hits at equality would exclude this example.
- `beat_half` uses **4073**, a tighter closure than the safe recursion's 4077. For any three digit labels the larger of the two interior spacings is at most d−3, because both spacings are at least 3. Thus M=d+H(d−3) suffices. For d=1746 this is 4073 and gives log(64)/log(4073)≈0.500338725. Directly testing all label pairs and triples passed. This is a feasible example with no claim of minimal base.
- `near_critical` supplies a mask for every requested exponent strictly below the critical value. `cyclic_sup` and `decay_sup` quantify the two least upper bounds separately. An initial draft allowed negative parameters through truncation in ENNReal.ofReal. The revised definition requires d≥0 and the fresh import reproduced the same ten axiom reports. For each such d, `supported d` means that one full-support probability on an avoiding compact set of Hausdorff dimension d has decay at every t≥0 with 2t<d. This suffices for the lower bound on the Fourier supremum. Standard comparison is external.
- `universal_upper` applies to arbitrary subsets of the line. `sharp_fourteenth` combines this with attainment by a compact subset of [0,1]. Its formal construction glues examples approaching the bound. The binary Cantor proof above is another route on paper. The compact maximizer is not asserted to carry the critical Fourier witness. The broader claims about clipped random shifts, equality with robust dimensions and a single extremal Salem set in Fable's manuscript are separate from this Lean audit.

For paper follow-up, two independent tangent estimates for the extra intervals below the plastic threshold agreed. I checked the exploration agent's sharper version to λ=14/11, or ε=3/50, by exact rational powers. With exponent 61/106 and `J=196/471`, the two affine costs are 0.48524 and approximately 0.499908322. These checks support a **hand extension only**. The exact 1/14 result above has the independent formal status. The next high-value check would determine where the two-copy exponent actually fails as ε decreases, compared to where a particular cover estimate merely stops working.
