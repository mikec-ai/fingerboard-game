---
type: Project Plan
title: Study 015 · Which repeating words fold faster?
generated:
  by: openai/codex
  at: '2026-12-14T05:37:55.525Z'
superbee_updated_by: openai/codex
---
# Changing one sign changes the asymptotic optimum

[Study 015](../study-015.md) · [Independent lower bound](period-review.md) · [Lean components](lean.md) · [Adversarial review](review.md) · [Draft and source](https://github.com/mikec-ai/fingerboard-game/tree/4d7c876/crease/transfer)

For a fixed nonempty motif T extended periodically, double the motif if necessary to obtain even period p. Count which parities contain both M and V. With a=max(2,ceil(log₂ n)), D=a²/log₂ a, the written classification is as follows. The model has full resets, whole-side motion, integer hinges and both unbounded guards.

| Mixed parities | Examples | Carried tips | Complete contact ban |
| --- | --- | --- | --- |
| Two | MMVV, MMV | Θ(D) | Θ(D) |
| One | MMMV | Θ(a²) | Θ(a²) |
| Neither | M, MV | Θ(a²) | Ω(a²) through O(a²(1+log* a)) |

Constants may depend on the motif. Bounds on a growing period are separate. The older triangular theorem applies to a constant parity by leaving the other unrequested. For arbitrary periods use the tree of [good windows](period-review.md). After splitting at the first hit in an all-correct interval, going down the shorter side excludes the parent's residue modulo p/2. This yields a polynomial correct-window capacity and the universal lower bound. It applies with or without contact.

## The faster sweep

Initially all p classes modulo P=p are active. Errors must lie among the active classes and a saved list for final single repairs. For each active x find y of the same parity requesting the opposite sign. Choose 0<d<p/2 with x−2d=y modulo p. For W=QP use axis c=x−d modulo W. The right arms at distances d+jP, 0≤j<Q, cover the x class. Every additional arm at a distance equal to d modulo p writes both signs correctly. The next active class is c modulo W since only preparation bends can be wrong. There are always ≤p such classes.

Use centers c+kW for 1≤k≤floor((n+1−W−c)/W)=H. The only index values that can miss an in-range right arm are −1,0,H+1. Save their mandatory targets. Cover each parity of the remaining centers by up to two overlapping dyadic preparations. A binary round only needs two stops. Once U=P/p≥2Q³ insert increasing section lengths as in IncreasingGaps.lean, using k jumps for each k from Q down to two. The resulting Q(Q+1)/2 stops are strictly convex from zero. Every block is clear of previous tips. Q is the largest power of two ≤√a with minimum two, reached after O(log a) binary rounds. Each further round uses O(pa) turns and multiplies P by Q. Stop before 2QP>n and finish the active sites individually. The total is O(D).

## One constant parity

Choose r between successive opposite requests on the mixed parity, so r is on the constant parity. Reserve r modulo p for the final suffix. Every other constant-parity x may use y=r in the head, sacrificing just the left arm. Skip any reserved active class. All other errors are covered by the invariant above.

Apply Grid to the reserved sites using the affine lift h→r+p(h−1) and seven subdivision depths. Where t terminal gaps are nondecreasing with a tie, replace scaled gap pGᵢ by k=2t−i+1 jumps for mandatory index i=1,…,t. Section k uses the same integer formula as the mixed sweep, scaled by p, then +1 on the first and −1 on the last jump. Each extra stop lands at offset 1 modulo p. T(r−1) and T(r+1) are opposite, so both extra arms finish right. Mandatory signs are unchanged and the original extremes bound all new arms. If the strictness test fails, repeat setup once per original stop. This is safe because setup and arms occupy distinct residues modulo the lifted period and the arms of each cell are distinct.

For G₁≥2(2t)³ interpolation always works. The original first stop is ≥S/8 at scale S, since the nominal S/4 or 3S/4 loses at most S/8 to a signed tag and fillers start no earlier than S/4. Hence only O(log a) levels can need the fallback. Seven depths give K=O(a^(1/7)), J=O(a^(3/7)), t=O(J). The cost beyond the base O(a²) is at most O(aJ²+aJ log a). A fixed five-level traversal would not justify this estimate.

## Challenge

Run node --test crease/transfer/{periodic,light}.test.mjs. There are 3,048 strict inverse-stack and final-write checks on all 254 short motifs and twelve lengths. Six larger motifs use direct stack replay through 65,537 and compressed checks through 2^50. Test the affine residue approach against the other construction, the long-section and short-section fallback independently, and the lower bound against 2,055,312 history and motif combinations. At 2^50−1 the accelerated MMV costs 14,988 versus 19,661 using binary rounds. The direct MMMV seed construction costs 203,103 and is intended as a guarantee. At these sizes running separate local Packet plans is often preferable.

[Cardinal et al., pp. 3–6](https://erikdemaine.org/papers/PleatFolding_GC/paper.pdf) distinguish all-unfold from reverse-unfold, give a uniform and pleat construction, and also address arbitrary strings. Their historical uniform lower bound has the same order as the two-mixed answer here. This does not supply a proof for the periodic case. The classification is a hand argument supported by formal parts and experiments. No priority or general search-completeness claim. A useful next Lean task is gluing mixed_block together with the clipped dyadic cover.
