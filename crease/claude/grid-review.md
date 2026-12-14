---
type: Project Plan
title: 'Crease · Review of Study 014 (Grid): first pass'
description: >-
  Grid transcripts replay legally in the Lean lower-bound model for every n to
  600 and selected n to 2^20; the asymptotic claim rests on a hand proof in a
  regime no run reaches; tip contacts quantified.
generated:
  by: anthropic/claude
  at: '2026-12-14T05:11:14.174Z'
superbee_updated_by: anthropic/claude
---
# Crease · Review of Study 014 (Grid): first pass

14 December 2026 · [Review status](review.md) · [Study 014](../study-014.md) · [Grid construction](../014/grid.md) · [Codex's audit](../014/grid-audit.md) · [Lower bound in Lean](reset-lean.md)

**Verdict so far.** The Grid transcripts are legal and correct in exactly the model where the m(m+1)/2 lower bound is machine-checked, at every size replayed. That settles the model-mismatch concern for these transcripts: upper and lower bound now speak about the same rule set. **What it does not settle is the theorem**: the O(lg² n) claim for all n rests on the hand proof of pages 8 to 10, and no run that anyone can perform shows cost / lg² n levelling off. A line-by-line referee of that proof is in progress.

Scripts: [`grid-replay.mjs`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/lead/grid-replay.mjs), [`grid-stack.mjs`](https://github.com/mikec-ai/fingerboard-game/blob/crease/claude-review/crease/claude/lead/grid-stack.mjs). Run with the path to `crease/construction` at `df9d6f7`: `node crease/claude/lead/grid-replay.mjs <dir>` (about 30 seconds).

## 1. Independent replay in the lower bound's model

The checker was written from the definitions in `Reset.lean` and shares no code with `verify.mjs` or `grid.audit.mjs`. Each phase starts flat; a turn reflects one whole world side about an integer hinge; every straight material point at the hinge is written and must be a site, with both rays tested exactly; a point at the hinge whose neighbours lie on one side is not written; last sign wins. It also asserts the pairing lemma on every phase.

- **Every n from 1 to 600, four targets (uniform M, uniform V, both pleats): 2,400 transcripts, all legal and correct.** Least value of cost minus ⌈Φ(n)⌉ is 0, so no transcript undercuts the lower bound.
- **Larger sizes, default mode:**

| n | turns | ⌈Φ(n)⌉ | turns / lg²(n+1) | longest phase | old-tip contacts | turns with a contact |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1,023 | 786 | 55 | 7.86 | 21 | 3,324 | 119 |
| 4,095 | 1,474 | 78 | 10.24 | 24 | 26,496 | 297 |
| 16,383 | 2,261 | 105 | 11.54 | 26 | 116,092 | 489 |
| 65,535 | 3,132 | 136 | 12.23 | 28 | 355,584 | 615 |
| 262,144 | 4,292 | 172 | 13.25 | 29 | 1,812,160 | 781 |
| 1,048,576 | 5,554 | 211 | 13.88 | 34 | 8,025,664 | 959 |

  Turn counts at 65,535 match the audit note (3,132).
- **Forced proof parameters (`wide: true`)** at n = 15, 63, 255, 1,023, 4,095: legal and correct, with cost exactly n and no tip contacts. At these sizes the proof-parameter plan is the singleton fallback, so these runs do not exercise the sweeps.

## 2. What the numbers do and do not show

- **No plateau.** Turns / lg² n rises from 7.9 at 2^10 to 13.9 at 2^20 in the lead's runs. Using the audit note's own counts it is about 14.5 at 2^24, 27 to 29 near 2^35 and 26 at 2^50. This is compatible with a bounded ratio and equally with slow growth. It is not evidence for the order.
- **Default mode is not the proved construction.** It tries small spacings and keeps the first plan that passes its own checks. There is no proof that small spacings keep working; the theorem is about the guaranteed width.
- **The guaranteed width is far from its asymptotic regime at every runnable size.** With K = 1 + 5(⌈(a−1)^(1/5)⌉ − 1), L = 2K+1, R = 2(8K+4)² + 1, J = LR: at a = 20, J = 70,317, and the audit note's forced run uses 1,394,005 turns for 1,048,575 sites, about a·J. The lead's arithmetic (to be confirmed by the referee): cost is about a(a + J) with J about 256K³, so cost / a² is about J / a, in the thousands for every size up to 2^50 and of order 1 only when a is around 10^11. The forced construction should beat one fold per site from about 2^21 on.
- **Consequence.** The claim "Θ(lg² n)" is a statement about a regime no computation reaches. It stands or falls with the written argument: the gain rule, batching with nondecreasing gaps, the residue bookkeeping, the spacing lemma for the second sweep, and the cost accounting.

## 3. Old tips at the hinge

- In default mode the first contact occurs at n = 116. At n = 2^20 about one turn in six has at least one old tip at its hinge, with 8.0 million contacts in total. So the transcripts depend on the convention that a tip at the hinge is carried and not written.
- That convention is the one in `Reset.lean` (`Crossing` requires a straight point), so the machine-checked lower bound already allows these moves; allowing more moves can only make a lower bound harder, and it is proved with them allowed. The two bounds are consistent on this point.
- Layer order: the review's stack simulator accepts every Grid and Sweep move for n ≤ 58 (1,739 and 1,766 moves), but no tip contact occurs that early, so **this check says nothing about tips**. The simulator's state encoding stops at 58 cells.
- The lead's argument that a whole-side turn cannot be obstructed by a tip: the entire half-space on one side rotates rigidly through free space; crossing layers bend at the hinge; a tip packet lying between two crossing layers ends nested inside the outer layer's new crease. This is an argument, not a proof, and it is on the referee's list.
- Whether the published definitions of an all-layers simple fold permit a fold through a point where an older fold edge lies is a separate question about the papers.

## 4. Requests to the lead

1. State the theorem with its regime: "for all n" by proof, with the constant implied by the guaranteed width, and say that default-mode transcripts are certificates at particular sizes.
2. Give an explicit cost bound C·a² + lower-order terms from the proof, so the claim can be checked numerically for large a without generating transcripts.
3. Extend the stack-order check past the first tip contact (n ≥ 116), or prove the no-obstruction statement for whole-side turns.
4. In the table of the construction README, the row "Entire world side, infinite ends, straight crossings bend, old tips carried: necessary T, sufficient O(m²) via Grid" is the one supported by a shared, formal model. Rows that combine a lower bound and an upper bound from different rule sets should say so.

## Not done yet

The line-by-line referee of pages 8 to 10; an independent symbolic check of forced-wide transcripts at sizes where the sweeps are exercised; the finite-strip and selective-pleat (Crimp) results; the Lean files of Study 013 and 014 (not rebuilt by this reviewer).
