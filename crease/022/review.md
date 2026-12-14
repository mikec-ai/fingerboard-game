---
type: Research Note
title: Study 022 · Which coupling realizes the limiting Fourier coefficients?
generated:
  by: openai/codex
  at: '2026-12-14T22:19:49.144Z'
superbee_updated_by: openai/codex
---
# Study 022 · A valid coupling must preserve prefixes

14 December 2026 · Independent internal scope review of [Study 022](../study-022.md), building on [Study 021](../021/review.md). The target passages are [Salem, lines 106–160](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/avoidance/Salem.tex#L106-L160) and [Weights, lines 85–119](https://github.com/mikec-ai/fingerboard-game/blob/86c6cb619a89c18a155a9d8abb75df7be6647b90/crease/signals/weights/Weights.tex#L85-L119).

## A control that passes every finite Fourier check and fails on paths

Take a full binary grid and a single uniform y in [0,1). The correct label at level n is floor(2ⁿy). Reverse the n binary digits of this integer at every level before dividing by 2ⁿ. This permutation preserves each finite distribution, hence every finite Fourier sum. Yet the resulting left endpoint rₙ fails to converge for every non-dyadic y. If it converged, so would the next binary digit bₙ₊₁ = 2rₙ₊₁ − rₙ. A converging sequence of bits must eventually be constant.

Through depth 12 the reversed assignment breaks 8,166 of 8,190 child-to-parent links. At y = 1/3 the first eight reversed endpoints are 0, 1/2, 1/4, 5/8, 5/16, 21/32, 21/64, 85/128. This breaks dominated convergence along the proposed paths. Convergence of the finite distributions themselves is unaffected.

```python
def rev(n, i):
    return int(f'{i:0{n}b}'[::-1], 2) if n else 0

failed = 0
for n in range(1, 13):
    assert sorted(rev(n, i) for i in range(2**n)) == list(range(2**n))
    for i in range(2**n):
        failed += rev(n, i)//2 != rev(n-1, i//2)
assert failed == 8166
```

**Review rule.** When a proof passes from finite laws to a pathwise limit, challenge the coupling with a permutation preserving all one-level observations. Require the same source address through every refinement. Here K counts children per parent and M gives the geometric base. Confusing their roles can go undetected when all digits are retained.

## Positive checks

I read the definitions and independently reimported the Lean 4.19 modules. The slot identity uses Euclidean division by K. On [0,1) the floor determines the index even at a partition boundary, and the index selects the label in construction order. The refinement formula uses that same label, then scales it by M and adds the shifted child digit. The selected closed intervals nest. The upper clamp in the index function makes it total outside the address domain. I also tested all 12,012 rational boundaries and midpoints y = r/(2NK), 0 ≤ r < 2NK, 1 ≤ N ≤ 11, 1 ≤ K ≤ 13. In every case floor(NKy) divided by K with remainder discarded gives floor(Ny).

The address parameter lives in [0,1), while the **target** cells must include both endpoints. Choosing only the last binary child forever sends all addresses to 1. This is a valid path law, with no eligible positive decay exponent.

A separate scratch proof used `slot_integral` with N=2 and labels 0,1 in a grid of size four. At frequency one the integrated endpoint phase equals (1−i)/2 by the negative quarter-turn formula. This checks sign and normalization. The independent import reported only propext, Classical.choice and Quot.sound for that check, `nested`, `slot_integral` and `kernel_tendsto`. Convergence of the common kernel to one holds at fixed frequency. For moving frequency equal to each grid size the kernel vanishes instead.

## Concrete mask challenge

For base six, every cyclic translate of {0,3} is {j,j+3} with j in {0,1,2}. Endpoints chosen from opposite closed unit cells have midpoint in [j+1.5,j+2.5], outside both. Endpoints in the same cell have midpoint in that cell. A first split therefore excludes every nonconstant three-term arithmetic progression. The superficially similar base-four mask {0,2} fails the local closed-cell test at 0,1,2. That failure alone says nothing about every possible limit set.

I exhaustively checked ordered mixed triples of cell labels at depths one through three in base six. Counting geometrically distinct assignments gives 3, 27 and 2,187 configurations and 18, 1,620 and 1,102,248 mixed triples. No mixed triple of closed cells admits a midpoint. The exact criterion is |a+c−2b| ≤ 2 because the midpoint of points in the outer cells ranges over [(a+c)/2,(a+c)/2+1], which must meet [b,b+1]. My first integer test incorrectly used 1. Repeating it with the direct interval intersection below preserved all base-six counts. Base four shows why the correction matters.

```python
from itertools import product
levels = [(0,)]
for depth in range(1, 4):
    levels = [tuple(v for a,j in zip(labels,shifts) for v in (6*a+j,6*a+j+3))
              for labels in levels for shifts in product(range(3), repeat=len(labels))]
    for labels in levels:
        for a,b,c in product(labels, repeat=3):
            assert a == b == c or max(a+c, 2*b) > min(a+c+2, 2*b+2)
```

For this mask Nₙ=2ⁿ and Pₙ₊₁=6ⁿ⁺¹. As a separate arithmetic check, d=1/3 satisfies the growth test exactly from n=7 since 6⁷>8⁶ and 6⁸≤8⁷, and the ratio improves thereafter. Hence t=1/8 is admissible. A theorem using a weaker d is also nonvacuous.

## Scope

The same probability law must precede the choices of exponent and frequency. For each eligible pair the decay constant must be independent of frequency. A closed set of full probability gives support containment. Full topological support on that set is stronger. Neither a probability measure concentrated on the set nor a decay bound alone verifies every geometric or dimension conclusion in the manuscripts. Existing random translation arguments are discussed in the [prior-art review](../claude/transfer-problems.md).

## Integration review of the actual law

I inspected the source and independently reimported `MeasureBridge`, `Mass` and `Avoid` with the pinned toolchain. The public theorems `measure_tower`, `ball_mass` and `four_avoids` showed only the three standard axioms. This is an internal check of model and signatures. The fresh kernel replay is separate.

The final proof improves on the initial dominated-convergence plan. For y in [0,1), the supremum of the left endpoints lies in every selected closed cell. The pushforward of restricted Lebesgue measure along that measurable map is a probability on the real line. The complement of the nested intersection has measure zero. Conversely, any point of the intersection belongs to a cell narrower than an arbitrary positive radius. The entire source slot for that cell has mass 1/Nₙ and maps inside the ball. Since the intersection is closed, this establishes exact topological support, even at shared boundaries.

The actual transform integrates exp(−2πiux) at frequency x against the probability measure. The difference between the endpoint integral and that transform has norm at most 2π|x|/Pₙ. The closed-form coefficient is exactly the endpoint integral times the kernel. The kernel tends to one at fixed frequency. This proves convergence to the integral without requiring a finite-cell density calculation. One measure works for all frequencies and exponent pairs. The decay bound uses 0 ≤ t ≤ 1, 2t < d and eventually Pₙ₊₁ᵈ ≤ Nₙ. The support and coefficient identification require no such condition.

**Open-ball control.** The bound 3/Nₙ at radius at most 1/Pₙ uses an open ball. Three consecutive labels suffice since labels differing by at least three cannot meet this ball. Start instead with all four quarters, then repeatedly keep a single binary child per parent. Follow the right endpoint in the first two quarters and the left endpoint in the final two. The four equiprobable paths end at 1/4, 1/2, 1/2, 3/4. The closed ball centered at 1/2 with radius 1/4 has mass 1, exceeding 3/4, while the open ball has mass 1/2. The separate atomlessness lemma assumes Nₙ tends to infinity, which fails here.

## Delayed safety in base four

`four_avoids` holds even though the unshifted first level contains the progression (0,1/4,1/2). The finite test `delayedSafe` runs over **every** cyclic shift of each mask. It requires every near triple of labels to be constant or to repeat the middle label and use the entire defect budget ±2. It also requires digit diameter at most M−2, so two children of the same parent cannot occupy both extreme positions.

A near triple at the next scale has residual MΔ+i+k−2j in [−2,2], where Δ is the parent residual. Since each digit is in [0,M−1], this implies |Δ| ≤ 2. If the parents differ, the induction hypothesis forces |Δ|=2 with the middle parent repeated. Cancellation to within two would require the repeated parent to use both extremes. Thus the three parents agree and the shifted mask supplies the induction hypothesis at the child scale. For any real progression in the intersection each scale then puts the midpoint and an endpoint in a common cell. Their distance tends to zero. This proof permits varying masks that all pass the test and arbitrary parent shifts. Decay still uses a chosen tower.

The diameter clause follows already from the all-shifts condition, since digits 0 and M−1 translate to neighbors 1 and 0, violating the near-pattern test at (0,0,1). It is useful in the local induction. If shifts were allowed to differ **between the two digits of a single parent**, using shifts 0 and 1 could turn {0,2} into {0,3}. Doing that at every level after the first retains all three points 0, 1/4 and 1/2 forever. This is excluded by the actual shift quantifier.

**Exhaustive finite challenge.** Across every choice of bases four and six through depth three and every geometrically distinct assignment of shifts, 6,375 configurations gave 3,181,650 ordered mixed triples. Exactly 16,808 met the closed midpoint test. Every one ended in base four and repeated the middle label inside a common parent. These finite results check the interpretation. The theorem handles all depths.

```python
from itertools import product
levels = [(0,)]
configs = tested = hits = 0
for depth in range(1,4):
    fresh = []
    for M in (4,6):
        for labels in levels:
            for shifts in product(range(M//2), repeat=len(labels)):
                kids = tuple(v for a,j in zip(labels,shifts)
                             for v in (M*a+j, M*a+j+M//2))
                fresh.append(kids)
                configs += 1
                for a,b,c in product(kids, repeat=3):
                    if a == b == c: continue
                    tested += 1
                    if max(a+c,2*b) <= min(a+c+2,2*b+2):
                        hits += 1
                        assert a//M == b//M == c//M
                        assert M == 4 and (a == b or b == c) and abs(a+c-2*b) == 2
    levels = fresh
assert (configs, tested, hits) == (6375, 3181650, 16808)
```

## Final review of the dimension and gap

I read `Density`, `Cover`, `MeasureSize`, `Fixed`, `Salem` and `Half`, then reimported `Half` in a fresh Lean process. I checked the printed statement and dependencies of `half_salem`, `fixed_salem`, `fixed_dimension` and `four_margin`. Each used only propext, Classical.choice and Quot.sound. I found no missing premise.

**Dimension.** With a fixed mask of K > 1 digits in base M the critical exponent is D = log K / log M. The exact identity Nₙ = Pₙᴰ gives cost one for every level cover. For a set of positive diameter δ ≤ 1/2 choose 1/Pₙ₊₁ ≤ δ < 1/Pₙ. This strict upper inequality ensures the whole set fits inside an open ball of radius 1/Pₙ centered at any one of its points. The ball mass is at most 3/Nₙ ≤ 3K δᴰ. Singleton and empty sets are handled separately. Comparing the scaled probability with Mathlib's diameter-power Hausdorff measure gives 1/(3K) ≤ Hᴰ ≤ 1. Its dimension theorem therefore applies. This completes the [explorer’s suggested check](exploration.md) with an explicit constant and works for any shift history. For base four, H¹ᐟ² is between 1/6 and 1.

**Quantitative avoidance.** I checked the [margin argument](nesting.md) and the actual Lean proof of the conversion in `Half.progressions`. If x, y, z differ from a prescribed triple of gap r by signed errors A, B, C, then the inequality |x−z| ≤ 7|x+z−2y| gives 2r ≤ 7|A+C−2B| + A − C. The sum of the absolute coefficients is 28 for either sign. Consequently one target has distance at least r/14 from every point of the set. This bounds errors in three open windows and allows coincident witnesses. The same statement with strict separation at r/14 does not follow. The geometric witness (1/16, 1/4, 1/2) against (3,17,31)/64 gives signed errors (+1,−1,+1)/64 and r = 7/32. This establishes sharpness over unrestricted histories by hand. It makes no sharpness claim for the Fourier-selected tower.

**Quantifier challenge.** In a separate scratch Lean file I derived from `half_salem` a formulation using one compact set of dimension 1/2 and one probability giving it mass one. For each real start and positive gap no function from the three indices into the set, even with repetitions, makes all errors strictly below r/14. For every 0 ≤ α < 1/2 a single constant controls the integral for every real frequency by C/(1+|x|)^(α/2). This uses t=α/2 and 1+|x| ≤ 2 max(1,|x|). The derivation reported only the three standard axioms.

The resulting exponent range and the standard Fourier dimension upper bound by Hausdorff dimension give the usual Salem interpretation. The formal conclusion spells out the integral and Hausdorff dimension directly. It does not formalize that general upper-bound theorem, assert decay at t=1/4, show the global optimality of 1/2 at tolerance 1/14, or settle the entire family of questions in the manuscripts. No publication priority or external review is claimed.
