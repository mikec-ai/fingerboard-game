---
type: Research Note
title: 'Study 024 · Relative error, cyclic closure and four-interval covers'
generated:
  by: openai/codex
  at: '2026-12-14T22:55:48.940Z'
superbee_updated_by: openai/codex
---
# Study 024 · From three targets to a first cover

[Study](../study-024.md) · [Earlier fixed-mask theorem](../study-023.md) · [Shift scope](../023/local.md)

## Relative error and midpoint residual

Theorem `fit_iff` in `Fit.lean` works for all R ≥ 1, corresponding to tolerances 1/(2R) ≤ 1/2. At every step each parent uses its own cyclic shift of the same mask. Uniform avoidance of three open target windows is equivalent to

    z − x ≤ R |x + z − 2y|

for every surviving ordered triple x < y < z in every allowed history. In one direction fit the targets to the three points by taking r = (z−x)/2 and translating the origin to b = x−e for e = (x+z−2y)/4. The signed errors are e, −e, e. Conversely, three strict hits must be ordered since the open windows are disjoint. Writing their errors as A,B,C gives

    2r ≤ R |A+C−2B| + A − C.

For either sign inside the absolute value, the coefficient magnitudes sum to 4R. Even at R = 1 when one coefficient vanishes, strict hits force a contradiction. The coarser `fit_bound` permits unordered or repeated middle witnesses. With at least two digits there are three distinct surviving points in one history, obtained by keeping three left endpoints from depth two. Hence `uniform_lt_half` gives strict tolerance below 1/2 for every such mask. A singleton can reach tolerance one, while any two distinct points alone reach exactly one half.

## Passing between lines and cycles

For R = 7 the ordered gap condition becomes “one gap is at least 4/3 of the other.” The integer-label test is stronger: any two successive gaps x,y in a chosen triple must satisfy 4x + 7 ≤ 3y or 4y + 7 ≤ 3x. The additive seven pays for the two units of possible offset in the closed cells.

- `Linearize.lean` proves that for a rated cycle of base M > 4 the ordinary labels form an admissible line of span at most M−1, with all spacings at least three. Gaps of one are impossible, and a gap of two forces M ≤ 4 by the pair inequality. For M ≤ 4, every pair of distinct labels must be opposite in base four, so K² ≤ M. The mask {0,2} at M = 4 attains equality and explains why discarding small bases would be wrong.
- `Circular.lean` proves that an admissible line of span d closes to a rated cycle with an added width of max(3, ceil((4d+7)/3) − 4) or larger. When a triple crosses the cut, the unused ordinary gap takes at least three cells. The ordinary gap competing against the wrap is therefore at most d−3. That saves four cells at the final closure. The saving need not apply to the gap used to combine two separate lines.
- The set {0,3,10} passes in base 22 and fails at 21. At 21 the cyclic ordering 3,10,0 has successive gaps 7 and 11. The inequality 4·7+7 ≤ 3·11 fails. This checks a boundary of the sufficient closure rule.

## The cover dichotomy for real sets

`Geometry.lean` takes an arbitrary set whose ordered triples satisfy the 4/3 condition. Assume a ≤ p ≤ q ≤ b are all retained, cover the set by [a,p] and [q,b], and write D = b−a, P = p−a, Q = q−p, T = b−q with P,T ≤ 3D/7. These four witnesses are the interface to the compactness proof.

- If P+T ≤ 3D/5 the two intervals already satisfy the required total. Example: {0,3,7,10}.
- Otherwise both P and T must be at least 4Q/3. Comparing (P,Q) and (Q,T) rules out all other branches. Hence P+T ≥ 8D/11. Use the opposite inner endpoint to test each remaining point. On the left, an x cannot lie strictly between b−7T/3 and a+4(q−a)/7. Applying the condition to (x,q,b) would require x ≥ b−7T/4, while (a,x,q) would force x ≤ a+3(q−a)/7. Together they contradict T ≤ 3D/7. Reflect the same calculation for the right side.
- The four remaining widths are nonnegative and total 6D/7 − 16(P+T)/21 ≤ 10D/33. Lean relaxes this to (3/5)² D for the common recursion. The example {0,2,3,5} requires the dense branch. Adding 1 leaves the four boundary witnesses unchanged but violates the triple condition and misses the proposed cover, showing why the hypothesis must cover every point.

These are first-cover bounds. A dimension theorem additionally requires a recursion on covers and a matching lower construction. `fit_iff`, `uniform_lt_half`, `closure_improved`, `circular_seven`, `linearize`, `small_mask` and `geometry` compiled on Lean 4.19 with only standard axioms.

## Independent rational tests

The following standard Python checks use exact arithmetic. For each assignment of points to targets, optimizing the origin centers the range of the shifted values. Dividing the resulting error by the spacing makes it piecewise linear in reciprocal spacing. The minimum occurs at a tie of shifted values or an endpoint of that domain. This gives an independent test of 496 fits with repeated assignments allowed. All 15,880 admissible integer triples through span 200 passed the shorter closure, and 382 failed with one cell less.

