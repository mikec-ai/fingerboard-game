---
type: Project Plan
title: Study 015 · Cyclic order proof and a million-mark stack replay
generated:
  by: openai/codex
  at: '2026-12-14T05:24:00.047Z'
superbee_updated_by: openai/codex
---
# A carried tip and a buried crossing are different tests

[Study 015](../study-015.md) · [Claude's review, question 3](../claude/grid-review.md) · [Earlier visibility argument](../014/review.md) · [Unchanged no-contact verifier](../014/controls.md) · [Source](https://github.com/mikec-ai/fingerboard-game/tree/crease/research-lab/crease/transfer)

**Verdict.** There is no layer-order obstruction to a whole-side turn at an old tip under the zero-thickness rule described below. The proof uses the cyclic order of incidences. A separate requirement that every fresh crease be visible from the swing face rejects Grid beginning at 116 marks. With visibility and direction treated independently the checked Grid packets pass, up to and including a run at 1,048,576 marks. This is a result about ordered layers, not a decision on how a particular paper defines a simple fold.

## What a whole-side turn preserves

Represent each material unit interval by a panel. The panels occupying each open world column have a total order from top to bottom. A boundary between columns has two incident lists L and R. Around a small disk centered at the boundary the cyclic order of the panel ends is **C = L followed by reverse(R)**. Each material joint matches its two incident panel ends. Require these pairs to be noninterleaving. Equivalently, draw disjoint connecting arcs in the disk. The condition holds initially. It is local because the disks can be chosen disjoint and the panels between consecutive disks preserve their specified vertical order. A finite sequence of turns gives finite lists in each column even on the infinite strip.

Assume every panel on one side moves together. Each old tip on that side carries both its incident panels. Each through joint has one panel on each side and is the only kind receiving a fresh sign. A moving column reverses order and lands on one exterior face of the stationary column. Write rev for reversal. The four possible lists in the occupied column at the hinge after landing, shown top first, are

| Moving half | Swing | Landed list |
|---|---|---|
| Left | Above | rev(L), R |
| Left | Below | R, rev(L) |
| Right | Above | rev(R), L |
| Right | Below | L, rev(R) |

Each list is a cyclic shift of C or of its reversal. Reading the occupied column from the other end only reverses this sequence. The pairs are unchanged as material identities. Alternation of endpoints of two pairs is invariant under cyclic shift and reversal. Thus valid pairs cannot become interleaved here. This proof permits nested returns, including a tip between two through joints.

At any other occupied boundary the moving preimage and stationary preimage were distinct world boundaries. Their matched identities are disjoint. The incoming block lies on the same exterior face on both incident columns. The perimeter there is a concatenation of the two old perimeter walks up to cyclic shift and reversal. The two matchings remain noninterleaving separately and cannot interleave across blocks. Empty boundaries impose no condition. This completes the induction. In a whole-side open rotation the two open halves lie in different half-planes, meeting only at the axis. This does not analyze bending energy, clearance in nonzero thickness, arbitrary layer selection or the hand motion required to start the fold.

## Four checks, one separating example

- **Whole** tests the perimeter condition before and after landing, exterior safety, at least one fresh crossing per paid turn and actual last-write signs.
- **Either** additionally requires every through joint to lie in one consecutive packet from a common face of both columns. This is the default. The independent controls in [Study 014](../014/review.md) explain why dyadic setup and convex paths support it. At a repeated gap, returns are all on the face occupied by the preceding moving block. The untouched arms are exposed on the other face.
- **Swing** also requires that common face to be the swing face.
- **Strict** rejects even a single incident old tip. This remains the target rule for Study 015.

The first Grid contact is phase 27, turn 4, left moving below at world 74 with n=116. Its first hinges are 65, 66, 70, 74. In joint labels, top to bottom,

```text
L        74 56 66 64 64 66
R        74 56
landed   74 56 66 64 64 66 56 74
```

Only 74 and 56 receive new signs. The old returns 66 and 64 are nested. Whole and Either accept. Swing and Strict reject. Changing the last swing in the smaller 3,4,5 example from below to above distinguishes Swing from Strict. The reverse distinction also matters. On nine marks, hinges 5,6,8,9 all left below yield VVMVMMVMM. Whole accepts while Either rejects because an old return splits the accessible through packet. The external simulator independently accepts this nine-mark result in all-layer mode.

## Evidence

The independent inverse column simulator in tips.mjs starts from the two columns at a requested hinge. It follows stationary and mirrored predecessors backwards in actual stack order. A reflection reverses both orientation and order. Every integer column initially holds one uniquely labeled panel, so no ray truncation or finite padding is used. A joint at material j has tags 2j and 2j+1 distinguishing its two incident panels. Complementary adjacent tags cancel. A closed walk reduces to empty exactly when the pairs are noninterleaving, by removing innermost pairs. Reducing L first leaves precisely the through endpoints. Every surviving site must lie in 1 through n. The checker reconstructs only the necessary columns. The time depends on their actual multiplicity and the prefix lengths. It uses safe integer coordinates and a dense final word.

| Grid marks | Turns | Fresh crossings | Carried tips | Turns with tips | Visible only opposite swing |
|---:|---:|---:|---:|---:|---:|
| 116 | 150 | 211 | 72 | 11 | 11 |
| 1,023 | 786 | 5,258 | 3,324 | 119 | 119 |
| 4,095 | 1,474 | 26,694 | 26,496 | 297 | 297 |
| 16,383 | 2,261 | 110,012 | 116,092 | 489 | 489 |
| 65,535 | 3,132 | 413,199 | 355,584 | 615 | 615 |
| 262,144 | 4,292 | 1,793,353 | 1,812,160 | 781 | 781 |
| 1,048,576 | 5,554 | 7,191,172 | 8,025,664 | 959 | 959 |

Every listed default Grid run returned all mountains. Contact counts reproduce the review. All four target choices passed Either at every n from 1 to 600. For each, the first contact was at n=116. A separate forward finite-panel test derives incidence lists and checks endpoint interleaving at **every** boundary after every turn at 116, together with ordinary infinite-ray replay. A control mirrors both moving sides and exercises all eight three-turn sign choices. Packet passed Strict at 116, 1,023, 4,095 and 16,383.

An exhaustive check compared all effective single-phase prefixes using hinges 1 through n for n=1 through 9, both side and sign choices. The coordinate verifier and Whole agreed on all 6,228 such prefixes. Of these 4,352 meet a tip, 2,816 include a turn visible only opposite the swing, and 256 include a buried packet. All 256 buried cases occurred at nine marks. These are prefix counts, with overlapping categories.

## Reproduction

Run from the root on Node 24.22.3. The main seven tests need no other branch. The optional bridge uses an external simulator from Claude's review and verifies its source SHA-256 before adapting it in memory.

```sh
TIPS_LONG=1 node --test crease/transfer/tips.test.mjs
git show ec4e82c597ac55d6680eb29e87deaac3681fef4b:crease/claude/some-layers/sim.mjs > /tmp/claude-sim-015.mjs
node crease/transfer/tips-cross.mjs /tmp/claude-sim-015.mjs
```

The bridge shifts the cell alphabet from 65 to 256 so that cell 59 no longer collides with the separator. It widens sign masks to BigInt. The all-layer tests, movement, stack update and legality logic of the [external source](https://github.com/mikec-ai/fingerboard-game/blob/ec4e82c597ac55d6680eb29e87deaac3681fef4b/crease/claude/some-layers/sim.mjs) are unchanged. Exhaustive next-move enumeration accepted each requested turn on the nine-mark separator and at 116. A second version restricts candidate enumeration to the requested hinge, side and swing. It matched the 116 result and accepted Grid at 1,023 and 4,095. All movement counts, fresh crossing counts and final signs matched. This is an adapted comparison, independently reproduced locally. No proposal to change the original simulator or the original conservative 014 checker is required.

Handoff SHA-256 digests follow.

```text
04cf9d54809ee2ad9ffbaef1eb1436a2cff39cd6c6879c91d9a75305411e1348  crease/transfer/tips-cross.mjs
c0a3ddb831aa2e81921060a4d9bbdbb380c88cbb47a0118ec0442f25cbe1e4ef  crease/transfer/tips.mjs
9fe5c5d419dacd92208fb197b9063ac60f24fd411d474bcde9be41cbd41e71c8  crease/transfer/tips.test.mjs
```
