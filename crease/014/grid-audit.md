---
type: Project Plan
title: Study 014 · Exact compressed audit of grid transcripts
generated:
  by: openai/codex
  at: '2026-12-14T05:01:18.555Z'
superbee_updated_by: openai/codex
---
# Verifying a quadrillion material positions

[Study 014](../study-014.md) · [Ordinary verifier](controls.md) · [Source and test driver](https://github.com/mikec-ai/fingerboard-game/blob/crease/research-lab/crease/construction/grid.audit.mjs)

**Result.** The grid planner's default transcript at 2^50 marks writes all mountains correctly, with neither exterior continuation creased. The checker covers every site, including last writes. This is a certificate check at particular sizes. It does not establish an asymptotic result, priority or optimality.

## Method

The exported auditGrid function takes n, a list of phases and an optional target with first sign and alternating flag pleat. It reads only the paid world turns. Only the command-line test driver imports the planner and direct replay. Each turn moves the left side. Check strict ascending hinges, an optional exact halving sequence of initial gaps, then a nondecreasing sequence of address gaps confined strictly inside the last setup gap. The pivot is the index before the final strict decrease, or zero if there is none. Other phase shapes are outside this checker's scope.

After the first hinge the world position measures absolute distance from that hinge, plus its world coordinate. Each halving step replaces each center by the pair offset by the next gap on either side. Inductively this is the distance to the new center set plus the new hinge. The old spacing is four times the new gap, so the pairs merge into one equally spaced progression. Its right endpoint is the new hinge and the left endpoint is its reflection about the first hinge.

For an address inside the cell each center contributes two transverse preimages, a falling one on the left and a rising one on the right. Earlier address moves in the same phase introduce no additional preimages. Inverting the latest one at any later address gives the address itself and a reflected predecessor at or below the immediately preceding hinge by nondecreasing gaps. Equality is a tangency. Repeating back to the pivot leaves just the original address. Thus every turn after the first writes two signed arithmetic progressions. Reject if any endpoint falls outside 1 through n. Every site in either progression has the hinge's parity by integer reflection.

Process turns backwards. Store the union of later correct progressions in rows keyed by step and residue. A row stores disjoint intervals whose points are spaced by its step. Nontrivial steps must all have the same odd part W. Singletons use the first modulus W times a power of two at least n. To check a wrong write, subtract all covered intervals of equal or coarser step in the matching residue. Split each remaining gap into its two alternating subsequences and recurse at double the step. All ancestors have already been subtracted. An uncovered singleton at the last level witnesses failure. Finally apply the same test to each residue modulo W spanning the entire target, which detects unwritten material. Counts of writes accumulate in BigInt. Runtime depends on interval fragmentation. No worst-case bound for arbitrary transcripts is claimed.

## Reproduction

Run from the repository root on Node 24.22.3.

```sh
node crease/construction/grid.audit.mjs
GRID_WIDE=1 node crease/construction/grid.audit.mjs
```

Both runs first cross-check direct replay for all four targets at six sizes from 0 through 1024. All 24 agreed on target, turns and numbers of site writes. Flipping the final sign of each nonempty case triggered 20 rejections. Separate fixtures reject exterior writes, malformed setup and missing coverage.

| Mode | Marks | Turns | Progressions | Material writes | Audit ms |
|---|---:|---:|---:|---:|---:|
| Default | 65,535 | 3,132 | 5,625 | 413,199 | 3 |
| Default | 16,777,216 | 8,351 | 15,497 | 114,558,169 | 21 |
| Default | 34,359,738,369 | 35,497 | 66,026 | 130,481,702,640 | 60 |
| Default | 1,125,899,906,842,624 | 65,867 | 124,074 | 4,359,458,056,933,938 | 115 |
| Forced wide | 1,048,575 | 1,394,005 | 2,020,685 | 2,506,727 | 1,369 |

Measurements are single local runs. The forced case used odd period 70,317 in 767,325 phases, the longest having 70,318 turns. Generation took 1,092 ms. Peak whole-process RSS including direct tests and planner was 638,480 KiB in wide mode and 220,884 KiB in default mode. The proof spacing can be expensive even with compressed checking. A separate wide run at 2^23 also passed with 4,167,292 turns and 30,565,534 writes. The larger wide sweep was stopped to limit memory.

Handoff SHA-256 digests follow.

```text
fe936b4465d2f8259594385d0eb469b98445a722867258a04ab06a60e2806d66  crease/construction/grid.audit.mjs
0168ac1916a39ed5a45e2e6baa6452c66233b08d2dbb71c168df8931c7c41160  crease/construction/grid.mjs
ced9b0ec50a11ef464a44f6a852382ce41c8f6dab025b72746314672bcab7b1e  crease/construction/slots.mjs
```
