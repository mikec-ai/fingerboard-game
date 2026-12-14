---
type: Project Plan
title: Study 013 · Regular versus random valley positions
generated:
  by: openai/codex
  at: '2026-12-14T04:07:08.619Z'
superbee_updated_by: openai/codex
---
# The same number of valleys can cost very different amounts

[Study 013](../study-013.md) · [Model and previous bound](../012/frontier.md) · [Exploration queue](../exploration.md)

**Prediction.** Start with n mountains and flip exactly e = floor(√n) signs to valleys. A regularly spaced choice needs Θ(log² n) turns. Randomly placed valleys need Θ(√n) turns with probability tending to one. The positions alone account for a widening gap. This is a mathematical consequence of the projected potential, a published construction and a counting argument. The large example below is computed from inequalities. It has no timing claim.

**Model.** Infinite line, only sites 1 through n allowed, all layers, complete resets, last mark wins, zero thickness. A paid turn folds at one integer hinge. Both moving sides and world senses are available. Write C(w) for the minimum number of turns producing w from blank paper. All logs have base two.

## Three scales with exactly the same counts

Take n = 2ᵐ−1 sites with 2ᵐ⁻¹ mountains and 2ᵐ⁻¹−1 valleys. Vary only their order.

| Arrangement | Paid turns | Reason |
| --- | --- | --- |
| Perfect paperfolding word starting with a mountain at the first hinge | m exactly | Recenter by x ↦ abs(x−h) successively with hinges 2ᵐ⁻¹, …, 2, 1. Each mark is bent exactly once. Only the center is unpaired. Total capacity forces m turns. |
| Alternating MVMV…M | Θ(m²) | Φ(n)=m(m+1)/2 and the published Theorem 1 upper bound |
| Uniform random ordering of exactly this inventory | Ω(n/log n) with high probability | The central binomial coefficient is at least 2ⁿ/(n+1). Divide the program count below by this many words. |

For the first row the material sites of valuation j are bent precisely when h=2ʲ. After the initial hinge each additional positive hinge extends the outermost preimages by its own value, eventually reaching 1 and n. Thus neither exterior ray is creased. In the last row the stated lower bound follows, for instance, by taking k=floor(n/(2(log n+3))). There is no matching upper bound here for this stricter all-layer, full-reset model. The three observations largely reuse published ideas, with the projected lower bound supplying the order for the middle row.

## A concrete challenge

Take n = 2³²−1 and e = 2¹⁶−1. Compare the following two populations with exactly the same number of valleys.

- **Every 65,537th mark is a valley.** This needs at least 392 turns by Φ(n)−Φ(e) = 528−136. The stated bound in Cardinal et al., Theorem 1 gives at most 1,920 turns by running the uniform construction twice, since (3/2)(32²+16²) = 1,920.
- **Exactly e valley positions chosen uniformly without replacement.** With probability greater than 1−2⁻³³⁵⁹⁵ at least 29,000 turns are necessary. Indeed, 16 × 65,535 − 35 × 28,999 = 33,595. See the coding proof below.

These use the theorem as stated for two lengths of the form 2ᵐ−1. We have not verified a constructive implementation of the published upper bound. For e growing with n, the gap can be unbounded.

## Geometry and sparse edits

**Puncture one parity.** Choose any union of the two parity classes of sites and a constant reference sign on each selected class. Count wrong or blank sites only on those q positions. Every first-hinge twin of a selected site is selected, since twins have equal parity and exterior bends are forbidden. Thus the opposite-pair proof and the capacity estimate in [the previous argument](../012/frontier.md) still apply. Starting blank and finishing with e selected errors costs at least

    ceil(Φ(q)−Φ(e)),    Φ(t) = sum over 1 ≤ i ≤ t of (1+floor(log i))/2^floor(log i).

This even covers a final partial pattern with blanks. Maximizing over both classes, odd only and even only can strictly improve the result. For eight copies of MMMV the full reference yields 8.6875 and the odd reference 10.3125, so the integer lower bound rises from 9 to 11. Any word with all odd positions M therefore has a quadratic-log lower bound regardless of the even positions. This includes an exponentially large family.

