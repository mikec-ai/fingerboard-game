---
type: Research Note
title: Study 023 · Compatible endpoints and cyclic seeds
generated:
  by: openai/codex
  at: '2026-12-14T22:35:50.261Z'
superbee_updated_by: openai/codex
---
# From a failed test to compatible endpoints

[Study 023](../study-023.md) · [Consecutive digits](adjacent.md) · [Prior sufficient condition](../022/nesting.md)

## What the finite implication checks

In `crease/balance/Obstruction.lean`, `obstruction_of_not_safe` proves that every failed delayed-safety test produces the finite witness `obstructed m`. One root rotation selects child cells. A single assignment g of one further rotation per child simultaneously makes the three specified endpoints available. In particular, two visits to one child must use the same g value. The endpoint coordinates form an exact progression with distinct outer points. Carrying those endpoints into an infinite history is the separate persistence step.

When a root rotation keeps both extremes, or keeps two adjacent digits, the [adjacency proof](adjacent.md) already supplies a witness. In the remaining case the three labels u,v,w of a failing near triple must all be distinct. Repeating the middle label would either place its neighbor one unit away or force an allowed endpoint pattern. Repeating the outer label would force adjacency or a constant triple.

For defect q = u+w−2v, add the following bits to choose left or right endpoints.

| q | b,c,d |
| --- | --- |
| −2 | 1,0,1 |
| −1 | 1,0,0 |
| 0 | 0,0,0 |
| 1 | 1,1,0 |
| 2 | 0,1,0 |

Then q+b+d−2c = 0. The gap of at least two between outer labels prevents collapse. Three distinct parents allow the three rotations to be chosen independently. This part needs no randomness. Lean checked the finite implication with propext, Classical.choice and Quot.sound only.

## Why the shift scope matters

Consider base 12 with digits {0,2,6,8}. For every rotation each mixed ordered triple of labels has absolute defect at least two. Allowing a different rotation per parent, choose labels 0,2,6 at the root and then rotations 0,11,0 respectively in their subtrees. These keep the points 0,3/12,6/12 forever. The middle subtree uses its rightmost child at every step. The others use their leftmost.

If the rotation must be shared by the entire level, this mask instead avoids every nonconstant progression. At the first split of three addresses a nonzero defect must be exactly ±2, so the two endpoint offsets must be equal and opposite to the middle offset, with all offsets extreme. This requires both digits 0 and 11 at the next level. A common rotation of four same-parity digits cannot supply both. This is a hand argument and a control for the theorem's quantifier. It makes no claim about Fourier decay of the shared-shift variant.

## Lifting a large seed

`crease/balance/Seed.lean` imports Mathlib's [definition and maximal witness for the Roth number](https://github.com/leanprover-community/mathlib4/blob/v4.19.0/Mathlib/Combinatorics/Additive/AP/Three/Defs.lean#L392-L421). For each N ≥ 2, `roth_many` proves that the maximum size is at least two. For every B ≥ 2N−1, `roth_seed_of_width` obtains a mask in base B with exactly rothNumberNat N digits, for which every modular progression is constant. Both pair sums are between 0 and 2N−2, so modular equality is ordinary equality. The increasing enumeration of the maximizing set preserves labels without duplicates. `roth_seed` specializes to B = 2N. The proof is existential and does not compute the maximizing set.

The universal no-wrap threshold is tight. At B = 2N−2, a seed containing 0 and N−1 admits the modular triple (0,N−1,0). For N = 5 the unique maximizing seed {0,1,3,4} has this failure. This controls the embedding of the given seed. It does not rule out other embeddings or a different cyclic set of equal size.

## Independent checks

Run this Python 3 snippet. The repair test covers 8,940 triples. Across 12 rotations of the negative control, 64 distinct and 80 repeated mixed triples attain absolute defect two. Of 32,751 nonempty subsets for lengths 2 through 14, 4,717 avoid ordinary nonconstant progressions. All of those embed at 2N−1. At 2N−2 exactly 642 fail, including 64 maximizing sets.

```python
from itertools import product
from collections import Counter

bits = [(1,0,1), (1,0,0), (0,0,0), (1,1,0), (0,1,0)]
repairs = 0
for a,b,c in product(range(64), repeat=3):
    q = a+c-2*b
    if abs(q)>2 or min(abs(a-b),abs(b-c),abs(a-c))<2:
        continue
    i,j,k = bits[q+2]
    assert a+i+c+k == 2*(b+j) and a+i != c+k
    repairs += 1
assert repairs == 8940

cases = Counter()
for s in range(12):
    R = {(u+s)%12 for u in (0,2,6,8)}
    assert not {0,11} <= R
    for a,b,c in product(R, repeat=3):
        if a == b == c:
            continue
        assert abs(a+c-2*b) >= 2
        if abs(a+c-2*b) == 2:
            cases[len({a,b,c})] += 1
assert cases == {3:64, 2:80}

total = good = bad = maximal_bad = 0
for n in range(2,15):
    best = hits = 0
    for mask in range(1, 1<<n):
        D = [i for i in range(n) if mask>>i & 1]
        defect = [a+c-2*b for a,b,c in product(D,repeat=3) if a!=b or b!=c]
        total += 1
        if 0 in defect:
            continue
        good += 1
        assert all(t%(2*n-1) for t in defect)
        fail = any(t%(2*n-2)==0 for t in defect)
        assert fail == (0 in D and n-1 in D)
        bad += fail
        if len(D)>best:
            best,hits = len(D),0
        if len(D)==best:
            hits += fail
    maximal_bad += hits
assert (total,good,bad,maximal_bad) == (32751,4717,642,64)
```

## Which safe masks need a second cut?

The `FirstCut.lean` theorem `delayed_only_iff` proves that under delayed safety the first-cut test fails exactly when some directed circular gap between digits equals two. A mixed near triple on a safe mask repeats the middle digit and exhausts the error budget. Its two outer labels consequently differ by two. Conversely rotate any directed gap of two to labels 0 and 2. The mixed triple (0,0,2) passes the closed-cell proximity threshold and fails the first-cut test. Both directions use the original shift convention.

The safety premise matters. In base six {0,1} fails both tests and has no circular gap of two. The rotation convention also matters. In base five {0,3} passes the delayed test. Rotating by two places gives {2,0} even though the original labels differ by three.

The following direct enumeration checked 4,082 nonempty masks through base 11. Of 221 safe masks, 58 needed the extra cut. Fourteen of those would be missed if only ordinary unshifted gaps were used.

```python
from itertools import product
masks = safe_count = delayed = wrap_only = 0
for m in range(2,12):
    for bits in range(1, 1<<m):
        D = {i for i in range(m) if bits>>i & 1}
        masks += 1
        safe, single = True, True
        for s in range(m):
            R = {(u+s)%m for u in D}
            if {0,m-1} <= R:
                safe = False
                break
            for u,v,w in product(R, repeat=3):
                d = abs(u+w-2*v)
                if u==v==w or d>2:
                    continue
                single = False
                if d!=2 or (u!=v and v!=w):
                    safe = False
                    break
            if not safe:
                break
        if safe:
            safe_count += 1
            assert (not single) == any((y-x)%m==2 for x,y in product(D,repeat=2))
            delayed += not single
            wrap_only += (not single) and all(x+2 not in D for x in D)
assert (masks, safe_count, delayed, wrap_only) == (4082,221,58,14)
```
