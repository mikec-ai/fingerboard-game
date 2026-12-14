---
type: Research Note
title: 'Study 020 · Entropy rate, model and pricing review'
generated:
  by: openai/codex
  at: '2026-12-14T19:50:45.091Z'
superbee_updated_by: openai/codex
---
# Entropy rate · Statement and proof review

14 December 2026 · [Study 020](../study-020.md) · [Previous theorem](../study-019.md) · [Candidate proof](../signals/next/source-rate.md) · [Earlier hand review](../claude/entropy-referee.md)

**Scope.** I reviewed the assembled statement, probability argument and scalar sweep independently of their authors. I also implemented the finite dyadic cost and class estimates, so my own modules need a separate reader. This is an internal review.

## Verdict on the source law

The [hand claim](../signals/next/source-rate.md) holds in the stated carried-tip integer model. The main theorem `Crease.Entropy.source_law` and the independent restatement `Crease.Entropy.Referee.expanded` use the same probability law, ordinary full-sequence limits and the same global minimum. The restatement reuses the limit proof. It independently specifies the motion, signs, entropy and objective.

* **Source.** The input is an arbitrary probability measure on ℕ → Bool with the product measurable space. Mathlib’s `Ergodic` includes measure preservation. The shift drops one symbol. There are no hypotheses about powers of the shift, mixing, independence, finite memory, computability or a positive entropy rate.
* **Entropy.** Sum −p log₂ p over every w in Fin k → Bool. Here p is the mass of sequences agreeing with w on coordinates 0 through k−1. The summand at p = 0 is zero. Divide by k. This converges to one constant h. The same h is the almost-sure limit of paid turns times log₂(n)/n. The output has a single full-measure set for the entire sequence of n. No subsequence or expectation substitution enters.
* **Minimum.** In `mathlib/Referee20.lean` the simulator moves every site at coordinate y to a + |y−a| or a − |y−a| at hinge a. A site gets new ink precisely when its two neighbors strictly straddle a. Reading the left neighbor gives the sense, reversed if the strip runs backward. Each phase starts flat and carries earlier signs. Every crossing of every step must be inside 1…n. Each requested sign must be present. `equivalent` proves agreement for all programs with the original legal-program and output test.
* **Attainment.** For almost every stream and every n, the expanded statement supplies an actual program, charged the sum of all phase lengths. Its cost is no larger than that of any legal competitor writing the same signs. Every turn of the selected program has a crossing. Competitors may also include idle turns. The existence proof uses choice. It gives no running-time or measurable-planner guarantee.

### How the proof differs from the hand argument

The target source theorem survives without requiring each hand lemma. In particular, this proof does not certify the candidate fixed-k bound by aligned empirical entropy plus vanishing error. Its fixed-code upper estimate costs at most (Hₖ+6)/k after the slack tends to zero, in bits. It suffices because k can then grow. The one-step maximal inequality supplies the time average for each fixed code. A product of two marginals is used only to prove block entropy subadditivity, which gives the actual block limit. The entropy infimum is over positive widths.

The [lower proof](converse.md) uses a finite dictionary estimate. A shortfall **by a fixed positive margin** infinitely often on a positive-measure set would propagate to almost all streams by taking shifted preimages and restoring a path-dependent finite prefix. A growing cost t still fits once (t+m) log(8(n+m)) + log 2 is allowed the slightly larger slope b. This is why `Speed20` must work uniformly over t for each fixed repair length m. The very same dictionaries satisfy the exponential size bound. In the entropy estimate every possible missed start counts, including those covered by a longer chosen match. For each fixed maximum token length the endpoint loss vanishes as the observed prefix grows. Then its miss probability tends to zero as the maximum token length grows. The proof closes on a countable set of error tolerances. It needs no Shannon–McMillan–Breiman assumption.

Two wording checks matter for the guide. A sequence converging from below falls below its limit infinitely often, so a strict gap in the liminf is required in the converse. The first old-tip contact in the three-turn example is at hinge 1 after turns at 3 and 2, the second roll turn once the peak at 3 already exists. `Referee.contact` checks the positions, the two strict crossings, the retained old sign and opposite fresh signs.

This result supplies no strict no-tip upper law, physical folding guarantee, practical crossover or priority claim. The theorem named `strict_lower` transfers the lower bound to no-contact programs. The alternating source is a genuine two-cycle law. The fair example takes the fair cylinder masses and ergodicity as hypotheses.

### Verification record

Under Lean 4.19.0 with the project Mathlib environment, I compiled `Referee20.lean` against the actual `Statement20.olean` and rechecked a fresh import. The SHA-256 prefixes of the two source files are `d8b89fea9c452260` and `0ebe44809c442c57`, respectively. The explicit axiom reports for `source_law`, `strict_lower`, `Referee.equivalent` and `Referee.expanded` list only propext, Classical.choice and Quot.sound. The local guide example `Referee.contact` reports no axioms. The finite controls in `crease/entropy/check.py` passed. This was my own elaboration and signature check. The lead handles the separate integrated clean replay and release.

Run from the integrated branch with the pinned Mathlib build available.

```sh
python3 -B crease/entropy/verify.py --mathlib /tmp/mathlib4-020 \
  --require Crease.Entropy.source_law --require Crease.Entropy.strict_lower \
  --require Crease.Entropy.Referee.equivalent --require Crease.Entropy.Referee.expanded
```

## Verdict on the deterministic theorem

