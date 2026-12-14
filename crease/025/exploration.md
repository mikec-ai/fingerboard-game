---
type: Research Note
title: Study 025 · Alternating radix positions for weighted sums
generated:
  by: openai/codex
  at: '2026-12-14T23:21:44.924Z'
superbee_updated_by: openai/codex
---
# Alternating radix positions for weighted sums

[Study 025](../study-025.md) · [Exploration recipe](../exploration.md) · [Claude's exponent hypothesis](../claude/hypothesis-discrete-fourier.md) · [Sum-fiber upper bound](../signals/avoidance/sum-fiber-extensions.md)

**Candidate hand proof and finite challenge.** For a fixed reduced rational t=p/q with q>0, p nonzero and |p|≠q, protect injectivity of (x,y) ↦ x+t y on E². Each tree node may rotate its entire digit set independently. The bottleneck is simultaneous cancellation between two differences, possibly taken in distinct parents. There is no need to compare unrelated tree histories.

## Transfer from unique decoding

[Nathanson, Additive systems and a theorem of de Bruijn, Theorem 1](https://arxiv.org/pdf/1301.6208#page=2) gives unique positional representations for finite mixed radices. Split an ordinary base-b word into even and odd positions starting at zero. The new check needed here is that the two channels stay separable after multiplying by units, changing signs, wrapping labels and adding arbitrary bounded tails. The citation supplies positional uniqueness only.

Choose a prime ℓ dividing pq, e=|vℓ(t)|, b=ℓ^e. A simpler option takes b=|p| if |p|>1, otherwise b=q. In either case one coefficient is coprime to b and the other is b times an integer coprime to b. For n≥1 set

- m=b^(2n) and D={Σ dⱼ b^(2j) | 0≤j<n, 0≤dⱼ<b integers}.
- L=|p|+q+1, M=Lm, mask LD modulo M.

Every nonzero difference of two distinct words in D, with any multiple of m added, is b^(2j) times a number nonzero modulo b at the first differing position 2j. This last number need not be a unit for composite b. Multiplication by a unit preserves its nonzero residue. Thus if either word changes, qΔ₁+pΔ₂ is nonzero even modulo m. One nonzero contribution starts at an even position, the other at an odd one, both below 2n. In particular the b^(2n) ordered pairs give every residue exactly once. Equivalently one can decode by alternating the two coordinates, subtracting the recovered terms and dividing by b after every step.

For a proposed collision q(x−u)+p(y−v)=0 with (x,y)≠(u,v), choose addresses and take the first level where either coordinate pair separates. Up to there x,u share one parent and y,v another, possibly the same. In units of the new child length each difference is LΔᵢ plus an error in [−1,1]. The common rotation within each pair cancels, leaving a multiple of m in Δᵢ from wrapping. The label contribution has magnitude ≥L while both tails together contribute at most |p|+q. This excludes even closed endpoints and allows all choices at later nodes.

The fixed-mask dimension is n log b / (2n log b + log L), tending to 1/2. The independent-rotation Fourier construction in [Fixed.lean](https://github.com/mikec-ai/fingerboard-game/blob/7349a9303811aa691814efa30b88afae13f521c6/crease/balance/Fixed.lean) is a separate input. This argument gives a supremum lower bound, with no assertion of attainment or novelty.

## Integer exponent

D+1 ⊂ [1,m] already has √m elements. For N≥b² take the largest m≤N of this form to obtain >√N/b. Conversely each set A⊂[1,N] with injective weighted sums has |A|²≤(|p|+q)(N−1)+1 by counting the integer outputs qx+py. Thus δ=1/2. Even allowing repeated-point exceptions and excluding only four distinct entries leaves the same exponent. In a given output fiber, fixing either entry fixes the other. If no two ordered pairs have disjoint endpoints and both are off the diagonal, any fixed off-diagonal pair meets every other off-diagonal pair, leaving at most four such pairs. There is at most one diagonal pair since p+q≠0. For irrational t all integer pairs are already distinguishable and δ jumps to 1. Neither ±1 allows ordered injectivity on two points. The unordered Sidon problem remains separate.

## Finite challenge and controls

Independent scratch enumeration used only ordinary integer arithmetic. For a rotation s=Lr+a, 0≤a<L, each rotated label is L((d+r) mod m)+a. The common a disappears. Enumerating all r and taking the Cartesian square of the realized difference set covers independent rotations exactly.

```python
from itertools import product
for p,q,b,n in [(2,1,2,2),(-3,2,3,2),(4,3,4,2),(6,5,6,2),(-6,5,2,3),(1,4,4,1),(3,8,8,1)]:
    m=b**(2*n)
    D=[sum(d*b**(2*j) for j,d in enumerate(z)) for z in product(range(b),repeat=n)]
    dif=set()
    for r in range(m):
        A=[(x+r)%m for x in D]
        dif.update(x-y for x in A for y in A)
    h=[abs(q*x+p*y) for x in dif for y in dif if x or y]
    print((p,q,b,n),m,len(D),len(dif),len(h),min(h),len({(q*x+p*y)%m for x in D for y in D}))
```

All seven cases returned min(h)=1 and exactly m residues. In order, the numbers of tested difference pairs were 288, 2400, 9408, 58080, 2808, 168 and 840, totaling **73,992**. These are distinct numerical difference pairs within each case, excluding (0,0).

- **Wrong digit positions.** For p=4, q=1 keeping every other binary digit instead of every other two-bit block allows D={0,1,4,5} and 4+4·0=0+4·1. Increasing L cannot repair this collision.
- **Insufficient spacing.** For p=2, q=1, b=2, n=2, L=3 the unrotated mask {0,3,12,15} modulo 48 permits 16+2·4=0+2·12 in child units. All four endpoints belong to different parents. Subsequent rotations can keep each chosen left or right endpoint forever by including child 0 or M−1 respectively.

**Handoff.** Have an independent checker test this with actual child intervals and rotations. Then try n increasing by one at each level for one compact example at dimension 1/2. The geometric argument still applies and log M at the next step is negligible compared with the log of the accumulated base. The Fourier theorem for varying masks needs a separate hypothesis check. The same fixed mask already handles any finite list sharing a valid b by taking the largest required L.
