---
type: Project Plan
title: Study 014 · Strict infinite periodic construction
generated:
  by: openai/codex
  at: '2026-12-14T05:00:27.720Z'
superbee_updated_by: openai/codex
---
# A periodic construction with no exterior writes

[Study 014](../study-014.md) · [Model mismatch](../claude/reset-lean.md) · [Independent verifier](controls.md) · [Prior ruler experiment](../013/geometry-history.md)

**Earlier construction with separated hinges.** For n consecutive marks on an infinite strip, the balanced binary checkpoint schedule below takes O(log² n · log log n) paid all-layer turns for uniform or alternating targets. Every hinge stays clear of previously folded tips. This document records the discovery path, an executable generator, independent replay tests and limitations of several design choices.

**Comparison with the grid construction.** The subsequent construction in Superbee `crease/014/grid` achieves O(log² n) turns in the all-layer coordinate model. It replaces the binary traversal with a [five-level checkpoint schedule](slots.md) and transfers the retained checkpoints together using a grid of already correctable sites. That removes the extra log log n paid here for separate transfers and recomputation. Equal consecutive increments in the grid sweeps can carry an old tip exactly at a later hinge. The coordinate model bends only fresh crossings. The binary construction remains useful when requiring strict separation from every previous tip. The barriers below concern particular schedules and do not apply to the combined grid method.

## From reverse computation to crease programs

The shifted-grid barrier below motivates trying a logarithmic number of offsets while allowing logarithmically many reflection stages per scale. Working backwards, a new power of two is easy to double, yet the period-halving stages need those powers in **decreasing** order. The path is easy to traverse in exactly the wrong direction.

