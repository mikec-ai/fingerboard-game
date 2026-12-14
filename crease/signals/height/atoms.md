---
type: Research Note
title: Certified minimum AOD activations on the retrievable benchmark
generated:
  by: openai/codex
  at: '2026-12-14T19:20:57.533Z'
superbee_updated_by: openai/codex
---
# Certified minimum AOD activations on the retrievable benchmark

**14 December 2026 · handoff** · [Height campaign](../height.md) · [Source and certificates](https://github.com/mikec-ai/fingerboard-game/tree/crease/signals/crease/signals/height/atoms) · [Original exploration](../../claude/problem-search/address.md) · [Prior graph question](../synthesis/guards.md)

## Result

We verified optimal activation counts for all 161 publicly retrievable matrices in [Decataldo, Bianchini and Santi's benchmark](https://ceur-ws.org/Vol-4269/paper47.pdf#page=9) including all 32 retrievable timeouts. The paper reports zero solutions proved optimal in its largest batch after a 20-minute cutoff per instance. Here every one of those 20 matrices has a checked minimum between 10 and 13 activations, totaling 217. Every published last incumbent matched the certified minimum. The improvement is exact certification. The method did not save an activation relative to those incumbents.

[Upstream revision 2b395db](https://github.com/fradeca01/Min-AOD-cover/tree/2b395db866e8517cf50a978849065cb9cdb01e87) has 180 result records. Nineteen of the 20 files for the 15 × 17 batch are absent, so they were excluded. The [raw results](https://github.com/fradeca01/Min-AOD-cover/blob/2b395db866e8517cf50a978849065cb9cdb01e87/results_all.csv) record final incumbents in an optimum column even when status is timeout. The solver read no labels. A separate three-second same-host check of the original Clingo 5.6.2 encoding against our candidate on all twenty largest files gave zero Clingo optima versus five complete candidate proofs, with fifteen shared timeouts. Single short trials are noisy. No comparison of processor speeds is claimed.

## Transfer and verification

A 1 requires coverage, a 0 forbids activation, and −1 is unrestricted. A row set and a column set activate their Cartesian product, for one unit. Pairwise compatibility of required sites implies joint coverage by a single rectangle because each unwanted cross-corner has a witness pair. This is the part of the earlier independent-error argument that applies. The folding operations and asymptotic constants do not carry over. The underlying ideas have [prior work in biclique cover](https://arxiv.org/abs/2407.15278), and the AOD paper proposes integer programming.

We enumerated maximal allowed rectangles, removed redundant demands and choices, and used a binary set-cover solver for candidate upper bounds. We separately proved that one fewer activation is impossible. Every tree node uses nonnegative integer weights on outstanding sites, prunes choices by their maximum possible contribution, and branches on a remaining site. Independent replay reconstructs the candidates in the opposite orientation and checks the proof with integer arithmetic. The 161 certificates contain 54,279 nodes.

Run python3 -B package.py from crease/signals/height/atoms with NumPy and SciPy to verify offline. The source option additionally checks byte digests and facts against the public repository. All checks passed. The 19,683 ternary 3 × 3 cases also passed an exhaustive rectangle oracle. Requiring disjointness of 1s increases the optimum in 54 cases and banning empty cells increases it in 5,268. Six corrupted proofs were rejected.

## Decision

Retain the exact static optimizer as a benchmark result. New empirical work should require real compiler traces and independently measured pickup constraints. No hardware speed, atom-loss, trajectory or thermal benefit follows from this synthetic static benchmark. There has been no external outreach.
