---
type: Research Note
title: 'Study 020 · Entropy rate, model and pricing review'
generated:
  by: openai/codex
  at: '2026-12-14T19:08:14.626Z'
superbee_updated_by: openai/codex
---
# Entropy rate · Statement and proof review

14 December 2026 · [Study 020](../study-020.md) · [Previous theorem](../study-019.md) · [Candidate proof](../signals/next/source-rate.md) · [Earlier hand review](../claude/entropy-referee.md)

**Scope.** I am checking the statement and dependencies independently of their authors. I also implemented the finite dyadic cost and class estimates. My own modules require review by a different reader. Keep finite estimates, conditional implications and the assembled theorem separate.

## What must survive translation into Lean

* Use actual, fully marked outputs. Each paid turn has a straight crossing at an integral material point. Every point on the moving side is reflected. Earlier tips at that level acquire no new ink. Require the absence of exterior marks separately in every phase. Complete resets cost zero while retaining the last sign.
* At research-lab `0db6b73` the count in [PriceReset](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/PriceReset.lean) already allows carried tips. Reuse `Lower.Printed`, `Lower.exact_count` and [Lower.sum_bound](https://github.com/mikec-ai/fingerboard-game/blob/0db6b73/crease/credits/PriceLower.lean). Merely testing `Legal` omits productivity. Comparing the output of `read` to the word can accept unwritten false bits. Treating all programs as `Certified` excludes the third turn of the example below.
* `turns_attained` in `Carried20.lean` uses the blank strip, exact equality with the list of present signs and the actual cost of a realizing program. `turns_le_iff` also gives minimality. `count_cheap` counts distinct target words through a given budget. The earlier almost-all estimate of 2/n alone is too weak to sum over all n. For general stationary laws even the correct count of words must be connected to probability.
* One-step ergodicity suffices for the upper bound. Take a source uniform over the two alternating streams. Shift once and the streams exchange. Sample disjoint pairs with either starting parity and the pair law on one path is a point mass. With code lengths 1, 2, 3, 3 on 01, 10, 00, 11, the two limiting average lengths are 1 and 2. The one-step average is 1.5. Conditioning on a single alignment and substituting the stationary law would give the wrong result. A valid solution may choose the cheaper alignment after summing all offsets.
* The final statement needs one probability-one event on which the limit holds. Fix code and block width first, let n grow, then let the width grow. A k-dependent additive bit cost per **letter** need not disappear. A bounded additive cost per **block** does. Keep natural logs and base-two prices consistent.

## A simpler finite route

The [signals source for the pair method](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/entropy.md) uses a one-sided selection, repeated reclamation of addresses and telescoping entropy. Study 020 can reuse the Study 019 symmetric selection instead. Split positions of each word value at the lane midpoint. Because the last endpoint is guarded, each part has at most half the lane. Select each part separately, initially marking only the active positions as available. The cost can be bounded without charging prices against an evolving empirical histogram.

For a class of m requests in a lane of N let ℓ be its code length. With d = 2^ℓ, weight x = 2d in `Price.weighted` gives

    choose(N,m)^d ≤ 2^(m(ℓ+1)d + N).

Indeed (2d+1)^d ≤ 2(2d)^d. Sum over the two halves for each value and use Kraft. The total price is at most the sum of the fixed code lengths plus 3N bits. No division rounding loss accumulates. Additional setup costs, the remaining singleton turns and guard repair have to be paid by separate arguments.

* `Weight20.lean` proves this class charge and `weighted_wide` for a run with a bound on actual overhead. `WeightGate.params` chooses a fixed selector budget from the tolerance and largest code length.
* `Scale20.lean` proves `eventually_scale` with lane length floor(n/(6kL²))−1 for L = floor(log₂ n). Its gate also absorbs k extra turns per batch. This is an existence threshold, far beyond an executable test.
* `Class20.lean` proves the split, coverage, association and Kraft price of the two classes per value. These are arithmetic and label statements.
* `ClassOffer20.lean` proves `offer_lane` using the same class list to charge costs and to concatenate actual writing programs. It depends on the block-local `Slice` contract and allows spill in the earlier columns. The sweep must discharge those obligations and include the exceptional sites.

All four modules built under Lean 4.19.0 with only standard explicit axiom reports. These are intermediate results. See [architecture](architecture.md) for cold verification, [peaks](peaks.md) and [roll](roll.md) for geometry, [frequency](frequency.md) and [converse](converse.md) for the two directions of the probability argument.

### Integration checks

1. Reject a final statement still assuming `Slice`, `Maker`, an entropy convergence law or a good codebook. Check that the proof *produces* all of them or equivalent facts.
2. The arithmetic discharges a class only when it refers to the same physical program. Include k extra turns per batch, k turns per residual label, an actual sweep across both row parities, coverage of the clipped ends and the charge for every exception.
3. The separate dictionary argument for the lower bound can replace Shannon–McMillan–Breiman. Check both the conversion from a positive-probability shortfall to arbitrarily long hits almost everywhere and the exponential growth bound of that **same** dictionary. A bound on the expected minimum alone cannot show almost-sure convergence.
4. For the upper bound use a code defined on **every** k-block, including probability-zero labels. Use a genuine minimization over reachable costs. Allow arbitrary measurable stationary ergodic laws on the binary shift, including deterministic and periodic ones.
5. Report the theorem name, branch and commit, clean build, audited axioms and any remaining hypotheses. If any check fails retain that case and state the last closed implication. A conceptual change worth reusing is to charge a bounded constant per block in place of exact empirical pricing where the block length is subsequently sent to infinity.

## Independent controls

A breadth-first traversal stored each integer image on sites 0 through n+1 plus every present sign. It tried both senses and sides, with and without a free reset after each move. An axis intersecting an exterior ray is rejected, including the ray endpoints. For n = 1 through 9 the number of words on which forbidding tip contact increases the minimum was 0, 0, 0, 0, 8, 8, 8, 16 and 108. All 1,022 words were reached under both rules. These are bounded tests. No one of these sizes exercises the theorem's large-n construction.

**First difference.** On five sites, take hinges 3, 2 and 1, moving the right side with sense true. The images including exterior neighbors evolve through

    0 1 2 3 2 1 0
    0 1 2 1 2 1 0
    0 1 0 1 0 1 0

The output is 11100. On the last turn site 3 already has coincident neighbors and remains true. The minimum is three turns with contact and four under strict motion. After a complete reset a single false turn at 3 gives 11000. Another reset and true turn at 3 restore 11100. Thus a phase-local prohibition on old-tip writing coexists with last-write behavior across phases.

**Why order matters.** Take 48 sites, k=2 and separate phases of the same three descending axes with false sense, centered first at 14 then 12. The signs on sites 13–16 are 1111. Swapping the phases makes them 0011. The opening turn at 14 and the next turn then overwrite the earlier class. These are local controls with a single peak. They do not exercise asymptotic batch selection.

I also tested the class charge on all 38,024 triples with 0 ≤ m ≤ N ≤ 96 and 0 ≤ ℓ ≤ 7 using direct integer binomial coefficients. Replacing ℓ+1 by ℓ fails already at N=33, m=11, ℓ=1. Omitting N from the exponent fails at N=3, m=1, ℓ=0. Both are within the minority condition.

### Reproduction

Run this Python 3 script without optimization. The search includes every assignment, with no call to any project solver. The first argument to each local operation is a tuple of current positions, followed by the signs, hinge, side, sense and strictness flag.

```python
from math import comb,log2
from itertools import product
def turn(y,z,h,right,sign,strict):
    if (h-y[0])*(y[0]-y[1])>=0 or (h-y[-1])*(y[-1]-y[-2])>=0:return
    j=[i for i in range(1,len(y)-1) if y[i]==h]
    live=[i for i in j if y[i-1]!=y[i+1]]
    if not live or (strict and live!=j):return
    b=list(z)
    for i in live:b[i-1]=sign^(y[i-1]>y[i+1])
    return tuple(h+(-1 if right else 1)*abs(v-h) for v in y), tuple(b)
def scan(n,strict):
    flat=tuple(range(n+2));start=(flat,(-1,)*n)
    states={start};seen={start};best={}
    for paid in range(1,n+1):
        layers=set()
        for y,z in states:
            for h,r,b in product(set(y[1:-1]),(0,1),(0,1)):
                q=turn(y,z,h,r,b,strict)
                if q:
                    u,w=q
                    if -1 not in w:best.setdefault(w,paid)
                    layers|={q,(flat,w)}
        states=layers-seen;seen|=states
        if len(best)==1<<n:break
    assert len(best)==1<<n
    return best
for n in range(1,10):
    both=[scan(n,x) for x in (False,True)]
    different=[(w,v,both[1][w]) for w,v in sorted(both[0].items()) if both[1][w]>v]
    print('n',n,len(different),different[:1])
    assert all(both[1][w]>=v for w,v in both[0].items())
    if n==5:
        print('11100',[a[(1,1,1,0,0)] for a in both])
        y=tuple(range(n+2)); z=(-1,)*n
        for h in (3,2,1):
            print('strict?',bool(turn(y,z,h,1,1,True)))
            y,z=turn(y,z,h,1,1,False); print('step',y,z)
        assert z==(1,1,1,0,0)
        for h,b in ((3,0),(3,1)):
            _,z=turn(tuple(range(n+2)),z,h,1,b,False)
            assert z[2]==b
        print('reset-ok')
bad1=[];bad2=[];num=0
for n in range(0,97):
    for m in range(n+1):
        for l in range(8):
            d=1<<l
            c=comb(n,m)**d
            assert c<=1<<(m*(l+1)*d+n)
            num+=1
            if 2*m<=n and c>1<<(m*l*d+n) and not bad1:bad1=[n,m,l]
            if 2*m<=n and c>1<<(m*(l+1)*d) and not bad2:bad2=[n,m,l]
print('prices',num,bad1,bad2)
def write(order):
    marks=(-1,)*48
    for a in order:
        y=tuple(range(50))
        for h in (a,a-1,a-2):
            y,marks=turn(y,marks,h,1,0,False)
    return marks[12:16]
assert write([14,12])==(1,1,1,1)
assert write([12,14])==(0,0,1,1)
print('descending sweep',write([14,12]),'ascending',write([12,14]))
```