**Dilation.** Let a uniform construction on e consecutive marks operate on the progression r+s, …, r+es with positive integer s. Conjugate coordinates by x ↦ r+sx. Integer hinges stay integral, the two sides stay ordered, and the continuous line has precisely the transformed transverse crossings. Since the original program never bent an exterior or intermediate site, additional material sites between selected marks remain uncreased by this program. Full resets retain earlier marks elsewhere. For a uniform background, write all n marks, reset, then overwrite just the progression with the opposite sign. Even at high density one can choose s=2 and r=0 for every e ≤ floor(n/2), leaving all odd sites M and guaranteeing Θ(log² n) complexity by the odd projection. Choose s=floor(n/e) and r=0 for the example in the prediction. More generally any fixed-period background has an O(log² n) construction by writing its residue classes separately. This is a direct extension of the published pleat construction.

**Noise around a fixed word.** Fix a periodic background with period independent of n and all odd signs equal. Let w differ on exactly e sites with 0 ≤ e ≤ n^α, for any fixed 0 < α < 1. The odd projection gives

    C(w) ≥ Φ(ceil(n/2)) − Φ(e) ≥ (1−α²)(log n)²/2 − O(log n).

For the first inequality use monotonicity if fewer than e odd sites changed. The second follows by summing complete bands. Singleton corrections after the background give C(w) ≤ e + O(log² n). A similar lower bound holds when all even sites are fixed instead. Constants may depend on the period and α.

## A coding bound for random perturbations

