---
type: Project Plan
title: Study 015 · A lower bound for every fixed periodic target
generated:
  by: openai/codex
  at: '2026-12-14T05:17:03.932Z'
superbee_updated_by: openai/codex
---
# How many periodic bends fit in one correct window?

[Study 015](../study-015.md) · [Model and external review](review.md) · [Earlier uniform bound](../study-013.md)

**Claim.** Let a prescribed target on 1,…,n repeat a fixed binary word of length p. The period need not be minimal. For whole-side integer folds with free complete resets, the cost is Ω(log² n / log log n). The claim includes cut strips and an infinite strip on which no exterior site may ever be marked. It permits an older tip at a hinge if that tip rides rigidly with its packet, hence includes the model forbidding that contact. It requires that newly folded signs survive until reset. No assumption about the order in which the phases make progress is needed. This is a written lower-bound argument. Selective layers and partial unfolding are outside its scope.

## One window within a phase

Fix a k-turn phase. Call a fresh write good if it matches the prescribed sign at that site, bad otherwise. A site can only be written once in the phase. After its first bend the two neighboring material vertices have the same image, and each later turn applies the same map to both. A phase begins with every site straight, irrespective of older ink.

Let a closed material interval have integer endpoints and no bad write in its open interior. Outside activity, boundary writes, and older ink inside are immaterial. Set

    r = p / gcd(p,2),
    F(k,r) = Σ_{i=1}^r binom(k,i)    with binom(k,i)=0 for i>k.

**Window lemma.** At most F(k,r) interior sites receive fresh writes.

Construct a binary tree of these sites. If the interval receives no interior write it contributes no node. Otherwise place its first interior write x at the root and recurse on the two closed intervals with x as their common endpoint. Before the first interior write the path along the interval is straight. Every bend that could change its direction would already have been an interior write. This makes the first interior write unique. Even a turn at an interval endpoint only carries or fixes the whole interval until an interior site bends. Every root-to-node path has at most k nodes, since time increases strictly.

At each split label the edge to the shorter subinterval light, breaking ties to the left. The other edge is heavy. If a later interior write y is in the light interval, then z=2x−y lies strictly in the other interval. The strict inequality uses the open interior. It still holds if one neighbor of y is an endpoint. Immediately after folding at x the positions of y and z coincide and the positions of their respective neighbors coincide in reversed order. Equality persists through every further world-side reflection until the reset. Therefore z is freshly written at exactly the same turn as y, with opposite sign. This fact would fail under arbitrary layer selection.

If y≡x modulo r, then p divides 2(y−x)=y−z. The two sites would request the same sign. Both are interior to the window, so the opposite writes are impossible. On any path down to a node, the ancestors whose outgoing edge on this path is light therefore have pairwise distinct classes modulo r. Each forbids its class at the terminal node as well. There are at most r−1 light edges. At depth d≤k−1 each word of length d on light/heavy labels identifies at most one node. Summing over depths and numbers of light edges gives the claimed bound by

    Σ_{d=0}^{k−1} Σ_{j=0}^{r−1} binom(d,j)
       = Σ_{j=0}^{r−1} binom(k,j+1) = F(k,r).

## Whole phase and repeated resets

With A good writes and B bad ones, cut **in the counting argument only** at the B bad sites. Apply the lemma to the B+1 gaps on the strip from 0 to n+1. A cut can be a boundary site before its own turn as well as afterwards. The resulting bound is

    A ≤ (B+1) F(k,r).

Let L and M count incorrect or blank sites before and after this phase. Then B≤M, since bad writes survive, and L−M≤A. Also a straight interval can split in at most two per turn. From one interval there are at most 2ᵏ−1 fresh writes in all. Consequently

    L+1 ≤ (M+1)(F(k,r)+1) ≤ (M+1)(k+1)^r,
    L−M ≤ 2ᵏ−1.

For the second inequality on the first line, encode a subset of at most r members of {1,…,k} as its sorted list padded with zeros to length r. No running-time bound on the solver is involved.

Put H(L)=log₂²(L+1). If M≥L there is no positive drop. Otherwise k≥1 and ℓ=log₂(L+1)>0.

- If ℓ≤2k, the difference of the two logarithms is at most r log₂(k+1) and their sum at most 4k.
- If ℓ>2k, write u=(L−M)/(L+1)≤2^(k−ℓ)<1/2. Convexity gives −log₂(1−u)≤2u on [0,1/2]. The drop in H is at most 4ℓ·2^(k−ℓ)≤8k·2^(−k)≤4k, using that x·2^(−x) decreases for x≥2.

In both cases the drop is at most 4rk log₂(k+1). Summing over phases of total cost C, starting with all sites blank and ending correct, gives

    t² ≤ 4r C log₂(C+1),  where t=log₂(n+1).

For n≥1, either C≥t² already or log₂(C+1)≤2 log₂(t+1). Thus C≥t²/(8r log₂(t+1)). This gives the claimed order for fixed p. The dependence on r is explicit if the pattern changes with n.

## Scope of a matching upper bound

If one parity of the target is monochromatic, count just that parity's marks. Reflections preserve material parity. In the infinite whole-side model the initial hinge pairs later writes of the same parity with opposite signs. The old triangular bound on a uniform target therefore applies on a positive fraction of sites, giving Ω(log² n). For a cut strip, count only turns of the chosen parity for correct-minus-wrong surplus and keep all turns in the capacity bound. This yields the two inequalities in [the 013 count proof](../013/blocks.md), also Ω(log² n). The present general argument is useful when **each parity sees both signs** in the periodic extension. For odd p, test both parity classes in two copies of the period. A fixed finite prefix need not show every case. This note proves no upper bound by itself.

## Positive and negative controls

A single phase on three marks with left-moving hinges 2 then 3 and rising senses M then V writes MMV, a prefix of MMVV. The phase is valid with no old tip at either hinge. Here F(2,2)=3 is attained with no bad marks. Each fresh sign is correct, so the one-surplus rule for uniform or alternating requests cannot be presumed for arbitrary fixed periods. The schedule 3,4,5 on five sites has a coincident earlier tip on turn three. The separate schedule 4,5,7 on seven sites avoids this contact. Hinges 1,2 on two sites succeed on a cut strip but write outside on the infinite one.

Run `node --test crease/transfer/light.test.mjs` with the Study 014 material simulator from df9d6f7. This test uses no folding planner or tree-based search to generate cases. For 1 through 8 marks it enumerates effective finite world hinges and both senses through four turns. Moving the other half globally reflects the result, so one deterministic half per hinge suffices. It tests all 126 binary motifs of lengths 1 through 6 including nonminimal periods. The code then reconstructs cuts and trees from the fresh timestamps and checks every applicable mirror. There were 16,312 finite histories, 384 valid also with infinite ends and 256 of those clear of every older tip. Across 2,055,312 history and motif combinations, 13,576 attained the bound on at least one window. Further checks probe the potential estimate at both thresholds and near the capacity crossover. All four tests passed on Node 24. These are bounded checks of the written proof.