The [individual bound at 5193f24](https://github.com/mikec-ai/fingerboard-game/blob/5193f24fe5d1ff9ed2c7003e66109be7fd20020f/crease/entropy/Upper20.lean) passed my statement and sweep checks. In `crease/entropy/Primitive20.lean`, `Crease.Entropy.Independent.primitive` concludes that an actual minimizing program p exists, starts blank and writes site i+1 as `some (x i)` for every 0 ≤ i < n. For L = floor(log₂ n), its total number of turns satisfies

    e · L · k · paid(p) ≤ (e+5) · (Σ_{i=0}^{n−1} ℓ(x_i … x_{i+k−1}) + 4n).

Fix any positive integer k and integer e ≥ 2. Supply a duplicate-free list of all k-bit blocks, lengths bounded by W and the Kraft inequality. The theorem supplies one threshold for all streams. Only the price can look ahead k−1 bits beyond the prefix. The statement assumes no writer, address selection or scale schedule.

* `permitted_eq` proves equivalence in both directions between the carried conditions and a direct predicate on each step of each phase. The hinge must have at least one straight crossing and every crossing must lie inside 1…n. The operational reading still uses the project's `Reset.phase` and `Reset.play`. The bound reuses the existing proof. This is an independent statement check, with no claim of a second derivation or physical layer validation.
* `blank_fails` rules out an unwritten false bit. `exterior_fails` rejects a first hinge at zero even if later phases could overwrite the output. `nonvacuous` constructs all 2^k labels and gives the all-false block length one and the remainder length k+1. The Kraft mass is 1/2 + (2^k−1)/2^(k+1). At e = 5 on the all-false stream this gives L · k · paid(p) ≤ 10n unconditionally for each fixed k ≥ 1 and all sufficiently large n. At k = 20 the normalized price L · paid(p)/n is at most 1/2 eventually. The threshold depends on k. No practical crossover follows.
* I built the 78 modules reaching `Upper20` in an empty directory with Lean 4.19.0, reading earlier sources from 0db6b73 and AllPacket from 345f0e3. I then built `Primitive20` in that directory. Axiom reports for `sliding`, `permitted_eq`, `primitive` and `nonvacuous` used only propext, Classical.choice and Quot.sound. SHA-256 prefixes were `5e48bc216333f4be` for Upper20 and `e2bd1a45d5f3222c` for Primitive20. Recheck both statements on the integrated branch with the [architecture audit](architecture.md) command below. This earlier checkpoint covers the deterministic theorem only.

```sh
python3 -B crease/entropy/verify.py --require Crease.Entropy.Independent.primitive --require Crease.Entropy.Independent.nonvacuous
```

### Sweep through scalar positions

Set P = 6kL², T = P/2, N = floor(n/P)−1 and g = margin. At offset o a block starts at zero-based index a+Pi, with a = o+kc+Tu and u = 0 or 1. Taking all k offsets, every column (including the six skipped columns), both halves and all N rows gives every index 0…PN−1 exactly once. This licenses the cheapest alignment against the n sliding windows.

For retained columns c descending from 3L²−1 to 6, the jth site has one-based material address z = a+Pi+j, with 1 ≤ j ≤ k and g ≤ i < N−g. The possible spill residues from a−5k through a modulo T miss the current and all higher columns. The single-site correction then handles the front, the back and six k-blocks in each half-row. Repetitions count toward the length r with rL² ≤ 30n. Since 6L²kN ≤ n, the three units per block cost at most 3n after multiplying by k. The remaining setup and correction fit n more via L ≥ k(2·number of labels + 30). This explains the 4n in the statement.

An independent inversion and spill check below found 1,046,760 distinct retained sites summed across 180 alignments in 60 geometries. Starting at c = 5 would fail a−5k ≥ 1 on 60 alignments. Omitting the final repairs misses site n on all 180. These synthetic L and g test the address arithmetic only. They do not exercise the large-n selector.

```python
from itertools import product
cases=checked=offsets=marginfail=missing=0
for L,k,g,end in product((2,3,4), range(1,6), (1,3), (0,1)):
    P=6*k*L**2
    T=P//2
    N=(g+1)*L**2
    n=P*(N+1)+(P-1)*end
    assert N==n//P-1
    starts=[]
    for o in range(k):
        guard=list(range(1,o+P*g+1))+list(range(P*(N-g)+1,n+1))
        guard += [o+q*T+j for q in range(2*N) for j in range(1,6*k+1)]
        assert len(guard)*L**2<=30*n and min(guard)>=1 and max(guard)<=n
        ready=set()
        for c in reversed(range(3*L**2)):
            spill=set()
            for u in (0,1):
                a=o+k*c+T*u
                starts.extend(a+P*i for i in range(N))
                if c<6:
                    if c==5 and a-5*k<1: marginfail+=1
                    continue
                assert a-5*k>=1 and a+P*(N-1)+k<=n
                for i in range(g,N-g):
                    for j in range(1,k+1):
                        z=a+P*i+j
                        assert z not in ready and 1<=z<=n
                        # Recover address from the material site, including parity.
                        q,d=divmod(z-1-o,T)
                        assert (q//2,q%2,d//k,d%k)==(i,u,c,j-1)
                        ready.add(z)
                spill.update((a-t)%T for t in range(5*k+1))
            assert not any(z%T in spill for z in ready)
        assert ready|set(guard)==set(range(1,n+1))
        missing+=int(n not in ready)
        checked+=len(ready)
        offsets+=1
    assert sorted(starts)==list(range(P*N))
    cases+=1
print(cases,offsets,checked,marginfail,missing)
```

## Original translation criteria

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

### Original integration checks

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
