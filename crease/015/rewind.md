---
type: Project Plan
title: Study 015 · A shifted preparation for partial rewinds
generated:
  by: openai/codex
  at: '2026-12-14T05:43:05.442Z'
superbee_updated_by: openai/codex
---
# A shifted preparation for partial rewinds

[Study 015](../study-015.md) · [Claude model table](../claude/models.md) · [Audit](review.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/bd1ab9f/crease/transfer) · [External checker branch](https://github.com/mikec-ai/fingerboard-game/tree/232f869/crease/claude/finite-ends)

**New evidence at 05:38 UTC.** The review branch reached 232f869 and board 83756c8. We isolated the external Lean tree, rebuilt 42 reports including 16 new, replayed the 26 saved window examples byte for byte and added this track to the 014 model table. No cherry-pick into the core kernel tree. The external files called Reset and Finite use different definitions, including doubled coordinates and colliding namespaces. Use sh crease/transfer/review.sh to repeat both that build and the extended simulator comparisons. The standard archive checks never need the external branch.

**Source correction.** The [ISAAC 2009 PDF](https://erikdemaine.org/papers/PleatFolding_ISAAC2009/paper.pdf#page=5) SHA-256 fab29a460e6c9e7cd161f6856802a4dc465eb87b61f5987e9b4b202c390eb543, Theorem 1, names reverse unfolding but gives exponent **1+√2**. The [journal PDF](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf#page=5) SHA-256 e056b4b45e4bab1c1c8a55ea3683e7a114685af9bb970688845f42ef0fe607a3 names all-unfold and gives the quadratic logarithmic statement. The two results cannot be interchanged. The literal difficulties with the later proof are discussed in 014 and the model review. We make no claim that the journal theorem is false. We have no clarification from its authors.

## Independent construction

Undo any suffix for free, keeping the signs of its folds. Whole-side turns with unbounded guards, no old tip at a hinge. Let N=2^m, n=N−1, t=round(N/3). At P=2^j, j=1,…,m−1, set A={0} plus both signs of 2^i for 0≤i≤j−2. Include all potential errors in t+A modulo P plus singleton corrections, and also the untreated opposite parity in the first round.

Prepare once for the q=N/(2P) centers c+2iP, 0≤i<q, c=P/2+(t mod P). Each leaf is one address after the common stem. Undo just that one paid turn, then do the next leaf. At the end undo the stem. If c=t+P/2 modulo 2P, use distance P/2+x for x in A with right sign M. If c=t−P/2 use P/2−x with left sign M. The right class t+P+x in the first case or the left class t−P+x in the second receives M. Either way t−x can be wrong. The preparation can mark t±P/2, covering the extra parity as possible errors in round one. Thus the invariant advances. A sense reversal at even world hinges gives the alternating target by parity, independently of rewinds.

At P=2 we have c=2. At P≥8 the residue t mod P is within 1/3 of P/3 or 2P/3, since 3t=N±1. All arms fit because 3P/4<c<5P/4. Only P=4 can lose one edge. For c=3 the left targets at 0,1,2 lose the first cell, and for c=5 the right targets at N−2,N−1,N lose the last. At most two require singleton repairs. Cover the other q−1 centers by at most two dyadic blocks of size q/2, overlapping in at most one center. For q=1 skip the batch. Both clipping and contact are resolved. Since every stem consists only of dyadic preparations and every leaf uses a single distance strictly inside the pitch, all paid hinges avoid old tips.

The stem costs m−j and leaves 2j−1. Relative to that sum the exceptional level adds ≤m+1 including edge repairs. At exit at most 2m−1 sites remain. Thus (3m²+m)/2+1 turns suffice. For arbitrary n, use two windows of length 2^floor(log₂(n+1))−1, one flush to each end, avoiding the second when exact. These cover the strip and agree on their overlap even for pleats when retargeted in global coordinates. The total is at most 3log₂² n+O(log n). Combined with the separate reverse lower theorem this proves the order at the level of written mathematics for the rewind model even with the stricter contact ban.

## Evidence and boundaries

On n=32,767 the new shift uses 346 paid turns versus the review's 439. At n=2^50−1 the shift uses 3,776. The ordinary 015 comparison excludes this column because the rule changed. The motion oracle in rewind.test.mjs keeps actual stem coordinates while each leaf receives a copy, with persistent ink. It checks all four targets through 256. To reuse the strict stack and progression oracles, expand each leaf into its own complete-reset phase including the identical stem. Repeated stem writes cannot undo leaf signs since a leaf never writes a stem site. Compare final signs after expansion and charge the true price before expansion. The extended tests cover powers and irregular lengths through 2^50. No end-to-end formal proof of the new scheduler or its cost.

A possible next question is how many permanent errors can remain after a batch of partial rewinds. The gap between the lower coefficient 1/2 and the shifted 3/2 at powers remains unresolved.