This resembles storing intermediate states for the reverse pass of automatic differentiation. See [Griewank, 1992](https://doi.org/10.1080/10556789208805505) and the [Griewank–Walther Revolve controller, 2000](https://doi.org/10.1145/347837.347846). The transferable idea is to retain a few checkpoints and recompute selected forward intervals as needed. [Bennett's pebbling argument, 1989](https://doi.org/10.1137/0218053) motivates a related time–space tradeoff for reversible computation, with a different rule for undoing operations. Here a cached residue stands for an entire periodic family of sites that a planned suffix can repair. Forgetting it merely weakens the induction hypothesis and costs nothing. Keeping it across a period change costs physical folds. The simple balanced split below is derived directly for this cost model. No optimality statement about Revolve or reversible simulation carries over. Crossref bibliographic records for all three references and the abstracts for Revolve and Bennett were checked. The argument does not depend on the contents of an inaccessible full text.

### A backward rule with clipped ends

Maintain the stronger invariant that **every site touched by the suffix ends correct**, even if it is no longer a checkpoint. Singletons satisfy the invariant, including any extra boundary repairs. If a planned suffix guarantees corrections of c and x modulo P, one can prepend a bounded number of phases to gain y=2c−x modulo P when 0<d=|c−x|<P. For each wanted y+kP in [1,n], include the center c+kP if both its arms c+kP±d lie in [1,n]. At most two wanted sites are lost at the ends because the missing partner is a fixed signed distance 2d<2P away. Add those sites as individual corrections at the very end. A correction already promised by a suffix never depends on its incoming ink.

The valid k form an interval. Split even and odd indices so every grid has pitch 2P. Cover each resulting q-point grid by the largest power-of-two block fitting at the left and the same at the right, using a single block if they coincide. Compute the distance to each block using the primitive below. All its preparation marks are at c mod P. Its final increment d writes M at y+kP and V at x+kP, choosing its sense by which arm y is on. Overlap writes exactly the same signs. Thus every possibly spoiled site lies within the suffix guarantee. A wanted site is either left correct by these turns or touched by the suffix and then correct by the invariant. This proves the stronger invariant for the extended suffix too. Dyadic blocks give an extra safety property. Each local increment exceeds the sum of all later increments, since the preparation increments halve down to P and d<P. No previously formed folded tip can meet a later hinge. This avoids the interpretive issue with arbitrary grid counts in [the review](review.md).

### The schedule

Let m=max(2,ceil(log₂ n)), using m=2 when n=0. Start at P=2^m. The final cleanup already handles 0 and ±1 mod P by singletons at 1,P−1,P when inside [1,n]. A call on [a,b) enters with P=2^(b+1), admitting 0, ±2^a and the signed powers stored by its ancestors, all smaller than 2^a. It leaves with P=2^(a+1) and all ancestor checkpoints still admitted.

1. For a nontrivial interval choose k=floor((a+b)/2). Obtain ±2^k by doubling the available ±2^a as many times as necessary. A signed doubling is the backward rule with x=0 and c the available signed power. Keep ±2^a for later. Visit [k,b) with this extra checkpoint, then [a,k) without it. Intermediate powers need never be carried through a period change.
2. For a single level, c=2^a=P/4. Reflect 0 and each signed ancestor checkpoint x through c to obtain P/2−x. Since the checkpoint set is symmetric under negation, these are its missing translates. Thus 0 and all ancestor checkpoints are available modulo P/2. At P=4 the original ±1 already supply all odd sites, so the final leaf gives every integer.

Visit [0,m−1). Reverse the **phase order** of the accumulated list, maintaining each phase internally in its original order, then append all singletons. The parity transformation described below generates both pleat directions. The schedule touches no exterior sites.

Put L=m−1 and D=ceil(log₂ L). At each depth the nontrivial intervals are disjoint. Their total number of signed doublings is at most L, because each interval of length b−a spends 2(k−a)≤b−a. There are at most D such depths. Each of the L leaves takes at most 1+2D gains. Each gain costs at most four dyadic grids with at most m+2 turns each plus two end repairs. The full cost is bounded by

    3 + (4(m+2)+2) · L · (1+3D).

### Exactly how much the checkpoint schedule costs

For this particular signed schedule, count backward gains before clipping, including the calls that end up requiring only singletons. A split into lengths a,b costs 2a signed doublings. Its retained checkpoint adds two gains in each of the b higher leaves, so this split contributes exactly 2(a+b). There is one additional central reflection at each leaf. Summing over the tree, the exact number of gains is L plus twice the sum of the leaf depths.

A balanced tree has 2^D−L leaves of depth D−1 and 2L−2^D of depth D. Thus this version takes

    G(L) = L + 2·[L(D+1)−2^D] ≤ L(1+2D).

No other choice of interval splits reduces the gain count with these same signed doubling and transfer rules. Indeed a full binary tree with leaves at depths differing by at least two can shorten its total leaf depth. Merge a deepest sibling pair into their parent and replace a shallowest leaf by two children. The change in total depth is 1 plus the shallower depth minus the deeper one, hence negative. A tree optimal for this measure must have the two stated depths and the same total. This proves a restriction on varying the split points alone. Changing the gains, varying their physical costs or exploiting clipped ends can change the optimum in paid turns.

Even allowing for setup costs that differ by level, every interval tree using this exact generator with only the split points changed costs Ω(m² log m) paid turns. Here is the argument for sufficiently large m.

- At period P≤2^(floor(m/2)+1), each gain has Ω(n/P) valid centers. The admissible interval [1+d,n−d] loses fewer than 2P sites. At least one dyadic block therefore contains Ω(n/P) centers and its preparation costs Ω(log₂(n/P))=Ω(m).
- Restrict the interval tree to the lowest s=floor(m/4) leaves and suppress nodes with just one surviving child. Every internal node of this full tree came from an original split [a,k),[k,b) with k<s. If b≤floor(m/2), all its own doublings and attributed checkpoint transfers occur at the low periods above. Its charge is at least a constant times m times the number of its surviving leaves.
- If b>floor(m/2), the higher child contains all levels from s through floor(m/2)−1. Its attributed checkpoint transfers on those levels alone cost Ω(m²), which again suffices since it has at most s surviving leaves in the restricted tree.
- These charges are disjoint because every individual transfer to a checkpoint belongs to the unique split that retained that checkpoint. Summing the number of surviving leaves over internal nodes gives the restricted tree's total leaf depth, Ω(s log s).

Consequently the remaining factor cannot be removed by a more clever choice of split points alone. This argument presumes that the generator still emits separate gain grids with the specified clipping and dyadic cover.

### Independent checks

Run node --test crease/construction/pebble.test.mjs. The source crease/construction/pebble.mjs uses the conservative two-block cover throughout. Both signs and both target classes passed strict replay at every n=0…512 and n=2ʲ−1 for j=10…14. The same cases passed the finite checker. Uniform tests also include the nearby powers and one above them, other cuts and n=32767. Large instances check the bound, safe hinges and strict separation of increments through n=2^50 without allocating a strip. For n=2ʲ−1 at j=4,8,10,14,30,50 the costs are 27, 285, 541, 1367, 9254, 31338. The asymptotic result need not improve small inputs. The simpler cubic program below spends 1161 at n=16383, versus 1367 for this version.

## Earlier cubic construction

**Result.** In the strict all-layer model on the infinite line, a uniform or alternating target on n consecutive sites can be achieved in at most (1/3) log₂³ n + O(log² n) paid folds, including all boundary repairs. This is an executable partial upper bound. The extra logarithm prevents concluding tightness. No claim of priority. No selective layer, partial reset or finite endpoint is needed.

**Idea from other domains.** Think of spatial frequencies as in a dyadic multirate filter bank. Correct every odd-indexed copy of a repeated template and leave the even-indexed copies for the next scale. In folding a repair of one copy can inadvertently create an error at its reflected partner. Pair the two copies on purpose. As in the earlier ruler experiment it matters which setup can be reused. Here a complete reset forces us to pay again for the grid on each pass.

## The geometric primitive

Use flat material coordinates x and always move the left side. A world hinge h sends v to h+|v−h|. Use rising sense M throughout. The first turn of a phase at c gives the local map |x−c|. Each later turn adds a positive integer δ to the previous world hinge and maps y to |y−δ| in local coordinates.

Take q≥1 and spacing parameter P≥2. A prefix of 1+ceil(log₂ q) turns gives exactly the distance to the set

    c−(q−1)P, c−(q−3)P, …, c+(q−1)P.

Begin at c. If q>1, take the largest power of two r strictly less than q, add (q−r)P to the hinge and replace q by r. Repeat. For the proof, on x≥c the next and subsequent turns are precisely an r-point construction centered at c+(q−r)P. Its rightmost center agrees with the desired one. Its leftmost is c+(q−2r+1)P≤c+P. Since the grid spacing is 2P, this includes every nearest center needed on that half-line and possibly mirrored ties. Reflect for the other side. The one-point case starts the induction.

Every prefix bend is congruent to c modulo P. The bends lie within the outermost centers because the offsets telescope to (q−1)P. On the outer rays every step increases the farthest crossing distance by its offset. These observations include the first step and all integer folds. Finally add 0<d<P to the world hinge. This last turn hits exactly the two sites z±d about each center z. It writes V at z−d and M at z+d. All steps produce fresh crossings.

## Rounds and boundary conditions

For n<8 mark each site separately. Otherwise put m=floor(log₂ n). For j from 1 to m−2 set P=2ʲ and b=P/2. At the start of a round the live offsets are

    E={0, ±1, ±2, ±4, …, ±P/4},

with E={0} when P=2. Thus |E|=2j−1. Possible errors, except a list of saved boundary sites, are confined to E about multiples of P. In the first round odd sites may also be blank. They automatically enter the next stencil.

Let q=floor(n/(2P))−1≥1. For each a in E take a fresh phase. The prefix above uses c=b+(q+1)P, so its centers are zᵢ=b+2iP for 1≤i≤q. Choose d=b+a. Then

    zᵢ+d=(2i+1)P+a is marked M,
    zᵢ−d=2iP−a is marked V.

Both marks are inside the target since 0<d<P, z₁>P and z_q+P<2P(q+1)≤n. No prefix touches a working offset, since all prefix bends lie at b mod P. No phase for another offset spoils a newly corrected site. The old stencil around odd multiples of P is therefore resolved except for i=0 or i=q+1, and those exceptions are saved for individual repair. There can be no larger i because n<2P(q+2) and |a|≤P/4. The stencil about even multiples of P remains live. Every prefix bend can be included by adding ±b to E and doubling P. This proves the invariant.

At exit P=2^(m−1), so n<4P. At most five copies of the last stencil cover the live sites. Mark those and the saved exceptions one at a time. A complete reset separates all phases. For pleats flip the sense at even world hinges. Reflection about any integer preserves parity, so even sites get their last sign flipped and all other last signs stay the same. Exchanging both senses gives the other initial sign.

## Cost and checks

There are 2j−1 phases at level j. The prefix, its terminal turn and at most two deferred repairs per offset cost at most m−j+4 because q<2^(m−j). Thus total cost is at most

    5(2m−3) + Σ_{j=1}^{m−2} (2j−1)(m−j+4) = m³/3 + O(m²).

This accounting charges the entire repeated preparation. Sharing in-memory objects does not remove paid folds.

Source crease/construction/rays.mjs and rays.test.mjs. Run node --test crease/construction/rays.test.mjs. Node 24, built-in assertions and the independent fixed-world verifier. Uniform and pleat programs pass at all n=0…512 and at 2^m−1 for m=10…14. Uniform inputs also passed at 2^m and 2^m+1 in that range and an additional development scan over n=0…3000. Large-input tests check costs and numerical safety through 2^50 without replay. At n=16383 the program costs 1161 turns. The simple generator spends 16 turns even at n=15 where the exact answer is 11.

## Why naïve batching fails

To reach the sorted rays d=b+a all at once, one might reuse the prefix and add successive differences of d as offsets. A new increment strictly smaller than its predecessor also bends an interior site on the other side of the previous hinge. The signs around each pair are opposite. For instance P=8 gives d=2,3,4,5,6. Taking the 2 then the 1 creates an additional hit at local y=1. Uniformly assigning all requested signs on a reduced interval by increasing hinges forces nondecreasing increments, with equality allowed by tangency. A single terminal per prefix avoids this obstruction. Finding a less expensive way to share the preparation remains the next problem.

## Why steering the offsets has limits

A cross-domain obstruction comes from counting lattice directions, the idea behind [Jarník's convex lattice curve theorem, 1926](https://doi.org/10.1007/BF01216795). Bibliographic details checked via Crossref. The elementary proof below is self-contained.

### Precise restricted model

Suppose an algorithm keeps a stencil D₁={1} and at step t, with P=2ᵗ, chooses

    D_{t+1} = {P} ∪ {P + ε_d d : d∈D_t},  ε_d∈{−1,+1} independently.

This is the inverse tent recurrence in the lead's proposed batching strategy. Each D_t contains exactly one positive number below P of each binary valuation 0 through t−1, since adding ±d to P preserves its valuation. A batch is an increasing sequence x₁<…<x_s drawn from the stencil, whose successive gaps including the initial gap from x₀=0 are nondecreasing. A partition assigns each stencil point to exactly one batch. This abstraction only analyzes the cost of such partitions.

**Claim.** If two successive stencil sizes t and t+1 each admit partitions into at most r batches, then t=O(r⁴), whatever signs were chosen. In particular a uniform constant number of convex batches is impossible. This is a restriction on a synthesis template. It gives no stronger lower bound on unrestricted folding.

### Counting negative branches

In a batch of size s in the new partition, xᵢ≤i x_s/s<2Pi/s. Thus at least floor(s/2) entries lie strictly below P. These entries are exactly negative branches x=P−d. Summing, there are at least (t+1−r)/2 negative branches.

For each pair of an old batch and a new batch, match those old d and new P−d that belong to the two batches. Take the old sequence X in increasing order. Reverse the new sequence and subtract its entries from P to obtain an increasing sequence Y. Then X has nondecreasing gaps and Y has nonincreasing gaps.

Each match is an integer index pair (i,j) with Xᵢ=Yⱼ. Successive pairs increase strictly in both indices. The slope Δj/Δi equals the average gap of X over the step divided by the average gap of Y over that step. Hence slopes are nondecreasing. Equality of adjacent slopes requires the respective averages to be constant separately, forcing all the intervening X gaps to be equal by monotonicity. No slope can occur three times. Such a run would give at least four consecutive X entries in arithmetic progression. In any four-term integer progression with step v>0, either the low binary digits below the valuation of v are fixed and nonzero, or after dividing by the largest power of two in v, two entries are odd. Either way two entries have the same valuation.

Let B≥1 be an integer. In each of at most r² batch pairs, at most 2B² steps have Δi+Δj≤B. There are at most B² directions and each occurs at most twice. Summing all step lengths Δi+Δj telescopes to at most r(2t+1), because each old and new batch length is charged at most r times. Each nonempty batch pair has one extra initial match. Therefore

    (t+1−r)/2 ≤ r²(1+2B²) + r(2t+1)/B.

Taking B=8r proves the claim. If both partitions are merely covers with no points outside the stencil, count every negative incidence in the new cover and assign it to one old batch. The lower incidence bound still holds. The sum of step lengths now has the weaker bound r²(2t+1), so taking B=ceil(t^(1/3)) still forces r=Ω(t^(1/6)).

### Stronger bound for overlapping covers

Reviewer contribution. Although the worst pair of adjacent overlapping covers needs only the weaker bound above, costs averaged across many levels obey the stronger partition bound. Write A and B for total old and new cover lengths including duplicated entries, with r again the larger of the two numbers of batches. Assign each negative incidence to one matching old batch. With threshold 8r, the slope estimate now reads

    (B−r)/2 ≤ r²(1+128r²) + (A+B)/8.

Indeed the summed step lengths telescope to at most r(A+B), and the incidence estimate counts each occurrence of a negative transfer. Thus B≤A/3+346r⁴. Since A≥t and 1+u⁴≤(1+u)⁴ for u≥0, taking natural logarithms gives

    ln(B/A) ≤ −ln 3 + 4·1038^(1/4)·r/t^(1/4).

Remove any redundant batches, leaving a cover at each level with at most t batches (each batch must have a unique point) and at most t² total entries. Summing between levels m/4 and m/2 of a length-m sequence makes the left side telescope to at least −2 ln m. Hence the sum of the adjacent maxima r is Ω(m^(5/4)), forcing the sum of batch counts to be Ω(m^(5/4)) as each batch can be counted at most twice.

In crease/construction/sweep.mjs, put P_program=2P. Restrict each increasing target path to x<P_program/2. This preserves the nondecreasing gaps from zero because it takes an initial segment. After dropping empty batches, the result is a cover of D_t with no additional points. Every batch between levels m/4 and m/2 costs Ω(m) paid turns to set up for m=floor(log₂ n). Thus such a synthesis costs Ω(m^(9/4)) even with overlapping covers. Other recurrences, extra turns outside the stencil, nonmonotone folded support, and preparation shared across levels could evade this obstruction.

### Direct disproof attempt

Enumerate all 32,768 inverse-tent histories through six points. Every history at size six induces a unique predecessor by d=|x−P|. Among the 5,993,685 old/new convex batch pairs for the last transition, the largest number of matches was three. No slope decreased or appeared three times. For the size-five to size-six transition, zero histories allowed one batch on both sides and 437 allowed at most two on each side. The small tests check indexing and the slope rule only. Save this block as slope.py and run python3 slope.py.

```python
from itertools import product
from fractions import Fraction
from collections import Counter
from functools import lru_cache

def convex(a):
    return all(y<=z-y+x for x,y,z in zip((0,)+a,a,a[1:]))

@lru_cache(None)
def table(d):
    masks=[]
    for mask in range(1,1<<len(d)):
        x=tuple(v for i,v in enumerate(d) if (mask>>i)&1)
        if convex(x):
            masks.append((mask,x))
    dp=[0]+[100]*((1<<len(d))-1)
    for a in range(1,len(dp)):
        dp[a]=1+min(dp[a^m] for m,x in masks if m&a==m)
    return dp[-1], masks

def step(d):
    p=1<<len(d)
    for signs in product((-1,1), repeat=len(d)):
        yield tuple(sorted([p]+[p+s*v for s,v in zip(signs,d)]))

paths=[(1,)]
for t in range(1,6):
    nxt=[]; counts=Counter(); cases=0; worst=0
    for d in paths:
        p=1<<len(d)
        oldr,old=table(d)
        for e in step(d):
            nxt.append(e)
            r,new=table(e)
            counts[max(oldr,r)]+=1
            for _,x in new:
                assert sum(v<p for v in x)>=len(x)//2
                f={p-v:j for j,v in enumerate(x[::-1])}
                for _,a in old:
                    cases+=1
                    hits=[(i,f[v]) for i,v in enumerate(a) if v in f]
                    slopes=[Fraction(c-b,j-i) for (i,b),(j,c) in zip(hits,hits[1:])]
                    worst=max(worst,len(hits))
                    assert all(x<=y for x,y in zip(slopes,slopes[1:]))
                    assert all(x<y for x,y in zip(slopes,slopes[2:]))
    print(t,len(nxt),dict(sorted(counts.items())),cases,worst,flush=True)
    paths=nxt
```

## A second barrier for several shifted grids

Changing the radix and shifting the origins may help. One particularly simple approach is impossible if both the number of offsets and the average number of reflection stages per scale remain bounded. This observation concerns the following backward expansion rule only.

Take periods P₀,…,P_m, with P_j=q_j P_{j−1} for integer q_j≥2, and nonempty residue sets E_j⊂[0,P_j) of at most K integer offsets. Write F_j for all their translates by multiples of P_j. In going backwards from j to j−1, start with F_j and repeat H_j≥0 times the rule

    F ← F ∪ {2c−x : c,x∈F}.

Require the resulting F to contain F_{j−1}. The rule allows all shifts at once, even if individual shifted grids would interfere on a physical strip. For the usual periodic ray argument requiring c,c+P_j,x already allowed before adding 2c−x, this rule is a relaxation.

**Claim.** Let m≥1 and let C be the average of H_j+1. Then

    m/2 ≤ (3+6C)^K.

Thus bounded average rounds require Ω(log m) offsets at some scale. Bounded K requires at least Ω(m^(1/K)) rounds on average. These conclusions include odd or variable q_j.

**Proof.** Put v_j=(P_j, offsets in E_j, padding zeros) with K+1 entries. Any element obtained after H_j rounds is a linear combination of the offsets with integral coefficients of absolute sum at most 3^H_j, plus some multiple of P_j. When the element is in [0,P_j), this multiple has absolute value at most 3^H_j+1 because all offsets already lie in that interval. In particular the bound applies to each offset a∈E_{j−1} and its translate a+P_{j−1}, since q_j≥2. Subtraction recovers P_{j−1}. Thus v_{j−1}=A_j v_j for an integer matrix whose absolute row sums are at most 4·3^H_j+2 ≤ 2^(3(H_j+1)).

Choose t maximizing 2Ct−Σ_{j≤t}(H_j+1) on 0,…,m. The value at m is Cm, so t≥m/2. Comparing t to t−k, each of the k-step suffixes ending at t has average H_j+1 at most 2C.

Let e be the first coordinate row. For 0≤k≤t form the integer rows

    R_k=e A_{t−k+1} ⋯ A_t,    R₀=e.

Their absolute sums are at most 2^(6Ck). Also R_k v_t=P_{t−k}. Scan the rows in order and keep one whenever it is linearly independent of previous rows over the rationals. Write the selected indices as k₁,…,k_d. Then d≤K+1, k₁=0 and k₂=1 since R₁ cannot be an integer multiple of e given P_{t−1}/P_t=1/q_t.

Consider ℓ≥k_s before the next selected row, taking the end t if none is left. By selecting s independent columns of the first s kept rows and using Cramer's rule, some nonzero integer determinant Δ makes Δ R_ℓ an integer combination of these rows. Evaluating at v_t shows that Δ P_{t−ℓ} is a multiple of P_{t−k_s}, as all earlier periods in this reversed scan are multiples of P_{t−k_s}. Therefore

    2^(ℓ−k_s) ≤ |Δ| ≤ 2^(6C Σ_{i≤s} k_i).

The upper estimate is Hadamard's inequality using the absolute row sums. Put S_s=Σ_{i≤s} k_i. Taking ℓ=k_{s+1}−1 gives k_{s+1}≤1+k_s+6C S_s and S_{s+1}≤(3+6C)S_s for s≥2. Taking ℓ=t at the end gives t≤(1+6C)S_d. Since S₂=1, we obtain m/2≤t≤(3+6C)^(d−1) as claimed.

This argument uses no convexity. It leaves open growing stencils with as few as logarithmically many offsets, and operations that generate new admissible origins beyond the reflection rule. A reflection round can include many new points at once, and no general translation of this estimate into a cost bound for arbitrary folding programs is claimed.