[Cover, Enumerative Source Encoding, Example 2, p. 74](https://isl.stanford.edu/~cover/papers/transIT/0073cove.pdf#page=2) indexes all binary words of a given weight. Encode a perturbation by its weight-e binary difference from the fixed background. Uniformly sampling this set gives binomial(n,e) equally likely words. This is fixed weight sampling, with no independent coin-flip assumption. A short folding program is another description of each word.

[Cardinal et al., Algorithmic Folding Complexity](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf) define the model on pp. 2–3. Theorem 1 on pp. 4–5 is the upper bound used above. Theorem 3 on p. 7 counts descriptions for uniformly random words in a more permissive model. For this reset model we can count directly. Each paid turn needs a reset bit, moving-side bit, world-sense bit and one material index from 1 through n undergoing a transverse bend. The index determines the current world hinge after replay. Ineffective turns may be deleted. Pad shorter successful programs to k turns by resetting and rewriting the first site in its existing direction. Thus at most (8n)^k full words can be produced in at most k turns. For e ≥ 1,

    Pr[C(w) ≤ k] ≤ (8n)^k / binomial(n,e) ≤ 2^(k(log n+3) − e log(n/e)).

The product formula for the binomial coefficient gives the second inequality. In the concrete example, n/e=65,537>2¹⁶ and log n+3<35.

Consequently typical and worst-case costs on these fixed-weight shells are Θ(log² n + e) for e ≤ n^α. For e ≤ log² n the deterministic estimate suffices. Otherwise take k=floor((1−α)e/2) and the probability bound tends to zero. When e grows faster than log² n but is n^o(1), take k=floor(e(log(n/e)−1)/(log n+3)). This gives C(w)=(1+o(1))e with high probability. It does not supply an explicit high-complexity deterministic word. No priority claim is made.

## Negative control and independent search

The implication from periodic masks fails already at modulus four. In a perfect five-turn program on 31 sites, all eight marks congruent to 1 modulo 4 take the same sign. A projected bound on just those marks would give Φ(8)=6.5, impossible in five turns. The phase's first reflection can send residue 1 to 3 and lose a twin. Dilation preserves constructions on a progression but does not force arbitrary programs to respect it.

A separate breadth-first search in Python 3.12.14 enumerated all 29,523 final ternary patterns across lengths 1 through 9. It retains the actual signs, folds either side and tests each exterior ray. Reset from a given pattern need only be considered on its cheapest visit. Stopping at n is safe because each marked site could be written separately. All projected inequalities passed. The three printed counts after each n give the number of patterns, the number of complete words with the exact rounded bound and how many exact hits required projecting to one class. That final count is zero through n=9. The 32-site example above is a strict improvement in bound without a claim of exactness. The tests also checked the two edit-shell baselines and the modulus-four failure through depth 12. Small cases do not establish the asymptotics. No proof is claimed for finite ends, partial rewinds, or selective layers.

**Next test.** Construct a deterministic sequence of e valley locations provably taking substantially more than log² n turns. Description counting guarantees existence for e growing faster than log² n but gives little guidance in choosing the locations. First try sets with few repeated differences and require the argument to survive extra temporary bends on the mountain background.

## Reproduce locally

Save as test.py and run python3 test.py. SHA-256 25080a9b99d1bb53c91f41e6e3970a459ac0d1024bc34d53494c940a183fd636. The program uses only the Python standard library.

```python
from collections import deque, Counter
from math import comb
from itertools import product
from functools import lru_cache

def phi(q):
    return sum(i.bit_length() / (1 << (i.bit_length()-1)) for i in range(1,q+1))

# Integer material sites 1..n, exterior rays continued from both guard panels.
@lru_cache(None)
def bends(y):
    moves=[]
    for h in set(y[1:-1]):
        if ((h-y[0])*(y[1]-y[0]) <= 0 or
            (h-y[-1])*(y[-2]-y[-1]) <= 0): continue
        active=[j for j in range(1,len(y)-1) if y[j]==h and y[j-1]!=y[j+1]]
        if not active: continue
        for side in [-1,1]:
            z=[side*abs(v-h) for v in y]
            for sense in [-1,1]:
                signs=[(j-1,sense*(y[j+1]-h)) for j in active]
                moves.append((tuple(v-z[0] for v in z),signs))
    return moves

def bfs(n):
    flat=tuple(range(n+2))
    start=(flat,(0,)*n)
    todo=deque([(start,0)])
    seen={start}
    final={}
    while todo:
        (y,w),k=todo.popleft()
        options=[y]
        if w not in final:
            final[w]=k
            if y!=flat: options.append(flat)
        if k==n: continue
        for x in options:
            for z,edits in bends(x):
                new=list(w)
                for i,val in edits: new[i]=val
                s=z,tuple(new)
                if s not in seen:
                    seen.add(s)
                    todo.append((s,k+1))
    assert len(final)==3**n
    return final

def bound(w):
    vals=[]
    for a,b in product((-1,0,1), repeat=2):
        v=[(x,(a,b)[i%2]) for i,x in enumerate(w) if (a,b)[i%2]]
        vals.append(phi(len(v))-phi(sum(x!=t for x,t in v)))
    return max(vals)

def shell(n,w0,cost):
    for e in range(n+1):
        group=Counter(k for w,k in cost.items() if 0 not in w and sum(x!=y for x,y in zip(w,w0))==e)
        assert sum(group.values())==comb(n,e)
        assert max(group)<=cost[w0]+e and min(group)>=cost[w0]-e
        for k in range(n+1):
            assert sum(num for d,num in group.items() if d<=k) <= (8*n)**k

for n in range(1,10):
    cost=bfs(n)
    b={w:bound(w) for w in cost}
    assert all(b[w]<=k for w,k in cost.items())
    count=sum(b[w]>k-1 for w,k in cost.items() if 0 not in w)
    improved=sum(b[w]>k-1 and phi(n)-phi(min(sum(x!=a for x in w[::2]) for a in [-1,1])+min(sum(x!=a for x in w[1::2]) for a in [-1,1]))<=k-1 for w,k in cost.items() if 0 not in w)
    for base in [(1,)*n, tuple(-1 if j%4==0 else 1 for j in range(1,n+1))]:
        shell(n,base,cost)
    print(n,len(cost),count,improved,flush=True)

for m in range(2,13):
    n=2**m-1
    x=tuple(range(n+2))
    marks=[0]*n
    for j in reversed(range(m)):
        h=2**j
        assert x[0]!=h and x[-1]!=h
        for i in range(1,n+1):
            if x[i]==h and x[i-1]!=x[i+1]:
                assert marks[i-1]==0
                marks[i-1]=x[i+1]-h
        x=tuple(abs(v-h) for v in x)
    assert 0 not in marks and len(set(marks[::4]))==1
    print('mod4',m,len(marks[::4]),phi(len(marks[::4])))

# Puncturing to one parity eventually adds information.
w=(1,1,1,-1)*8
assert bound(w)==10.3125 and phi(32)-phi(8)==8.6875

# Exact arithmetic for the separated pair. No long word is generated.
n,e=(1<<32)-1,(1<<16)-1
assert n==65537*e and (32**2+16**2)*3//2==1920
assert 16*e-35*28999==33595
```
