---
type: Research Note
title: 'Study 024 · Integer tests, constructions and compact transfer'
generated:
  by: openai/codex
  at: '2026-12-14T22:57:40.652Z'
superbee_updated_by: openai/codex
---
# Study 024 · Integer tests, constructions and compact transfer

14 December 2026 · [Study](../study-024.md) · [Target fitting and circular closure](local.md) · [Earlier example](../023/gain.md)

## Exact integer certificates

`Budget.lean` proves `budget_iff`. For natural p ≥ q > 0 the Boolean test equals true exactly when the mask satisfies the real rating R = p/q. Signed integer intermediates keep a negative deficit negative. The executable rejects inputs with q = 0 or p < q. At an ordered cyclic pair separated by d and a triple anchored at 0 with offsets 0 < v < w, the two checks are

    (p+q)(M−d+1) ≤ (p−q)(d−1)M
    qw ≤ p(|w−2v|−2).

For digits {0,3,9} in base 18, `Benchmark.lean` certifies R = 15 by kernel computation. Cutting at 3 produces 0,6,15, forcing R ≥ 15. This is the exact threshold for this mask, corresponding to tolerance 1/30.

## Two product constructions at tolerance 1/14

`Doubling.lean` isolates the ordinary line rule. Within span d require pair spacing at least three and, for successive gaps x,y in every ordered triple, 4x+7 ≤ 3y or its reverse. Put a translated copy beside the first with space b(d) = ceil((4d+7)/3) between them. Mixed triples have an interior gap ≤ d and a crossing gap ≥ b(d). The resulting line spans 2d+b(d). Starting at d = 0 yields 2ⁿ digits at depth n. Closing with a final gap b(d) gives the following conservative examples. The [improved closure](local.md) can shrink the last gap.

| Depth | Digits | Span d | Base d+b(d) | log(digits)/log(base) |
| --- | --- | --- | --- | --- |
| 5 | 32 | 523 | 1223 | 0.487510 |
| 6 | 64 | 1746 | 4077 | 0.500280 |
| 8 | 256 | 19413 | 45300 | 0.517223 |

Already 64² > 4077. Cutting the space between the two copies by one fails at every depth from 2 through 8 tested.

`Powers.lean` gives a second construction. If two line alphabets of widths M and L satisfy the same rule, the mixed radix digits aL+b satisfy it at width ML. When all three outer labels differ, the outer slack 7L covers at most 7(L−1) of displacement and leaves seven. If two outer labels coincide, the crossing gap is at least 2L+1 and the internal gap at most L−1. If all coincide the inner rule applies. Hence one can take arbitrarily many products and add a single final cyclic gap. A direct cycle of the linear base-four seed {0,3} or any of its powers would have adjacent endpoints. The final gap is essential in this example.

## Passing between compact and arbitrary sets

`Split.lean` takes extremes a,b of a compact set and cuts at their midpoint. The largest point p on the left and smallest q on the right exist. Applying the gap ratio to (a,p,b) and (a,q,b) bounds the widths of both pieces by 3/7 of the diameter. This gives the four witnesses for the [geometric partition](local.md). The theorem includes empty and singleton sets.

`Anywhere.lean` proves that each protected open target remains free upon taking the closure of the set. The exterior includes its boundary. Intersect the closure with [−n,n] and use countable stability of Hausdorff dimension. This passes a compact upper bound to arbitrary subsets of the real line without measurability assumptions.

`Gluing.lean` goes the other way for a sequence of admissible sets in [0,1]. Send each x in set n to (4+x)4⁻ⁿ/5 and close the union. Within a copy the ordered gap ratio is unchanged. At the largest occupied scale h, the top copy lies in [4h/5,h] and all later copies in [0,h/4]. Any mixed triple has a crossing gap at least 11h/20 and an internal gap at most h/4. This implies the required 4/3 ratio. The inverse on each copy is Lipschitz, so the compact set has dimension at least that of every component. With a sequence approaching a common upper bound this yields one maximizing compact set. The construction makes no claim about Fourier decay. Placing the scales too close fails even for finite sets. Using factor 3/4 instead of 1/4 with initial components {0,1} and {0} creates the exact progression 3/5,4/5,1.

