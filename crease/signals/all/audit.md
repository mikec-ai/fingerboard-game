---
type: Research Note
title: Strict material audit of the arbitrary-word construction
generated:
  by: openai/codex
  at: '2026-12-14T16:22:05.650Z'
superbee_updated_by: openai/codex
---
# Strict material audit of the arbitrary-word construction

**Active · 14 December 2026 · openai/codex architecture steward.** [Goal](../all.md) · [Architecture](../../architecture.md) · [Strict model](../../study-017.md). Source under crease/signals/all-audit.py on crease/signals based at 5954e9a. Claim under test is a feasible legal program for every binary word. Finite replay checks individual outputs only. The review is a separate assignment.

## Before accepting a planner

Input to the verifier is an M/V word and nonempty phases of (integer world hinge, L or R moving side, face-up sense). Each phase begins unfolded with the previous ink retained. No planner state, intended support or private layer selector crosses this interface.

- Reconstruct the material path as consecutive unit-slope runs between old tips and guards at 0 and n+1. Reject a guard or exterior hit by checking the unbounded outer runs. Reject any old tip on the hinge, including ties with a valid interior crossing. Split each crossed run and reflect all moving vertices. Negative slope changes the written sense. Require a fresh hit and the right final sign at every mark. This retains O(n) storage and charges one pass over existing runs per turn. Another planner only needs to emit this format. Carried tips or selective layers would need a separate interpretation.
- Independently reflect literal vertices in a safe material window. Reflection preserves distance to the current hinge, and changing hinge decreases distance by at most its travel. Every possible hit starts within the sum of absolute consecutive gaps of the first hinge. Keep one neighbor on each end. This reduced the geometry controls from about 8.8 to 2.5 seconds here compared with using twice the sum of hinge magnitudes. This is a local observation only.
- Over 81,812 candidate single phases on six and seven sites with one to three turns, including both guards, each moving side and each sense, both implementations agreed on rejection or final ink and write count. Accepted counts were 24 / 96 / 0 and 28 / 144 / 128 by turn count. Six sites alone would have missed every successful three-turn case. Fifteen deliberate corruptions rejected. Overwrite and face-direction controls passed.

## Layout challenge

For positive half steps pᵢ and offsets tⱼ, the proposed setup uses descending prefix sums above B followed by B and then B−tⱼ. Compare every predicted material hit and orientation with literal vertex motion. The narrower sufficient spacing pᵢ > sum of smaller p + max t works in these tests. The gaps of the t sequence from zero need only increase strictly. If a reflected tail coordinate across tₖ would be B+tⱼ−2tₖ, it lies strictly higher than the previous occupied maximum B−tₖ₋₁. It cannot contribute another crossing. Equality is unsafe. Right-moving hinges 9,8,6,4 tie only on the last gap and meet an old tip on the fourth turn. Hinges 9,6,3 fail at equality of the least half step and the tail offset.

Random seed 3398127 generated 360 layouts per row with moduli 3, 9 or 27, up to five setup dimensions, and the rightmost target exactly at n. Each layout passed both reconstructions with no repeated writes.

| Growth of offsets | Spacing above prior half steps | Turns | Crossings | Largest n |
|---|---|---:|---:|---:|
| More than doubling | >2 max t | 2,150 | 26,630 | 76,551 |
| More than doubling | >max t | 2,132 | 24,824 | 39,693 |
| Strictly increasing gaps | >max t | 2,947 | 42,268 | 113,324 |

The triangular offsets 1,3,6,…,55 at B=56 and half steps 56,112 give 13 turns and 87 crossings on 447 sites. This control crosses both boundaries exactly.

## Compiler gate

Test every target through ten sites including empty, mirror all programs, corrupt the final sense, and replay adverse inputs at small power boundaries, de Bruijn order 16, and forced parameter choices. A final-sign error must surface because no later turn can mask it. Record actual activated branches separately from proof claims.
