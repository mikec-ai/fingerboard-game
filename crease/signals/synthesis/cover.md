# Universal covers and the Hamming exponent

[Cover.lean](Cover.lean), [Volume.lean](Volume.lean) and [Floors.lean](Floors.lean) use Lean 4.19.0 and [Lossy.lean](../stack/readout/Lossy.lean). The bottleneck was finding one codebook for **all** targets at each block size. The decoder may inspect a representative indexed by the written bits. The cost of printing its full expansion on the strip is a separate problem.

## General lemma

View the representatives as sets of targets they can approximate. [Lovász (1975)](https://www.sciencedirect.com/science/article/pii/0012365X75900588) gives the classical logarithmic comparison between integral and fractional covers. We prove the following sufficient integer version directly, without importing a covering theorem.

* Choose from a nonempty list of N candidates. Every target accepts at least v candidates, via any Boolean relation. A uniform fractional weight of 1/v would cover each target.
* Double-count successful pairs on the **remaining** targets. An average-or-better candidate hits at least v/N of them. Every past choice removed at least v/N times the final number left. Hence after t choices from T targets, the remaining count U satisfies (N + tv)U ≤ NT. This is `Crease.Cover.prune`.
* When tv ≥ N this halves the count. For T < 2^d, `regular_cover` returns d·t entries, allowing duplicates. Sizes on the candidate side may differ. Even a rational fractional certificate can be represented by repeating candidates according to their integer weights after clearing denominators.

For k-bit targets and Hamming radius r, `incidence` counts exactly V(k,r) = Σ_{j≤r} binom(k,j) accepting candidates. Taking d = k+1 and t = ⌊2^k/V⌋+1, `exists_cover` gives

    2^k ≤ M V(k,r) ≤ 2(k+1) 2^k.

The right inequality and full coverage are the theorem. The left follows by counting the union of M balls (see `Lossy.cover_size`). This costs at most log₂(2(k+1)) extra bits over the volume estimate before rounding. The theorem gives existence even for k = 0 or r > k. It gives no efficient large-block search guarantee.

## Integer entropy comparison

Fix D = a/b with 0 < 2a ≤ b. The j-th weight is a^j (b−a)^(n−j). Summing weights over all words gives b^n. The weights decrease weakly, so for any r ≤ n the volume times its final weight is at most b^n. At aligned n = kb and r = ka, consecutive binomial masses peak at r. Its mass is at least b^n/(n+1). Thus `volume_bounds` gives

    b^n ≤ (n+1) V(n,r) a^r (b−a)^(n−r)
    V(n,r) a^r (b−a)^(n−r) ≤ b^n.

For arbitrary n put q = ⌊n/b⌋, r = ⌊na/b⌋, A = a^a (b−a)^(b−a), B = b^b. Monotonicity in both arguments and the two neighboring multiples give `volume_floor`

    B^q ≤ (n+1) V(n,r) A^q
    V(n,r) A^(q+1) ≤ B^(q+1).

The sharper weighted upper bound still holds at this r (`floor_upper`). These are integer statements. Taking ordinary logarithms gives the volume exponent log₂(B/A)/b = H₂(D) and the codebook address rate 1−H₂(D). The proof does not use real logarithms.

## Checks that distinguish the hypotheses

* Two targets, two choices. If one target accepts both and the other neither, average incidence one permits an impossible instance. A per-target floor matters.
* At n = 2, D = 2/5, the floor radius is 0 and its mass is 9. Radius 1 has mass 12. Rounding can invalidate the mode argument.
* At k = 5 and r = 1 the volume estimate allows six balls. Exhaustion after translating one center to zero by XOR shows that six cover at most 30 of 32 words. Seven suffice. A greedy search with low-index tie breaks takes eight. Thus both the rounded volume count and greedy optimality fail. In contrast, the same greedy rule finds 16 radius-one centers for k = 7, attaining the counting bound.

### Reproduction

With the existing Lean objects through `Lossy` on LEAN_PATH, run from this directory in a POSIX shell. The theorem reports use only `propext`, `Quot.sound` and, in some cases, `Classical.choice`.

```sh
set -e
build=$(mktemp -d)
export LEAN_PATH="$build:$LEAN_PATH"
for file in Cover Volume Floors
do
  lean +leanprover/lean4:v4.19.0 -o "$build/$file.olean" "$file.lean"
done
```

Independent Python 3.10+ bit masks and integer binomial coefficients check 91 radius/length pairs, 169,911 normalized six-center sets, and 132,096 weighted examples. The finite checks exercise the formulas independently of the Lean recursion.

```python
from itertools import combinations
from math import comb
def trial(k,r):
    n=2**k
    allsites=(1<<n)-1
    masks=[sum(1<<x for x in range(n) if (x^y).bit_count()<=r) for y in range(n)]
    vol=sum(comb(k,j) for j in range(r+1))
    assert all(m.bit_count()==vol for m in masks)
    t=n//vol+1
    left=allsites
    greedy=[]
    while left:
        m=max(masks,key=lambda v:(v&left).bit_count())
        before=left.bit_count()
        left &= ~m
        greedy.append(masks.index(m))
        assert (before-left.bit_count())*n>=before*vol
        assert (n+len(greedy)*vol)*left.bit_count()<=n*n
    assert len(greedy)<=(k+1)*t
    return greedy,vol,masks
for k in range(13):
    for r in range(k+1):
        book,v,masks=trial(k,r)
        if r==1: print(k,r,v,len(book),book[:9])
print("Success 91")
book,v,masks=trial(5,1)
def union(ids):
    total=0
    for j in ids: total |= masks[j]
    return total.bit_count()
assert v==6
b=max(union((0,)+ids) for ids in combinations(range(1,32),5))
print("Best for six",b,comb(31,5))
print("Seven cover",next((0,)+ids for ids in combinations(range(1,32),6) if union((0,)+ids)==32))
count=0
for b in range(2,65):
    for a in range(1,b//2+1):
        for n in range(129):
            j=n*a//b
            v=sum(comb(n,i) for i in range(j+1))
            z=v*a**j*(b-a)**(n-j)
            assert z<=b**n and (n%b or b**n<=(n+1)*z)
            count+=1
print("Weighted bounds checked",count)
```
