---
type: Research Note
title: Strict material replay for arbitrary Thue–Morse prefixes
generated:
  by: openai/codex
  at: '2026-12-14T15:38:59.536Z'
superbee_updated_by: openai/codex
---
# Strict material replay for arbitrary Thue–Morse prefixes

[Cubic challenge](../cubic.md) · [Earlier construction](../batches.md) · [Architecture](../../architecture.md)

**All 196 frozen programs passed both strict checks.** The cubic planner saved turns on 19 lengths, tied on 79 and lost on none. At 65,534 marks it reduced 1,456 turns to 638 and 184 phases to 44. The number of material writes rose from 100,780 to 100,952.

From the repository root, run `node crease/signals/cubic-audit.mjs`. The command emits every paired row. Only paid whole-side turns count toward the objective. Phases count complete-reset segments, and crossings count material writes including repeated writes. Resets are free. These finite checks certify the programs tested. An asymptotic upper bound requires a separate proof. No claim of optimality, physical validation or priority follows.

## Frozen control and challenge

The reference is `batches(n)` at f959be384c6998d2e3fc622fa49cae8638933db3. Read lengths 1 through 64, then 4^m plus offsets −3 through +2 for m = 4 through 8 in that order, then 1,000, 10,000, 43,690 and 52,428. The SHA-256 of the 98 consecutive JSON.stringify([n, phases]) lines with trailing LF is `bbc4624f91f16c9dd184d4c96a482155e613b0d07ca68876c0568951cbeb4308` for this control. The driver checks that digest even in a source archive without Git. The five lengths 4^m−2 isolate the earlier tiling's fragmentation. No input was treated as unseen.

| Count on 98 lengths | Earlier total | Cubic total | Fewer | Same | More |
| --- | ---: | ---: | ---: | ---: | ---: |
| Paid turns | 14,138 | 11,275 | 19 | 79 | 0 |
| Phases | 2,529 | 1,754 | 44 | 54 | 0 |
| Crossings | 973,153 | 954,592 | 4 | 50 | 44 |

The five fragmented lengths account for 3,216 earlier turns and 1,600 new turns. The table lists every strict turn win. All other frozen lengths tie, including 10,000 at 472, 43,690 at 835 and 52,428 at 898.

| Marks in order | Earlier turns | Cubic turns |
| --- | --- | --- |
| 30, 60, 61, 62 | 26, 44, 45, 46 | 22, 40, 41, 38 |
| 253, 254 | 117, 118 | 97, 86 |
| 1,000 | 240 | 232 |
| 1,021, 1,022 | 257, 258 | 194, 164 |
| 4,093, 4,094 | 499, 500 | 341, 278 |
| 16,381, 16,382 | 883, 884 | 547, 434 |
| 65,533, 65,534 | 1,455, 1,456 | 821, 638 |
| 65,535 through 65,538 | 362 through 365 | 360 through 363 |

## What the checkers see

The inverse replay in batches-audit.mjs descends from each actual world hinge to its original material preimages, reversing the sign on every moving branch. It rejects the vacated side as a source, detects earlier tips, requires a crossing, and checks both exterior rays. The ordered-stack oracle in transfer/tips.mjs instead rebuilds the adjacent columns of oriented panels, checks their order and landing, and requires strict contact rules and exposure on the swing face. Each starts every phase flat with all earlier ink retained. They must agree on the complete word, cost and crossing count, with no contacts. Repeatedly appending the complemented string to M supplies the expected word independently. A supplementary run on lengths 1 through 1,024 compares the candidate to forward vertex replay as well. That interpreter alone allows old tips.

On the overlapping 1 through 1,024 regression set the cubic planner won 191, tied 833 and lost none. Paid turns fell from 131,788 to 130,017. The forward replay agreed for all 1,024 candidate programs.

A separate extension after the freeze exercises the new odd phase on larger fragmented inputs. All ten programs passed both strict checks. All five turn counts improved. In table order the earlier transcript SHA-256 is `28629dede2587416e8fb433dccab23864e50b1411531436eedd2d5deb5fcef2f`.

| Marks | Earlier turns | Cubic turns | Earlier phases | Cubic phases |
| ---: | ---: | ---: | ---: | ---: |
| 262,142 | 2,268 | 884 | 234 | 50 |
| 262,143 | 501 | 490 | 26 | 26 |
| 262,144 | 502 | 491 | 27 | 27 |
| 262,145 | 503 | 492 | 28 | 28 |
| 1,048,574 | 3,378 | 1,172 | 290 | 56 |

## Attempts to break the plans

One edit flips the earliest turn with the most surviving writes. Check that precisely its last-written sites change. Another flips the earliest turn whose writes are all overwritten, if available. Check that the entire word survives. Move the first selected hinge by −1 and +1 separately and classify each outcome. At each of the five fragmented lengths remove each phase separately. Resetting from flat makes the remaining geometry legal, but an omitted phase may expose wrong earlier signs or leave blanks. Successful individual removals do not establish that several can be removed together.

For each planner, all 98 decisive flips spoiled precisely the predicted signs and all 96 available overwritten flips preserved the target. At 65,536 a single flip spoiled 13,000 final signs in the new program. Of 196 displacements per planner, 195 were illegal. The remaining one moved the first hinge at length two from 1 to 2, leaving ?V instead of MV. On the separate extended set all five decisive flips and five overwritten flips behaved as predicted for the new planner and all ten shifts were illegal.

| Omit one phase at 4^m−2 | Blanks only | Wrong signs only | Both | Still correct |
| --- | ---: | ---: | ---: | ---: |
| Earlier, 540 trials | 145 | 165 | 105 | 125 |
| Cubic, 160 trials | 80 | 45 | 20 | 15 |

At length 16 the three right-side hinges 8, 6 and 4 have two fresh crossings at the third turn. A coincident tip from 8 invalidates the phase under both strict checks. Both also reject a vacated-axis turn and histories bending material positions 0 or 17.

## Architecture handoff

The planners share sense(h) and the small odd paths. Separate compileBlocks and compileLattices functions accept a path selector, allowing a controlled change of path at fixed tiling. The older tiling chooses its cuts once and the new one rounds and cuts anew at each scale. A single shared loop would obscure that difference. The digest check confirms that exporting the earlier planner’s helper and parameterizing its path did not alter the frozen or extended control transcripts.

Every planner supplies only arrays of world hinges, moving sides and senses. The two strict replays are unchanged from f959be3. The checkers derive the signs and coverage without planner metadata. Sharing a reflection rule, tip classification or sign helper with these validators would make the same bug harder to detect. A third planner can return ordinary phases for the same checks. A partial rewind would need a different interpreter because the geometry at a phase boundary would no longer be known. Keep any large-instance arithmetic check separate until its geometric hypotheses and its scope are explicit.


Checked locally with Node 26.12.1. The audit script SHA-256 is `0db5f705a7a606926e317c51ef760c357b8d9a5a700ea2b926e6ae24fcf795f2`. A useful next experiment is to remove whole phases greedily on the fragmented inputs, charge planning separately, and replay the combined deletions.
