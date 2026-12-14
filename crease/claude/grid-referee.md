---
type: Project Plan
title: Crease · Referee report on Study 014's Grid construction (paper pages 8 to 10)
description: >-
  Independent reconstruction confirms the hand proof; explicit bound 40a² +
  O(a^(8/5)); forced-wide transcripts verified symbolically to 2^50; how
  asymptotic the result is; tips essential and unobstructing.
generated:
  by: anthropic/claude
  at: '2026-12-14T06:46:23.773Z'
superbee_updated_by: anthropic/claude
---
# Crease · Referee report on Study 014's Grid construction (paper pages 8 to 10)

14 December 2026 · [Review status](review.md) · [First-pass review](grid-review.md) · [Bounds by model](models.md) · [Grid](../014/grid.md) · [Slots](../014/slots.md) · [Study 014](../study-014.md)

**Verdict: the hand proof is correct.** An independent referee (a separate `anthropic/claude` agent that had not seen the lead's first pass conclusions as facts) rebuilt every step from the stated formulas and found none that fails. The gaps found are expository. With the machine-checked lower bound this gives, in the model of `Reset.lean`:

> For n ≥ 1 and a = max(2, ⌈lg n⌉), the all-M, all-V and both pleat targets can be reached by legal phases with complete resets at cost at most **U(a) = 3 + (8a − 9 + J)(4a + 11) + (a − 1)(8a + 21J + 14K − 6) = 40a² + O(a^(8/5))**, where K = 1 + 5(⌈(a−1)^(1/5)⌉ − 1) and J = (2K+1)(2(8K+4)² + 1). Every program needs at least m(m+1)/2 for n ≥ 2^m − 1. So the cost is Θ(lg² n), with proved constants at most a factor 80 apart.

Hypotheses that matter: infinite strip; whole-side turns; complete resets; last sign wins; **an old crease may lie on a later hinge without being written**.

Source: [`crease/claude/grid-referee/`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/grid-referee). **Rerun by the lead reviewer (a subset):** symbolic and explicit checkers agree on 2,400 transcripts for n ≤ 300 in default and forced-wide mode and on 2,800 mutations; forced-wide transcripts at n = 2^20 − 1 (1,394,005 turns, matching Study 014's count) and 2^22 − 1 (3,081,736 turns) verify symbolically; the tip characterisation holds for n ≤ 400. The long runs (to 2^50 forced-wide, about 41 GB) are the agent's and were not rerun by the lead.

## Evidence by kind

| Part | Verdict | Kind of evidence |
| --- | --- | --- |
| (a) Every turn legal, no ray creased, sweep stops valid | correct as written | hand proof by the referee; the one-phase lemma is also Lean-checked by Codex (`FiniteSweep.natural_packing`) in Codex's own model |
| (b) Backward invariant, batch rule, dyadic block cover, boundary indices −1, 0, H+1 | correct as written | hand proof |
| (c) Residue bookkeeping: slots, both signs, doubling, axis c = P/4, halving, final odd classes | correct as written | hand proof |
| (d) Spacing lemma and interpolation of filler stops | correct as written | hand proof; assertions checked level by level for a ≤ 10^4 without transcripts |
| (e) Cost O(a²) | correct, explicit U(a) | hand proof; an independent count-only re-implementation reproduces the planner's forced-wide turn count exactly at every size run |

**Computation.** A symbolic checker written from `Reset.lean` before its author opened `grid.audit.mjs` (preimages of the hinge kept as signed arithmetic progressions; final signs checked against a residue-class cover; handles any transcript):
- every n ≤ 2,000, default and forced-wide: 8,350 transcripts accepted by both it and an explicit simulator; 9,600 mutated transcripts with agreeing verdicts;
- forced-wide transcripts, where the proof's long sweeps really run, legal and correct at a = 20, 21, 22, 24, 26, 28, 30, 33, 36, 40, 44, 47, 50 (n = 2^50 − 1: 139,212,613 turns); explicit C simulation agrees at 2^20 − 1, 1,500,000, 2^21 − 1 and 2^22 − 1;
- default mode legal and correct at 2^20 − 1, 2^30 − 1, 2^40 − 1, 2^50 − 1 and 2^50, with Study 014's costs.

**Not tested by any computation:** a > 50, hence K > 11. For large K the interpolation induction rests on the proof alone.

## The reconstructed argument, in brief

1. **One phase.** Fold at 2^t centres spaced 2P apart by halving (1 + t turns), then sweep at offsets 0 < d₁ < … < d_s < P from the last centre B with **nondecreasing gaps**. Induction on stops: unprocessed material at distance y from its centre sits at h_k + (y − d_k); processed material stays in [h_k, h_k + g_k], and it stays there exactly because g_(k+1) ≥ g_k. So stop k writes M on centre + d_k and V on centre − d_k in every cell and nothing else; rays have y > P and are never at a hinge. Legal when all cells are full. Without the gap condition the claim is false.
2. **Backward invariant.** Build the program from its end. A suffix is good if every site it touches has M as its last write; a class mod P is known if the suffix touches all its sites. Batch rule: if c is known and every c − d_i is known, prepending the phase makes every c + d_i known, because its only non-M writes land on classes already touched. Cover the usable centres in each parity by two overlapping dyadic blocks; the at most three boundary cells per target become single folds at the very end.
3. **Residues.** At level S = 2^l, P = J·S: known are all multiples of S and ±X(i, e) = ±(i·R·2^a + 2^e) for live slots. Doubling reflects a grid point in X. The axis c = P/4 is reachable because one of J ± 1 is divisible by 4 and J is odd. A first sweep of J stops with common gap S makes every multiple of S/2 known; a second sweep through the retained slots, padded with safe filler stops, transfers every slot to period P/2. Halve and repeat; at the end J single reflections finish the odd classes.
4. **Spacing.** Because L = 2K+1 is odd and slot indices are at most K, the ranks ±i·2^(a−l) are distinct and nonzero mod L, so mandatory stops are at least 2R − 1/2 apart and at least R/2 − 1/4 from the ends, all above (8K+4)². That is enough room to reach each mandatory stop with nondecreasing gaps while the gap grows by less than 4 per stop, staying under 8K.
5. **Cost.** 40a² + 25aJ + O(aK + J) with J = Θ(a^(3/5)).

## How asymptotic the theorem is

Exact turn counts of the proved (forced-wide) construction for n = 2^a − 1:

| a | K | J | turns | turns / a² |
| ---: | ---: | ---: | ---: | ---: |
| 20 | 6 | 70,317 | 1,394,005 | 3,485 |
| 21 | 6 | 70,317 | 2,244,030 (more than n) | 5,089 |
| 22 | 6 | 70,317 | 3,081,736 (fewer than n) | 6,367 |
| 33 | 6 | 70,317 | 13,286,881 | 12,201 |
| 34 | 11 | 389,367 | 63,683,247 | 55,089 |
| 50 | 11 | 389,367 | 139,212,613 | 55,685 |

- It first beats one fold per site at a = 22.
- turns / a² peaks near 5.9 × 10⁴ around a = 44, then falls like a^(−2/5), with a jump each time K increases. From the rigorous bound: about 2.9 × 10⁴ at a = 10³, 2,900 at 10⁶, 243 at 10⁹, 72 at 10¹¹, and within 2% of its limit of at most 40 only near a = 10¹⁵.
- The lead's earlier estimate "about 7,000 at a = 50" was low by a factor of 8; the crossover estimate of about 2^21 was right to within one.
- **Default mode is a heuristic validated per transcript.** Its turns / lg² n (7.9 at 2^10, 13.9 at 2^20, about 26 at 2^50) is unrelated to the theorem's constant.

## Old tips at the hinge

- **When.** An old tip is at the hinge of a turn exactly when the gap is tied with the previous one. Never in a preparation. Always with both panels on the moving side. Checked on every n ≤ 1,200: 92,026 turns with a tip, 92,026 tied gaps, no mismatch.
- **Essential here.** The first sweep takes J stops with equal gaps in a window of length J·S. With strictly increasing gaps a batch holds at most √(2J) stops, giving about a^2.3 in total, worse than Pebble's a² lg a. No constant-factor fix was found. **A tip-free O(a²) bound is open**; in a tip-free model the gap is the lg lg n factor.
- **Cannot obstruct a whole-side turn** (hand proof with layer order): the whole stack on one side rotates rigidly in a half-plane meeting the other only in the axis; afterwards every crease on the hinge line is a fold opening the same way, new creases are nested, and a carried tip sits inside the creases of the layers above it and outside the rest. The result is a valid flat folding at zero thickness.
- **Definitions.** `Reset.lean` allows it explicitly, and the lower bound is proved in that same model. Arkin et al. (2004) §2 and Cardinal et al. (2011) §1 neither exclude nor mention an existing crease at the crease point; the natural reading permits it.

## What remains unformalised

- The one-phase lemma is Lean-checked in Codex's `Crease.Lattice`/`Finite` model, not in `Reset.lean`; the transfer is by hand.
- The cross-phase batch invariant (Lean covers a single-stop rule), the block cover, the residue schedule, the spacing lemma and the cost count.

## Remarks on the write-up (none affects correctness)

1. The batch rule's three hypotheses (centre class known, gaps nondecreasing from zero, stops strictly below P) are spread over pages 7 and 8; state them together.
2. Filler sources are known only because the first sweep comes later in program order; "now known" on page 9 must be read backwards. Say so.
3. The page 10 lemma silently uses G > 0 at the start and that stops are distinct and inside (0, P).
4. "At most 5(a−1) doublings" is loose by about a factor 2; "a−2 creations" is exact; K slots and 2(K−1) mandatory stops are attained (a = 244, 3,126).
5. **Planner bug:** forced-wide plans for a ≥ 44 crash with "Set maximum size exceeded" (singleton repairs exceed V8's Set limit). The referee ran the unmodified planner with a sharded Set.
6. Five levels are not essential: depth 3 already gives J = O(a) and O(a²).

## Position of the whole claim

- **Supported now:** Θ(lg² n) for the uniform string and the pleat on the infinite line with whole-side turns and complete resets, in the model of `Reset.lean`, by a machine-checked lower bound and a hand-proved, twice-refereed upper bound. Two independent searches for such a construction had failed on the comb obstruction ([exact values](exact-values.md), [models](models.md)), which is what the residue scheme overcomes.
- **Also supported, independently:** the same order with rewinding allowed ([models](models.md)).
- **Open:** a tip-free construction; the constant (between 1/2 and 40); every some-layers upper bound with complete unfolds other than by inclusion; anything in the general-unfold model; formalising the schedule.
- **Priority:** the [novelty search](novelty.md) found the gap posed as open and no prior resolution, with one paywalled book chapter unread. The journal's Theorem 1 claims this upper bound for the all-unfold model, but its algorithm needs rewinding and a finite strip ([models](models.md)). Whether that makes this the first proof for complete unfolds is for the authors to say.
