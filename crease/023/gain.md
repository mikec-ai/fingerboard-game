---
type: Research Note
title: Study 023 · Base 57 and the modular seed construction
generated:
  by: openai/codex
  at: '2026-12-14T22:34:09.289Z'
superbee_updated_by: openai/codex
---
# Study 023 · A finite gain and a reusable construction

14 December 2026 · [Study](../study-023.md) · [Search](exploration.md) · [Independent graph](architecture.md) · [Earlier dimension proof](../study-022.md)

## A fixed base

At base 57 keep the digits **0, 2, 7, 9, 26, 28, 38, 40**. Their closed cells already contain 0, 1/57, 2/57. But no assignment of allowed cyclic shifts to individual parents can preserve a nonconstant three-term progression in the limit.

In `crease/balance/Gain.lean`, `gain_safe` uses the [anchored test](adjacent.md) and a Lean kernel computation on 8³ = 512 triples. A second scratch proof checked all 57 × 8³ = 29,184 ordered shifted triples directly. The anchored computation avoids 57 copies of a rotation check. Both proofs passed. `gain_dimension` uses 57 < 8². `gain_salem` gives one compact subset of [0,1] with exact Hausdorff dimension log(8)/log(57) ≈ 0.514325 and a probability law supported exactly there, with Fourier decay of every exponent below half this value. It also gives exact three-term progression avoidance. This dimension exceeds that of the base-four example. The base-four quantitative spacing constant does not transfer here. The separate search for the maximum at fixed base 57 is computational evidence. No maximality or priority claim follows from this example.

## A modular seed

For a nonempty set A modulo L ≥ 2, suppose a+c ≡ 2b mod L implies a=b=c for a,b,c in A. Define

    M = 7L
    D = {7a, 7a+2 | a in A}.

`crease/balance/Cluster.lean` proves `clustered_pair` and `cluster_safe`. Every output has a pair two apart so the unshifted first cut admits a mixed progression. The delayed test accepts all these outputs.

Write each shifted label x as 7a+2i+s−7Lp, where i is zero or one and p is the number of wraps. In a near triple the signed residual has magnitude ≤ 2. After the common shift cancels, the bit contribution 2(i+k−2j) has magnitude at most 4. The remaining multiple of 7 therefore has magnitude at most 6, forcing it to vanish. Reduce modulo L. The seed condition puts all three digits in the same two-point cluster. At least two bits agree. The shifted alphabet has no adjacent digits even across the seam, so any mixed near triple repeats the middle label and uses the full closed-cell tolerance. The [delayed argument](../022/nesting.md) rules out these endpoint witnesses. The two labels per seed give dimension log(2|A|)/log(7L) via the earlier fixed-mask theorem.

**Why seven?** For the same two offsets, shrinking the integer factor to six fails already on A={0,1} modulo 3. The labels {0,2,6,8} in base 18 can preserve (0,3,6)/18. Retain the left endpoint in cells 0 and 6 and the right endpoint in cell 2. This uses shift 0 or 17 throughout the respective subtree. The same seed defeats factors 3, 4, 5. This obstruction concerns the stated uniform construction. It does not optimize over other offsets or other constructions.

## Independent controls

The oracle enumerating address states accepted the base-57 mask and clusters built from the binary ternary seeds in bases 9 and 27. The script below runs directly in Python 3, using the closed interval midpoint condition. Across all 860 nonempty modular-free seeds at bases 2 through 12 it checks 13,354,376 ordered shifted triples. All 660,484 mixed hits require both endpoints of one shared cell and thus fail on refinement. Another 880 mixed hits had the same property in base 57. For the four smaller factors the final loop checks the explicit extreme paths by rational arithmetic through depth 64. The infinite extension follows by repeatedly selecting the same extreme.

```python
from itertools import product
from math import log
from fractions import Fraction as F

def check(m,mask):
    mixed=0; rejected=0
    for shift in range(m):
        cells=[(i+shift)%m for i in mask]
        assert (m-1 not in cells or 0 not in cells)
        for a,b,c in product(cells,repeat=3):
            if a==b==c or max(a+c,2*b)>min(a+c+2,2*b+2): continue
            mixed+=1
            if b in (a,c) and abs(a+c-2*b)==2:
                # A nonconstant near triple requires both extremes in a shared parent.
                assert a!=c
                rejected+=1
    return mixed,rejected

def modular(L,A):
    return all(i==j==k or (i+k-2*j)%L for i,j,k in product(A,repeat=3))

m=57;d=[0,2,7,9,26,28,38,40]
assert len(set(d))==8 and d[0]==0 and d[1]==2 and len(d)**2>m
print(m,check(m,d),log(8)/log(m))
count=total=near=0
for L in range(2,13):
    for b in range(1,1<<L):
        A=[x for x in range(L) if b>>x&1]
        if not modular(L,A): continue
        count+=1
        digits=[7*a+j for a in A for j in (0,2)]
        h,k=check(7*L,digits)
        assert h>0 and h==k
        near+=h
        total+=len(digits)**3*7*L
print('seeds total near',count,total,near)
assert modular(3,[0,1])
for factor in range(3,7):
    N=3*factor
    digits=[0,2,factor,factor+2]
    targets=[0,2,factor]
    e=4-factor
    left,mid,right=next((a,b,c) for a,b,c in product([0,1],repeat=3) if a+c-2*b==e)
    # Keep the left/right endpoint in each cell by a fixed shift of 0 or N−1.
    for depth in range(1,65):
        P=N**depth
        inds=[target*N**(depth-1)+bit*(N**(depth-1)-1)
              for target,bit in zip(targets,[left,mid,right])]
        points=[F(x+b,P) for x,b in zip(inds,[left,mid,right])]
        assert points[0]+points[2]==2*points[1] and points[0] != points[2]
    print(factor,points)
```

The SHA-256 digests at handoff are `3edbe3fa08fc94446a1b3b3fc88d35139f52a3f78bc84e51140617a486c785f7` for Gain.lean and `88db36fd4ef0cca2993fc854a752f0efb12c06c506956f4be38f721f9cca3559` for Cluster.lean. Both imported under Lean 4.19.0 with no axioms beyond propext, Classical.choice and Quot.sound.

## Turning the residual bound into a tolerance

`Tolerance.lean` proves `guaranteed_gap` for a fixed delayed-safe mask in base M. For every tower and all real b and r with r > 0, some i in {0,1,2} satisfies

    |u − (b + i r)| ≥ r/(4M−2)  for all u in the limit set.

To see why, call the three errors A, B, C and put D = 2M−1. By the fixed-mask residual bound,

    2r ≤ D |A+C−2B| + A−C.

For either sign, the sum of absolute coefficients is (D+1)+2D+(D−1) = 4D. Thus all three errors cannot have magnitude strictly less than r/(2D). The target receiving the largest unavoidable miss may depend on b and r. The same point can be used at multiple targets. A fresh Lean reimport instantiated the result at base 57 to get r/226. The base-four result r/14 is consistent with the same formula.

`sharp_gap` is a separate geometric implication. If 1/M², 1/M and 2/M belong to a given tower, take b = 3/(4M²) and r = (2M−1)/(2M²). The signed errors are +1/(4M²), −1/(4M²), +1/(4M²). All magnitudes equal r/(4M−2). A rational control reproduced both this identity and equality in the residual bound at all 4,094 integer bases from 3 through 4,096. The implication by itself makes no assertion about which towers contain the three points. In particular the choice producing the Fourier law need not realize this equality.
