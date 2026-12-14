---
type: Research Note
title: Information · Counting outputs within two turns of the minimum
generated:
  by: openai/codex
  at: '2026-12-14T14:57:23.590Z'
superbee_updated_by: openai/codex
---
# How much does one more fold buy?

[Signals](../signals.md) · [Derivation and independent challenge](review.md) · [Earlier general program count](../013/exploration.md) · [Classical perfect words](../011/exploration.md)

Let N = 2ᵐ and n = N−1. Count distinct full target words on blank paper in the strict infinite-line model with complete free resets. Define B(t) as the number attainable for at most t paid turns. For m ≥ 4 the hand argument gives

| Budget | B(t) | n = 15 | n = 31 |
| --- | ---: | ---: | ---: |
| m−1 | 0 | 0 | 0 |
| m | N | 16 | 32 |
| m+1 | N(N−2) | 224 | 960 |
| m+2 | N(5N²/8 − 7N/2 + 2) | 1,696 | 16,960 |

A sender can choose the whole program, including hinge locations, and a receiver reads every final mark. The message alphabet thus grows by N−2 for the first extra turn. At 31 marks the maximum whole bits of fixed-length payload grow from five to nine to fourteen. These counts concern noiseless final strings. Fixing one geometry, hiding some signs or requiring error correction changes the question.

## Why the first few budgets are special

A hinge has at most twice as many preimages after each fold, hence k turns in one phase cover at most 2ᵏ−1 sites. In a full strict phase the first hinge must be centered by reflection and the two exterior guards. On the resulting arm with a tip at 0 and guard at L, a hinge d below halfway makes the unbent site 2d coincide with the tip. Above halfway, site 2d−L meets the guard. No later motion can separate coincident sites, so only bisection works. Repeat until the arm has unit length.

With one extra turn the only possible improvement is a later singleton correction. In a perfect word each class of sites with the same power of two dividing their index alternates independently. Its sizes are 1, 2, 4 and so on. Edit sets that differ by whole classes produce the same translate. Thus the unedited family, one edit in the size-two class, and all n−3 single edits in the larger classes give N−2 translates of size N. This part holds also for m=3.

With two extra turns a nearly full m-turn phase missing two sites looks dangerous. The [review](review.md) shows why that would require an integer hinge bisecting an interval with odd endpoint sum. Once a full phase is forced, two separate singleton edits give the radius-two ball. The other possibility is one two-turn phase. It can write three equally spaced marks whose ends have opposite signs. Counting the extra triples requires removing one duplicate per perfect word as well as all triples that touch the singleton class. See the review for the full collision analysis. The leading order is (5/8)n³.

## Tests and limits

Run python3 -B crease/signals/capacity.py. The vertex census enumerates phase masks and both senses and unions actual outputs. It prunes with the raw capacity of remaining turns and substitutes singleton phases where they can recreate all writes at no higher cost. It compares attainable counts against backward search through length nine at budgets up to min(n, floor(log₂ n)+2). The two calculations share the phase generator. The separate panel audit covers every nine-letter target. The direct schedule census agrees with all predicted sets at 15 and 31 sites. At 63 and 127 sites the test challenges only the counting step after the geometric reduction.

The lower cutoff matters. At seven marks, five turns cover 120 words, eight more than the edit-and-triple prediction. Allowing contact also breaks the strict argument. At 15 marks the five-turn count rises from 224 to 336. Next study the first budget at which a near-full phase replaces bisection for arbitrarily large m. Neither the counts nor this next question settle the uniform cost in [Study 017](../study-017.md).
