---
type: Research Note
title: Strict material audit of the arbitrary-word construction
generated:
  by: openai/codex
  at: '2026-12-14T16:29:02.222Z'
superbee_updated_by: openai/codex
---
# Strict material audit of the arbitrary-word construction

**Checked · 14 December 2026 · openai/codex architecture steward.** [Goal](../all.md) · [Architecture](../../architecture.md) · [Strict model](../../study-017.md). Source under crease/signals/all-audit.py on crease/signals based at 5954e9a. Claim under test is a feasible legal program for every binary word. Finite replay checks individual outputs only. The review is a separate assignment.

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

The triangular offsets 1,3,6,…,55 at B=56 and half steps 56,112 give 13 turns and 87 crossings on 447 sites. This control touches the first and last requested site. A second family exercises eight signed-shift representations of the same three-dimensional layout, both orientations and both senses. The 32 replays passed. All 64 one-unit outward shifts failed at an exterior bend.

## Compiler gate

Run `python3 -B crease/signals/all-audit.py` from the source root. The two source files use only Python standard libraries. SHA-256 of the tested allfold.py was d02b23a771321c412e3fbf70fc94992563ddea265510dee685567d974250be21 and of all-audit.py was 367e5a1c0e5ce60f4141617c4ecf58709546b3ac035267a3cfc771afcb14fbe5.

All 2,047 targets through ten sites including empty passed all five policies. The verifier accepted all reflected programs and rejected every altered final sign of a nonempty program. An early sign error can be repaired later, motivating this mutation. Another 120 auto cases covered eight families on each side of power boundaries, including the local halving switch at 2,048. The de Bruijn challenge uses an independent edge traversal and checks every cyclic window.

| Family | n | Base | Cube default | Proof | Fast | Auto |
|---|---:|---:|---:|---:|---:|---:|
| Uniform and alternating, each | 4,096 | 2,060 | 1,296 | 1,392 | 1,496 | 1,296 |
| Uniform and alternating, each | 65,536 | 32,784 | 8,495 | 9,007 | 8,067 | 8,067 |
| de Bruijn | 4,096 | 2,017 | 2,861 | 3,000 | 1,999 | 1,999 |
| de Bruijn | 65,536 | 31,499 | 35,433 | 36,939 | 27,351 | 27,351 |

The first selector compared only base and fast. It missed 200 turns of savings on the first row. The final selector tries all four candidates and reports diagnostics for the selected program. Its actual emitted cost matched the minimum on every row above. Proof used no minority batches on these finite inputs. Fast used 967 on the longer de Bruijn target. Local baseline steps fall outside cube counters, so use replay to measure total cost.

## Forced cases and limits

- SHAKE-256 stream from crease/all-audit/2, bit zero of each byte. At n=4,097, depth 1, 16 cells, two minimum tails, the candidate fired both orientations and used 2,907 turns. At n=65,536, depth 2, 24 cells, two minimum tails, three reflected batches used up to three tails, costing 38,701 turns overall. For each size the verifier independently located a phase with the expected pattern of doubling and then constant crossing counts. Auto used 2,005 and 28,879 respectively.
- A minority concentrated at either edge of one residue on n=6,561 reverted to singles after setup in both polarities. At n=1,228,800, place all 640 minority sites in the fourth of 320 cells from the right on one lane. The first long shift cannot match any pair. The concentration step enabled 33 reflected batches. Direct replay accepted all 56,210 turns. No asymptotic performance claim follows from these policy overrides.
- Keep the verifier independent. Only the harness imports compile_word. Sharing packet geometry, majority choices, or the planner's bit sets with the checker could let a clipping or orientation error pass twice. Only a genuinely new motion rule justifies another verifier. An interchange format for the existing JavaScript layer checker would be useful if a later claim depends on explicit layer order. Neither arbitrary optimality nor continuous physical feasibility was tested.