```python
from itertools import product, combinations
from fractions import Fraction as Q
def best(pts):
    candidates=[Q(1)]
    for targets in product(pts, repeat=3):
        for i,j in combinations(range(3),2):
            step=Q(targets[j]-targets[i],j-i)
            if step<=0: continue
            err=[targets[k]-k*step for k in range(3)]
            candidates.append((max(err)-min(err))/(2*step))
    return min(candidates)
count=0
for z in range(2,33):
    for y in range(1,z):
        assert best([0,y,z])==Q(abs(z-2*y),2*z)
        count+=1
assert best([0])==1 and best([0,1])==Q(1,2)
print('fits',count)
def separate(x,y):
    return 4*x+7<=3*y or 4*y+7<=3*x
def direct(D,M):
    for i,j in product(D,repeat=2):
        if i==j: continue
        d=(j-i)%M
        if 8*(M-d+1)>6*(d-1)*M: return False
        for k in D:
            w=(k-i)%M
            if d<w and w>7*(abs(w-2*d)-2): return False
    return True
good=bad=0
for d in range(3,201):
    width=max(3,(4*d+9)//3-4)
    for i in range(3,d-2):
        if separate(i,d-i):
            good+=1
            assert direct([0,i,d],d+width)
            bad+=not direct([0,i,d],d+width-1)
print('closures',good,bad)
assert direct([0,3,10],22)
assert not direct([0,3,10],21)
```

A separate count through integer diameter 72 finds 17,600 sparse and 912 dense boundary cases. In the dense cases all 11,586 candidate points respecting every triple were covered. Relaxing the triple condition admits 24,884 failures of the same cover.

```python
from itertools import combinations
def safe(*pts):
    return all(max(y-x,z-y)*3>=4*min(y-x,z-y) for x,y,z in combinations(sorted(set(pts)),3))
def check(D,p,q):
    if 5*(p+D-q)<=3*D:
        return None
    W=[21*D-49*(D-q),21*p-12*q,21*(D-q)-12*(D-p),21*D-49*p]
    assert min(W)>=0 and 2*max(W)<=21*D and 33*sum(W)<=10*21*D
    return [(0,W[0]), (21*p-W[1],21*p), (21*q,21*q+W[2]), (21*D-W[3],21*D)]
small=large=points=holes=0
example=None
for D in range(1,73):
    for p in range(3*D//7+1):
        for q in range(D-3*D//7,D+1):
            if not safe(0,p,q,D): continue
            cover=check(D,p,q)
            if cover is None:
                small+=1
                continue
            large+=1
            for x in [*range(p+1),*range(q,D+1)]:
                covered=any(i<=21*x<=j for i,j in cover)
                if safe(0,p,q,D,x):
                    assert covered
                    points+=1
                elif not covered:
                    holes+=1
                    if example is None: example=(D,p,q,x,cover)
print(small,large,points,holes,example)
```

## Equality at λ³ = λ + 1 needs extra singleton intervals

This is a hand extension of the [reviewer's ratio argument](review.md). Lean's `geometry` uses λ = 4/3, where λ³ − λ − 1 = 1/27 is strictly positive. The strict proof cannot simply replace > by ≥ in its parameter condition. Both exceptional configurations below are real.

Let L > 1 be the root of L³ = L + 1 and write D = P + Q + T for total diameter, where P,T are the two side spans and Q separates them. Translate the left endpoint to 0. Each side has length at most D/(1+L). At this boundary two amendments suffice for the first-cover step.

1. If P ≥ LQ and Q ≥ LT, then D ≤ P(1+1/L+1/L²) = P(1+L) ≤ D. Equality forces P = D/(1+L), Q = P/L and T = P/L². For any x in the right piece the triple (0,P,x) gives x ≥ (1+L)P = D or x ≤ P + P/L = P + Q. Hence the right piece consists of its two endpoints. Keep the whole left interval and the two singleton points. The mirror case is identical under reflection. The spaced set {0,L²,L²+L,D} with D = L² + L + 1 realizes this mixed case.
2. If both side spans are at least LQ, a left point outside the proposed two left intervals would have to satisfy D − (1+1/L)T ≤ x ≤ (D−T)/(1+L). The lower bound is at least the upper bound by T ≤ D/(1+L) and L³ = L + 1. The only remaining possibility is equality, so add this point as a singleton. Apply the same reasoning to the right. This is needed for {0,1,L²,L+1,D} at the same D. Both side spans equal L². The proposed left intervals [0,0] and [L,L²] miss 1.

Adding a finite number of singleton intervals does not increase any positive-power diameter cost or the mesh. The exceptional cases therefore do not force a larger dimension bound in the hand argument. The original strict proof and the singleton amendment have different hypotheses and have not both been formalized.

The two counterexamples have respectively four and ten ordered increasing triples, of which three and six attain the factor L exactly. The following independent arithmetic checks all triples by reducing polynomials using L³ = L + 1. For any nonzero test here the displayed rational enclosure decides its sign.

```python
from itertools import combinations

# Exact c + a L + b L² tuples, where L³ = L + 1.
def sub(x,y):
    return tuple(a-b for a,b in zip(x,y))
def mulL(x):
    c,a,b=x
    return b,c+b,a
def sign(x):
    if x==(0,0,0): return 0
    # 1.324717 < L < 1.324718
    n = 10**6
    A,B=1324717,1324718
    assert A**3 - A*n*n < n**3 < B**3 - B*n*n
    c,a,b=x
    low = c*n*n + min(a*A,a*B)*n + min(b*A*A,b*B*B)
    high = c*n*n + max(a*A,a*B)*n + max(b*A*A,b*B*B)
    assert low>0 or high<0
    return 1 if low>0 else -1

O=(0,0,0)
E=(1,0,0)
P=(0,0,1)
U=(1,1,0)
V=(0,1,1)
D=(1,1,1)
for S in [(O,P,V,D), (O,E,P,U,D)]:
    tight=0
    for x,y,z in combinations(S,3):
        h,j=sub(y,x),sub(z,y)
        assert sign(h)==sign(j)==1
        t=max(sign(sub(h,mulL(j))), sign(sub(j,mulL(h))))
        assert t>=0
        tight+= t==0
    print(len(S),tight)
```