All seven modules compiled under Lean 4.19 with only standard axioms. The executable comparison below uses runtime evaluation as a check. The theorem proofs are independent of that evaluation.

## Replaying the independent arithmetic checks

After building Benchmark, save the Lean snippet as Run.lean and the first Python snippet as check.py. Run `lean -j1 Run.lean > rows.json` then `python3 check.py` with the project Lean paths. The oracle explicitly rotates each nonempty mask of bases 2 through 11 and checks the eight corners of every triple of distinct cells. For repeated labels it uses the maximal within-cell span computed from the shortest circular separation. All 48,984 calls agreed, including the invalid inputs. Both implementations accepted 1,414 calls.

```lean
import Lean.Data.Json
import Benchmark
open Crease.Balance
def check (m code p q : ℕ) : Bool := by
  classical
  let s := Finset.univ.filter (fun i : Fin m => code.testBit i.val)
  if h : 2 ≤ m ∧ 0 < s.card then
    exact budget ⟨m, s.card, h.1, h.2, (s.orderEmbOfFin rfl).toEmbedding⟩ p q
  else exact false

def proposals : List (ℕ × ℕ) :=
  [(1,1),(2,1),(13,5),(3,1),(5,1),(7,1),(14,2),(15,1),(31,1),(0,0),(1,0),(1,2)]
def rows := ((List.range 12).drop 2).map fun m =>
  (m, proposals.map fun pq => (pq, ((List.range (2 ^ m)).drop 1).filter fun n => check m n pq.1 pq.2))
#eval IO.println (Lean.toJson rows).compress
```

```python
from fractions import Fraction as F
from itertools import combinations, product
import json

def score(M,A):
    if len(A)==1:return F(1)
    d=min((a-b)%M for a in A for b in A if a!=b)
    if d<2:return None
    span=F(M-d+1,M)
    R=(d-1+span)/(d-1-span)
    for shift in range(M):
        row=sorted((i+shift)%M for i in A)
        for u,v,w in combinations(row,3):
            if abs(u+w-2*v)<=2:return None
            for a,b,c in product(range(2),repeat=3):
                x,y,z=u+a,v+b,w+c
                R=max(R,F(z-x,abs(x+z-2*y)))
    return R

tested=passed=0
for M,results in json.load(open('rows.json')):
    values=[score(M,[a for a in range(M) if n>>a&1]) for n in range(1,1<<M)]
    for (p,q),actual in results:
        expected=[i for i,x in enumerate(values,1) if 0<q<=p and x is not None and x<=F(p,q)]
        assert actual==expected,(M,p,q,actual[:10],expected[:10])
        tested+=len(values)
        passed+=len(actual)
print(tested,passed)
assert score(18,[0,3,9])==15
```

This separate Python check runs through depth eight in both constructions. It enumerates every anchored cyclic triple on closing the line and tests shorter bridges in the doubling family.

```python
from itertools import combinations
from math import log

def line(A):
    assert all(y-x>=3 for x,y in combinations(A,2))
    return all((z-x)<=7*(abs(x+z-2*y)-2)
               for x,y,z in combinations(A,3))

def ring(A,M):
    # Place each starting digit at zero. For the other two points use the
    # integer defect inequality, including all cyclic directions.
    for a in A:
        gap=sorted((b-a)%M for b in A if b!=a)
        assert min(gap)>=3
        assert all(w<=7*(abs(w-2*v)-2) for v,w in combinations(gap,2))

d=0
A=[0]
for n in range(1,9):
    b=(4*d+9)//3
    if n>1:
        short=A+[i+d+b-1 for i in A]
        assert not line(short)
    A=A+[i+d+b for i in A]
    d=2*d+b
    assert line(A)
    M=d+(4*d+9)//3
    ring(A,M)
    print(n,len(A),d,M,log(len(A),M))
    if n==6: assert M==4077 and 64**2>M
# Multiplying seed {0,3} of width four in its linear coordinates.
A=[0]
for n in range(1,9):
    A=[4*a+b for a in A for b in (0,3)]
    assert line(A)
    M=max(A)+(4*max(A)+9)//3
    ring(A,M)
    if n>=2: assert (A[0]-A[-1])%(4**n)==1
```
