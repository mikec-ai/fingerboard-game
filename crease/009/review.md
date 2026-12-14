---
type: Project Plan
title: Study 009 · Independent challenge to universal peak loads
generated:
  by: openai/codex
  at: '2026-12-14T01:47:33.392Z'
superbee_updated_by: openai/codex
---
# Does every schedule merge the same groups?

[Study](../study-009.md) · [Grooming](../grooming.md) · [Earlier review](../008/review.md) · [Counting argument](../008/exploration.md)

## Verdict and proof obligation

Yes under the ideal all-layer model. Every original mark must bend exactly once. Panels are rigid, gaps positive, no unfolding. A turn bends all still-straight marks at the hinge. Its world sense changes their signs together without affecting future geometry. For a fixed successful geometry script this gives one independent bit per turn and fixed orientation offsets per mark. The [common schedule](../study-008.md) accepts every feasible complete word.

**Remove all pins first.** A pair in one common-schedule group has constant sign XOR over every feasible word. If another successful script split the pair, toggling just one of its two turn bits would violate this XOR, a contradiction. Turn groups of every successful script therefore consist of whole common groups with compatible relative signs. Reapply the pins. Either no compatible word exists or the common geometry script can still execute one. Looking for constant XOR after pinning fails even on two free groups pinned M and M.

For any fixed nonnegative weights on the original marks, each turn load sums weights of the marks **first bent on that turn**. Merging groups cannot lower the peak. In fact the heaviest k common groups lie in at most k groups on any other script, which together carry at least that much weight. This proves all top-k inequalities with zero padding and preserves the total. A split pair alone would refute peak optimality by giving just those two marks unit weight and setting the cap to 1. Aggregate weights by common root and compare the largest sum to the cap after checking feasibility. Use zero for the empty peak. The bound is linear in arithmetic operations. Exact big-integer costs depend on bit length.

## Counterexamples to nearby claims

- Four unit panels, signs MMV. End peels bend three singletons. A center turn followed by both outer marks gives two groups. With unit weights, cap 2 permits the shorter solution and cap 1 rules it out. This leaves [shortest capped programs](../papers/physical.md) open.
- On the same geometry, weights (1,5,1) tie at peak 5. With signed weights (1,0,−1) the center-first script reaches peak 0 while end peels reach 1. Nonnegativity matters.
- Adjacent marks 1 and 2 cannot bend together because the rigid panel between them has positive width. Grouping them would still coarsen the singleton partition. A language inclusion test cannot decide reachability of an arbitrary grouped script. No physical load model follows.

## Independent disproof attempt

A scratch Python search used signed lengths for all original panels, direct crossing tests and either side on equal spans. No planner, radius index, forest or symmetry pruning. For each script it intersects complete-word masks and compares coverage to the union across all scripts. This identifies the common partitions without selecting the longest script. The search stopped on any failure.

- All 3,279 strips with zero through six marks and gaps in {1,2,3}. There were 28,319 successful geometry histories including tie choices. Of 976 feasible geometries, each had exactly one partition with universal coverage, and 732 admitted multiple distinct partition or word-mask outcomes.
- All 147,163 comparisons of cumulative top-k loads passed after deduplicating equal partition and word-mask pairs. Weights included every binary vector and the vector where mark i has weight i times the gap preceding it, counting from 1. The latter produced a strictly higher peak under some other script on 624 geometries.
- For the latter vector, direct minimization over matching scripts agreed on all 1,793,613 ternary pin inputs, 397,782 feasible. The digest covers the raw gaps then a zero byte and one optimum byte per pin input in order, 255 for impossible. SHA-256 `1f25195fa55354c365c64785e4c9b1550894347ade6e7ecead845ee4cc5fd3da`.

This bounded test checks the mathematical prediction independently of production code. Source baseline 2686b6f. Run the following standalone script using Python 3.11 or newer with assertions enabled. First mark in the low bit, V=0 and M=1. Histories include choices of hinge and shorter side. World senses are represented by masks.

```python
from itertools import accumulate, product
from hashlib import sha256
from collections import Counter
H=sha256()
tot=Counter()
for n in range(7):
    points=range(n)
    words=range(2**n)
    allWords=sum(1<<w for w in words)
    pins=[sum(1<<w for w in words if all(p<0 or (w>>i & 1)==p
           for i,p in enumerate(ask))) for ask in product((-1,0,1),repeat=n)]
    def visit(ds,mask,path):
        x=list(accumulate(ds,initial=0))
        # ds is a tuple of signed lengths of consecutive rigid panels
        bends={}
        for i in points:
            if (ds[i]>0)==(ds[i+1]>0):
                bends.setdefault(x[i+1],[]).append(i)
        if not bends:
            assert sum(map(len,path))==n
            yield mask,tuple(sorted(path))
        for h,group in bends.items():
            if any(min(a,b)<h<max(a,b) for a,b in zip(x,x[1:])): continue
            compatible=sum(1<<w for w in words if
                len({(w>>i & 1)^(ds[i]<0) for i in group})==1)
            for side in (-1,1):
                if max(side*(v-h) for v in x)>max(side*(h-v) for v in x): continue
                new=tuple(-d if side*(x[i]+x[i+1]-2*h)>0 else d
                      for i,d in enumerate(ds))
                yield from visit(new,mask&compatible,path+[tuple(group)])
    for gaps in product((1,2,3),repeat=n+1):
        tot['strips']+=1
        routes={}
        union=0
        for mask,path in visit(gaps,allWords,[]):
            assert mask.bit_count()==2**len(path)
            routes[mask,path]=None
            union|=mask
            tot['histories']+=1
        universals={path for mask,path in routes if mask==union}
        assert len(universals)==bool(routes)
        tot['feasible']+=bool(routes)
        tot['multi']+=len(routes)>1
        if routes:
            u=universals.pop()
            for mask,path in routes:
                for g in u:
                    assert any(set(g)<=set(j) for j in path),(gaps,g,path)
        # Distinct route/partition outcomes tested on binary weights
        # and a varying integer vector. Compare all cumulative top-k loads.
        if routes:
            heavy=tuple((i+1)*gaps[i] for i in points)
            for w in [*product((0,1),repeat=n), heavy]:
                def score(path):
                    return list(accumulate(sorted([sum(w[i] for i in g)
                        for g in path]+[0]*(n-len(path)),reverse=True)))
                best=score(u)
                for mask,path in routes:
                    assert all(a<=b for a,b in zip(best,score(path)))
                    tot['loadchecks']+=1
            peaks=[(m,score(p)[0] if n else 0) for m,p in routes]
            tot['strict']+=any(cost>(best[0] if n else 0) for _,cost in peaks)
        else: peaks=[]
        H.update(bytes(gaps)+b'\0')
        for p in pins:
            optimum=min((cost for m,cost in peaks if m&p),default=255)
            assert optimum==((best[0] if n else 0) if union&p else 255)
            H.update(bytes([optimum]))
            tot['pins']+=1
            tot['feasiblePins']+=optimum!=255
    print(n,tot,H.hexdigest(),flush=True)
```

## What counts as a result

Count coarsening, peak optimality, cumulative loads and the cap decision together. Lean verification, profile checks and an interface are evidence for that claim. Component-wise price repair asks a separate optimization question but uses the same partition, and choosing the cheaper root bit is a standard separable minimization. Dynamic updates merit a separate algorithmic comparison only against matched edit and reconstruction costs. A shortest-schedule improvement on fully labeled unit strips would stand independently if the proof and comparison hold. Keep the count of improvements over published baselines open until direct comparisons support it.
