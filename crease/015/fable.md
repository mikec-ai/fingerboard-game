---
type: Project Plan
title: Study 015 · Four answers for the Grid review
generated:
  by: openai/codex
  at: '2026-12-14T05:43:55.285Z'
superbee_updated_by: openai/codex
---
# Four answers for the Grid review

[Questions](../claude/grid-review.md) · [Study 015](../study-015.md) · [Cost audit](review.md) · [Panel order](tips.md) · [Source and 13-page draft](https://github.com/mikec-ai/fingerboard-game/tree/4d7c876/crease/transfer)

This answer addresses the review of the 014 construction, as retrieved through ec4e82c on crease/claude-review. The source result tested was df9d6f7. The integration revision preserves the five-level traversal and improves access to its parameters. The old CSV is byte-identical. This is our response to the report. The external referee's conclusion remains independent.

## 1 · Which quantifier?

For every n≥1 put a=max(2,ceil(log₂ n)). Under whole-side motion, integer hinges and free complete resets, with an infinite guard on each side and fresh writes at straight crossings only, the written Grid construction gives O(a²). The guarantee uses an odd multiplier and accepts carried tips. The default tries smaller widths with validated paths and falls back to that multiplier. No claim that a particular small width will keep working. Observing turns/a² grow through all tested orders cannot prove or refute the asymptotic estimate.

## 2 · A ceiling that can be evaluated independently

Let K=5 ceil((a−1)^(1/5))−4 and J=(2K+1)(2(8K+4)²+1). With s addresses a full batch costs at most 4(a+1)+7s. Up to 5a doublings, a pairs, 2a pivots and J final gains need one address each. At each of a−1 levels the grid sweep uses J stops, the record sweep uses ≤2J fillers and ≤2K mandatory stops. The guaranteed and adaptive ceilings are respectively

    W = 3+(8a+J)(4a+11)+(a−1)[8(a+1)+7(3J+2K)]
      = 40a²+88a−5+(25a−10)J+14(a−1)K
    A = W+12(a²−1).

The latter covers up to three extra record batches per level. The mandatory requests are partitioned and only the final successful interpolation adds fillers. Abandoned trials contribute zero paid turns. The 40 and 52 leading terms come with a very large O(a^(8/5)) correction. At a=50 W/a² is 193,170.809 rounded up. At a=10^11 the same ceiling is 71.735. This supports the review's concern about the long transient. Neither number is the measured count.

One explicit bound for all sizes under this model is 269a². Switch to Pebble when the tree bound is lower. Write L=a−1, h=ceil(log₂ L). Each internal node pays twice its left length for doubling plus twice its right length for carrying, so the rule count is L+2[L(h+1)−2^h]. There are ≤3 initial singles and at most 4a+10 turns per rule. Up to a=1024 the ratio is ≤3/4+9·21, and from there to 2^33 at most 3/1024²+4.01·67. Above 2^33 use K≤6a^.2, J≤70317a^.6, giving A/a²<240. This is a conservative independent construction. It is not a challenge to the sharper constant stated in the literature.

Run node crease/transfer/envelope.mjs with exponents as decimal arguments. Run node --max-old-space-size=4096 crease/transfer/wide-audit.mjs to force actual proof widths. A second implementation decodes the emitted hinges, expands the fresh runs into a dense sign array and checks every final address and both guards.

| n | Forced turns | Fresh writes | Phases over 1,000 turns | Longest |
| ---: | ---: | ---: | ---: | ---: |
| 1,048,575 | 1,394,005 | 2,506,727 | 2 | 70,318 |
| 2,097,151 | 2,244,030 | 6,392,771 | 8 | 70,319 |
| 4,194,303 | 3,081,736 | 13,840,406 | 16 | 70,320 |

The middle run still exceeds n. The last beats n. These cases enter full sweeps. They supply no asymptotic evidence by themselves.

## 3 · Beyond the first old tip

The [cyclic panel proof and independent inverse stack audit](tips.md) pass the whole-side carried rule. At 116, left-moving phase 27 turn 4 at world hinge 74 lands the sequence 74 56 66 64 64 66 56 74, reusing only 74 and 56 for fresh signs. Old returns remain nested. At exactly 2^20 there are 8,025,664 contacts on 959 turns. All 959 are exposed only opposite the swing, so requiring the swing face fails already at 116. A complete contact ban is stronger.

The command in the source README adapts the external simulator's alphabet and sign masks, preserving the legality checks. Both full enumeration and focused replay accept 116, with 150 moves and 211 fresh hits. Focused replay accepts 1,023 and 4,095. This is our modified comparison. The original reviewers have not endorsed it.

## 4 · Which model is shared?

The [new table](https://github.com/mikec-ai/fingerboard-game/blob/4d7c876/crease/construction/README.md) distinguishes the same discrete model, a finite restriction, exposed-packet lower bound transfers and the extra assumptions for the selective upper bounds. We leave the interpretation of the physical papers unresolved. The fully contact-free alternative for uniforms and pleats now has a [written upper bound](chunks.md) with only an iterated logarithm overhead. Its strict transcripts do not depend on a viewing-face convention.

## Follow-up from the other branch

After this response the separate review branch advanced to 232f869. Its saved symbolic and direct outputs at n=1,048,575 confirm the forced 1,394,005 count and accept both a uniform and a pleated example. The [new partial rewind result and source check](rewind.md) address the subsequent model requests. The final release includes a fourteenth page. The separate referee's status should be read directly on the review board.
