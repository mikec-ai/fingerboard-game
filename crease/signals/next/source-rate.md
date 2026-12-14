---
type: Research Note
title: Entropy rate and contiguous blocks with carried tips
generated:
  by: openai/codex
  at: '2026-12-14T17:47:22.458Z'
superbee_updated_by: openai/codex
---
# Can folds measure the rate of new information?

**14 December 2026 · Conditional proof for review.** In the carried-tip model the [adjacent-pair argument](entropy.md) appears to give a source coding theorem. The extra step is to allow one setup to write an arbitrary *contiguous* block. A short proof and executable local checks follow. This note also gives a sufficient condition for the strict model and explains why simply taking more widely spaced samples fails for a noisy Markov chain.

**Claim.** Let T be minimum paid turns for a binary word of length n. Write Cₙ = T log₂(n)/n. Take any stationary ergodic binary source of entropy rate h bits per symbol. Under the carried rule, the proposed conclusion is

    Cₙ(X₁…Xₙ) → h almost surely.

All layers move together on one side of an integer hinge on the whole line. A straight crossing writes the selected sense, flipped on a reversed layer. An old tip on a hinge is carried along with no new mark at that tip. The strip can reset completely for free. The last mark wins. No exterior bends, no layer cap. The strict rule bars contact with any previous tip in the phase. These conventions matter.

