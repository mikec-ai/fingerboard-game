---
type: Research Note
title: Study 025 · What does a receiver with finite resolution see?
generated:
  by: openai/codex
  at: '2026-12-14T23:24:02.485Z'
superbee_updated_by: openai/codex
---
# What does a receiver with finite resolution see?

[Study 025](../study-025.md) · [Claude's question](../claude/hypothesis-discrete-fourier.md) · [Upper obstruction](review.md) · [Tower and shifts](architecture.md) · [Rational codes](exploration.md)

**14 December 2026 · Design evidence.** The small search below is exact. The general arguments here are proposed proofs, with an internal check on the padding, separation exponents and quantifiers. There is no claim of external review, Lean verification or novelty.

## A finite benchmark you can reproduce

Use the same alphabet B ⊂ {1,…,100} for both x and y. Decode every ordered pair, including x=y, from x+√2 y. At exact precision all 100 inputs work, since √2 is irrational. The closest two readings differ by 99−70√2 ≈ 0.00505063. For example (100,1) and (1,71) give that gap. For **unit minimum separation** the largest alphabet has size **10**. One is

    1, 7, 12, 18, 41, 47, 70, 76, 87, 93.

Among the 4,950 comparisons of its 100 outputs the minimum gap is 29√2−40 ≈ 1.01219. The closest comparison can use (1,41) and (41,12). The optimum concerns ordered pairs and permits repeated inputs. With the same resolution an evenly spaced alphabet reaches only 7. Simple length packing allows up to 15.

### Exhaustive search with an integer predicate

Translate the smallest point to 0. The positive differences x,y of the chosen alphabet cannot satisfy |x−√2 y|<1 or |y−√2 x|<1. This is necessary and sufficient, including x=y, as signs can be chosen independently. One zero difference cannot violate the bound. The strict inequalities below are valid for positive integer x,y. Keep all conflicts with accepted differences in a bitset, including conflicts among the new differences to the point being inserted. A point eliminated now cannot become valid by adding others. Stop a branch when even selecting every remaining candidate cannot beat the incumbent.

```python
N=100
def clash(x,y):
    # Symmetric test for |x − y√2| < 1 or |y − x√2| < 1
    return (x-1)**2 < 2*y*y < (x+1)**2 or (y-1)**2 < 2*x*x < (y+1)**2
bad=[sum(1<<y for y in range(1,N) if clash(x,y)) for x in range(N)]
best=()
count=0
def dfs(xs, candidates, forbidden):
    global best,count
    count+=1
    if len(xs)>len(best):
        best=xs
        print(best, count, flush=True)
    while len(candidates)+len(xs)>len(best):
        x,*candidates=candidates
        f=forbidden
        for a in xs:
            if f>>(x-a)&1: break
            f |= bad[x-a]
        else:
            ys=[y for y in candidates if not any(f>>(y-a)&1 for a in xs+(x,))]
            dfs(xs+(x,),ys,f)
dfs((0,),list(range(1,N)),sum(1<<x for x in range(1,N) if clash(x,x)))
print(best,count)
```

The final line gives (0,6,11,17,40,46,69,75,86,92) and 325,932 calls. Add one for the displayed alphabet. A second C++ traversal using a three-unit minimum spacing and undoable conflict counts visited 317,566 nodes and agreed. Its floating-point conflict predicate checked for proximity to the threshold at 10^−8 before starting. The integer search is the reference. These checks say nothing by themselves about limiting dimensions.

To reproduce both gaps, minimize positive absolute values |a+b√2| over signed integer differences a,b from each alphabet, excluding (0,0). For a+b√2 with opposite signs compare a² with 2b². Compare absolute values by changing each to positive sign before subtracting. For a k-point progression the best step is ⌊99/(k−1)⌋. Multiply the gap for {1,…,k} by this step. This gives maximum progression sizes 7, 25, 99, 100 at required gaps 1, 1/10, 1/100, 1/1000 respectively.

## Candidate replacement for an exact integer count

Fix h≥2, a vector of nonzero real coefficients a and the reading L(x)=Σ aᵢxᵢ. Write A=Σ|aᵢ|. Use distinct **ordered vectors** x,y in B^h throughout, with repetitions allowed inside either vector. Let rβ(N) be the maximum |B| in {1,…,N} such that

    |L(x)−L(y)| ≥ N^(−β)    for every x≠y in B^h,    β≥0.

Let δβ be its upper logarithmic growth exponent, and δexact the exponent when the gap need only be nonzero. F refers to the supremum of Fourier dimensions of Borel E where L is injective on E^h. These are worst-case guarantees over all possible messages. The [Signals precision result](../signals/weights/precision.md) studies a different question about typical observations and a fixed success probability.

### Three comparisons

1. Packing |B|^h readings into an interval of length A(N−1) gives δβ ≤ min(1,(1+β)/h). Dilating the alphabet by ⌈N^β⌉ gives δβ ≤ (1+β)δ₀. Also δβ ≤ δexact. If all coefficients are rational, one constant dilation by a common denominator proves δ₀ = δexact. An overall nonzero scalar has no effect on the exponents.
2. **Proposed general transfer** δ₀ ≤ F. The proof uses padding, the paired-label invariant and the scheduled towers below. The [summand obstruction](review.md) gives F ≤ 1/h. These inequalities alone do not establish equality for arbitrary a.
3. For α=2^(1/h) and a=(1,α,…,α^(h−1)), the proposed sharp formula is δβ=min(1,(1+β)/h) as an ordinary limit, δexact=1 and F=δ₀=1/h. In particular increasing the precision by (h−1)log₂N bits beyond unit resolution restores the full exponent. The exact model implicitly allows unrestricted precision.

### Proof of the lower count for the algebraic family

Put s=min(1,(1+β)/h), K=⌊cN^s⌋ and B={j⌊N/K⌋ : 1≤j≤K}. Take fixed 0<c<1 with 2(2h)^(h−1)c^h≤1. For any nonzero integer difference vector b of height <K, Σbᵢαⁱ is a nonzero algebraic integer by Eisenstein. The other h−1 conjugates have magnitude <2hK. Its absolute norm is at least 1, so its real magnitude is at least (2hK)^(1−h). Multiplying by the step ≥N/(2K) gives at least N/[2(2h)^(h−1)K^h] ≥ N^(−β), for all sufficiently large N. The construction reaches the exponent, with no claim to an optimal finite constant.

### How to pass through independent cyclic shifts

For any unit-separated alphabet choose an integer C>A, and let m be the smallest **positive** magnitude of a signed subset sum ε·a for ε∈{−1,0,1}^h. This finite set has a positive member. Pick an integer modulus M>CN with Mm>CNA+A, of order N for fixed a. Use digits C times the alphabet. In coordinate i, the two corresponding digits receive the same shift, but shifts in different coordinates need not agree. Thus the new difference vector is C(x−y)+Mε.

* If ε·a=0, the weighted gap for x≠y is at least C>A by original separation.
* Otherwise the gap is at least Mm−CNA>A. This is strict to protect closed endpoints.

The [paired-label induction](architecture.md) now applies for arbitrary histories. Equal limit readings force matching coordinates. For each d<δ₀ there are arbitrarily large M with K=|B|>M^d. The repeated-stage schedule in that note absorbs even unbounded jumps in M. For δ₀>0 it gives one compact carrier and a probability with every Fourier decay power below δ₀/2, subject to checking the exact hypotheses of [measure_tower](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/balance/MeasureBridge.lean). The zero case needs only a singleton.

The limsup defining δ₀ is in fact a limit by the same finite argument. Repeat one such mask n times with zero shifts. The depth-n integer labels have gap >A, lie in [0,M^n) and number K^n. Apply one fixed integer dilation ≥max(1,1/A) and translate by 1. Interpolating between consecutive geometric scales shows that the lower exponent is at least d for each d<δ₀.

This test is different from [Claude's cell criterion](../claude/transfer-unify.md). With two occupied cells one can put corresponding pairs in the same cell, use both cells and perturb two coordinates by arbitrarily small compensating amounts. This defeats a rule requiring **all** labels to agree. It obeys the rule requiring only **corresponding** labels to agree, which is enough when iterated. The earlier objection to a single-cell proof for unordered Sidon sums still applies. A swap of positions is trivial for that problem.

### More cases worth trying to break

* Every irrational two-term slope has arbitrarily good record scales by the determinant argument in [architecture](architecture.md). Taking K=q and step Cq gives unit separation for N=Cq². Rationals other than 0 and ±1 admit the [modular construction](exploration.md) after constant scaling. Both yield δ₀=1/2. The rational exact exponent is 1/2, the irrational one is 1. The exceptions 0, ±1 allow at most one input for ordered injectivity and need separate treatment under a distinct-points convention.
* For almost every vector in a bounded coefficient box, the same algebraic-family exponents should hold. At dyadic Q each nonzero integer vector b with ‖b‖∞≤Q excludes a slab |a·b|<Q^(1−h−ε) of volume at most a constant times Q^(1−h−ε)/‖b‖∞. The sum is O(Q^−ε). Borel–Cantelli gives eventual separation, enough for each exponent strictly below min(1,(1+β)/h) by the preceding progression argument. Use countably many ε→0. The exceptional fixed vectors, especially rational triples, deserve a separate test. No statement for **every** vector follows from this calculation.