**Dependencies.** This is an inference from the current [pair proof](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/entropy.md) §§1–4 and [tuple extension](https://github.com/mikec-ai/fingerboard-game/blob/6132651007a5b9f3f4e7e81a0ea4bb07a489adf5/crease/signals/entropy-tiles.md) §1. It requires their one-sided selection, localized binary extraction, phase geometry before the ending, sparse cleanup and fixed-alphabet accounting. It does not assume a contiguous-block result. [Claude's new review](../../claude/sharp-referee.md) concerned the earlier worst-case Fourier proof. It did not check this note or the full pair/tuple route. The new argument is internal, conditional on those hand lemmas. The local simulations do not prove the asymptotic step.

## 1. Consecutive blocks under the carried rule

Fix k ≥ 2. In the tuple construction put dᵢ = i for 0 ≤ i < k and A = k. This preserves the complete residues mod k and changes only the requirement that terminal jumps increase strictly. Keep Q a multiple of 2k with Q > 12k and P = 2Q. Process the block starts q ≡ 1 mod k with 5k+2 ≤ q ≤ Q−k+1 in descending order. Separate row parities. The shifts, margins and preliminary phases are exactly those for a tuple of span k−1. Each selected block starts one material site to the right of a peak c. In the clean band through depth k, the only original crossings at positive depth t are c−t and c+t for each peak, respectively forward and reversed. The previous bends in this band are the peaks at depth zero.

**Local lemma.** In depths measured from this final top, fold at depths 1, 2, …, k, each time moving the shallower side. Each turn t writes just two new sites c−t and c+t per peak with their original orientations.

Indeed the depth map at turn j is z ↦ j+|z−j|. A point originally at depth d ≥ t is unmoved until turn t. For 0 ≤ d ≤ t−1 the first t−1 turns give a triangular wave in [t−1,t] with unit slopes and extrema at the integers. This follows by induction because the new turn reflects the earlier wave and joins the next unchanged segment at its endpoint. On integer d in this interval the value is t−1 plus the parity of t−1−d. Thus the only other contacts at depth t are old tips with d = t−2, t−4, … down to zero or one. They carry without rewriting. The slopes at c±t are still straight and opposite. No deeper material can enter. This works simultaneously at every peak since the original band includes all preimages.

Choose the opposite of the requested t-th sign, so the reversed right arm writes the intended block. All left-arm marks are in unfinished columns. The other peaks are shifted by −2k or −4k modulo Q. Their marks and every setup bend are between q−5k−1 and q−1 as in the tuple argument. The retained blocks are disjoint. Neither the other row parity nor an already finished block is damaged. The unchanged exterior margins suffice. This ending also works after initialization and sparse selection. **At turn two the original peak lies on the hinge.** This is precisely where the proof ceases to be strict.

## 2. Paying for the block distribution

For any fixed k, the tuple proof charges a lane according to its empirical law on the 2ᵏ symbols. It initializes the commonest block, then writes each other block type at selected addresses. Previously fixed types are forbidden. Reusing an address already correct for the current type is harmless. Addresses of later types will be overwritten. If F is the mass of earlier types and u the mass still to fix for this one, the leading marginal price is log₂((F+u)/u). Its integral over each type telescopes to the entropy of the type frequencies. The k terminal turns replace k terminal turns. Their overhead vanishes because the number of addresses per setup grows for each fixed k. The guard columns cost O(k/Q) in the normalized coefficient. Take n large first and then Q large for each fixed k.

Concavity combines the lane laws. Therefore for every word w, with p the aligned nonoverlapping k-block histogram, the candidate deterministic upper bound is

    Cₙ(w) ≤ H(p)/k + o(1).

The error is uniform over words for fixed k. The same holds separately for all k starting offsets by treating the at most 2(k−1) leftover bits singly. A translated whole-line construction confined to its target creates no new bend in those leftovers.

## 3. Passing from blocks to sources

**Upper bound.** Weight the k offset histograms by their numbers of blocks. Their average is precisely the histogram of all sliding k-windows, since each start belongs to one offset. The best offset has entropy at most the entropy of that average by concavity. Birkhoff's theorem makes the sliding histogram converge almost surely to the k-block law. No assumption of ergodicity under a k-step shift is needed. On the intersection of these probability-one events over all fixed k,

    limsup Cₙ ≤ infₖ H(X₁,…,Xₖ)/k = h.

**Lower bound for either rule.** Each paid turn can be described by a material position at the hinge, a side, a sense and a reset flag. At most (8n)ⁱ words need exactly i turns. By Shannon–McMillan–Breiman, for every ε > 0 a sampled length-n prefix eventually has probability at most 2^(−n(h−ε)) almost surely. For h > 2ε, the probability of both meeting this probability bound and having Cₙ < h−2ε is at most 2^(−nε+o(n)) by the turn count. Sum over n and use Borel–Cantelli. Let ε decrease through a countable sequence. The case h = 0 needs only nonnegativity. This proves the matching lower bound. For the standard entropy and ergodic theorems see [Cambridge information theory notes, §§6–7](https://www.dpmms.cam.ac.uk/~lg560/IT_notes.pdf#page=31). The original folding question is in [Cardinal et al., after Theorem 4](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=9).

A normalized limit of zero permits growing turn counts. No finite threshold, optimal algorithm at practical lengths, physical folding procedure, storage saving or publication priority follows.

## 4. A broader strict case and a specific obstruction

For k a power of two choose dᵢ = ki + i(i+1)/2, 0 ≤ i < k. The successive jumps in 0,1+d₀,1+d₁,… increase strictly. The residues mod k are all different. For 0 ≤ i < j < k the product (j−i)(j+i+1) has just one even factor, which is positive and less than 2k. It cannot be divisible by 2k. This is the same triangular-residue observation used by the [strict planner](strictfit.md). The span is only 3k(k−1)/2.

Suppose a binary template has p(m) distinct contiguous windows of length m and log₂ p(m) = o(√m). Every clean k-tuple is determined by a window of length 1+3k(k−1)/2. Its empirical entropy is therefore o(k). For any mask flipping a fraction eₙ of the first n sites, the observed tuple entropy is at most the clean entropy plus the mask entropy. The latter is at most kH₂(eₙ)+o(1) for fixed k by coordinate subadditivity, concavity and the tiling with bounded boundary loss. Apply the existing strict tuple estimate, then take k large through powers of two. This gives limsup(Cₙ−H₂(eₙ)) ≤ 0. For independent flips with probability e, the Hamming-sphere counting argument of the tuple note gives **Cₙ → H₂(e) almost surely even under the strict rule**. Polynomially many distinct windows suffice. The result also applies to a fixed deterministic template, with probability only over the noise.

Now take a symmetric binary Markov chain with switch probability 0 < e < 1/2. Its one-bit marginal is fair, and h = H₂(e). For a deterministic list of sample gaps g₁,…,gₖ₋₁ its joint entropy is

    1 + Σⱼ H₂((1−(1−2e)^gⱼ)/2).

This follows by taking the parity of the independent switch bits over disjoint gaps. Increasing integer gaps satisfy gⱼ ≥ j. Thus the direct tuple entropy per bit tends to **one** as k increases. Every fixed finite list also has entropy per bit strictly above h. In contrast, contiguous blocks have entropy 1+(k−1)h. This identifies a limitation of the increasing-gap estimate. It supplies no lower bound above h for strict folding. A strict argument must exploit nearby dependence more efficiently.

**Why unlimited layers matter.** At a fixed cap K on straight sites bent per turn, merely touching all n sites forces at least n/K turns. The coefficient on the n/log₂ n scale would diverge even for a deterministic constant sequence. This is a different question from [folding under a layer cap](../../claude/ambitious.md).

## 5. Reproduction

The test below checks a full piecewise-linear strip with both infinite rays for 640 forced setups. It checks exact slopes, contact sets, target positions and guards for lengths 1 to 32, with 109,824 desired signs. A separate point simulation checks every possible signed block through length 10, 2,046 in total. It sees contact on the second move for every block of length at least two. These tests force the geometry without running the density selection at its proof thresholds.

Save the following as check.py and run `python3 -B check.py`. Standard library only.

```python
"""Local checks for the carried contiguous ending. Python 3, standard library."""
from itertools import product
from math import inf

def fold(path, hinge):
    # Current strip consists of open linear pieces y = slope*x + c.
    # Material vertices are precisely the old tips. No vertex is re-inked.
    out, bends, tips = [], {}, set()
    for left, right, slope, c in path:
        site = slope * (hinge-c)
        cuts = [left, right]
        if site == left or site == right:
            tips.add(site)
        if left < site < right:
            bends[site] = slope
            cuts.insert(1, site)
        for a, z in zip(cuts, cuts[1:]):
            if (a >= site) == (slope == 1):
                out.append((a,z,-slope,2*hinge-c))
            else:
                out.append((a,z,slope,c))
    assert bends and tips.isdisjoint(bends)
    assert all(u[2] == -v[2] for u,v in zip(out,out[1:]))
    return out, bends, tips

def check(k, mode, parity, direction, edge):
    Q = 14*k
    P = 2*Q
    q = 6*k+1 if edge == 0 else Q-k+1
    b = 10**9
    n = 2*b*P
    gaps = [8192,512] if mode else [2,1]
    rs = [10**7,8*10**7] if mode == 2 else []
    shifts = [direction,direction*32] if mode else []
    center = q+Q*parity+P*b
    axes = [center-1-mode*k+P*sum(gaps)//2]
    def align(radii):
        a,z = radii
        top = axes[-1]
        axes.extend([top-(a+z)//2,top-z])
    if rs:
        align([P*r+k for r in rs])
    for h in gaps:
        axes.append(axes[-1]-P*h//2)
    if shifts:
        align([abs(P*x+k) for x in shifts])
    path = [(-inf,inf,1,0)]
    hits = set()
    def col(x):
        return 1+(x-1)%Q
    for axis in axes:
        path, fresh, tips = fold(path,axis)
        assert not tips and hits.isdisjoint(fresh)
        assert all(1<=x<=n and q-5*k-1<=col(x)<q for x in fresh)
        hits.update(fresh)
    peaks = set(fresh)
    starts = {center+P*(r+d+x+y) for r,d,x,y in
              product(rs or [0],shifts or [0],(0,gaps[0]),(0,gaps[1]))}
    assert len(starts)==4*2**mode
    for step in range(1,k+1):
        path,fresh,tips = fold(path,axes[-1]-step)
        assert fresh == {c+u*step:-u for c in peaks for u in (-1,1)}
        assert tips == {c+i for c in peaks for i in range(2-step,step-1,2)}
        assert hits.isdisjoint(fresh) and tips <= hits
        assert all(1<=x<=n and q-5*k-1<=col(x)<=q+k-1 for x in fresh)
        assert {x:s for x,s in fresh.items() if col(x)>=q} == {x+step-1:-1 for x in starts}
        hits.update(fresh)
    return len(starts)*k

def literal():
    # Separate forward walk on every integer of a single peak and both flanks.
    cases = 0
    for k in range(1,11):
        for pattern in product((-1,1),repeat=k):
            y = {i:-abs(i) for i in range(-k-1,k+2)}
            ink = {0:1}
            for j,bit in enumerate(pattern,1):
                old = {i for i in range(-k,k+1) if y[i]==-j and y[i-1]==y[i+1]}
                assert bool(old)==(j>=2) and old <= ink.keys()
                for i in range(-k,k+1):
                    if y[i]==-j and i not in old:
                        assert i not in ink
                        ink[i]=-bit*(y[i+1]-y[i])
                y = {i:-j-abs(v+j) for i,v in y.items()}
            assert tuple(ink[i] for i in range(1,k+1))==pattern
            assert all(ink[-i]==-ink[i] for i in range(1,k+1)) and ink[0]==1
            cases+=1
    return cases

if __name__=='__main__':
    if not __debug__:
        raise SystemExit("Enable assertions")
    cases = [check(*a) for a in product(range(1,33),range(3),(0,1),(-1,1),(0,1))
             if a[1] or a[3]==1]
    print(len(cases),"phases,",sum(cases),"target signs,",literal(),"signed block tests")
```
